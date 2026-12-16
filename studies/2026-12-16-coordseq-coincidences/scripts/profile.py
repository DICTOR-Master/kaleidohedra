"""Why do 4H hexagonal and 8H middle-cubic atoms share a coordination sequence? Test: split each shell by the layer the atom lies in
(offset j = 2*(k - k0) + (u - u0), i.e. the atomic layer counted from the start atom, + up, - down). If the two atoms have the same
layer-by-layer profile (or the same after reflecting up<->down), the equality is slab by slab; if only the totals agree, it is a
counting coincidence across layers. Also: the h/c labels met going up and going down from each atom. With Claude (Anthropic)."""
import sys
from collections import Counter
def shells(stack, k0, u0, N):
    p = len(stack); L = ['ABC'.index(c) for c in stack]; D = [(1, 1), (-2, 1), (1, -2)]
    eps = lambda k: 1 if (L[(k + 1) % p] - L[k % p]) % 3 == 1 else -1
    def nbrs(v):
        k, x, y, u = v
        if u: e = eps(k); return [(k, x, y, 0)] + [(k + 1, x + e * a, y + e * b, 0) for a, b in D]
        e = eps(k - 1); return [(k, x, y, 1)] + [(k - 1, x - e * a, y - e * b, 1) for a, b in D]
    v0 = (k0, L[k0], L[k0], u0); seen = {v0}; front = {v0}; out = [Counter({0: 1})]
    for _ in range(N):
        front = {w for v in front for w in nbrs(v) if w not in seen}; seen |= front
        out.append(Counter(2 * (w[0] - k0) + (w[3] - u0) for w in front))
    return out
def hc(s):
    p = len(s); return ''.join('h' if s[(i - 1) % p] == s[(i + 1) % p] else 'c' for i in range(p))
if __name__ == '__main__':
    N = 30
    A = ('ABAC', 1); B = ('ABACBABC', 3)
    for s, k in (A, B):
        h = hc(s); p = len(s)
        print(f'{s} bilayer {k} [{h[k]}]: up {"".join(h[(k + i) % p] for i in range(1, 9))}  down {"".join(h[(k - i) % p] for i in range(1, 9))}')
    for u in (0, 1):
        for (sa, ka), (sb, kb) in ((A, B),):
            for ub in (0, 1):
                PA = shells(sa, ka, u, N); PB = shells(sb, kb, ub, N)
                tot = all(sum(PA[n].values()) == sum(PB[n].values()) for n in range(N + 1))
                same = all(PA[n] == PB[n] for n in range(N + 1))
                refl = all(PA[n] == Counter({-j: c for j, c in PB[n].items()}) for n in range(N + 1))
                first = next((n for n in range(N + 1) if PA[n] != PB[n]), None)
                print(f'4H u={u} vs 8H u={ub}: totals equal {tot}; layer profiles equal {same}; equal after reflection {refl}; first profile difference at n = {first}')
                if tot and first is not None:
                    n = first; print('   n =', n, ' 4H:', sorted(PA[n].items()), '\n          8H:', sorted(PB[n].items()))
