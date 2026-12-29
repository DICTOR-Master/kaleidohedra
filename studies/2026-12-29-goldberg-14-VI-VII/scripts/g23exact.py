"""Exact checks of the 14-II and 14-III Dirichlet regions (g23lib) over their parameter ranges, and the corner lists of the members
read from Goldberg's Plate 1 (29 Dec 2026). Per member: Goldberg's row, volume = half the lattice cell (two cells per period: the
cell and its flip / point reflection), the set of sites that give faces (constant over the range = one combinatorial family), and
completeness (g23lib.cell asserts every site within twice the farthest corner is in the window).
14-II: frame metric c = 1 (the bcc arrangement with the second class shifted by -s along the axis), 0 < s < 1; the axial stretch nu
is a linear image (not part of the frame cell). 14-III: hcp, 0 < c < 1/3; the axial scale k likewise.
Usage: g23exact.py 14II | 14III | corners. With Claude (Anthropic)."""
import sys
from fractions import Fraction as Fr
import g23lib as M, g14lib as L
ROW = {'14II': ((0, 0, 8, 0, 6, 0), (0, 0, 0, 24), 36), '14III': ((0, 0, 6, 0, 0, 8), (0, 0, 6, 12), 30)}
HALF = {'14II': Fr(4), '14III': Fr(1)}            # frame volume of half the lattice cell: det (2,0,0),(0,2,0),(0,0,2) / 2; det of (1,0,0),(0,1,0),(0,0,2) / 2
def lab(kind, p, s):   # the site's label: its layer index (the 14-II second class sits at 2m + 1 - s)
    return (p[0], p[1], p[2] + s) if kind == "14II" and p[0].denominator == 1 and p[0] % 2 == 1 else p
def check(kind, c, s):
    Vs, F, H, t = M.cell(kind, c, s); r = L.row(Vs, F); v = L.volume(Vs, F); fs = frozenset(lab(kind, H[m][2], s) for m in F)
    return r == ROW[kind] and v == HALF[kind], r, v, fs, Vs
arg = sys.argv[1]
if arg in ('14II', '14III'):
    grid = [(Fr(1), Fr(k, 20)) for k in range(1, 20)] if arg == '14II' else [(Fr(k, 100), Fr(0)) for k in (2, 5, 10, 15, 17, 20, 25, 30, 33)] + [(Fr(7, 40), Fr(0))]
    sets = set(); ok = True
    for c, s in grid:
        good, r, v, fs, Vs = check(arg, c, s); sets.add(fs); ok &= good
        print(arg, 'c', c, 's', s, 'row', r, 'volume', v, 'ok' if good else 'FAIL', flush=True)
    print(arg, 'facet site sets over the grid:', len(sets), '(1 = one family)')
    print('FINAL', 'ok' if ok and len(sets) == 1 else 'FAIL')
else:
    # members read from Plate 1: 14-II s = 9/20 (the picture shows it turned over: s = -9/20 is the same solid), nu = 3/2;
    # 14-III c = 7/40, k = 4/5. Corners in the frame; the true picture: 14-II (x, y, nu z); 14-III (u + v/2, (sqrt3/2) v, k w).
    allgood = True
    for kind, c, s, tag in (('14II', Fr(1), Fr(9, 20), '14-II s = 9/20 (frame; nu = 3/2 scales z)'), ('14III', Fr(7, 40), Fr(0), '14-III c = 7/40 (frame; k = 4/5 scales w)')):
        good, r, v, fs, Vs = check(kind, c, s); allgood &= good
        print('#', tag, 'row', r, 'volume', v, 'ok' if good else 'FAIL'); print('# facet sites:', sorted(fs))
        for p in sorted(Vs): print(kind, *p)
    print('FINAL ok' if allgood else 'FINAL FAIL')
