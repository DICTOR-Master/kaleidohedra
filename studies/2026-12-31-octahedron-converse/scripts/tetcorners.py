"""Octahedra Oct(T) of Goldberg's tetrahedral space-fillers (families 2, 3; Sommerville No. 4): exact edge test
(gridexact.exact_edge_fail) and exact single-corner surround search (gxcorner.search).
Usage: python3 tetcorners.py NAME A [CORNERS] [CAP]   NAME in goldberg1..3, sommerville4; A = a (rational, or s:q for sqrt q)"""
import sys, os, time, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction as F
from sympy import Matrix, sqrt, Rational as R, nsimplify, radsimp, Add, Mul, Pow, Integer, Rational, sympify, expand
from mq import MQ
import gxcorner as X
import gridexact as GE
import tet2oct as TO

def to_mq(e):
    e = expand(radsimp(e))
    out = MQ()
    for t in Add.make_args(e):
        c, rest = t.as_coeff_Mul()
        q = F(int(c.p), int(c.q))
        if rest == 1: out = out + MQ.rat(q); continue
        r2 = rest ** 2
        assert r2.is_Rational, (t, rest)
        out = out + MQ.sqrt(F(int(r2.p), int(r2.q))) * q
    return out

name = sys.argv[1]; A = sys.argv[2]
a = sqrt(Rational(A[2:])) if A.startswith('s:') else Rational(A)
P = TO.fam[name]
P = [p.subs(TO.a, a) for p in P] if name.startswith('goldberg') else P
m = TO.area_vectors(P); u, v, w = TO.oct_from_T(m)
U = [tuple(to_mq(x) for x in vec) for vec in (u, v, w)]
C, faces = X.octa(*U)
G, angles = X.germs_of(C, faces)
print(name, 'a =', a, '| dihedral angles (deg):', sorted(round(t.v * 180 / math.pi, 4) for t in angles), flush=True)
# exact edge test on the distinct octahedron angles (cos^2 rational here)
E = TO.oc.edges(u, v, w); dist = {}
for (*_, cs, L2) in E:
    c2 = cs ** 2; assert c2.is_Rational
    sg = 1 if cs > 0 else (-1 if cs < 0 else 1)
    dist[(sg, F(int(c2.p), int(c2.q)))] = 1
ang = list(dist)
fails = GE.exact_edge_fail(ang)
print('  edge test: distinct angles', [(s, str(c)) for s, c in ang], '| exact FAIL at', [(ang[i][0], str(ang[i][1])) for i in fails], flush=True)
which = sys.argv[3].split(',') if len(sys.argv) > 3 and sys.argv[3] != 'all' else ['u+', 'v+', 'w+']
cap = int(sys.argv[4]) if len(sys.argv) > 4 else 20000
if fails:
    print('  EDGE-REFUTED (exact): no corner search needed'); sys.exit(0)
for p in which:
    t0 = time.time()
    out = X.search(G, angles, [X.start_piece(G[p])], cap=cap, keep=False)
    print('  corner', p, 'solid angle (deg) %.4f' % (X.solid_angle(G[p], angles) * 180 / math.pi),
          '| status', out['status'], 'states', out['states'], 'complete', len(out['complete']), 'flex', len(out['flex']),
          '| %.1fs' % (time.time() - t0), flush=True)
