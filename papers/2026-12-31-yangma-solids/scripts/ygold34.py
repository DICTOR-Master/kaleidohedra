# 7-XXXIV (L = 1) and 7-XXXIV-1 (L = 2) of Goldberg (Part III / Part IV Lean: capPrism L cap wedge34 t) at t = 0,
# compared with yangma solids 4-2 and 7-0; and the combinatorial type of the family for 0 <= t < 1. Exact.
import sys, json
from fractions import Fraction as Fr
sys.path.insert(0, '.')
from yenum import hull_exact, shape_key
from ygold_util import graph, formula
S = {s['id']: [tuple(p) for p in s['corners']] for s in json.load(open(sys.argv[1]))}
def piece(L, t):
    t = Fr(t)
    # corners of capPrism L = [-1,1]^2 x [0,L] with apex (0,0,L+1), in the wedge between (1,t) and (-t,1), 0 <= t < 1
    pts = [(0, 0, 0), (1, t, 0), (1, 1, 0), (-t, 1, 0), (0, 0, L), (1, t, L), (1, 1, L), (-t, 1, L), (0, 0, L + 1)]
    return pts
for L, name in ((1, '4-2'), (2, '7-0')):
    for t in (0, Fr(1, 4), Fr(1, 3), Fr(1, 2), Fr(9, 10)):
        V, F = hull_exact(piece(L, t)); E = graph(V, F)
        print('L', L, 't', t, len(V), 'corners', len(E), 'edges', len(F), 'faces', formula(V, F, E))
    V0, F0 = hull_exact(piece(L, 0))
    print('  7-XXXIV%s at t = 0 congruent to %s:' % ('' if L == 1 else '-1', name), shape_key([tuple(int(x) for x in p) for p in V0]) == shape_key(S[name]))
