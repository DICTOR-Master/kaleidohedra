"""Exact check, skins 0..NMAX: the bond network of skin n of DICTO's icosahedron and dodecahedron builds is GP(n+1, 0)
and GP(n+1, n+1), by the explicit bijection of results/carbon-cages-all-skins.md.

PURPOSE (DICTO decided 23 Dec 2026, "1a start carbon cages now"): control the uniform proof by computation.

Three independent constructions, all exact (integers and Z[phi] = {a + b phi}):
  1. the skin network from the build's coordinates: member (t, tile) of skin n, its section triangle with corners
     sum_i c_i D(tri[t][i]) (D the corner directions in Z[phi]^3, read from the Lean data), two members bonded when their
     sections share two corners (Theorem 8 of #126, `global_network`);
  2. GP(h, k) from Coxeter's triangular-lattice net on the icosahedron (own implementation): on each outward face (A, B, C)
     the lattice point a + b tau has barycentrics (U, S, R)/T, S = a(h+k) + bk, R = bh - ak, U = T - S - R; points just
     outside a face are unfolded across the edge; unit triangles with centroid in the closed face, duplicates merged;
     two triangles adjacent when they share two points;
  3. the explicit bijection (cone corner c -> point of the net), checked member by member and bond by bond.
Controls: a graph isomorphism test (VF2++) between 1 and 2; must-fail controls: a wrong gluing (one wall read backwards;
a 2-switch of two wall bonds), a wrong map (the dodecahedron formula with the wrong face on one side), and the wrong class
of the same size (GP(5,3) for GP(7,0), GP(11,2) for GP(7,7), GP(8,7) for GP(13,0), GP(22,1) for GP(13,13)); non-isomorphism
is certified by an invariant (per-vertex counts of 5- and 6-cycles, and the multiset of distances between pentagon vertices).
"""
import sys, json, time, itertools
from collections import defaultdict, Counter, deque
import networkx as nx
sys.path.insert(0, __import__('os').path.dirname(__file__))
from leandata import load

# ---------- Z[phi] ----------
def zadd(x, y): return (x[0] + y[0], x[1] + y[1])
def zsub(x, y): return (x[0] - y[0], x[1] - y[1])
def zmul(x, y): return (x[0]*y[0] + x[1]*y[1], x[0]*y[1] + x[1]*y[0] + x[1]*y[1])
def zsc(c, x): return (c*x[0], c*x[1])
def zpos(x):  # a + b phi > 0, exactly: 2a + b + b sqrt5 > 0
    p, q = 2*x[0] + x[1], x[1]
    if p >= 0 and q >= 0: return p > 0 or q > 0
    if p <= 0 and q <= 0: return False
    return p*p > 5*q*q if p > 0 else 5*q*q > p*p
def vadd(u, v): return tuple(zadd(a, b) for a, b in zip(u, v))
def vsub(u, v): return tuple(zsub(a, b) for a, b in zip(u, v))
def vsc(c, u): return tuple(zsc(c, a) for a in u)
def vdot(u, v):
    s = (0, 0)
    for a, b in zip(u, v): s = zadd(s, zmul(a, b))
    return s
def vcross(u, v):
    return (zsub(zmul(u[1], v[2]), zmul(u[2], v[1])), zsub(zmul(u[2], v[0]), zmul(u[0], v[2])),
            zsub(zmul(u[0], v[1]), zmul(u[1], v[0])))
def parallel(u, v):
    return all(c == (0, 0) for c in vcross(u, v)) and zpos(vdot(u, v))

# ---------- tiles of skin d in one cone ----------
def tiles(d):
    out = []
    for i in range(d + 1):
        for j in range(d + 1 - i):
            out.append(('u', (i, j, d - i - j)))
    for i in range(d):
        for j in range(d - i):
            out.append(('w', (i, j, d - 1 - i - j)))
    return out

def corners(tile):
    kind, n = tile
    if kind == 'u':
        return [tuple(n[l] + (1 if l == i else 0) for l in range(3)) for i in range(3)]
    return [tuple(n[l] + 1 - (1 if l == i else 0) for l in range(3)) for i in range(3)]

# ---------- 1. skin network from coordinates ----------
def skin_network(dirs, tri, d):
    members, sect = [], []
    for t, lab in enumerate(tri):
        D = [dirs[v] for v in lab]
        for tl in tiles(d):
            pts = frozenset(vadd(vadd(vsc(c[0], D[0]), vsc(c[1], D[1])), vsc(c[2], D[2])) for c in corners(tl))
            assert len(pts) == 3
            members.append((t, tl)); sect.append(pts)
    return members, sect, share_two(sect)

def share_two(tris):
    at = defaultdict(list)
    for a, T in enumerate(tris):
        for p in T: at[p].append(a)
    cnt = Counter()
    for p, L in at.items():
        for a, b in itertools.combinations(sorted(L), 2): cnt[(a, b)] += 1
    E = {e for e, c in cnt.items() if c >= 2}
    assert all(c <= 2 for c in cnt.values())
    return E

# ---------- 2. Coxeter net GP(h, k) on the icosahedron ----------
def ico_from_dirs(dirs, labels):
    """The icosahedron on 12 directions, from geometry alone: faces = triples of mutually nearest directions."""
    def dd(a, b): return vdot(vsub(dirs[a], dirs[b]), vsub(dirs[a], dirs[b]))
    def less(x, y): return zpos(zsub(y, x))
    e2 = None
    for a, b in itertools.combinations(labels, 2):
        if e2 is None or less(dd(a, b), e2): e2 = dd(a, b)
    F = [f for f in itertools.combinations(labels, 3) if all(dd(a, b) == e2 for a, b in itertools.combinations(f, 2))]
    assert len(F) == 20
    return F

def ico_faces(dirs, tri):
    F = []
    for (a, b, c) in tri:
        A, B, C = dirs[a], dirs[b], dirs[c]
        F.append((a, b, c) if zpos(vdot(A, vcross(B, C))) else (a, c, b))
    return F

def coxeter_net(dirs, tri, h, k):
    T = h*h + h*k + k*k
    F = ico_faces(dirs, tri)
    def other(x, y, z):  # third corner of the face on edge xy that is not z
        for f in F:
            if x in f and y in f and z not in f:
                return [v for v in f if v != x and v != y][0]
        raise ValueError
    def canon(f, a, b):
        A, B, C = f
        S = a*(h + k) + b*k; R = b*h - a*k; U = T - S - R
        if U >= 0 and S >= 0 and R >= 0: co = {A: U, B: S, C: R}
        elif R < 0: co = {A: U + R, B: S + R, other(A, B, C): -R}
        elif S < 0: co = {A: U + S, C: R + S, other(A, C, B): -S}
        else: co = {B: S + U, C: R + U, other(B, C, A): -U}
        assert all(v >= 0 for v in co.values()) and sum(co.values()) == T, (f, a, b, co)
        return frozenset((v, c) for v, c in co.items() if c > 0)
    def inface3(x, y):  # point with 3x the lattice coordinates
        S = x*(h + k) + y*k; R = y*h - x*k
        return S >= 0 and R >= 0 and S + R <= 3*T
    rng = range(-(h + k) - 2, 2*(h + k) + 3)
    tris = {}
    for f in F:
        for a in rng:
            for b in rng:
                if inface3(3*a + 1, 3*b + 1):
                    t3 = frozenset([canon(f, a, b), canon(f, a + 1, b), canon(f, a, b + 1)]); tris[t3] = 1
                if inface3(3*a + 2, 3*b + 2):
                    t3 = frozenset([canon(f, a + 1, b), canon(f, a, b + 1), canon(f, a + 1, b + 1)]); tris[t3] = 1
    L = list(tris)
    assert len(L) == 20*T, (h, k, len(L))
    return L, share_two(L)

# ---------- 3. the explicit bijection ----------
def ico_map(tri, m):
    """cone t = face (A, B, C), corner c (sum m) -> T-scaled barycentrics m c on (A, B, C)."""
    def f(t, c):
        return frozenset((v, m*ci) for v, ci in zip(tri[t], c) if ci > 0)
    return f

def dod_map(dodDirs, dodTri, icoDirs, icoTri, m, wrong=False):
    # icoDirs, icoTri here: the icosahedron on the face-centre directions of the dodecahedron build (labels 20..31)
    """cone t = (F, v1, v2): F a face-centre direction (an icosahedron vertex V), v1, v2 dodecahedron vertices (centres of
    the icosahedron faces f1, f2 on the edge VW). Corner c -> m (3c0 + c1 + 2c2) V + m (c1 + 2c2) W + m (c1 - c2) X if
    c1 >= c2 (X the third corner of f1), symmetrically with Y (f2) if c2 >= c1."""
    faces = [frozenset(f) for f in icoTri]
    def vert_of(dvec):
        return [i for i, D in enumerate(icoDirs) if parallel(D, dvec)]
    def face_of(dvec):
        out = []
        for j, f in enumerate(icoTri):
            cen = vadd(vadd(icoDirs[f[0]], icoDirs[f[1]]), icoDirs[f[2]])
            if parallel(cen, dvec): out.append(j)
        return out
    geo = []
    for (F, v1, v2) in dodTri:
        [V] = vert_of(dodDirs[F]); [f1] = face_of(dodDirs[v1]); [f2] = face_of(dodDirs[v2])
        common = faces[f1] & faces[f2]
        assert V in common and len(common) == 2
        [W] = list(common - {V}); [X] = list(faces[f1] - common); [Y] = list(faces[f2] - common)
        geo.append((V, W, X, Y))
    def f(t, c):
        V, W, X, Y = geo[t]
        c0, c1, c2 = c
        if c1 >= c2: co = {V: m*(3*c0 + c1 + 2*c2), W: m*(c1 + 2*c2), X: m*(c1 - c2)}
        else: co = {V: m*(3*c0 + c2 + 2*c1), W: m*(c2 + 2*c1), (X if wrong else Y): m*(c2 - c1)}
        return frozenset((v, x) for v, x in co.items() if x > 0)
    return f, geo

def check_map(members, E_skin, fmap, net_tris, E_net):
    idx = {T: i for i, T in enumerate(net_tris)}
    img = []
    for (t, tl) in members:
        T = frozenset(fmap(t, c) for c in corners(tl))
        if T not in idx: return {'ok': False, 'why': 'image not a net triangle'}
        img.append(idx[T])
    if len(set(img)) != len(members) or len(members) != len(net_tris):
        return {'ok': False, 'why': 'not a bijection'}
    mapped = {tuple(sorted((img[a], img[b]))) for a, b in E_skin}
    if mapped != E_net: return {'ok': False, 'why': 'bonds not carried onto adjacencies (%d vs %d, %d common)'
                               % (len(mapped), len(E_net), len(mapped & E_net))}
    return {'ok': True}

# ---------- invariants and isomorphism ----------
def graph(n, E):
    G = nx.Graph(); G.add_nodes_from(range(n)); G.add_edges_from(E); return G

def cyc_counts(G, v, L):  # simple cycles of length L through v (each counted once per direction pair -> divide by 2)
    cnt = 0
    stack = [(v, [v])]
    while stack:
        u, path = stack.pop()
        if len(path) == L:
            if v in G[u]: cnt += 1
            continue
        for w in G[u]:
            if w not in path:
                stack.append((w, path + [w]))
    return cnt // 2

def invariant(G):
    per = Counter((cyc_counts(G, v, 5), cyc_counts(G, v, 6)) for v in G)
    pv = [v for v in G if cyc_counts(G, v, 5) > 0]
    dist = Counter()
    for v in pv:
        dl = nx.single_source_shortest_path_length(G, v)
        for w in pv:
            if w > v: dist[dl[w]] += 1
    return (sorted(per.items()), sorted(dist.items()))

def main():
    root, nmax, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    D = load(root)
    rep = {'skins': [], 'controls': []}
    for n in range(nmax + 1):
        m = n + 1
        row = {'n': n}
        t0 = time.time()
        # icosahedron build vs GP(m, 0)
        mem, sect, Es = skin_network(D['icoDirs'], D['icoTri'], n)
        ICO = ico_from_dirs(D['icoDirs'], range(12)); IST = ico_from_dirs(D['dodDirs'], range(20, 32))
        net, En = coxeter_net(D['icoDirs'], ICO, m, 0)
        row['ico'] = {'members': len(mem), 'bonds': len(Es), 'net_vertices': len(net), 'net_edges': len(En),
                      'cubic': all(c == 3 for c in Counter(x for e in Es for x in e).values()),
                      'map': check_map(mem, Es, ico_map(D['icoTri'], m), net, En)}
        Gs, Gn = graph(len(mem), Es), graph(len(net), En)
        row['ico']['vf2pp_isomorphic'] = nx.vf2pp_is_isomorphic(Gs, Gn)
        ico_graphs = (mem, Es, Gs)
        # dodecahedron build vs GP(m, m)
        mem, sect, Es = skin_network(D['dodDirs'], D['dodTri'], n)
        net, En = coxeter_net(D['dodDirs'], IST, m, m)
        fmap, geo = dod_map(D['dodDirs'], D['dodTri'], D['dodDirs'], IST, m)
        row['dod'] = {'members': len(mem), 'bonds': len(Es), 'net_vertices': len(net), 'net_edges': len(En),
                      'cubic': all(c == 3 for c in Counter(x for e in Es for x in e).values()),
                      'map': check_map(mem, Es, fmap, net, En)}
        Gs2, Gn2 = graph(len(mem), Es), graph(len(net), En)
        row['dod']['vf2pp_isomorphic'] = nx.vf2pp_is_isomorphic(Gs2, Gn2)
        # must-fail: wrong map (dodecahedron, the wrong face on the c2 > c1 side); visible from n = 1
        if n >= 1:
            fw, _ = dod_map(D['dodDirs'], D['dodTri'], D['dodDirs'], IST, m, wrong=True)
            row['dod']['wrong_map_fails'] = not check_map(mem, Es, fw, net, En)['ok']
        # must-fail: wrong gluings of the skin network
        for tag, (mm, EE, GG), (nett, EN, GN), fm in (('ico', ico_graphs, (None, None, Gn), ico_map(D['icoTri'], m)),
                                                       ('dod', (mem, Es, Gs2), (net, En, Gn2), fmap)):
            pos = {x: i for i, x in enumerate(mm)}
            cross = sorted(e for e in EE if mm[e[0]][0] != mm[e[1]][0])
            ctl = {}
            # 2-switch of two cross-wall bonds (a, b), (c, e) with all four ends distinct and no new double edge
            for (a, b), (c, e) in itertools.combinations(cross, 2):
                if len({a, b, c, e}) == 4 and (min(a, e), max(a, e)) not in EE and (min(c, b), max(c, b)) not in EE:
                    break
            E2 = (set(EE) - {(a, b), (c, e)}) | {(min(a, e), max(a, e)), (min(c, b), max(c, b))}
            G2 = graph(len(mm), E2)
            ctl['two_switch_invariant_differs'] = invariant(G2) != invariant(GN if GN is not None else Gn)
            # one wall read backwards (n >= 1): the bonds across the wall of cone 0 opposite position 0
            if n >= 1:
                t = 0; Pt = D[tag + 'Part'][t][0]
                wallb = [e for e in cross if {mm[e[0]][0], mm[e[1]][0]} == {t, Pt}]
                side = sorted((x if mm[x][0] == t else y, y if mm[x][0] == t else x) for x, y in wallb)
                ours = [p for p, _ in side]; theirs = [q for _, q in side]
                E3 = (set(EE) - set(wallb)) | {tuple(sorted((p, q))) for p, q in zip(ours, reversed(theirs))}
                G3 = graph(len(mm), E3)
                ctl['wall_reversed_wall_bonds'] = len(wallb)
                ctl['wall_reversed_invariant_differs'] = invariant(G3) != invariant(GN if GN is not None else Gn)
            row[tag]['controls'] = ctl
        row['seconds'] = round(time.time() - t0, 1)
        rep['skins'].append(row)
        print(json.dumps(row), flush=True)
    # must-fail: the wrong class of the same size
    for (tag, m, h, k) in (('ico', 7, 5, 3), ('dod', 7, 11, 2), ('ico', 13, 8, 7), ('dod', 13, 22, 1)):
        if m - 1 > nmax: continue
        dirs, tri = D[tag + 'Dirs'], D[tag + 'Tri']
        mem, sect, Es = skin_network(dirs, tri, m - 1)
        net, En = coxeter_net(D['icoDirs'], ico_from_dirs(D['icoDirs'], range(12)), h, k)
        Gs, Gw = graph(len(mem), Es), graph(len(net), En)
        r = {'build': tag, 'skin': m - 1, 'wrong_class': [h, k], 'same_size': len(mem) == len(net),
             'invariant_differs': invariant(Gs) != invariant(Gw)}
        rep['controls'].append(r); print(json.dumps(r), flush=True)
    allok = all(r[t]['map']['ok'] and r[t]['vf2pp_isomorphic'] and r[t]['cubic'] and
                all(v for kk, v in r[t]['controls'].items() if kk.endswith('differs')) for r in rep['skins'] for t in ('ico', 'dod'))
    allok = allok and all(r.get('wrong_map_fails', True) for r in (x['dod'] for x in rep['skins']))
    allok = allok and all(c['same_size'] and c['invariant_differs'] for c in rep['controls'])
    rep['ALL_OK'] = allok
    json.dump(rep, open(out, 'w'), indent=1)
    print('ALL_OK', allok)

if __name__ == '__main__':
    main()
