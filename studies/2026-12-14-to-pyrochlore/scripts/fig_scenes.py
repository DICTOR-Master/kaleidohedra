"""Scenes for the TO-pyrochlore figures (DICTO's proposal, 14 Dec 2026; with Claude (Anthropic)). Pure Python, exact integer
geometry (doubled where needed), written as JSON for fig_blender.py. Colours: TO and RD are not Platonic solids -> neutral sand /
slate; every regular tetrahedron is red (agreed tetrahedron colour); the four hexagon classes get neutral label colours distinct from
the five solid colours (captions say so). One edge thickness and one node size throughout each figure (no highlight by size)."""
import itertools, json, math, sys
OUT = sys.argv[1]
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
mul = lambda k, a: tuple(k * x for x in a); dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def signed(ps): return sorted({tuple(s * v for s, v in zip(sg, p)) for p in ps for sg in itertools.product((1, -1), repeat=3)})
def perms(t): return set(itertools.permutations(t))
def order(face, n):
    c = mul(1 / len(face), tuple(map(sum, zip(*face))))
    u = sub(face[0], c); w = cross(n, u)
    return sorted(face, key=lambda p: math.atan2(dot(sub(p, c), w), dot(sub(p, c), u)))
def solid(V, normals, level):
    F = []
    for n in normals:
        f = [p for p in V if dot(p, n) == level(n)]
        if len(f) >= 3: F.append(order(f, n))
    return F
TOV = signed(perms((0, 1, 2)))
HEXN = list(itertools.product((1, -1), repeat=3)); SQN = signed(perms((1, 0, 0)))
def TO(c):            # TO centred at 2c (doubled frame: corners perms(0,1,2), centre spacing 2 per bcc unit)
    C = mul(2, c); V = [add(C, p) for p in TOV]
    F = solid(TOV, HEXN, lambda n: 3) + solid(TOV, SQN, lambda n: 2)
    return [[add(C, p) for p in f] for f in F]
def TOhex(c, n): C = mul(2, c); return [add(C, p) for p in order([p for p in TOV if dot(p, n) == 3], n)]
RDV = signed([(1, 1, 1)]) + signed(perms((2, 0, 0)))
RDN = signed(perms((1, 1, 0)))
def RD(C, s=1):       # RD centred at C, corners (+-1,+-1,+-1)*s, (+-2,0,0)*s
    F = solid(RDV, RDN, lambda n: 2)
    return [[add(C, mul(s, p)) for p in f] for f in F]
def cls(c):
    if all(x % 2 == 0 for x in c): return 'A' if sum(c) % 4 == 0 else 'C'
    return 'B' if sum(c) % 4 == 3 else 'D'
EVEN = [d for d in HEXN if d.count(-1) % 2 == 0]; ODD = [mul(-1, d) for d in EVEN]
def net_dirs(c, pair):  # hexagon directions of cell c inside the diamond pairing 'AB' etc.
    return [d for d in HEXN if cls(add(c, d)) in pair and cls(c) in pair and cls(add(c, d)) != cls(c)]
SAND = (0.80, 0.68, 0.46); SAND2 = (0.62, 0.55, 0.42); SLATE = (0.48, 0.55, 0.64); RED = (0.80, 0.22, 0.14)
LAB = {'AB': (0.30, 0.72, 0.72), 'CD': (0.85, 0.45, 0.55), 'AD': (0.93, 0.90, 0.80), 'BC': (0.66, 0.46, 0.26)}
def poly(F, col, alpha=1.0, edge=True): return {'t': 'poly', 'faces': F, 'col': col, 'a': alpha, 'edge': edge}
def lift(face, ctr, eps=0.015):
    c = mul(1 / len(face), tuple(map(sum, zip(*face)))); n = sub(c, ctr); L = math.sqrt(dot(n, n))
    return [add(p, mul(eps / L, n)) for p in face]
def shrink(F, ctr, k=0.96): return [[add(ctr, mul(k, sub(p, ctr))) for p in f] for f in F]
def tet(P, col=RED, alpha=1.0): return poly([list(q) for q in itertools.combinations(P, 3)], col, alpha)
scenes = {}
# ---- Fig 1: the unit (centre TO, 4 alternate hexagons; five-TO cluster; cluster in glass with the red tetrahedron)
o = (0, 0, 0)
hx = [TOhex(o, d) for d in EVEN]
cen = [mul(2, d) for d in EVEN]                         # hexagon centres = (c + c')  (doubled midpoint) -> in TO frame: c*2 + d
cen = [add(mul(2, o), d) for d in EVEN]
scenes['unit_a'] = {'objs': [poly(TO(o), SAND)] + [poly([lift(h, (0, 0, 0))], LAB[''.join(sorted('A' + cls(d)))]) for h, d in zip(hx, EVEN)], 'cam': (5.5, -8, 4.5), 'ctr': (0, 0, 0), 'scale': 7}
scenes['unit_b'] = {'objs': [poly(TO(o), SAND)] + [poly(TO(d), SLATE) for d in EVEN], 'cam': (11, -16, 9), 'ctr': (0, 0, 0), 'scale': 13}
scenes['unit_c'] = {'objs': [poly(TO(o), SAND, 0.18)] + [poly(TO(d), SLATE, 0.12) for d in EVEN] + [tet(cen)], 'cam': (11, -16, 9), 'ctr': (0, 0, 0), 'scale': 13}
# ---- Fig 2: the TO-pyrochlore network: one diamond pairing (AB) in a block; glass cells + red tetrahedra of hexagon centres
R = 3
cells = [c for c in itertools.product(range(-R, R + 1), repeat=3) if len({x % 2 for x in c}) == 1 and cls(c) in 'AB' and sum(map(abs, c)) <= 5]
tets = []
for c in cells:
    D = EVEN if cls(c) == 'A' else ODD
    tets.append([add(mul(2, c), d) for d in D])
scenes['net_a'] = {'objs': [poly(TO(c), SAND if cls(c) == 'A' else SLATE) for c in cells], 'cam': (26, -38, 22), 'ctr': (0, 0, 0), 'scale': 28}
scenes['net_b'] = {'objs': [poly(TO(c), SAND if cls(c) == 'A' else SLATE, 0.10) for c in cells] + [tet(t) for t in tets], 'cam': (26, -38, 22), 'ctr': (0, 0, 0), 'scale': 28}
# the network alone, its twin's space empty (DICTO 14 Dec: the TOs of one diamond meet only through hexagons; the squares open onto the
# space of the other half): a larger block seen nearly along a cube axis, so the empty channels show
cellsW = [c for c in itertools.product(range(-4, 5), repeat=3) if len({x % 2 for x in c}) == 1 and cls(c) in 'AB' and max(map(abs, c)) <= 3]
for nm, cam in (('net_v1', (5, -40, 7)), ('net_v2', (12, -40, 14)), ('net_v3', (40, -40, 40))):
    scenes[nm] = {'objs': [poly(TO(c), SAND if cls(c) == 'A' else SLATE) for c in cellsW], 'cam': cam, 'ctr': (0, 0, 0), 'scale': 22}
# pulled apart (DICTO 14 Dec: "it just seems like TOs connecting in regular way"): each TO shrunk about its centre to 0.62, the shared
# hexagons (the network's links) drawn full size in place as teal plates, so the diamond links and the pyrochlore show
def shrinkTO(c, k=0.62): C = mul(2, c); return [[add(C, mul(k, sub(p, C))) for p in f] for f in TO(c)]
links = []
for c in cells:
    for d in (EVEN if cls(c) == 'A' else ODD):
        if add(c, d) in cells and cls(c) == 'A': links.append(TOhex(c, d))
scenes['net_pa'] = {'objs': [poly(shrinkTO(c), SAND if cls(c) == 'A' else SLATE) for c in cells] + [poly([h], LAB['AB']) for h in links], 'cam': (26, -38, 22), 'ctr': (0, 0, 0), 'scale': 28}
scenes['net_pb'] = {'objs': [poly(shrinkTO(c), SAND if cls(c) == 'A' else SLATE, 0.22) for c in cells] + [poly([h], LAB['AB'], 0.55) for h in links] + [tet(t) for t in tets], 'cam': (26, -38, 22), 'ctr': (0, 0, 0), 'scale': 28}
scenes['net_c'] = {'objs': [tet(t) for t in tets], 'cam': (26, -38, 22), 'ctr': (0, 0, 0), 'scale': 28}
# ---- Fig 3: four pyrochlores: hexagons of a TO honeycomb patch coloured by pairing; one corner with its four hexagons
patch = [c for c in itertools.product(range(-2, 3), repeat=3) if len({x % 2 for x in c}) == 1 and sum(map(abs, c)) <= 3]
hexes = {}
for c in patch:
    for d in HEXN:
        n = add(c, d)
        if n in patch:
            k = ''.join(sorted(cls(c) + cls(n))); hexes[frozenset((c, n))] = (TOhex(c, d), k)
scenes['four_a'] = {'objs': [poly([h], LAB[k]) for h, k in hexes.values()], 'cam': (16, -24, 13), 'ctr': (0, 0, 0), 'scale': 17}
# one corner: corner v of TO at origin, the 4 hexagons around it in the honeycomb
v = (0, 1, 2)
around = [(h, k) for h, k in hexes.values() if v in h]
assert len(around) == 4 and len({k for _, k in around}) == 4
cv = [c for c in patch if v in [add(mul(2, c), p) for p in TOV]]
assert len(cv) == 4
m1 = mul(.5, add(mul(2, cv[0]), mul(2, cv[1]))); m2 = mul(.5, add(mul(2, cv[2]), mul(2, cv[3])))
vd = sub(m1, m2); L = math.sqrt(dot(vd, vd)); vd = mul(1 / L, vd)
tilt = cross(vd, (0, 0, 1)); tl = math.sqrt(dot(tilt, tilt)) or 1
camd = add(vd, mul(0.35 / tl, tilt))
# pulled apart: each hexagon moved 0.45 away from the corner along (its centre - corner), seen from the oblique view camd
def pull(h, k=0.45):
    c = mul(1 / 6, tuple(map(sum, zip(*h)))); dv = sub(c, v); L = math.sqrt(dot(dv, dv)); return [add(p, mul(k / L, dv)) for p in h]
hn = [cross(sub(h[1], h[0]), sub(h[2], h[0])) for h, _ in around]; hn = [mul(1 / math.sqrt(dot(n, n)), n) for n in hn]
# view where all four hexagons are equally foreshortened (best min |cos| over a fine sphere grid), tilted slightly for depth
best = max(((math.sin(t) * math.cos(f), math.sin(t) * math.sin(f), math.cos(t)) for t in [i * math.pi / 90 for i in range(1, 90)]
            for f in [j * math.pi / 90 for j in range(180)]), key=lambda d: min(abs(dot(d, n)) for n in hn))
# the corner's axis: the four hexagon centres (from the corner) repeat by a quarter turn + flip about it; = the cross product of the
# two diagonals of their skew quadrilateral, for the pairing that makes the projected centres 90 degrees apart
hc = [sub(mul(1 / 6, tuple(map(sum, zip(*h)))), v) for h, _ in around]
def spread(ax):
    L = math.sqrt(dot(ax, ax)); ax = mul(1 / L, ax); u = cross(ax, (0.3, 0.5, 0.8)); u = mul(1 / math.sqrt(dot(u, u)), u); w = cross(ax, u)
    ang = sorted(math.atan2(dot(c, w), dot(c, u)) % (2 * math.pi) for c in hc)
    gaps = [(ang[(i + 1) % 4] - ang[i]) % (2 * math.pi) for i in range(4)]
    return max(abs(g - math.pi / 2) for g in gaps)
cands = [cross(sub(hc[a], hc[b]), sub(hc[c], hc[d])) for a, b, c, d in ((0, 1, 2, 3), (0, 2, 1, 3), (0, 3, 1, 2))]
cands = [c for c in cands if dot(c, c) > 1e-9]
axis = min(cands, key=spread); axis = mul(1 / math.sqrt(dot(axis, axis)), axis)
print('corner axis', [round(x, 3) for x in axis], 'spread error', round(spread(axis), 4))
tiltv = cross(axis, (0.3, 0.5, 0.8)); tiltv = mul(0.22 / math.sqrt(dot(tiltv, tiltv)), tiltv)
scenes['four_b'] = {'objs': [poly([pull(h, 0.5)], LAB[k]) for h, k in around], 'cam': add(v, mul(14, add(axis, tiltv))), 'ctr': v, 'scale': 7.5}
# ---- Fig 4: cube and RD equivalents
cubes = [c for c in itertools.product(range(-2, 3), repeat=3) if sum(c) in (0, 1) and max(map(abs, c)) <= 2]
def cube(c): return [[add(c, q) for q in order([p for p in signed([(.5, .5, .5)]) if dot(p, n) == .5], n)] for n in SQN]
tris = []
for c in cubes:
    D = [(1, 0, 0), (0, 1, 0), (0, 0, 1)] if sum(c) % 2 == 0 else [(-1, 0, 0), (0, -1, 0), (0, 0, -1)]
    tris.append([add(c, mul(.5, d)) for d in D])
scenes['cube_a'] = {'objs': [poly(cube(c), SAND if sum(c) % 2 == 0 else SLATE, 0.05) for c in cubes] + [poly([t], (0.95, 0.92, 0.82)) for t in tris], 'cam': (8.9, 6.9, 8.4), 'ctr': (0.17, 0.17, 0.17), 'scale': 7.5}
BAS = [(0, 0, 0), (1, 1, 0), (1, 0, 1), (0, 1, 1)]
def pyro(shift, M):
    out = set()
    for a in itertools.product(range(-M, M + 1, 4), repeat=3):
        for b in BAS:
            for e in ((0, 0, 0), (2, 2, 0), (2, 0, 2), (0, 2, 2)):
                p = add(add(add(a, b), e), shift)
                if max(map(abs, p)) <= 5: out.add(p)
    return out
P1 = pyro((0, 0, 0), 8)
S6 = RDN
rtets = set()
for p in P1:
    nb = [add(p, s) for s in S6 if add(p, s) in P1]
    for q in itertools.combinations(nb, 3):
        if all(dot(sub(a, b), sub(a, b)) == 2 for a, b in itertools.combinations(q, 2)): rtets.add(frozenset((p,) + q))
rcells = [p for p in P1 if sum(map(abs, p)) <= 5 and max(map(abs, p)) <= 3]
rtets = [list(t) for t in rtets if all(x in rcells for x in t)]
scenes['rd_a'] = {'objs': [poly(RD(p, .5), SAND) for p in rcells], 'cam': (11, -16, 9.5), 'ctr': (0, 0, 0), 'scale': 11}
rall = set()
for p in P1:
    nb = [add(p, s_) for s_ in S6 if add(p, s_) in P1]
    for q in itertools.combinations(nb, 3):
        if all(dot(sub(a, b), sub(a, b)) == 2 for a, b in itertools.combinations(q, 2)): rall.add(frozenset((p,) + q))
rall = [list(t) for t in rall if all(sum(map(abs, x)) <= 7 for x in t)]
scenes['rd_b'] = {'objs': [tet(t) for t in rall], 'cam': (11, -16, 9.5), 'ctr': (0, 0, 0), 'scale': 11}
json.dump(scenes, open(OUT, 'w')); print({k: len(v['objs']) for k, v in scenes.items()})
