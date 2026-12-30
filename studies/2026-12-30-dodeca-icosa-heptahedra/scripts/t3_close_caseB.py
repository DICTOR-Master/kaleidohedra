# T3 corner-cut family, closing CASE B for T, I and C (30 Dec 2026; with Claude (Anthropic)).
# CASE B: the cut-edge length ratio r = p/q is rational. Then D = 0 iff Z = X^q' Y^p' is a root of unity, where X = e^{2i psi},
# Y = e^{2i beta} (T, I; p'/q' = 6p/q in lowest terms) or X = e^{2i phi_AS}, Y = e^{2i phi_CA} (C; p'/q' = p/q).
# ARGUMENT (see README, section CORNER-CUT FAMILY: CLOSING THE CASES):
#  (a) X, Y lie in a CM field K of degree <= 8, and Y = gamma/conj(gamma) with gamma an algebraic integer of K.
#  (b) If Z is a root of unity then q' v_P(X) + p' v_P(Y) = 0 at every prime P of K, so q' | v_P(Y). If Y is not a root of unity
#      it is not a unit (Kronecker: a unit of a CM field all of whose conjugates have modulus 1 is a root of unity), so some P has
#      P^q' | gamma or P^q' | conj(gamma), so 2^q' <= |N_{K/Q}(gamma)| <= Nbound(q). This fails for q >= Q0. If Y is a root of
#      unity, so is X, so psi and beta (resp. phi_AS, phi_CA) are in Q pi: CASE A (Mann, already proved), the DICTO end, where r
#      is irrational. So no member with q >= Q0 has D = 0.
#  (c) q < Q0: an exact certificate per member: reduce modulo a prime l (l = 1 mod 240) in which every square root needed exists,
#      for BOTH signs of the parameter's square root, and check (Z mod l)^240 != 1. Roots of unity of K have order dividing 240
#      (phi(n) <= 8 for Q(zeta_n) inside K), and reduction is a ring map, so Z^240 != 1 mod l proves Z is not a root of unity.
# Output: results/t3_close_caseB.out.  Run: python t3_close_caseB.py
import sys, time, math
from fractions import Fraction as Fr
import mpmath as mp
mp.mp.dps = 50
T0 = time.time(); FAILS = []
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)

# ---------- modular square roots ----------
def is_prime(n):
    if n < 2: return False
    for d in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % d == 0: return n == d
    d, s = n - 1, 0
    while d % 2 == 0: d //= 2; s += 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        x = pow(a, d, n)
        if x in (1, n - 1): continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1: break
        else: return False
    return True
def sqrtmod(a, l):
    a %= l
    if a == 0: return 0
    if pow(a, (l - 1) // 2, l) != 1: return None
    q, s = l - 1, 0
    while q % 2 == 0: q //= 2; s += 1
    z = 2
    while pow(z, (l - 1) // 2, l) != l - 1: z += 1
    m, c, t, r = s, pow(z, q, l), pow(a, q, l), pow(a, (q + 1) // 2, l)
    while t != 1:
        i, tt = 0, t
        while tt != 1: tt = tt * tt % l; i += 1
        b = pow(c, 1 << (m - i - 1), l); m, c, t, r = i, b * b % l, t * b * b % l, r * b % l
    return r
PRIMES = [l for l in range(240 * 4000 + 1, 240 * 40000, 240) if is_prime(l)][:400]
BASE = {}
for l in PRIMES:
    BASE[l] = dict(i=sqrtmod(-1, l), s2=sqrtmod(2, l), s5=sqrtmod(5, l))
M = 240

def cert(build, p, q, pp, qq):
    """exact certificate that Z = X^qq Y^pp is not a root of unity, both signs of the parameter root. build(l, B, sgn) -> (X, Y)
    mod l or None (root missing / bad reduction). Returns the primes used (one per sign) or None."""
    used = []
    for sgn in (1, -1):
        for l in PRIMES:
            try: XY = build(l, BASE[l], sgn, p, q)
            except ZeroDivisionError: XY = None
            if XY is None: continue
            X, Y = XY
            Z = pow(X, qq, l) * pow(Y, pp, l) % l
            if pow(Z, M, l) != 1: used.append(l); break
        else: return None
    return used
def inv(a, l):
    if a % l == 0: raise ZeroDivisionError
    return pow(a, l - 2, l)
def ratio_conj(a, b, l, I):      # w = a + b i  ->  w / conj(w) mod l
    return (a + b * I) * inv(a - b * I, l) % l

# ---------- the three families (formulas from t3_cornercut_TI.py / t3_cornercut_CD.py, rewritten) ----------
# T (edge 2 sqrt2): E = 27p^2 - q^2 > 0, s = sqrt E, t = (5 + 2 sqrt2 s/q)/9, w = sqrt2(1 - 2t) + i(1 - t), e^{i delta} = (1 + 2 sqrt2 i)/3,
#   X = (w/conj w) e^{i delta}, gamma = s + 3 p i, Y = gamma/conj gamma.
def build_T(l, B, sgn, p, q):
    I, s2 = B['i'], B['s2']; s = sqrtmod(27 * p * p - q * q, l)
    if s is None or I is None or s2 is None: return None
    s = sgn * s % l
    t = (5 + 2 * s2 * s * inv(q, l)) * inv(9, l) % l
    X = ratio_conj(s2 * (1 - 2 * t), 1 - t, l, I) * (1 + 2 * s2 * I) * inv(3, l) % l
    Y = ratio_conj(s, 3 * p, l, I)
    return X, Y
# I (edge 2): Delta0 = 18(5 + sqrt5)p^2 - (6 + 2 sqrt5)q^2, s = sqrt Delta0, t = ((11 + 3 sqrt5) - 2 s/q)/(3(5 + sqrt5)),
#   w = (1 - 2t) + i phi^2 (1 - t), e^{i delta} = (-sqrt5 + 2i)/3, X = (w/conj w) e^{i delta}, gamma = -s/phi + 6 i phi p, Y = gamma/conj gamma.
def build_I(l, B, sgn, p, q):
    I, s5 = B['i'], B['s5']
    if I is None or s5 is None: return None
    s = sqrtmod(18 * (5 + s5) * p * p - (6 + 2 * s5) * q * q, l)
    if s is None: return None
    s = sgn * s % l; ph = (1 + s5) * inv(2, l) % l
    t = ((11 + 3 * s5) - 2 * s * inv(q, l)) * inv(3 * (5 + s5), l) % l
    X = ratio_conj(1 - 2 * t, ph * ph * (1 - t), l, I) * (-s5 + 2 * I) * inv(3, l) % l
    Y = ratio_conj(-s * inv(ph, l), 6 * ph * p, l, I)
    return X, Y
# C (cube edge 2): s = sqrt(6p^2 - 8q^2), c = 1 - s/q, X = w/conj w with w = sqrt2 c + i(3 - c), gamma = s + i sqrt2 p, Y = gamma/conj gamma.
def build_C(l, B, sgn, p, q):
    I, s2 = B['i'], B['s2']; s = sqrtmod(6 * p * p - 8 * q * q, l)
    if s is None or I is None or s2 is None: return None
    s = sgn * s % l; c = (1 - s * inv(q, l)) % l
    X = ratio_conj(s2 * c, 3 - c, l, I)
    Y = ratio_conj(s, s2 * p, l, I)
    return X, Y

# ---------- 1. the closed forms agree with the recorded formulas (50 digits, at sample members) ----------
print("=== 1. closed forms of X and Y against the recorded cos formulas ===")
def eia(cosv): return mp.mpc(cosv, mp.sqrt(1 - cosv**2))       # angle in (0, pi)
def unit(z): return z / abs(z)
s2, s3, s5 = mp.sqrt(2), mp.sqrt(3), mp.sqrt(5); phi = (1 + s5) / 2
for (p, q) in [(9, 46), (19, 97), (1, 5)]:        # r in (1/sqrt27, 1/sqrt24)
    r = mp.mpf(p) / q; s = mp.sqrt(27 * p * p - q * q); t = (5 + 2 * s2 * s / q) / 9
    Q = 9 * t**2 - 10 * t + 3
    ca, cb, m2 = s2 * (1 - 2 * t) / mp.sqrt(Q), s3 * (9 * t - 5) / (6 * mp.sqrt(Q)), (27 * t**2 - 30 * t + 11) / 9
    ok = abs(m2 - 8 * r * r) < 1e-40 and 5 / mp.mpf(9) < t < 2 / mp.mpf(3)
    ok &= abs(eia(ca) - unit(mp.mpc(s2 * (1 - 2 * t), 1 - t))) < 1e-40 and abs(eia(cb) - unit(mp.mpc(s, 3 * p))) < 1e-40
    chk(f"T r = {p}/{q}: t in (5/9, 2/3), m^2 = 8 r^2, e^(i alpha) = w/|w|, e^(i beta) = gamma/|gamma|", ok)
for (p, q) in [(3, 10), (5, 17), (13, 42)]:         # r in (0.28355, 0.31702)
    r = mp.mpf(p) / q; s = mp.sqrt(18 * (5 + s5) * p * p - (6 + 2 * s5) * q * q)
    t = ((11 + 3 * s5) - 2 * s / q) / (3 * (5 + s5))
    N = (15 + 3 * s5) * t**2 - (22 + 6 * s5) * t + 9 + 3 * s5
    ca = s2 * (1 - 2 * t) / mp.sqrt(N); cb = (3 * mp.sqrt(30) * t - 2 * mp.sqrt(30) - mp.sqrt(6)) / (6 * mp.sqrt(N))
    m2 = ((45 + 9 * s5) * t**2 - (66 + 18 * s5) * t + 29 + 9 * s5) / 18
    tsq = (2 + 1 / s5) / 3
    ok = abs(m2 - 4 * r * r) < 1e-40 and 2 / mp.mpf(3) < t < tsq
    ok &= abs(eia(ca) - unit(mp.mpc(1 - 2 * t, phi**2 * (1 - t)))) < 1e-40 and abs(eia(cb) - unit(mp.mpc(-s / phi, 6 * phi * p))) < 1e-40
    n0 = 18 * (5 + s5) * p * p - (6 + 2 * s5) * q * q + 36 * phi**4 * p * p
    ok &= abs(n0 - 4 * phi**2 * (36 * p * p - q * q)) < 1e-35
    chk(f"I r = {p}/{q}: t in (2/3, t_sq), m^2 = 4 r^2, e^(i alpha) = w/|w|, e^(i beta) = gamma/|gamma|, |gamma|^2 = 4 phi^2 (36p^2 - q^2)", ok)
for (p, q) in [(6, 5), (7, 6), (13, 11)]:            # r^2 in (4/3, 3/2)
    r = mp.mpf(p) / q; s = mp.sqrt(6 * p * p - 8 * q * q); c = 1 - s / q
    cAS = s2 * c / mp.sqrt(3 * c * c - 6 * c + 9); cCA = (s3 / 2) * (1 - c) / mp.sqrt(c * c - 2 * c + 3)
    ok = 0 < c < 1 and abs((c * c - 2 * c + 9) / 27 - r * r * 2 / 9) < 1e-40
    ok &= abs(eia(cAS) - unit(mp.mpc(s2 * c, 3 - c))) < 1e-40 and abs(eia(cCA) - unit(mp.mpc(s, s2 * p))) < 1e-40
    chk(f"C r = {p}/{q}: c in (0, 1), |CA| = r |AS|, e^(i phi_AS) = w/|w|, e^(i phi_CA) = gamma/|gamma|", ok)

# ---------- 2. thresholds Q0 ----------
print("=== 2. the valuation bound: 2^q' <= |N(gamma)| <= Nbound(q) fails for q >= Q0 ===")
# T: |N| <= (36p^2 - q^2)^4 < (q^2/2)^4 ; q' >= q/6.   I: |N| = (16 (36p^2 - q^2)^2)^2 < 256 (2.62 q^2)^4 ; q' >= q/6.
# C: |N| <= (8(p^2 - q^2))^4 < (4 q^2)^4 ; q' = q.     (log2 of the bound is 8 log2 q + const; the gap q'/... grows for q >= 70.)
BOUND = {'T': (6, lambda q: 8 * math.log2(q) - 4), 'I': (6, lambda q: 8 + 4 * math.log2(2.62) + 8 * math.log2(q)),
         'C': (1, lambda q: 8 + 8 * math.log2(q))}
Q0 = {}
for key, (div, lb) in BOUND.items():
    q = 2
    for qq in range(2, 100000):
        if not (qq / div > lb(qq)): q = qq + 1
    Q0[key] = q
    # beyond the scan: d/dq [q/div - lb(q)] = 1/div - 8/(q ln 2) > 0 for q > 8 div/ln 2, so the inequality stays true
    chk(f"{key}: 2^(q/{div}) > Nbound(q) for every q >= Q0 = {q} (scanned to 1e5, increasing gap beyond)", q < 100000)
# ---------- 3. CONTROLS of the certificate ----------
print("=== 3. controls ===")
def build_planted(l, B, sgn, p, q):          # X = Y = i (a root of unity): must NOT be certified
    return B['i'] % l, B['i'] % l
chk("CONTROL (planted): X = Y = i, a root of unity, is never certified", cert(build_planted, 1, 5, 1, 5) is None)
def build_dicto_T(l, B, sgn, p, q):          # T at the DICTO end t = 2/3: X = e^{2 i pi} = 1, Y = e^{2 i pi/3}
    I, s2 = B['i'], B['s2']; s3 = sqrtmod(3, l)
    t = 2 * inv(3, l) % l
    X = ratio_conj(s2 * (1 - 2 * t), 1 - t, l, I) * (1 + 2 * s2 * I) * inv(3, l) % l
    Y = ratio_conj(s3, 3, l, I)                 # (9t - 5) + 3 i m at t = 2/3 with m = 1/sqrt3: 1 + i sqrt3 (scaled)
    return X, Y
chk("CONTROL (DICTO end, T): Z is a root of unity there and is not certified", cert(build_dicto_T, 1, 5, 1, 5) is None)
chk("CONTROL: a known non-zero member is certified (T, r = 9/46)", cert(build_T, 9, 46, *(lambda f: (f.numerator, f.denominator))(Fr(54, 46))) is not None)

# ---------- 4. every member with q < Q0: exact certificate ----------
print("=== 4. every rational r = p/q in the family's range with q < Q0: exact certificate ===")
RANGE = {'T': lambda p, q: 24 * p * p < q * q < 27 * p * p,
         'I': lambda p, q: mp.mpf('0.283551') < mp.mpf(p) / q < mp.mpf('0.317020'),   # widened ends; exact ends below
         'C': lambda p, q: 4 * q * q < 3 * p * p and 2 * p * p < 3 * q * q}
IEND = None
r_sqI = mp.sqrt(((45 + 9 * s5) * ((2 + 1 / s5) / 3)**2 - (66 + 18 * s5) * ((2 + 1 / s5) / 3) + 29 + 9 * s5) / 18) / 2
r_dI = mp.sqrt(((45 + 9 * s5) * (mp.mpf(2) / 3)**2 - (66 + 18 * s5) * (mp.mpf(2) / 3) + 29 + 9 * s5) / 18) / 2
print(f"  I: r runs over ({mp.nstr(min(r_sqI, r_dI), 12)}, {mp.nstr(max(r_sqI, r_dI), 12)})")
BUILD = {'T': build_T, 'I': build_I, 'C': build_C}
for key in ('T', 'I', 'C'):
    n = 0; bad = []
    for q in range(1, Q0[key]):
        for p in range(1, 2 * q):
            if math.gcd(p, q) != 1 or not RANGE[key](p, q): continue
            if key == 'I' and not (min(r_sqI, r_dI) < mp.mpf(p) / q < max(r_sqI, r_dI)): continue
            f = Fr(6 * p, q) if key in 'TI' else Fr(p, q)
            n += 1
            if cert(BUILD[key], p, q, f.numerator, f.denominator) is None: bad.append(f"{p}/{q}")
    chk(f"{key}: all {n} members with q < {Q0[key]} certified (Z^240 != 1 mod a prime, both signs of the root)", not bad, bad[:10])

print(f"\nFINAL {'ok' if not FAILS else 'FAIL ' + str(FAILS)}  ({time.time() - T0:.0f} s)")
