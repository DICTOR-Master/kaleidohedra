import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sympy import symbols, simplify, sqrt, factor, radsimp, nsimplify, acos, pi, N, Rational as R
import tet2oct as TO
a = TO.a
for nm in ('goldberg1', 'goldberg2', 'goldberg3'):
    m = TO.area_vectors(TO.fam[nm]); u, v, w = TO.oct_from_T(m)
    E = TO.oc.edges(u, v, w); seen = {}
    for (X, Y, f, g, cs, L2) in E:
        cs = simplify(radsimp(cs))
        k = str(cs)
        if k not in seen: seen[k] = (X, Y, cs, simplify(L2))
    print('==', nm)
    for k, (X, Y, cs, L2) in seen.items():
        print('  ', X, Y, ' cos beta =', cs, '  cos^2 =', factor(simplify(cs**2)), '  at a=1/2:', N(acos(cs.subs(a, R(1,2)))*180/pi, 8))
