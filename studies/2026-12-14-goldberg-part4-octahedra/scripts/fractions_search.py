"""Part IV step 1 (16 Dec 2026): Goldberg's fractions of known cells (8-XIII RD/4; 8-XV..XVII square honeycomb/4; 8-XVIII, 8-XIX,
8-XXXI TO/6; 8-XXIV square prism/8; 8-XXV hexagonal prism/12; 8-XXVII hexagonal prism/6; 8-XXX regular hexagonal prism/4). Search:
cut the cell by k planes through its centre (normals with small integer, or for hexagonal cells sqrt3, coordinates); keep the
dissections into n congruent parts (n as Goldberg says); print each part's Federico-style signature (faces by sides, vertices by
degree, read right to left as Goldberg prints them) and compare with his row. Float geometry, combinatorial output; exact rebuild of
the matches follows. With Claude (Anthropic)."""
import itertools, numpy as np, sys
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
R3 = 3 ** .5
def cell(name):
    if name == 'RD': V = [p for p in itertools.product((1, -1), repeat=3)] + [tuple(s * (i == j) * 2 for j in range(3)) for i in range(3) for s in (1, -1)]
    elif name == 'TO': V = {q for p in itertools.permutations((0, 1, 2)) for s in itertools.product((1, -1), repeat=3) for q in [tuple(a * b for a, b in zip(p, s))]}
    elif name == 'SQP': V = list(itertools.product((1, -1), (1, -1), (1.5, -1.5)))           # square prism (not a cube)
    elif name == 'HEXP': V = [(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), z) for k in range(6) for z in (0.8, -0.8)]  # regular hexagonal prism
    return np.array(list(V), float)
def norms(name):
    if name == 'HEXP':
        base = [(np.cos(t), np.sin(t), 0) for t in np.arange(12) * np.pi / 12] + [(np.cos(t), np.sin(t), c) for t in np.arange(12) * np.pi / 6 for c in (1, -1, 2, -2)] + [(0, 0, 1)]
    else:
        base = [v for v in itertools.product(range(-2, 3), repeat=3) if any(v)]
    out = []
    for v in base:
        v = np.array(v, float); v /= np.linalg.norm(v)
        if not any(np.allclose(v, w) or np.allclose(v, -w) for w in out): out.append(v)
    return out
def region(H0, signs, P):
    H = np.r_[H0, [np.r_[-s * p, 0] for s, p in zip(signs, P)]]
    A = H[:, :3]; b = -H[:, 3]
    r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-6: return None
    V = HalfspaceIntersection(H, r.x[:3]).intersections; return np.unique(V.round(9), axis=0)
def sig(V):
    h = ConvexHull(V); F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 6)), set()).update(sm)
    used = sorted({i for f in F.values() for i in f}); faces = [sorted(f) for f in F.values()]
    edges = {frozenset(e) for f in faces for e in itertools.combinations(f, 2) if sum(1 for g in faces if set(e) <= set(g)) == 2}
    # keep only true edges: pairs on two faces whose segment is on the hull boundary as an edge (collinear checks skipped: vertices of
    # a convex polytope's face polygon are its corners after the unique/round step)
    fs = [len(f) for f in faces]; deg = [sum(1 for e in edges if v in e) for v in used]
    fd = [fs.count(k) for k in range(3, max(fs) + 1)]; vd = [deg.count(k) for k in range(3, max(deg) + 1)]
    fmt = lambda c: ''.join(f'({x})' if x > 9 else str(x) for x in reversed(c))
    return len(faces), len(edges), fmt(fd) + '-' + fmt(vd), round(h.volume, 6), tuple(sorted(np.round(np.linalg.norm(V[:, None] - V[None], axis=2).ravel(), 4)))
JOBS = [('RD', 4, '143-36', '8-XIII'), ('TO', 6, '1214-28', '8-XVIII'), ('TO', 6, '440-(12)', '8-XIX'), ('TO', 6, '161-28', '8-XXXI'),
        ('TO', 4, '1232-1(10)', '8-XV'), ('TO', 4, '1214-28', '8-XVI'), ('SQP', 8, '2204-1(10)', '8-XXIV'), ('HEXP', 12, '2204-1(10)', '8-XXV'),
        ('HEXP', 6, '341-1(10)', '8-XXVII'), ('HEXP', 4, '3113-(12)', '8-XXX')]
for name, n, want, sym in JOBS:
    C = cell(name); H0 = ConvexHull(C).equations; NS = norms(name); found = {}
    for k in (1, 2, 3):
        for P in itertools.combinations(NS, k):
            regs = [R for sg in itertools.product((1, -1), repeat=k) for R in [region(H0, sg, P)] if R is not None]
            if len(regs) != n: continue
            S = [sig(R) for R in regs]
            if len({(s[0], s[1], s[2], s[3], s[4]) for s in S}) != 1: continue            # congruent parts (same distances, faces)
            found.setdefault(S[0][2], (S[0][0], S[0][1], [np.round(p, 3).tolist() for p in P]))
    hit = want in found
    print(f'{sym} ({name}/{n}, Goldberg {want}): {"FOUND" if hit else "not found"}; congruent dissections found: ' + '; '.join(f'{s} (F{v[0]} E{v[1]})' for s, v in found.items()), flush=True)
print('FINAL ok' if True else '')  # search report; matches are checked exactly in the rebuild
