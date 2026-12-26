"""8-XXXVI built from the drawing by lifting (Sugihara's method, 27 Dec 2026): the drawn points keep their positions (1981 p. 335,
200 dpi page px), a face structure is fixed, and the depths z must make every face planar: for a face with k >= 4 corners,
k - 3 linear equations in z. The solutions form a linear space (it contains the affine gauge z -> z + a x + b y + c). Random
points of it are lifted and their convex hull compared with the face structure (faces as corner sets), visibility too
(solid lines seen, dashed T1-H1, T2-H2 hidden, viewer at +z). Structures: LITERAL = the drawing as read (9 faces, 12 corners,
19 edges: top hexagon, the edge-on cut ML A M1 M2 D MR H2 H1, triangles L A M1, L ML A, R M2 D, R D MR, quadrilaterals L T1 H1 ML,
T1 T2 H2 H1, T2 R MR H2); NOAD = without A, D (the diagonal half, Goldberg's 7-XI). Usage: x36z_sugihara.py. With Claude (Anthropic)."""
import numpy as np
from scipy.spatial import ConvexHull
from collections import Counter
P2 = {'L': (700, 494), 'T1': (755, 437.5), 'T2': (857.5, 437.5), 'R': (914, 492.5), 'ML': (700, 551), 'A': (715, 551),
      'M1': (752.5, 551), 'M2': (860, 551), 'D': (897.5, 551), 'MR': (914, 551), 'H1': (752.5, 551), 'H2': (860, 551)}
S = {'LITERAL': ['L T1 T2 R M2 M1', 'ML A M1 M2 D MR H2 H1', 'L A M1', 'L ML A', 'R M2 D', 'R D MR', 'L T1 H1 ML', 'T1 T2 H2 H1', 'T2 R MR H2'],
     'NOAD': ['L T1 T2 R M2 M1', 'ML M1 M2 MR H2 H1', 'L ML M1', 'R M2 MR', 'L T1 H1 ML', 'T1 T2 H2 H1', 'T2 R MR H2']}
rng = np.random.default_rng(1)
HITS = {}
for sname, faces in S.items():
    faces = [f.split() for f in faces]; names = sorted({n for f in faces for n in f}); ix = {n: i for i, n in enumerate(names)}
    rows = []
    for f in faces:
        if all(P2[n][1] == 551 for n in f): continue          # the edge-on cut: planar for every z (vertical plane y = 551)
        for j in f[3:]:
            r = np.zeros(len(names)); q = [f[0], f[1], f[2], j]
            M = np.array([[P2[n][0], P2[n][1], 1.0] for n in q])
            for k, n in enumerate(q):                             # det [x y z 1] expanded along the z column
                minor = np.delete(M, k, axis=0); r[ix[n]] += (-1) ** (k + 2) * np.linalg.det(minor)
            rows.append(r)
    A = np.array(rows); _, sv, Vt = np.linalg.svd(A); rank = int((sv > 1e-6 * sv[0]).sum()); N = Vt[rank:]
    want = {frozenset(f) for f in faces}; hits = 0; seen = Counter()
    for _ in range(20000):
        z = rng.normal(size=len(N)) @ N * 200
        X = np.array([[P2[n][0], P2[n][1], z[ix[n]]] for n in names])
        if abs(z[ix['H1']] - z[ix['M1']]) < 1: continue
        try: h = ConvexHull(X)
        except Exception: continue
        pl = {}
        for eq, s in zip(h.equations, h.simplices):
            k = tuple(np.round(eq / np.linalg.norm(eq[:3]), 5)); pl.setdefault(k, [set(), eq]); pl[k][0].update(s)
        got = {frozenset(names[i] for i in v[0]) for v in pl.values()}
        seen[len(got)] += 1
        if got == want:
            nz = {frozenset(names[i] for i in v[0]): v[1][2] for v in pl.values()}
            ok_vis = all(nz[f] < 0 for f in want if {'T1', 'H1'} <= f) or all(nz[f] > 0 for f in want if {'T1', 'H1'} <= f)
            hits += ok_vis
    HITS[sname] = hits
    print(f'{sname}: {len(faces)} faces, {len(names)} corners; planarity equations {len(rows)}, rank {rank}, solution space dim {len(N)} (3 = affine gauge only); lifts with exactly this face structure: {hits} of 20000')
print('FINAL ok' if HITS.get('NOAD', 0) > 0 else 'FINAL FAIL: control 7-XI (NOAD) did not lift')   # control: the known half must lift
