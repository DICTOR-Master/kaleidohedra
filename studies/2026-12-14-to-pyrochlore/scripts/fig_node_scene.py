"""Node figure for the TO-pyrochlore paper (DICTO 14 Dec 2026: the paper starts "with the node realization of three shared networks";
with Claude (Anthropic)). Exact data: the 13 Dec block (studies/2026-12-13-octet-node-structures/data/mixed_block.json: one octet
grid, one strut; regions octet | pyrochlore | truncated octahedra). Panels: three nodes (the RD node, ports used by each network,
read from interior nodes of the block: 12, 6, 4); the block with one ruling cell per region: octahedron (yellow) + tetrahedron (red);
truncated tetrahedron (neutral) + its four tetrahedra (red); truncated octahedron (sand). One strut radius everywhere (DICTO 13 Dec:
no highlight by size). Region struts in neutral label colours (slate, bronze, ivory), faded."""
import json, itertools, sys, math
BLOCK = sys.argv[1]; OUT = sys.argv[2]
E = json.load(open(BLOCK))['edges']
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
REGC = {'octet': (0.48, 0.55, 0.64), 'pyrochlore': (0.70, 0.50, 0.30), 'truncated octahedra': (0.90, 0.86, 0.74)}
YEL = (232 / 255, 200 / 255, 82 / 255); RED = (0.80, 0.22, 0.14); SAND = (0.80, 0.68, 0.46); TTC = (0.62, 0.58, 0.52)
adj = {}
for a, b, r in E:
    a, b = tuple(a), tuple(b); adj.setdefault(a, []).append((b, r)); adj.setdefault(b, []).append((a, r))
ports = {}
for p, nb in adj.items():
    if 2 <= p[1] <= 6 and 2 <= p[2] <= 6:
        r = nb[0][1]
        if all(x[1] == r for x in nb) and ((r == 'octet' and -6 <= p[0] <= -2) or (r == 'pyrochlore' and 2 <= p[0] <= 6) or (r == 'truncated octahedra' and 10 <= p[0] <= 14)):
            ports.setdefault(r, set()).add(tuple(sorted(sub(q, p) for q, _ in nb)))
for r, s in ports.items(): print(r, 'port sets at interior nodes:', sorted({len(x) for x in s}))
assert {len(next(iter(ports[r]))) for r in ports} == {12, 6, 4}
def ofn(r): return sorted(ports[r], key=lambda x: x)[0]
RDV = [tuple(s * v for s, v in zip(sg, p)) for p in ((1, 1, 1),) for sg in itertools.product((1, -1), repeat=3)] + \
      [tuple(s * v for s, v in zip(sg, p)) for p in set(itertools.permutations((2, 0, 0))) for sg in itertools.product((1, -1), repeat=3)]
RDV = sorted(set(RDV))
RDN = sorted({tuple(s * v for s, v in zip(sg, p)) for p in set(itertools.permutations((1, 1, 0))) for sg in itertools.product((1, -1), repeat=3)})
def order(face, n):
    c = tuple(sum(x) / len(face) for x in zip(*face)); u = sub(face[0], c)
    w = (n[1] * u[2] - n[2] * u[1], n[2] * u[0] - n[0] * u[2], n[0] * u[1] - n[1] * u[0])
    return sorted(face, key=lambda p: math.atan2(dot(sub(p, c), w), dot(sub(p, c), u)))
def RD(s):
    return [[tuple(s * x for x in p) for p in order([q for q in RDV if dot(q, n) == 2], n)] for n in RDN]
poly = lambda F, col, a=1.0, edge=True: {'t': 'poly', 'faces': F, 'col': col, 'a': a, 'edge': edge}
tube = lambda A, B, col, a=1.0: {'t': 'tube', 'a': A, 'b': B, 'col': col, 'alpha': a}
ball = lambda P, col, a=1.0: {'t': 'ball', 'p': P, 'col': col, 'alpha': a}
scenes = {}
for k, (r, nm) in enumerate((('octet', 'node_12'), ('pyrochlore', 'node_6'), ('truncated octahedra', 'node_4'))):
    used = ofn(r)
    objs = [poly(RD(0.25), (0.86, 0.72, 0.40))]
    for d in used: objs.append(tube((0, 0, 0), tuple(1.0 * x for x in d), REGC[r]))
    for d in RDN:
        if d not in used: objs.append(tube((0, 0, 0), tuple(0.32 * x for x in d), (0.25, 0.23, 0.21)))
    scenes[nm] = {'objs': objs, 'cam': (3.2, -5.2, 2.6), 'ctr': (0, 0, 0), 'scale': 3.3, 'er': 0.035}
# block
objs = []
for a, b, r in E: objs.append(tube(tuple(a), tuple(b), REGC[r], 0.16 if r == 'octet' else 0.26))
nodes = {tuple(p) for a, b, r in E for p in (a, b)}
def cell_edges(V):
    V = list(V); return [(p, q) for p, q in itertools.combinations(V, 2) if dot(sub(p, q), sub(p, q)) == 2]
# octet: octahedron centre (-3,1,5) and the tetrahedron on its face (c+e1, c-e2, c+e3), apex c+(1,-1,1)
c = (-3, 1, 5); OCT = [add(c, tuple(s * (i == j) for j in range(3))) for i in range(3) for s in (1, -1)]
TET = [add(c, (1, 0, 0)), add(c, (0, -1, 0)), add(c, (0, 0, 1)), add(c, (1, -1, 1))]   # on the face toward the viewer
octF = [[add(c, (sx, 0, 0)), add(c, (0, sy, 0)), add(c, (0, 0, sz))] for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)]
tetF = [list(q) for q in itertools.combinations(TET, 3)]
assert all(p in nodes for p in OCT + TET)
# pyrochlore: truncated tetrahedron round a centre m: the 12 nearest sites equidistant; its 4 triangle faces carry the tetrahedra
py = {tuple(p) for a, b, r in E if r == 'pyrochlore' for p in (a, b)}
best = None
for m2 in itertools.product(range(4, 13), repeat=3):          # doubled centre candidates
    m = tuple(x / 2 for x in m2)
    ds = sorted((dot(sub(p, m), sub(p, m)), p) for p in py)
    if len(ds) > 12 and ds[0][0] == ds[11][0] and ds[12][0] > ds[11][0]:
        best = (m, [p for _, p in ds[:12]]); break
m, TT = best
tris = [q for q in itertools.combinations(TT, 3) if all(dot(sub(a, b), sub(a, b)) == 2 for a, b in itertools.combinations(q, 2))]
assert len(tris) == 4, len(tris)
ttets = []
for q in tris:
    apex = [p for p in py if p not in TT and all(dot(sub(p, a), sub(p, a)) == 2 for a in q)]
    assert len(apex) == 1; ttets.append(list(q) + apex)
# TT faces: 4 triangles + 4 hexagons (hexagon = TT points on a plane, found as 6 coplanar with no triangle)
def hull_faces(V):
    F = []
    for q in itertools.combinations(V, 3):
        n = (lambda u, w: (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]))(sub(q[1], q[0]), sub(q[2], q[0]))
        if n == (0, 0, 0): continue
        s = [dot(n, sub(p, q[0])) for p in V]
        if all(x <= 1e-9 for x in s) or all(x >= -1e-9 for x in s):
            f = frozenset(p for p, x in zip(V, s) if abs(x) < 1e-9)
            if all(not f < g for g, _ in F) and f not in [g for g, _ in F]:
                F = [(g, nn) for g, nn in F if not g < f] + [(f, n)]
    return [order(list(f), n) for f, n in F]
TTF = hull_faces(TT); assert sorted(len(f) for f in TTF) == [3, 3, 3, 3, 6, 6, 6, 6], sorted(len(f) for f in TTF)
# TO centre (11,2,4)
tc = (11, 2, 4)
TOV = [add(tc, tuple(s * v for s, v in zip(sg, p))) for p in set(itertools.permutations((0, 1, 2))) for sg in itertools.product((1, -1), repeat=3)]
TOV = sorted(set(TOV)); assert all(p in nodes for p in TOV)
TOF = hull_faces(TOV); assert sorted(len(f) for f in TOF) == [4] * 6 + [6] * 8
objs += [poly(octF, YEL, 0.92), poly(tetF, RED, 0.92), poly(TTF, TTC, 0.88)] + [poly([list(q) for q in itertools.combinations(t, 3)], RED, 0.75) for t in ttets] + [poly(TOF, SAND, 0.92)]
scenes['node_block'] = {'objs': objs, 'cam': (4 + 6, 4 - 34, 4 + 16), 'ctr': (4, 4, 4), 'scale': 27, 'er': 0.07, 'aspect': 0.5}
json.dump(scenes, open(OUT, 'w')); print({k: len(v['objs']) for k, v in scenes.items()}, 'TT centre', m)
