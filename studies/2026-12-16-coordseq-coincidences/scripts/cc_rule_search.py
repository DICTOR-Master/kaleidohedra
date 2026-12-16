"""Cell-contact rule, step 4 (Fable for DICTO, 16 Dec 2026). Purpose: with the layer formula (cc_rule.py, exact against the BFS data), list
every coincidence of cell-contact counts between atoms that are not mirror images, for all words up to period P, to n = N; and check the
'3 sigma law' (size = 2n - kappa from arrival on) for every layer of every atom. With Claude (Anthropic). Usage: cc_rule_search.py P N"""
import sys, os, itertools
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); A = sys.argv[1:]; sys.argv = sys.argv[:1]
exec(open(os.path.join(HERE, 'cc_rule.py')).read().split('args = sys.argv')[0])
P_, N = int(A[0]), int(A[1])
def words(P):
    out = []
    for n in range(1, P + 1):
        for w in itertools.product('ch', repeat=n):
            w = ''.join(w)
            if n > 1 and any(n % d == 0 and w == w[:d] * (n // d) for d in range(1, n)): continue
            if min(w[k:] + w[:k] for k in range(n)) != w: continue
            out.append(w)
    return out
def run(word):
    res = []
    for k in range(len(word)):
        for up in (False, True):
            t0, w, hist = model(word, k, up, N); first = {}
            for n in range(N + 1):
                for t in hist[n]: first.setdefault(t, n)
            law = all(2 * n - hist[n][t] == 2 * N - hist[N][t] for t in first for n in range(first[t], N + 1))
            seq = []
            for n in range(N + 1):
                c = sum(F(s, w[t]) for t, s in hist[n].items())
                if n: c -= sum(F(s, w[t]) for t, s in hist[n - 1].items())
                seq.append(c)
            res.append((word, k, up, tuple(seq), law))
    return res
import multiprocessing as mp
WS = words(P_)
with mp.get_context('fork').Pool(16) as pool: R = [x for r in pool.map(run, WS, chunksize=8) for x in r]
print(f'{len(WS)} words, {len(R)} atom kinds, period <= {P_}, n <= {N}; 3-sigma law holds for all: {all(x[4] for x in R)}')
g = defaultdict(set)
for word, k, up, seq, law in R: g[seq].add((envkey(word, k, up)))
print(f'distinct sequences {len(g)}; environments up to mirror {len(set(e for v in g.values() for e in v))}')
multi = sorted((sorted(v, key=lambda e: (len(e), e)) for v in g.values() if len(v) > 1), key=lambda v: (len(v[0]), v))
print(f'classes with more than one environment: {len(multi)}  (environment = letters read upward from an UPPER atom, own bilayer first)')
for v in multi: print('   ', ' = '.join(v))
