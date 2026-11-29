# Are the small tetrahedra of the quarter-cubic honeycomb (as in tiling_exact.py) the pyrochlore network? Every vertex of the
# honeycomb should lie in exactly two small tetrahedra (corner-sharing), and the cage (truncated tetrahedron) centres and the small
# tetrahedron centres should form two diamond lattices.
from fractions import Fraction as F
import itertools, collections
fcc = [(a, b, c) for a in range(-8, 9, 2) for b in range(-8, 9, 2) for c in range(-8, 9, 2) if (a + b + c) % 4 == 0]
T = [(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)]
def corner(P, c): return [tuple(F(2, 3) * P[c][i] + F(1, 3) * P[d][i] for i in range(3)) for d in range(4) if d != c]
# small tetrahedra cut from T (all four corners) and from its point reflection through (2,2,2), translated
smalls = []
for S in (T, [tuple(4 - x for x in v) for v in T]):
    for c in range(4):
        tet = [tuple(F(x) for x in S[c])] + corner(S, c)
        for t in fcc:
            smalls.append(frozenset(tuple(v[i] + t[i] for i in range(3)) for v in tet))
smalls = set(smalls)
cnt = collections.Counter(v for s in smalls for v in s)
inside = [v for v in cnt if all(-2 <= x <= 6 for x in v)]
dist = collections.Counter(cnt[v] for v in inside)
print("small tetrahedra:", len(smalls), "; vertices in the middle region by number of small tetrahedra through them:", dict(dist))
ok = set(dist) == {2}
print("FINAL ok" if ok else "FINAL FAIL (not corner-sharing pairs)")
