# DICTO 3 Dec: "check the GP(d,d) correspondence" (skins of the dodecahedron build vs the carbon cages C60, C240, ...).
# With Claude (Anthropic). Information first; every claim checked here.
# Model (paper #126, Theorem 7): in each cone (tetrahedron O, X1, X2, X3 of the solid) points are O + sum s_i a_i, a_i = (2/3)(X_i - O).
# A piece is the half {sum t <= 3/2} of the unit cell at n (t = s - n), its window the other half. Finished skin d:
# pieces U(n), sum n = d, and windows W(m), sum m = d - 1 (n, m >= 0): (d+1)^2 per cone.
# Contacts of positive area (affine maps keep them, so the unit-cube picture is exact):
#  inside a cone: the PENTAGON faces of U(n) and W(n - e_k) on s_k = n_k overlap in the hexagon 1/2 <= t_i + t_j <= 3/2 (6/7 of each);
#  across the wall s_k = 0 shared with the neighbouring cone (same two outer corners, so the same lattice on the wall):
#    U(n), n_k = 0, and the neighbour's U with the same wall coordinates overlap in whole PENTAGONS;
#    W(m), m_k = 0, meets the neighbour's W along a small TRIANGLE (t_i + t_j >= 3/2).
#  Two U's (or two W's) of one cone, or of different cells on a wall, meet at most along an edge (no area).
# Bonds = pentagon contacts. Check: the bond network of skin d has the graph of a carbon cage: 3 bonds at every piece, planar,
# 12 pentagons, the rest hexagons, full icosahedral symmetry (120 automorphisms), (d+1)^2 x body pieces; for d = 0 isomorphic to the
# graphs of C60 / C20 built independently from coordinates; for larger d it then has the graph of GP(d+1, d+1) (D) / GP(d+1, 0) (I),
# the only icosahedral fullerenes of those sizes (T = h^2 + hk + k^2 has only that solution for these T).
import itertools, math, sys
import networkx as nx
from networkx.algorithms.isomorphism import GraphMatcher
PHI = (1 + 5 ** 0.5) / 2
def key(p): return tuple(round(c, 6) + 0.0 for c in p)
def cyc(v): x, y, z = v; return [(x, y, z), (y, z, x), (z, x, y)]
def dodeca():
    V = [p for p in itertools.product((-1, 1), repeat=3)]
    for a in (-1, 1):
        for b in (-1, 1): V += cyc((0, a / PHI, b * PHI))
    return V
def icosa():
    V = []
    for a in (-1, 1):
        for b in (-1, 1): V += cyc((0, a, b * PHI))
    return V
def faces(V, edge):
    # faces = maximal sets of vertices on a supporting plane; found from triples of mutually close vertices, then extended
    F = set()
    for i, j, k in itertools.combinations(range(len(V)), 3):
        P = [V[i], V[j], V[k]]
        n = [ (P[1][1]-P[0][1])*(P[2][2]-P[0][2]) - (P[1][2]-P[0][2])*(P[2][1]-P[0][1]),
              (P[1][2]-P[0][2])*(P[2][0]-P[0][0]) - (P[1][0]-P[0][0])*(P[2][2]-P[0][2]),
              (P[1][0]-P[0][0])*(P[2][1]-P[0][1]) - (P[1][1]-P[0][1])*(P[2][0]-P[0][0]) ]
        if math.hypot(*n) < 1e-9: continue
        c = sum(n[q] * P[0][q] for q in range(3))
        side = [sum(n[q] * v[q] for q in range(3)) - c for v in V]
        if all(s <= 1e-7 for s in side) or all(s >= -1e-7 for s in side):
            F.add(frozenset(t for t, s in enumerate(side) if abs(s) < 1e-7))
    return [sorted(f) for f in F]
def tetrahedra(name):
    if name == "D":
        V = dodeca(); E = 2 / PHI
        out = []
        for f in faces(V, E):
            Fc = tuple(sum(V[t][q] for t in f) / len(f) for q in range(3))
            for a, b in itertools.combinations(f, 2):
                if abs(math.dist(V[a], V[b]) - E) < 1e-6: out.append((Fc, V[a], V[b]))
        return out
    V = icosa(); return [tuple(V[t] for t in f) for f in faces(V, 2.0)]
def skin_graph(name, d):
    T = tetrahedra(name)                       # each: three outer corners X1, X2, X3 (kept corner O = 0)
    G = nx.Graph(); small = 0
    U = lambda t, n: ("U", t, n); W = lambda t, m: ("W", t, m)
    for t in range(len(T)):
        for n in itertools.product(range(d + 1), repeat=3):
            if sum(n) == d: G.add_node(U(t, n))
            if sum(n) == d - 1: G.add_node(W(t, n))
        for n in itertools.product(range(d + 1), repeat=3):
            if sum(n) != d: continue
            for k in range(3):
                if n[k] >= 1:
                    m = tuple(n[q] - (q == k) for q in range(3)); G.add_edge(U(t, n), W(t, m), kind="pentagon in cone")
    keys = [[key(x) for x in tt] for tt in T]
    for t1, t2 in itertools.combinations(range(len(T)), 2):
        common = set(keys[t1]) & set(keys[t2])
        if len(common) != 2: continue
        A, B = sorted(common)
        i1, j1 = keys[t1].index(A), keys[t1].index(B); i2, j2 = keys[t2].index(A), keys[t2].index(B)
        k1 = 3 - i1 - j1; k2 = 3 - i2 - j2
        for a in range(d + 1):
            b = d - a; n1 = [0, 0, 0]; n1[i1], n1[j1] = a, b; n2 = [0, 0, 0]; n2[i2], n2[j2] = a, b
            G.add_edge(U(t1, tuple(n1)), U(t2, tuple(n2)), kind="pentagon across wall")
        for a in range(d):
            b = d - 1 - a; m1 = [0, 0, 0]; m1[i1], m1[j1] = a, b; m2 = [0, 0, 0]; m2[i2], m2[j2] = a, b
            small += 1; G.graph.setdefault('tri', []).append((W(t1, tuple(m1)), W(t2, tuple(m2))))   # window triangle contact: recorded, not a bond
    return G, len(T), small
def cage_from_coords(name):
    if name == "D":   # truncated icosahedron: cyclic permutations of (0, ±1, ±3φ), (±1, ±(2+φ), ±2φ), (±φ, ±2, ±(2φ+1))
        P = set()
        for s in itertools.product((-1, 1), repeat=3):
            for v in ((0, s[1], s[2] * 3 * PHI), (s[0], s[1] * (2 + PHI), s[2] * 2 * PHI), (s[0] * PHI, s[1] * 2, s[2] * (2 * PHI + 1))):
                for c in cyc(v): P.add(key(c))
        P = sorted(P); L = 2.0
    else:
        P = sorted(set(key(v) for v in dodeca())); L = 2 / PHI
    G = nx.Graph(); G.add_nodes_from(range(len(P)))
    for i, j in itertools.combinations(range(len(P)), 2):
        if abs(math.dist(P[i], P[j]) - L) < 1e-6: G.add_edge(i, j)
    return G
def faces_of(G):
    ok, emb = nx.check_planarity(G)
    if not ok: return None
    seen, sizes = set(), []
    for u, v in emb.edges():
        if (u, v) in seen: continue
        f = emb.traverse_face(u, v, mark_half_edges=seen); sizes.append(len(f))
    return sizes
def automorphisms(G, cap=121):
    c = 0
    for _ in GraphMatcher(G, G).isomorphisms_iter():
        c += 1
        if c >= cap: break
    return c
ok = True
for name, gp in (("I", lambda n: (n, 0)), ("D", lambda n: (n, n))):
    for d in range(0, 4 if name == "D" else 4):
        G, nt, small = skin_graph(name, d)
        deg = sorted(set(dict(G.degree()).values())); fs = faces_of(G)
        cnt = {s: fs.count(s) for s in sorted(set(fs))} if fs else None
        aut = automorphisms(G) if G.number_of_nodes() <= 600 else None
        h, k = gp(d + 1); Tn = h * h + h * k + k * k
        sols = [(a, b) for a in range(0, 20) for b in range(0, a + 1) if a * a + a * b + b * b == Tn]
        line = (f"{name} skin {d}: {G.number_of_nodes()} pieces (= {nt} x {(d+1)**2}), {G.number_of_edges()} bonds, degrees {deg}, "
                f"faces {cnt}, automorphisms {aut if aut is not None else 'not counted'}, window-triangle contacts {small}; "
                f"cage GP{gp(d+1)} has {20*Tn} atoms; icosahedral (h,k) with T={Tn}: {sols}")
        print(line)
        good = deg == [3] and cnt is not None and cnt.get(5) == 12 and set(cnt) <= {5, 6} and G.number_of_nodes() == 20 * Tn and len(sols) == 1
        if aut is not None: good = good and aut >= 120
        if d == 0:
            iso = nx.is_isomorphic(G, cage_from_coords(name)); print(f"   d = 0: isomorphic to {'C60 (truncated icosahedron)' if name == 'D' else 'C20 (dodecahedron)'} from coordinates: {iso}")
            good = good and iso
        ok = ok and good
# control: joining also the window-triangle contacts must spoil the cage (degree no longer 3 everywhere), for D skin 1
G, nt, small = skin_graph("D", 1)
Hc = G.copy(); Hc.add_edges_from(G.graph['tri']); degc = sorted(set(dict(Hc.degree()).values()))
print(f"control: window-triangle contacts on skin 1 of D: {small}; joined as well, the degrees become {degc} (not all 3: the cage is spoilt): {degc != [3]}")
ok = ok and small == len(G.graph['tri']) == 90 and degc != [3]
print("FINAL ok" if ok else "FINAL FAIL")
