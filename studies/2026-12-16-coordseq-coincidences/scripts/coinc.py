"""DICTO 16 Dec 2026: "Do we know why the 8H and 4H are the same, are there other similar instances?" Survey: every close-packed
stacking of period p <= PMAX (up to rotation, reversal and relabelling), every atom (bilayer k, lower/upper u), coordination
sequence to N terms (coordseq of OEIS A403005); group equal sequences; report coincidences between DIFFERENT polytypes, with each
atom's h/c pattern read outward (layers above and below). Diamond (ABC) and lonsdaleite (AB) included. Float-free (integer BFS).
With Claude (Anthropic)."""
import itertools, os, sys
from collections import defaultdict
PMAX = int(os.environ.get('PMAX', '8')); N = int(os.environ.get('N', '40'))
def coordseq(stack, k0, u0, N):
    p = len(stack); L = ['ABC'.index(c) for c in stack]; D = [(1, 1), (-2, 1), (1, -2)]
    eps = lambda k: 1 if (L[(k + 1) % p] - L[k % p]) % 3 == 1 else -1
    def nbrs(v):
        k, x, y, u = v
        if u: e = eps(k); return [(k, x, y, 0)] + [(k + 1, x + e * a, y + e * b, 0) for a, b in D]
        e = eps(k - 1); return [(k, x, y, 1)] + [(k - 1, x - e * a, y - e * b, 1) for a, b in D]
    v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [1]
    for _ in range(N):
        front = {w for v in front for w in nbrs(v) if w not in seen}; seen |= front; out.append(len(front))
    return tuple(out)
def hc(s):
    p = len(s); return ''.join('h' if s[(i - 1) % p] == s[(i + 1) % p] else 'c' for i in range(p))
def canon(s):
    best = None
    for t in (s, s[::-1]):
        for r in range(len(t)):
            u = t[r:] + t[:r]; m = {}
            for c in u:
                if c not in m: m[c] = 'ABC'[len(m)]
            w = ''.join(m[c] for c in u)
            best = w if best is None or w < best else best
    return best
stacks = set()
for p in range(2, PMAX + 1):
    for s in itertools.product('ABC', repeat=p):
        if s[0] == 'A' and all(s[i] != s[(i + 1) % p] for i in range(p)):
            s = ''.join(s); t = canon(s)
            if all(len(t) % q or t != t[:q] * (len(t) // q) for q in range(1, len(t))): stacks.add(t)   # primitive period only
print(len(stacks), 'polytypes with period <=', PMAX, flush=True)
G = defaultdict(set)
for s in sorted(stacks, key=lambda t: (len(t), t)):
    h = hc(s)
    for k in range(len(s)):
        for u in (0, 1):
            seq = coordseq(s, k, u, N)
            # outward pattern: the h/c labels of the bilayers met going up from the atom's side, and going down
            G[seq].add((s, h, k, u))
coinc = [(seq, at) for seq, at in G.items() if len({a[0] for a in at}) > 1]
print(len(G), 'distinct sequences to n =', N, ';', len(coinc), 'shared by two or more polytypes', flush=True)
for seq, at in sorted(coinc, key=lambda t: t[0]):
    pts = sorted({(a[0], a[1], a[2]) for a in at}, key=lambda t: (len(t[0]), t))
    print('  ', ','.join(map(str, seq[:12])), '... :', '; '.join(f'{s} ({h}) bilayer {k} [{h[k]}]' for s, h, k in pts))
print('FINAL ok' if G else 'FINAL FAIL')
