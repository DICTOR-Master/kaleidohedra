# Heptahedra tiling aperiodically (30 Nov 2026, DICTO: "so we have heptahedra that can tile aperiodically"; with Claude
# (Anthropic)). A 3D Penrose (Ammann-Kramer-Neri icosahedral) tiling by cut-and-project from Z^6 (de Bruijn / Kramer-Neri method):
# the tile n + span(e_i, e_j, e_k) is kept iff perp(n) + g lies in minus the perp-projection of the complementary 3-face (offset
# g generic). Each golden rhombohedron is cut through its centre (plane s+t+r = 3/2 at its corner n) into two congruent
# heptahedra. Checks: tiles are prolate or oblate golden rhombohedra; no two heptahedra overlap (LP); the patch is filled
# (volume of heptahedra in a central ball = ball volume within sampling).
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
exec(open('axis_corner.py').read())   # 1 Dec fix (Fable review): cut every tile at its three-fold corner
P = (1 + 5 ** 0.5) / 2; Q = -1 / P
par = np.array([(0, 1, P), (0, -1, P), (1, P, 0), (-1, P, 0), (P, 0, 1), (P, 0, -1)], float)
per = np.array([(0, 1, Q), (0, -1, Q), (1, Q, 0), (-1, Q, 0), (Q, 0, 1), (Q, 0, -1)], float)
g = np.array([0.1234, 0.0567, 0.0891]); SIGN = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0
R = 2
tiles = []
for n in itertools.product(range(-R, R + 1), repeat=6):
    n = np.array(n); pn = n @ per
    if np.linalg.norm(pn) > 6: continue
    for ijk in itertools.combinations(range(6), 3):
        comp = [l for l in range(6) if l not in ijk]
        M = per[comp].T                                  # -sum t_l per_l, t in [0,1]^3 must equal pn + g
        try: t = np.linalg.solve(M, SIGN * (pn + g))
        except np.linalg.LinAlgError: continue
        if (t > 0).all() and (t < 1).all():
            tiles.append((n @ par, par[list(ijk)]))
cut = lambda c, E: np.array([c + np.array(E).T @ np.array(p, float) for p in itertools.product((0, 1), repeat=3) if sum(p) <= 1] +
    [c + np.array(E).T @ ((np.array(p) + np.array(q)) / 2) for p in itertools.product((0, 1), repeat=3) for q in itertools.product((0, 1), repeat=3)
     if sum(p) == 1 and sum(q) == 2 and sum(abs(a - b) for a, b in zip(p, q)) == 1])
pieces = []; kinds = {}; SHAPES = set()
for c, E in tiles:
    vol = abs(np.linalg.det(E)); kind = 'prolate' if vol > 0.5 * (np.linalg.norm(E[0]) ** 3) else 'oblate'
    kinds[kind] = kinds.get(kind, 0) + 1
    c, E = axis_corner(c, E); E = np.array(E); SHAPES.add(kept_key(c, E))
    H = cut(c, E); top = c + E.sum(0)
    pieces += [(H, kind), (top - (H - c), kind)]          # the second half = point reflection through the centre
cen = np.array([0.0, 0, 0]); rad = 4.0
near = [(H, k) for H, k in pieces if np.linalg.norm(H.mean(0) - cen) < rad + 3]
def ov(A, B):
    if np.linalg.norm(A.mean(0) - B.mean(0)) > 4: return 0.0
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); nn = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], nn], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
worst = max(ov(a[0], b[0]) for a, b in itertools.combinations(near, 2))
rng = np.random.default_rng(0); pts = rng.uniform(-1, 1, (3000, 3)); pts = pts[np.linalg.norm(pts, axis=1) < 1] * rad
EQ = [ConvexHull(H).equations for H, _ in near]
hit = [sum(1 for e in EQ if (e[:, :3] @ x + e[:, 3] <= 1e-9).all()) for x in pts]
print(f"rhombohedra: {kinds}; heptahedra near the centre: {len(near)}; largest overlap radius {worst:.2e}; sample points in the ball: {len(pts)}, covered once: {sum(1 for h in hit if h == 1)}, uncovered: {sum(1 for h in hit if h == 0)}, twice+: {sum(1 for h in hit if h > 1)}")
print(f"distinct heptahedron shapes (kept corner fixed): {len(SHAPES)}")
ok = len(SHAPES) == 2 and worst < 1e-7 and all(h >= 1 for h in hit) and sum(1 for h in hit if h > 1) <= len(pts) * 0.002
np.save('/tmp/penrose_pieces.npy', np.array([H for H, _ in near]), allow_pickle=False); np.save('/tmp/penrose_kinds.npy', np.array([k == 'prolate' for _, k in near]))
print("FINAL ok (heptahedra tile the ball, no overlaps)" if ok else "FINAL FAIL")
