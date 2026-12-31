"""Compare KKPR Table 3 (59 sporadic tetrahedra, from the paper text) with their data file, as sets of
angle multisets normalised to reduced fractions of pi (so different N or row orders do not matter)."""
import sys, os
sys.path.insert(0, os.path.expanduser('~/octconv/scripts'))
from fractions import Fraction as F
import rational as R
T = R.parse_table(sys.argv[1]); D = R.parse_data(sys.argv[2])
norm = lambda N, a: tuple(sorted(F(x, N) for x in a))
tk = [norm(N, a) for N, a in T]; dk = [norm(r[0], r[1:]) for r in D]
print('table rows', len(tk), 'distinct', len(set(tk)), '| data rows', len(dk), 'distinct', len(set(dk)))
print('table not in data:', [t for t in set(tk) if t not in set(dk)])
print('data not in table:', len([d for d in set(dk) if d not in set(tk)]))
for d in sorted(set(dk) - set(tk))[:20]: print('   ', [str(x) for x in d])
from collections import Counter
c = Counter(dk); print('data duplicates (same multiset, several rows):', sum(v - 1 for v in c.values() if v > 1))
# tighter: full arrangement up to relabelling the four vertices (S4 acting on edges 12,13,14,23,24,34)
import itertools
E = [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
def canon(N, a):
    v = [F(x, N) for x in a]; best = None
    for p in itertools.permutations(range(4)):
        w = tuple(v[E.index(tuple(sorted((p[i], p[j]))))] for i, j in E)
        if best is None or w < best: best = w
    return best
tc = [canon(N, a) for N, a in T]; dc = [canon(r[0], r[1:]) for r in D]
print('ARRANGEMENTS up to vertex relabelling: table distinct', len(set(tc)), 'of', len(tc), '| data distinct', len(set(dc)), 'of', len(dc))
print('table arrangements not in data:', len(set(tc) - set(dc)), '| data arrangements not in table:', len(set(dc) - set(tc)))
for x in sorted(set(dc) - set(tc)): print('   data only:', [str(y) for y in x])
for x in sorted(set(tc) - set(dc)): print('   table only:', [str(y) for y in x])
# KKPR's own order is (a12, a34, a13, a24, a14, a23) (as rational.gram_zero reads it); try it for both sources
EK = [(0, 1), (2, 3), (0, 2), (1, 3), (0, 3), (1, 2)]
def canonK(N, a, order):
    v = dict(zip(order, [F(x, N) for x in a])); best = None
    for p in itertools.permutations(range(4)):
        w = tuple(v[tuple(sorted((p[i], p[j])))] for i, j in EK)
        if best is None or w < best: best = w
    return best
tK = [canonK(N, a, EK) for N, a in T]
for nm, order in (('KKPR order', EK), ('lexicographic order', E)):
    dK = [canonK(r[0], r[1:], order) for r in D]
    print('table (KKPR order) vs data (%s): table distinct %d | data distinct %d | table not in data %d | data not in table %d'
          % (nm, len(set(tK)), len(set(dK)), len(set(tK) - set(dK)), len(set(dK) - set(tK))))
