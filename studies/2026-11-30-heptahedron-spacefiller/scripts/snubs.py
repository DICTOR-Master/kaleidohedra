# The two snub Archimedean solids with DICTO Heptahedra (1 Dec 2026, DICTO "why aren't snub Archimedean solids included ...
# yes add the snubs on compute machine"; with Claude (Anthropic)). Vertices: the orbit of one point under the rotation group
# (O for the snub cube, I for the snub dodecahedron), the point chosen so that all edges are equal (least squares). Checks:
# 24 / 60 vertices, all edges equal, faces 32 triangles + 6 squares / 80 triangles + 12 pentagons, chirality (the mirror image is
# not a rotation of it). Pieces: triangle pyramids from the centre, squares/pentagons split through the face centre (as for the
# other Archimedean solids), each cut at its three outer corners by a third. Reported: piece shapes (kept corner fixed, mirror
# images as one) and whether each has a mirror plane; which are already in the piece table; body / convex hull; pits covered
# without overlap (shell 1) and shells to DEPTH with counts (d+1)(d+2)/2 x body and no overlaps (LP on near pairs).
# Usage: snubs.py DEPTH
import sys, itertools, json, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import least_squares, linprog
DEPTH = int(sys.argv[1]) if len(sys.argv) > 1 else 2
P = (1 + 5 ** 0.5) / 2
def group(gens):
    G = [np.eye(3)]; frontier = [np.eye(3)]
    while frontier:
        nf = []
        for A in frontier:
            for g in gens:
                B = g @ A
                if not any(np.allclose(B, C) for C in G): G.append(B); nf.append(B)
        frontier = nf
    return G
def rot(axis, ang):
    a = np.array(axis, float); a /= np.linalg.norm(a); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K
GO = group([rot((0, 0, 1), np.pi / 2), rot((1, 1, 1), 2 * np.pi / 3)])
GI = group([rot((0, 1, P), 2 * np.pi / 5), rot((1, 1, 1), 2 * np.pi / 3)])
def edges_of(V):
    h = ConvexHull(V); E = set()
    for s in h.simplices:
        for i, j in itertools.combinations(sorted(s), 2): E.add((i, j))
    return h, E
def solve(G, p0, nfaces):
    def res(p):
        V = np.array([g @ p for g in G]); d = np.linalg.norm(V[:, None] - V[None], axis=2); d[d < 1e-9] = 9e9
        m = np.sort(d, axis=1)[:, :5]           # five equal edges at each vertex of a snub
        return (m - 1).ravel()
    p = least_squares(res, p0, xtol=1e-15, ftol=1e-15, gtol=1e-15).x
    V = np.array([g @ p for g in G]); h = ConvexHull(V)
    fac = {}
    for s, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 7)), set()).update(s)
    sides = sorted(len(v) for v in fac.values())
    d = np.linalg.norm(V[:, None] - V[None], axis=2); d[d < 1e-9] = 9e9; e5 = np.sort(d, axis=1)[:, :5]
    return V, fac, sides, float(np.abs(e5 - 1).max())
out = {}; ok = True
for name, G, p0, want in (('snub cube', GO, np.array([0.3, 0.55, 1.15]), {3: 32, 4: 6}), ('snub dodecahedron', GI, np.array([0.4, 0.8, 2.1]), {3: 80, 5: 12})):
    best = None
    for trial in range(40):
        rng = np.random.default_rng(trial); V, fac, sides, err = solve(G, p0 + rng.normal(scale=0.3, size=3), want)
        cnt = {k: sides.count(k) for k in set(sides)}
        if cnt == want and err < 1e-9: best = (V, fac); break
    if best is None: print(name, "NOT FOUND"); ok = False; continue
    V, fac = best
    chiral = not any(np.allclose(sorted(map(tuple, np.round(V * np.array([-1, 1, 1]) @ g.T, 6))), sorted(map(tuple, np.round(V, 6)))) for g in G)
    print(f"{name}: {len(V)} vertices, faces {dict(sorted({k: list(map(len, fac.values())).count(k) for k in (3, 4, 5)}.items()))}, all edges equal (max dev < 1e-9), chiral: {chiral}", flush=True)
    ok &= chiral and len(V) == (24 if 'cube' in name else 60)
    out[name] = (V, fac)
np.save('/tmp/snubs_vertices.npy', np.array([out[n][0] for n in out], dtype=object), allow_pickle=True)
# pieces
def tkey(T):
    T = [np.array(x, float) for x in T]; best = None
    for p in itertools.permutations((1, 2, 3)):
        Q = [T[0]] + [T[i] for i in p]; e = [np.linalg.norm(Q[i] - Q[j]) for i, j in itertools.combinations(range(4), 2)]; m = max(e)
        k = tuple(round(x / m, 6) for x in e); best = k if best is None or k < best else best
    return best
def has_mirror(T):
    # a mirror of the piece fixes O and swaps two outer corners (or fixes all three): equal edge pairs from O and to the third
    O, A, B, C = [np.array(x, float) for x in T]; L = lambda x, y: np.linalg.norm(x - y)
    for X, Y, Z in ((A, B, C), (B, C, A), (C, A, B)):
        if abs(L(O, X) - L(O, Y)) < 1e-7 and abs(L(Z, X) - L(Z, Y)) < 1e-7: return True
    return False
TAB = json.load(open('/tmp/piece_table.json')) if len(sys.argv) > 2 else []
known = {tuple(r['edges_over_longest']): f"{r['group']} {r['solid']} ({r['source']})" for r in TAB}
cut = lambda T: np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def ov(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); nn = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], nn], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
for name, (V, fac) in out.items():
    O = np.zeros(3); tets = []; kinds = []
    L = min(np.linalg.norm(V[i] - V[j]) for i, j in itertools.combinations(range(len(V)), 2))
    for vs in fac.values():
        vs = sorted(vs)
        if len(vs) == 3: tets.append([O] + [V[i] for i in vs]); kinds.append('triangle')
        else:
            C = V[vs].mean(0)
            for i, j in itertools.combinations(vs, 2):
                if abs(np.linalg.norm(V[i] - V[j]) - L) < 1e-7: tets.append([O, C, V[i], V[j]]); kinds.append({4: 'square', 5: 'pentagon'}[len(vs)])
    shapes = {}
    for T, kd in zip(tets, kinds): shapes.setdefault(tkey(T), [kd, 0, has_mirror(T)])[1] += 1
    print(f"{name}: {len(tets)} pieces, {len(shapes)} heptahedron shapes:", flush=True)
    for k, (kd, n, mir) in shapes.items():
        print(f"   {kd:9s} x{n:3d}  edges/longest {', '.join(f'{x:.4f}' for x in k)}  mirror plane: {mir}  {'SHARED with ' + known[k] if k in known else 'not in the table'}", flush=True)
    vol = sum(abs(np.linalg.det(np.array([T[1], T[2], T[3]]))) / 6 for T in tets) * 8 / 9
    hull = ConvexHull(np.vstack([cut(T) for T in tets])).volume
    print(f"   body / convex hull {100 * vol / hull:.3f}%", flush=True)
    # shells
    key = lambda i, t: (i, tuple(np.round(t, 7)))
    lay = [[(i, np.zeros(3)) for i in range(len(tets))]]; have = {key(*p) for p in lay[0]}
    for d in range(1, DEPTH + 1):
        nx = {}
        for i, t in lay[-1]:
            for m in (1, 2, 3):
                u = t + 2 / 3 * (tets[i][m] - tets[i][0]); kk = key(i, u)
                if kk not in have and kk not in nx: nx[kk] = (i, u)
        have |= set(nx); lay.append(list(nx.values()))
        exp = (d + 1) * (d + 2) // 2 * len(tets); good = len(nx) == exp; ok &= good
        G_ = [cut(tets[i]) + t for i, t in nx.values()]; prev = [cut(tets[i]) + t for Lr in lay[:-1] for i, t in Lr]
        cen = np.array([g.mean(0) for g in G_]); pc = np.array([g.mean(0) for g in prev]); rad = max(np.linalg.norm(g - g.mean(0), axis=1).max() for g in G_) * 2.05
        worst = 0.0; npairs = 0
        for a in range(len(G_)):
            for b in list(range(a + 1, len(G_))):
                if np.linalg.norm(cen[a] - cen[b]) < rad: npairs += 1; worst = max(worst, ov(G_[a], G_[b]))
            for b in np.nonzero(np.linalg.norm(pc - cen[a], axis=1) < rad)[0]:
                npairs += 1; worst = max(worst, ov(G_[a], prev[b]))
        ok &= worst < 1e-7
        print(f"   shell {d}: {len(nx)} pieces (expected {exp}); {npairs} near pairs, largest overlap {worst:.1e}", flush=True)
print("FINAL ok" if ok else "FINAL FAIL")
