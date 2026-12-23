# Closed part F(n) of the whole-shell angle count on the Penta-die family members, checked term by term (exact integers).
# 23 Dec 2026, DICTO's avenue 3; with Claude (Anthropic).
# PURPOSE: test, on every computed shell, F(n) = AX(n) + R(n) - M(n) with
#   AX(n) = 12 Psi(n) + 6 (axis classes; structure.py: the two cones of each 60-degree sector have irrational boundary ratio),
#   R(n) = 348 i3(n) + 516 i2(n) + 168 (rays of the 348 middle cones outside the axis cones),
#   M(n) = 36 i2(n) + 24 b(n) + 54 (rays in the three mirror planes through the axis: 36 walls, 24 half-cone sectors, 54 points),
# so F(n) = 12 Psi(n) + 1566 n^2 + 2298 n + 966 + 6 (-1)^n - 960 [3 | n] (n >= 1), and a(n) = F(n) - X(n); the same for the dodecahedron
# with the formula notes' F. Controls (must fail): the dodecahedron's F on the member; the member's M with b(n) replaced by b(n+1).
import json, sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
def phi(m):
    r, k, p = m, m, 2
    while p * p <= k:
        if k % p == 0:
            while k % p == 0: k //= p
            r -= r // p
        p += 1
    if k > 1: r -= r // k
    return r
def Psi(n): return sum(phi(m) for m in range(2, n + 2)) + sum(phi(m) for m in range(n + 2, 2 * n + 4) if m % 2)
def i3(n): return (9 * n * n - 3 * n + 2) // 2
def i2(n): return 6 * n + 1 - 2 * (n % 3 == 0)
def b(n): return (5 * n - 1) // 2
def F_member(n): return 12 * Psi(n) + 1566 * n * n + 2298 * n + 966 + 6 * (-1) ** n - 960 * (n % 3 == 0)
def F_dod(n): return 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
ok = True; out = {}
for tag in ('A', 'B'):
    r = json.load(open(os.path.join(HERE, f'../results/shells_{tag}.json')))['shells']
    rows = []
    for s in r:
        n, m = s['n'], s['member']
        if n >= 1:
            ax_ok = m['AX'] == 12 * Psi(n) + 6
            r_ok = m['R'] == 348 * i3(n) + 516 * i2(n) + 168
            m_ok = m['M'] == 36 * i2(n) + 24 * b(n) + 54
            f_ok = F_member(n) == m['AX'] + m['R'] - m['M'] and m['a'] == F_member(n) - m['X']
            ok &= ax_ok and r_ok and m_ok and f_ok
            ctrl1 = F_dod(n) == m['AX'] + m['R'] - m['M']
            ctrl2 = m['M'] == 36 * i2(n) + 24 * b(n + 1) + 54
            ok &= not ctrl1 and not ctrl2
        rows.append((n, m['a'], m['X'], F_member(n) if n else None))
        if 'dodecahedron' in s and n >= 1:
            d = s['dodecahedron']; ok &= F_dod(n) == d['AX'] + d['R'] - d['M'] and d['AX'] == 12 * Psi(n) + 6
    out[tag] = rows
    print(tag, 'a(n):', [x[1] for x in rows])
    print(tag, 'X(n):', [x[2] for x in rows])
print('F(n), n = 1..40:', [F_member(n) for n in range(1, 41)])
print('F(n)/n^2 at n = 40:', F_member(40) / 1600, ' limit 1566 + 108/pi^2 =', 1566 + 108 / 3.141592653589793 ** 2)
print("FINAL ok" if ok else "FINAL FAIL")
