"""Halves of the rebuilt 13-I / 13-I-0 (25 Dec 2026). Goldberg 1982: "The space-filler 13-I is divided into two congruent parts
in two ways, designated by 9-XV and 9-XVI" (13-I-0: 9-XIII, 9-XIV). The cell's symmetries: the vertical mirror x + y = 1/2,
the horizontal mirror z = 0, and their product, the half-turn about the line x + y = 1/2, z = 0. Cut by each mirror plane
and by planes through the 2-fold axis (angle scan); report the signatures of the halves and whether the two halves are
congruent (equal signatures and volumes; the symmetry swaps them). Usage: halves13b.py a_num a_den h2_num h2_den
With Claude (Anthropic)."""
import os, sys
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); __file__ = os.path.join(HERE, 'attempt13b.py')
exec(open(os.path.join(HERE, 'check13b.py')).read().split('ok = True')[0].split("A, H2 = ")[0])
src = open(os.path.join(HERE, 'check13b.py')).read(); exec(src[src.index('def cellVH'):src.index('ok = True')])
A = Fr(int(sys.argv[1]), int(sys.argv[2])); H2 = Fr(int(sys.argv[3]), int(sys.argv[4]))
V, Hh = cellVH((A, Fr(1, 2) - A, 0), A, H2)
print('cell', sig(V, Hh), 'volume', vol(V, Hh))
def half(extra):
    act = Hh + [extra]; W = polyF(act); act = [nd for nd in act if sum(1 for v in W if dot(nd[0], v) == nd[1]) >= 3]; W = polyF(act)
    return sig(W, act), vol(W, act)
cuts = {'vertical mirror x+y=1/2': ((Fr(1), Fr(1), Fr(0)), Fr(1, 2)), 'horizontal mirror z=0': ((Fr(0), Fr(0), Fr(1)), Fr(0))}
# planes through the 2-fold axis (direction (1,-1,0) through (1/4,1/4,0)): normal = cos*(1,1,0)/sqrt2 + sin*(0,0,1); rational slopes
for p, q in [(1, 4), (1, 2), (1, 1), (2, 1), (4, 1), (1, 3), (3, 1), (2, 3), (3, 2), (1, 8), (8, 1)]:
    for s in (1, -1):
        n = (Fr(p), Fr(p), Fr(s * q)); cuts[f'through the axis, normal ({p},{p},{s*q})'] = (n, n[0] * Fr(1, 4) + n[1] * Fr(1, 4))
for nm, (n, d) in cuts.items():
    a = half((n, d)); b = half(((-n[0], -n[1], -n[2]), -d))
    print(f'{nm}: {a[0]} vol {a[1]} | other half {b[0]} vol {b[1]}', '(congruent pair)' if a == b else '')
