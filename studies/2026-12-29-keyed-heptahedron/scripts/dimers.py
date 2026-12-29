# dimers.py -- tie 8, step 3 (exact, integers). What ELSE the plain piece tiles: with the cores fixed (cubic diamond), a tiling by
# regular heptahedra = a choice, for every core, of one of its four corner tetrahedra, each tetrahedron taken once: a perfect
# matching (dimer covering) of the core-tetrahedron graph. Purpose: size of the "nothing else" that a key has to remove, and the
# count of placements per core for the capacity question. Known mathematics: dimer coverings of the diamond network.
# usage: dimers.py out.json
import sys, json, itertools
from functools import lru_cache
from geom import *
out = {}; ok = True
T4 = (V0, A[1], A[2], A[3]); c0 = centroid(frozenset(T4))
corner = lambda i: frozenset([T4[i]] + [third(T4[i], T4[j]) for j in range(4) if j != i])
core = frozenset(third(T4[i], T4[j]) for i in range(4) for j in range(4) if i != j)
assert len(core) == 12 and core | corner(0) >= HVERT
OH = [tuple(tuple(Fr(sg[i] * int(p[i] == j)) for j in range(3)) for i in range(3)) for p in itertools.permutations(range(3)) for sg in itertools.product((1, -1), repeat=3)]
about = lambda M, c: (M, sub(c, mv(M, c)))
Td = [about(M, c0) for M in OH if img(about(M, c0), frozenset(T4)) == frozenset(T4)]; assert len(Td) == 24
# (1) core + any of its four corner tetrahedra is a congruent copy of H; 24 keyed placements per core (6 per corner)
per = []
for i in range(4):
    piece = frozenset(v for v in core | corner(i) if v not in corner(i) or v == T4[i])
    gs = [g for g in Td if img(g, HVERT) == piece]; per.append(len(gs))
print('placements of H on one core, by corner taken:', per, 'total', sum(per)); assert per == [6, 6, 6, 6]
out['placements_per_core'] = dict(per_corner=6, corners=4, total=24, proper_only=12)
# (2) the graph: core x (lattice coordinates) -- tetrahedra x, x+e1, x+e2, x+e3; two such networks (the two diamond sublattices)
cen = lambda f: centroid(f)
offs = [sub(cen(corner(i)), cen(corner(0))) for i in range(4)]
assert offs[0] == V0 and sorted(offs[1:]) == sorted(LB), offs
print('corner tetrahedra of one core differ by 0 and the three lattice basis vectors: tetrahedron y is shared by the cores y, y-e1, y-e2, y-e3')
# (3) the regular tiling (every core takes corner 0) is frozen: an alternating path core -> its tetrahedron -> another core moves by
#     -e_j each time, so it never closes. Checked: all alternating paths up to 8 steps.
closed = 0
for m in range(1, 9):
    for js in itertools.product(range(3), repeat=m):
        d = [0, 0, 0]
        for j in js: d[j] -= 1
        closed += d == [0, 0, 0]
print('regular tiling: alternating closed paths up to 16 edges:', closed); assert closed == 0
# (4) count coverings on the torus Z_n^3 (one network) by a profile dynamic programme; n = 2, 3
def count(n):
    cells = list(itertools.product(range(n), repeat=3)); idx = {c: i for i, c in enumerate(cells)}
    nb = [[idx[tuple((c[k] + (1 if k == j else 0)) % n for k in range(3))] for j in (None, 0, 1, 2)] for c in cells]
    nb = [sorted(set(x)) for x in nb]
    @lru_cache(maxsize=None)
    def go(i, used):
        if i == len(cells): return 1
        return sum(go(i + 1, used | (1 << y)) for y in nb[i] if not used >> y & 1)
    r = go(0, 0); go.cache_clear(); return r, cells, nb
res = {}
for n in (2, 3):
    r, cells, nb = count(n); res[n] = r
    print(f'torus n = {n}: {len(cells)} cores per network, coverings of one network {r}; tilings on this torus (both networks) {r * r}; '
          f'geometric mean of choices per core {r ** (1 / len(cells)):.4f}', flush=True)
out['torus_counts_one_network'] = {str(k): v for k, v in res.items()}
assert res[2] >= 1
# control: n = 1 (one core, its tetrahedron reached four ways) = 4 coverings
r1, _, nb1 = count(1); print('control n = 1:', r1, '(expected 1: one core, one tetrahedron class; the four directions coincide)'); assert r1 == 1
# (5) a covering with a flippable ring of six (3 cores, 3 tetrahedra, pieces alternate): local move => other tilings, not stackings
n = 3; r, cells, nb = count(n); idx = {c: i for i, c in enumerate(cells)}
def all_cov():
    m = [None] * len(cells); used = set()
    def rec(i):
        if i == len(cells): yield list(m); return
        for y in nb[i]:
            if y not in used:
                used.add(y); m[i] = y; yield from rec(i + 1); used.discard(y)
    yield from rec(0)
hexes = set()                              # TRUE rings (closed in the infinite lattice, not round the torus): offsets p, q, r distinct
OFF = [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)]
stp = lambda c, o, sg: tuple((c[k] + sg * o[k]) % n for k in range(3))
for c in cells:
    for p, q, r in itertools.permutations(OFF, 3):
        x0 = c; y0 = stp(x0, p, 1); x1 = stp(y0, q, -1); y1 = stp(x1, r, 1); x2 = stp(y1, p, -1); y2 = stp(x2, q, 1); assert stp(y2, r, -1) == x0
        assert len({x0, x1, x2}) == 3 and len({y0, y1, y2}) == 3
        hexes.add(((idx[x0], idx[y0]), (idx[x1], idx[y1]), (idx[x2], idx[y2])))
print('true rings of six (with a choice of alternate edges) in the n = 3 torus graph:', len(hexes))
found = None; nflip = 0; tot = 0; LIM = 20000; reg = 0
for m in all_cov():
    tot += 1
    fl = [h for h in hexes if all(m[x] == y for x, y in h)]
    nflip += bool(fl)
    if tot == 1: reg = len(fl); assert all(m[x] == x for x in range(len(cells)))      # the first covering is the regular one
    if fl and found is None: found = (list(m), fl[0])
    if tot >= LIM: break
print(f'first {tot} coverings of the n = 3 torus: {nflip} contain a flippable true ring of six; the regular covering has {reg} (control: must be 0)')
assert reg == 0
assert found is not None
m, hx = found; xs = [x for x, y in hx]
dirs = {cells[x]: [j for j, y in enumerate([idx[cells[x]]] + [idx[tuple((cells[x][k] + (1 if k == j else 0)) % n for k in range(3))] for j in range(3)]) if y == m[x]][0] for x in range(len(cells))}
ring = {str(cells[x]): dirs[cells[x]] for x in xs}
print('example: periodic covering (period 3 in each lattice direction) with a flippable ring; corner taken by the three ring cores:', ring)
out['flippable_ring_example'] = dict(period=3, corner_taken_per_core={str(k): v for k, v in dirs.items()}, ring_cores=ring)
out['consequence'] = 'flip any subset of the translates of the ring: uncountably many tilings by the plain piece with the cubic diamond cores'
json.dump(out, open(sys.argv[1], 'w'), indent=1); print('FINAL ok')
