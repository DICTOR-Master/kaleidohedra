# Task 3: silence of the direction set round the axis (pilot, 1 January 2027).
# Purpose: is the set of classes (half-planes round the axis) of whole shell n silent in some harmonic degree k,
# i.e. sum over classes of e^{ik theta} = 0, and do the silent degrees follow a pattern in n?
# The set is invariant under the rotations by 60 degrees (3-fold rotation and central inversion), so it is silent in
# every k not divisible by 6 (symmetry).  For k = 6j, e^{ik theta} = w^{3j} with w = z / conj(z) in Q(sqrt5, omega).
# Exact test: reduce the sum modulo a prime ideal above p (p = 1 mod 15, so sqrt5 and omega lie in F_p); a non-zero
# residue, with every denominator a unit mod p, proves the sum is non-zero.  Floats only for the exploratory spectrum.
# Usage: t3_silence.py NMAX JMAX TABLE.json OUT.json
import sys, json, math, random
import numpy as np
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0])
from dgeo import *
NMAX, JMAX = int(sys.argv[1]), int(sys.argv[2]); table = json.load(open(sys.argv[3])); OUT = sys.argv[4]

def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
def levels(n): return sorted(set(divs(n + 1) + divs(2 * n + 3) + (divs(n) + divs(n + 2) + divs(2 * n + 1) if n >= 1 else [])))
def present(a, b, c, n):
    s = a + b + c; nodd = (a % 2) + (b % 2) + (c % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0)
    one = (nodd == 1) & (ev > 0); pos = (a > 0) & (b > 0) & (c > 0); s = np.where(s == 0, 1, s)
    p = ((n + 1) % s == 0) | (one & ((2 * n + 3) % s == 0))
    if n >= 1: p |= (n % s == 0) | (pos & ((n + 2) % s == 0)) | (one & ((2 * n + 1) % s == 0))
    return p
def level_triples(d):
    g = np.arange(d + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); k = A_ + B_ <= d; A_, B_ = A_[k], B_[k]; C_ = d - A_ - B_
    k = np.gcd(np.gcd(A_, B_), C_) == 1; return A_[k], B_[k], C_[k]
def shell_triples(n):
    P = [[], [], []]
    for d in levels(n):
        a, b, c = level_triples(d); m = present(a, b, c, n)
        for q, x in zip(P, (a, b, c)): q.append(x[m])
    return [np.concatenate(q) for q in P]
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
def class_keys(ta, tb, tc):
    K = []
    for ci in range(60):
        g1, g2, g3 = FZ[ci]
        x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
        K.append(k[~onax])
    return np.unique(np.concatenate(K), axis=0)     # key = (sgn y, t0, t1, N): x/y = (t0 + t1 phi)/N; y = 0: (0, sgn x, 0, 0)

# primes p = 1 mod 15 below 2^30, with phi and omega in F_p
def isprime(m): return m > 1 and all(m % q for q in range(2, int(m ** 0.5) + 1))
random.seed(1); PR = []
m = (1 << 30) - ((1 << 30) % 15) + 1
while len(PR) < 3:
    m -= 15
    if not isprime(m): continue
    while True:
        h = pow(random.randrange(2, m - 1), (m - 1) // 5, m)
        if h != 1: break
    while True:
        om = pow(random.randrange(2, m - 1), (m - 1) // 3, m)
        if om != 1: break
    ph = (h + pow(h, 4, m) + 1) % m; assert (ph * ph - ph - 1) % m == 0 and (om * om + om + 1) % m == 0
    PR.append((m, ph, om))
def powmod(x, e, p):
    r = np.ones_like(x); b = x.copy()
    while e:
        if e & 1: r = (r * b) % p
        b = (b * b) % p; e >>= 1
    return r

rows = []; allok = True
for n in range(1, NMAX + 1):
    K = class_keys(*shell_triples(n)); a = len(K); ok = a == table[n]['a']; allok &= ok
    yz = K[:, 0] == 0; s_, t0, t1, N = (K[:, i] for i in range(4))
    # floats (exploratory): theta of each class
    phf = (1 + 5 ** 0.5) / 2; omf = complex(-0.5, 3 ** 0.5 / 2)
    r = (t0 + t1 * phf) / np.where(yz, 1, N)
    z = np.where(yz, K[:, 1].astype(float) + 0j, np.sign(s_) * (r + omf))
    th = np.angle(z)
    spec = {k: abs(np.exp(1j * k * th).sum()) / a for k in range(1, 6 * JMAX + 1)}
    off6 = max(v for k, v in spec.items() if k % 6)
    # exact modular sums for k = 6j
    res = {}
    for (p, ph, om) in PR:
        tt = (t0 % p + (t1 % p) * ph) % p; Nn = N % p
        num = (tt + Nn * om) % p; den = (tt + Nn * ((om * om) % p)) % p
        num = np.where(yz, 1, num); den = np.where(yz, 1, den)
        if np.any(den == 0) or np.any(num == 0): res[p] = None; continue
        w = (num * powmod(den, p - 2, p)) % p; w3 = powmod(w, 3, p); cur = np.ones_like(w3); sums = []
        for j in range(1, JMAX + 1):
            cur = (cur * w3) % p; sums.append(int(cur.sum() % p))
        res[p] = sums
    nonzero = [j for j in range(1, JMAX + 1) if any(res[p] is not None and res[p][j - 1] != 0 for p in res)]
    silent_cand = [6 * j for j in range(1, JMAX + 1) if j not in nonzero]
    rows.append(dict(n=n, a=a, a_matches_table=bool(ok), max_float_off_multiples_of_6=off6,
                     float_abs_over_a={k: round(v, 5) for k, v in spec.items() if k % 6 == 0},
                     proved_nonzero_k=[6 * j for j in nonzero], silent_candidates_k=silent_cand))
    print('n=%2d a=%6d (table %s) max|S_k|/a for 6 !| k: %.1e; k=6j proved non-silent: %d of %d; candidates: %s; |S_k|/a k=6,12,18,24,30: %s'
          % (n, a, ok, off6, len(nonzero), JMAX, silent_cand, [round(spec[k], 4) for k in (6, 12, 18, 24, 30)]), flush=True)
    json.dump(dict(primes=[p for p, _, _ in PR], rows=rows), open(OUT, 'w'), indent=1)
print('FINAL ok' if allok else 'FINAL FAIL (class count differs from table)')
