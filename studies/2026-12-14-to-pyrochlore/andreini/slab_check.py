"""Andreini G3/G4 (elongated, gyroelongated alternated cubic), exact (DICTO 14 Dec 2026): in a one-layer octet slab between
prism layers an octahedron keeps 6 of its 8 face directions (top and bottom faces lie on the slab planes, normals +-n with
n = (1,1,1) the layer normal). Its links to tetrahedra point along the kept face normals. Find every 4-subset of those
directions forming a regular tetrahedron. Control: the full octet octahedron (all 8) must give exactly 2 (the alternating
sets). Tetrahedra in the slab have 3 octahedron links (one face on a slab plane), so cannot join a 4-link split.
With Claude (Anthropic)."""
import itertools
from fractions import Fraction as F
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def regular(vs):
    L = {dot(v, v) for v in vs}; D = {dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(vs, 2)}
    return len(L) == 1 and len(D) == 1 and 3 * next(iter(D)) == 8 * next(iter(L))
N8 = [v for v in itertools.product((-1, 1), repeat=3)]            # octahedron face normals
n = (1, 1, 1); kept = [v for v in N8 if v not in (n, tuple(-x for x in n))]
full = sum(regular(S) for S in itertools.combinations(N8, 4)); slab = sum(regular(S) for S in itertools.combinations(kept, 4))
print('control: full octet octahedron, regular-tetrahedron 4-sets:', full, '(must be 2)')
print('slab octahedron (6 directions), regular-tetrahedron 4-sets:', slab, '(0 = no octahedron can join a split)')
print('FINAL ok' if full == 2 and slab == 0 else 'FINAL FAIL')
