"""Hagg Sum (#138) OEIS candidates (22 Dec 2026; DICTO: up to three new sequences from #138 for the OEIS slots). Purpose: the terms of the
cell-contact sequences (atoms at contact distance n in the network of touching atomic cells, #138 Theorem 4) and their partial sums
(atoms within n contact steps, #138 Proposition 5) for cubic diamond 3C (word c), lonsdaleite 2H (h), the atoms of 4H (ch) and 6H (cch),
THREE independent ways, all exact integers:
 (1) Theorem 4 as coded in cc_rule.predict: sigma_n(t) = largest size of an n-step walk to layer t, count = sum_t F(sigma_n(t), w(t));
 (2) Proposition 5: B(n) = (3n^2+3n+1) N(n) - 3n K(n) + Q(n)/4 from d(t), kappa(t) found by two shortest-path searches and w(t);
 (3) plain breadth-first search on the atoms (layer t, point of Z^2) with the step sets of the network (cc_network.py, the network of
     Theorem 3 / Lean NeighbourRule), no formula.
Also (4) against the exact-Voronoi-cell BFS of the 16 Dec study (n <= 10) when the file is given. Control: BFS with the bonds only
(vertical + slanted) must give the known atom counts (c A008253, h A008264, 4H h atom A403005), and must differ from (3).
With Claude (Anthropic). Usage: hagg_oeis_terms.py NFORM NBFS [exact_file]"""
import sys, os, re, heapq
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import cc_network as N_
from functools import lru_cache
Sc = lru_cache(None)(N_.S)
NF, NB = int(sys.argv[1]), int(sys.argv[2]); EX = sys.argv[3] if len(sys.argv) > 3 else None
src = open(os.path.join(HERE, 'cc_rule.py')).read(); g = {'__name__': 'x'}
exec(src[:src.index('args = sys.argv')], g); predict = g['predict']
def F(s, w): return (s + 1) * (s + 2) // 2 + (s * s - w * w) // 4

def setup(word, k0, N):
    lo, hi = k0 - 2 * N - 6, k0 + 2 * N + 6
    e = N_.signs_of_word(word, lo - 3, hi + 3); ef = lambda k: e[k]
    w = {}
    for k in range(lo - 2, hi + 3): w[2 * k] = w[2 * k + 1] = sum((1 if e[i] else -1) for i in range(lo - 2, k))
    B = {t: N_.bonds(ef, t) for t in range(2 * lo, 2 * hi + 2)}
    return B, w

def prop5(word, k0, up, N):
    B, w = setup(word, k0, N); t0 = 2 * k0 + up
    def dijk(costf):
        best = {t0: 0}; pq = [(0, t0)]
        while pq:
            c, t = heapq.heappop(pq)
            if best[t] != c or t not in B: continue
            for t2, a, b, _ in B[t]:
                c2 = c + costf(a + b)
                if c2 < best.get(t2, 1 << 60): best[t2] = c2; heapq.heappush(pq, (c2, t2))
        return best
    d = dijk(lambda s: 1); kap = dijk(lambda s: 2 - s)
    ball = []
    for n in range(N + 1):
        L = [t for t in d if d[t] <= n]
        Nn = len(L); Kn = sum(kap[t] for t in L); Qn = sum(3 * kap[t] * (kap[t] - 2) - (w[t] - w[t0]) ** 2 for t in L)
        assert Qn % 4 == 0
        b5 = (3 * n * n + 3 * n + 1) * Nn - 3 * n * Kn + Qn // 4
        b4 = sum(F(2 * n - kap[t], w[t] - w[t0]) for t in L)             # Theorem 4 sum form, same d, kappa
        assert b4 == b5, (word, k0, up, n)
        ball.append(b5)
    return [ball[0]] + [ball[n] - ball[n - 1] for n in range(1, N + 1)]

def bfs(word, k0, up, N, bonds_only=False):
    B, w = setup(word, k0, N); t0 = 2 * k0 + up
    HX = [v for v in N_.HX if v != (0, 0)]
    start = (t0, 0, 0); seen = {start}; shell = [start]; out = [1]
    for _ in range(N):
        new = []
        for (t, x, y) in shell:
            steps = [] if bonds_only else [(t, (dx, dy)) for dx, dy in HX]
            for t2, a, b, name in B[t]:
                if bonds_only and 'bond' not in name: continue
                for v in Sc(a, b): steps.append((t2, v))
            for t2, (dx, dy) in steps:
                p = (t2, x + dx, y + dy)
                if p not in seen: seen.add(p); new.append(p)
        shell = new; out.append(len(new))
    return out

exact = {}
if EX:
    for ln in open(EX):
        m = re.match(r'(\w+) layer (\d+) (lower|upper): cells \[([0-9, ]+)\]', ln)
        if m: exact[(m.group(1), int(m.group(2)), m.group(3) == 'upper')] = [int(x) for x in m.group(4).split(',')]
KNOWN = {'A008253': [1, 4, 12, 24, 42, 64, 92, 124, 162, 204, 252], 'A008264': [1, 4, 12, 25, 44, 67, 96, 130, 170, 214, 264],
         'A403005': [1, 4, 12, 24, 42, 66, 96, 130, 170, 214, 264]}
NAMES = {'c': '3C cubic diamond', 'h': '2H lonsdaleite', 'ch': '4H', 'cch': '6H'}
allok = True; seqs = {}
for word in ['c', 'h', 'ch', 'cch']:
    for k0 in range(len(word)):
        for up in (0, 1):
            r1 = predict(word, k0, up, NF); r2 = prop5(word, k0, up, NF); r3 = bfs(word, k0, up, NB); ctl = bfs(word, k0, up, 10, True)
            ok12 = r1 == r2; ok13 = r1[:NB + 1] == r3; ex = exact.get((word, k0, bool(up)))
            ok4 = ex is None or r1[:len(ex)] == ex
            kn = [a for a, v in KNOWN.items() if ctl == v]; okc = bool(kn) or word == 'cch' or (word == 'ch' and k0 == 0)
            okd = all(ctl[n] != r1[n] for n in range(1, 11))
            allok &= ok12 and ok13 and ok4 and okd
            letter = word[k0 % len(word)]
            print(f'{NAMES[word]} bilayer {k0} ({letter}) {"upper" if up else "lower"}: Thm4 = Prop5 to n={NF}: {ok12}; = BFS to n={NB}: {ok13}; '
                  f'= exact Voronoi BFS to n={len(ex) - 1 if ex else "-"}: {ok4 if ex else "-"}; bonds-only control {ctl[:8]} {kn or ""}; differs: {okd}')
            seqs.setdefault(tuple(r1), []).append(f'{word}:{k0}{"U" if up else "L"}')
print()
for s, who in seqs.items():
    part = [sum(s[:i + 1]) for i in range(len(s))]
    print('KINDS', ' '.join(who)); print('  SHELL', ','.join(map(str, s))); print('  BALL ', ','.join(map(str, part)))
    print('  DIFF ', ','.join(str(s[i + 1] - s[i]) for i in range(len(s) - 1)))
print('FINAL ok' if allok else 'FINAL FAIL')
