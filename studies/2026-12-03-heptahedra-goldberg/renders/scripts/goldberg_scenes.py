# DICTO · dictospheres.com — scenes for the two figures of #126 Version 2, Theorem 8 (skins are Goldberg cages), for the house three.js
# renderer (render3d.py and shots.mjs, copied unchanged from the Amber-Ammann study, the #118 v2 gold standard).
# Geometry reused, not new: skin_cages.py (tetrahedra, skin_graph, faces_of), geom_check.py (piece, order: the real piece polytopes in
# true coordinates) and chiral_sets.py (geodesic, tets_from_hull, graph_from_tets) of this study, executed from their own files.
# Each bond is drawn from the centre of one piece through the centre of the pentagon where the two pieces meet (clipped, as in
# geom_check.py) to the centre of the other; pieces are drawn shrunk about their centres so that the bonds show.
# Clean Goldberg polyhedra: the polar of the geodesic triangulation (points on the unit sphere): one vertex per triangle, one face per
# point.
# Colours (DICTO 3 Dec: "have the shapes and colours match the parts of the reciprocal structures in the same way we used C116 to map
# to the Aequi"): the cage and its triangulation are reciprocal, each cage face = one corner of the triangulation. A corner takes the
# plane family of its axis, coloured exactly as in #124 (the Aequi colours of hs_page_data.py): 5-fold dodecahedron planes (violet),
# 3-fold icosahedron planes (light blue), 2-fold rhombic triacontahedron planes (light grey), other directions tan ("other planes",
# checked not to be rhombic dodecahedron directions); octahedral builds: 4-fold cube planes (green), 3-fold octahedron planes
# (yellow), 2-fold rhombic dodecahedron planes (tan). A piece (or window piece) takes the family of the highest-symmetry corner of its
# triangle (5-fold, 4-fold, 3-fold, 2-fold, other; coordinator's correction 3 Dec, so that the pentagon rings show). A cage face takes its corner's family colour only if that
# colour is on a piece of the same row (column in Figure 7), else a muted grey. Bonds one neutral light colour.
# Checks printed, then FINAL ok.  With Claude (Anthropic).
import os, sys, math, itertools, collections, json
import numpy as np
from scipy.spatial import ConvexHull
H = os.path.dirname(os.path.abspath(__file__)); ST = os.path.join(H, '..', '..'); OUT = os.path.join(H, '..', 'html'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, H)
from render3d import write, basis
src = lambda f, a, b: (lambda s: s[s.index(a):s.index('\nok = True', s.index(a))] if a else s.split(b)[0])(open(os.path.join(ST, f)).read())
exec(src('skin_cages.py', None, 'ok = True'))
exec(src('geom_check.py', 'def piece', 'ok = True'))
exec(src('chiral_sets.py', 'def graph_from_tets', 'ok = True'))
FACES0 = faces                                                         # skin_cages.faces (the name is reused below)
BOND, EDGE, WEDGE, MUTED = '#f2ece0', '#2b261e', '#a39a8c', '#66635d'   # bonds; piece edges; window-piece edges (lighter, thinner); muted cage faces
# the #124 colours, exactly as hs_page_data.py (C116 -> Minana Aequi figure): COL, mix, colOf
COL = {'C': '#488e48', 'O': '#e8c852', 'T': '#cd3e28', 'D': '#8a5cc4', 'I': '#3a70cd', 'RD': '#b3a489', 'RT': '#8e9aa5'}
def mix(a, b, t): return '#' + ''.join('%02x' % round(int(a[1 + 2 * i:3 + 2 * i], 16) * (1 - t) + int(b[1 + 2 * i:3 + 2 * i], 16) * t) for i in range(3))
def colOf(key): base = COL[key.replace('2', '')]; return mix(base, '#ffffff', 0.45) if key.endswith('2') else base
FAMCOL = {'D': colOf('D'), 'I2': colOf('I2'), 'RT2': colOf('RT2'), 'X': colOf('RD'), 'C': colOf('C'), 'O': colOf('O'), 'RD': colOf('RD')}
FAMNAME = {'D': 'dodecahedron planes', 'I2': 'icosahedron planes', 'RT2': 'rhombic triacontahedron planes', 'X': 'other planes',
           'C': 'cube planes', 'O': 'octahedron planes', 'RD': 'rhombic dodecahedron planes'}
PRI = {'D': 0, 'C': 1, 'I2': 2, 'O': 2, 'RT2': 3, 'RD': 3, 'X': 4}
SHRINK = 0.42; LOG = []; INFO = {}
unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)

def ico_frame(F5):
    F5 = [unit(u) for u in F5]; c5 = 1 / 5 ** 0.5
    adj = lambda a, b: abs(a @ b - c5) < 1e-5
    two = {key(unit(a + b)) for a, b in itertools.combinations(F5, 2) if adj(a, b)}
    three = {key(unit(a + b + c)) for a, b, c in itertools.combinations(F5, 3) if adj(a, b) and adj(b, c) and adj(a, c)}
    assert len(F5) == 12 and len(two) == 30 and len(three) == 20
    return [('D', [unit(u) for u in F5]), ('I2', [unit(u) for u in three]), ('RT2', [unit(u) for u in two])]
OCT = [('C', [unit(v) for v in itertools.product((-1, 0, 1), repeat=3) if sum(map(abs, v)) == 1]),
       ('O', [unit(v) for v in itertools.product((-1, 1), repeat=3)]),
       ('RD', [unit(v) for v in itertools.product((-1, 0, 1), repeat=3) if sum(map(abs, v)) == 2])]
RD12 = OCT[2][1]
def fam(v, frame):
    u = unit(v)
    for k, dirs in frame:
        if min(np.linalg.norm(u - w) for w in dirs) < 1e-6: return k
    return 'X'

def poly_contact(F1, F2, nw):
    """overlap polygon of two opposite faces on one plane (clipping of geom_check.clip_area), returned in 3D"""
    P, u, v, c = order(F1, nw); Q, _, _, _ = order(F2, -nw)
    to2 = lambda p: np.array([(p - c) @ u, (p - c) @ v])
    area = lambda R: 0.5 * sum(R[i][0] * R[(i + 1) % len(R)][1] - R[(i + 1) % len(R)][0] * R[i][1] for i in range(len(R)))
    poly = [to2(p) for p in P]; cl = [to2(q) for q in Q]
    if area(cl) < 0: cl = cl[::-1]
    if area(poly) < 0: poly = poly[::-1]
    out = poly
    for i in range(len(cl)):
        A, B = cl[i], cl[(i + 1) % len(cl)]; inp = out; out = []
        if not inp: break
        side = lambda p: (B[0] - A[0]) * (p[1] - A[1]) - (B[1] - A[1]) * (p[0] - A[0])
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]; sp, sq = side(p), side(q)
            if sp >= 0: out.append(p)
            if (sp >= 0) != (sq >= 0): t = sp / (sp - sq); out.append(p + t * (q - p))
    if len(out) < 3 or abs(area(out)) < 1e-6: return None, 0.0
    return np.mean([c + x * u + y * v for x, y in out], axis=0), abs(area(out))

def tri_corners(X, k, d):
    """the triangle of Δ_{d+1} of piece k: up (piece) at n -> corners n + e_i; down (window) at m -> m + e_i + e_j; point = sum c_q X_q / (d+1)"""
    kind, t, n = k
    L = [tuple(n[q] + (q == i) for q in range(3)) for i in range(3)] if kind == 'U' else \
        [tuple(n[q] + (q == i) + (q == j) for q in range(3)) for i, j in ((0, 1), (1, 2), (0, 2))]
    assert all(sum(c) == d + 1 for c in L)
    return [sum(c[q] * np.array(X[q], float) for q in range(3)) / (d + 1) for c in L]

def build(T, d, frame):
    """skin d of the build cut from the tetrahedra T (kept corner O = 0): pieces, bond graph (model), bond paths through the contacts,
    and each piece's plane family (the highest-symmetry corner of its triangle)"""
    G, _, _ = graph_from_tets(T, d)
    P = {}
    for t, X in enumerate(T):
        for n in itertools.product(range(d + 1), repeat=3):
            if sum(n) == d: P[('U', t, n)] = piece(X, n, True)
            if sum(n) == d - 1: P[('W', t, n)] = piece(X, n, False)
    assert set(P) == set(G.nodes())
    cen = {k: np.mean(np.unique(np.round(np.vstack([np.array(f[2]) for f in F]), 9), axis=0), axis=0) for k, F in P.items()}
    paths = []
    for p, q in G.edges():
        hits = []
        for (n1, o1, F1) in P[p]:
            for (n2, o2, F2) in P[q]:
                if np.linalg.norm(n1 + n2) > 1e-7 or abs(o1 + o2) > 1e-7: continue
                m, A = poly_contact(F1, F2, n1)
                if m is not None: hits.append((len(F1), len(F2), m))
        assert len(hits) == 1 and hits[0][:2] == (5, 5), (p, q, hits)       # every bond: exactly one contact, pentagon on pentagon
        paths.append((cen[p], hits[0][2], cen[q], p, q))
    fams, corners, ring = {}, {}, collections.defaultdict(list)
    for k in P:
        cs = tri_corners(T[k[1]], k, d)
        fs = [fam(c, frame) for c in cs]
        for c, f in zip(cs, fs): corners[key(unit(c))] = f; ring[key(unit(c))].append(k)
        fams[k] = min(fs, key=PRI.get)                                   # the highest-symmetry corner of its triangle
    # ring check: for each corner (= cage face), are all the pieces of its triangles (its ring) in its family's colour?
    ties = collections.defaultdict(lambda: [0, 0])
    for c, ks in ring.items():
        f = corners[c]; ties[f][1] += 1; ties[f][0] += all(FAMCOL[fams[k]] == FAMCOL[f] for k in ks)
    ties = {f: f'{a}/{b} rings whole' for f, (a, b) in sorted(ties.items(), key=lambda kv: PRI[kv[0]])}
    other = [kk for kk, f in corners.items() if f == 'X']
    assert not any(min(np.linalg.norm(np.array(kk) - w) for w in RD12) < 1e-6 for kk in other)   # 'other' corners: not rhombic dodecahedron directions
    return dict(P=P, G=G, cen=cen, paths=paths, fams=fams, corners=corners, ties=ties)

def count(d): return dict(sorted(collections.Counter(d.values()).items(), key=lambda kv: PRI[kv[0]]))

def piece_part(F, col, c=None, s=1.0, rad=0.004, ecol=EDGE):
    V, tris, ids, E = [], [], {}, set()
    def vid(p):
        k = tuple(np.round(p, 7))
        if k not in ids: ids[k] = len(V); V.append(np.asarray(p))
        return ids[k]
    for nw, off, Pf in F:
        Q, *_ = order(Pf, nw); ii = [vid(p) for p in Q]
        a, b = V[ii[0]], V[ii[1]]; cc = V[ii[2]]
        if np.cross(b - a, cc - a) @ nw < 0: ii = ii[::-1]
        for x, y in zip(ii[1:-1], ii[2:]): tris.append([ii[0], x, y])
        for x, y in zip(ii, ii[1:] + ii[:1]): E.add((min(x, y), max(x, y)))
    V = np.array(V)
    if c is not None: V = c + s * (V - c)
    return {'v': np.round(V, 6).tolist(), 't': tris, 'c': [col] * len(tris), 'a': 1.0, 'tubes': [[x, y, ecol, None] for x, y in sorted(E)], 'rad': rad, 'balls': []}

def bond_part(paths, rad):
    V, tubes = [], []
    for a, m, b in paths:
        i = len(V); V += [a, m, b]; tubes += [[i, i + 1, BOND, EDGE], [i + 1, i + 2, BOND, EDGE]]
    return {'v': np.round(np.array(V), 6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': tubes, 'rad': rad, 'balls': []}

def skin_scene(B, dirv, shrink, erad, brad, pull=0.0, name=''):
    """shrink None: the whole skin, pieces full size (pulled apart by pull x centre). Otherwise pieces shrunk about their centres,
    bonds drawn; for skins of more than 50 pieces the near half only (centre on the viewer's side of the plane through O)."""
    P, cen = B['P'], B['cen']
    dv = unit(dirv)
    keep = [k for k in P if shrink is None or len(P) <= 50 or cen[k] @ dv >= 0]
    parts = []
    for k in keep:
        w = k[0] == 'W'
        part = piece_part(P[k], FAMCOL[B['fams'][k]], cen[k] if shrink else None, shrink or 1.0, erad * (0.6 if w else 1.0), WEDGE if w else EDGE)
        if pull: part['v'] = np.round(np.array(part['v']) + pull * cen[k], 6).tolist()
        parts.append(part)
    shown = count({k: B['fams'][k] for k in keep})
    if shrink:
        pp = [(a, m, b) for a, m, b, p, q in B['paths'] if p in keep and q in keep]
        parts.append(bond_part(pp, brad))
        LOG.append(f'   {name}: drawn {len(keep)} of {len(P)} pieces {shown}, {len(pp)} bonds')
    else: LOG.append(f'   {name}: drawn {len(keep)} of {len(P)} pieces {shown}')
    return parts, shown

def goldberg_poly(pts, M=np.eye(3)):
    """polar of the triangulation of points on the unit sphere: vertex per triangle, face per point (returned with its point)"""
    pts = pts @ M.T; Hh = ConvexHull(pts); tri = Hh.simplices
    Vx = np.array([np.linalg.solve(pts[s], np.ones(3)) for s in tri])
    around = collections.defaultdict(list)
    for t, s in enumerate(tri):
        for i in s: around[i].append(t)
    faces, fpts = [], []
    for i, ts in around.items():
        p = pts[i]; u = Vx[ts[0]] - p; u -= (u @ p) * p; u /= np.linalg.norm(u); v = np.cross(p, u)
        faces.append(sorted(ts, key=lambda t: math.atan2((Vx[t] - p) @ v, (Vx[t] - p) @ u))); fpts.append(p)
    for p, f in zip(fpts, faces): assert np.allclose(Vx[f] @ p, 1.0)   # planar faces: polar plane x . p = 1
    return Vx, faces, fpts

def cage_scene(Vx, faces, fpts, frame, row_fams, rad, B=None, name=''):
    """faces coloured by their corner's family when that colour is on a piece of the row, else muted; check: the family counts of the
    cage's corners equal those of the triangulation corners of the matching skin B"""
    ff = [fam(p, frame) for p in fpts]; cnt = collections.Counter(ff)
    if B is not None: assert cnt == collections.Counter(B['corners'].values()), (cnt, collections.Counter(B['corners'].values()))
    assert all(len(f) == 5 for f, k in zip(faces, ff) if k in ('D', 'C')) and all(len(f) == 6 for f, k in zip(faces, ff) if k not in ('D', 'C'))
    tris, cols, E = [], [], set()
    shown = collections.Counter()
    for f, k in zip(faces, ff):
        col = FAMCOL[k] if FAMCOL[k] in {FAMCOL[x] for x in row_fams} else MUTED; shown[k if col != MUTED else 'muted ' + k] += 1
        for a, b in zip(f[1:-1], f[2:]): tris.append([int(f[0]), int(a), int(b)]); cols.append(col)
        for x, y in zip(f, f[1:] + f[:1]): E.add((min(x, y), max(x, y)))
    LOG.append(f'   {name}: {len(faces)} faces by corner family {dict(sorted(cnt.items(), key=lambda kv: PRI[kv[0]]))}; drawn {dict(shown)}'
               + (' (= the corner families of the skin\'s triangulation)' if B is not None else ''))
    return [{'v': np.round(Vx, 6).tolist(), 't': tris, 'c': cols, 'a': 1.0, 'tubes': [[int(x), int(y), EDGE, None] for x, y in sorted(E)], 'rad': rad, 'balls': []}], dict(shown)

def ext(parts, dirv, pad=1.06):
    x, y, _ = basis(dirv); Pp = np.vstack([np.array(p['v']).reshape(-1, 3) for p in parts if p['v']])
    return float(max(np.abs(Pp @ x).max(), np.abs(Pp @ y).max()) * pad)
def scene(parts, dirv): d = unit(dirv); return {'E': ext(parts, d), 'dir': d.tolist(), 'parts': parts}
def faces_count(G): fs = faces_of(G); return dict(sorted(collections.Counter(fs).items()))
SWAP = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 1]], float)            # icosa() vertices -> the dodecahedron's face-centre directions
PANELS = {}

# ---------- Figure A: dodecahedron build, skins 0, 1, 2 ----------
TD = tetrahedra('D'); DIR_D = (0.5257 + 0.10, 0.10, 0.8507)          # near a five-fold axis (a face centre), tilted a little
Fc = {key(unit(t[0])) for t in TD}
Ic = {key(unit(v) @ SWAP.T) for v in icosa()}
assert Fc == Ic; LOG.append('dodecahedron face-centre directions = icosa() vertices with x, y swapped (clean GP(n,n) drawn in the same orientation)')
FR_D = ico_frame([unit(v) @ SWAP.T for v in icosa()]); FR_I = ico_frame([unit(v) for v in icosa()])
scA, cagesA = [], []; INFO['A'] = []; famsA = set(); cornA = collections.defaultdict(set); mutedA = collections.defaultdict(set)
for d in (0, 1, 2):
    B = build(TD, d, FR_D); G = B['G']; fc = faces_count(G)
    h = d + 1; Tn = 3 * h * h
    assert G.number_of_nodes() == 20 * Tn and set(dict(G.degree()).values()) == {3} and fc == {5: 12, 6: 10 * Tn - 10} and len(B['corners']) == 10 * Tn + 2
    nU = sum(1 for k in B['P'] if k[0] == 'U'); nW = len(B['P']) - nU
    LOG.append(f'D skin {d}: {len(B["P"])} pieces ({nU} + {nW} window), {G.number_of_edges()} bonds, faces {fc} -> GP({h},{h}); triangulation corners {len(B["corners"])} '
               f'{count(B["corners"])}; pieces by family {count(B["fams"])} rings in colour {B["ties"]}')
    parts, shown = skin_scene(B, DIR_D, SHRINK, [0.0040, 0.0030, 0.0024][d], [0.0060, 0.0045, 0.0036][d], name=f'skin {d} panel')
    scA.append(scene(parts, DIR_D)); PANELS[f'A skin {d}'] = dict(all=count(B['fams']), shown=shown)
    pts = geodesic(h, h); Vx, fcs, fp = goldberg_poly(pts, SWAP)
    c = collections.Counter(len(f) for f in fcs); assert len(Vx) == 60 * h * h and c == {5: 12, 6: 30 * h * h - 10}, c
    cp, cs = cage_scene(Vx, fcs, fp, FR_D, set(B['fams'].values()), [0.0045, 0.0034, 0.0027][d], B, name=f'GP({h},{h}) panel')
    cagesA.append(scene(cp, DIR_D)); PANELS[f'A GP({h},{h})'] = cs
    famsA |= set(B['fams'].values()) | {k for k in cs if not k.startswith('muted')}
    for k, n in collections.Counter(B['corners'].values()).items(): (cornA if k in famsA else mutedA)[k].add(n)
    INFO['A'].append([d, len(B['P']), nU, nW, G.number_of_edges(), fc[6]])
write(os.path.join(OUT, 'skinsD.html'), scA + cagesA)

# ---------- Figure B ----------
scB = []; INFO['B'] = {}; famsB = set(); cornB = collections.defaultdict(set)
TI = tetrahedra('I'); DIR_I = (0.10, 0.5257 + 0.08, 0.8507)          # near a five-fold axis (a corner), tilted a little
rowI = set(); BI = []
for d in (0, 1):
    B = build(TI, d, FR_I); G = B['G']; fc = faces_count(G); h = d + 1; BI.append(B)
    assert G.number_of_nodes() == 20 * h * h and fc.get(5) == 12 and fc.get(6, 0) == 10 * h * h - 10 and set(fc) <= {5, 6}
    LOG.append(f'I skin {d}: {len(B["P"])} pieces, {G.number_of_edges()} bonds, faces {fc} -> GP({h},0); corners {count(B["corners"])}; pieces {count(B["fams"])} rings in colour {B["ties"]}')
    parts, shown = skin_scene(B, DIR_I, SHRINK, 0.0042, [0.0065, 0.0050][d], name=f'I skin {d} panel')
    scB.append(scene(parts, DIR_I)); INFO['B'][f'I{d}'] = [len(B['P']), G.number_of_edges()]; rowI |= set(B['fams'].values())
    PANELS[f'B I skin {d}'] = dict(all=count(B['fams']), shown=shown)
Vx, fcs, fp = goldberg_poly(geodesic(2, 0)); c = collections.Counter(len(f) for f in fcs); assert len(Vx) == 80 and c == {5: 12, 6: 30}
cp, cs = cage_scene(Vx, fcs, fp, FR_I, rowI, 0.0042, BI[1], name='GP(2,0) panel'); scB.append(scene(cp, DIR_I)); PANELS['B GP(2,0)'] = cs
famsB |= rowI | {k for k in cs if not k.startswith('muted')}
# chiral set (2,1)
P21 = geodesic(2, 1); T21, Hh, deg = tets_from_hull(P21)
def shape_key(tri):
    A, Bv, C = (np.array(x) for x in tri); out = []
    for X, Y, Z in ((A, Bv, C), (Bv, C, A), (C, A, Bv)):
        s = np.sign(np.dot(np.cross(Y - X, Z - X), X))
        out.append(tuple(round(v, 6) for v in (np.linalg.norm(X), np.linalg.norm(Y), np.linalg.norm(Z), np.linalg.norm(Y - X), np.linalg.norm(Z - Y), np.linalg.norm(X - Z), s)))
    return min(out)
keys = sorted({shape_key(t) for t in T21}, key=lambda k: -sum(k[3:6])); assert len(keys) == 3
cls = [keys.index(shape_key(t)) for t in T21]; ncls = collections.Counter(cls)
assert all(k[6] == 1 for k in keys)                                   # every triangle counterclockwise from outside: one hand
DIR_C = DIR_I
B = build(T21, 0, FR_I); G = B['G']; fc = faces_count(G)
assert len(B['P']) == 140 and fc == {5: 12, 6: 60} and len(B['corners']) == 72
byshape = collections.Counter((cls[k[1]], B['fams'][k]) for k in B['P'])
LOG.append(f'GP(2,1) set: 140 heptahedra, shapes {dict(sorted(ncls.items()))}, one hand; body {G.number_of_edges()} bonds, faces {fc}; corners {count(B["corners"])}; '
           f'pieces {count(B["fams"])} rings in colour {B["ties"]}; by (shape, family) {dict(sorted(byshape.items()))}')
rowC = set(B['fams'].values())
parts, shown = skin_scene(B, DIR_C, None, 0.0042, 0, name='(2,1) set panel'); scB.append(scene(parts, DIR_C)); PANELS['B (2,1) set'] = dict(all=count(B['fams']))
parts, shown = skin_scene(B, DIR_C, SHRINK, 0.0040, 0.0050, name='(2,1) network panel'); scB.append(scene(parts, DIR_C)); PANELS['B (2,1) network'] = dict(shown=shown)
Vx, fcs, fp = goldberg_poly(P21); c = collections.Counter(len(f) for f in fcs); assert len(Vx) == 140 and c == {5: 12, 6: 60}
cp, cs = cage_scene(Vx, fcs, fp, FR_I, rowC, 0.0040, B, name='GP(2,1) panel'); scB.append(scene(cp, DIR_C)); PANELS['B GP(2,1)'] = cs
famsB |= rowC | {k for k in cs if not k.startswith('muted')}
INFO['B']['C'] = [len(B['P']), G.number_of_edges(), [ncls[i] for i in range(3)]]
# truncated octahedron (for the octahedron body check)
TO = np.array(sorted(set(q for p in itertools.permutations((0, 1, 2)) for s in itertools.product((-1, 1), repeat=3) for q in [tuple(a * b for a, b in zip(p, s))])), float)
Ht = ConvexHull(TO)
# octahedron build (DICTO 3 Dec): the 8 centre-to-face pyramids of the octahedron with corners (±3, 0, 0), ..., each cut at a third =
# 8 half-cubes. Checks: the corners of the union's hull are exactly the 24 vertices of TO, the volumes add up to its volume; the bond
# network (model, d = 0) = every pentagon contact of the real pieces (all pairs clipped), isomorphic to the cube graph.
DIR_K = (0.38, 0.27, 1.0)
Vo = [tuple(3.0 * (i == j) * sg for j in range(3)) for i in range(3) for sg in (1, -1)]
To = [(a, b, c) for a in Vo[0:2] for b in Vo[2:4] for c in Vo[4:6]]
Bo = build(To, 0, OCT); Go = Bo['G']
Vp = [np.unique(np.round(np.vstack([np.array(f[2]) for f in F]), 9), axis=0) for F in Bo['P'].values()]
allv = np.unique(np.round(np.vstack(Vp), 9), axis=0); Ho = ConvexHull(allv)
hullv = {key(allv[i]) for i in Ho.vertices}; tov = {key(v) for v in TO}
vols = sum(ConvexHull(v).volume for v in Vp)
assert len(Vp) == 8 and all(len(F) == 7 for F in Bo['P'].values()) and hullv == tov and abs(vols - Ht.volume) < 1e-9 and abs(Ho.volume - Ht.volume) < 1e-9
LOG.append(f'octahedron body: 8 heptahedra (7 faces each, half-cubes), hull corners = the 24 vertices of TO: {hullv == tov}; piece volumes add to {vols:.6f} = TO volume {Ht.volume:.6f}')
pent_pairs, other = set(), collections.Counter()
for (p, q) in itertools.combinations(list(Bo['P']), 2):
    for (n1, o1, F1) in Bo['P'][p]:
        for (n2, o2, F2) in Bo['P'][q]:
            if np.linalg.norm(n1 + n2) > 1e-7 or abs(o1 + o2) > 1e-7: continue
            m, A = poly_contact(F1, F2, n1)
            if m is None: continue
            if (len(F1), len(F2)) == (5, 5): pent_pairs.add(frozenset((p, q)))
            else: other[tuple(sorted((len(F1), len(F2))))] += 1
model = {frozenset(e) for e in Go.edges()}
cube_iso = nx.is_isomorphic(Go, nx.hypercube_graph(3))
assert Go.number_of_nodes() == 8 and Go.number_of_edges() == 12 and set(dict(Go.degree()).values()) == {3} and pent_pairs == model and cube_iso
LOG.append(f'octahedron body network: 8 pieces, 12 bonds, degree 3; pentagon contacts of the real pieces = model bonds: {pent_pairs == model} ({len(pent_pairs)}); '
           f'other contacts of positive area: {dict(other)}; isomorphic to the cube graph: {cube_iso}; corners {count(Bo["corners"])}; pieces {count(Bo["fams"])} rings in colour {Bo["ties"]}')
INFO['B']['O'] = [8, 12]
parts, shown = skin_scene(Bo, DIR_K, None, 0.0045, 0, pull=0.12, name='octahedron body panel'); scB.append(scene(parts, DIR_K)); PANELS['B octahedron body'] = dict(shown=shown)
parts, shown = skin_scene(Bo, DIR_K, SHRINK, 0.0045, 0.0075, name='octahedron network panel'); scB.append(scene(parts, DIR_K)); PANELS['B octahedron network'] = dict(shown=shown)
famsB |= set(Bo['fams'].values())
# cube build body network
Vc = [p for p in itertools.product((-1, 1), repeat=3)]
Tc = []
for f in FACES0(Vc, 2.0):
    Fc_ = tuple(sum(Vc[t][q] for t in f) / 4 for q in range(3))
    for a, b in itertools.combinations(f, 2):
        if abs(math.dist(Vc[a], Vc[b]) - 2) < 1e-9: Tc.append((Fc_, Vc[a], Vc[b]))
Bc = build(Tc, 0, OCT); G = Bc['G']; fc = faces_count(G); assert len(Bc['P']) == 24 and fc == {4: 6, 6: 8}
LOG.append(f'cube body: 24 pieces, {G.number_of_edges()} bonds, faces {fc}; corners {count(Bc["corners"])}; pieces {count(Bc["fams"])} rings in colour {Bc["ties"]}')
parts, shown = skin_scene(Bc, DIR_K, SHRINK, 0.0045, 0.0075, name='cube network panel'); scB.append(scene(parts, DIR_K)); PANELS['B cube network'] = dict(shown=shown)
famsB |= set(Bc['fams'].values())
write(os.path.join(OUT, 'every.html'), scB)
for Bx in BI + [B, Bo, Bc]:
    for k, n in collections.Counter(Bx['corners'].values()).items():
        if k in famsB: cornB[k].add(n)
lab = lambda k, ns: f"{FAMNAME[k].replace(' planes', '')} ({', '.join(str(n) for n in sorted(ns))})"
INFO['legendA'] = [[FAMCOL[k], lab(k, cornA[k])] for k in sorted(famsA, key=PRI.get)] + \
                  [[MUTED, 'on no piece']]; INFO['mutedA'] = [lab(k, mutedA[k]) for k in sorted(mutedA, key=PRI.get)]
INFO['legendB'] = [[FAMCOL[k], lab(k, cornB[k])] for k in sorted(famsB, key=lambda k: (PRI[k], k))]
LOG.append(f"legend A: {INFO['legendA']}; muted: {INFO['mutedA']}"); LOG.append(f"legend B: {INFO['legendB']}")
INFO['panels'] = PANELS; INFO['muted'] = MUTED
json.dump(INFO, open(os.path.join(OUT, 'info.json'), 'w'), indent=0)
open(os.path.join(H, 'goldberg_scenes.log'), 'w').write('\n'.join(LOG) + '\nFINAL ok\n'); print('\n'.join(LOG)); print('FINAL ok')
