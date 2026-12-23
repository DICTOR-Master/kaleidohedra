# Counts paper (heptahedra whole shells): exact check of every closed formula against every computed term, with controls.
# DICTO · dictospheres.com. With Claude (Anthropic). Integers and fractions only (the limits are printed as exact expressions).
# Input: the study's terms (studies/2026-12-21-heptahedra-whole-shells/results/whole_shells_R1.json).
# Usage: python3 counts_check_exact.py TERMS.json
import sys, json
from fractions import Fraction
T = json.load(open(sys.argv[1]))
a = {k: v['whole_R1'] for k, v in T.items()}
N = 4 * 3001 + 10
phi = list(range(N + 1))
for p in range(2, N + 1):
    if phi[p] == p:
        for m in range(p, N + 1, p): phi[m] -= phi[m] // p
from math import gcd
def S(lo, hi, cond=lambda m: True): return sum(phi[m] for m in range(max(lo, 1), hi + 1) if cond(m))
def q(m): return sum(1 for r in range(1, m // 4 + 1) if gcd(r, m) == 1)   # 1 <= r <= m/4 prime to m
def Psi(n): return S(2, n + 1) + S(n + 2, 2 * n + 3, lambda m: m % 2)
def fO(n): return 4 * (1 + S(2, n + 1, lambda m: m % 2 == 0) + S(3, 2 * n + 3, lambda m: m % 2))
def fT(n): return 3 * (1 + Psi(n) + S(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 in (0, 4)))
def fC(n): return 6 * (1 + S(2, 2 * n + 3) + 2 * sum(q(m) for m in range(2 * n + 5, 4 * n + 6) if m % 2))
def fI(n):
    if n == 0: return 50
    return 10 * (9 * n * n // 2 + 2 * n + 4 - 2 * (n % 3 == 0) + S(3, n + 1) + S(n + 2, 2 * n + 3, lambda m: m % 2))
def FD(n):
    if n == 0: return 162
    return 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
ok = True
for nm, f in [('octahedron', fO), ('tetrahedron', fT), ('cube', fC), ('icosahedron', fI)]:
    bad = [n for n, t in enumerate(a[nm]) if f(n) != t]
    print(nm, 'terms', len(a[nm]), 'formula mismatches', len(bad)); ok &= not bad
# controls (must fail)
ctl = [('icosahedron, constant 4 -> 5', 'icosahedron', lambda n: fI(n) + 10 * (n > 0)),
       ('tetrahedron without the class 2n+4 mod 6', 'tetrahedron', lambda n: 3 * (1 + Psi(n) + S(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 == 0))),
       ('cube with r < m/4 replaced by r <= m/4 + 1', 'cube', lambda n: 6 * (1 + S(2, 2 * n + 3) + 2 * sum(q(m) + 1 for m in range(2 * n + 5, 4 * n + 6) if m % 2))),
       ('octahedron with even m up to n+2', 'octahedron', lambda n: 4 * (1 + S(2, n + 2, lambda m: m % 2 == 0) + S(3, 2 * n + 3, lambda m: m % 2)))]
for lab, nm, f in ctl:
    bad = sum(1 for n, t in enumerate(a[nm]) if f(n) != t); print('control', lab, ': mismatches', bad, '(must be > 0)'); ok &= bad > 0
X = [FD(n) - t for n, t in enumerate(a['dodecahedron'])]
print('dodecahedron terms', len(X), 'F(n) - a(n) >= 0 at all:', min(X) >= 0, 'X(0..10)', X[:11]); ok &= min(X) >= 0
# half-shell law per body piece and piece counts
for n in range(0, 50):
    out = (n + 1) * (n + 2) // 2; inw = n * (n + 1) // 2
    assert out == len([1 for x in range(n + 1) for y in range(n + 1 - x)]) and inw == len([1 for x in range(n) for y in range(n - x)])
    assert out + inw == (n + 1) ** 2
print('half-shell law n = 0..49 ok')
# divisibility
for nm, g in [('dodecahedron', 6), ('icosahedron', 10), ('cube', 12), ('tetrahedron', 3), ('octahedron', 4)]:
    from functools import reduce
    print(nm, 'gcd of terms', reduce(gcd, a[nm]), 'expected', g); ok &= reduce(gcd, a[nm]) == g
# a(n)/n^2 at the last term, as an exact fraction rounded for print, and the formula value at n = 3000
for nm, f in [('octahedron', fO), ('tetrahedron', fT), ('cube', fC), ('icosahedron', fI), ('dodecahedron', FD)]:
    n = len(a[nm]) - 1; r = Fraction(a[nm][n], n * n)
    print(nm, 'last n', n, 'a/n^2 = %.4f' % float(r), '| formula/n^2 at 2999, 3000, 3001:', ['%.4f' % (f(m) / m / m) for m in (2999, 3000, 3001)])
print('FINAL ok' if ok else 'FINAL FAIL')
