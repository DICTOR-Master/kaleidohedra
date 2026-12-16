"""Part IV, 8-IX (17 Dec 2026): Goldberg 1981, Sec. 3: "The 12-faced rectangular honeycomb can be divided into two congruent parts by a
plane through four edges. These parts are designated by 8-IX" (table: hexagonal prismoid, F54, 18 edges, 2060-(12)). The rectangular
honeycomb cell 12-II (Goldberg, The dodecahedral space-fillers, 1981: layers of rectangular prisms, corrugated interfaces, corners of
one layer over the centres of the next): over [-a, a] x [-b, b], top cap z <= T - p|x| - q|y|, bottom cap z >= -B + p'|x| + q'|y|
(symmetric: p' = p, q' = q; asymmetric: alternate layers turned over). EXACT (Fractions) at rational parameter sets: the cell's
formula (Goldberg 12-II: 4 hexagons, 8 quadrilaterals, 2 four-valent and 16 three-valent corners, 28 edges), every plane through four
of its edges, both parts, volumes, congruence by a symmetry of the cell, formula. FINAL ok only if every parameter set gives two
congruent parts 2060-(12). With Claude (Anthropic)."""
import itertools
from fractions import Fraction as Fr
from exact_parts import polytope, faces, volume, signature, dot
R = Fr
def cell(a, b, T, B, p, q, pp, qq):
    H = [((1, 0, 0), a), ((-1, 0, 0), a), ((0, 1, 0), b), ((0, -1, 0), b)]
    H += [((sx * p, sy * q, 1), T) for sx in (1, -1) for sy in (1, -1)]            # z + p|x| + q|y| <= T
    H += [((sx * pp, sy * qq, -1), B) for sx in (1, -1) for sy in (1, -1)]         # -z + p'|x| + q'|y| <= B
    return [(tuple(R(x) for x in n), R(d)) for n, d in H]
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
SYM = [lambda v: (-v[0], v[1], v[2]), lambda v: (v[0], -v[1], v[2]), lambda v: (-v[0], -v[1], v[2])]   # the cell's symmetries (rectangular)
SETS = [('symmetric', (1, R(3, 2), 2, 2, R(1, 3), R(1, 5), R(1, 3), R(1, 5))),
        ('symmetric, other', (R(5, 4), R(2, 3), 3, 3, R(2, 7), R(1, 2), R(2, 7), R(1, 2))),
        ('asymmetric', (1, R(3, 2), 2, R(5, 2), R(1, 3), R(1, 5), R(1, 2), R(1, 4))),
        ('asymmetric, other', (R(7, 5), 1, 3, 2, R(1, 4), R(2, 5), R(3, 8), R(1, 6)))]
allok = True
for name, prm in SETS:
    H = cell(*prm); V0 = polytope(H); F0 = faces(V0, H); vol0 = volume(V0, F0); s0 = signature(V0, F0)
    E0 = sorted({frozenset(e) for f in F0 for e in itertools.combinations(f, 2) if sum(1 for g in F0 if set(e) <= g) == 2}, key=sorted)
    planes = {}
    for es in itertools.combinations(E0, 2):
        p_, q_ = sorted(es[0]); r_ = next(iter(es[1] - es[0]), None)
        if r_ is None: continue
        n = cross(tuple(x - y for x, y in zip(q_, p_)), tuple(x - y for x, y in zip(r_, p_)))
        if not any(n): continue
        d = dot(n, p_); g = next(x for x in n if x != 0); key = (tuple(x / g for x in n), d / g)
        on = [e for e in E0 if all(dot(key[0], v) == key[1] for v in e)]
        if len(on) >= 4: planes[key] = on
    good = []
    for (n, d), on in planes.items():
        P1 = H + [(n, d)]; P2 = H + [(tuple(-x for x in n), -d)]
        V1, V2 = polytope(P1), polytope(P2)
        if len(V1) < 4 or len(V2) < 4: continue
        F1, F2 = faces(V1, P1), faces(V2, P2)
        v1, v2 = volume(V1, F1), volume(V2, F2)
        if v1 == 0 or v2 == 0: continue
        cong = [i for i, S in enumerate(SYM) if {S(v) for v in V2} == set(V1)]
        s1, s2 = signature(V1, F1), signature(V2, F2)
        print(f'  {name}: plane {tuple(str(x) for x in n)}.x = {d} through {len(on)} edges: {s1} | {s2}; volumes sum {v1 + v2 == vol0}; congruent by {["mirror x", "mirror y", "half-turn"][cong[0]] if cong else "NONE"}' + (f' (also {", ".join(["mirror x", "mirror y", "half-turn"][i] for i in cong[1:])})' if len(cong) > 1 else ''))
        if v1 + v2 == vol0 and cong and s1.endswith('2060-(12)') and s2.endswith('2060-(12)'): good.append(n)
    a, b, T, B, p, q, pp, qq = [R(x) for x in prm]
    # the layer tiling (Goldberg): the cell above, shifted by (a, b), meets the top cap with its bottom cap; symmetric caps: one lattice
    # (2a,0,0), (0,2b,0), (a,b,c), c = T + B - pa - qb; asymmetric: alternate layers turned over, c1 = 2T - pa - qb, c2 = 2B - p'a - q'b
    if (p, q) == (pp, qq): til = vol0 == 4 * a * b * (T + B - p * a - q * b)
    else: til = 2 * vol0 == 4 * a * b * ((2 * T - p * a - q * b) + (2 * B - pp * a - qq * b))
    print(f'{name}: layer tiling volume check (cell volume = lattice cell volume per cell): {til}')
    ok = s0 == 'F12 E28 4080-2(16)' and til
    print(f'{name}: cell {s0} (12-II: 4 hexagons, 8 quadrilaterals; 2 + 16 corners): {ok}; planes through four edges giving congruent 2060-(12) halves: {len(good)}')
    allok = allok and ok and len(good) >= 1
if allok: print('FINAL ok (8-IX = 1/2 rectangular honeycomb cell, Goldberg 2060-(12), exact, symmetric and asymmetric caps)')
