# Cross-check of the limit measure mu (limit_ck.py) against the exact direction sets of whole shells n (1 January 2027).
# Purpose: confirm that S_k(n)/a(n) -> c_k and that the angle distribution of the classes tends to mu.
# Classes: exact keys in Z[phi] (same construction as scripts/t3_silence.py, functions copied unchanged); angles and
# sums in floating point (observed, not a proof).  The measure mu is evaluated by a fine midpoint rule (floats).
# Usage: finite_check.py TABLE.json OUT.json n1 n2 ...
import sys, json, math
import numpy as np
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0] + '/../scripts')
from dgeo import *
table = json.load(open(sys.argv[1])); OUT = sys.argv[2]; NS = [int(x) for x in sys.argv[3:]]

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
    return np.unique(np.concatenate(K), axis=0)

phf = (1 + 5 ** 0.5) / 2; omf = complex(-0.5, 3 ** 0.5 / 2)
def zc(g): return (g[0][0] + g[0][1] * phf) + (g[1][0] + g[1][1] * phf) * omf
KS = (6, 12, 18, 24)
# mu: midpoint rule, M points per segment; mass folded to [0, 60 deg)
M = 200000; u = (np.arange(M) + 0.5) / M; NB = 60
def seg_angles(a, b): return np.angle(u * a + (1 - u) * b)
hist = np.zeros(NB); ckf = {k: 0j for k in KS}; T = 216 + 108 / math.pi ** 2
for ci in range(60):
    z = [zc(g) for g in ZC[ci]]
    if AXIS[ci]:
        nz = [v for v in z if abs(v) > 0]; parts = [(9 / math.pi ** 2, nz[0], nz[1])]
    else:
        w = [(z[i].conjugate() * z[(i + 1) % 3]).imag for i in range(3)]; parts = [(4.5 * w[i] / sum(w), z[i], z[(i + 1) % 3]) for i in range(3)]
    for wt, a, b in parts:
        th = seg_angles(a, b)
        for k in KS: ckf[k] += wt * np.exp(1j * k * th).mean() / T
        f = np.mod(th, math.pi / 3); hist += wt * np.histogram(f, bins=NB, range=(0, math.pi / 3))[0] / M / T
cdf_mu = np.cumsum(hist)
print('mu (midpoint rule, floats): c_k =', {k: round(ckf[k].real, 7) for k in KS}, ' total mass', round(cdf_mu[-1], 9))
rows = []
for n in NS:
    Kk = class_keys(*shell_triples(n)); a = len(Kk); yz = Kk[:, 0] == 0
    r = (Kk[:, 1] + Kk[:, 2] * phf) / np.where(yz, 1, Kk[:, 3])
    z = np.where(yz, Kk[:, 1].astype(float) + 0j, np.sign(Kk[:, 0]) * (r + omf)); th = np.angle(z)
    S = {k: np.exp(1j * k * th).sum() / a for k in KS}
    f = np.mod(th, math.pi / 3); f = np.where(f > math.pi / 3 - 1e-12, 0, f)
    h = np.histogram(f, bins=NB, range=(0, math.pi / 3))[0] / a; ks = float(np.max(np.abs(np.cumsum(h) - cdf_mu)))
    ok = a == table[n]['a'] if n < len(table) else None
    rows.append(dict(n=n, a=a, a_matches_table=ok, S_over_a={k: [S[k].real, S[k].imag] for k in KS}, cdf_max_diff_60bins=ks))
    print('n=%d a=%d (table %s)  Re S_k/a k=6,12,18,24: %s  |Im| max %.1e  max CDF diff (60 bins of 1 deg): %.4f'
          % (n, a, ok, [round(S[k].real, 6) for k in KS], max(abs(S[k].imag) for k in KS), ks), flush=True)
    json.dump(dict(mu_ck_float={k: ckf[k].real for k in KS}, rows=rows), open(OUT, 'w'), indent=1)
print('FINAL done')
