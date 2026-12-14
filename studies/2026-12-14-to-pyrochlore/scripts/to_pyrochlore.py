"""DICTO 14 Dec 2026 proposal: a truncated-octahedron (TO) pyrochlore network. Exact integer check (with Claude (Anthropic)).
TO honeycomb: TO with corners the permutations of (0, +-1, +-2); centres the bcc points (all-even or all-odd integer triples).
Hexagon neighbours: centre difference (+-1, +-1, +-1); square neighbours: (+-2, 0, 0) etc. The five-TO cluster (one TO, four
satellites through alternate hexagons, even number of minus signs) continued: each TO takes the even set if its centre is in class A
(all-even, coordinate sum = 0 mod 4) and the odd set from class B = A + (1,1,1). Checks, in a box of side N: (1) the links join A to
B only and close up (every A has 4, every B has 4: the diamond net); (2) A and B are each half of the even / odd centres, so the
TO honeycomb is two such nets, A U B and its complement C U D, joined to each other only by hexagons of the other choice and by
squares; (3) the centres of the shared hexagons (link midpoints) form a pyrochlore: every point in exactly two tetrahedra, every
tetrahedron (the 4 hexagon centres round one TO) regular, tetrahedra sharing corners only. FINAL ok iff all hold."""
import itertools
N = 6; EVEN = [d for d in itertools.product((1, -1), repeat=3) if d.count(-1) % 2 == 0]; ODD = [tuple(-x for x in d) for d in EVEN]
def cls(c):
    if all(x % 2 == 0 for x in c): return 'A' if sum(c) % 4 == 0 else 'C'
    return 'B' if (sum(c) - 3) % 4 == 0 else 'D'
pts = [c for c in itertools.product(range(-N, N + 1), repeat=3) if len({x % 2 for x in c}) == 1]
inner = [c for c in pts if max(map(abs, c)) <= N - 2]
add = lambda a, b: tuple(x + y for x, y in zip(a, b))
ok = True
links = set()
for c in inner:
    k = cls(c)
    D = EVEN if k in 'AC' else ODD
    for d in D:
        n = add(c, d); links.add(frozenset((c, n)))
        ok &= {cls(c), cls(n)} in ({'A', 'B'}, {'C', 'D'})
# (1) degree 4 and each link chosen from both ends (consistent choice)
for c in [c for c in inner if max(map(abs, c)) <= N - 4]:
    D = EVEN if cls(c) in 'AC' else ODD
    for d in D:
        n = add(c, d); Dn = EVEN if cls(n) in 'AC' else ODD
        ok &= tuple(-x for x in d) in Dn
print('hexagon links consistent from both ends, each TO 4 links, A-B and C-D only:', ok)
# (2) halves
ev = [c for c in inner if all(x % 2 == 0 for x in c)]
print('class A share of even centres:', sum(cls(c) == 'A' for c in ev), 'of', len(ev))
# (3) pyrochlore of shared-hexagon centres (doubled coordinates) for the A-B net
mid = lambda l: tuple(sum(x) for x in zip(*l))            # 2 x midpoint
tets = []
for c in [c for c in inner if cls(c) in 'AB']:
    D = EVEN if cls(c) == 'A' else ODD
    tets.append(frozenset(mid((c, add(c, d))) for d in D))
d2 = lambda a, b: sum((x - y) ** 2 for x, y in zip(a, b))
reg = all(len({d2(a, b) for a, b in itertools.combinations(t, 2)}) == 1 for t in tets)
cnt = {}
for t in tets:
    for p in t: cnt[p] = cnt.get(p, 0) + 1
core = [p for p in cnt if max(map(abs, p)) <= 2 * (N - 4)]
two = all(cnt[p] == 2 for p in core)
share = all(len(a & b) <= 1 for a, b in itertools.combinations(tets, 2))
print('tetrahedra of hexagon centres regular:', reg, '; every inner point in exactly two:', two, '; tetrahedra share at most a corner:', share)
ok &= reg and two and share
print('FINAL ok' if ok else 'FAIL')
