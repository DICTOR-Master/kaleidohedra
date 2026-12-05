# The Penta-die's 60 identical symmetry heptahedra and the edge-closure test (DICTO 5 Dec 2026: "I wonder if the sixty variety might
# still fill space"; "a and b"). With Claude (Anthropic). Double precision.
# A symmetry heptahedron = the die cut by the cone from its centre over the spherical triangle (a, a', b): two neighbouring five-fold
# axes a, a' and the three-fold axis b of the icosahedron face that holds them (= two of the 120 mirror pieces joined across the mirror
# through b and the two-fold axis between a and a'). 60 such cones tile the sphere.
# Edge-closure test (necessary for any tiling by congruent or mirror copies): around an edge of the tiling the dihedral angles of the
# pieces there add to 2 pi; where the edge runs inside a face of another piece, they add to pi. So for every edge e of the piece some
# non-negative integer combination of the piece's dihedral angles containing theta_e at least once must equal 2 pi or pi.
# An edge for which no combination comes within TOL is an obstruction (the piece cannot fill space), up to the double-precision TOL.
# Usage (from the study folder): python3 scripts/sym_hepta.py
import json, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
phi = (1 + 5 ** .5) / 2; un = lambda v: np.asarray(v, float) / np.linalg.norm(v)
d = json.load(open('data/penta_die_heptahedra.json'))
V = np.array(d['die']['vertices']); F = d['die']['faces']
# die half-spaces from its faces
H = []
for f in F:
    P = V[f]; n = np.cross(P[1] - P[0], P[2] - P[0]); n = un(n)
    if n @ P[0] < 0: n = -n
    H.append(np.r_[n, -(n @ P[0])])

# neighbouring five-fold axis to a: the icosahedron vertices (0, +-1, +-phi) cyclic; a = (0, phi, 1)/|.| ~ vertex (0, phi, 1)
ICO = np.array([p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1 * phi, s2), (s1 * phi, s2, 0), (s2, 0, s1 * phi))], float)
ICO = np.array([un(v) for v in ICO])
A = un((0, phi, 1)); nb = [w for w in ICO if abs(A @ w - 1 / 5 ** .5) < 1e-9]   # the 5 neighbours of A
A2 = nb[0]; A3 = next(w for w in nb if abs(A2 @ w - 1 / 5 ** .5) < 1e-9)          # A, A2, A3: one icosahedron face
B = un(A + A2 + A3)
cone = []
for p, q, r in ((A, A2, B), (A2, B, A), (B, A, A2)):   # plane through O, p, q; keep the side containing r
    n = un(np.cross(p, q)); n = n if n @ r > 0 else -n; cone.append(np.r_[-n, 0.0])
hs = HalfspaceIntersection(np.array(H + cone), 0.05 * un(A + A2 + B))
P = hs.intersections; h = ConvexHull(P); P = P[h.vertices]; h = ConvexHull(P)
# faces: group hull facets by plane
planes = {}
for eq, s in zip(h.equations, h.simplices):
    k = tuple(np.round(eq, 7)); planes.setdefault(k, set()).update(s)
faces = []
for k, idx in planes.items():
    idx = list(idx); n = np.array(k[:3]); c = P[idx].mean(0); e1 = un(P[idx[0]] - c); e2 = np.cross(n, e1)
    idx.sort(key=lambda i: np.arctan2((P[i] - c) @ e2, (P[i] - c) @ e1)); faces.append((n, idx))
sizes = sorted(len(f) for _, f in faces)
print('symmetry heptahedron: faces', len(faces), 'sizes', sizes, 'volume', round(h.volume, 10), 'x 60 =', round(60 * h.volume, 8),
      'die volume', round(ConvexHull(V).volume, 8))
# edges and dihedral angles
edges = {}
for fi, (n, idx) in enumerate(faces):
    for i in range(len(idx)):
        e = tuple(sorted((idx[i - 1], idx[i]))); edges.setdefault(e, []).append(fi)
ang = []
for e, (f1, f2) in edges.items():
    n1, n2 = faces[f1][0], faces[f2][0]; th = np.pi - np.arccos(np.clip(n1 @ n2, -1, 1))   # interior dihedral angle
    ang.append((e, th, np.linalg.norm(P[e[0]] - P[e[1]])))
thetas = []
for t in sorted(t for _, t, _ in ang):
    if not thetas or t - thetas[-1] > 1e-6: thetas.append(t)
print('edges', len(ang), 'distinct dihedral angles (deg):', [round(np.degrees(t), 6) for t in thetas])
TOL = 1e-5   # angles carry ~2e-8 rad error per copy (36 deg shows as 35.999999); combinations of up to ~30 copies
def combos(target, must):
    """non-negative integer vectors n over thetas with n[must] >= 1 and sum n.theta = target (within TOL)"""
    out = []; T = thetas
    def rec(i, rem, cur):
        if abs(rem) < TOL: out.append(tuple(cur) + (0,) * (len(T) - len(cur))); return
        if i == len(T) or rem < -TOL: return
        for k in range(int((rem + TOL) // T[i]) + 1):
            cur.append(k); rec(i + 1, rem - k * T[i], cur); cur.pop()
            if len(out) > 50: return
    rec(0, target - T[must], []); return [tuple(c[j] + (1 if j == must else 0) for j in range(len(T))) for c in out]
res = []
for j, t in enumerate(thetas):
    c2 = combos(2 * np.pi, j); c1 = combos(np.pi, j)
    res.append({'angle_deg': np.degrees(t), 'full_turn_combos': len(c2), 'half_turn_combos': len(c1), 'example': (c2 or c1 or [None])[0]})
    print(f'angle {np.degrees(t):12.6f} deg: closes to 2pi in {len(c2)} ways, to pi in {len(c1)} ways', (c2 or c1 or [''])[0])
blocked = [r for r in res if r['full_turn_combos'] == 0 and r['half_turn_combos'] == 0]
print('VERDICT:', 'OBSTRUCTED: an edge angle closes in no way, so the symmetry heptahedron cannot fill space (double precision, TOL 1e-5 rad)'
      if blocked else 'no edge obstruction found: every edge angle can close (the test is necessary only, so filling space stays open)')
json.dump({'vertices': P.tolist(), 'faces': [f for _, f in faces], 'volume': h.volume, 'dihedral': res, 'blocked': len(blocked)},
          open('data/symmetry_heptahedron.json', 'w'), indent=1, default=float)
ok = len(faces) == 7 and abs(60 * h.volume - ConvexHull(V).volume) < 1e-6
print('FINAL ok' if ok else 'FINAL FAIL')
