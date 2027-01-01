# Task 1: spectrum of the remainder X(n) of the dodecahedron count (pilot, 1 January 2027).
# Purpose: is there a hidden period, or a signal at frequencies tied to 5 or phi, once the best
# quasi-polynomial-plus-totient part is removed?  Fit: exact least squares over Q (Fractions);
# spectra: floats, exploratory only.
# Usage: t1_spectrum.py TABLE.json PAPER_TSV OUT.json
import sys, json, math
from fractions import Fraction as Fr
import numpy as np

T = json.load(open(sys.argv[1])); tsv = [l.split('\t') for l in open(sys.argv[2]).read().split('\n')[1:] if l.strip()]
assert [r['n'] for r in T] == list(range(321))
tsv_ok = len(tsv) == 321 and all(int(t[3]) == T[int(t[0])]['X'] and int(t[4]) == T[int(t[0])]['X_lin'] for t in tsv)
N = range(1, 321)
series = {'X': [T[n]['X'] for n in N], 'X_lin': [T[n]['X_lin'] for n in N], 'X_quad': [T[n]['X_quad'] for n in N]}
for L in 'ABCDE': series['lin_' + L] = [T[n]['parts'][L] for n in N]

PH = list(range(700))
for p in range(2, 700):
    if PH[p] == p:
        for k in range(p, 700, p): PH[k] -= PH[k] // p
P = 12
def regressors(n):
    r = [1 if n % P == c else 0 for c in range(P)] + [n if n % P == c else 0 for c in range(P)]
    return r + [PH[n], PH[n + 1], PH[n + 2], PH[2 * n + 1], PH[2 * n + 3]]
names = ['[n=%d mod 12]' % c for c in range(P)] + ['n[n=%d mod 12]' % c for c in range(P)] + ['phi(n)', 'phi(n+1)', 'phi(n+2)', 'phi(2n+1)', 'phi(2n+3)']

def solve_exact(Mx, y):
    # normal equations over Q, Gauss-Jordan
    k = len(Mx[0]); A = [[Fr(sum(Mx[i][a] * Mx[i][b] for i in range(len(Mx)))) for b in range(k)] + [Fr(sum(Mx[i][a] * y[i] for i in range(len(Mx))))] for a in range(k)]
    for c in range(k):
        p = next(r for r in range(c, k) if A[r][c] != 0); A[c], A[p] = A[p], A[c]
        A[c] = [v / A[c][c] for v in A[c]]
        for r in range(k):
            if r != c and A[r][c] != 0: f = A[r][c]; A[r] = [u - f * v for u, v in zip(A[r], A[c])]
    return [A[r][k] for r in range(k)]

Mx = [regressors(n) for n in N]
out = {'fit_regressors': names, 'period_P': P}
golden = {'1/5': 0.2, '2/5': 0.4, '1/phi^2 (= 1/phi aliased)': (3 - 5 ** 0.5) / 2, '1/(2 phi)': (5 ** 0.5 - 1) / 4}
for key, y in series.items():
    c = solve_exact(Mx, y)
    res = [Fr(y[i]) - sum(c[j] * Mx[i][j] for j in range(len(c))) for i in range(len(y))]
    rss = sum(r * r for r in res); tss = sum((Fr(v) - Fr(sum(y), len(y))) ** 2 for v in y)
    R = np.array([float(r) for r in res]); R = R - R.mean()
    # periodogram (floats, exploratory): frequencies f = k/320, k = 1..160
    F = np.fft.rfft(R); pw = np.abs(F[1:]) ** 2 / len(R); fr = np.arange(1, len(pw) + 1) / len(R)
    top = np.argsort(pw)[::-1][:10]
    # nearest rational with denominator <= 12 for each top frequency
    def nearq(f):
        best = min(((abs(f - a / q), a, q) for q in range(1, 13) for a in range(0, q + 1)), key=lambda t: t[0]); return '%d/%d' % (best[1], best[2]) if best[0] < 0.6 / len(R) else '-'
    med = float(np.median(pw))
    gold = {g: float(pw[int(round(v * len(R))) - 1] / med) for g, v in golden.items()}
    # residues n mod m: exact class means of the residual, and the between-class share of the variance (float)
    resid_m = {}
    for m in range(2, 17):
        cls = [[res[i] for i in range(len(res)) if (i + 1) % m == r] for r in range(m)]
        means = [sum(c_) / len(c_) for c_ in cls]
        gm = sum(res) / len(res)
        between = sum(len(cls[r]) * (means[r] - gm) ** 2 for r in range(m))
        resid_m[m] = {'between_share': float(between / rss) if rss else 0.0, 'means': [str(v) for v in means]}
    out[key] = {'coeffs': [str(v) for v in c], 'R2_exact': str(1 - rss / tss) if tss else 'const', 'R2': float(1 - rss / tss) if tss else None,
                'residual_exact_first20': [str(r) for r in res[:20]],
                'periodogram_top10': [(round(float(fr[i]), 5), nearq(fr[i]), round(float(pw[i] / med), 2)) for i in top],
                'golden_freq_power_over_median': gold, 'residue_between_share': {m: round(v['between_share'], 4) for m, v in resid_m.items()},
                'residue_means_exact': {m: v['means'] for m, v in resid_m.items() if m in (5, 7, 9, 10, 11, 12)}}
    print(key, 'R2=%.4f' % out[key]['R2'] if out[key]['R2'] is not None else '', 'top:', out[key]['periodogram_top10'][:6], 'golden:', {g: round(v, 2) for g, v in gold.items()},
          'mod-m share:', {m: round(v, 3) for m, v in out[key]['residue_between_share'].items() if m in (2, 3, 4, 5, 6, 10, 12)}, flush=True)

# Arithmetic control (float, exploratory): correlation of the X residual with divisor-type functions of the five forms
def tau(m): return sum(1 for d in range(1, m + 1) if m % d == 0)
def sq(m): return sum(PH[s] for s in range(2, int(m ** 0.5) + 1) if m % (s * s) == 0)
c = solve_exact(Mx, series['X']); res = np.array([float(Fr(series['X'][i]) - sum(c[j] * Mx[i][j] for j in range(len(c)))) for i in range(320)])
ctrl = {}
for nm, f in (('tau', tau), ('sum phi(s), s^2 | N', sq)):
    for lab, fn in (('n', lambda n: n), ('n+1', lambda n: n + 1), ('n+2', lambda n: n + 2), ('2n+1', lambda n: 2 * n + 1), ('2n+3', lambda n: 2 * n + 3)):
        v = np.array([f(fn(n)) for n in N], float); ctrl['%s(%s)' % (nm, lab)] = round(float(np.corrcoef(res, v)[0, 1]), 3)
out['X_residual_correlations_float'] = ctrl; print('correlations of X residual:', ctrl)
json.dump(out, open(sys.argv[3], 'w'), indent=1)
print('FINAL ok' if tsv_ok else 'FINAL FAIL (table differs from the paper data)')
