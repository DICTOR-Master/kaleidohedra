# 8H SiC checks for OEIS Entries 6-9 (DICTO 8 Dec 2026). With Claude (Anthropic).
# (1) method 1 (Entry 2 program) = method 2 (geometric count, entry3_checks.py) at all 16 atoms of ABACBABC to n = 200;
# (2) the four classes; (3) empirical g.f. with denominator (1-x)^2 (1-x^16): the series times the denominator must be a polynomial
# (all coefficients 0 beyond some degree, checked to n = 200); (4) bond direction of each cubic class (towards an h or a c bilayer).
import sympy as sp
src = open('../2026-12-02-oeis-entry3-6H/entry3_checks.py').read(); pre = src.split("print(f\"layer types")[0]
pre = pre.replace("L6 = 'ABCACB'", "L6 = 'ABACBABC'").replace("for k in range(6)", "for k in range(8)")
exec(pre)
W = L6; T = ['h' if W[(i - 1) % 8] == W[(i + 1) % 8] else 'c' for i in range(8)]
cls = {}
for (k, u), s in m1.items(): cls.setdefault(tuple(s), []).append((k, T[k], u, T[(k - 1) % 8] if u == 0 else T[(k + 1) % 8]))
print('method 1 = method 2 at all 16 atoms to n =', NMAX, ':', same, '| layers', ''.join(T), '| classes', len(cls))
x = sp.symbols('x'); good = True
for s, who in cls.items():
    den = sp.Poly((1 - x) ** 2 * (1 - x ** 16), x); ser = sp.Poly(sum(c * x ** n for n, c in enumerate(s)), x)
    prod = (ser * den).all_coeffs()[::-1]; num = prod[:40]; tail_zero = all(c == 0 for c in prod[40:len(s)])
    good &= tail_zero; deg = max(i for i, c in enumerate(num) if c != 0)
    print(f'{len(who)} atoms {who}: first {",".join(map(str, s[:12]))}; g.f. numerator degree {deg}, tail zero to n = {len(s) - 1}: {tail_zero}')
    print('   numerator:', ' + '.join(f'{c}*x^{i}' for i, c in enumerate(num[:deg + 1]) if c))
print('FINAL ok' if same and len(cls) == 4 and good else 'FINAL FAIL')
