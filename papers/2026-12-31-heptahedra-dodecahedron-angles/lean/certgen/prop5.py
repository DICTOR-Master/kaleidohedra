# Proposition 5 (property S) for the dodecahedron, exact: linear pairs (det(a + x b) = 0 identically),
# S-certificates (integers x, y) and Stiemke certificates of failure (lambda >= 1 with sum lambda (a, b) = 0).
import sys, json, itertools
sys.path.insert(0, '.')
from common import *
from fractions import Fraction as Fr
from scipy.optimize import linprog
def ab(j, i):
    U, V = PB[j], PB[i]
    return [[dot(cross(U[k], V[l]), dA) for l in range(3)] for k in range(3)]
def det3(M): return (M[0][0]*(M[1][1]*M[2][2]-M[1][2]*M[2][1]) - M[0][1]*(M[1][0]*M[2][2]-M[1][2]*M[2][0]) + M[0][2]*(M[1][0]*M[2][1]-M[1][1]*M[2][0]))
def cubic(S):
    # coefficients of det(a + x b) via values at x = 0, 1, -1, 2
    vals = [det3([[S[k][l][0] + x*S[k][l][1] for l in range(3)] for k in range(3)]) for x in (0, 1, -1, 2)]
    return vals
def S_holds(S):
    vs = [S[k][l] for k in range(3) for l in range(3)]
    for v in vs:
        if v == (0, 0): continue
        for x, y in ((-v[1], v[0]), (v[1], -v[0])):
            e = [x*w[0] + y*w[1] for w in vs]
            if all(q >= 0 for q in e) and any(q > 0 for q in e): return (x, y)
    return None
def stiemke(S):
    vs = [S[k][l] for k in range(3) for l in range(3)]
    A = [[w[0] for w in vs], [w[1] for w in vs]]
    r = linprog([1]*9, A_eq=A, b_eq=[0, 0], bounds=[(1, None)]*9, method='highs')
    if r.status != 0: return None
    lam = [Fr(round(v*1000), 1000) for v in r.x]
    for p, q in itertools.combinations(range(9), 2):
        d = A[0][p]*A[1][q] - A[0][q]*A[1][p]
        if d == 0: continue
        r0 = -sum(A[0][m]*lam[m] for m in range(9) if m not in (p, q)); r1 = -sum(A[1][m]*lam[m] for m in range(9) if m not in (p, q))
        lp = (r0*A[1][q] - A[0][q]*r1) / d; lq = (A[0][p]*r1 - r0*A[1][p]) / d
        if lp >= 1 and lq >= 1:
            L = lam[:]; L[p] = lp; L[q] = lq
            import math
            den = math.lcm(*[x.denominator for x in L]); Li = [int(x*den) for x in L]
            assert sum(Li[m]*A[0][m] for m in range(9)) == 0 and sum(Li[m]*A[1][m] for m in range(9)) == 0
            g = math.gcd(*Li); return [x//g for x in Li]
    return 'round'
cert = json.load(open('c3_final.json'))
res = {'linear': [], 'S': {}, 'fail': {}}
for j in midI:
    for i in midI:
        if i == j: continue
        S = ab(j, i); key = f'{j},{i}'
        if all(v == 0 for v in cubic(S)): res['linear'].append(key); continue
        s = S_holds(S)
        if s: res['S'][key] = s
        else:
            st = stiemke(S); res['fail'][key] = st
print('linear', len(res['linear']), 'S', len(res['S']), 'fail', len(res['fail']), 'fail w/o cert', [k for k, v in res['fail'].items() if not isinstance(v, list)])
wq = [k for k, v in cert.items() if v[0] == 'wit' and k not in res['linear']]
print('nonempty quadratic', len(wq), 'all in fail:', all(k in res['fail'] for k in wq), ' nonempty linear', sum(1 for k, v in cert.items() if v[0] == 'wit' and k in res['linear']))
json.dump(res, open('prop5.json', 'w'))
