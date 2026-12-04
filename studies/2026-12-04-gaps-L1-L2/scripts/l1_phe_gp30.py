# Lead L1 (study 2026-12-04-crosscheck-week): does DICTO's PHE (#39, two UP steps above the OG) have the graph of the Goldberg
# polyhedron GP(3,0) (C180), the network of the icosahedron build's skin 2 in #126 Theorem 8? With Claude (Anthropic).
# Which graph is the cage: the PHE has 180 corners, 270 edges and 92 faces (12 pentagons, 80 hexagons), so its CORNER-EDGE graph
# is the candidate cage (atoms at corners, bonds along edges); its face-adjacency (dual) graph has 92 nodes, the geodesic
# triangulation, and is not the cage. Exact: PHE corners in Q(sqrt5) (exact_cycle.step, twice from the exact OG); two corners are
# joined iff they share two exact faces (for a convex polytope this is the edge relation). GP(h,0) is built independently and
# purely combinatorially: the icosahedron's 20 triangles cut into h^2 triangles each (integer barycentric labels), GP(h,0) = the
# triangle-adjacency graph. Isomorphism by networkx VF2++ (exact on integer-labelled graphs), and planar face counts.
# Controls: positive GP(1,0) ~ dodecahedron ~ I skin 0; GP(2,0) ~ I skin 1; GP(1,1) = truncated icosahedron (exact coordinates)
# ~ D skin 0; negative: the PHE graph with one degree-keeping edge switch is not GP(3,0); the PHE's dual graph is not GP(3,0).
import itertools, json, os, sys, time
from collections import Counter
import networkx as nx
from common import HERE, GOLD, Q5, Fr, PHI, dot, step, sub, norm2, og, hull_faces, icosahedron

def say(*a): print(*a, flush=True)
out = {'lead': 'L1', 'question': "Is the PHE's corner-edge graph isomorphic to GP(3,0), the icosahedron build's skin-2 network (#126 Thm 8)?"}
ok = True

def gp_h0(h):
    """GP(h,0) as the dual (triangle-adjacency) graph of the frequency-h subdivision of the icosahedron; exact, integer labels."""
    V, E, F = icosahedron()
    def pt(f, w):  # canonical label of the point with barycentric weights w (sum h) on face f: drop zero weights
        return tuple(sorted((f[i], w[i]) for i in range(3) if w[i]))
    tris = set()
    for f in F:
        for i in range(h + 1):
            for j in range(h + 1 - i):
                k = h - i - j
                if k >= 1:  # upward triangle
                    tris.add(frozenset([pt(f, (i, j, k)), pt(f, (i + 1, j, k - 1)), pt(f, (i, j + 1, k - 1))]))
                if k >= 2:  # downward triangle
                    tris.add(frozenset([pt(f, (i + 1, j, k - 1)), pt(f, (i, j + 1, k - 1)), pt(f, (i + 1, j + 1, k - 2))]))
    tris = sorted(tris, key=sorted)
    edge_tris = {}
    for t, tr in enumerate(tris):
        for e in itertools.combinations(sorted(tr), 2): edge_tris.setdefault(e, []).append(t)
    assert all(len(v) == 2 for v in edge_tris.values())
    G = nx.Graph(); G.add_nodes_from(range(len(tris))); G.add_edges_from(tuple(v) for v in edge_tris.values())
    verts = Counter(p for tr in tris for p in tr)
    return G, len(verts), Counter(verts.values())

def faces_of(G):
    okp, emb = nx.check_planarity(G)
    if not okp: return None
    seen, sizes = set(), []
    for u, v in emb.edges():
        if (u, v) in seen: continue
        sizes.append(len(emb.traverse_face(u, v, mark_half_edges=seen)))
    return dict(sorted(Counter(sizes).items()))

def iso(A, B): return nx.vf2pp_is_isomorphic(A, B)

def n_aut(G, cap=241):
    c = 0
    for _ in nx.algorithms.isomorphism.vf2pp_all_isomorphisms(G, G):
        c += 1
        if c >= cap: break
    return c

# --- #126's skins, by #126's own script (skin_cages.py, everything before its checks) ---
ns = {}; exec(open(os.path.join(GOLD, 'skin_cages.py')).read().split('\nok = True')[0], ns)
skin = lambda name, d: ns['skin_graph'](name, d)[0]

# --- the PHE, exact ---
t0 = time.time()
ID, X, apex = og(); OG = ID + X + apex
KRE, nfK, neK = step(OG); PHE, nfP, neP = step(KRE)
say('PROGRESS 0.3 OG, KRE, PHE built exactly:', len(OG), len(KRE), len(PHE), 'corners; PHE faces', nfP, 'edges', neP)
F = hull_faces(PHE)
inc = {j: {i for i, f in enumerate(F) if j in f} for j in range(len(PHE))}
GP = nx.Graph(); GP.add_nodes_from(range(len(PHE)))
GP.add_edges_from((a, b) for a, b in itertools.combinations(range(len(PHE)), 2) if len(inc[a] & inc[b]) >= 2)
fsz = dict(sorted(Counter(len(f) for f in F).items()))
deg = sorted(set(dict(GP.degree()).values()))
say('PHE exact: corners', GP.number_of_nodes(), 'edges', GP.number_of_edges(), 'faces', len(F), fsz, 'degrees', deg,
    'Euler', GP.number_of_nodes() - GP.number_of_edges() + len(F))
phe_ok = (GP.number_of_nodes(), GP.number_of_edges(), len(F), fsz, deg) == (180, 270, 92, {5: 12, 6: 80}, [3])
ok &= phe_ok
# planar faces of the abstract graph agree with the exact geometric faces
pf = faces_of(GP); say('PHE graph planar faces:', pf); ok &= pf == {5: 12, 6: 80}

# --- GP(3,0) built independently ---
G30, nv, vdeg = gp_h0(3)
say('GP(3,0) from the subdivided icosahedron: atoms', G30.number_of_nodes(), 'bonds', G30.number_of_edges(),
    'faces (triangulation vertices by degree)', dict(vdeg), 'planar faces', faces_of(G30))
ok &= (G30.number_of_nodes(), G30.number_of_edges(), dict(vdeg)) == (180, 270, {5: 12, 6: 80})

res = {}
res['PHE ~ GP(3,0)'] = iso(GP, G30)
S2 = skin('I', 2)
res['I skin 2 (#126) ~ GP(3,0)'] = iso(S2, G30)
res['PHE ~ I skin 2 (#126)'] = iso(GP, S2)
a = n_aut(GP); res['PHE graph automorphisms = 120'] = a == 120
say('PHE graph automorphisms:', a)
for k, v in res.items(): say('MAIN', k, v)
ok &= all(res.values())

# --- positive controls ---
pos = {}
G10, _, _ = gp_h0(1); G20, _, _ = gp_h0(2)
pos['GP(1,0) ~ I skin 0 (dodecahedron)'] = iso(G10, skin('I', 0))
pos['GP(1,0) ~ dodecahedron from coordinates'] = iso(G10, ns['cage_from_coords']('I'))
pos['GP(2,0) ~ I skin 1'] = iso(G20, skin('I', 1))
# GP(1,1): truncated icosahedron, exact: corners (2u+v)/3 on the icosahedron's directed edges, edges at squared length 4/9
V, E, Fi = icosahedron()
TI = list({tuple((2 * V[i][k] + V[j][k]) / 3 for k in range(3)) for a_, b_ in E for i, j in ((a_, b_), (b_, a_))})
GT = nx.Graph(); GT.add_nodes_from(range(len(TI)))
GT.add_edges_from((i, j) for i, j in itertools.combinations(range(len(TI)), 2) if norm2(sub(TI[i], TI[j])) == Q5(Fr(4, 9)))
pos['GP(1,1) (truncated icosahedron, exact) ~ D skin 0'] = len(TI) == 60 and GT.number_of_edges() == 90 and iso(GT, skin('D', 0))
for k, v in pos.items(): say('POSITIVE', k, v)
ok &= all(pos.values())

# --- negative controls ---
neg = {}
Gs = GP.copy()
u, v = next(iter(Gs.edges()))
x, y = next((x, y) for x, y in Gs.edges() if len({u, v, x, y}) == 4 and not Gs.has_edge(u, x) and not Gs.has_edge(v, y))
Gs.remove_edges_from([(u, v), (x, y)]); Gs.add_edges_from([(u, x), (v, y)])
neg['PHE with one edge switch (degrees kept) ~ GP(3,0)'] = iso(Gs, G30)
D = nx.Graph(); D.add_nodes_from(range(len(F)))
D.add_edges_from((i, j) for i, j in itertools.combinations(range(len(F)), 2) if len(F[i] & F[j]) >= 2)
neg["PHE's dual (face-adjacency, 92 nodes) ~ GP(3,0)"] = iso(D, G30)
neg['GP(2,0) ~ GP(3,0)'] = iso(G20, G30)
for k, v in neg.items(): say('NEGATIVE (must be False)', k, v)
ok &= not any(neg.values())

out.update({'PHE': {'corners': 180, 'edges': GP.number_of_edges(), 'faces': fsz, 'degrees': deg, 'automorphisms': a},
            'which_graph': "corner-edge graph of the PHE (cubic, 180 atoms, 270 bonds); its dual is the 92-node triangulation",
            'main': res, 'positive_controls': pos, 'negative_controls': neg,
            'PHE_edges': sorted(map(sorted, GP.edges())), 'PHE_corners_exact': [[repr(c) for c in p] for p in PHE],
            'seconds': round(time.time() - t0, 1)})
json.dump(out, open(os.path.join(HERE, '..', 'data', 'l1_phe_gp30.json'), 'w'), indent=1)
say('VERDICT L1:', 'the PHE corner-edge graph IS GP(3,0) = I skin 2' if res['PHE ~ GP(3,0)'] else 'NOT isomorphic')
print('FINAL ok' if ok else 'FINAL FAIL')
