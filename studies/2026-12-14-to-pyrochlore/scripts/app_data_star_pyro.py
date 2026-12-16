"""App data for the world "Star Pyrochlores" (DICTO 16 Dec 2026: "an app page for both together with the new breathing pyrochlores
from yesterday"; decisions D1-D3, P3-P5: four networks; the two truncated-octet pyrochlores half at a time, up / down / both, cells
see-through). Exact geometry (Fractions / integers) from the study scripts, checked here, written as one ES module for k-mix
(src/app/star-pyro-data.js). Networks:
  tt   TT Star Pyrochlore 5:1: 13 TT-core stars (core + 4 heptahedra) + 28 small tetrahedra; 'fill': the 6 groove tetrahedra per star;
       'cages': the 4 large cages on the central star's faces and the 4 small cages beyond its small tetrahedra.
  to   TO Star Pyrochlore 6:1: 13 TO-core stars + 28 small tetrahedra; 'fill': the 6 groove wedges per star.
  hex  hexagon pyrochlore of the truncated octet (TO-TT through hexagons), ratio 2:1: cells (TO, TT up, TT down); tetrahedra of the
       up half (around TOs and TT ups, hexagon centres) and of the down half; both halves = a stella octangula at every TO.
  space the TT stars up and turned over fill space with small tetrahedra (the quarter cubic honeycomb grouped into stars).
  tri  triangle pyrochlore (CO-TT through triangles), ratio 5:4: cells (CO, TT up, TT down); tetrahedra of the two halves.
Each piece: kind, corners (floats), faces (corner index lists, outward order), group centre (for Pull apart). With Claude (Anthropic)."""
import itertools, json, math, os, sys
from fractions import Fraction as Fr
HR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../2026-12-11-heptahedron-rings/scripts')
OUT = sys.argv[1]
cwd = os.getcwd(); os.chdir(HR)
nsB = {}; exec(open('render_breathing.py').read().split('A, stars, smalls = patch(1)')[0].replace("OUT = sys.argv[1] if len(sys.argv) > 1 else '.'", "OUT = '.'"), nsB)
nsT = {}; exec(open('render_tet_star.py').read().split('vTO = vol(TO)')[0].replace("OUT = sys.argv[1] if len(sys.argv) > 1 else '.'", "OUT = '.'"), nsT)
nsG = {}; exec(open('tt_star_grooves.py').read().split('inhull = ')[0].replace("OUT = sys.argv[1] if len(sys.argv) > 1 else '.'", "OUT = '.'"), nsG)
nsC = {}; exec(open('star_pyro_cages.py').read().split('out = []')[0].replace("OUT = sys.argv[1] if len(sys.argv) > 1 else '.'", "OUT = '.'"), nsC)
os.chdir(cwd)
facets, vol, sub, dot, cross = nsT['facets'], nsT['vol'], nsT['sub'], nsT['dot'], nsT['cross']
checks = []
def piece(kind, P, g):
    P = [tuple(Fr(x) for x in p) for p in P]; idx = {p: i for i, p in enumerate(P)}
    c = tuple(sum(p[k] for p in P) / len(P) for k in range(3)); F = []
    for (n, d), Q in facets(P).items():
        Q = list(Q); fc = tuple(sum(q[k] for q in Q) / len(Q) for k in range(3)); u = sub(Q[0], fc); w = cross(n, u)
        Q.sort(key=lambda q: math.atan2(float(dot(sub(q, fc), w)), float(dot(sub(q, fc), u))))   # counter-clockwise seen from outside
        F.append([idx[q] for q in Q])
    return {'k': kind, 'v': [[round(float(x), 5) for x in p] for p in P], 'f': F, 'g': [round(float(x), 5) for x in g]}
def tr(P, t): return [tuple(p[k] + t[k] for k in range(3)) for p in P]
NET = {}
# ---- tt ----
A, stars, smalls = nsB['patch'](1)
grooves0 = nsG['tets']
pcs = []
for a, st in zip(A, stars):
    for j, P in enumerate(st): pcs.append(piece('core' if j == 0 else 'limb', P, a))
for S in smalls: pcs.append(piece('small', S, tuple(sum(p[k] for p in S) / 4 for k in range(3))))
fill = [piece('groove', tr(T, a), a) for a in A for T in grooves0]
cage = nsC['cage']; B4 = nsC['B4']
cages = [piece('cageL', cage(tuple(6 * x for x in b))[0], tuple(6 * x for x in b)) for b in B4] + \
        [piece('cageS', cage(tuple(-12 * x for x in b))[0], tuple(-12 * x for x in b)) for b in B4]
checks.append(('tt: 13 stars, 28 small, 78 grooves, 8 cages', len(A) == 13 and len(smalls) == 28 and len(fill) == 78 and len(cages) == 8))
checks.append(('tt: star + 6 grooves = regular tetrahedron 1000/3', sum(vol(P) for P in stars[0]) + sum(vol(T) for T in grooves0) == Fr(1000, 3)))
NET['tt'] = {'base': pcs, 'fill': fill, 'cages': cages}
# ---- to ----
TO, arm, NS = nsT['TO'], nsT['arm'], nsT['NS']
STAR = [TO] + [arm(n, 'A') for n in NS]; h = Fr(7, 2)
gen = [tuple(h * (ni[k] - nj[k]) for k in range(3)) for ni, nj in itertools.permutations(NS, 2)]
A2 = sorted({(Fr(0),) * 3} | set(gen))
Bs = sorted({tuple(a[k] + h * n[k] for k in range(3)) for a in A2 for n in NS})
corners = [tuple(3 * x for x in n) for n in NS]
wedges0 = []
sq = [tuple(s * (2 if k == i else 0) for k in range(3)) for i in range(3) for s in (1, -1)]
for c in sq:
    floor = [p for p in TO if sum(p[k] * c[k] for k in range(3)) == 4 * 1 and True]
    floor = [p for p in TO if dot(p, c) == 4]
    m = tuple(Fr(3, 2) * x for x in c)
    for ca, cb in itertools.combinations(corners, 2):
        if tuple(Fr(ca[k] + cb[k], 2) for k in range(3)) == m:
            d = tuple(Fr(ca[k] - cb[k], 6) for k in range(3)); wedges0.append(floor + [tuple(m[k] + d[k] for k in range(3)), tuple(m[k] - d[k] for k in range(3))])
pcs = []
for a in A2:
    for j, P in enumerate(STAR): pcs.append(piece('coreTO' if j == 0 else 'limb', tr(P, a), a))
for c in Bs: pcs.append(piece('small', [tuple(c[k] - Fr(n[k], 2) for k in range(3)) for n in NS], c))
fill = [piece('wedge', tr(W, a), a) for a in A2 for W in wedges0]
checks.append(('to: 6 wedges of 4/3, star + wedges = 72', len(wedges0) == 6 and all(vol(W) == Fr(4, 3) for W in wedges0) and sum(vol(P) for P in STAR) + sum(vol(W) for W in wedges0) == 72))
NET['to'] = {'base': pcs, 'fill': fill}
# ---- hex, tri (truncated octet, integer geometry of fig_octet_scenes.py) ----
os.chdir(os.path.dirname(os.path.abspath(__file__)))
nsO = {}; src = open('fig_octet_scenes.py').read().replace('OUT = sys.argv[1]', "OUT = '.'"); exec(src[:src.index('ALL = ')], nsO)
os.chdir(cwd)
ALL = nsO['cells'](3); cfaces = nsO['faces']
RAD = 13
EXACT_REG = []
def half(kind, gon, tt, rad):
    big, small = [], []
    for a in ALL:
        if max(map(abs, a[1])) > rad + 6: continue
        for b in ALL:
            if b[0] != tt: continue
            sh = set(a[2]) & set(b[2])
            if a[0] == kind and len(sh) == gon:
                pass
    # tetrahedra around each kind-cell and each tt-cell from the centres of their shared faces
    def centres(cell, other):
        out = []
        for b in ALL:
            if b[0] != other or sum((cell[1][k] - b[1][k]) ** 2 for k in range(3)) > 200: continue
            sh = set(cell[2]) & set(b[2])
            if len(sh) == gon: out.append(tuple(Fr(sum(p[k] for p in sh), gon) for k in range(3)))
        return out
    for a in ALL:
        if max(map(abs, a[1])) > rad: continue
        if a[0] == kind:
            P = centres(a, tt)
            if len(P) == 4: EXACT_REG.append(len({sum((p[k] - q[k]) ** 2 for k in range(3)) for p, q in itertools.combinations(P, 2)}) == 1); big.append(piece('pyroK', P, a[1]))
        if a[0] == tt:
            P = centres(a, kind)
            if len(P) == 4: EXACT_REG.append(len({sum((p[k] - q[k]) ** 2 for k in range(3)) for p, q in itertools.combinations(P, 2)}) == 1); small.append(piece('pyroT', P, a[1]))
    return big + small
for key, kind, gon in (('hex', 'TO', 6), ('tri', 'CO', 3)):
    up, down = half(kind, gon, 'TTu', RAD), half(kind, gon, 'TTd', RAD)
    bad = [T for T in up + down if len({round(sum((p[k] - q[k]) ** 2 for k in range(3)), 9) for p, q in itertools.combinations(T['v'], 2)}) != 1]
    for T in bad[:2]: print('  irregular', key, T['k'], T['g'], sorted({round(sum((p[k] - q[k]) ** 2 for k in range(3)), 4) for p, q in itertools.combinations(T['v'], 2)}))
    reg = not bad
    checks.append((f'{key}: every tetrahedron regular ({len(up)} up, {len(down)} down)', reg and len(up) > 10 and len(down) > 10))
    if key == 'hex':
        stel = all(len({tuple(p) for T in up + down if T['k'] == 'pyroK' and T['g'] == [float(x) for x in a[1]] for p in T['v']}) == 8
                   for a in ALL if a[0] == 'TO' and max(map(abs, a[1])) <= RAD - 6)
        checks.append(('hex: up and down tetrahedra around every inner TO = 8 cube corners (stella octangula)', stel))
    cl = [piece('cell' + a[0], a[2], a[1]) for a in ALL if a[0] in (kind, 'TTu', 'TTd') and max(map(abs, a[1])) <= RAD - 3]
    NET[key] = {'up': up, 'down': down, 'cells': cl}
checks.append(('hex, tri: every tetrahedron regular, exactly (Fractions)', all(EXACT_REG) and len(EXACT_REG) > 300))
# ---- space: the TT stars fill space with small tetrahedra (DICTO 16 Dec: "1 yes sort the six first"; heptahedron-rings
# star_pair_exact.py tiling 1, the only one up to congruence; = the quarter cubic honeycomb grouped into stars): stars up (core,
# limb), stars turned over (coreD, limbD), small tetrahedra; every body whose centre lies within RS of the origin.
cwd2 = os.getcwd(); os.chdir(HR)
nsS = {}; exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0], nsS)
os.chdir(cwd2)
TTs, limbS = nsS['TT'], nsS['limb']
STARS = [TTs] + [limbS(i, 2) for i in range(4)]
TETs = [tuple(Fr(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
negS = lambda P: [tuple(-x for x in p) for p in P]
La, Lb, Lc, Ld, Le, Lf = 8, 4, 0, 20, 12, 4; BASIS = [(La, 0, 0), (Lb, Ld, 0), (Lc, Le, Lf)]
BOD = [('up', STARS, (0, 0, 0)), ('down', [negS(P) for P in STARS], (2, 6, 2)), ('tet', [TETs], (6, 6, 2)), ('tet', [negS(TETs)], (4, 0, 0))]
RS = 13; space = []; nbod = {'up': 0, 'down': 0, 'tet': 0}; vsum = Fr(0)
for m in itertools.product(range(-6, 7), repeat=3):
    v = tuple(sum(m[i] * BASIS[i][k] for i in range(3)) for k in range(3))
    for kind, parts, t in BOD:
        tt = tuple(v[k] + t[k] for k in range(3)); Ps = [tr(Q, tt) for Q in parts]
        cen = [sum(float(p[k]) for Q in Ps for p in Q) / sum(len(Q) for Q in Ps) for k in range(3)]
        if math.sqrt(sum(x * x for x in cen)) > RS: continue
        nbod[kind] += 1; g = tuple(Fr(round(x * 1000), 1000) for x in cen)
        for j, Q in enumerate(Ps):
            k = 'small' if kind == 'tet' else ('core' if j == 0 else 'limb') + ('D' if kind == 'down' else '')
            space.append(piece(k, Q, g)); vsum += vol(Q)
checks.append(('space: per period 2 stars + 2 small tetrahedra fill the period exactly (952/3 x 2 + 8/3 x 2 = 640 = covolume)',
               2 * sum(vol(P) for P in STARS) + 2 * vol(TETs) == La * Ld * Lf))
checks.append((f'space: patch of {nbod["up"]} stars up, {nbod["down"]} turned over, {nbod["tet"]} small tetrahedra', nbod['up'] > 5 and nbod['down'] > 5))
NET['space'] = {'base': space}
for nm, ok in checks: print(('ok   ' if ok else 'FAIL ') + nm)
meta = {k: {g: len(v) for g, v in d.items()} for k, d in NET.items()}
with open(OUT, 'w') as f:
    f.write('// Generated by k-research studies/2026-12-14-to-pyrochlore/scripts/app_data_star_pyro.py (exact geometry, checked there).\n')
    f.write('// The world "Star Pyrochlores" (world-star-pyro.js). Piece: k kind, v corners, f faces (outward), g group centre.\n')
    f.write('export default ' + json.dumps(NET, separators=(',', ':')) + ';\n')
print('pieces', meta, 'bytes', os.path.getsize(OUT))
print('FINAL ok' if all(ok for _, ok in checks) else 'FINAL FAIL')
