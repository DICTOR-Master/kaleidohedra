"""Paper points 2-3 (DICTO's TO-pyrochlore, 14 Dec 2026), exact integers (with Claude (Anthropic)). TO honeycomb: centres bcc
(all-even or all-odd integer triples, unit = half the TO centre spacing along an axis... hexagon neighbours (+-1,+-1,+-1), square
neighbours (+-2,0,0)). Classes: even centres A (sum = 0 mod 4) / C (sum = 2 mod 4); odd centres B (sum = 3 mod 4) / D (sum = 1 mod 4).
Checks: (1) hexagon links join A-B, C-D, A-D, B-C only, never A-C or B-D; (2) each of the four pairings is a diamond net (every cell
4 links in that pairing, pointing to a regular tetrahedron); every cell is in exactly two pairings, its 8 hexagons split 4 + 4 by
the two tetrahedra of the cube's corners; (3) every hexagon in exactly one pairing; the hexagon centres of each pairing form a
pyrochlore (regular tetrahedra, each point in two, corners only); (4) comparison with Petrie's {6,4|4} (faces = all hexagons of the
honeycomb): TO corners (doubled coordinates) carry exactly 4 hexagons each; report how the four classes meet at a corner.
Control: classes by the first coordinate mod 4 instead of the coordinate sum must FAIL."""
import itertools, sys
CONTROL = len(sys.argv) > 1
N = 7
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); d2 = lambda a, b: sum((x - y) ** 2 for x, y in zip(a, b))
H = list(itertools.product((1, -1), repeat=3))
def cls(c):
    if CONTROL: return ('A' if c[0] % 4 == 0 else 'C') if c[0] % 2 == 0 else ('B' if c[0] % 4 == 3 else 'D')
    if all(x % 2 == 0 for x in c): return 'A' if sum(c) % 4 == 0 else 'C'
    return 'B' if sum(c) % 4 == 3 else 'D'
cells = [c for c in itertools.product(range(-N, N + 1), repeat=3) if len({x % 2 for x in c}) == 1]
inner = [c for c in cells if max(map(abs, c)) <= N - 3]
ok = True
pairings = {}
for c in cells:
    for h in H:
        n = add(c, h)
        if max(map(abs, n)) > N: continue
        k = ''.join(sorted(cls(c) + cls(n))); pairings.setdefault(k, set()).add(frozenset((c, n)))
kinds = sorted(pairings); print('hexagon pairings present:', kinds); ok &= kinds == ['AB', 'AD', 'BC', 'CD']
for k in kinds:
    E = pairings[k]
    for c in inner:
        if cls(c) not in k: continue
        nb = [tuple(y - x for x, y in zip(c, n)) for e in E if c in e for n in e if n != c]
        tet = len(nb) == 4 and all(sum(x * y for x, y in zip(a, b)) == -1 for a, b in itertools.combinations(nb, 2))
        ok &= tet
    # pyrochlore of hexagon centres (doubled)
    T = []
    for c in inner:
        if cls(c) in k: T.append(frozenset(add(*e) for e in E if c in e for _ in [0] if True))
    T = [t for t in T if len(t) == 4]
    reg = all(len({d2(a, b) for a, b in itertools.combinations(t, 2)}) == 1 for t in T)
    cnt = {}
    for t in T:
        for p in t: cnt[p] = cnt.get(p, 0) + 1
    two = all(v == 2 for p, v in cnt.items() if max(map(abs, p)) <= 2 * (N - 5))
    share = all(len(a & b) <= 1 for a, b in itertools.combinations(T, 2))
    print(f'pairing {k}: diamond (4 tetrahedral links per cell) {ok}; hexagon centres pyrochlore: regular {reg}, each in two {two}, corners only {share}')
    ok &= reg and two and share
inpair = {}
for c in inner:
    ks = {k for k in kinds if cls(c) in k}; ok &= len(ks) == 2
allhex = set().union(*pairings.values()); ok &= sum(len(v) for v in pairings.values()) == len(allhex)
print('every cell in exactly two pairings; every hexagon in exactly one pairing:', ok)
# corners of the TOs (doubled coordinates: centre 2c, corner offsets perms(0,+-1,+-2))
OFF = {tuple(s * v for s, v in zip(sg, p)) for p in set(itertools.permutations((0, 1, 2))) for sg in itertools.product((1, -1), repeat=3)}
hexes_at = {}
for e in allhex:
    a, b = tuple(e)
    if max(map(abs, a + b)) > N - 2: continue
    A2 = {add(tuple(2 * x for x in a), o) for o in OFF}; B2 = {add(tuple(2 * x for x in b), o) for o in OFF}
    shared = A2 & B2
    ok &= len(shared) == 6
    k = ''.join(sorted(cls(a) + cls(b)))
    for v in shared: hexes_at.setdefault(v, []).append(k)
core = [v for v in hexes_at if max(map(abs, v)) <= 2 * (N - 5)]
four = all(len(hexes_at[v]) == 4 for v in core)
pat = {tuple(sorted(hexes_at[v])) for v in core}
print('every TO corner carries exactly 4 hexagons (as in {6,4|4}):', four, '; pairings meeting at a corner:', pat)
ok &= four
print('FINAL ok' if ok else 'FAIL')
