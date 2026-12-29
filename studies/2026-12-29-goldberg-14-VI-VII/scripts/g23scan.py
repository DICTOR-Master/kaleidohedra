"""Scan of the two Dirichlet families of g23lib: rows against Goldberg's 1979 table (14-II: 0,0,8,0,6,0 / 0,0,0,24 / 36;
14-III: 0,0,6,0,0,8 / 0,0,6,12 / 30) and the volume (must be half the lattice cell: 4 sqrt(c) for 14-II, (sqrt3/2) sqrt(c) for
14-III, in frame units: 4 and 1/... checked as frame volume 4 and 1 x det)."""
import sys
from fractions import Fraction as Fr
import g23lib as M
which = sys.argv[1]
if which == '14III':
    for c in [Fr(1, 20), Fr(1, 10), Fr(1, 6), Fr(1, 4), Fr(1, 3), Fr(2, 5), Fr(1, 2), Fr(3, 5), Fr(2, 3), Fr(3, 4), Fr(1), Fr(3, 2)]:
        r, vol, fs = M.describe('14III', c); print('14-III c =', c, 'row', r, 'frame volume', vol, flush=True)
else:
    for c in [Fr(1, 2), Fr(1), Fr(2)]:
        for s in [Fr(0), Fr(1, 10), Fr(1, 4), Fr(2, 5), Fr(1, 2), Fr(3, 4)]:
            r, vol, fs = M.describe('14II', c, s); print('14-II c =', c, 's =', s, 'row', r, 'frame volume', vol, flush=True)
