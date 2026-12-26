"""Part VII (27 Dec 2026): Goldberg 1981 dodecahedra table (Geom. Dedicata 10, p. 88), rows as printed (read from the page image at
150 dpi). Checks per row: 12 faces; face sides = 2 x edges; vertex degrees = 2 x edges; Euler V - E + F = 2. Then the pencil cube 12-I
rebuilt exactly (cube [-1,1]^3 with square pyramids of height 1 on z = +-1, apex (0,0,+-2), Goldberg's construction) and its face and
vertex counts read off the convex hull. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as F
ROWS = {  # faces 8,7,6,5,4,3 ; vertices of degree 4,3 ; edges
 '12-I': ((0,0,0,0,4,8),(2,8),20), '12-II': ((0,0,4,0,8,0),(2,16),28), '12-II-0': ((0,0,0,0,12,0),(6,8),24),
 '12-III': ((0,0,4,0,8,0),(2,16),28), '12-III-0': ((0,0,0,0,12,0),(6,8),24), '12-IV': ((0,0,0,0,12,0),(6,8),24),
 '12-V': ((0,0,4,0,8,0),(2,16),28), '12-V-0': ((0,0,0,0,12,0),(6,8),24), '12-VI': ((0,0,0,0,12,0),(6,8),24),
 '12-VI-0': ((0,0,0,0,6,6),(9,2),21), '12-VII': ((0,0,4,0,8,0),(2,16),28), '12-VII-0': ((0,0,0,0,12,0),(2,12),24),
 '12-VIII': ((1,0,4,1,5,1),(0,20),30), '12-IX': ((0,0,3,1,3,5),(5,10),25), '12-X': ((0,0,0,0,12,0),(6,8),24),
 '12-X-0': ((0,0,0,0,6,6),(9,2),21)}
bad = []
for k, (f, v, e) in ROWS.items():
    nf = sum(f); sides = sum(n * c for n, c in zip((8,7,6,5,4,3), f)); deg = 4 * v[0] + 3 * v[1]; nv = sum(v)
    errs = [s for s, ok in (('faces', nf == 12), ('sides', sides == 2 * e), ('degrees', deg == 2 * e), ('Euler', nv - e + nf == 2)) if not ok]
    if errs: bad.append(k)
    print(f'{k:9s} faces {nf} sides {sides} (2E {2*e}) degrees {deg} corners {nv}  ' + ('ok' if not errs else 'FAILS ' + ', '.join(errs)))
# pencil cube, exact
P = [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)] + [(0, 0, 2), (0, 0, -2)]
def sub(a, b): return tuple(p - q for p, q in zip(a, b))
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def dot(a, b): return sum(p * q for p, q in zip(a, b))
faces = {}
for a, b, c in itertools.combinations(P, 3):
    n = cr(sub(b, a), sub(c, a))
    if n == (0, 0, 0): continue
    d = dot(n, a); s = [dot(n, p) - d for p in P]
    if all(x <= 0 for x in s) or all(x >= 0 for x in s):
        on = frozenset(p for p, x in zip(P, s) if x == 0); faces[on] = 1
faces = [f for f in faces if not any(f < g for g in faces)]
edges = {frozenset((p, q)) for f in faces for p in f for q in f if p < q and sum(1 for g in faces if p in g and q in g) == 2}
deg = {p: sum(p in e for e in edges) for p in P}
fc = sorted((len(f) for f in faces), reverse=True); dc = sorted(deg.values(), reverse=True)
print('pencil cube built: faces', len(faces), fc, 'edges', len(edges), 'corner degrees', dc)
ok = len(faces) == 12 and len(edges) == 20 and fc.count(4) == 4 and fc.count(3) == 8
print('pencil cube degree-4 corners', dc.count(4), 'degree-3', dc.count(3), '(printed 2, 8)')
print('rows failing a check:', bad)
print('FINAL ok' if ok else 'FINAL FAIL: pencil cube build')
