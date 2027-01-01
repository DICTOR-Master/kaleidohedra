"""Assemble the constant c (sum_{n<=N} X(n) = (c/2) N^2 + o(N^2)), Res_{s=2} Z_D, and the checks.
usage: analyze.py K.json T.json input-table-0-320.json out.json"""
import json, sys, math
from math import gcd
K = json.load(open(sys.argv[1])); T = json.load(open(sys.argv[2])); tab = json.load(open(sys.argv[3]))
E = K['E']; keys = sorted(K['K'])
def rich(vals):                      # E doubling: K(E) = K - C/E - D/E^2 ; two Richardson steps
    r1 = [2 * b - a for a, b in zip(vals, vals[1:])]
    r2 = [(4 * b - a) / 3 for a, b in zip(r1, r1[1:])]
    return r1, r2
assert all(b == 2 * a for a, b in zip(E, E[1:]))
tot = [sum(K['K'][k][i] for k in keys) for i in range(len(E))]
r1, r2 = rich(tot)
Kinf = r2[-1]; Kerr = max(abs(r2[-1] - r2[-2]), abs(r1[-1] - r2[-1]))
per = {k: rich(K['K'][k])[1][-1] for k in keys}
cL = 4.5 - 27 / (4 * math.pi ** 2)
c = 24 * Kinf + cL
resF2 = 258 + 420 / math.pi ** 2
out = {'E': E, 'partial_sum_K': tot, 'richardson1': r1, 'richardson2': r2, 'K_total': Kinf, 'K_err_est': Kerr,
       'K_per_map_forms': per, 'K_A': sum(v for k, v in per.items() if k[0] == 'A'), 'K_B': sum(v for k, v in per.items() if k[0] == 'B'),
       'c_L': cL, 'c_X': c, 'Res2_ZF': resF2, 'Res2_ZD': resF2 - c}
# direct sums of A + B (divisor pairs, exact integers)
dd = {int(n): sum(v.values()) for n, v in T['checkpoints'].items()}
out['direct_AB_over_N2'] = {n: dd[n] / n ** 2 for n in sorted(dd) if n in (10000, 20000, 50000, 100000, 200000, 400000)}
out['direct_minus_K'] = {n: dd[n] / n ** 2 - Kinf for n in out['direct_AB_over_N2']}
ds = {f'{k}': T['checkpoints'][str(T['N'])][k] / T['N'] ** 2 - per[k] for k in keys}
out['per_key_direct_minus_K_at_N'] = ds
# the table to 320: X, A, B; L(n) of Theorem 5(b)
def cprime(M): return sum(1 for b in range(1, (M + 1) // 2) if 2 * b < M and gcd(b, M) == 1 and b % 3)
def L(n):
    s = 0
    for N in (n, n + 1, n + 2):
        if N % 2 == 0 and N >= 6:
            f4 = 1 if N % 4 == 0 else 0
            s += (N // 2 - 1 - f4) // 2 - f4 * cprime(N // 2)
    return s
ab = T['AplusB']
rows = []; SX = SAB = SL = 0
for row in tab[1:]:
    n = row['n']; X = row['X']; A, B = row['parts']['A'], row['parts']['B']
    assert A + B == ab[n - 1]
    SX += X; SAB += 12 * (A + B); SL += 12 * L(n)
    if n in (20, 40, 80, 160, 320):
        rows.append({'N': n, 'sumX/N2': SX / n ** 2, '12sumAB/N2': SAB / n ** 2, '12sumL/N2': SL / n ** 2,
                     'rest/N2': (SX - SAB - SL) / n ** 2, 'sumX/N2 - c/2': SX / n ** 2 - c / 2})
out['check_320'] = rows
# exponent of the rest between doublings
out['rest_growth_exponents'] = [math.log(((b['rest/N2']) * b['N'] ** 2) / ((a['rest/N2']) * a['N'] ** 2)) / math.log(2) for a, b in zip(rows, rows[1:])]
json.dump(out, open(sys.argv[4], 'w'), indent=1)
for k in ('partial_sum_K', 'richardson1', 'richardson2', 'K_total', 'K_err_est', 'K_A', 'K_B', 'c_L', 'c_X', 'Res2_ZF', 'Res2_ZD', 'direct_AB_over_N2', 'direct_minus_K', 'check_320', 'rest_growth_exponents'):
    print(k, out[k])
