"""Part IV, 8-XXXV and 8-XII (17 Dec 2026): Goldberg 1981 (octahedra): "8-XXXV - one-half of the 12-faced pencil cube" (F299, 13
edges, 26-52) and "8-XII - one-fourth of the 12-faced pencil cube" (gabled quadrilateral prism, F282, 14 edges, 44-44). Pencil cube
12-I (dodecahedral paper, read from the text): the cube [-1,1]^3 with a square pyramid on the top and bottom faces, apex at the next
cube's centre (0, 0, +-2) (Goldberg: cubes with p, q, r all odd or all even are cut into six pyramids from the centre, the pyramids
attached to the neighbours: a lattice tiling); the compressed/expanded family along x = y = z is its affine image. EXACT (Fractions):
every plane through three of the points {corners, edge midpoints, face centres, centre} of the cell; parts congruent by a symmetry of
the cell (the 16 maps (x, y, z) -> signed permutations of x, y with z -> +-z); halves with formula 26-52 and quarters (two planes
through the centre, four parts, all congruent) with 44-44. Also the tiling count: cell volume 8 + 2 * 4/3 = 32/3, three cells per four cubes. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature, dot, det3
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
H0 = [((1, 0, 0), 1), ((-1, 0, 0), 1), ((0, 1, 0), 1), ((0, -1, 0), 1)]
H0 += [((sx, 0, 1), 2) for sx in (1, -1)] + [((0, sy, 1), 2) for sy in (1, -1)] + [((sx, 0, -1), 2) for sx in (1, -1)] + [((0, sy, -1), 2) for sy in (1, -1)]
H0 = [(tuple(R(x) for x in n), R(d)) for n, d in H0]
V0 = polytope(H0); F0 = faces(V0, H0); vol0 = volume(V0, F0)
print('pencil cube', len(V0), 'corners', signature(V0, F0), 'volume', vol0)
# tiling (Goldberg): of the cubes of side 2, those with all-odd or all-even centre coordinates (1 in 4) are cut into six pyramids
# (volume 4/3 each) given to their six neighbours, none of which is cut; each of the other 3 cubes in 4 gets two opposite pyramids.
print('tiling volume check: cell volume = 8 + 2 * 4/3 = 32/3 (3 cells per 4 cubes: 3 * 32/3 = 4 * 8):', vol0 == R(32, 3))
SYM = [(p, sx, sy, sz) for p in (0, 1) for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)]
def act(g, v): p, sx, sy, sz = g; x, y = (v[0], v[1]) if p == 0 else (v[1], v[0]); return (sx * x, sy * y, sz * v[2])
pts = set(V0) | {tuple((a + b) / 2 for a, b in zip(*e)) for f in F0 for e in itertools.combinations(f, 2)} | {tuple(sum(v[k] for v in f) / len(f) for k in range(3)) for f in F0} | {(R(0), R(0), R(0))}
pts = sorted(pts)
planes = set()
for a, b, c in itertools.combinations(pts, 3):
    n = cross(tuple(x - y for x, y in zip(b, a)), tuple(x - y for x, y in zip(c, a)))
    if not any(n): continue
    g = next(x for x in n if x != 0); n = tuple(x / g for x in n); planes.add((n, dot(n, a)))
print(len(planes), 'planes')
halves = {}
for n, d in planes:
    P1 = H0 + [(n, d)]; P2 = H0 + [(tuple(-x for x in n), -d)]
    V1, V2 = polytope(P1), polytope(P2)
    if len(V1) < 4 or len(V2) < 4: continue
    F1 = faces(V1, P1)
    if volume(V1, F1) * 2 != vol0: continue
    if not any({act(g, v) for v in V2} == set(V1) for g in SYM): continue
    s = signature(V1, F1); halves.setdefault(s, []).append((n, d))
for s, L in sorted(halves.items()): print(f'congruent halves {s}: {len(L)} planes, e.g. {[tuple(str(x) for x in n) + (str(d),) for n, d in L[:2]]}')
cent = [n for n, d in planes if d == 0]
quarters = {}
for n1, n2 in itertools.combinations(cent, 2):
    if not any(cross(n1, n2)): continue
    parts = []
    for s1, s2 in itertools.product((1, -1), repeat=2):
        P = H0 + [(tuple(s1 * x for x in n1), R(0)), (tuple(s2 * x for x in n2), R(0))]; V = polytope(P)
        if len(V) >= 4: parts.append((V, faces(V, P)))
    if len(parts) != 4 or any(volume(V, F) * 4 != vol0 for V, F in parts): continue
    S0 = set(parts[0][0])
    if all(any({act(g, v) for v in V} == S0 for g in SYM) for V, F in parts[1:]):
        quarters.setdefault(signature(*parts[0]), []).append((n1, n2))
for s, L in sorted(quarters.items()): print(f'congruent quarters {s}: {len(L)} plane pairs, e.g. {[(tuple(str(x) for x in a), tuple(str(x) for x in b)) for a, b in L[:2]]}')
ok = any(s.endswith('26-52') for s in halves) and any(s.endswith('44-44') for s in quarters)
print('8-XXXV (26-52) among the halves:', any(s.endswith('26-52') for s in halves), '; 8-XII (44-44) among the quarters:', any(s.endswith('44-44') for s in quarters))
if ok: print('FINAL ok (8-XXXV = 1/2 and 8-XII = 1/4 pencil cube, Goldberg 26-52 and 44-44, exact)')
