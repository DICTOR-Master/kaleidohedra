"""Scenes for the truncated-octet figure (DICTO 14 Dec 2026: "renders of the TT to CO pyrochlore networks"; with Claude (Anthropic)).
Exact integer geometry of tt_to_net.py: octet nodes n = 6*(even-sum integer points); CO at n (corners n+perms(+-2,+-2,0)), TO at
n+(6,0,0) (corners +perms(+-4,+-2,0)), TT up/down at n+-(3,3,3) (corners: tetrahedron cut at a third). Faces from the hull of the
corners; shared faces = common corners (equal edges, face to face). Splits: TO-TTup through hexagons, CO-TTup through triangles (the
TTdown halves are the twin networks). Red = regular tetrahedra of shared-face centres (the agreed tetrahedron colour); TO sand, TT slate,
CO ivory: neutral labels. Checks: every drawn tetrahedron regular; every cell of the split in the block has 4 links."""
import itertools, json, math, sys
from fractions import Fraction as Fr
OUT = sys.argv[1]
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def signed(ps): return sorted({tuple(s * v for s, v in zip(sg, p)) for p in ps for sg in itertools.product((1, -1), repeat=3)})
def perms(t): return set(itertools.permutations(t))
UP = [(-3, -3, -3), (3, 3, -3), (3, -3, 3), (-3, 3, 3)]
def faces(V):
    F = {}
    for a, b, c in itertools.combinations(V, 3):
        n = cross(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        s = [dot(sub(p, a), n) for p in V]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            if all(x >= 0 for x in s): n = tuple(-x for x in n)
            g = math.gcd(*n); n = tuple(x // g for x in n)
            F[n] = [p for p, x in zip(V, s) if x == 0]
    out = []
    for n, f in F.items():
        c = tuple(sum(p[i] for p in f) / len(f) for i in range(3)); u = sub(f[0], c); w = cross(n, u)
        out.append(sorted(f, key=lambda p: math.atan2(dot(sub(p, c), w), dot(sub(p, c), u))))
    return out
def cells(R):
    out = []
    for m in itertools.product(range(-R, R + 1), repeat=3):
        if sum(m) % 2: continue
        n = tuple(6 * x for x in m)
        out.append(('CO', n, [add(n, p) for p in signed(perms((2, 2, 0)))]))
        o = add(n, (6, 0, 0)); out.append(('TO', o, [add(o, p) for p in signed(perms((4, 2, 0)))]))
        for sg, tag in ((1, 'TTu'), (-1, 'TTd')):
            t = add(n, (3*sg,)*3); vs = [add(t, tuple(sg*x for x in v)) for v in UP]
            out.append((tag, t, sorted({tuple(a[i] + (b[i] - a[i]) // 3 for i in range(3)) for a in vs for b in vs if a != b})))
    return out
ALL = [c for c in cells(3) if max(map(abs, c[1])) <= 15]
SAND = (0.80, 0.68, 0.46); SLATE = (0.48, 0.55, 0.64); PALE = (0.92, 0.89, 0.80); RED = (0.80, 0.22, 0.14)
COL = {'TO': SAND, 'TTu': SLATE, 'TTd': SLATE, 'CO': PALE}
def poly(F, col, a=1.0, edge=True): return {'t': 'poly', 'faces': F, 'col': col, 'a': a, 'edge': edge}
def tet(P): return poly([list(q) for q in itertools.combinations(P, 3)], RED)
def shrink(c, k):
    C = c[1]; return [[tuple(C[i] + k * (p[i] - C[i]) for i in range(3)) for p in f] for f in faces(c[2])]
def split(kind, gon, rad):
    """cells of the split (kind + TTu) within rad of the origin; shared faces; tetrahedra of face centres"""
    sel = [c for c in ALL if c[0] in (kind, 'TTu') and dot(c[1], c[1]) <= rad * rad]
    links, nbr = [], {c[1]: [] for c in sel}
    for a in sel:
        if a[0] != kind: continue
        for b in ALL:
            if b[0] != 'TTu': continue
            sh = set(a[2]) & set(b[2])
            if len(sh) == gon:
                f = [f for f in faces(b[2]) if set(f) == sh][0]
                ctr = tuple(Fr(sum(p[i] for p in f), gon) for i in range(3))
                nbr[a[1]].append(ctr)
                if b[1] in nbr: nbr[b[1]].append(ctr); links.append(f)
    tets, ok = [], True
    for c in sel:
        P = nbr[c[1]]
        if c[0] == kind: ok &= len(P) == 4
        if len(P) == 4:
            ok &= len({dot(sub(p, q), sub(p, q)) for p, q in itertools.combinations(P, 2)}) == 1
            tets.append([tuple(float(x) for x in p) for p in P])
    return sel, links, tets, ok
cam = (26, -38, 22)
def fit(pts, margin=1.12):
    d = [x / math.sqrt(dot(cam, cam)) for x in cam]; u = cross(d, (0, 0, 1)); L = math.sqrt(dot(u, u)); u = [x / L for x in u]; w = cross(u, d)
    xs = [dot(p, u) for p in pts]; ys = [dot(p, w) for p in pts]
    return margin * max(max(xs) - min(xs), max(ys) - min(ys))
camf = lambda s: tuple(x * 4 for x in cam)
scenes, ok = {}, True
blk = [c for c in ALL if dot(c[1], c[1]) <= 13 * 13]
pts = [p for c in blk for p in c[2]]
scenes['oct_a'] = {'objs': [poly(faces(c[2]), COL[c[0]]) for c in blk], 'cam': camf(0), 'ctr': (0, 0, 0), 'scale': fit(pts)}
for key, kind, gon in (('hex', 'TO', 6), ('tri', 'CO', 3)):
    sel, links, tets, good = split(kind, gon, 14); ok &= good
    P = [p for c in sel for p in c[2]]; s = fit(P)
    scenes[f'oct_{key}_a'] = {'objs': [poly(shrink(c, 0.70), COL[c[0]]) for c in sel] + [poly([f], (0.30, 0.72, 0.72)) for f in links], 'cam': camf(0), 'ctr': (0, 0, 0), 'scale': s}
    selb, _, tetsb, goodb = split(kind, gon, 10); ok &= goodb; sb = fit([p for c in selb for p in c[2]])
    scenes[f'oct_{key}_b'] = {'objs': [poly(faces(c[2]), COL[c[0]], 0.12) for c in selb] + [tet(t) for t in tetsb], 'cam': camf(0), 'ctr': (0, 0, 0), 'scale': sb}
    _, _, tbig, gbig = split(kind, gon, 24); ok &= gbig     # the pyrochlore alone from a larger patch (no partial edge), trimmed to a ball
    tets_c = [t for t in tbig if sum(sum(q[i] for q in t) ** 2 for i in range(3)) / 16 <= 15 * 15]
    print(key, 'alone: tetrahedra', len(tets_c))
    scenes[f'oct_{key}_c'] = {'objs': [tet(t) for t in tets_c], 'cam': camf(0), 'ctr': (0, 0, 0), 'scale': fit([q for t in tets_c for q in t])}   # DICTO 14 Dec: the pyrochlore alone
    if key == 'hex':      # DICTO: "theres a co in the pyrochlore": one CO at the centre of a void, with every tetrahedron of the cage
        cage = [t for t in tets if any(abs(sum(x * x for x in q) - 24) < 1e-9 for q in t)]
        pts = {tuple(q) for t in cage for q in t if abs(sum(x * x for x in q) - 24) < 1e-9}
        on = sorted(sum(1 for q in t if abs(sum(x * x for x in q) - 24) < 1e-9) for t in cage)
        ok &= len(pts) == 12 and on == [2] * 6 + [3] * 4    # 6 large tetrahedra with an edge on the cage, 4 small with a face
        co = next(c for c in ALL if c[0] == 'CO' and c[1] == (0, 0, 0))
        scenes['oct_cage'] = {'objs': [poly(faces(co[2]), PALE)] + [tet(t) for t in cage], 'cam': camf(0), 'ctr': (0, 0, 0), 'scale': fit([q for t in cage for q in t], 1.18)}
        print('cage: 12 points', len(pts), '; tetrahedra round the void', len(cage))
    print(key, 'cells', len(sel), 'links', len(links), 'tetrahedra', len(tets), 'regular, 4 links each:', good)
json.dump(scenes, open(OUT, 'w')); print({k: len(v['objs']) for k, v in scenes.items()})
print('FINAL ok' if ok else 'FINAL FAIL')
