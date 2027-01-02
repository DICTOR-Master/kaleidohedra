# Cusp coordinates from the cone corners (CUSP-SPEC.md). Exact: K = Q(phi), pairs (a, b) = a + b*phi, Fractions.
import sys, random
from fractions import Fraction as F
rows = [list(map(int, l.split())) for l in open(sys.argv[1])]
PB = {r[0]: [((F(r[1+6*k]), F(r[2+6*k])), (F(r[3+6*k]), F(r[4+6*k])), (F(r[5+6*k]), F(r[6+6*k]))) for k in range(3)] for r in rows}
midI = [0,3,4,5,7,8,10,11,12,13,14,15,16,17,18,19,20,21,22,25,26,27,28,29,30,31,32,33,34,36,37,38,40,41,42,43,44,45,47,49,50,51,52,55,56,57,58,59]
NE = eval(open(sys.argv[2]).read())
def ka(x, y): return (x[0]+y[0], x[1]+y[1])
def ks(x, y): return (x[0]-y[0], x[1]-y[1])
def km(x, y): return (x[0]*y[0]+x[1]*y[1], x[0]*y[1]+x[1]*y[0]+x[1]*y[1])
def kc(x): return (x[0]+x[1], -x[1])
def kn(x): return x[0]*x[0]+x[0]*x[1]-x[1]*x[1]
def ktr(x): return 2*x[0]+x[1]
def ksc(c, x): return (c*x[0], c*x[1])
Z = (F(0), F(0))
def dot(u, v): return ka(ka(km(u[0], v[0]), km(u[1], v[1])), km(u[2], v[2]))
def cross(u, v): return (ks(km(u[1], v[2]), km(u[2], v[1])), ks(km(u[2], v[0]), km(u[0], v[2])), ks(km(u[0], v[1]), km(u[1], v[0])))
dA = ((F(0), F(1)), Z, (F(-1), F(1)))
def kappa(W): return (dot(cross(W[1], W[2]), dA), dot(cross(W[2], W[0]), dA), dot(cross(W[0], W[1]), dA))
def beta(W, v): return tuple(dot(cross(W[l], v), dA) for l in range(3))
def rcross(p, q): return (p[1]*q[2]-p[2]*q[1], p[2]*q[0]-p[0]*q[2], p[0]*q[1]-p[1]*q[0])
def Tvec(W, v): b = beta(W, v); return rcross([x[0] for x in b], [x[1] for x in b])
ok_plane = all(dot(W, dA) == Z for j in midI for W in PB[j])
print('corners of the 48 middle cones in the plane dA-perp:', ok_plane)
import math
M = {}; KC = {}
for j in midI:
    k = kappa(PB[j]); kk = cross(k, tuple(kc(x) for x in k))
    # kk is sqrt5 * rational: sqrt5 = 2phi - 1, so entry (a, b) with a = -b/2
    assert all(x[0] == -x[1]/2 for x in kk), j
    mm = [int(x[1]) for x in kk]; g = math.gcd(*mm); M[j] = tuple(F(x // g) for x in mm)   # primitive rational vector
    kv = [int(c) for x in k for c in x]; KC[j] = math.gcd(*kv)   # rational content of kappa
def theta(j, v):
    b = beta(PB[j], v); m = tuple((x, F(0)) for x in M[j]); k = tuple(ksc(F(1, KC[j]), x) for x in kappa(PB[j]))
    th = dot(cross(b, m), tuple(kc(x) for x in k))
    return ksc(F(1, TC[j]), th) if j in TC else th
phi2 = (F(1), F(1))
TC = {}
for j in midI:   # rational content of the linear form theta_j in the plane coordinates (x, y)
    vals = []
    for v in [((F(1),F(0)),Z,ksc(-1,km(phi2,(F(1),F(0))))), ((F(0),F(1)),Z,ksc(-1,km(phi2,(F(0),F(1))))), (Z,(F(1),F(0)),Z), (Z,(F(0),F(1)),Z)]:
        vals += list(theta(j, v))
    TC[j] = math.gcd(*[int(x) for x in vals])
def rv():
    x = (F(random.randint(-9, 9)), F(random.randint(-9, 9))); y = (F(random.randint(-9, 9)), F(random.randint(-9, 9)))
    return (x, y, ksc(-1, km(phi2, x)))
random.seed(3)
# special class: theta_j = 0 exactly when T_j = 0 ?
bad = 0
for j in midI:
    for _ in range(20):
        v = rv(); th = theta(j, v); T = Tvec(PB[j], v)
        if (th == Z) != (T == (0, 0, 0)): bad += 1
print('theta_j(v) = 0 <=> T_j(v) = 0 on random v:', bad == 0)
def solve(A, b):
    n = len(A); A = [row[:] + [b[i]] for i, row in enumerate(A)]
    for c in range(n):
        p = next(r for r in range(c, n) if A[r][c] != 0); A[c], A[p] = A[p], A[c]
        for r in range(n):
            if r != c and A[r][c] != 0:
                f = A[r][c] / A[c][c]; A[r] = [a - f*bb for a, bb in zip(A[r], A[c])]
    return [A[i][n] / A[i][i] for i in range(n)]
def fit(j, i, own):
    # H_own(v) = e N(A_own) + z N(A_other) + Tr(mu conj(A_own) A_other)
    o = j if own == 0 else i; ot = i if own == 0 else j
    rowsA = []; rhs = []
    samples = [rv() for _ in range(12)]
    for v in samples:
        A = theta(o, v); B = theta(ot, v); w = km(kc(A), B)
        rowsA.append([kn(A), kn(B), ktr(w), ktr(km((F(0), F(1)), w))]); rhs.append(sum(Tvec(PB[o], v)))
    for attempt in range(20):
        idx = random.sample(range(12), 4)
        try: sol = solve([rowsA[k] for k in idx], [rhs[k] for k in idx])
        except StopIteration: continue
        break
    good = all(sum(a*s for a, s in zip(rowsA[k], sol)) == rhs[k] for k in range(12))
    return sol, good
lin = []; quad = []
for (j, i) in NE:
    # linear pair: theta_j, theta_i proportional over K
    v1, v2 = rv(), rv()
    d = ks(km(theta(j, v1), theta(i, v2)), km(theta(j, v2), theta(i, v1)))
    (lin if d == Z else quad).append((j, i))
print('non-empty windows:', len(NE), '; linear (theta proportional):', len(lin), '; quadratic:', len(quad))
allgood = True; zs = 0; indep_bad = 0; e_both0 = 0
for (j, i) in quad:
    (e1, z1, m0, m1), g1 = fit(j, i, 0); (e2, z2, n0, n1), g2 = fit(j, i, 1)
    allgood &= g1 and g2; zs += (z1 != 0) + (z2 != 0)
    mu = (m0, m1); mup = (n0, n1); mc = kc(mup)
    if mu[0]*mc[1] - mu[1]*mc[0] == 0: indep_bad += 1
    if e1 == 0 and e2 == 0: e_both0 += 1
print('Hermitian fit exact for all quadratic pairs:', allgood, '; nonzero N(A_other) terms:', zs, '; mu, conj(mu\') dependent:', indep_bad, '; e1 = e2 = 0:', e_both0)
# integer certificate data: D*H_j = e1 N(A) + Tr(mu conj(A) A'), D*H_i = e2 N(A') + Tr(mu' conj(A') A), per quadratic pair
import json, math
out = []
for (j, i) in quad:
    (e1, z1, m0, m1), _ = fit(j, i, 0); (e2, z2, n0, n1), _ = fit(j, i, 1)
    D1 = math.lcm(*[x.denominator for x in (e1, m0, m1)]); D2 = math.lcm(*[x.denominator for x in (e2, n0, n1)])
    out.append([j, i, D1, int(e1*D1), int(m0*D1), int(m1*D1), D2, int(e2*D2), int(n0*D2), int(n1*D2)])
json.dump({'M': {str(j): [int(x) for x in M[j]] if all(x.denominator == 1 for x in M[j]) else [str(x) for x in M[j]] for j in midI}, 'pairs': out}, open('cuspcert.json', 'w'))
print('certificate rows:', len(out), '; M integral:', all(all(F(x).denominator == 1 for x in M[j]) for j in midI), '; first row:', out[0])
