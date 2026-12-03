# DICTO · dictospheres.com — scenes for the two figures of #126 Version 2, Theorem 8 (skins are Goldberg cages), for the house three.js
# renderer (render3d.py and shots.mjs, copied unchanged from the Amber-Ammann study, the #118 v2 gold standard).
# Geometry reused, not new: skin_cages.py (tetrahedra, skin_graph, faces_of), geom_check.py (piece, order: the real piece polytopes in
# true coordinates) and chiral_sets.py (geodesic, tets_from_hull, graph_from_tets) of this study, executed from their own files.
# Each bond is drawn from the centre of one piece through the centre of the pentagon where the two pieces meet (clipped, as in
# geom_check.py) to the centre of the other; pieces are drawn shrunk about their centres so that the bonds show.
# Clean Goldberg polyhedra: the polar of the geodesic triangulation (points on the unit sphere): one vertex per triangle, one face per
# point. Checks printed, then FINAL ok.  With Claude (Anthropic).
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
VIOLET, BLUE, GREEN = '#8a5cc4', '#3a70cd', '#488e48'          # dodecahedron, icosahedron, cube (app colours, element-colours)
WINDOW, BOND, EDGE = '#c4c7c9', '#f2ece0', '#2b261e'            # neutral: window pieces, bonds, edges

# DICTO 3 Dec ("make colors agree with each row"): each row's cage and ring bonds in tints of that row's piece colour
D_PENT, D_HEX = '#b192e0', '#6c5a8a'                            # dodecahedron rows: light violet pentagons (and their bonds), muted violet hexagons
I_PENT, I_HEX = '#86aee8', '#566f93'                            # icosahedron row: light blue, muted blue
C_PENT, C_HEX = '#9fc2b4', '#6f8296'                            # (2,1) row: light sage (the sage shape rings the pentagons), slate
Y_BOND, G_RING = '#f7e9a6', '#a6dca6'                           # octahedron bonds light yellow; cube build square-ring bonds light green
SHAPES = ['#c99e95', '#7f93a8', '#8aa39a']                     # neutral labels: the three shapes of the GP(2,1) set
SHRINK = 0.42; LOG = []; INFO = {}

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

def build(T, d, col, shape_col=None):
    """skin d of the build cut from the tetrahedra T (kept corner O = 0): pieces, bond graph (model), bond paths through the contacts"""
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
    cols = {k: (shape_col[k[1]] if shape_col else col) if k[0] == 'U' else WINDOW for k in P}
    return P, G, cen, paths, cols

def piece_part(F, col, c=None, s=1.0, rad=0.004):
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
    return {'v': np.round(V, 6).tolist(), 't': tris, 'c': [col] * len(tris), 'a': 1.0, 'tubes': [[x, y, EDGE, None] for x, y in sorted(E)], 'rad': rad, 'balls': []}

def ring_edges(G, L):
    """bonds on a cycle of length L (L = 5: the 12 pentagons of a fullerene, its only 5-cycles; L = 4: the squares)"""
    out = set()
    def walk(path):
        if len(path) == L:
            if path[0] in G[path[-1]]: out.update(frozenset(e) for e in zip(path, path[1:] + path[:1]))
            return
        for w in G[path[-1]]:
            if w not in path: walk(path + [w])
    for v in G: walk([v])
    return out

def bond_part(paths, rad, ring=(), ringcol=None):
    V, tubes = [], []
    for (a, m, b), on in zip(paths, ring or [False] * len(paths)):
        col = ringcol if on else BOND
        i = len(V); V += [a, m, b]; tubes += [[i, i + 1, col, EDGE], [i + 1, i + 2, col, EDGE]]
    return {'v': np.round(np.array(V), 6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': tubes, 'rad': rad, 'balls': []}

def skin_scene(B, dirv, shrink, erad, brad, L=5, rc=None):
    """shrink None: the whole skin, pieces full size. Otherwise pieces shrunk about their centres, bonds drawn; for skins of more than
    50 pieces the near half only (pieces whose centre lies on the viewer's side of the plane through O across the view)."""
    P, G, cen, paths, cols = B
    dv = np.array(dirv, float); dv /= np.linalg.norm(dv)
    keep = {k for k in P if shrink is None or len(P) <= 50 or cen[k] @ dv >= 0}
    parts = [piece_part(F, cols[k], cen[k] if shrink else None, shrink or 1.0, erad) for k, F in P.items() if k in keep]
    if shrink:
        R = ring_edges(G, L); pp = [(a, m, b) for a, m, b, p, q in paths if p in keep and q in keep]
        on = [frozenset((p, q)) in R for a, m, b, p, q in paths if p in keep and q in keep]
        LOG.append(f'   drawn: {len(keep)} of {len(P)} pieces, {len(pp)} bonds, of them {sum(on)} round a {L}-ring; {L}-ring bonds in all {len(R)}')
        parts.append(bond_part([x for x, o in zip(pp, on) if not o], brad))
        parts.append(bond_part([x for x, o in zip(pp, on) if o], brad * 1.5, [True] * sum(on), rc))
    return parts

def goldberg_poly(pts, M=np.eye(3)):
    """polar of the triangulation of points on the unit sphere: vertex per triangle, face per point"""
    pts = pts @ M.T; Hh = ConvexHull(pts); tri = Hh.simplices
    Vx = np.array([np.linalg.solve(pts[s], np.ones(3)) for s in tri])
    around = collections.defaultdict(list)
    for t, s in enumerate(tri):
        for i in s: around[i].append(t)
    faces = []
    for i, ts in around.items():
        p = pts[i]; u = Vx[ts[0]] - p; u -= (u @ p) * p; u /= np.linalg.norm(u); v = np.cross(p, u)
        faces.append(sorted(ts, key=lambda t: math.atan2((Vx[t] - p) @ v, (Vx[t] - p) @ u)))
    for i, f in zip(around, faces): assert np.allclose(Vx[f] @ pts[i], 1.0)   # planar faces: polar plane x . p_i = 1
    return Vx, faces

def poly_part(Vx, faces, colfun, rad):
    tris, cols, E = [], [], set()
    for f in faces:
        for a, b in zip(f[1:-1], f[2:]): tris.append([int(f[0]), int(a), int(b)]); cols.append(colfun(len(f)))
        for x, y in zip(f, f[1:] + f[:1]): E.add((min(x, y), max(x, y)))
    return [{'v': np.round(Vx, 6).tolist(), 't': tris, 'c': cols, 'a': 1.0, 'tubes': [[int(x), int(y), EDGE, None] for x, y in sorted(E)], 'rad': rad, 'balls': []}]

FACES_IN = lambda pent, hexa: (lambda n: {5: pent, 6: hexa}[n])
def ext(parts, dirv, pad=1.06):
    x, y, _ = basis(dirv); Pp = np.vstack([np.array(p['v']).reshape(-1, 3) for p in parts if p['v']])
    return float(max(np.abs(Pp @ x).max(), np.abs(Pp @ y).max()) * pad)
def scene(parts, dirv): d = np.array(dirv, float); d /= np.linalg.norm(d); return {'E': ext(parts, d), 'dir': d.tolist(), 'parts': parts}
def faces_count(G): fs = faces_of(G); return dict(sorted(collections.Counter(fs).items()))
SWAP = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 1]], float)            # icosa() vertices -> the dodecahedron's face-centre directions

# ---------- Figure A: dodecahedron build, skins 0, 1, 2 ----------
TD = tetrahedra('D'); DIR_D = (0.5257 + 0.10, 0.10, 0.8507)          # near a five-fold axis (a face centre), tilted a little
Fc = {key(np.array(t[0]) / np.linalg.norm(t[0])) for t in TD}
Ic = {key(np.array(v) / np.linalg.norm(v) @ SWAP.T) for v in icosa()}
assert Fc == Ic; LOG.append('dodecahedron face-centre directions = icosa() vertices with x, y swapped (clean GP(n,n) drawn in the same orientation)')
scA = []; INFO['A'] = []
for d in (0, 1, 2):
    B = build(TD, d, VIOLET); G = B[1]; fc = faces_count(G)
    h = d + 1; Tn = 3 * h * h
    assert G.number_of_nodes() == 20 * Tn and set(dict(G.degree()).values()) == {3} and fc == {5: 12, 6: 10 * Tn - 10}
    nU = sum(1 for k in B[0] if k[0] == 'U'); nW = len(B[0]) - nU
    LOG.append(f'D skin {d}: {len(B[0])} pieces ({nU} pieces + {nW} window pieces), {G.number_of_edges()} bonds, each through one pentagon-on-pentagon contact (clipped); faces {fc} -> GP({h},{h})')
    scA.append(scene(skin_scene(B, DIR_D, SHRINK, [0.0040, 0.0030, 0.0024][d], [0.0075, 0.0055, 0.0042][d], rc=D_PENT), DIR_D))
    INFO['A'].append([d, len(B[0]), nU, nW, G.number_of_edges(), fc[6]])
for d in (0, 1, 2):
    h = d + 1; pts = geodesic(h, h); Vx, fcs = goldberg_poly(pts, SWAP)
    c = collections.Counter(len(f) for f in fcs); assert len(Vx) == 60 * h * h and c == {5: 12, 6: 30 * h * h - 10}, c
    pent_dirs = {key(np.mean(Vx[f], axis=0) / np.linalg.norm(np.mean(Vx[f], axis=0))) for f in fcs if len(f) == 5}
    assert pent_dirs == Fc
    LOG.append(f'clean GP({h},{h}): {len(Vx)} vertices, faces {dict(sorted(c.items()))}; its 12 pentagons centred on the dodecahedron face centres')
    scA.append(scene(poly_part(Vx, fcs, FACES_IN(D_PENT, D_HEX), [0.0045, 0.0034, 0.0027][d]), DIR_D))
write(os.path.join(OUT, 'skinsD.html'), scA)

# ---------- Figure B ----------
scB = []; INFO['B'] = {}
TI = tetrahedra('I'); DIR_I = (0.10, 0.5257 + 0.08, 0.8507)          # near a five-fold axis (a corner), tilted a little
for d in (0, 1):
    B = build(TI, d, BLUE); G = B[1]; fc = faces_count(G); h = d + 1
    assert G.number_of_nodes() == 20 * h * h and fc.get(5) == 12 and fc.get(6, 0) == 10 * h * h - 10 and set(fc) <= {5, 6}
    LOG.append(f'I skin {d}: {len(B[0])} pieces, {G.number_of_edges()} bonds, faces {fc} -> GP({h},0)')
    scB.append(scene(skin_scene(B, DIR_I, SHRINK, 0.0042, [0.0080, 0.0060][d], rc=I_PENT), DIR_I)); INFO['B'][f'I{d}'] = [len(B[0]), G.number_of_edges()]
Vx, fcs = goldberg_poly(geodesic(2, 0)); c = collections.Counter(len(f) for f in fcs); assert len(Vx) == 80 and c == {5: 12, 6: 30}
Ipent = {key(np.mean(Vx[f], axis=0) / np.linalg.norm(np.mean(Vx[f], axis=0))) for f in fcs if len(f) == 5}
assert Ipent == {key(np.array(v) / np.linalg.norm(v)) for v in icosa()}
LOG.append(f'clean GP(2,0): 80 vertices, faces {dict(sorted(c.items()))}; pentagons on the icosahedron corners')
scB.append(scene(poly_part(Vx, fcs, FACES_IN(I_PENT, I_HEX), 0.0042), DIR_I))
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
B = build(T21, 0, None, [SHAPES[c] for c in cls]); G = B[1]; fc = faces_count(G)
assert len(B[0]) == 140 and fc == {5: 12, 6: 60}
LOG.append(f'GP(2,1) set: 140 heptahedra, shapes (by triangle, largest perimeter first) {dict(sorted(ncls.items()))}, all one hand; body {G.number_of_edges()} bonds, faces {fc}')
scB.append(scene(skin_scene(B, DIR_C, None, 0.0042, 0), DIR_C))
scB.append(scene(skin_scene(B, DIR_C, SHRINK, 0.0040, 0.0060, rc=C_PENT), DIR_C))
Vx, fcs = goldberg_poly(P21); c = collections.Counter(len(f) for f in fcs); assert len(Vx) == 140 and c == {5: 12, 6: 60}
LOG.append(f'clean GP(2,1) from the same triangulation: 140 vertices, faces {dict(sorted(c.items()))}')
scB.append(scene(poly_part(Vx, fcs, FACES_IN(C_PENT, C_HEX), 0.0040), DIR_C)); INFO['B']['C'] = [len(B[0]), G.number_of_edges(), [ncls[i] for i in range(3)]]
# cube build body
Vc = [p for p in itertools.product((-1, 1), repeat=3)]; Tc = []
DIR_K = (0.38, 0.27, 1.0)
def cube_tets():
    out = []
    for f in FACES0(Vc, 2.0):
        Fc_ = tuple(sum(Vc[t][q] for t in f) / 4 for q in range(3))
        for a, b in itertools.combinations(f, 2):
            if abs(math.dist(Vc[a], Vc[b]) - 2) < 1e-9: out.append((Fc_, Vc[a], Vc[b]))
    return out
Tc = cube_tets()
B = build(Tc, 0, GREEN); G = B[1]; fc = faces_count(G); assert len(B[0]) == 24 and fc == {4: 6, 6: 8}
LOG.append(f'cube body: 24 pieces, {G.number_of_edges()} bonds, faces {fc}')
cube_net = scene(skin_scene(B, DIR_K, SHRINK, 0.0045, 0.0085, L=4, rc=G_RING), DIR_K)
TO = np.array(sorted(set(q for p in itertools.permutations((0, 1, 2)) for s in itertools.product((-1, 1), repeat=3) for q in [tuple(a * b for a, b in zip(p, s))])), float)
Ht = ConvexHull(TO); planes = collections.defaultdict(set)
for s, eq in zip(Ht.simplices, Ht.equations): planes[tuple(np.round(eq, 6))] |= set(s)
tf = []
for eq, vs in planes.items():
    n = np.array(eq[:3]); vs = list(vs); c0 = TO[vs].mean(axis=0); u = TO[vs[0]] - c0; u /= np.linalg.norm(u); v = np.cross(n, u)
    tf.append(sorted(vs, key=lambda i: math.atan2((TO[i] - c0) @ v, (TO[i] - c0) @ u)))
c = collections.Counter(len(f) for f in tf); assert len(TO) == 24 and c == {4: 6, 6: 8}
LOG.append(f'truncated octahedron (permutations of (0, ±1, ±2), the permutahedron of order 4): 24 vertices, faces {dict(sorted(c.items()))}')
# octahedron build body (DICTO 3 Dec: the permutahedron twice, as a solid and as a network): the 8 centre-to-face pyramids of the
# octahedron with corners (±3, 0, 0), ..., each cut at a third (piece of geom_check.py, cell 0) = 8 half-cubes. Check: the corners of
# the union's hull are exactly the 24 vertices of the truncated octahedron TO above, and the pieces' volumes add up to its volume.
YELLOW = '#e8c852'                                                     # octahedron (element colours)
Vo = [tuple(3.0 * (i == j) * sg for j in range(3)) for i in range(3) for sg in (1, -1)]
To = [(a, b, c) for a in Vo[0:2] for b in Vo[2:4] for c in Vo[4:6]]
Po = [piece(X, (0, 0, 0), True) for X in To]
Vp = [np.unique(np.round(np.vstack([np.array(f[2]) for f in F]), 9), axis=0) for F in Po]
allv = np.unique(np.round(np.vstack(Vp), 9), axis=0); Ho = ConvexHull(allv)
hullv = {key(allv[i]) for i in Ho.vertices}; tov = {key(v) for v in TO}
vols = sum(ConvexHull(v).volume for v in Vp)
assert len(Po) == 8 and all(len(F) == 7 for F in Po) and hullv == tov and abs(vols - Ht.volume) < 1e-9 and abs(Ho.volume - Ht.volume) < 1e-9
LOG.append(f'octahedron body: 8 heptahedra (7 faces each, half-cubes), hull corners = the 24 vertices of TO: {hullv == tov}; '
           f'piece volumes add to {vols:.6f} = TO volume {Ht.volume:.6f} (no gap, no overlap)')
oparts = []
for F, v in zip(Po, Vp):
    c = v.mean(axis=0); off = 0.12 * c                                 # pulled apart slightly, along each piece's centre direction
    part = piece_part(F, YELLOW, None, 1.0, 0.0045); part['v'] = np.round(np.array(part['v']) + off, 6).tolist(); oparts.append(part)
scB.append(scene(oparts, DIR_K))
# octahedron build bond network (DICTO 3 Dec: "the bond network of cube doesn't match render of 8 piece" -> the builds swap): model
# (skin_graph, d = 0) checked against every pentagon contact of the 8 real pieces (clipping of geom_check.py, all pairs).
Bo = build(To, 0, YELLOW); Go = Bo[1]
pent_pairs, other = set(), collections.Counter()
for (p, q) in itertools.combinations(list(Bo[0]), 2):
    for (n1, o1, F1) in Bo[0][p]:
        for (n2, o2, F2) in Bo[0][q]:
            if np.linalg.norm(n1 + n2) > 1e-7 or abs(o1 + o2) > 1e-7: continue
            m, A = poly_contact(F1, F2, n1)
            if m is None: continue
            if (len(F1), len(F2)) == (5, 5): pent_pairs.add(frozenset((p, q)))
            else: other[tuple(sorted((len(F1), len(F2))))] += 1
model = {frozenset(e) for e in Go.edges()}
cube_iso = nx.is_isomorphic(Go, nx.hypercube_graph(3))
assert Go.number_of_nodes() == 8 and Go.number_of_edges() == 12 and set(dict(Go.degree()).values()) == {3} and pent_pairs == model and cube_iso
LOG.append(f'octahedron body network: {Go.number_of_nodes()} pieces, {Go.number_of_edges()} bonds, degrees {sorted(set(dict(Go.degree()).values()))}; '
           f'pentagon-pentagon contacts of the real pieces = model bonds: {pent_pairs == model} ({len(pent_pairs)}); other contacts of positive area: {dict(other)}; '
           f'isomorphic to the cube graph: {cube_iso}')
INFO['B']['O'] = [Go.number_of_nodes(), Go.number_of_edges()]
scB.append(scene(skin_scene(Bo, DIR_K, SHRINK, 0.0045, 0.0090, L=4, rc=Y_BOND), DIR_K))
scB.append(cube_net)
write(os.path.join(OUT, 'every.html'), scB)
json.dump(INFO, open(os.path.join(OUT, 'info.json'), 'w'))
open(os.path.join(H, 'goldberg_scenes.log'), 'w').write('\n'.join(LOG) + '\nFINAL ok\n'); print('\n'.join(LOG)); print('FINAL ok')
