"""Part IV (16 Dec 2026): 8-XXIV = "slices removed from the top and bottom of 7-XXVII ... one-eighth of a square prism" (Goldberg 1981,
Section 7). 7-XXVII from Part III (scripts/gen_pin.py of the Part III study, corners with parameter f, g = 0): one of 8 congruent pieces
of the square prism [-1,1]^2 x [-1,1] (quarter turns about z, half-turn about a horizontal axis). Cut the prism at z = +-h (0 < h < 1):
the 8 pieces stay congruent (the cut planes are carried to each other by the group), so each cut piece fills space with the shorter
prism. Signature (faces by sides, vertices by degree, Goldberg's right-to-left format) for a grid of (f, h); Goldberg prints 8-XXIV as
F66, 17 edges, 2204-1(10). Float survey of the combinatorial types. With Claude (Anthropic)."""
import itertools, numpy as np
from collections import Counter
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
def corners(f, g=0.0):
    return [(1 - 2*f, 1, -1), (1, 2*f - 1, -1), (0, 0, 0), (1, 1, 0), (1, 1 - 2*f, 1),
            (1, 1, -1 - g), (1 - 2*f, 1, -1 - g), (1, 2*f - 1, -1 - g), (0, 0, -1 - g)]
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
seen = Counter()
for f in np.linspace(0.05, 0.95, 19):
    V = np.unique(np.array(corners(f), float), axis=0)
    base = sig(V)
    for h in np.linspace(0.05, 0.95, 19):
        seen[(base, sig(cut(V, h)))] += 1
for (b, s), n in sorted(seen.items(), key=lambda t: -t[1]):
    print(f'7-XXVII {b} -> cut at |z| <= h: {s}   ({n} grid points){"   <- Goldberg 8-XXIV" if s.endswith("2204-1(10)") and "E17" in s else ""}')
print('survey report (no claim)')
