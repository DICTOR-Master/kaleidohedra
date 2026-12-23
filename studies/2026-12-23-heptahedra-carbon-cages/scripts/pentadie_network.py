"""The contact network of DICTO's heptahedra grown on the Penta-die (DICTO's die, #35), skins 0..NMAX.

PURPOSE (DICTO decided 23 Dec 2026, "1a penta-die to carbon cages"): is the network a Goldberg cage, and of which series?

The Penta-die is the member of the two-orbit Ih family "D12 + 60 on D-I" whose depth (about 1.0018) is certified by interval
arithmetic only, so it has no exact coordinates. The network is combinatorial, so we use an exact member of the same family
with the same combinatorics, coordinates in Q(sqrt 5): the 12 planes n.x <= 1, n in the orbit of nD = (0, phi, 1), and the 60
planes m.x <= h, m in the Ih orbit of w = nD + lam nI, nI = (1, phi^2, 0) (lam, h rational, chosen near the Penta-die).
Its combinatorics is compared with the floating-point Penta-die (s = 0.6579, depth 1.0018, from the certified bracket) by an
incidence isomorphism; the exact member is "the exact all-pentagon Ih polyhedron with 12 regular and 60 irregular pentagons".

Every corner is certified exactly: solved in Q(sqrt 5) from three of its planes, equality on exactly its planes, strict
inequality on all the others; the faces close up into a surface (each edge on two faces, Euler).

The build (#126's rule, as in the 6 Dec film recipes "Penta-die . body" (360 pieces) and "body + shell 1" (1440)): one cone per
triangle (face centre, edge) from the centre, the face centre = the centroid of the face's corners (exact). Skin n: members
(cone, small triangle of the (n+1)-fold subdivision); bonds = sections sharing two corners (Theorem 8, global_network). Exact
3D points sum_i c_i X_i.

Positive control: the same code with the 60 moving planes pushed out (h large) is the regular dodecahedron, whose build gives
C60 = GP(1,1) and C240 = GP(2,2) (graph isomorphism with the Coxeter net of cages_check.py).
"""
import sys, os, json, itertools
from fractions import Fraction as Fr
from collections import Counter, defaultdict
import numpy as np
import networkx as nx
from scipy.spatial import HalfspaceIntersection
sys.path.insert(0, os.path.dirname(__file__))
import cages_check as cc

# ---------- Q(sqrt5): (a, b) = a + b sqrt5, Fractions ----------
def q(a, b=0): return (Fr(a), Fr(b))
def qa(x, y): return (x[0] + y[0], x[1] + y[1])
def qs(x, y): return (x[0] - y[0], x[1] - y[1])
def qm(x, y): return (x[0]*y[0] + 5*x[1]*y[1], x[0]*y[1] + x[1]*y[0])
def qinv(x):
    n = x[0]*x[0] - 5*x[1]*x[1]; return (x[0]/n, -x[1]/n)
def qsign(x):
    a, b = x
    if a >= 0 and b >= 0: return 0 if (a == 0 and b == 0) else 1
    if a <= 0 and b <= 0: return -1
    return 1 if (a > 0) == (a*a > 5*b*b) else -1
def qf(x): return float(x[0]) + float(x[1]) * 5 ** .5
PHI = (Fr(1, 2), Fr(1, 2))
def vdot(u, v):
    s = q(0)
    for a, b in zip(u, v): s = qa(s, qm(a, b))
    return s
def det3(M):
    a, b, c = M
    return qs(qa(qa(qm(a[0], qs(qm(b[1], c[2]), qm(b[2], c[1]))), qm(a[1], qs(qm(b[2], c[0]), qm(b[0], c[2])))),
                 qm(a[2], qs(qm(b[0], c[1]), qm(b[1], c[0])))), q(0))
def solve3(N, h):
    D = det3(N); assert D != q(0)
    out = []
    for j in range(3):
        M = [list(r) for r in N]
        for i in range(3): M[i][j] = h[i]
        out.append(qm(det3(M), qinv(D)))
    return tuple(out)
def mat_apply(R, v): return tuple(vdot(r, v) for r in R)

# ---------- the exact group Ih: maps of a face of the icosahedron (0, +-phi, +-1)cyc onto every face ----------
def ico_vertices():
    V = []
    for s1 in (1, -1):
        for s2 in (1, -1):
            base = (q(0), qm(q(s1), PHI), q(s2))
            for k in range(3): V.append(tuple(base[(i - k) % 3] for i in range(3)))
    return V
def group():
    V = ico_vertices()
    d2 = lambda u, v: vdot(tuple(qs(a, b) for a, b in zip(u, v)), tuple(qs(a, b) for a, b in zip(u, v)))
    e2 = min((d2(u, v) for u, v in itertools.combinations(V, 2)), key=qf)
    F = [f for f in itertools.combinations(V, 3) if all(d2(a, b) == e2 for a, b in itertools.combinations(f, 2))]
    assert len(F) == 20
    v1, v2, v3 = F[0]
    A = [list(v1), list(v2), list(v3)]  # rows
    Dinv = None
    G = []
    for f in F:
        for p in itertools.permutations(f):
            # R with R v_i = p_i: R = W A^{-1} with A columns v_i; solve row by row: (row r of R) . v_i = p_i[r]
            R = tuple(solve3([v1, v2, v3], (p[0][r], p[1][r], p[2][r])) for r in range(3))
            Vs = set(V)
            if all(mat_apply(R, v) in Vs for v in V): G.append(R)
    G = list(dict.fromkeys(G))
    assert len(G) == 120, len(G)
    return G

def orbit(G, v):
    return list(dict.fromkeys(mat_apply(R, v) for R in G))

# ---------- exact polyhedron from planes, corners certified ----------
def polyhedron(planes):
    N = [p[0] for p in planes]; H = [p[1] for p in planes]
    Uf = np.array([[qf(x) for x in n] for n in N]); Hf = np.array([qf(h) for h in H])
    V = HalfspaceIntersection(np.hstack([Uf, -Hf[:, None]]), np.zeros(3)).intersections
    corners = {}
    for v in V:
        tight = tuple(np.where(np.abs(Uf @ v - Hf) < 1e-7)[0])
        for tri in itertools.combinations(tight, 3):
            if abs(np.linalg.det(Uf[list(tri)])) > 1e-6: break
        x = solve3([N[i] for i in tri], [H[i] for i in tri])
        sg = [qsign(qs(vdot(N[i], x), H[i])) for i in range(len(N))]
        assert all(s <= 0 for s in sg)
        T = tuple(i for i in range(len(N)) if sg[i] == 0)
        corners[x] = T
    # faces: corners on each plane, cyclic order by adjacency (two corners adjacent iff they share two planes)
    faces = {}
    for i in range(len(N)):
        cs = [x for x, T in corners.items() if i in T]
        if len(cs) < 3: continue
        adj = {x: [y for y in cs if y != x and len(set(corners[x]) & set(corners[y])) >= 2] for x in cs}
        assert all(len(a) == 2 for a in adj.values()), 'face not a cycle'
        cyc = [cs[0], adj[cs[0]][0]]
        while len(cyc) < len(cs):
            nxt = [y for y in adj[cyc[-1]] if y != cyc[-2]][0]; cyc.append(nxt)
        assert cyc[0] in adj[cyc[-1]]
        faces[i] = cyc
    E = Counter()
    for f in faces.values():
        for a, b in zip(f, f[1:] + f[:1]): E[frozenset((a, b))] += 1
    assert all(c == 2 for c in E.values()), 'an edge not on two faces'
    assert len(corners) - len(E) + len(faces) == 2
    return corners, faces, len(E)

def combinatorics(corners, faces):
    deg = Counter(len([f for f in faces.values() if x in f]) for x in corners)
    return {'corners': len(corners), 'faces': len(faces), 'face_sizes': dict(Counter(len(f) for f in faces.values())),
            'corner_degrees': dict(deg)}

def incidence_graph(corners, faces):
    G = nx.Graph(); idx = {x: i for i, x in enumerate(corners)}
    for x in corners: G.add_node(('v', idx[x]), k='v')
    for f, cyc in faces.items():
        G.add_node(('f', f), k='f')
        for x in cyc: G.add_edge(('f', f), ('v', idx[x]))
    return G

# ---------- the heptahedra build on a polyhedron and its skin networks ----------
def build(corners, faces):
    dirs, tri = [], []
    lab = {}
    def L(p):
        if p not in lab: lab[p] = len(dirs); dirs.append(p)
        return lab[p]
    for f, cyc in faces.items():
        k = len(cyc)
        cen = tuple(qm(_sum([c[i] for c in cyc]), q(Fr(1, k))) for i in range(3))
        for a, b in zip(cyc, cyc[1:] + cyc[:1]): tri.append((L(cen), L(a), L(b)))
    return dirs, tri

def _sum(xs):
    s = q(0)
    for x in xs: s = qa(s, x)
    return s

def skin(dirs, tri, d):
    members, sect = [], []
    for t, lab in enumerate(tri):
        D = [dirs[v] for v in lab]
        for tl in cc.tiles(d):
            pts = frozenset(tuple(_sum([qm(q(c[i]), D[i][r]) for i in range(3)]) for r in range(3)) for c in cc.corners(tl))
            assert len(pts) == 3
            members.append((t, tl)); sect.append(pts)
    return members, cc.share_two(sect)

def main():
    root, nmax, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    D = cc.load(root)
    G = group()
    nD = (q(0), PHI, q(1)); nI = (q(1), qm(PHI, PHI), q(0))
    rep = {}
    # the floating-point Penta-die (combinatorics only, for the comparison)
    phi = (1 + 5 ** .5) / 2
    a = np.array([0, phi, 1]); a /= np.linalg.norm(a); b = np.array([1, phi * phi, 0]); b /= np.linalg.norm(b)
    s, dep = 0.6579, 1.0018
    v = (1 - s) * a + s * b; v /= np.linalg.norm(v)
    Gf = [np.array([[qf(x) for x in r] for r in R]) for R in G]
    def forb(u):
        o = []
        for g in Gf:
            w = g @ u
            if not any(np.abs(w - x).max() < 1e-9 for x in o): o.append(w)
        return o
    Uf = forb(a) + forb(v); Hf = [1.0] * 12 + [dep] * 60
    Vf = HalfspaceIntersection(np.hstack([np.array(Uf), -np.array(Hf)[:, None]]), np.zeros(3)).intersections
    tight = [frozenset(np.where(np.abs(np.array(Uf) @ x - np.array(Hf)) < 1e-9)[0]) for x in Vf]
    Gfl = nx.Graph()
    for i, T in enumerate(tight):
        Gfl.add_node(('v', i), k='v')
        for j in T: Gfl.add_node(('f', j), k='f'); Gfl.add_edge(('f', j), ('v', i))
    rep['float_penta_die'] = {'s': s, 'depth': dep, 'corners': len(Vf), 'faces': 72,
                              'corner_degrees': dict(Counter(len(T) for T in tight))}
    # the exact member: w = nD + lam nI with lam from the Penta-die direction; h from its depth (rationals)
    t = s / (1 - s)
    lam = Fr(t * np.linalg.norm([0, phi, 1]) / np.linalg.norm([1, phi * phi, 0])).limit_denominator(100)
    w = tuple(qa(x, qm(q(lam), y)) for x, y in zip(nD, nI))
    wn = np.linalg.norm([qf(x) for x in w]); dn = np.linalg.norm([0, phi, 1])
    h = Fr(dep * wn / dn).limit_denominator(1000)
    planes = [(n, q(1)) for n in orbit(G, nD)] + [(m, q(h)) for m in orbit(G, w)]
    assert len(planes) == 72
    corners, faces, ne = polyhedron(planes)
    comb = combinatorics(corners, faces)
    GI = incidence_graph(corners, faces)
    same = nx.vf2pp_is_isomorphic(GI, Gfl, node_label='k')
    rep['exact_member'] = {'w': 'nD + %s nI' % lam, 'h': str(h), 'edges': ne, **comb,
                           'same_combinatorics_as_float_penta_die': same}
    print(json.dumps(rep), flush=True)
    dirs, tri = build(corners, faces)
    rep['build'] = {'cones': len(tri), 'labels': len(dirs)}
    rep['skins'] = []
    for d in range(nmax + 1):
        mem, E = skin(dirs, tri, d)
        Gs = cc.graph(len(mem), E)
        degs = Counter(dict(Gs.degree()).values())
        # faces of the network (3-connected planar: faces are intrinsic): the corners of the subdivided surface
        deg = Counter()
        for lab in tri:
            for x in lab: deg[x] += 1
        census = Counter(deg.values())
        # new corners of the (d+1)-fold subdivision, all of degree 6: d on each of the 3N/2 sides, d(d-1)/2 inside each
        census[6] += (len(tri) * 3 // 2) * d + len(tri) * d * (d - 1) // 2
        assert sum(census.values()) - len(E) + len(mem) == 2
        T = Fr(len(mem), 20)
        norm = any(hh * hh + hh * kk + kk * kk == T for hh in range(0, 200) for kk in range(0, hh + 1)) \
            if T.denominator == 1 else False
        r = {'skin': d, 'members': len(mem), 'bonds': len(E), 'cubic': set(degs) == {3},
             'network_faces_by_size': dict(sorted(census.items())), 'planar': nx.check_planarity(Gs)[0],
             'members_over_20': str(T), 'is_20T_with_T_a_Goldberg_number': norm}
        rep['skins'].append(r); print(json.dumps(r), flush=True)
    # positive control: the dodecahedron (moving planes far away)
    planes0 = [(n, q(1)) for n in orbit(G, nD)] + [(m, q(1000)) for m in orbit(G, w)]
    c0, f0, _ = polyhedron(planes0)
    d0, t0 = build(c0, f0)
    ctl = {'polyhedron': combinatorics(c0, f0)}
    ICO = cc.ico_from_dirs(D['icoDirs'], range(12))
    for d in (0, 1):
        mem, E = skin(d0, t0, d)
        net, En = cc.coxeter_net(D['icoDirs'], ICO, d + 1, d + 1)
        ctl['skin%d_iso_GP(%d,%d)' % (d, d + 1, d + 1)] = nx.vf2pp_is_isomorphic(cc.graph(len(mem), E), cc.graph(len(net), En))
    # must-fail: the Penta-die body network against GP(2,1) (the Goldberg polyhedron with the same 72 faces) and the
    # Penta-die's own face graph against GP(2,1)'s face graph
    mem, E = skin(dirs, tri, 0)
    net, En = cc.coxeter_net(D['icoDirs'], ICO, 2, 1)
    ctl['penta_body_iso_GP(2,1)'] = nx.vf2pp_is_isomorphic(cc.graph(len(mem), E), cc.graph(len(net), En))
    # face graphs: Penta-die faces adjacent when they share an edge; GP(2,1) faces = vertices of its triangulation
    FG = nx.Graph()
    fl = list(faces.values())
    for i, j in itertools.combinations(range(len(fl)), 2):
        if len(set(fl[i]) & set(fl[j])) == 2: FG.add_edge(i, j)
    TG = nx.Graph()
    for tri3 in net:
        for p, r2 in itertools.combinations(tri3, 2): TG.add_edge(p, r2)
    ctl['penta_face_graph_iso_GP(2,1)_face_graph'] = nx.vf2pp_is_isomorphic(FG, TG)
    ctl['penta_face_degrees'] = dict(Counter(dict(FG.degree()).values()))
    ctl['GP(2,1)_face_degrees'] = dict(Counter(dict(TG.degree()).values()))
    rep['controls'] = ctl
    print(json.dumps(ctl), flush=True)
    json.dump(rep, open(out, 'w'), indent=1)

if __name__ == '__main__':
    main()
