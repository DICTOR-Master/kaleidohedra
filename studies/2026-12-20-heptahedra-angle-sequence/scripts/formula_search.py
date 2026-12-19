# Formula search on the exact heptahedra angle counts (20 Dec 2026; with Claude (Anthropic)).
# PURPOSE: test whether the exact terms (angle_seq.json, readings R1 and R2) follow (1) a linear recurrence with constant
# coefficients (equivalently a rational generating function), (2) a quasi-polynomial of degree <= 3 with period <= 30, fitted on
# the first terms and tested on HELD-OUT later terms. Also reports divisibility, a(n)/n^2 and the totient-type comparison.
# Everything exact (fractions). A fit counts only if it predicts every held-out term.
# Usage: python3 formula_search.py angle_seq.json -> formula_search.json
import sys, json
from fractions import Fraction as F
from math import gcd
from functools import reduce
def solve(M, b):
    """exact least-norm-free solve of square or overdetermined consistent system; returns x or None"""
    n = len(M[0]); A = [list(map(F, r)) + [F(v)] for r, v in zip(M, b)]; piv = []; r = 0
    for c in range(n):
        p = next((i for i in range(r, len(A)) if A[i][c] != 0), None)
        if p is None: continue
        A[r], A[p] = A[p], A[r]; A[r] = [x / A[r][c] for x in A[r]]
        for i in range(len(A)):
            if i != r and A[i][c] != 0:
                f = A[i][c]; A[i] = [x - f * y for x, y in zip(A[i], A[r])]
        piv.append(c); r += 1
    if any(all(x == 0 for x in row[:-1]) and row[-1] != 0 for row in A): return None
    x = [F(0)] * n
    for i, c in enumerate(piv): x[c] = A[i][-1]
    return x
def linrec(a, hold):
    """smallest order r (with r unknowns fitted on train, overdetermined by >= 3 equations) whose recurrence predicts the held-out terms"""
    tr = a[:len(a) - hold]
    for r in range(1, (len(tr) - 3) // 2 + 1):
        M = [tr[i:i + r] for i in range(len(tr) - r)]; b = [tr[i + r] for i in range(len(tr) - r)]
        c = solve(M, b)
        if c is None: continue
        ok = all(sum(ci * a[i + j] for j, ci in enumerate(c)) == a[i + r] for i in range(len(a) - r))
        return dict(order=r, coeffs=[str(x) for x in c], predicts_holdout=ok)
    return None
def quasipoly(a, hold, maxp=30, maxd=3):
    out = []
    tr = len(a) - hold
    for d in range(1, maxd + 1):
        for p in range(1, maxp + 1):
            if tr < p * (d + 3): break       # at least d+3 train points per residue class (>= 2 checks each)
            coef = {}; ok = True
            for s in range(p):
                ns = [n for n in range(s, tr, p)]
                c = solve([[F(n) ** k for k in range(d + 1)] for n in ns], [a[n] for n in ns])
                if c is None: ok = False; break
                coef[s] = c
            if not ok:
                out.append(dict(degree=d, period=p, predicts_holdout=False, fits_training=False)); continue
            pred = all(sum(c * F(n) ** k for k, c in enumerate(coef[n % p])) == a[n] for n in range(len(a)))
            out.append(dict(degree=d, period=p, predicts_holdout=pred, coeffs={s: [str(x) for x in c] for s, c in coef.items()} if pred else None))
            if pred: return out
    return out
res = {}
D = json.load(open(sys.argv[1]))
for nm, v in D.items():
    for rd, skip in (('R1', 0), ('R2', 0), ('R1', 5), ('R2', 5)):
        a = v[rd][skip:]; N = len(a); hold = max(10, N // 4); rd = f"{rd} from n={skip}"
        g = reduce(gcd, a); lr = linrec(a, hold); qp = quasipoly(a, hold)
        found = [q for q in qp if q['predicts_holdout']]
        res[f"{nm} {rd}"] = dict(terms=N, holdout=hold, gcd=g, a_over_n2_last=[round(v['R1'][n] / n ** 2, 5) for n in range(len(v['R1']) - 5, len(v['R1']))],
                                 linear_recurrence=lr, quasipolynomial_found=found[0] if found else None,
                                 quasipolynomial_tried=len(qp))
        print(nm, rd, 'terms', N, 'gcd', g, 'linrec', (lr['order'], lr['predicts_holdout']) if lr else None,
              'quasipoly', (found[0]['degree'], found[0]['period']) if found else f'none of {len(qp)} fits', 'a/n^2', res[f"{nm} {rd}"]['a_over_n2_last'][-1], 'max linrec order tried', (N - hold - 3) // 2, flush=True)
# control: the same searches must recover a known quasi-polynomial (n^2 + (n mod 3)) and a known recurrence (Fibonacci)
ctl_q = [n * n + n % 3 for n in range(80)]; ctl_f = [1, 1]
while len(ctl_f) < 80: ctl_f.append(ctl_f[-1] + ctl_f[-2])
cq = any(q['predicts_holdout'] for q in quasipoly(ctl_q, 20)); cl = linrec(ctl_f, 20)
ctl_ok = cq and bool(cl) and cl['predicts_holdout']
print('control quasi-polynomial found:', cq, 'control recurrence found:', bool(cl) and cl['predicts_holdout'])
json.dump(res, open('formula_search.json', 'w'), indent=1)
print("FINAL ok" if ctl_ok and len(res) == 4 * len(D) else "FINAL FAIL (control not recovered or solids missing)")
