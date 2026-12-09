# DICTO · dictospheres.com — alternative E, the SINGLE-BOTTLE SKIN (DICTO 9 Dec 2026: "all my builds so far have been such, but with
# bigger spans"): one closed triangulated surface whose edges are the 31 cm bottle struts lying in the surface, 12-cap nodes, no
# second layer. Exact infinitesimal rigidity (pin-jointed), the flexes and where they live, bumps, and the second-layer fix.
# With Claude (Anthropic).
#
# Octet-native single surfaces (every edge an octet direction, every face an equilateral-triangulated {111} plane, no squares) are
# exactly the polytopes  { x : s.(x - c) <= q_s for the 8 sign vectors s }:  q_s = n for all s gives the regular octahedron of n struts
# per edge; q = a on the 4 even sign vectors and b on the 4 odd ones gives the tetrahedron (b >= 3a), the truncated tetrahedra
# (a < b < 3a; regular for b = 5a/3) and the octahedron (a = b). A corner of the octahedron cannot be cut by a {111} plane (all 8
# {111} directions are already its faces), and a {100} cut leaves a square, so these are all the candidates.
#
# Exact facts used (proofs in the README): (1) a closed triangulated sphere has b = 3j - 6 (Euler), so flexes = self-stresses;
# (2) a flat triangulated disk with I interior nodes carries exactly I independent in-plane self-stresses (b = 3j - 3 - B edges,
# 2D rank 2j - 3), so a single surface with flat faces has at least sum(I) flexes; (3) adding struts never removes a self-stress,
# so bumps that keep the face struts can never remove these flexes.
import itertools, json, os, sys, time
from rigidity import rmat, report, PRIMES
from octet import vessel, pyramids, classify
from rigidity_frame import frame

T0 = time.time()
HERE = os.path.dirname(os.path.abspath(__file__)); LOG = os.path.join(HERE, '..', 'logs')
SIGNS = list(itertools.product((1, -1), repeat=3))
NN = [v for v in itertools.product((-1, 0, 1), repeat=3) if sum(map(abs, v)) == 2]       # 12 octet directions
dot = lambda a, b: a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def surface(c, q):
    """q: dict sign-vector -> bound. Nodes on the boundary (fcc points), struts = nearest-neighbour pairs in one common face plane."""
    R = max(q.values())
    pts = []
    for x in itertools.product(*[range(c[i] - R, c[i] + R + 1) for i in range(3)]):
        if sum(x) % 2: continue
        d = tuple(x[i] - c[i] for i in range(3))
        v = [dot(s, d) - q[s] for s in SIGNS]
        if max(v) == 0: pts.append(x)
    idx = {x: i for i, x in enumerate(pts)}
    planes = {x: {s for s in SIGNS if dot(s, tuple(x[i] - c[i] for i in range(3))) == q[s]} for x in pts}
    bars = set()
    for x in pts:
        for e in NN:
            y = (x[0] + e[0], x[1] + e[1], x[2] + e[2])
            if y in idx and planes[x] & planes[y]: bars.add(tuple(sorted((idx[x], idx[y]))))
    bars = sorted(bars)
    kind = ['vertex' if len(planes[x]) >= 3 else ('edge' if len(planes[x]) == 2 else 'face') for x in pts]
    return pts, bars, planes, kind


def triangles(pts, bars, planes):
    """Face triangles: 3-cycles of struts whose three nodes lie in one common face plane (a 3-cycle round a tetrahedron's corner
    is not a face)."""
    adj = {i: set() for i in range(len(pts))}
    for a, b in bars: adj[a].add(b); adj[b].add(a)
    return sorted({tuple(sorted((a, b, w))) for a, b in bars for w in adj[a] & adj[b]
                   if planes[pts[a]] & planes[pts[b]] & planes[pts[w]]})


def bumps(pts, bars, planes, c, sgn=1, links=0):
    """Tetrahedral bump on every face triangle whose octet tetrahedron on side sgn (+1 outward, -1 inward) exists (apex
    D = (A+B+C+2 sgn s)/3 an fcc node, s the face's sign vector): 1 node + 3 struts each, the triangle's struts kept.
    links = 0..3: also join apexes of the same face that are nearest neighbours along the first `links` of the face's three
    strut directions (links = 3: the full second layer on the faces, i.e. an octet (111) course without its edge parts)."""
    P = list(pts); B = list(bars); nb = 0; apex = {}
    for t in triangles(pts, bars, planes):
        s = next(iter(planes[pts[t[0]]] & planes[pts[t[1]]] & planes[pts[t[2]]]))
        S3 = [sum(pts[i][k] for i in t) + 2 * sgn * s[k] for k in range(3)]
        if any(v % 3 for v in S3): continue
        D = tuple(v // 3 for v in S3)
        if sum(D) % 2: continue
        if D not in apex: P.append(D); apex[D] = (len(P) - 1, s)
        B += [(i, apex[D][0]) for i in t]; nb += 1
    nl = 0
    if links:
        for D, (k, s) in apex.items():
            dirs = sorted(e for e in NN if dot(e, s) == 0 and e > (0, 0, 0))[:links]
            for e in dirs:
                E2 = (D[0] + e[0], D[1] + e[1], D[2] + e[2])
                if E2 in apex and apex[E2][1] == s: B.append((k, apex[E2][0])); nl += 1
    return P, B, nb, nl


def centre_for(q):
    """A centre c (node or octahedron centre) making every vertex of the polytope an fcc node; None if neither works."""
    for c in ((0, 0, 0), (1, 0, 0)):
        ok = True
        for s1, s2, s3 in itertools.combinations(SIGNS, 3):
            M = [s1, s2, s3]; det = (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
                                     + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
            if det == 0: continue
            rhs = [q[s1], q[s2], q[s3]]
            # Cramer
            def rep(col):
                N = [list(r) for r in M]
                for r in range(3): N[r][col] = rhs[r]
                return (N[0][0] * (N[1][1] * N[2][2] - N[1][2] * N[2][1]) - N[0][1] * (N[1][0] * N[2][2] - N[1][2] * N[2][0])
                        + N[0][2] * (N[1][0] * N[2][1] - N[1][1] * N[2][0]))
            num = [rep(k) for k in range(3)]
            if any(v % det for v in num): continue        # non-integer intersection: not a vertex candidate we can test here
            v = [num[k] // det for k in range(3)]
            if all(dot(s, v) <= q[s] for s in SIGNS) and (sum(v) + sum(c)) % 2: ok = False; break
        if ok: return c
    return None


def analyse(name, q):
    c = centre_for(q)
    assert c is not None, name
    pts, bars, planes, kind = surface(c, q)
    tri = triangles(pts, bars, planes)
    j, b = len(pts), len(bars)
    euler = j - b + len(tri)
    r = report(pts, bars)
    nf = kind.count('face'); ne = kind.count('edge'); nv = kind.count('vertex')
    res = {'centre': c, 'q_even_odd': (q[(1, 1, 1)], q[(-1, -1, -1)]), 'j': j, 'b': b, 'triangles': len(tri), 'euler_V-E+F': euler,
           'b==3j-6': b == 3 * j - 6, 'nodes_face_interior': nf, 'nodes_edge_interior': ne, 'nodes_vertex': nv}
    res.update({k: r[k] for k in ('rank_Q', 'rank_mod_p', 'dof_3j-6', 'flexes', 'self_stresses', 'rigid')})
    res['flexes==face_interior_nodes'] = (r['flexes'] == nf)
    # where the flexes live: flexes of the frame with every face-interior node pinned to a rigid out-of-plane support (1 extra bar
    # each, along the face normal) -- if this is rigid, the face-interior out-of-plane motions span all the flexes
    extra = []
    P2 = list(pts)
    for i, x in enumerate(pts):
        if kind[i] == 'face':
            s = next(iter(planes[x])); P2.append(tuple(x[k] + s[k] for k in range(3))); extra.append((i, len(P2) - 1))
    # make the added support points one rigid body with the frame: tie each to 3 non-collinear frame nodes is not needed; instead
    # pin them: model a fixed support by giving the support point three bars to three far-apart vertices of the polytope
    vs = [i for i in range(j) if kind[i] == 'vertex'][:3]
    sup = []
    for _, k in extra: sup += [(k, v) for v in vs]
    r2 = report(P2, bars + extra + sup)
    res['with_every_face_node_held_out_of_plane'] = {'extra_bars': len(extra), 'flexes': r2['flexes']}
    return res, (pts, bars, planes, c)


if __name__ == '__main__':
    C = {}
    # controls: the regular octahedron of 1 strut per edge is rigid (Cauchy 1813); n = 2 has no face-interior node -> rigid;
    # a flat triangulated hexagon (7 nodes, 12 struts) in space has exactly 1 interior node -> 1 in-plane self-stress, 1 flex beyond trivial
    hexa = [(0, 0, 0)] + [v for v in NN if sum(v) == 0]          # a (111) hexagon of 6 triangles
    hb = [(0, i) for i in range(1, 7)] + [(a, b) for a, b in itertools.combinations(range(1, 7), 2)
                                           if sum((hexa[a][k] - hexa[b][k]) ** 2 for k in range(3)) == 2]
    rh = report(hexa, hb)
    C['flat_hexagon_7_nodes'] = {k: rh[k] for k in ('j', 'b', 'rank_Q', 'flexes', 'self_stresses')}
    # expected: 1 in-plane self-stress (one interior node); 4 flexes = 7 out-of-plane node motions - 3 rigid out-of-plane motions
    print('control flat hexagon', C['flat_hexagon_7_nodes'], flush=True)
    res = {}
    CASES = [(f'OCT-n{n}', {s: n for s in SIGNS}) for n in range(1, 10)]
    for k in (1, 2, 3):   # regular truncated tetrahedra: a = 3k, b = 5k (edge 2k struts)
        CASES.append((f'TT-edge{2 * k}', {s: (3 * k if s[0] * s[1] * s[2] == 1 else 5 * k) for s in SIGNS}))
    CASES.append(('TET-edge6', {s: (3 if s[0] * s[1] * s[2] == 1 else 9) for s in SIGNS}))
    CASES.append(('TT-a6-b8', {s: (6 if s[0] * s[1] * s[2] == 1 else 8) for s in SIGNS}))
    geo = {}
    for name, q in CASES:
        t = time.time(); r, g = analyse(name, q); res[name] = r; geo[name] = g
        print(name, r, f'{time.time() - t:.0f}s', flush=True)
    # bumps on the octahedra (every outward octet tetrahedron added): flexes cannot drop below the face-interior count
    for n in (4, 9):
        pts, bars, planes, c = geo[f'OCT-n{n}']
        for sgn, links in ((1, 0), (-1, 0), (-1, 1), (-1, 2), (-1, 3), (1, 3)):
            P, B, nb, nl = bumps(pts, bars, planes, c, sgn, links)
            rb = report(P, B)
            key = f'OCT-n{n}+bumps-{"out" if sgn > 0 else "in"}-links{links}'
            res[key] = {'bumps': nb, 'apex_links': nl, 'j': len(P), 'b': len(B), 'extra_struts': len(B) - len(bars),
                        'extra_nodes': len(P) - len(pts), 'flexes': rb['flexes'], 'self_stresses': rb['self_stresses'],
                        'rank_Q': rb['rank_Q'], 'rank_mod_p': rb['rank_mod_p']}
            print(key, res[key], flush=True)
    # the second-layer fix: one octet course inside the octahedron = alternative B on the same outer octahedron (vessel P(c, p, q)
    # with the cube planes out of reach: p = q + 2)
    for n in (4, 9):
        c = (0, 0, 0) if n % 2 == 0 else (1, 0, 0)
        nodes, bars, squares, sector, layer, on = frame(c, n + 2, n)
        rb = report(nodes, bars)
        res[f'OCT-n{n}-B-course'] = {k: rb[k] for k in ('j', 'b', 'rank_Q', 'rank_mod_p', 'dof_3j-6', 'flexes', 'self_stresses', 'rigid')}
        res[f'OCT-n{n}-B-course']['squares'] = len(squares)
        res[f'OCT-n{n}-B-course']['extra_struts_over_E'] = rb['b'] - res[f'OCT-n{n}']['b']
        res[f'OCT-n{n}-B-course']['extra_nodes_over_E'] = rb['j'] - res[f'OCT-n{n}']['j']
        print(f'OCT-n{n}-B-course', res[f'OCT-n{n}-B-course'], flush=True)
    os.makedirs(LOG, exist_ok=True)
    json.dump({'controls': C, 'results': res}, open(os.path.join(LOG, 'rigidity_e.json'), 'w'), indent=1, default=str)
    ok = (C['flat_hexagon_7_nodes']['self_stresses'] == 1 and C['flat_hexagon_7_nodes']['flexes'] == 4
          and res['OCT-n1']['rigid'] and res['OCT-n2']['rigid']
          and all(r['euler_V-E+F'] == 2 and r['b==3j-6'] and r['flexes'] == r['self_stresses'] for k, r in res.items() if 'flexes==face_interior_nodes' in r)
          and all(x == r['rank_Q'] for k, r in res.items() if 'rank_mod_p' in r for x in r['rank_mod_p'])
          and all(res[f'OCT-n{n}+bumps-out-links0']['flexes'] >= res[f'OCT-n{n}']['nodes_face_interior'] for n in (4, 9))
          and all(res[f'OCT-n{n}-B-course']['rigid'] for n in (4, 9)))
    print(f'time {time.time() - T0:.0f}s')
    print('checks:', '(controls: flat hexagon 1 stress 4 flexes; octahedron n = 1, 2 rigid; every E surface a '
          'triangulated sphere with b = 3j - 6 and flexes = stresses; rank over Q = rank mod both primes; bumps leave at least the '
          'face-interior flexes; the B course on the same octahedron is rigid)')
    print('FINAL ok' if ok else 'FINAL FAIL')
