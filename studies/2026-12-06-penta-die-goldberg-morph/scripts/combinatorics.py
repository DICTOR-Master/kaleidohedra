#!/usr/bin/env python3
"""Penta-die -> GP(2,1) / GP(1,2): the combinatorial claim, checked exactly on the map (6 Dec 2026). With Claude (Anthropic).

Usage (from the study folder): scripts/combinatorics.py ../2026-12-05-penta-die-heptahedra/data/penta_die_heptahedra.json
Coordinates are used only to read off the map (which planes meet at which corner, margins >= 1e-6 against a tolerance of
1e-9); everything claimed below is a statement about finite maps and is checked by exhaustive search.

1. The Penta-die (rebuilt from its defining normals and depths, compared with the earlier study's data): face kinds,
   corner degrees, edges; at each degree-4 corner, its four faces, the two opposite pairs, its stabiliser in Ih.
2. Splitting every degree-4 corner into two degree-3 corners joined by a new edge: the two opposite faces that share the
   new edge gain a side. All 2^30 choices are searched (with pruning) for those in which every irregular face gains exactly
   one side; the I-invariant ones are listed.
3. GP(2,1) built independently: the class-III geodesic {3,5+}_{2,1} from the Eisenstein lattice points inside each face of
   an icosahedron (T = 7: 3 points per face), projected to the sphere, convex hull, dual. Its hand is read by the
   Goldberg-Coxeter walk (2 steps straight, turn 60 degrees left seen from outside, 1 step: pentagon to pentagon).
4. Orientation-preserving map isomorphisms between the split dice and GP(2,1), GP(1,2) (the mirror map); automorphism
   counts (rotations / reflections) of each map; abstract graph isomorphism (networkx) for comparison.
5. The common degeneration: in the independent GP(2,1) (and its mirror), contract the 30 edges centred on the two-fold
   axes; the result is isomorphic, as an oriented map, to the Penta-die.
-> data/combinatorics.json
"""
import sys, json, itertools, numpy as np, networkx as nx
from scipy.spatial import HalfspaceIntersection, ConvexHull
sys.path.insert(0, 'scripts')
from common import *

ok = True
def check(cond, msg):
    global ok
    ok &= bool(cond); print(('  ok   ' if cond else '  FAIL ') + msg)

# ---------------- 1. the Penta-die ----------------
N = normals(THETA_DIE, 0.0); H = np.r_[np.ones(12), DEP * np.ones(60)]
hs = HalfspaceIntersection(np.hstack([N, -H[:, None]]), np.zeros(3))
V = []
for p in hs.intersections:
    if not any(np.linalg.norm(p - q) < 1e-9 for q in V): V.append(p)
V = np.array(V)
gap = H[None, :] - V @ N.T                                   # >= 0; zero on the corner's faces
tight = [frozenset(np.where(np.abs(g) < 1e-9)[0].tolist()) for g in gap]
margin = min(g[np.abs(g) >= 1e-9].min() for g in gap)
check(margin > 1e-6, f'die corners: every non-incident plane clears by >= {margin:.3e} (tolerance 1e-9)')
F = []
for i in range(72):
    on = [v for v in range(len(V)) if i in tight[v]]
    c = V[on].mean(0); e1 = un(V[on[0]] - c); e2 = np.cross(N[i], e1)
    F.append([on[j] for j in np.argsort([np.arctan2((V[v] - c) @ e2, (V[v] - c) @ e1) for v in on])])
deg = np.array([len(t) for t in tight])
E_die = {frozenset((f[k], f[(k + 1) % len(f)])) for f in F for k in range(len(f))}
print(f'Penta-die: {len(F)} faces, sizes {sorted(set(map(len, F)))}; {len(V)} corners, degrees {dict(zip(*np.unique(deg, return_counts=True)))}; {len(E_die)} edges')
check(len(F) == 72 and all(len(f) == 5 for f in F) and len(V) == 110 and sorted(np.bincount(deg)[3:5]) == [30, 80] and len(E_die) == 180,
      'Penta-die: 72 pentagons, 110 corners (80 of degree 3, 30 of degree 4), 180 edges')
old = json.load(open(sys.argv[1]))['die']; Vo = np.array(old['vertices'])
match = all(np.min(np.linalg.norm(Vo - v, axis=1)) < 1e-12 for v in V) and len(Vo) == len(V)
check(match, "same 110 corners as the earlier study's data (to 1e-12)")
reg_edges = [np.linalg.norm(V[F[i][k]] - V[F[i][(k + 1) % 5]]) for i in range(12) for k in range(5)]
check(max(reg_edges) - min(reg_edges) < 1e-12, f'the 12 faces on the five-fold axes are regular pentagons (edge {reg_edges[0]:.12f})')
# face permutations of Ih (the die's normals)
def perm_of(g, NN):
    P = []
    for n in NN:
        j = np.where(np.abs(NN - g @ n).max(1) < 1e-9)[0]; assert len(j) == 1; P.append(int(j[0]))
    return P
PI = [perm_of(g, N) for g in IH]
check(all(sorted(p) == list(range(72)) for p in PI), 'all 120 elements of Ih permute the 72 faces (die symmetry Ih)')
D4 = [v for v in range(len(V)) if deg[v] == 4]
check(all(f >= 12 for v in D4 for f in tight[v]), 'no degree-4 corner lies on a regular (five-fold) face; all four faces at each are irregular')
on_axis = all(any(abs(abs(un(V[v]) @ a) - 1) < 1e-12 for a in TWOFOLD) for v in D4)
check(on_axis and len({int(np.argmax(np.abs([un(V[v]) @ a for a in TWOFOLD]))) for v in D4}) == 15,
      'the 30 degree-4 corners lie on the 15 two-fold axes, two per axis')
def nbrs(v): return [x for x in range(len(V)) if frozenset((v, x)) in E_die]
corner_info = []
for v in D4:
    pairs_adj = [tight[v] & tight[x] for x in nbrs(v)]
    assert len(pairs_adj) == 4 and all(len(p) == 2 for p in pairs_adj)
    fs = sorted(tight[v]); opp = [frozenset(p) for p in itertools.combinations(fs, 2) if frozenset(p) not in pairs_adj]
    stab = [k for k, g in enumerate(IH) if np.linalg.norm(g @ V[v] - V[v]) < 1e-9]
    orb = {frozenset(PI[k][f] for k in stab) for f in fs}
    corner_info.append(dict(corner=v, faces=fs, opposite_pairs=[sorted(p) for p in opp], stabiliser_order=len(stab),
                            stabiliser_rotations=sum(np.linalg.det(IH[k]) > 0 for k in stab), face_orbits_under_stabiliser=len(orb)))
check(all(len(c['opposite_pairs']) == 2 for c in corner_info), 'at each degree-4 corner the four faces form a 4-cycle of edge-sharing faces with two opposite pairs')
check(all(c['stabiliser_order'] == 4 and c['stabiliser_rotations'] == 2 and c['face_orbits_under_stabiliser'] == 1 for c in corner_info),
      'each degree-4 corner: stabiliser of order 4 in Ih (the half-turn and two mirrors), acting transitively on its four faces '
      '(so four planes through one point is forced by symmetry, not a coincidence of the depth)')
# which symmetry swaps the two opposite pairs at a corner?
c0 = corner_info[0]; v0 = c0['corner']; pA, pB = map(frozenset, c0['opposite_pairs'])
print('  corner', v0, 'faces', c0['faces'], 'opposite pairs', c0['opposite_pairs'])
stab0 = [k for k in range(120) if np.linalg.norm(IH[k] @ V[v0] - V[v0]) < 1e-9]
roles = []
for k in stab0:
    g = IH[k]; kind = 'identity' if np.abs(g - np.eye(3)).max() < 1e-9 else ('half-turn' if np.linalg.det(g) > 0 else 'mirror')
    roles.append((kind, frozenset(PI[k][f] for f in pA) == pA))
print('  stabiliser of that corner (element, keeps each opposite pair):', roles)
check(sorted(roles) == sorted([('identity', True), ('half-turn', True), ('mirror', False), ('mirror', False)]),
      'the half-turn keeps each opposite pair; both mirrors through the corner swap the two pairs')

# ---------------- 2. splits ----------------
def split(choice):
    """choice: corner -> the opposite pair that gains (shares the new edge). Returns (faces, vertex triples)."""
    trip = {v: tight[v] for v in range(len(V)) if deg[v] == 3}
    new = {}; nid = len(V)
    for v in D4:
        gain = choice[v]; other = sorted(tight[v] - gain)
        a, b = nid, nid + 1; nid += 2
        trip[a] = gain | {other[0]}; trip[b] = gain | {other[1]}; new[v] = (a, b)
    FF = []
    for i, f in enumerate(F):
        g = []
        for k, v in enumerate(f):
            if deg[v] == 3: g.append(v); continue
            p, s = f[k - 1], f[(k + 1) % 5]; a, b = new[v]
            att = lambda x, y: len(tight[x] & trip[y]) == 2        # old corner x is joined to new corner y
            if i in choice[v]:
                g += [a, b] if att(p, a) else [b, a]
                assert att(p, g[-2]) and att(s, g[-1])
            else:
                y = a if i in trip[a] else b; assert att(p, y) and att(s, y); g.append(y)
        FF.append(g)
    return FF, trip, new
pairs = {c['corner']: [frozenset(p) for p in c['opposite_pairs']] for c in corner_info}
# exhaustive search: every irregular face gains exactly one side
faces_at = {i: [v for v in D4 if i in tight[v]] for i in range(12, 72)}
check(all(len(faces_at[i]) == 2 for i in range(12, 72)), 'each irregular face meets exactly two degree-4 corners')
sols = []
def search(k, choice, gains):
    if k == len(D4):
        if all(gains[i] == 1 for i in range(12, 72)): sols.append(dict(choice))
        return
    v = D4[k]
    for p in pairs[v]:
        if all(gains[i] == 0 for i in p):
            for i in p: gains[i] += 1
            choice[v] = p; search(k + 1, choice, gains)
            for i in p: gains[i] -= 1
    choice.pop(v, None)
search(0, {}, {i: 0 for i in range(72)})
print(f'  choices (of 2^30) in which every irregular face gains exactly one side: {len(sols)}')
inv = []
for s in sols:
    if all(all(frozenset(PI[k][f] for f in s[v]) == s[int(np.where(np.linalg.norm(V - IH[k] @ V[v], axis=1) < 1e-9)[0][0])]
               for v in D4) for k in range(120) if np.linalg.det(IH[k]) > 0): inv.append(s)
check(len(sols) == 2 and len(inv) == 2, 'exactly two such choices, and both are invariant under the rotation group I')
s_refl = [k for k in range(120) if np.linalg.det(IH[k]) < 0][0]
img = {int(np.where(np.linalg.norm(V - IH[s_refl] @ V[v], axis=1) < 1e-9)[0][0]): frozenset(PI[s_refl][f] for f in sols[0][v]) for v in D4}
check(img == sols[1], 'a reflection of Ih carries one choice to the other')
maps = []
for s in sols:
    FF, trip, new = split(s)
    sizes = [len(f) for f in FF]; nv = len({v for f in FF for v in f}); ne = len({frozenset((f[k], f[(k + 1) % len(f)])) for f in FF for k in range(len(f))})
    degs = np.bincount([v for f in FF for v in f])
    check(sizes[:12] == [5] * 12 and sizes[12:] == [6] * 60 and nv == 140 and ne == 210 and set(degs[degs > 0]) == {3},
          f'split: faces 12 pentagons (the regular ones) + 60 hexagons, {nv} corners all of degree 3, {ne} edges')
    maps.append((FF, trip, new))

# ---------------- 3. GP(2,1) independently ----------------
ih = ConvexHull(PENT); IT = []
for sim in ih.simplices:
    a, b, c = PENT[sim]
    IT.append(list(sim) if np.cross(b - a, c - a) @ (a + b + c) > 0 else [sim[0], sim[2], sim[1]])
w = np.exp(1j * np.pi / 3); m_, n_ = 2, 1; z = m_ + n_ * w; T = (z * z.conjugate()).real
corners = np.array([[0, 0], [z.real, z.imag], [(z * w).real, (z * w).imag]])
pts = [p for p in PENT]
for t in IT:
    M = np.array([[corners[1, 0] - corners[0, 0], corners[2, 0] - corners[0, 0]], [corners[1, 1] - corners[0, 1], corners[2, 1] - corners[0, 1]]])
    cnt = 0
    for a, b in itertools.product(range(-1, 5), repeat=2):
        q = a + b * w; l12 = np.linalg.solve(M, [q.real, q.imag]); lam = np.r_[1 - l12.sum(), l12]
        if lam.min() > 1e-9:
            pts.append(un(lam @ PENT[t])); cnt += 1
    assert cnt == 3
pts = np.array(pts)
check(abs(T - 7) < 1e-12 and len(pts) == 72, 'T = 7: 12 + 20 x 3 = 72 lattice points')
gh = ConvexHull(pts); TRI = []
for sim in gh.simplices:
    a, b, c = pts[sim]
    TRI.append(list(sim) if np.cross(b - a, c - a) @ (a + b + c) > 0 else [sim[0], sim[2], sim[1]])
gdeg = np.bincount(np.array(TRI).ravel())
check(len(TRI) == 140 and sorted(np.bincount(gdeg)[5:7]) == [12, 60] and all(gdeg[:12] == 5),
      'geodesic {3,5+}_{2,1}: 72 vertices (12 of degree 5 at the icosahedron corners, 60 of degree 6), 140 triangles')
nx_t = darts(TRI)
GPF = []
for x in range(72):
    s0 = next(s for (v, s) in nx_t if v == x); ring = [s0]
    while True:
        s = nx_t[(x, ring[-1])]
        if s == s0: break
        ring.append(s)
    tri_of = {frozenset(t): j for j, t in enumerate(TRI)}
    GPF.append([tri_of[frozenset((x, ring[k], ring[(k + 1) % len(ring)]))] for k in range(len(ring))])
gp_hand = gp_path_hand(GPF, 2, 1)
print(f'  independent Goldberg polyhedron: walks (2 straight, turn, 1) ending on a pentagon: left turn {gp_hand[0]}/60, right turn {gp_hand[1]}/60')
check(gp_hand == (60, 0), 'the lattice construction gives GP(2,1) in the convention 2 straight, 60 degrees LEFT seen from outside, 1')
GP21, GP12 = GPF, mirror(GPF)
check(gp_path_hand(GP12, 2, 1) == (0, 60) and gp_path_hand(GP12, 1, 2) == (60, 0), 'its mirror image is GP(1,2) in the same convention')
for nm, FF in (('GP(2,1)', GP21), ('Penta-die', F)):
    rot = len(map_isos(FF, FF)); ref = len(map_isos(FF, mirror(FF)))
    print(f'  {nm}: orientation-preserving automorphisms {rot}, orientation-reversing {ref}')
    check((rot, ref) == ((60, 0) if nm == 'GP(2,1)' else (60, 60)), f'{nm} map symmetry: ' + ('I (60 rotations, chiral)' if nm == 'GP(2,1)' else 'Ih (60 + 60)'))

# ---------------- 4. the splits are the two hands ----------------
hands = []
for j, (FF, trip, new) in enumerate(maps):
    to21 = len(map_isos(FF, GP21, first_only=True)) > 0; to12 = len(map_isos(FF, GP12, first_only=True)) > 0
    walk = gp_path_hand(FF, 2, 1)
    hand = 'GP(2,1)' if to21 and not to12 else ('GP(1,2)' if to12 and not to21 else '?')
    print(f'  split {j}: oriented iso to GP(2,1) {to21}, to GP(1,2) {to12}; Goldberg-Coxeter walk left/right {walk} -> {hand}')
    check(hand != '?' and walk == ((60, 0) if hand == 'GP(2,1)' else (0, 60)), f'split {j} is {hand} (two independent tests agree)')
    hands.append(hand)
check(sorted(hands) == ['GP(1,2)', 'GP(2,1)'], 'the two choices give the two hands')
G = lambda FF: nx.Graph([(f[k], f[(k + 1) % len(f)]) for f in FF for k in range(len(f))])
check(nx.is_isomorphic(G(maps[0][0]), G(GP21)) and nx.is_isomorphic(G(maps[1][0]), G(GP21)),
      'as abstract graphs (no orientation) both splits are isomorphic to the C140 (I) cage graph of GP(2,1), as they must be')

# ---------------- 5. common degeneration ----------------
gedges = {frozenset((t[k], t[(k + 1) % 3])) for t in TRI for k in range(3)}
axial = [e for e in gedges if any(abs(abs(un(pts[list(e)].sum(0)) @ a) - 1) < 1e-9 for a in TWOFOLD)]
check(len(axial) == 30 and all(min(e) >= 12 for e in axial), '30 geodesic edges are centred on two-fold axes, all between degree-6 vertices')
across = {}
for j, t in enumerate(TRI):
    for k in range(3): across[(t[k], t[(k + 1) % 3])] = j
def contract(FF, edges):
    rep = {}
    for x, y in edges:
        a, b = across[(x, y)], across[(y, x)]; rep[b] = a          # the GP edge dual to geodesic edge xy joins triangles a, b
    out = []
    for f in FF:
        g = [rep.get(v, v) for v in f]
        h = [g[k] for k in range(len(g)) if g[k] != g[k - 1]]
        out.append(h)
    return out
for nm, FF in (('GP(2,1)', GP21), ('GP(1,2)', GP12)):
    edges = [tuple(e) for e in axial]
    C = contract(FF, edges)
    lose = [len(FF[i]) - len(C[i]) for i in range(72)]
    iso = len(map_isos(C, F, first_only=True)) > 0
    check(all(l == 0 for l in lose[:12]) and all(l == 1 for l in lose[12:]) and iso,
          f'{nm}: contracting the 30 two-fold edges takes one side from each hexagon and gives a map isomorphic (with orientation) to the Penta-die')

res = dict(note='Penta-die -> Goldberg GP(2,1)/GP(1,2): combinatorial checks (exact on the maps); hand convention: GP(m,n) = m steps straight, '
                '60 degrees left seen from outside, n steps, pentagon to pentagon',
           penta_die=dict(faces=72, corners=110, degree3=80, degree4=30, edges=180, symmetry='Ih'),
           degree4_corners=[dict(c, faces=[int(x) for x in c['faces']], stabiliser_rotations=int(c['stabiliser_rotations'])) for c in corner_info],
           split_choices_with_every_irregular_face_gaining_once=len(sols), I_invariant=len(inv),
           splits=[dict(hand=h, gaining_pair={str(v): sorted(int(x) for x in s[v]) for v in D4}) for h, s in zip(hands, sols)],
           goldberg=dict(corners=140, edges=210, pentagons=12, hexagons=60, map_symmetry='I, chiral'))
json.dump(res, open('data/combinatorics.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
