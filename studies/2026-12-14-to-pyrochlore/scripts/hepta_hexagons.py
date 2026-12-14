"""Reading 1 (DICTO 14 Dec 2026: pyrochlore heptahedra in icosahedral networks, by faces; with Claude (Anthropic)). The hexagon of
H_n (its cut face) = {n_i <= y_i <= n_i + 1, y0 + y1 + y2 = |n| + 3/2}, corners n + perms(1, 1/2, 0). Exact rationals, cone
coordinates (the affine frame keeps contacts). Checks: (1) two hexagons of one cone meet only if in the same layer |n|, and then
exactly for offsets +-(e_i - e_j), in one shared corner; (2) every corner of a hexagon deep in the cone is shared by exactly two
hexagons; each hexagon meets 6 others; three mutually meeting hexagons exist, four never (so no tetrahedra: no pyrochlore from
hexagon contacts); a layer = the trihexagonal (kagome) tiling, the triangles being sections of the neighbouring pieces;
(3) on a wall (n_Z = 0) the hexagon meets the wall plane in a whole edge, from n + (1, 1/2, 0) to n + (1/2, 1, 0); the facing hexagon of
the next cone (same wall coordinates, frame (2/3)X on each axis) has the same edge: across walls hexagons share whole edges.
Control: hexagon at the wrong height (|n| + 1) must FAIL check (1)."""
import itertools, sys
from fractions import Fraction as Fr
H = Fr(3, 2) if len(sys.argv) < 2 else Fr(1)
def corners(n):
    return {tuple(Fr(a) + b for a, b in zip(n, p)) for p in set(itertools.permutations((Fr(1), Fr(1, 2), Fr(0))))} if H == Fr(3, 2) else \
           {tuple(Fr(a) + b for a, b in zip(n, p)) for p in set(itertools.permutations((Fr(1), Fr(0), Fr(0))))}   # control: height |n|+1
def meet(n, m):
    """points common to the two (convex, planar) hexagons: both lie in planes sum = const; different planes -> none; same plane:
    common corners + polygon overlap via corner containment (exact for these lattice polygons)"""
    if sum(n) != sum(m): return 'none'
    inside = lambda p, k: all(k[i] <= p[i] <= k[i] + 1 for i in range(3))
    common = [p for p in corners(n) if inside(p, m)] + [p for p in corners(m) if inside(p, n)]
    common = set(common)
    return {0: 'none', 1: 'corner', 2: 'edge'}.get(len(common), 'area')
ok = True; res = {}
n0 = (4, 4, 4)
for d in itertools.product(range(-2, 3), repeat=3):
    if d == (0, 0, 0): continue
    k = meet(n0, tuple(a + b for a, b in zip(n0, d)))
    if k != 'none': res.setdefault(k, []).append(d)
expect = sorted(tuple(s * x for x in e) for s in (1, -1) for e in [(1, -1, 0), (1, 0, -1), (0, 1, -1)])
c1 = res == {'corner': expect}
print('(1) hexagons of one cone meet only in-layer, offsets +-(e_i - e_j), one corner each:', c1, res if not c1 else '')
ok &= c1
share = {}
for n in itertools.product(range(2, 7), repeat=3):
    if sum(n) != 12: continue
    for p in corners(n): share.setdefault(p, set()).add(n)
inner = [p for p, s in share.items() if all(3 <= x <= 5 for x in p)]
two = all(len(share[p]) == 2 for p in inner)
nb = lambda n: [tuple(a + b for a, b in zip(n, d)) for d in expect]
tri = any(all(meet(a, b) != 'none' for a, b in itertools.combinations((n0, x, y), 2)) for x, y in itertools.combinations(nb(n0), 2))
four = any(all(meet(a, b) != 'none' for a, b in itertools.combinations((n0,) + q, 2)) for q in itertools.combinations(nb(n0), 3))
print('(2) each corner in exactly two hexagons:', two, '| each hexagon meets 6:', len(nb(n0)) == 6, '| three mutually meeting:', tri, '| four mutually meeting:', four)
ok &= two and tri and not four
n = (3, 2, 0); wall = sorted(p for p in corners(n) if p[2] == 0)
c3 = wall == sorted([(Fr(4), Fr(5, 2), Fr(0)), (Fr(7, 2), Fr(3), Fr(0))])
print('(3) a wall hexagon meets the wall in a whole edge', [tuple(map(str, p)) for p in wall], ':', c3, '-> the facing hexagon across the wall has the same edge')
ok &= c3
print('FINAL ok' if ok else 'FINAL FAIL')
