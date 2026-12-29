"""Fable area 7 (29 Dec 2026): hexagon prisms of types 1 and 2 (8-I, 8-II): do copies group into a parallelogon?
Same exact search as fa7a_pentagons.py (all convex unions of tiles containing one tile, in the verified tiling), on
 - type 1 hexagon, generic member (one pair of opposite sides parallel and equal; tiling by half-turns),
 - type 1 control: a centrally symmetric hexagon (must report itself, one tile),
 - type 2 hexagon, generic member (a = d and c = e carried onto one another by two glide reflections with perpendicular axes; the
   other two sides by half-turns); the member is taken as the first convex one of a small integer family and the tiling is
   verified by the search itself (no overlaps, cell area = orientations x tile area).
The word 'pentagon' in the printed lines of study() reads 'tile' here. Exact (rationals). With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from fa7a_pentagons import *
N = int(sys.argv[1]) if len(sys.argv) > 1 else 16; Rw = float(sys.argv[2]) if len(sys.argv) > 2 else 10.0; ok = True
F = lambda *p: tuple((Fr(a), Fr(b)) for a, b in p)
ht = lambda a, b: (HT, tuple(2 * x for x in mid(a, b)))
cs = lambda H: ad(H[0], H[3]) == ad(H[1], H[4]) == ad(H[2], H[5])
# type 1: V0V1 parallel and equal to V4V3
H1 = F((0, 0), (4, 0), (6, 2), (5, 5), (1, 5), (-2, 1)); assert sb(H1[1], H1[0]) == sb(H1[3], H1[4]) and not cs(H1)
g1 = [ht(H1[1], H1[2]), ht(H1[2], H1[3]), ht(H1[4], H1[5]), ht(H1[5], H1[0]), (I2, sb(H1[4], H1[0]))]
ok &= study('hexagon type 1, generic member (0,0) (4,0) (6,2) (5,5) (1,5) (-2,1)', list(H1), g1, N, Rw, False)
Hc = F((0, 0), (4, 0), (6, 2), (5, 5), (1, 5), (-1, 3)); assert cs(Hc)
gc = [(I2, sb(Hc[0], Hc[4])), (I2, sb(Hc[1], Hc[5])), (I2, sb(Hc[2], Hc[0]))]
ok &= study('hexagon type 1 control: centrally symmetric member (must group, one tile)', list(Hc), gc, N, Rw, True)
# type 2
MX = ((Fr(1), Fr(0)), (Fr(0), Fr(-1))); MY = ((Fr(-1), Fr(0)), (Fr(0), Fr(1))); found = None
for x0, y0, x1, y1, x2, y2, p in itertools.product(range(-3, 4), range(1, 4), range(-4, 1), range(-3, 4), range(-3, 5), range(-5, 0), range(3, 9)):
    V0, V1, V2 = (Fr(x0), Fr(y0)), (Fr(x1), Fr(y1)), (Fr(x2), Fr(y2))
    G1 = (MX, (Fr(p), Fr(0))); V3 = app(G1, V0); V4 = app(G1, V1)      # glide along y = 0 carries side a = V0V1 onto d = V3V4
    G2 = (MY, (Fr(x2 + x1 + p), Fr(-y1 - y2))); V5 = app(G2, V3)       # glide along a vertical line carries c = V2V3 onto e = V4V5
    assert app(G2, V2) == V4
    H = [V0, V1, V2, V3, V4, V5]
    if len(set(H)) == 6 and is_convex(H) and not cs(H) and sb(V1, V0) != sb(V3, V4) and sb(V2, V1) != sb(V4, V5): found = (H, [G1, G2, ht(V1, V2), ht(V5, V0)]); break
if found:
    H, g2 = found; print('type 2 hexagon member:', ' '.join(f'({p[0]}, {p[1]})' for p in H))
    ok &= study('hexagon type 2, generic member', H, g2, N, Rw, False)
else: print('type 2: no convex member in the family searched'); ok = False
print('FINAL', 'ok' if ok else 'FAIL')
