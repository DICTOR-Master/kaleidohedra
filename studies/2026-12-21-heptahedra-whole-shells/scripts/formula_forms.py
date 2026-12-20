# Test the 20 Dec formula FORMS against the whole-shell terms (21 Dec 2026). Exact integer arithmetic; no node is built.
# O, C: old formulas fO, fC (proved in Lean for the build-only terms) compared term by term.
# T: new - 3(1 + Psi(n)) = 3 S(n); S(n) searched as old third sum + one more totient sum over n+al..2n+be, parity/residue class mod 6.
# I: new - 10(Sum phi[3..n+1] + Sum phi[n+2..2n+3 | odd]) = 10 Q(n): Q fitted by a quadratic quasi-polynomial (period 1..12) on the
#    first half, checked on the rest. D: new - 12 Psi(n) likewise (period 1..12); the old D had an irregular residual X(n).
import json, itertools
from fractions import Fraction as Fr
r = json.load(open('../results/whole_shells_R1.json')); N = 1300
phi = list(range(N + 1))
for p in range(2, N + 1):
    if phi[p] == p:
        for k in range(p, N + 1, p): phi[k] -= phi[k] // p
def S(lo, hi, cond=lambda m: True): return sum(phi[m] for m in range(max(lo, 1), hi + 1) if cond(m))
def Psi(n): return S(2, n + 1) + S(n + 2, 2 * n + 3, lambda m: m % 2)
def fO(n): return 4 * (1 + S(2, n + 1, lambda m: m % 2 == 0) + S(3, 2 * n + 3, lambda m: m % 2))
def fT(n): return 3 * (1 + Psi(n) + S(n + 2, 2 * n, lambda m: m % 2 == 0 and m % 6 == (2 * n) % 6))
def q4(m): return sum(1 for rr in range(1, m) if 4 * rr < m and __import__('math').gcd(rr, m) == 1)
def fC(n): return 6 * (1 + S(2, 2 * n + 3) + 2 * sum(q4(m) for m in range(2 * n + 5, 4 * n + 6) if m % 2))
out = {}
for nm, f in (('octahedron', fO), ('cube', fC)):
    a = r[nm]['whole_R1']; mism = [n for n in range(len(a)) if f(n) != a[n]]; out[nm] = dict(old_formula_terms=len(a), mismatches=mism)
    print(nm, 'old formula vs whole terms: mismatches', mism, 'of', len(a))
a = r['tetrahedron']['whole_R1']; b = r['tetrahedron']['build_R1_recomputed']
out['tetrahedron'] = dict(old_formula_mismatch_first=next((n for n in range(len(a)) if fT(n) != a[n]), None))
found = []
for al, be, par, res6 in itertools.product(range(-2, 4), range(-6, 4), ('even', 'odd', 'all'), list(range(-1, 6))):
    def cond(m, n): return ((par == 'all') or (par == 'even' and m % 2 == 0) or (par == 'odd' and m % 2)) and (res6 < 0 or m % 6 == (2 * n + res6) % 6)
    if all(fT(n) + 3 * S(n + al, 2 * n + be, lambda m: cond(m, n)) == a[n] for n in range(len(a))): found.append((al, be, par, res6))
out['tetrahedron']['one_more_sum_forms_fitting_all'] = found
print('T: forms fT + 3 Sum phi[n+al..2n+be | parity, m = 2n+res mod 6] fitting all', len(a), 'terms:', found[:10])
def qfit(vals, P, ntrain):
    # quadratic per residue class n mod P, fitted exactly on the training terms (n >= 1), checked on all n >= 1
    co = {}
    for c in range(P):
        pts = [(n, vals[n]) for n in range(1, ntrain) if n % P == c][:3]
        if len(pts) < 3: return None
        (x0, y0), (x1, y1), (x2, y2) = pts
        M = [[x0 * x0, x0, 1], [x1 * x1, x1, 1], [x2 * x2, x2, 1]]
        import numpy as np
        sol = np.linalg.solve(np.array(M, float), np.array([y0, y1, y2], float)); co[c] = [Fr(s).limit_denominator(1000) for s in sol]
    bad = [n for n in range(1, len(vals)) if co[n % P][0] * n * n + co[n % P][1] * n + co[n % P][2] != vals[n]]
    return co, bad
for nm, base, fac in (('icosahedron', lambda n: 10 * (S(3, n + 1) + S(n + 2, 2 * n + 3, lambda m: m % 2)), 10), ('dodecahedron', lambda n: 12 * Psi(n), 1)):
    a = r[nm]['whole_R1']; Q = [a[n] - base(n) for n in range(len(a))]; best = None
    for P in range(1, 13):
        z = qfit(Q, P, len(a) // 2)
        if z and (best is None or len(z[1]) < len(best[2])): best = (P, z[0], z[1])
    out[nm] = dict(residual_first=Q[:21], best_period=best[0], mismatches_of_quasipolynomial=len(best[2]), terms=len(a) - 1,
                   coefficients={k: [str(x) for x in v] for k, v in best[1].items()}, first_mismatches=best[2][:20])
    print(nm, 'new - axis-cone totient part, first:', Q[:12], '; best quadratic quasi-polynomial period', best[0], 'mismatches', len(best[2]), 'of', len(a) - 1, best[2][:12])
# New closed forms found above, restated and checked term by term (21 Dec): T and I.
def fT2(n): return 3 * (1 + Psi(n) + S(n + 2, 2 * n, lambda m: m % 2 == 0 and m % 6 in ((2 * n) % 6, (2 * n + 4) % 6)))
def fI2(n): return 50 if n == 0 else 10 * (9 * n * n // 2 + 2 * n + 4 - 2 * (n % 3 == 0) + S(3, n + 1) + S(n + 2, 2 * n + 3, lambda m: m % 2))
for nm, f in (('tetrahedron', fT2), ('icosahedron', fI2)):
    a = r[nm]['whole_R1']; mism = [n for n in range(len(a)) if f(n) != a[n]]; out[nm]['restated_formula_mismatches'] = mism; out[nm]['restated_formula_terms'] = len(a)
    print(nm, 'restated formula mismatches', mism, 'of', len(a))
# control: change one piece (drop the 2n+4 class for T; 2n+5 for I) must fail
c1 = sum(1 for n in range(len(r['tetrahedron']['whole_R1'])) if fT(n) != r['tetrahedron']['whole_R1'][n])
c2 = sum(1 for n in range(len(r['icosahedron']['whole_R1'])) if (fI2(n) + (10 if n else 0)) != r['icosahedron']['whole_R1'][n])
out['controls'] = dict(T_without_new_class_fails_at=c1, I_plus_10_fails_at=c2); print('controls fail at', c1, c2)
json.dump(out, open('../results/formula_forms.json', 'w'), indent=1)
print('FINAL ok' if not out['tetrahedron']['restated_formula_mismatches'] and not out['icosahedron']['restated_formula_mismatches'] and c1 and c2 else 'FINAL FAIL')
