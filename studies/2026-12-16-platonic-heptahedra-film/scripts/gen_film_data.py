"""Platonic heptahedra film (DICTO 16 Dec 2026), step 2: the film's data. For each regular solid in D·I·C·T·O order: its #126
heptahedra (cone from the centre over each face, the face split at its centre, each cone tetrahedron (O, F, Xa, Xb) cut at F, Xa, Xb by
a third), in a build order (face by face, round each face), each with its three shell vectors a_j = (2/3)(X_j - O) for its cut corners
X_j (shell n = moved by a sum of n of them, as a multiset; checked clean to shell 3 with flips, check_platonic_flips.py), its flip
(point reflection through its parallelepiped centre), and the solid's edges (the ghost outline). Each heptahedron face has a role:
'outer' (on the solid's face), 'pit' (a cut triangle), 'side' (O, F, X: shared with the next cone round the same face) or 'edge'
(O, Xa, Xb: shared with the cone across the solid's edge). Scaled so every solid has the same circumradius 1. Writes film-data.json.
With Claude (Anthropic). Usage: gen_film_data.py OUT.json
20 Dec 2026 CORRECTION (to #126, papers/2026-11-30-dicto-heptahedra): the triangle-faced solids (I, T, O) use the WHOLE face cone
(O, X1, X2, X3), cut at a third: I 20, T 4, O 8 heptahedra; only the cube (24) and dodecahedron (60) split each face at its centre
(O, F, Xa, Xb). These are the bodies of the angle sequence (studies/2026-12-20-heptahedra-angle-sequence, layer2.py). Each face now
also carries its contact class ('c'): 0 = the first contact class met (spoke for C, D; the only class, across the solid's edge, for
I, T, O), 1 = the edge class of C, D; or an open kind 'hex', 'facePit', 'cornerPit' (the app's family rule, family-hepta.js)."""
import sys, json, itertools, numpy as np
from scipy.spatial import ConvexHull
phi = (1 + 5 ** 0.5) / 2
SOL = {'D': np.array(list(itertools.product((1, -1), repeat=3)) + [p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1 / phi, s2 * phi), (s1 / phi, s2 * phi, 0), (s2 * phi, 0, s1 / phi))], float),
       'I': np.array([p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1, s2 * phi), (s1, s2 * phi, 0), (s2 * phi, 0, s1))], float),
       'C': np.array(list(itertools.product((1, -1), repeat=3)), float),
       'T': np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float),
       'O': np.array([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], float)}
def faces_of(V):
    H = ConvexHull(V); groups = {}
    for eq, simp in zip(H.equations, H.simplices): groups.setdefault(tuple(np.round(eq, 6)), set()).update(simp)
    F = []
    for key, idx in groups.items():
        idx = list(idx); n = np.array(key[:3]); c = V[idx].mean(0); u = V[idx[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2((V[i] - c) @ w, (V[i] - c) @ u)); F.append(idx)
    return F
def hepta(O, F, A, B):
    T = [O, F, A, B]; P = {'O': O}
    for nm, x in (('F', 1), ('A', 2), ('B', 3)):
        for nm2, y in (('O', 0), ('F', 1), ('A', 2), ('B', 3)):
            if y != x: P[nm + nm2] = 2 / 3 * T[x] + 1 / 3 * T[y]
    # faces (corner names), roles
    faces = [(['O', 'FO', 'FA', 'AF', 'AO'], 'side'), (['O', 'BO', 'BF', 'FB', 'FO'], 'side'), (['O', 'AO', 'AB', 'BA', 'BO'], 'edge'),
             (['FA', 'FB', 'BF', 'BA', 'AB', 'AF'], 'outer'), (['FO', 'FA', 'FB'], 'pit'), (['AO', 'AF', 'AB'], 'pit'), (['BO', 'BA', 'BF'], 'pit')]
    names = list(P); idx = {n: i for i, n in enumerate(names)}; V = np.array([P[n] for n in names])
    c = V.mean(0); out = []
    for fn, role in faces:
        f = [idx[n] for n in fn]; nrm = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])
        if nrm @ (V[f[0]] - c) < 0: f = f[::-1]
        out.append((f, role))
    return V, out
def flip(V, O, F, A, B):
    a = [(2 / 3) * (X - O) for X in (F, A, B)]; cpar = O + sum(a) / 2; return 2 * cpar - V
data = {'order': list('DICTO'), 'solids': {}}
for nm in 'DICTO':
    V0 = SOL[nm]; V0 = V0 / np.linalg.norm(V0[0]); Fs = faces_of(V0); O = np.zeros(3); pieces = []
    for f in Fs:
        Fc = V0[f].mean(0)
        if len(f) == 3:   # #126: a triangle face is not split; the whole cone (O, X1, X2, X3), cut at a third
            cones = [(V0[f[0]], V0[f[1]], V0[f[2]])]
            roles = ['edge', 'edge', 'edge', 'outer', 'pit', 'pit', 'pit']; cls = [0, 0, 0, 'hex', 'cornerPit', 'cornerPit', 'cornerPit']
        else:
            cones = [(Fc, V0[f[k]], V0[f[(k + 1) % len(f)]]) for k in range(len(f))]
            roles = None; cls = [0, 0, 1, 'hex', 'facePit', 'cornerPit', 'cornerPit']
        for X1, A, B in cones:
            V, faces = hepta(O, X1, A, B)
            pieces.append({'v': np.round(V, 9).tolist(), 'f': [[int(i) for i in x] for x, _ in faces], 'r': roles or [y for _, y in faces], 'c': cls,
                           'a': [np.round((2 / 3) * (X - O), 9).tolist() for X in (X1, A, B)],
                           'flip': np.round(flip(V, O, X1, A, B), 9).tolist()})
    edges = sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in Fs for i in range(len(f))})
    data['solids'][nm] = {'corners': np.round(V0, 9).tolist(), 'edges': [[int(x) for x in e] for e in edges], 'pieces': pieces}
    print(f'{nm}: {len(V0)} corners, {len(Fs)} faces, {len(edges)} edges, {len(pieces)} heptahedra', flush=True)
ok = [len(data['solids'][k]['pieces']) for k in 'DICTO'] == [60, 20, 24, 4, 8]
json.dump(data, open(sys.argv[1], 'w'), separators=(',', ':'))
print('FINAL ok (counts 60, 20, 24, 4, 8)' if ok else 'FINAL FAIL (counts)')
