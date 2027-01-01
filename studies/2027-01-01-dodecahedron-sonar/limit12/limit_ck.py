# Limit angular measure of the dodecahedron direction set and its Fourier coefficients c_k (1 January 2027).
# Purpose: decide exactly whether the limit measure mu of the classes of whole shell n (angles round the axis,
# a(n) ~ (216 + 108/pi^2) n^2) is silent in degree 12 (c_12 = 0?), and give c_6, c_18, c_24 the same way.
#
# The measure (paper 2026-12-31-heptahedra-dodecahedron-angles, Prop. 1, Lemma 3, Theorems 2, 3):
#   T mu = (9/2) sum_{48 middle cones j} arg_*(uniform on the triangle D_j = conv(zC, zP, zQ))
#        + (9/pi^2) sum_{12 axis cones i} arg_*(uniform on the segment [zC, zB]),     T = 216 + 108/pi^2.
# Tools: uniform on the triangle (0, a, b) pushes to the same angle law as uniform on the segment [a, b]
# (point r(ua + (1-u)b), dA = |Im(conj(a) b)| r dr du); a triangle not holding 0 is the signed fan of its three
# edges, weights Im(conj(v_i) v_{i+1}).  For k = 2m, e^{ik arg w} = (w/conj w)^m, and on a segment
#   I_m(a, b) = int_0^1 (w/conj w)^m du = alpha + beta Log(conj a / conj b),   alpha, beta in L = Q(sqrt5, sqrt-3),
# with d = a - b, lam = d/conj d, c = b - lam conj b:
#   alpha = lam^m + sum_{j=2}^m C(m,j) lam^{m-j} c^j (conj a^{1-j} - conj b^{1-j}) / ((1-j) conj d),
#   beta  = m lam^{m-1} c / conj d.
# Exact arithmetic in L (Fractions); the final value is enclosed in rigorous balls (python-flint arb/acb).
# Usage: limit_ck.py OUT.json
import sys, json, itertools
from fractions import Fraction as Fr
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0] + '/../scripts')
from dgeo import CONES, ZC, AXIS, TYPE
import flint
from flint import arb, acb, ctx
ctx.prec = 400


# ---- K = Q(phi): (a, b) = a + b phi ; L = K(omega): (p, q) = p + q omega, omega^2 = -1 - omega
def kadd(x, y): return (x[0] + y[0], x[1] + y[1])
def ksub(x, y): return (x[0] - y[0], x[1] - y[1])
def kmul(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def kconj(x): return (x[0] + x[1], -x[1])
def knorm(x): return x[0] * x[0] + x[0] * x[1] - x[1] * x[1]
def kinv(x): n = Fr(knorm(x)); c = kconj(x); return (c[0] / n, c[1] / n)
K0, K1 = (Fr(0), Fr(0)), (Fr(1), Fr(0))
def L(p, q=K0): return (p, q)
def ladd(x, y): return (kadd(x[0], y[0]), kadd(x[1], y[1]))
def lsub(x, y): return (ksub(x[0], y[0]), ksub(x[1], y[1]))
def lmul(x, y):
    p, q = x; r, s = y; qs = kmul(q, s)
    return (ksub(kmul(p, r), qs), ksub(kadd(kmul(p, s), kmul(q, r)), qs))
def lsc(k, x): k = (Fr(k), Fr(0)) if not isinstance(k, tuple) else k; return (kmul(k, x[0]), kmul(k, x[1]))
def lbar(x): p, q = x; return (ksub(p, q), (-q[0], -q[1]))          # complex conjugation
def linv(x):
    xb = lbar(x); nn = lmul(x, xb); assert nn[1] == K0; return lsc(kinv(nn[0]), xb)
def lpow(x, e):
    r = (K1, K0)
    if e < 0: x, e = linv(x), -e
    for _ in range(e): r = lmul(r, x)
    return r
LZERO, LONE = (K0, K0), (K1, K0)
def lim(x):            # 2 i Im(x) = x - conj x ; returned as the K-number Im(x)/ (sqrt3/2) : x = p + q omega, Im = q sqrt3/2
    return x[1]
# ---- balls
PHI = (1 + arb(5).sqrt()) / 2; OMEGA = acb(arb(-1) / 2, arb(3).sqrt() / 2)
def kball(x): return arb(x[0].numerator) / x[0].denominator + PHI * arb(x[1].numerator) / x[1].denominator
def lball(x): return acb(kball(x[0])) + OMEGA * kball(x[1])
def zL(zz): return ((Fr(zz[0][0]), Fr(zz[0][1])), (Fr(zz[1][0]), Fr(zz[1][1])))

def seg(a, b, m):
    d = lsub(a, b); db = lbar(d); lam = lmul(d, linv(db)); c = lsub(b, lmul(lam, lbar(b)))
    alpha = lpow(lam, m)
    from math import comb
    for j in range(2, m + 1):
        t = lmul(lsc(comb(m, j), lpow(lam, m - j)), lpow(c, j))
        t = lmul(t, lsub(lpow(lbar(a), 1 - j), lpow(lbar(b), 1 - j)))
        alpha = ladd(alpha, lmul(t, linv(lsc(1 - j, db))))
    beta = lmul(lsc(m, lmul(lpow(lam, m - 1), c)), linv(db))
    logarg = lmul(lbar(a), linv(lbar(b)))
    return alpha, beta, logarg

def key(x): return (x[0][0], x[0][1], x[1][0], x[1][1])
def coefficient(m):
    # returns exact data: middle part  Amid + sum Bmid[r] Log r ; axis part Aax + sum Bax[r] Log r
    Amid, Aax = LZERO, LZERO; Bmid, Bax = {}, {}
    for ci in range(60):
        z = [zL(g) for g in ZC[ci]]
        if AXIS[ci]:
            nz = [v for v in z if v != LZERO]; assert len(nz) == 2
            al, be, r = seg(nz[0], nz[1], m); Aax = ladd(Aax, al)
            Bax[key(r)] = ladd(Bax.get(key(r), LZERO), be); continue
        w = [lim(lmul(lbar(z[i]), z[(i + 1) % 3])) for i in range(3)]      # Im(conj v_i v_{i+1}) / (sqrt3/2), in K
        tot = kadd(kadd(w[0], w[1]), w[2]); assert tot != K0
        for i in range(3):
            s = kmul(w[i], kinv(tot))                                       # fan weight, in K
            al, be, r = seg(z[i], z[(i + 1) % 3], m)
            Amid = ladd(Amid, lsc(s, al)); Bmid[key(r)] = ladd(Bmid.get(key(r), LZERO), lsc(s, be))
    return Amid, Bmid, Aax, Bax

def unkey(k): return ((k[0], k[1]), (k[2], k[3]))
def evaluate(Amid, Bmid, Aax, Bax):
    mid = lball(Amid) + sum((lball(b) * lball(unkey(r)).log() for r, b in Bmid.items()), acb(0))
    ax = lball(Aax) + sum((lball(b) * lball(unkey(r)).log() for r, b in Bax.items()), acb(0))
    pi2 = arb.pi() ** 2
    T = 216 + 108 / pi2
    return (acb(arb(9) / 2) * mid + acb(9 / pi2) * ax) / T, mid, ax
def fmt(x): return str(x)
def lstr(x): return '(%s + %s phi) + (%s + %s phi) omega' % (x[0][0], x[0][1], x[1][0], x[1][1])

if __name__ == "__main__":
    OUT = sys.argv[1]
    res = {}
    # main: c_k for k = 6, 12, 18, 24 (k = 2m)
    for k in (6, 12, 18, 24):
        m = k // 2
        Amid, Bmid, Aax, Bax = coefficient(m)
        ck, mid, ax = evaluate(Amid, Bmid, Aax, Bax)
        nzm = {r: b for r, b in Bmid.items() if b != LZERO}; nza = {r: b for r, b in Bax.items() if b != LZERO}
        excl0 = not (ck.real.contains(0) and ck.imag.contains(0))
        absck = abs(ck)
        print('k=%d  c_k in %s ;  |c_k| in %s ; ball excludes 0: %s' % (k, ck.str(20, radius=True), absck.str(20, radius=True), excl0))
        print('      middle sum M_k in %s ; axis sum X_k in %s' % (mid.str(15), ax.str(15)))
        print('      log terms: middle %d distinct arguments (%d non-zero coefficients), axis %d (%d non-zero)' % (len(Bmid), len(nzm), len(Bax), len(nza)))
        res[k] = dict(c_k=ck.str(30, radius=True), abs_c_k=absck.str(30, radius=True), ball_excludes_zero=excl0,
                      middle_sum=mid.str(30, radius=True), axis_sum=ax.str(30, radius=True),
                      exact=dict(formula='T c_k = (9/2) (Amid + sum Bmid[r] Log r) + (9/pi^2) (Aax + sum Bax[r] Log r), T = 216 + 108/pi^2; '
                                         'L-elements written (a + b phi) + (c + d phi) omega',
                                 Amid=lstr(Amid), Aax=lstr(Aax),
                                 Bmid=[[lstr(unkey(r)), lstr(b)] for r, b in Bmid.items()],
                                 Bax=[[lstr(unkey(r)), lstr(b)] for r, b in Bax.items()]))
    # check of the segment formula against direct quadrature (floats, exploratory control only)
    import mpmath
    mpmath.mp.dps = 30
    zs = [zL(g) for g in ZC[5]]
    a, b = zs[0], zs[1]
    for m in (3, 6):
        al, be, r = seg(a, b, m)
        closed = complex(lball(al) + lball(be) * lball(r).log())
        A = complex(lball(a)); B = complex(lball(b))
        num = complex(mpmath.quad(lambda u: ((u * A + (1 - u) * B) / (u * A + (1 - u) * B).conjugate()) ** m, [0, 1]))
        print('control m=%d: closed %s quad %s diff %.1e' % (m, closed, num, abs(closed - num)))
        res.setdefault('controls', []).append([m, str(closed), str(num), abs(closed - num)])
    json.dump(res, open(OUT, 'w'), indent=1)
    print('FINAL done')
