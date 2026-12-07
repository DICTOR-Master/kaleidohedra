# OEIS Entry 5 (companion of Entry 4: the cubic atoms bonded to the OTHER cubic bilayer). Built from entry4_checks.py.
# OEIS Entry 4 (DICTO 7 Dec 2026: "prepare a worksheet"): 6H polytype (ABCACB), cubic-bilayer atoms whose three interlayer bonds go to the
# neighbouring hexagonal bilayer. Checks: (1) method 1 (Entry 2 program, unchanged) = method 2 (geometric count, entry3_checks.py) at every
# atom to n = 200; (2) the atoms whose interlayer bonds point to an h bilayer are exactly the class with these terms; (3) ENTRIES.md data;
# (4) the g.f. in ENTRIES.md matches to n = 200; negative control: the other cubic class differs. With Claude (Anthropic).
import sys, sympy as sp
src = open('../2026-12-02-oeis-entry3-6H/entry3_checks.py').read()
exec(src.split('# negative control')[0].split("print(f\"layer types")[0])
L6 = 'ABCACB'; T = ['h' if L6[(i - 1) % 6] == L6[(i + 1) % 6] else 'c' for i in range(6)]
# interlayer bonds: lower atom (u = 0) bonds down to bilayer i-1, upper atom (u = 1) bonds up to bilayer i+1
toh = {(k, u) for k in range(6) for u in (0, 1) if T[k] == 'c' and T[(k - 1) % 6 if u == 0 else (k + 1) % 6] == 'h'}
other = {(k, u) for k in range(6) for u in (0, 1) if T[k] == 'c'} - toh
toh, other = other, toh
s_toh = {tuple(m1[x]) for x in toh}; s_oth = {tuple(m1[x]) for x in other}
a = list(next(iter(s_toh))) if len(s_toh) == 1 else None
ent = [1,4,12,24,43,67,96,130,169,213,264,319,380,445,516,591,673,760,852,949,1051,1158,1272,1390,1514,1642,1776,1914,2059,2209,2364,2524,2689,2859,3036,3217,3404,3595,3792,3993,4201,4414,4632,4855,5083,5316,5556,5800,6050,6304,6564,6828,7099,7375,7656,7942,8233,8529]
x = sp.symbols('x'); num = 1 + 2*x + 5*x**2 + 4*x**3 + 7*x**4 + 5*x**5 + 5*x**6 + 5*x**7 + 5*x**8 + 5*x**9 + 7*x**10 + 4*x**11 + 5*x**12 + 2*x**13 + x**14
ser = sp.series(num / ((1 - x)**2 * (1 - x**12)), x, 0, NMAX + 1).removeO(); gf = [int(ser.coeff(x, n)) for n in range(NMAX + 1)]
print('method 1 = method 2 at all 12 atoms to n =', NMAX, ':', same); print('layer types:', ''.join(T), '| cubic atoms bonded to the other c bilayer:', sorted(toh))
print('those atoms give one sequence:', len(s_toh) == 1, '| ENTRIES.md data (n = 0..57) equal:', a is not None and a[:58] == ent)
print('g.f. in ENTRIES.md matches to n =', NMAX, ':', a is not None and gf == a[:NMAX + 1])
print('negative control: the other cubic atoms give a different sequence:', s_oth != s_toh, sorted(s_oth)[0][:12] if s_oth else None)
print('DATA (for the worksheet):', ','.join(map(str, a[:51])) if a else None)
print('FINAL ok' if a is not None and a[:58] == ent and gf == a[:NMAX + 1] and s_oth != s_toh and same else 'FINAL FAIL')
