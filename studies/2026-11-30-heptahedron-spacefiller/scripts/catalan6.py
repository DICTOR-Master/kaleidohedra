# The six Catalan solids without triangle faces, from DICTO Heptahedra (1 Dec 2026, DICTO "Catalan solids all? ... yes add the
# other 6 Catalans"; with Claude (Anthropic)). Each is the polar of an Archimedean solid (cuboctahedron, icosidodecahedron,
# rhombicuboctahedron, rhombicosidodecahedron, snub cube, snub dodecahedron): faces on the planes v . x = 1. A face is split
# through its point of contact with the insphere, F = v / |v|^2 (the foot of the perpendicular from the centre), into one
# tetrahedron (centre, F, edge) per edge, each cut at its three outer corners by a third. Reported per solid: faces, pieces, piece
# shapes (kept corner fixed, mirror images as one) with mirror planes and whether already in the piece table, body / convex hull,
# shell 1 (pits covered) counts and overlaps (LP on near pairs). Saves the tetrahedra to /tmp/catalan6_tets.pkl.
import sys, itertools, json, pickle, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
A = open('archimedean11.py').read(); exec(A[:A.index('allok = True; summary')])
SN = np.load('/tmp/snubs_vertices.npy', allow_pickle=True)
SRC = {'rhombic dodecahedron': np.array(sorted(ARCH11['cuboctahedron'])), 'rhombic triacontahedron': np.array(sorted(ARCH11['icosidodecahedron'])),
       'deltoidal icositetrahedron': np.array(sorted(ARCH11['rhombicuboctahedron'])), 'deltoidal hexecontahedron': np.array(sorted(ARCH11['rhombicosidodecahedron'])),
       'pentagonal icositetrahedron': np.array(SN[0], float), 'pentagonal hexecontahedron': np.array(SN[1], float)}
TAB = json.load(open('/tmp/piece_table.json')); known = {tuple(r['edges_over_longest']): f"{r['group']} {r['solid']}" for r in TAB}
def tkey(T):
    T = [np.array(x, float) for x in T]; best = None
    for p in itertools.permutations((1, 2, 3)):
        Q = [T[0]] + [T[i] for i in p]; e = [np.linalg.norm(Q[i] - Q[j]) for i, j in itertools.combinations(range(4), 2)]; m = max(e)
        k = tuple(round(x / m, 6) for x in e); best = k if best is None or k < best else best
    return best
def has_mirror(T):
    O, A_, B, C = [np.array(x, float) for x in T]; L = lambda x, y: np.linalg.norm(x - y)
    return any(abs(L(O, X) - L(O, Y)) < 1e-7 and abs(L(Z, X) - L(Z, Y)) < 1e-7 for X, Y, Z in ((A_, B, C), (B, C, A_), (C, A_, B)))
cut = lambda T: np.array([T[0]] + [2 / 3 * np.array(T[x]) + 1 / 3 * np.array(T[y]) for x in (1, 2, 3) for y in range(4) if y != x])
def ov(A_, B):
    Eq = np.vstack([ConvexHull(A_).equations, ConvexHull(B).equations]); nn = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], nn], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
ok = True; store = {}
for name, V in SRC.items():
    Vn = V / np.abs(V).max()
    D = HalfspaceIntersection(np.c_[Vn, -np.ones(len(Vn))], np.zeros(3)).intersections
    D = np.array([p for i, p in enumerate(D) if all(np.linalg.norm(p - q) > 1e-9 for q in D[:i])])
    h = ConvexHull(D); O = np.zeros(3); tets = []; kinds = {}
    for v in Vn:                                         # face of the polar on v . x = 1
        idx = [i for i in range(len(D)) if abs(D[i] @ v - 1) < 1e-7]
        F = v / (v @ v)
        pts = D[idx]; c = pts.mean(0); n = v / np.linalg.norm(v); e1 = pts[0] - c; e1 -= (e1 @ n) * n; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
        order = [idx[t] for t in np.argsort([np.arctan2((D[i] - c) @ e2, (D[i] - c) @ e1) for i in idx])]
        kinds[len(order)] = kinds.get(len(order), 0) + 1
        for a, b in zip(order, order[1:] + order[:1]): tets.append([O, F, D[a], D[b]])
    shapes = {}
    for T in tets: shapes.setdefault(tkey(T), [0, has_mirror(T)])[0] += 1
    body = sum(abs(np.linalg.det(np.array([T[1], T[2], T[3]]))) / 6 for T in tets) * 8 / 9
    hull = ConvexHull(np.vstack([cut(T) for T in tets])).volume
    print(f"{name}: {len(D)} vertices, faces {kinds}, {len(tets)} pieces, {len(shapes)} shapes, body / hull {100 * body / hull:.3f}%", flush=True)
    for k, (n_, mir) in shapes.items():
        print(f"   x{n_:3d}  edges/longest {', '.join(f'{x:.4f}' for x in k)}  mirror plane: {mir}  {'SHARED with ' + known[k] if k in known else 'not in the table'}", flush=True)
    sh1 = [cut(T) + 2 / 3 * (np.array(T[m]) - np.array(T[0])) for T in tets for m in (1, 2, 3)]
    keys = {tuple(np.round(g.ravel(), 7)) for g in sh1}
    allp = [cut(T) for T in tets] + sh1; cen = np.array([g.mean(0) for g in allp]); rad = max(np.linalg.norm(g - g.mean(0), axis=1).max() for g in allp) * 2.05
    worst = 0.0; npairs = 0
    for a in range(len(tets), len(allp)):
        for b in np.nonzero(np.linalg.norm(cen - cen[a], axis=1) < rad)[0]:
            if b < a: npairs += 1; worst = max(worst, ov(allp[a], allp[b]))
    good = len(keys) == 3 * len(tets) and worst < 1e-7; ok &= good
    print(f"   shell 1: {len(keys)} pieces (expected {3 * len(tets)}), {npairs} near pairs, largest overlap {worst:.1e}", flush=True)
    store[name] = tets
pickle.dump(store, open('/tmp/catalan6_tets.pkl', 'wb'))
print("FINAL ok" if ok else "FINAL FAIL")
