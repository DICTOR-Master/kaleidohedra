"""Part IV (16 Dec 2026), 8-XXV and 8-XXVI from 7-XXVIII (hexagonal pinwheel, 12 per hexagonal prism) and 7-XXIX (triangular pinwheel, 6
per triangular prism), corners as in Part III gen_pin6.py / gen_pin3.py; Goldberg prints both as F66, 17 edges, 2204-1(10). Same method as
for 8-XXIV below.
Part IV (16 Dec 2026): 8-XXIV = "slices removed from the top and bottom of 7-XXVII ... one-eighth of a square prism" (Goldberg 1981,
Section 7). 7-XXVII from Part III (scripts/gen_pin.py of the Part III study, corners with parameter f, g = 0): one of 8 congruent pieces
of the square prism [-1,1]^2 x [-1,1] (quarter turns about z, half-turn about a horizontal axis). Cut the prism at z = +-h (0 < h < 1):
the 8 pieces stay congruent (the cut planes are carried to each other by the group), so each cut piece fills space with the shorter
prism. Signature (faces by sides, vertices by degree, Goldberg's right-to-left format) for a grid of (f, h); Goldberg prints 8-XXIV as
F66, 17 edges, 2204-1(10). Float survey of the combinatorial types. With Claude (Anthropic)."""
import itertools, numpy as np
from collections import Counter
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
def corners(f, n):
    t = 2 * np.pi / n; c = np.array([1, 0.]); c1 = np.array([np.cos(t), np.sin(t)]); cm = np.array([np.cos(t), -np.sin(t)])
    q1 = c + f * (c1 - c); X = cm + f * (c - cm); q2 = c + f * (cm - c)
    return [(*q1, -1), (*X, -1), (0, 0, 0), (1, 0, 0), (*q2, 1), (1, 0, -1), (0, 0, -1)]   # g = 0: c and O also at z = -1
def sig(V):
    h = ConvexHull(V); F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 7)), set()).update(sm)
    faces = list(F.values()); used = sorted({i for f in faces for i in f})
    edges = {frozenset(e) for f in faces for e in itertools.combinations(f, 2) if sum(1 for g in faces if set(e) <= g) == 2}
    deg = Counter(sum(1 for e in edges if v in e) for v in used); fs = Counter(len(f) for f in faces)
    fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
    return f'F{len(faces)} E{len(edges)} {fmt(fs)}-{fmt(deg)}'
def cut(V, h):
    H = np.r_[ConvexHull(V).equations, [[0, 0, 1, -h], [0, 0, -1, -h]]]
    A, b = H[:, :3], -H[:, 3]
    r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    return np.unique(HalfspaceIntersection(H, r.x[:3]).intersections.round(9), axis=0)
for n, name, gold in ((6, '7-XXVIII', '8-XXV'), (3, '7-XXIX', '8-XXVI')):
  seen = Counter()
  for f in np.linspace(0.05, 0.95, 19):
    V = np.unique(np.array(corners(f, n), float), axis=0)
    base = sig(V)
    for h in np.linspace(0.05, 0.95, 19):
        seen[(base, sig(cut(V, h)))] += 1
  for (b, s), m in sorted(seen.items(), key=lambda t: -t[1]):
    print(f'{name} {b} -> cut at |z| <= h: {s}   ({m} grid points){"   <- Goldberg " + gold if s.endswith("2204-1(10)") and "E17" in s else ""}')
print('survey report (no claim)')
