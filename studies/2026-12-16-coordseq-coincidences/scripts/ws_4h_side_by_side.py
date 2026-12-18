"""OEIS worksheet (4H Hagg sum triangle), DICTO 18 Dec "1 b": counts beside Hagg sums for the two atom kinds of 4H (ABAC).
For each atom: n, count S(n) (rule evaluation fast()), cubic diamond D(n), S - D, and the Corollary's products from the Hagg sums
|w_k| up and |v_k| down; FINAL ok only if S - D equals the products at every n and the counts match A403005 / A008264. EXACT.
With Claude (Anthropic). Usage: ws_4h_side_by_side.py N"""
import sys, os
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
N = int(sys.argv[1]); st = 'ABAC'; sg = [1, -1, -1, 1]           # sign of step from bilayer j to j+1
A403005 = [1,4,12,24,42,66,96,130,170,214,264,318,378,444,516,592]
A008264 = [1,4,12,25,44,67,96,130,170,214,264,319,380,445,516,592]
D = fast('ABC', 0, 0, N); ok = True
for name, k0, ref in (('hexagonal atom (bilayer B)', 1, A403005), ('cubic atom (bilayer A)', 0, A008264)):
    for up in (0, 1):
        S = fast(st, k0, up, N)
        if S[:16] != ref[:16]: continue
        wu = [0]; wd = [0]
        for j in range(N): wu.append(wu[-1] + sg[(k0 + j) % 4]); wd.append(wd[-1] + sg[(k0 - 1 - j) % 4])
        print(f'== 4H {name}, {"upper" if up else "lower"} atom; Hagg sums up |w_k| k=1..: {[abs(x) for x in wu[1:13]]}; down |v_k|: {[abs(x) for x in wd[1:13]]}')
        print('n  count  diamond  extra  products')
        for n in range(N + 1):
            kp, km = (n // 2, (n + 1) // 2) if up == 0 else ((n + 1) // 2, n // 2)
            pr = (kp * kp - wu[kp] ** 2) // 4 + (km * km - wd[km] ** 2) // 4
            if S[n] - D[n] != pr: ok = False
            if n <= 12: print(f'{n:<3}{S[n]:<7}{D[n]:<9}{S[n]-D[n]:<7}{pr}')
        break
    else: ok = False; print('no side matched', name)
print('FINAL ok' if ok else 'FINAL FAIL')
