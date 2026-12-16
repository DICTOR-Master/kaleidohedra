"""Every atom kind of every stacking of period <= PMAX: shell counts AND shell shapes (pairwise distances) to N; for every pair with
equal counts to N, the first shell where the shapes differ (or 'none to N'). DICTO 16 Dec 2026 (shell counts across stackings ->
parent structures). Float distances rounded to 1e-4 (survey). With Claude (Anthropic)."""
import os, itertools, numpy as np
from collections import defaultdict
exec(open('shell_solids.py').read().split('WORDS = os.environ')[0])
PMAX = int(os.environ.get('PMAX', '8')); N = int(os.environ.get('N', '6'))
def canon(s):
    p = len(s); best = None
    for t in [s, s[::-1]]:
        for r in range(p):
            u = t[r:] + t[:r]; m = {}
            for c in u:
                if c not in m: m[c] = 'ABC'[len(m)]
            out = ''.join(m[c] for c in u)
            best = out if best is None or out < best else best
    return best
words = set()
for p in range(2, PMAX + 1):
    for w in itertools.product('ABC', repeat=p):
        w = ''.join(w)
        prim = not any(p % q == 0 and w == w[:q] * (p // q) for q in range(1, p))
        if prim and all(w[i] != w[(i + 1) % p] for i in range(p)): words.add(canon(w))   # primitive words only (16 Dec fix: ABAB = AB)
groups = defaultdict(list)
for st in sorted(words, key=lambda x: (len(x), x)):
    for k in range(len(st)):
        for u in (0, 1):
            S = shells(st, k, u, N); cnt = tuple(len(x) for x in S)
            groups[cnt].append((st, k, u, [shape_key([pos(v) for v in S[n]]) for n in range(1, N + 1)]))
print(len(words), 'stackings', sum(len(g) for g in groups.values()), 'atoms', len(groups), 'count sequences to n =', N, flush=True)
stat = defaultdict(int)
for cnt, g in groups.items():
    pols = {x[0] for x in g}
    if len(pols) < 2: continue
    for a, b in itertools.combinations(g, 2):
        if a[0] == b[0]: continue
        d = next((n + 1 for n in range(N) if a[3][n] != b[3][n]), None)
        stat[d] += 1
        if d is None: print(f'   SAME SHAPES to n = {N}: {a[0]} k{a[1]} u{a[2]} ~ {b[0]} k{b[1]} u{b[2]}', flush=True)
print('cross-polytype pairs with equal counts, by first shell where shapes differ:', dict(sorted(stat.items(), key=lambda t: (t[0] is None, t[0] or 0))))
print('survey report (no claim)')
