"""OEIS pilot (18 Dec 2026, DICTO: "a pilot worksheet for the Hägg sum figures to submit to OEIS eventually"). Purpose: check, from
the 3D atom model of indep_3d_check.py (exact coordinates, bonds by least distance, breadth-first search), that the number of atoms
of the atomic layer d layers away reached in the least number of bonds (n = d) is A008867's T(n, k) with n = s + 2, k = a + 1,
where a and b are the numbers of + and - slanted crossings between the two layers (s = a + b; Hägg sum |a - b|): Theorem 1's
T_{s+1} + ab. A008867's terms are read from its b-file (fetched from oeis.org, results/oeis_bfiles_2026-12-18/b008867.txt). Every
atom of every stacking of period <= PMAX, layers out to distance N. Control: the cubic-diamond value T_{s+1} (b = 0 always) must
fail wherever a, b > 0. EXACT (integers). With Claude (Anthropic). Usage: layer_triangle_check.py PMAX N BFILE"""
import sys, os, itertools
PMAX, N, BF = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'indep_3d_check.py')).read()
g = {'PMAX': PMAX, 'N': N, 'itertools': itertools}; exec(src[src.index('def canon'):src.index('def bfs')].replace('global bad_deg; ', ''), g)
b = {}
for ln in open(BF):
    p = ln.split()
    if len(p) >= 2 and not ln.startswith('#'): b[int(p[0])] = int(p[1])
def A8867(n, k): return b[2 + (n - 2) * (n - 1) // 2 + k - 1]
assert [A8867(n, k) for n in range(2, 6) for k in range(1, n)] == [1, 3, 3, 6, 7, 6, 10, 12, 12, 10]
T = lambda r: r * (r + 1) // 2
seen = {}; mism = 0; ctrl_fail = 0; ctrl_n = 0
for st in g['stacks']:
    P = len(st); L = ['ABC'.index(c) for c in st]
    sign = lambda k: 1 if (L[(k + 1) % P] - L[k % P]) % 3 == 1 else -1
    nb = g['nbr_fn'](st)
    for k0 in range(P):
        for up in (0, 1):
            q0 = (L[k0], L[k0], 4 * k0 + 3 * up); dist = {q0: 0}; front = [q0]
            for n in range(1, N + 1):
                nxt = []
                for q in front:
                    for w in nb(q):
                        if w not in dist: dist[w] = n; nxt.append(w)
                front = nxt
            t0 = 2 * k0 + up; cnt = {}
            for q, n in dist.items():
                k, r = divmod(q[2], 4); t = 2 * k + (1 if r == 3 else 0)
                if n == abs(t - t0): cnt[t] = cnt.get(t, 0) + 1
            for t in range(t0 - N, t0 + N + 1):
                if t == t0: continue
                lo, hi = min(t, t0), max(t, t0)
                sg = [sign(k) for k in range((lo - 1) // 2, hi // 2) if lo <= 2 * k + 1 and 2 * k + 2 <= hi]
                a, bb = sg.count(1), sg.count(-1); s = a + bb
                if s + 2 > 50: continue
                got = cnt.get(t, 0); want = A8867(s + 2, a + 1)
                seen[(a, bb)] = seen.get((a, bb), 0) + 1; mism += got != want
                if a and bb: ctrl_n += 1; ctrl_fail += got != T(s + 1)
print(f'{len(g["stacks"])} stackings of period <= {PMAX}; layers out to distance {N}')
print(f'(a, b) pairs met: {len(seen)}, every pair with a + b <= {max(a + c for a, c in seen)}: '
      f'{all((a, c) in seen for s in range(max(x + y for x, y in seen) + 1) for a in range(s + 1) for c in [s - a])}')
print(f'layer counts compared with A008867: {sum(seen.values())}, mismatches {mism}')
print(f'control (cubic value T_(s+1)) wrong where a, b > 0: {ctrl_fail} of {ctrl_n}')
print('FINAL ok' if mism == 0 and ctrl_n and ctrl_fail == ctrl_n else 'FINAL FAIL')
