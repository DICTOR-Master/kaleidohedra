# DICTO · dictospheres.com — scenes for the four figures of #126 Version 2, Theorem 8 (skins have the networks of Goldberg cages), for the house three.js
# renderer (render3d.py and shots.mjs, copied unchanged from the Amber-Ammann study, the #118 v2 gold standard).
# Geometry reused, not new: skin_cages.py (tetrahedra, skin_graph, faces_of), geom_check.py (piece, order: the real piece polytopes in
# true coordinates) and chiral_sets.py (geodesic, tets_from_hull, graph_from_tets) of this study, executed from their own files.
# Each bond is drawn from the centre of one piece through the centre of the pentagon where the two pieces meet (clipped, as in
# geom_check.py) to the centre of the other; pieces are drawn shrunk about their centres so that the bonds show.
# The cage beside a skin is the Goldberg polyhedron of its class, drawn as the polar of the geodesic triangulation (flat faces), in the
# same orientation as the pieces (its 12 pentagons on the same five-fold axes, checked) and scaled so that its corners have the mean
# radius of the piece centres; it has the same face counts (checked; the bond network's 12 pentagons are each ringed by five
# full pieces), not the piece centres themselves.
# Colours (DICTO 3 Dec: "make them make sense simply overall"): each build in its solid's app colour (dodecahedron violet, octahedron
# yellow, cube green; the (2,0), (2,1), (3,1), (3,2) sets, not Platonic solids, neutrals rose grey, slate, taupe, sage); window pieces the same colour, paler; bonds one
# light neutral; on a cage the 12 pentagons (the special faces, each where five pieces ring a corner of the triangulation) in the colour
# of its pieces, the hexagons light grey. Checks printed, then FINAL ok.  With Claude (Anthropic).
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
def mix(a, b, t): return '#' + ''.join('%02x' % round(int(a[1 + 2 * i:3 + 2 * i], 16) * (1 - t) + int(b[1 + 2 * i:3 + 2 * i], 16) * t) for i in range(3))
VIOLET, BLUE, YELLOW, GREEN, SLATE = '#8a5cc4', '#3a70cd', '#e8c852', '#488e48', '#7f93a8'   # app colours (element-colours); slate neutral
ROSEG = '#a38c8c'                                                         # neutral for the (2,0) row
TAUPE, SAGE = '#8f7f6e', '#6f8c82'                                       # neutrals for the (3,1) and (3,2) rows
PALE = lambda c: mix(c, '#ffffff', 0.35)                                 # window pieces: the same colour, paler
BOND, EDGE, HEXGREY = '#f2ece0', '#2b261e', '#c4c7c9'                    # bonds; edges; hexagons light grey
SHRINK = 0.42; LOG = []; INFO = {}
unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)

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

def build(T, d):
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
    return dict(P=P, G=G, cen=cen, paths=paths)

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

def bond_part(paths, rad):
    V, tubes = [], []
    for a, m, b in paths:
        i = len(V); V += [a, m, b]; tubes += [[i, i + 1, BOND, EDGE], [i + 1, i + 2, BOND, EDGE]]
    return {'v': np.round(np.array(V), 6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': tubes, 'rad': rad, 'balls': []}

def skin_scene(B, col, dirv, shrink, erad, brad, pull=0.0):
    """shrink None: the whole skin, pieces full size (pulled apart by pull x centre). Otherwise pieces shrunk about their centres,
    bonds drawn. Every piece and every bond is drawn."""
    P, cen = B['P'], B['cen']; dv = unit(dirv)
    keep = list(P)                                                       # DICTO 3 Dec: whole panels, every piece and every bond
    parts = []
    for k in keep:
        part = piece_part(P[k], PALE(col) if k[0] == 'W' else col, cen[k] if shrink else None, shrink or 1.0, erad)
        if pull: part['v'] = np.round(np.array(part['v']) + pull * cen[k], 6).tolist()
        parts.append(part)
    if shrink: parts.append(bond_part([(a, m, b) for a, m, b, p, q in B['paths'] if p in keep and q in keep], brad))
    return parts

def ring_check(B):
    """faces of the plane embedding of the bond network; every pentagon ringed by five full pieces (no window piece)"""
    G = B['G']; ok, emb = nx.check_planarity(G); assert ok
    seen, cyc = set(), []
    for u, v in emb.edges():
        if (u, v) in seen: continue
        cyc.append(emb.traverse_face(u, v, mark_half_edges=seen))
    pent = [f for f in cyc if len(f) == 5]; assert len(pent) == 12 and all(k[0] == 'U' for f in pent for k in f)
    return dict(sorted(collections.Counter(len(f) for f in cyc).items()))

def goldberg_poly(pts, M=np.eye(3)):
    """polar of the triangulation of points on the unit sphere: vertex per triangle, face per point"""
    pts = pts @ M.T; Hh = ConvexHull(pts); tri = Hh.simplices
    Vx = np.array([np.linalg.solve(pts[s], np.ones(3)) for s in tri])
    around = collections.defaultdict(list)
    for t, s in enumerate(tri):
        for i in s: around[i].append(t)
    faces, fpts = [], []
    for i, ts in around.items():
        p = pts[i]; u = Vx[ts[0]] - p; u -= (u @ p) * p; u /= np.linalg.norm(u); v = np.cross(p, u)
        faces.append(sorted(ts, key=lambda t: math.atan2((Vx[t] - p) @ v, (Vx[t] - p) @ u))); fpts.append(p)
    for p, f in zip(fpts, faces): assert np.allclose(Vx[f] @ p, 1.0)   # flat faces: polar plane x . p = 1
    return Vx, faces, fpts

def cage_part(B, pts, M, col, rad, F5):
    """the Goldberg polyhedron (polar of the geodesic triangulation pts, turned by M), scaled to the mean radius of the piece centres;
    pentagons in the pieces' colour, hexagons light grey. Checks: same face counts as the bond network; pentagons on the axes F5."""
    Vx, faces, fpts = goldberg_poly(pts, M)
    r = np.mean([np.linalg.norm(c) for c in B['cen'].values()]); Vx = Vx * r / np.mean(np.linalg.norm(Vx, axis=1))
    cnt = dict(sorted(collections.Counter(len(f) for f in faces).items())); assert cnt == ring_check(B)
    pdirs = {key(unit(p)) for p, f in zip(fpts, faces) if len(f) == 5}; assert pdirs == F5
    tris, cols, E = [], [], set()
    for f in faces:
        c = col if len(f) == 5 else HEXGREY
        for a, b in zip(f[1:-1], f[2:]): tris.append([int(f[0]), int(a), int(b)]); cols.append(c)
        for x, y in zip(f, f[1:] + f[:1]): E.add((min(x, y), max(x, y)))
    assert len(Vx) == len(B['P'])                                         # N corners = N heptahedra (DICTO 3 Dec: make the equality visible)
    assert len(E) == B['G'].number_of_edges()                            # B edges = B bonds: the panel numbers match (heptahedra = corners, bonds = edges)
    dots = {'v': np.round(Vx * 1.002, 6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': rad * 4.0, 'balls': [[i, col] for i in range(len(Vx))]}
    return [{'v': np.round(Vx, 6).tolist(), 't': tris, 'c': cols, 'a': 1.0, 'tubes': [[int(x), int(y), EDGE, None] for x, y in sorted(E)], 'rad': rad, 'balls': []}, dots], cnt, r

from render3d import project
def pent_ring_px(B, dirv, E):
    """pixel distance from the panel centre (800, 800) of the centre of the network pentagon (5 piece centres) on the view axis"""
    G = B['G']; ok, emb = nx.check_planarity(G); seen, cyc = set(), []
    for u, v in emb.edges():
        if (u, v) in seen: continue
        cyc.append(emb.traverse_face(u, v, mark_half_edges=seen))
    f = max((f for f in cyc if len(f) == 5), key=lambda f: unit(np.mean([B['cen'][k] for k in f], axis=0)) @ unit(dirv))
    return float(np.linalg.norm(project(np.mean([B['cen'][k] for k in f], axis=0), dirv, E)[0] - 800))
def pent_face_px(cp, dirv, E):
    """the same for the cage: centre of the pentagon face (coloured faces are the pentagons) nearest the view axis"""
    V = np.array(cp[0]['v']); T = cp[0]['t']; C = cp[0]['c']; cols = {c for c in C if c != HEXGREY}
    pts = {i for t, c in zip(T, C) if c in cols for i in t}
    # group pentagon corners into faces: the five corners nearest the axis among pentagon corners, by direction
    P = V[sorted(pts)]; dv = unit(dirv); top = sorted(P, key=lambda x: -(unit(x) @ dv))[:5]
    return float(np.linalg.norm(project(np.mean(top, axis=0), dirv, E)[0] - 800))
PX_LOG = []
def ext(parts, dirv, pad=1.06):
    x, y, _ = basis(dirv); Pp = np.vstack([np.array(p['v']).reshape(-1, 3) for p in parts if p['v']])
    return float(max(np.abs(Pp @ x).max(), np.abs(Pp @ y).max()) * pad)
def scene(parts, dirv, E=None): d = unit(dirv); return {'E': E or ext(parts, d), 'dir': d.tolist(), 'parts': parts}
def faces_count(G): fs = faces_of(G); return dict(sorted(collections.Counter(fs).items()))
def cage_fits(cage, E, dirv):
    x, y, _ = basis(unit(dirv)); Pp = np.array(cage[0]['v']); return float(max(np.abs(Pp @ x).max(), np.abs(Pp @ y).max())) < E / 1.01

# ---------- Figure A: dodecahedron build, skins 0, 1, 2 ----------
TD = tetrahedra('D'); DIR_D = tuple(unit((1.0, 0.0, (1 + 5 ** .5) / 2)))   # exactly along a five-fold axis (a face centre): a pentagon dead centre
SWAP = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 1]], float)            # icosa() vertices -> the dodecahedron's face-centre directions
F5D = {key(unit(t[0])) for t in TD}; F5I = {key(unit(v)) for v in icosa()}; assert F5D == {key(unit(v) @ SWAP.T) for v in icosa()}
scA, cagesA = [], []; INFO['A'] = []
for d in (0, 1, 2):
    B = build(TD, d); G = B['G']; fc = faces_count(G); h = d + 1; Tn = 3 * h * h
    assert G.number_of_nodes() == 20 * Tn and set(dict(G.degree()).values()) == {3} and fc == {5: 12, 6: 10 * Tn - 10}
    nU = sum(1 for k in B['P'] if k[0] == 'U'); nW = len(B['P']) - nU
    s = scene(skin_scene(B, VIOLET, DIR_D, SHRINK, [0.0040, 0.0030, 0.0024][d], [0.0060, 0.0045, 0.0036][d]), DIR_D); scA.append(s)
    PX_LOG.append(f'Fig 7 skin {d}: pentagon ring centre {pent_ring_px(B, DIR_D, s["E"]):.2f} px from the panel centre')
    cp, cc, r = cage_part(B, geodesic(h, h), SWAP, VIOLET, [0.0045, 0.0034, 0.0027][d], F5D); assert cc == fc and cage_fits(cp, s['E'], DIR_D)
    cagesA.append(scene(cp, DIR_D, s['E'])); PX_LOG.append(f'Fig 7 GP({h},{h}): pentagon centre {pent_face_px(cp, DIR_D, s["E"]):.2f} px')
    LOG.append(f'D skin {d}: {len(B["P"])} pieces ({nU} + {nW} window), {G.number_of_edges()} bonds, faces {fc} -> GP({h},{h}); pentagons ringed by full pieces; '
               f'GP({h},{h}) beside it: faces {cc}, pentagons on the same five-fold axes, corners at the mean piece-centre radius {r:.4f}')
    INFO['A'].append([d, len(B['P']), nU, nW, G.number_of_edges(), fc[6]])
write(os.path.join(OUT, 'skinsD.html'), scA + cagesA)

# ---------- Figure B ----------
scB = []; INFO['B'] = {}
TI = tetrahedra('I'); DIR_I = tuple(unit((0.0, 1.0, (1 + 5 ** .5) / 2)))   # exactly along a five-fold axis (an icosahedron corner): a pentagon dead centre
for d in (0, 1):
    B = build(TI, d); G = B['G']; fc = faces_count(G); h = d + 1
    assert G.number_of_nodes() == 20 * h * h and fc.get(5) == 12 and fc.get(6, 0) == 10 * h * h - 10 and set(fc) <= {5, 6}
    INFO['B'][f'I{d}'] = [len(B['P']), G.number_of_edges()]
    LOG.append(f'I skin {d}: {len(B["P"])} pieces, {G.number_of_edges()} bonds, faces {fc} -> GP({h},0)')
# (the icosahedron build is checked above but no longer drawn: DICTO 3 Dec, row 1 = the geodesic (2,0) set, like rows 2-4)
# chiral sets (2,1), (3,1), (3,2) (DICTO 3 Dec: "yes go ahead with 4 rows"): each row one neutral colour. Checks as chiral_sets.py: the
# hull has 10T + 2 corners, 20T triangles, 12 of degree 5, the rest 6; shapes up to rotation, each tested for a mirror plane and, if
# handed, whether its mirror image occurs in the set (chiral_sets.handedness); body: 3 bonds at every piece, bonds = 3n/2, 12 pentagons
# and 10T - 10 hexagons; automorphisms counted on the plane embedding, keeping and reversing orientation (flag method, controls below).
DIR_C = DIR_I
def flag_automorphisms(G):
    """automorphisms of a 3-connected plane graph, counted on its (unique) embedding: each is fixed by where it sends one dart and
    whether it keeps or reverses the rotation; try every target dart, both senses, and keep the maps that are automorphisms.
    Returns (orientation-keeping, orientation-reversing)."""
    ok, emb = nx.check_planarity(G); assert ok
    rot = {v: list(emb.neighbors_cw_order(v)) for v in G}
    def nxt(v, w, sense):                                             # the neighbour after w round v (cw or ccw)
        L = rot[v]; return L[(L.index(w) + sense) % len(L)]
    u0 = next(iter(G)); v0 = rot[u0][0]; res = [0, 0]
    for x in G:
        for y in rot[x]:
            for sense, idx in ((1, 0), (-1, 1)):
                m = {u0: x}; stack = [(u0, v0, x, y)]; good = True; seen_d = set()
                while stack and good:
                    a_, b_, c_, d_ = stack.pop()
                    if (a_, b_) in seen_d: continue
                    seen_d.add((a_, b_))
                    if m.get(b_, d_) != d_ or (b_ not in m and d_ in m.values()): good = False; break
                    m[b_] = d_
                    if len(rot[a_]) != len(rot[c_]): good = False; break
                    w, z = b_, d_
                    for _ in range(len(rot[a_])):
                        stack.append((a_, w, c_, z)); stack.append((w, a_, z, c_))
                        w, z = nxt(a_, w, 1), nxt(c_, z, sense)
                if good and len(m) == G.number_of_nodes() and all(G.has_edge(m[p], m[q]) for p, q in G.edges()): res[idx] += 1
    return tuple(res)

AUT_CTRL = (flag_automorphisms(nx.hypercube_graph(3)), flag_automorphisms(nx.dodecahedral_graph()))
assert AUT_CTRL == ((24, 24), (60, 60)), AUT_CTRL                       # controls: cube graph 24 + 24, dodecahedron 60 + 60
LOG.append(f'automorphism controls (flag method): cube graph {AUT_CTRL[0][0]} keeping + {AUT_CTRL[0][1]} reversing, dodecahedron graph {AUT_CTRL[1][0]} + {AUT_CTRL[1][1]}')
def chiral_row(h, k, col, nshapes, hand, expect=(60, 0)):
    """hand = (shapes with a mirror plane, handed shapes) expected; no handed shape may have its mirror image in the set"""
    Tn = h * h + h * k + k * k; Pg = geodesic(h, k); Tg, Hh, deg = tets_from_hull(Pg)
    tri_ok = len(Pg) == 10 * Tn + 2 and len(Tg) == 20 * Tn and sorted(collections.Counter(deg.values()).items()) == [(5, 12), (6, 10 * Tn - 10)]
    hd = handedness(Tg); rot, mir = shape_classes(Tg); ncls = [q['count'] for q in hd]
    nm = sum(q['mirror_plane'] for q in hd); nh = len(hd) - nm; occ = sum(q['mirror_image_in_set'] for q in hd)
    B = build(Tg, 0); G = B['G']; fc = faces_count(G); n = G.number_of_nodes(); nb = G.number_of_edges()
    aut, aut_rev = flag_automorphisms(G)
    ok_ = (tri_ok and len(hd) == rot == nshapes and (nm, nh) == hand and occ == 0 and set(dict(G.degree()).values()) == {3}
           and n == 20 * Tn and 2 * nb == 3 * n and fc == {5: 12, 6: 10 * Tn - 10} and (aut, aut_rev) == expect)
    LOG.append(f'GP({h},{k}) set: hull has 10T + 2 corners, 20T triangles, 12 of degree 5, the rest 6: {tri_ok}; {n} heptahedra, {rot} shapes up to rotation: '
               + ', '.join(f"{q['count']} {q['triangle']} ({'mirror plane' if q['mirror_plane'] else 'handed'})" for q in hd)
               + f'; {nm} with a mirror plane, {nh} handed, mirror images of handed shapes in the set: {occ}; body {nb} bonds (3n/2 = {3 * n // 2}), degree 3, '
               f'faces {fc}; automorphisms {aut} keeping and {aut_rev} reversing orientation: {"ok" if ok_ else "FAIL"}')
    assert ok_
    s0 = scene(skin_scene(B, col, DIR_C, None, 0.0042 if n < 200 else 0.0036, 0), DIR_C); scB.append(s0)
    s = scene(skin_scene(B, col, DIR_C, SHRINK, 0.0040 if n < 200 else 0.0034, 0.0050 if n < 200 else 0.0042), DIR_C); scB.append(s)
    PX_LOG.append(f'({h},{k}) set panel: pentagon ring centre {pent_ring_px(B, DIR_C, s0["E"]):.2f} px; network panel {pent_ring_px(B, DIR_C, s["E"]):.2f} px')
    cp, cc, r = cage_part(B, Pg, np.eye(3), col, 0.0040 if n < 200 else 0.0034, F5I); assert cc == fc and cage_fits(cp, s['E'], DIR_C)
    scB.append(scene(cp, DIR_C, s['E'])); PX_LOG.append(f'({h},{k}) cage panel: pentagon centre {pent_face_px(cp, DIR_C, s["E"]):.2f} px')
    LOG.append(f'   GP({h},{k}) beside it (polar of the same triangulation): faces {cc}, mean radius {r:.4f}')
    return [n, nb, ncls, fc[6], aut, [nm, nh, occ]]
INFO['B']['C20'] = chiral_row(2, 0, ROSEG, 2, (2, 0), expect=(60, 60))
INFO['B']['C'] = chiral_row(2, 1, SLATE, 3, (2, 1))
INFO['B']['C31'] = chiral_row(3, 1, TAUPE, 5, (3, 2))
INFO['B']['C32'] = chiral_row(3, 2, SAGE, 7, (3, 4))
write(os.path.join(OUT, 'every.html'), scB)
scS = []
# octahedron build (DICTO 3 Dec): 8 half-cubes. Checks: hull corners = the 24 vertices of the truncated octahedron, volumes add to its
# volume; bond network (model, d = 0) = every pentagon contact of the real pieces (all pairs clipped), isomorphic to the cube graph.
TO = np.array(sorted(set(q for p in itertools.permutations((0, 1, 2)) for s_ in itertools.product((-1, 1), repeat=3) for q in [tuple(a * b for a, b in zip(p, s_))])), float)
Ht = ConvexHull(TO); DIR_K = (0.0, math.sin(math.radians(6)), math.cos(math.radians(6)))   # left panel of Figure 10: down the 4-fold axis z, tilted 6 deg about the horizontal axis
Vo = [tuple(3.0 * (i == j) * sg for j in range(3)) for i in range(3) for sg in (1, -1)]
To = [(a, b, c) for a in Vo[0:2] for b in Vo[2:4] for c in Vo[4:6]]
Bo = build(To, 0); Go = Bo['G']
Vp = [np.unique(np.round(np.vstack([np.array(f[2]) for f in F]), 9), axis=0) for F in Bo['P'].values()]
allv = np.unique(np.round(np.vstack(Vp), 9), axis=0); Ho = ConvexHull(allv)
hullv = {key(allv[i]) for i in Ho.vertices}; tov = {key(v) for v in TO}
vols = sum(ConvexHull(v).volume for v in Vp)
assert len(Vp) == 8 and all(len(F) == 7 for F in Bo['P'].values()) and hullv == tov and abs(vols - Ht.volume) < 1e-9 and abs(Ho.volume - Ht.volume) < 1e-9
pent_pairs, other = set(), collections.Counter()
for (p, q) in itertools.combinations(list(Bo['P']), 2):
    for (n1, o1, F1) in Bo['P'][p]:
        for (n2, o2, F2) in Bo['P'][q]:
            if np.linalg.norm(n1 + n2) > 1e-7 or abs(o1 + o2) > 1e-7: continue
            m, A = poly_contact(F1, F2, n1)
            if m is None: continue
            if (len(F1), len(F2)) == (5, 5): pent_pairs.add(frozenset((p, q)))
            else: other[tuple(sorted((len(F1), len(F2))))] += 1
cube_iso = nx.is_isomorphic(Go, nx.hypercube_graph(3))
assert Go.number_of_edges() == 12 and set(dict(Go.degree()).values()) == {3} and pent_pairs == {frozenset(e) for e in Go.edges()} and cube_iso
LOG.append(f'octahedron body: 8 half-cubes, hull corners = the 24 vertices of the truncated octahedron: {hullv == tov}; volumes {vols:.6f} = {Ht.volume:.6f}; '
           f'network: 12 bonds = every pentagon contact ({len(pent_pairs)}), other contacts {dict(other)}, isomorphic to the cube graph: {cube_iso}')
INFO['B']['O'] = [8, 12]
scS.append(scene(skin_scene(Bo, YELLOW, DIR_K, None, 0.0045, 0, pull=0.12), DIR_K))
# DICTO 3 Dec ("oblique view for the cube"): the middle and right panels share ONE slightly oblique camera, OB_DEG off the four-fold
# axis z (turned OB_AZ about z from the y side), so that the cube and the square ring read as solid; the left panel stays as it was.
OB_DEG, OB_AZ = float(os.environ.get('OB_DEG', 22)), float(os.environ.get('OB_AZ', 30))
DIR_OB = tuple(unit((math.sin(math.radians(OB_DEG)) * math.sin(math.radians(OB_AZ)), math.sin(math.radians(OB_DEG)) * math.cos(math.radians(OB_AZ)), math.cos(math.radians(OB_DEG)))))
assert abs(math.degrees(math.acos(unit(DIR_OB) @ np.array([0, 0, 1.0]))) - OB_DEG) < 1e-9
INFO['OB'] = [OB_DEG, OB_AZ]
scS.append(scene(skin_scene(Bo, YELLOW, DIR_OB, SHRINK, 0.0045, 0.0075), DIR_OB))
Vc = [p for p in itertools.product((-1, 1), repeat=3)]; Tc = []
for f in FACES0(Vc, 2.0):
    Fc_ = tuple(sum(Vc[t][q] for t in f) / 4 for q in range(3))
    for a, b in itertools.combinations(f, 2):
        if abs(math.dist(Vc[a], Vc[b]) - 2) < 1e-9: Tc.append((Fc_, Vc[a], Vc[b]))
Bc = build(Tc, 0); G = Bc['G']; fc = faces_count(G); assert len(Bc['P']) == 24 and fc == {4: 6, 6: 8}
LOG.append(f'cube body: 24 pieces, {G.number_of_edges()} bonds, faces {fc}')
scS.append(scene(skin_scene(Bc, GREEN, DIR_OB, SHRINK, 0.0045, 0.0075), DIR_OB))
LOG.append(f'Figure 10: left panel camera down the 4-fold axis z, tilted 6 deg (direction (0, sin 6, cos 6)), up y; middle and right panels one camera '
           f'{OB_DEG:g} deg off the 4-fold axis z (azimuth {OB_AZ:g} deg from y towards x; direction ({DIR_OB[0]:.4f}, {DIR_OB[1]:.4f}, {DIR_OB[2]:.4f})), up y; each panel framed by its own extent')
write(os.path.join(OUT, 'swap.html'), scS)
LOG.append('pentagon centred (camera exactly along a five-fold axis, up y; offsets of the pentagon centre from the 1600 px panel centre): ' + '; '.join(PX_LOG))
json.dump(INFO, open(os.path.join(OUT, 'info.json'), 'w'), indent=0)
open(os.path.join(H, 'goldberg_scenes.log'), 'w').write('\n'.join(LOG) + '\nFINAL ok\n'); print('\n'.join(LOG)); print('FINAL ok')
