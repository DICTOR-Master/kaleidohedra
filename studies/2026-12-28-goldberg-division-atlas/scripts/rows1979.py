"""Goldberg 1979 (Geom. Dedicata 8, 491-500), table "Types of Faces and Vertices", read from the page image at 300 dpi (28 Dec 2026):
faces 8,7,6,5,4,3; vertices of degree 6,5,4,3; edges. Arithmetic of each printed row: face count (13, 14 or 16 by the symbol),
sides = 2E, degree sum = 2E, Euler V - E + F = 2. 13-IV is printed with eight face entries (1,0,0,2,2,2,2,4) under six columns:
checked as printed only for the sum. With Claude (Anthropic)."""
R = {'16-I': ((0,0,4,0,0,12),(0,0,12,4),30), '14-I': ((0,0,8,0,6,0),(0,0,0,24),36), '14-II': ((0,0,8,0,6,0),(0,0,0,24),36),
     '14-III': ((0,0,6,0,0,8),(0,0,6,12),30), '14-IV': ((0,0,8,0,6,0),(0,0,0,24),36), '14-V': ((0,0,6,4,4,0),(0,0,0,20),32),
     '14-VI': ((0,0,8,0,6,0),(0,0,0,24),36), '14-VII': ((0,0,6,0,6,2),(0,0,3,18),33), '14-VIII': ((0,0,8,0,6,0),(0,0,0,24),36),
     '13-I': ((0,0,1,10,2,0),(0,0,1,20),32), '13-I-0': ((0,0,0,8,5,0),(0,0,3,16),30), '13-II': ((0,0,2,6,5,0),(0,0,0,10),31),
     '13-III': ((3,0,1,0,3,6),(1,0,0,18),30), '13-III-0': ((0,0,4,0,3,6),(1,0,3,12),27), '13-V': ((1,1,0,2,2,7),(0,0,6,10),27)}
for k, (f, v, e) in R.items():
    nf = int(k.split('-')[0]); F = sum(f); sides = sum(n * c for n, c in zip((8,7,6,5,4,3), f)); deg = sum(n * c for n, c in zip((6,5,4,3), v)); V = sum(v)
    bad = [s for s, ok in (('faces', F == nf), ('sides=2E', sides == 2 * e), ('degrees=2E', deg == 2 * e), ('Euler', V - e + F == 2)) if not ok]
    print(f'{k:9s} F {F} sides {sides} 2E {2*e} degrees {deg} V {V} (Euler wants {e - F + 2})  ' + ('ok' if not bad else 'FAILS ' + ', '.join(bad)))
print('13-IV: eight face entries printed (1,0,0,2,2,2,2,4), sum', sum((1,0,0,2,2,2,2,4)), '; vertices 22 of degree 3, edges 33: degrees', 3*22, '2E', 66, 'Euler', 22 - 33 + 13)
