# Zeta functions Z(s) = sum_{n>=1} a(n) n^-s of the heptahedra direction counts (builds T, C, O, I; F of D).
# Purpose: check the exact closed forms of the README (Hurwitz rearrangement + Euler-Maclaurin expansion
# in Dirichlet series of the weights), their residues at s = 3, 2 and 1 + rho, against direct sums.
# Usage: python3 -I zeta_builds.py OUT.json
import sys, json
from fractions import Fraction as Fr
from math import gcd
import mpmath as mp

mp.mp.dps = 90
NMAX = 20000           # direct sums: whole shells 1..NMAX
K = 20                 # Euler-Maclaurin terms
MB = 800               # brackets summed exactly for m <= MB (tail estimated by the first omitted term)
MT = 4 * NMAX + 10

# ---------- arithmetic tables ----------
phi = list(range(MT + 1))
for p in range(2, MT + 1):
    if phi[p] == p:
        for k in range(p, MT + 1, p):
            phi[k] -= phi[k] // p
mu = [1] * (MT + 1); isp = [True] * (MT + 1)
for p in range(2, MT + 1):
    if isp[p]:
        for k in range(2 * p, MT + 1, p): isp[k] = False
        for k in range(p, MT + 1, p): mu[k] = -mu[k]
        for k in range(p * p, MT + 1, p * p): mu[k] = 0
divs = [[] for _ in range(MT + 1)]
for d in range(1, MT + 1):
    if mu[d]:
        for k in range(d, MT + 1, d): divs[k].append(d)
def qfun(m):  # q(m) = #{1 <= r <= m/4 : gcd(r, m) = 1}
    return sum(mu[d] * (m // (4 * d)) for d in divs[m])
q = [0] + [qfun(m) for m in range(1, MT + 1)]
def chi4(m): return (0, 1, 0, -1)[m % 4]
def chi3(m): return (0, 1, -1)[m % 3]
checks = {}
checks['q brute (m<=2000)'] = all(q[m] == sum(1 for r in range(1, m // 4 + 1) if gcd(r, m) == 1) for m in range(1, 2001))
# q = phi/4 - [m=1]/2 + (mu*chi4)/4 for odd m
checks['q = phi/4 - [m=1]/2 + (mu*chi4)/4, odd m <= 20001'] = all(
    4 * q[m] == phi[m] - 2 * (m == 1) + sum(mu[d] * chi4(m // d) for d in divs[m]) for m in range(1, 20002, 2))

# ---------- the counts (paper formulas, copied) ----------
pre = [0] * (MT + 1); preo = [0] * (MT + 1)
for m in range(1, MT + 1):
    pre[m] = pre[m - 1] + phi[m]; preo[m] = preo[m - 1] + (phi[m] if m % 2 else 0)
def S(lo, hi): return pre[hi] - pre[lo - 1] if hi >= lo else 0
def So(lo, hi): return preo[hi] - preo[lo - 1] if hi >= lo else 0
def Psi(n): return S(2, n + 1) + So(n + 2, 2 * n + 3)
def aO(n): return 4 * (1 + Psi(n))
def aT(n): return 3 * (1 + Psi(n) + sum(phi[m] for m in range(n + 2, 2 * n + 1) if m % 2 == 0 and (m - 2 * n) % 6 in (0, 4)))
preq = [0] * (MT + 1)
for m in range(1, MT + 1): preq[m] = preq[m - 1] + (q[m] if m % 2 else 0)
def aC(n): return 6 * (1 + S(2, 2 * n + 3) + 2 * (preq[4 * n + 5] - preq[2 * n + 4]))
def aI(n): return 10 * (9 * n * n // 2 + 2 * n + 4 - 2 * (n % 3 == 0) + S(3, n + 1) + So(n + 2, 2 * n + 3))
def aF(n): return 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
# aT is O(n) per term; fine to NMAX with a running form
def aT_fast_table(N):
    out = [0] * (N + 1)
    for n in range(1, N + 1):
        ex = 0
        for cls in ((2 * n) % 6, (2 * n + 4) % 6):
            # even m in [n+2, 2n] with m = cls mod 6
            m = n + 2 + ((cls - (n + 2)) % 6)
            while m <= 2 * n: ex += phi[m]; m += 6
        out[n] = 3 * (1 + Psi(n) + ex)
    return out
TT = aT_fast_table(NMAX)
A = {'O': [0] + [aO(n) for n in range(1, NMAX + 1)], 'T': TT, 'C': [0] + [aC(n) for n in range(1, NMAX + 1)],
     'I': [0] + [aI(n) for n in range(1, NMAX + 1)], 'F': [0] + [aF(n) for n in range(1, NMAX + 1)]}
checks['aT fast = paper form (n<=300)'] = all(TT[n] == aT(n) for n in range(1, 301))
checks['first terms'] = [A['O'][1:4], A['T'][1:4], A['C'][1:4], A['I'][1:4]] == [[32, 56, 88], [24, 48, 72], [96, 192, 300], [160, 380, 680]]

# ---------- atoms: a(n) = Q(n) + sum_atoms c * sum_{m in class, m >= minm} g(m) [n in S(m)] ----------
# S(m) = {n >= 1 : n = e mod P, lo_true(m) <= n <= hi_true(m)}
def atom(c, g, L, r, P, e, lo_true, hi_true, minm=1, nrule=None):
    return dict(c=c, g=g, L=L, r=r, P=P, e=e, lo_true=lo_true, hi_true=hi_true, minm=minm)
INF = None
def psi_atoms(c, m_first=2):
    return [atom(c, 'phi', 1, 0, 1, 0, lambda m: Fr(m - 1), lambda m: INF, minm=m_first),
            atom(c, 'phi', 2, 1, 1, 0, lambda m: Fr(m - 3, 2), lambda m: Fr(m - 2))]
ATOMS = {'O': psi_atoms(4), 'I': psi_atoms(10, 3), 'F': psi_atoms(12)}
ATOMS['T'] = psi_atoms(3)
for t in range(3):
    for e in range(3):
        if e == (t - 1) % 3: continue
        ATOMS['T'].append(atom(3, 'phi', 6, (2 * t) % 6, 3, e, lambda m: Fr(m, 2), lambda m: Fr(m - 2)))
ATOMS['C'] = [atom(6, 'phi', 2, 0, 1, 0, lambda m: Fr(m - 3, 2), lambda m: INF, minm=2),
              atom(6, 'phi', 2, 1, 1, 0, lambda m: Fr(m - 3, 2), lambda m: INF, minm=2),
              atom(12, 'q', 4, 1, 1, 0, lambda m: Fr(m - 5, 4), lambda m: Fr(m - 5, 2)),
              atom(12, 'q', 4, 3, 1, 0, lambda m: Fr(m - 5, 4), lambda m: Fr(m - 5, 2))]
# quasi-polynomial parts: list of (coef, shift j, n-class predicate data) -> closed forms below
def Qpoly(b, n):
    if b == 'O': return 4
    if b == 'T': return 3
    if b == 'C': return 6
    if b == 'I': return 10 * (9 * n * n // 2 + 2 * n + 4 - 2 * (n % 3 == 0))
    if b == 'F': return 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
def Zpoly(b, s):
    z = mp.zeta
    if b in 'OTC': return {'O': 4, 'T': 3, 'C': 6}[b] * z(s)
    if b == 'I': return 45 * z(s - 2) + 20 * z(s - 1) + (40 - 5 * (1 - mp.power(2, -s)) - 20 * mp.power(3, -s)) * z(s)
    if b == 'F': return 216 * z(s - 2) + 258 * z(s - 1) + (129 - 3 * (1 - mp.power(2, 1 - s)) - 120 * mp.power(3, -s)) * z(s)
# exact residues of the polynomial parts: (Res3, Res2) as (rational, rational/pi^2, rational/pi)
POLYRES = {'O': ((0, 0, 0), (0, 0, 0)), 'T': ((0, 0, 0), (0, 0, 0)), 'C': ((0, 0, 0), (0, 0, 0)),
           'I': ((Fr(45), 0, 0), (Fr(20), 0, 0)), 'F': ((Fr(216), 0, 0), (Fr(258), 0, 0))}

import math
def ceil_fr(x): return -((-x.numerator) // x.denominator)
def floor_fr(x): return x.numerator // x.denominator
def Sset(at, m):
    P, e = at['P'], at['e']
    lo = max(Fr(1), at['lo_true'](m)); lo = ceil_fr(lo); lo += (e - lo) % P
    h = at['hi_true'](m)
    if h is None: return lo, None
    hi = floor_fr(h); hi -= (hi - e) % P
    return lo, hi
def raw(at, m):
    P, e = at['P'], at['e']
    lo = ceil_fr(at['lo_true'](m)); lo += (e - lo) % P
    h = at['hi_true'](m)
    if h is None: return lo, None
    hi = floor_fr(h); hi -= (hi - e) % P
    return lo, hi
def derive(at):
    L, r = at['L'], at['r']
    ms = [m for m in range(1, 5001) if m % L == r % L]
    m1, m2 = ms[-2], ms[-1]
    def fit(i):
        y1, y2 = raw(at, m1)[i], raw(at, m2)[i]
        if y1 is None: return None
        a = Fr(y2 - y1, m2 - m1); return (a, y1 - a * m1)
    flo, fhi = fit(0), fit(1)
    good = []
    for m in ms:
        lo, hi = raw(at, m)
        ok = lo == flo[0] * m + flo[1] and lo >= 1 and m >= at['minm']
        if fhi: ok = ok and hi == fhi[0] * m + fhi[1] and hi >= lo - at['P']
        good.append(ok)
    i = len(good)
    while i > 0 and good[i - 1]: i -= 1
    assert i < len(good) - 10
    at['m0'] = ms[i]; at['flo'] = flo; at['fhi'] = fhi
for b in ATOMS:
    for at in ATOMS[b]: derive(at)
# decomposition check: a(n) = Q(n) + sum over atoms, exact, n <= 1500
def a_from_atoms(b, n):
    tot = Qpoly(b, n)
    for at in ATOMS[b]:
        g = phi if at['g'] == 'phi' else q
        for m in range(at['minm'], 4 * n + 8):
            if m % at['L'] != at['r'] % at['L']: continue
            lo, hi = Sset(at, m)
            if n >= lo and (hi is None or n <= hi) and (n - lo) % at['P'] == 0: tot += at['c'] * g[m]
    return tot
for b in ATOMS:
    checks['atoms reproduce a(n), %s, n<=400' % b] = all(a_from_atoms(b, n) == A[b][n] for n in range(1, 401))

# ---------- Dirichlet series of the weights over the classes ----------
def L3(s): return mp.dirichlet(s, [0, 1, -1])
def L4(s): return mp.dirichlet(s, [0, 1, 0, -1])
def W(g, L, r, s):
    z = mp.zeta; two = mp.power(2, -s); three = mp.power(3, -s)
    G = z(s - 1) / z(s)
    e2 = (1 - 2 * two) / (1 - two); e3 = (1 - 3 * three) / (1 - three)
    if g == 'phi':
        if L == 1: return G
        Godd = G * e2
        if L == 2: return Godd if r == 1 else G - Godd
        if L == 6:
            Gev = G - Godd; Gev3 = G * e3 * (1 - e2)
            if r == 0: return Gev - Gev3
            T = L3(s - 1) / L3(s); Todd = T * (1 + 2 * two) / (1 + two); Tev = T - Todd
            return (Gev3 + Tev) / 2 if r == 4 else (Gev3 - Tev) / 2
    if g == 'q':
        Godd = G * e2
        Qo = Godd / 4 - mp.mpf(1) / 2 + L4(s) / (4 * z(s) * (1 - two))
        Qx = L4(s - 1) / (4 * L4(s)) - mp.mpf(1) / 2 + z(s) * (1 - two) / (4 * L4(s))
        return (Qo + Qx) / 2 if r == 1 else (Qo - Qx) / 2
    raise ValueError
# direct check of W at s = 12 and s = 7.5
def Wdirect(g, L, r, s, M=MT):
    gg = phi if g == 'phi' else q
    return mp.fsum(gg[m] * mp.power(m, -s) for m in range(1, M + 1) if m % L == r % L)
wc = []
for (g, L, r) in [('phi', 1, 0), ('phi', 2, 0), ('phi', 2, 1), ('phi', 6, 0), ('phi', 6, 2), ('phi', 6, 4), ('q', 4, 1), ('q', 4, 3)]:
    for s in (mp.mpf(12), mp.mpf('7.5')):
        d = abs(W(g, L, r, s) - Wdirect(g, L, r, s)); tail = mp.power(MT, 2 - s) / (s - 2)
        wc.append([g, L, r, float(s), mp.nstr(d, 3), mp.nstr(tail, 3)])
checks['W closed forms vs direct (diff, tail bound)'] = wc
checks['W ok'] = all(mp.mpf(x[4]) <= 2 * mp.mpf(x[5]) for x in wc)

# ---------- closed form of Z ----------
def bern_poly(k, x): return mp.bernpoly(k, x)
def coeffs(s, Acoef, bsh):
    out = []
    for k in range(K + 1):
        gr = 1 / (s - 1) if k == 0 else mp.rf(s, k - 1)
        out.append((-1) ** k * bern_poly(k, bsh) / mp.factorial(k) * gr * mp.power(Acoef, s + k - 1))
    return out
def Hsum(at, lin, s, g):
    # sum_{m >= m0, class} g(m) * sum_{t>=0} (lin(m) + tP)^{-s}
    P = at['P']; a, b0 = lin
    Acoef = mp.mpf(P) / mp.mpf(a.numerator) * a.denominator
    bsh = mp.mpf(b0.numerator) / b0.denominator / P
    cs = coeffs(s, Acoef, bsh)
    L, r, m0 = at['L'], at['r'], at['m0']
    tot = 0
    for k in range(K):
        fin = mp.fsum(g[m] * mp.power(m, 1 - s - k) for m in range(1, m0) if m % L == r % L)
        tot += cs[k] * (W(at['g'], L, r, s + k - 1) - fin)
    br = 0
    for m in range(m0, MB + 1):
        if m % L != r % L or g[m] == 0: continue
        x = (a * m + b0) / P
        ex = mp.zeta(s, mp.mpf(x.numerator) / x.denominator)
        br += g[m] * (ex - mp.fsum(cs[k] * mp.power(m, 1 - s - k) for k in range(K)))
    est = abs(cs[K]) * mp.power(MB, 3 - mp.re(s) - K) * 8 / L
    return mp.power(P, -s) * (tot + br), est
def Zclosed(b, s):
    tot = Zpoly(b, s); est = 0
    for at in ATOMS[b]:
        g = phi if at['g'] == 'phi' else q
        P = at['P']; sub = 0
        for m in range(at['minm'], at['m0']):
            if m % at['L'] != at['r'] % at['L']: continue
            lo, hi = Sset(at, m)
            if hi is not None and hi < lo: continue
            v = mp.power(P, -s) * mp.zeta(s, mp.mpf(lo) / P)
            if hi is not None: v -= mp.power(P, -s) * mp.zeta(s, mp.mpf(hi + P) / P)
            sub += g[m] * v
        h1, e1 = Hsum(at, at['flo'], s, g)
        part = sub + h1
        if at['fhi']:
            h2, e2 = Hsum(at, (at['fhi'][0], at['fhi'][1] + P), s, g); part -= h2; e1 += e2
        tot += at['c'] * part; est += at['c'] * e1
    return tot, est
def Zdirect(b, s):
    return mp.fsum(A[b][n] * mp.power(n, -s) for n in range(1, NMAX + 1)), 1000 * mp.power(NMAX, 3 - s) / (s - 3)

# ---------- exact residues ----------
SHARE = {('phi', 1, 0): Fr(1), ('phi', 2, 1): Fr(2, 3), ('phi', 2, 0): Fr(1, 3), ('phi', 6, 0): Fr(1, 12),
         ('phi', 6, 2): Fr(1, 8), ('phi', 6, 4): Fr(1, 8), ('q', 4, 1): Fr(1, 12), ('q', 4, 3): Fr(1, 12)}
RES1W = {('q', 4, 1): Fr(1, 4), ('q', 4, 3): Fr(-1, 4)}   # Res_{s=1} W, in units of 1/pi
def res_exact(b):
    r3 = [Fr(0), Fr(0), Fr(0)]; r2 = [Fr(0), Fr(0), Fr(0)]   # rational, /pi^2, /pi
    (p3, p2) = POLYRES[b]
    r3[0] += p3[0]; r2[0] += p2[0]
    for at in ATOMS[b]:
        key = (at['g'], at['L'], at['r'] % at['L']); R2 = 6 * SHARE[key]   # units 1/pi^2
        P = at['P']
        sides = [(at['flo'], 1)]
        if at['fhi']: sides.append(((at['fhi'][0], at['fhi'][1] + P), -1))
        for (a, b0), sg in sides:
            al = 1 / a; bsh = b0 / P
            r3[1] += sg * at['c'] * al * al * R2 / (2 * P)
            r2[1] += sg * at['c'] * (-(bsh - Fr(1, 2))) * al * al * R2
            r2[2] += sg * at['c'] * al * RES1W.get(key, 0) / P
    return r3, r2
def fr3(v): return mp.mpf(v[0].numerator) / v[0].denominator + (mp.mpf(v[1].numerator) / v[1].denominator) / mp.pi ** 2 + (mp.mpf(v[2].numerator) / v[2].denominator) / mp.pi
def frs(v): return '%s + (%s)/pi^2 + (%s)/pi' % tuple(str(x) for x in v)

# residue at 1 + rho (k = 0 terms; README formulas)
def res_rho_formula(b, rho):
    base = mp.zeta(rho - 1) / (rho * mp.diff(mp.zeta, rho))
    if b == 'O': return 4 * (mp.power(2, rho) - 1) * base
    if b == 'I': return 10 * (mp.power(2, rho) - 1) * base
    if b == 'F': return 12 * (mp.power(2, rho) - 1) * base
    if b == 'T': return (3 * mp.power(2, rho) - 1) * base
    if b == 'C': return 3 * mp.power(4, rho) * (mp.zeta(rho - 1) + L4(rho)) / (rho * mp.diff(mp.zeta, rho))

out = {'checks': checks, 'builds': {}}
rho1 = mp.zetazero(1); rho2 = mp.zetazero(2)
for b in ['O', 'T', 'C', 'I', 'F']:
    R = {}
    for s in (11, 12):
        s = mp.mpf(s)
        zc, ec = Zclosed(b, s); zd, td = Zdirect(b, s)
        R['s=%d' % int(s)] = dict(closed=mp.nstr(zc, 40), direct=mp.nstr(zd, 40), diff=mp.nstr(abs(zc - zd), 3),
                                 direct_tail_bound=mp.nstr(td, 3), closed_trunc_est=mp.nstr(ec, 3))
    r3, r2 = res_exact(b)
    R['Res3_exact'] = frs(r3); R['Res2_exact'] = frs(r2)
    for s in (4, 5):
        s = mp.mpf(s)
        zc, ec = Zclosed(b, s)
        zd = mp.fsum(A[b][n] * mp.power(n, -s) for n in range(1, NMAX + 1))
        tail = fr3(r3) * mp.zeta(s - 2, NMAX + 1) + fr3(r2) * mp.zeta(s - 1, NMAX + 1)
        R['s=%d' % int(s)] = dict(closed=mp.nstr(zc, 35), closed_trunc_est=mp.nstr(ec, 3),
                                 partial_plus_smooth_tail=mp.nstr(zd + tail, 20), diff=mp.nstr(abs(zc - zd - tail), 3))
    h = mp.mpf(10) ** -30
    R['Res3_numeric'] = mp.nstr(h * Zclosed(b, 3 + h)[0], 30); R['Res3_exact_value'] = mp.nstr(fr3(r3), 30)
    R['Res2_numeric'] = mp.nstr(h * Zclosed(b, 2 + h)[0], 30); R['Res2_exact_value'] = mp.nstr(fr3(r2), 30)
    for i, rho in ((1, rho1), (2, rho2)):
        s0 = 1 + rho
        num = h * Zclosed(b, s0 + h)[0]
        R['Res(1+rho%d)_numeric' % i] = mp.nstr(num, 25); R['Res(1+rho%d)_formula' % i] = mp.nstr(res_rho_formula(b, rho), 25)
    # partial sum check of the two leading residues
    N = NMAX; Sa = sum(A[b][1:N + 1])
    R['(sum a - Res3(N^3/3+N^2/2+N/6))/(N^2/2), N=%d' % N] = mp.nstr((Sa - fr3(r3) * (mp.mpf(N) ** 3 / 3 + mp.mpf(N) ** 2 / 2 + mp.mpf(N) / 6)) / (mp.mpf(N) ** 2 / 2), 10)
    out['builds'][b] = R
    print(b, json.dumps(R, indent=1), flush=True)
out['atoms'] = {b: [dict(c=at['c'], g=at['g'], cls='%d mod %d' % (at['r'], at['L']), P=at['P'], e=at['e'], m0=at['m0'],
                          lo='%s*m+%s' % at['flo'], hi=('%s*m+%s' % at['fhi']) if at['fhi'] else 'inf') for at in ATOMS[b]] for b in ATOMS}
print(json.dumps(checks, indent=1))
json.dump(out, open(sys.argv[1], 'w'), indent=1)
