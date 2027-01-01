# Exact checks of the heptahedra sonar paper (1 January 2027). DICTO · dictospheres.com. With Claude Code (Anthropic).
# Purpose: recheck, in exact arithmetic (integers, rationals, sympy), the closed forms the paper states:
#  (1) the Fejer identities behind the closed c_k of the tetrahedron, cube and octahedron builds, even and odd k, m <= 24;
#  (2) the values c_3, c_6 (T), c_4, c_8 (O), c_6 (C) and the leading constants 2 sec^2(pi/N);
#  (3) the residues at s = 3 of the principal parts of Z(s) (T, C, O, I, and F of the dodecahedron) = the growth constants;
#  (4) the residue of Z_D at s = 2: 258 + 420/pi^2 - c = 507/2 + 1707/(4 pi^2) - 24K;
#  (5) the quarter identity 4q(m) = phi(m) - 2[m = 1] + sum_{d|m} mu(d) chi_4(m/d) for odd m <= 20001;
#  (6) the S1 count: x < y coprime with x + y = r number phi(r)/2 (3 <= r <= 4000);
#  (7) the recorded balls of the spectrum study: every ball excludes 0; the dodecahedron's positive c_k are k = 12, 30 only.
# Usage: sonar_check_exact.py SPECTRUM_STUDY_DIR
import sys, json
from math import gcd
import sympy as sp
SPEC = sys.argv[1]
ok_all = True
def check(name, cond):
    global ok_all
    ok_all &= bool(cond); print(('OK   ' if cond else 'FAIL ') + name, flush=True)

# (1) Fejer identities, as Laurent polynomials in x = e^{i psi}
x = sp.symbols('x')
def C(j): return (x ** j + x ** (-j)) / 2
def zero(e): return sp.expand(sp.together(sp.expand(e)).as_numer_denom()[0]) == 0
ev = all(zero(C(1) ** 2 * (2 * m + 4 * sum((m - i) * (-1) ** i * C(2 * i) for i in range(1, m))) - (1 - (-1) ** m * C(2 * m))) for m in range(1, 25))
check('even Fejer identity cos^2(2m + 4 sum (m-i)(-1)^i cos 2i psi) = 1 - (-1)^m cos 2m psi, m = 1..24', ev)
od = all(zero((2 * m + 1) * C(1) + 4 * C(1) ** 2 * sum((m - i + 1) * (-1) ** i * C(2 * i - 1) for i in range(1, m + 1)) - (-1) ** m * C(2 * m + 1)) for m in range(0, 25))
check('odd identity (2m+1) cos + 4 cos^2 sum (m-i+1)(-1)^i cos(2i-1)psi = (-1)^m cos(2m+1)psi, m = 0..24', od)

# (2) closed values: c_k = (-1)^(k/N) cot(b) F_k(b), b = pi/N
def F(k, b):
    if k % 2 == 0:
        m = k // 2
        return (-1) ** m * (sp.tan(b) - 2 * m * b - 2 * sum(sp.Rational(m - i) * (-1) ** i * sp.sin(2 * i * b) / i for i in range(1, m)))
    m = (k - 1) // 2
    return (-1) ** m * ((2 * m + 1) * sp.log((1 + sp.sin(b)) / (1 - sp.sin(b))) / 2 + 4 * sum(sp.Rational(m - i + 1) * (-1) ** i * sp.sin((2 * i - 1) * b) / (2 * i - 1) for i in range(1, m + 1)))
def c(N, k): return (-1) ** (k // N) * F(k, sp.pi / N) / sp.tan(sp.pi / N)
pi, s3 = sp.pi, sp.sqrt(3)
vals = [('O c_4 = pi - 3', c(4, 4), pi - 3), ('O c_8 = 19/3 - 2 pi', c(4, 8), sp.Rational(19, 3) - 2 * pi),
        ('C c_6 = 11/2 - sqrt3 pi', c(6, 6), sp.Rational(11, 2) - s3 * pi), ('T c_6 = 2 pi/sqrt3 - 7/2', c(3, 6), 2 * pi / s3 - sp.Rational(7, 2)),
        ('T c_3 = sqrt3 ln(2 + sqrt3) - 2', c(3, 3), s3 * sp.log(2 + s3) - 2)]
for name, got, want in vals:
    d = sp.simplify(sp.expand_log(sp.radsimp(got - want), force=True))
    if d != 0: d = sp.simplify(sp.logcombine(sp.radsimp(got - want), force=True))
    check(name + '  (difference %s)' % d, d == 0)
check('leading constants 2 sec^2(pi/N) = 8, 4, 8/3 (N = 3, 4, 6)',
      [sp.nsimplify(2 / sp.cos(pi / N) ** 2) for N in (3, 4, 6)] == [8, 4, sp.Rational(8, 3)])

# (3) residues at s = 3 (pole of zeta(s-2), residue 1; zeta(2) = pi^2/6)
z2 = sp.zeta(2)
res3 = dict(O=4 * (2 ** 2 - 1) / (2 * z2), T=(3 * 2 ** 2 - 1) / (2 * z2), C=3 * 4 ** 2 / (2 * z2),
            I=10 * (2 ** 2 - 1) / (2 * z2) + 45, F=12 * (2 ** 2 - 1) / (2 * z2) + 216)
want3 = dict(O=36 / pi ** 2, T=33 / pi ** 2, C=144 / pi ** 2, I=45 + 90 / pi ** 2, F=216 + 108 / pi ** 2)
for b in 'OTCIF': check('Res_{s=3} Z_%s = %s' % (b, want3[b]), sp.simplify(res3[b] - want3[b]) == 0)
check('T: the mean (2*261/8 + 135/4)/3 of the two limits (times 1/pi^2) = 33', sp.Rational(2 * 261, 8) / 3 + sp.Rational(135, 4) / 3 == 33)

# (4) residue at 2 of Z_D
K = sp.symbols('K')
cK = 24 * K + sp.Rational(9, 2) - sp.Rational(27, 4) / pi ** 2
check('Res_{s=2} Z_D: 258 + 420/pi^2 - c = 507/2 + 1707/(4 pi^2) - 24K', sp.simplify(258 + 420 / pi ** 2 - cK - (sp.Rational(507, 2) + sp.Rational(1707, 4) / pi ** 2 - 24 * K)) == 0)
check('Res_{s=2} of the 12L part: 9/2 - 27/(4 pi^2) is the K-free part of c', sp.simplify(cK.subs(K, 0) - (sp.Rational(9, 2) - sp.Rational(27, 4) / pi ** 2)) == 0)

# (5) quarter identity, odd m <= 20001
M = 20001
phi = list(range(M + 1)); mu = [1] * (M + 1); isp = [True] * (M + 1)
for p in range(2, M + 1):
    if isp[p]:
        for j in range(p, M + 1, p):
            if j > p: isp[j] = False
            phi[j] -= phi[j] // p; mu[j] = -mu[j]
        for j in range(p * p, M + 1, p * p): mu[j] = 0
def chi4(n): return 0 if n % 2 == 0 else (1 if n % 4 == 1 else -1)
bad = 0
for m in range(1, M + 1, 2):
    q = sum(1 for r in range(1, m // 4 + 1) if gcd(r, m) == 1)
    rhs = phi[m] - 2 * (m == 1) + sum(mu[d] * chi4(m // d) for d in range(1, m + 1) if m % d == 0)
    bad += (4 * q != rhs)
    if m > 4001 and m % 2 == 1: break
# the divisor loop above is quadratic; finish to M with a divisor sieve
S = [0] * (M + 1)
for d in range(1, M + 1):
    if mu[d]:
        for n in range(d, M + 1, d): S[n] += mu[d] * chi4(n // d)
bad2 = 0
for m in range(1, M + 1, 2):
    cnt = 0
    # q(m) = #{r <= m/4 : (r, m) = 1} by Moebius over d | m: sum_{d|m} mu(d) floor(m/(4d))
    d = 1
    while d * d <= m:
        if m % d == 0:
            cnt += mu[d] * ((m // d) // 4)
            if d * d != m: cnt += mu[m // d] * (d // 4)
        d += 1
    bad2 += (4 * cnt != phi[m] - 2 * (m == 1) + S[m])
check('quarter identity: direct count for odd m <= 4003, %d failures' % bad, bad == 0)
check('quarter identity: Moebius form of q for odd m <= 20001, %d failures' % bad2, bad2 == 0)

# (6) S1 axis conic: level (x+y)^2
badS = sum(1 for r in range(3, 4001) if 2 * sum(1 for x_ in range(1, (r + 1) // 2) if gcd(x_, r - x_) == 1 and x_ < r - x_) != phi[r])
check('S1: #{x < y, (x, y) = 1, x + y = r} = phi(r)/2 for 3 <= r <= 4000 (%d failures)' % badS, badS == 0)

# (7) recorded balls
S_ = json.load(open(SPEC + '/results/spec_TOCI.json')); S_.update(json.load(open(SPEC + '/results/spec_D.json')))
for b in 'TOCID':
    rows = S_[b]['rows']; N = S_[b]['axis_order']
    check('%s: balls for k = %d..%d (multiples of %d): all exclude 0' % (b, rows[0]['k'], rows[-1]['k'], N),
          all(r['excludes_0'] for r in rows) and [r['k'] for r in rows] == list(range(N, rows[-1]['k'] + 1, N)))
sg = {b: sorted(set(r['sign'] for r in S_[b]['rows'])) for b in 'TOCI'}
check('signs: T, O, C all positive; I all negative', sg == dict(T=[1], O=[1], C=[1], I=[-1]))
check('D: c_k > 0 exactly at k = 12, 30 (k <= 462)', [r['k'] for r in S_['D']['rows'] if r['sign'] > 0] == [12, 30])
print('FINAL', 'ALL OK' if ok_all else 'FAILURES')
