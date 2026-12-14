"""Sequences from the body-diagonal law (DICTO 14 Dec 2026): a(n) = largest set of +-1 vectors of length n with all pairwise dot
products -1; c(n) = number of such sets of that largest size (as sets of vectors). Exact, exhaustive (max-clique search in the
'dot = -1' graph; every set contains, after a sign flip, the all-ones vector, used only to prune, the count is done in full).
With Claude (Anthropic)."""
import itertools, sys
def run(n):
    V = list(itertools.product((-1, 1), repeat=n)); idx = {v: i for i, v in enumerate(V)}
    nb = [frozenset(j for j, w in enumerate(V) if j != i and sum(a * b for a, b in zip(v, w)) == -1) for i, v in enumerate(V)]
    best = [0]; count = [0]
    def ext(cl, cand):
        if not cand:
            L = len(cl)
            if L > best[0]: best[0], count[0] = L, 1
            elif L == best[0]: count[0] += 1
            return
        if len(cl) + len(cand) < best[0]: return
        for c in sorted(cand):
            ext(cl + [c], frozenset(x for x in cand if x > c) & nb[c])
    for i in range(len(V)):
        ext([i], frozenset(x for x in nb[i] if x > i))
    return best[0], count[0]
for n in range(1, int(sys.argv[1]) + 1):
    a, c = run(n); print(f'n={n} a={a} count={c}', flush=True)
