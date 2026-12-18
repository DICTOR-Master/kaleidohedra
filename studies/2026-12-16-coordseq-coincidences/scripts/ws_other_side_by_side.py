"""DICTO 18 Dec "do some other counts": counts beside Hagg sums, as in ws_4h_side_by_side.py, for other polytypes
(2H, 6H, 8H, 9R, 12R). For every atom (each bilayer, lower and upper atom): count S(n) (rule evaluation fast()),
cubic diamond D(n), S - D, and the Corollary's products from the Hagg sums |w_k| up and |v_k| down.
Hagg sign of the step from bilayer j to j+1 = +1 if the next letter follows cyclically (A->B->C->A), else -1.
FINAL ok only if S - D equals the products at every n <= N for every atom. EXACT (integers).
With Claude (Anthropic). Usage: ws_other_side_by_side.py N"""
import sys, os
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'published_check.py')).read(); g = {}
exec(src[src.index('def fast'):src.index("g['N'] = 40")], g); fast = g['fast']
N = int(sys.argv[1]); SHOW = 12
TYPES = [('2H', 'AB'), ('6H', 'ABCACB'), ('8H', 'ABACBABC'), ('9R', 'ABACACBCB'), ('12R', 'ABCBCABABCAC')]
nxt = {'A': 'B', 'B': 'C', 'C': 'A'}
D = fast('ABC', 0, 0, N); ok = True
for tname, st in TYPES:
    P = len(st); sg = [1 if st[(j + 1) % P] == nxt[st[j]] else -1 for j in range(P)]
    assert all(st[j] != st[(j + 1) % P] for j in range(P)), tname
    seen = {}
    print(f'#### {tname} ({st}); Hagg signs {"".join("+" if s > 0 else "-" for s in sg)}')
    for k0 in range(P):
        for up in (0, 1):
            S = fast(st, k0, up, N)
            wu = [0]; wd = [0]
            for j in range(N): wu.append(wu[-1] + sg[(k0 + j) % P]); wd.append(wd[-1] + sg[(k0 - 1 - j) % P])
            for n in range(N + 1):
                kp, km = (n // 2, (n + 1) // 2) if up == 0 else ((n + 1) // 2, n // 2)
                pr = (kp * kp - wu[kp] ** 2) // 4 + (km * km - wd[km] ** 2) // 4
                if S[n] - D[n] != pr: ok = False; print('MISMATCH', tname, k0, up, n)
            key = tuple(S)
            if key in seen: continue
            seen[key] = (k0, up)
            kind = 'hexagonal' if st[(k0 - 1) % P] == st[(k0 + 1) % P] else 'cubic'
            print(f'== {tname} {kind} atom, bilayer {k0 + 1} ({st[k0]}), {"upper" if up else "lower"} atom')
            print(f'   Hagg sums up {[abs(x) for x in wu[1:SHOW + 1]]}  down {[abs(x) for x in wd[1:SHOW + 1]]}')
            print(f'   count   {S[:SHOW + 1]}')
            print(f'   extra   {[S[n] - D[n] for n in range(SHOW + 1)]}')
    print(f'   {len(seen)} distinct count sequence(s) in {tname}')
print(f'diamond {D[:SHOW + 1]}')
print('FINAL ok' if ok else 'FINAL FAIL')
