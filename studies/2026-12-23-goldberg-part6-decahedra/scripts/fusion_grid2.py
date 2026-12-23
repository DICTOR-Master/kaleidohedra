"""Part VI (23 Dec 2026): (1) 10-IV, two opposite-hand 7-XXVII: grid of members f, H (and 7-XXVII-1, g); (2) 10-II as two
7-XIII: the halves of the ten-of-diamonds by every plane swapped by one of its symmetries, against 7-XIII (F36, 13 edges,
52-26). Purpose: settle whether these joins give ten-faced convex pieces. With Claude (Anthropic)."""
from fractions import Fraction as R
from fusion_grid import grid
from exact_halves import scan, I3
g1 = grid('7-XXVII', [(f, H) for f in (R(1, 16), R(1, 8), R(1, 4), R(3, 8), R(7, 16), R(1, 2)) for H in (R(1, 2), R(1), R(3))])
g2 = grid('7-XXVII-1', [(f, H, g) for f in (R(1, 8), R(1, 4), R(3, 8)) for H in (R(1), R(2)) for g in (R(1, 4), R(1))])
g3 = grid('7-XXIX', [(f, H) for f in (R(1, 16), R(1, 8), R(3, 8), R(1, 2)) for H in (R(1, 2), R(1), R(3))])
TOD = [(1,0,0),(-1,0,0),(0,R(1,2),0),(0,R(-1,2),0),(0,1,1),(0,-1,1),(R(1,2),0,1),(R(-1,2),0,1)]
TOD = [tuple(R(x) for x in p) for p in TOD]
h52, _ = scan('ten-of-diamonds halves against 7-XIII', TOD, I3, '13 52-26')
# reported: no ten-faced union of two 7-XXVII or 7-XXVII-1; the 7-XXIX unions are 1036-64 only; no half of the ten-of-diamonds is 52-26
ok = not g1[1] and not g2[1] and all(k[1] == '18 1036-64' for k in g3[1]) and g3[1] and not h52
print('FINAL ok' if ok else 'FINAL FAIL (an outcome differs from the paper)')
