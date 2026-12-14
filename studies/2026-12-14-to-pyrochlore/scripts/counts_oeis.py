"""Counting sequences of the TO-pyrochlore network, its pyrochlore of shared hexagons, and the whole TO honeycomb, computed from the
honeycomb alone (exact integers, breadth-first search); compared with OEIS (DICTO 14 Dec: "do we have any oeis numbers from this new
framing"; "it adds supporting evidence to a new reading"). With Claude (Anthropic)."""
import itertools
from collections import deque
def cls(c):
    if all(x % 2 == 0 for x in c): return 'A' if sum(c) % 4 == 0 else 'C'
    return 'B' if sum(c) % 4 == 3 else 'D'
add = lambda a, b: tuple(x + y for x, y in zip(a, b))
H = list(itertools.product((1, -1), repeat=3))
def bfs(start, nbr, N):
    seen = {start: 0}; q = deque([start]); cnt = [0] * (N + 1)
    while q:
        u = q.popleft(); d = seen[u]; cnt[d] += 1
        if d == N: continue
        for w in nbr(u):
            if w not in seen: seen[w] = d + 1; q.append(w)
    return cnt
# TO-pyrochlore network: TOs of A u B, linked through hexagons
net = lambda c: [add(c, d) for d in H if {cls(c), cls(add(c, d))} == {'A', 'B'}]
print('TOs at n hexagon steps:', bfs((0, 0, 0), net, 12))
# its pyrochlore: shared-hexagon centres (doubled), linked when on one TO
def hexes_of(c): return [add(add(c, c), d) for d in H if {cls(c), cls(add(c, d))} == {'A', 'B'}]
def pnbr(p):
    out = []
    for d in H:                                  # the two TOs of this hexagon: centre c with 2c + d = p
        c2 = tuple(x - y for x, y in zip(p, d))
        if all(x % 2 == 0 for x in c2):
            c = tuple(x // 2 for x in c2)
            if len({x % 2 for x in c}) == 1 and cls(c) in 'AB' and p in hexes_of(c): out += [h for h in hexes_of(c) if h != p]
    return out
print('hexagons at n steps (pyrochlore):', bfs(hexes_of((0, 0, 0))[0], pnbr, 12))
# whole honeycomb: TOs at n face steps (hexagons and squares)
S = [p for p in [(2, 0, 0), (-2, 0, 0), (0, 2, 0), (0, -2, 0), (0, 0, 2), (0, 0, -2)]]
print('TO honeycomb, TOs at n face steps:', bfs((0, 0, 0), lambda c: [add(c, d) for d in H + S], 10))
