# Heptahedra angle sequence: the exact formulas (20 Dec 2026, DICTO asked for "a formula"; with Claude (Anthropic)).
# PURPOSE: state the closed formulas for a(n) (totient sums + a quadratic part) and test them against EVERY computed term of
# results/terms.txt. This program never builds a node or an angle: it only sieves Euler's totient, so it is independent of
# angle_seq.py and of its de-duplication.
# Usage: python3 formula_check.py terms.txt [d_structure.json] -> formula_check.json; prints "FINAL ok" if every term of
# O, T, C, I (R1 and R2) agrees, every control fails, and for D the residual X(n) = F_D(n) - a(n) is >= 0 at every term
# (and equal to the X(n) measured by d_structure.py where that was run). See README "Formula".
import sys, json, math
NMAXPHI = 13000
phi = list(range(NMAXPHI + 1))
for p in range(2, NMAXPHI + 1):
    if phi[p] == p:
        for k in range(p, NMAXPHI + 1, p): phi[k] -= phi[k] // p
def S(lo, hi, cond=lambda m: True): return sum(phi[m] for m in range(max(lo, 1), hi + 1) if cond(m))
odd = lambda m: m % 2 == 1
even = lambda m: m % 2 == 0
def c4(m): return sum(1 for r in range(1, m // 4 + 1) if math.gcd(r, m) == 1)      # totatives of m below m/4
def psi(n): return S(2, n + 1) + S(n + 2, 2 * n + 3, odd)                           # Farey count of one axis sector (open)
def a_O(n): return 4 * (1 + S(2, n + 1, even) + S(3, 2 * n + 3, odd))
def a_T(n): return 3 * (1 + S(2, n + 1) + S(n + 2, 2 * n + 3, odd) + S(n + 2, 2 * n, lambda m: even(m) and (m - 2 * n) % 6 == 0))
def a_C(n): return 6 * (1 + S(2, 2 * n + 3) + 2 * sum(c4(m) for m in range(2 * n + 5, 4 * n + 6, 2)))
def a_I_R2(n): return 10 * (2 * n * n + 3 * n + 3 + S(3, n + 1) + S(n + 2, 2 * n + 3, odd))
def a_I(n):
    if n == 0: return 50
    return a_I_R2(n) + 10 * (2 * (n * n // 4) - n + 1 - 2 * (n % 3 == 0))
# dodecahedron: the count without coincidences between different cones (quadratic part fitted, see d_structure.py)
def F_D_R2(n): return 12 * psi(n) + 96 * n * n + 216 * n + 129 + 9 * (-1) ** n
def F_D(n):
    if n == 0: return 162
    return 12 * psi(n) + 120 * n * n + 198 * n + 117 + 3 * (-1) ** n - 120 * (n % 3 == 0)
terms = {}
for line in open(sys.argv[1]):
    if line.startswith('#') or ':' not in line: continue
    head, vals = line.split(':'); nm, rd = head.split()[:2]; terms[(nm, rd)] = [int(x) for x in vals.split(',')]
F = {'octahedron': (a_O, a_O), 'tetrahedron': (a_T, a_T), 'cube': (a_C, a_C), 'icosahedron': (a_I, a_I_R2)}
out = {}; ok = True
for nm, (f1, f2) in F.items():
    for rd, f in (('R1', f1), ('R2', f2)):
        t = terms[(nm, rd)]; bad = [(n, t[n], f(n)) for n in range(len(t)) if t[n] != f(n)]
        ok &= not bad; out[nm + ' ' + rd] = dict(terms=len(t), mismatches=bad[:10], n_mismatch=len(bad))
        print(f"{nm} {rd}: {len(t)} terms (n = 0..{len(t) - 1}), mismatches {len(bad)} {bad[:5]}")
# controls: each formula with one piece changed must FAIL
ctl = {'O without the odd sum to 2n+3 (to 2n+1 instead)': lambda n: 4 * (1 + S(2, n + 1, even) + S(3, 2 * n + 1, odd)),
       'T without the bottom-face sum': lambda n: 3 * (1 + S(2, n + 1) + S(n + 2, 2 * n + 3, odd)),
       'C with phi/4 in place of the quarter count': lambda n: 6 * (1 + S(2, 2 * n + 3)) + 3 * S(2 * n + 5, 4 * n + 5, odd),
       'I without the 3 | n term': lambda n: a_I(n) + 20 * (n % 3 == 0 and n > 0)}
for (lab, f), nm in zip(ctl.items(), ['octahedron', 'tetrahedron', 'cube', 'icosahedron']):
    t = terms[(nm, 'R1')]; nb = sum(1 for n in range(len(t)) if t[n] != f(n)); ok &= nb > 0
    out['control: ' + lab] = nb; print(f"control ({lab}): fails at {nb} of {len(t)} terms (must be > 0)")
# dodecahedron: residual X(n) = F_D(n) - a(n)
dj = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else None
for rd, f in (('R1', F_D), ('R2', F_D_R2)):
    t = terms[('dodecahedron', rd)]; X = [f(n) - t[n] for n in range(len(t))]
    good = all(x >= 0 for x in X); same = None
    if dj: same = X[:len(dj[rd]['X'])] == dj[rd]['X']; good &= same
    ok &= good
    out['dodecahedron ' + rd] = dict(terms=len(t), X=X, X_nonneg=all(x >= 0 for x in X), equals_measured_X=same,
                                     max_X_over_n=max(x / n for n, x in enumerate(X) if n), X_over_a_last=X[-1] / t[-1], max_X_over_a=max(x / a for x, a in zip(X, t)))
    print(f"dodecahedron {rd}: {len(t)} terms; X(n) = F_D(n) - a(n) >= 0 everywhere: {all(x >= 0 for x in X)}; equal to the measured X (d_structure): {same}")
    print(f"   X = {X}")
    print(f"   max X/n = {max(x / n for n, x in enumerate(X) if n):.1f}, X/a at the last term = {X[-1] / t[-1]:.5f}, max X/a = {max(x / a for x, a in zip(X, t)):.4f}; F_D(n)/n^2 at the last term {f(len(t) - 1) / (len(t) - 1) ** 2:.4f}, a(n)/n^2 {t[-1] / (len(t) - 1) ** 2:.4f}")
pi2 = math.pi ** 2
print(f"   limits if X(n) = o(n^2) (not proved): R1 120 + 108/pi^2 = {120 + 108 / pi2:.4f}; R2 96 + 108/pi^2 = {96 + 108 / pi2:.4f}; F_D(3000)/3000^2 = {F_D(3000) / 9e6:.4f}")
lim = {'octahedron': ('36/pi^2', 36 / pi2), 'cube': ('144/pi^2', 144 / pi2), 'icosahedron': ('25 + 90/pi^2', 25 + 90 / pi2),
       'tetrahedron': ('(117/4)/pi^2 if 3 | n, (243/8)/pi^2 otherwise', None)}
for nm, (f1, _) in F.items():
    for N in (len(terms[(nm, 'R1')]) - 1, 3000):
        print(f"  {nm}: a({N})/{N}^2 = {f1(N) / N / N:.4f}   limit {lim[nm][0]}" + (f" = {lim[nm][1]:.4f}" if lim[nm][1] else f" = {117 / 4 / pi2:.4f} or {243 / 8 / pi2:.4f}"))
print(f"  tetrahedron a(n)/n^2 at n = 2999, 3000, 3001: {a_T(2999) / 2999 ** 2:.4f}, {a_T(3000) / 3000 ** 2:.4f}, {a_T(3001) / 3001 ** 2:.4f}")
print(f"  icosahedron R2: a(3000)/3000^2 = {a_I_R2(3000) / 9e6:.4f}, limit 20 + 90/pi^2 = {20 + 90 / pi2:.4f}")
json.dump(out, open('formula_check.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
