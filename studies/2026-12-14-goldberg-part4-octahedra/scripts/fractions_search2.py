"""Part IV step 1, version 2 (16 Dec 2026; the first version's blind search over integer normals was too wide). Goldberg's fractions
of known cells, cut by planes through the cell's centre, built from the cell's own points (vertices, edge midpoints, face centres):
n = 2, 4: one or two planes; n = 6: three planes 60 degrees apart about one axis; n = 8: three planes; n = 12: three planes 60 degrees
apart about an axis and the plane perpendicular to it. Keep dissections into n parts that are congruent (same sorted distances and
same signature, mirror images allowed); print signatures in Goldberg's format (faces by sides, vertices by degree, right to left) and
compare with his row. Float search; exact rebuild of each match follows. With Claude (Anthropic)."""
import itertools, numpy as np, os
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
def cell(name):
    if name == 'RD': V = list(itertools.product((1, -1), repeat=3)) + [tuple(s * 2 * (i == j) for j in range(3)) for i in range(3) for s in (1, -1)]
    elif name == 'TO': V = {tuple(a * b for a, b in zip(p, s)) for p in itertools.permutations((0, 1, 2)) for s in itertools.product((1, -1), repeat=3)}
    elif name == 'SQP': V = list(itertools.product((1, -1), (1, -1), (1.5, -1.5)))
    elif name == 'HEXP': V = [(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), z) for k in range(6) for z in (0.8, -0.8)]
    return np.array(list(V), float)
def unit_dirs(vs):
    out = []
    for v in vs:
        n = np.linalg.norm(v)
        if n < 1e-9: continue
        v = v / n
        if not any(abs(abs(v @ w) - 1) < 1e-7 for w in out): out.append(v)
    return out
def faces_of(V):
    h = ConvexHull(V); F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 6)), set()).update(sm)
    return h, [sorted(f) for f in F.values()]
def points(V):
    h, fs = faces_of(V); P = list(V) + [V[f].mean(0) for f in fs]
    for f in fs:
        for a, b in itertools.combinations(f, 2):
            mid = (V[a] + V[b]) / 2
            if sum(1 for g in fs if a in g and b in g) == 2: P.append(mid)
    return P
def region(H0, cuts):
    H = np.r_[H0, [np.r_[-s * p, 0] for s, p in cuts]]
    A = H[:, :3]; b = -H[:, 3]
    r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-6: return None
    return np.unique(HalfspaceIntersection(H, r.x[:3]).intersections.round(8), axis=0)
def sig(V):
    h, faces = faces_of(V); used = sorted({i for f in faces for i in f})
    edges = {frozenset(e) for f in faces for e in itertools.combinations(f, 2) if sum(1 for g in faces if set(e) <= set(g)) == 2}
    fs = [len(f) for f in faces]; deg = [sum(1 for e in edges if v in e) for v in used]
    cnt = lambda xs: [xs.count(k) for k in range(3, max(xs) + 1)]
    fmt = lambda c: ''.join(f'({x})' if x > 9 else str(x) for x in reversed(c))
    D = np.round(np.sort(np.linalg.norm(V[used][:, None] - V[used][None], axis=2).ravel()), 4)
    return fmt(cnt(fs)) + '-' + fmt(cnt(deg)), len(faces), len(edges), round(h.volume, 6), tuple(D)
def plane_sets(C, n):
    P = points(C); N = unit_dirs([np.cross(a, b) for a, b in itertools.combinations(P, 2)]); A = unit_dirs(P)
    if n == 2: yield from ([p] for p in N)
    elif n == 4: yield from (list(c) for c in itertools.combinations(N, 2))
    elif n == 8: yield from (list(c) for c in itertools.combinations(N, 3))
    else:
        for ax in A:
            e1 = np.cross(ax, [1, 0, 0] if abs(ax[0]) < .9 else [0, 1, 0]); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
            starts = [p for p in N if abs(p @ ax) < 1e-7]
            for p in starts:
                t0 = np.arctan2(p @ e2, p @ e1)
                trio = [np.cos(t0 + k * np.pi / 3) * e1 + np.sin(t0 + k * np.pi / 3) * e2 for k in range(3)]
                yield trio + ([ax] if n == 12 else [])
JOBS = [('RD', 4, ['143-36'], '8-XIII'), ('TO', 6, ['1214-28', '440-(12)', '161-28', '341-1(10)'], '8-XVIII, 8-XIX, 8-XXXI (8-XXVII also 1/6 of 14-I)'),
        ('TO', 4, ['1232-1(10)', '1214-28', '1412-(12)'], '8-XV, 8-XVI, 8-XVII'), ('SQP', 8, ['2204-1(10)'], '8-XXIV'),
        ('HEXP', 12, ['2204-1(10)'], '8-XXV'), ('HEXP', 6, ['341-1(10)'], '8-XXVII'), ('HEXP', 4, ['3113-(12)'], '8-XXX')]
allok = True
for name, n, want, sym in JOBS:
    C = cell(name); H0 = ConvexHull(C).equations; found = {}; tried = 0
    for ps in plane_sets(C, n):
        tried += 1
        regs = [R for sg in itertools.product((1, -1), repeat=len(ps)) for R in [region(H0, list(zip(sg, ps)))] if R is not None]
        if len(regs) != n: continue
        S = [sig(R) for R in regs]
        if len(set(S)) != 1: continue
        found.setdefault(S[0][0], (S[0][1], S[0][2], [np.round(p, 3).tolist() for p in ps]))
    hits = [w for w in want if w in found]; miss = [w for w in want if w not in found]
    allok &= not miss
    print(f'{sym}: {name}/{n}, {tried} plane sets; Goldberg rows found {hits}, missing {miss}; all congruent dissections: '
          + '; '.join(f'{s} F{v[0]} E{v[1]} planes {v[2]}' for s, v in found.items()), flush=True)
print('FINAL ok: every printed row found' if allok else 'FINAL: rows missing above (wider plane families or non-central cuts needed)')
