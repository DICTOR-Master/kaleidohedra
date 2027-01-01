# Degree-r certificates with multipliers in Q(phi), made exact from the float LP by solving the active rows exactly.
import sys, json, math, itertools
sys.path.insert(0, '.')
from common import *
from scipy.optimize import linprog
import numpy as np, sympy
r = int(sys.argv[1]); cert = json.load(open(sys.argv[2]))
todo = [k for k, v in cert.items() if v is None]
MU = [m for m in itertools.product(range(r+1), repeat=6) if sum(m) == r]
def madd(a, b): return tuple(x+y for x, y in zip(a, b))
def forms(j, i):
    U, V = PB[j], PB[i]; Ea, Eb, D = {}, {}, {}
    for k in range(3):
        for l in range(3):
            e = [0]*6; e[k] += 1; e[3+l] += 1; e = tuple(e)
            s = dot(cross(U[k], V[l]), dA); Ea[e] = (s[0], 0); Eb[e] = (s[1], 0); D[e] = tuple(-x for x in dot(U[k], V[l]))
    return Ea, Eb, D
def qmul(x, y): return (x[0]*y[0] + x[1]*y[1], x[0]*y[1] + x[1]*y[0] + x[1]*y[1])
def qpos0(x): return x == (0, 0) or pos_q(x)
def pos_q(x):
    a, b = x
    if a >= 0 and b >= 0: return a + b > 0
    if a > 0 and b < 0: return a*a + a*b - b*b > 0
    if a < 0 and b > 0: return a*a + a*b - b*b < 0
    return False
def solve(j, i):
    Ea, Eb, D = forms(j, i)
    cols = []
    for mu in MU:
        for kind, F in (('a', Ea), ('b', Eb), ('g', D)):
            cols.append((kind, mu, {madd(mu, e): v for e, v in F.items() if v != (0, 0)}))
    rowsm = sorted({m for c in cols for m in c[2]}); ri = {m: q for q, m in enumerate(rowsm)}
    n = len(cols); A = np.zeros((len(rowsm), n))
    for q, c in enumerate(cols):
        for m, v in c[2].items(): A[ri[m], q] = ev(v)
    gidx = [q for q, c in enumerate(cols) if c[0] == 'g']
    Aub = np.vstack([np.hstack([-A, np.zeros((len(rowsm), 1))]), np.r_[np.zeros(n), 1][None, :]])
    Aub[-1, gidx] = -1
    bounds = [(0, 1) if c[0] == 'g' else (-1, 1) for c in cols] + [(None, 1)]
    cobj = np.zeros(n+1); cobj[n] = -1
    res = linprog(cobj, A_ub=Aub, b_ub=np.zeros(len(rowsm)+1), bounds=bounds, method='highs')
    if res.status != 0 or res.x[n] <= 1e-9: return None
    v = res.x[:n]; rv = A @ v
    act = [q for q in range(len(rowsm)) if abs(rv[q]) < 1e-7]
    actg = [q for q in gidx if abs(v[q]) < 1e-9]
    # exact system over Q: unknowns v0_q, v1_q (v_q = v0 + v1 phi); each active row gives 2 equations; actg: v0 = v1 = 0
    eqs = []
    for q in act:
        row0 = [0]*(2*n); row1 = [0]*(2*n)
        for p, c in enumerate(cols):
            x = c[2].get(rowsm[q])
            if x is None: continue
            # x * (v0 + v1 phi) = x0 v0 + x1 v1 + (x0 v1 + x1 v0 + x1 v1) phi
            row0[2*p] += x[0]; row0[2*p+1] += x[1]
            row1[2*p] += x[1]; row1[2*p+1] += x[0] + x[1]
        eqs += [row0, row1]
    for p in actg:
        e0 = [0]*(2*n); e0[2*p] = 1; e1 = [0]*(2*n); e1[2*p+1] = 1; eqs += [e0, e1]
    M = sympy.Matrix(eqs) if eqs else sympy.zeros(1, 2*n)
    N = M.nullspace()
    if not N: return 'round'
    Nm = np.array([[float(x) for x in vec] for vec in N]).T
    target = np.zeros(2*n); target[0::2] = v
    z, *_ = np.linalg.lstsq(Nm, target, rcond=None)
    for den in (10**3, 10**5, 10**7, 10**9):
        zr = [sympy.Rational(round(x*den), den) for x in z]
        x = sympy.zeros(2*n, 1)
        for c, vec in zip(zr, N): x += c*vec
        L = sympy.ilcm(*[sympy.fraction(e)[1] for e in x]) if any(x) else 1
        iv = [(int(x[2*p]*L), int(x[2*p+1]*L)) for p in range(n)]
        if not all(qpos0(iv[p]) for p in gidx) or all(iv[p] == (0, 0) for p in gidx): continue
        tot = {}
        for p, c in enumerate(cols):
            if iv[p] == (0, 0): continue
            for m, y in c[2].items():
                w = qmul(y, iv[p]); o = tot.get(m, (0, 0)); tot[m] = (o[0]+w[0], o[1]+w[1])
        if all(qpos0(w) for w in tot.values()):
            return [[cols[p][0], list(cols[p][1]), list(iv[p])] for p in range(n) if iv[p] != (0, 0)]
    return 'round'
stat = {'ok': 0, 'none': 0, 'round': 0}; bad = []
for k in todo:
    j, i = map(int, k.split(','))
    s = solve(j, i)
    if s is None: stat['none'] += 1; bad.append(k)
    elif s == 'round': stat['round'] += 1; bad.append(k)
    else: stat['ok'] += 1; cert[k] = ['phi%d' % r, s]
print(r, stat, bad[:20])
json.dump(cert, open(sys.argv[3], 'w'))
