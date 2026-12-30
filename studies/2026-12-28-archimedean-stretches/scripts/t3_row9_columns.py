"""Row 9 by columns (30 Dec 2026; with Claude (Anthropic)). caps.json row 9: cube + equilateral triangle K (side = cube edge) in the
plane normal to (1,1,1); C3v; Dehn invariant zero. README section "ROW 9 BY COLUMNS (30 Dec)".
Reuses the exact machinery of t3_caps_forced.py (solid, faces, dihedral classes, configurations, face maps, exact overlap).
Exact arithmetic decides everything (mq.py numbers in Q(sqrt2)); floats only propose interior points.
Usage: python t3_row9_columns.py RESULTS STEP   (STEP = column | diag | patch | hole | controls | all)
"""
import sys, os, json, itertools, math
from fractions import Fraction as Fr

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
STEP = sys.argv[2] if len(sys.argv) > 2 else 'all'
_src = open(os.path.join(HERE, 't3_caps_forced.py')).read().split("\nif __name__ == '__main__':")[0]
_src = _src.replace("LOG = open(os.path.join(OUT, 't3_caps_forced.log'), 'w')",
                    "LOG = open(os.path.join(OUT, 't3_row9_columns' + ('' if STEP == 'all' else '-' + STEP) + '.log'), 'w')")
_src = _src.replace("OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'", "")
exec(compile(_src, 't3_caps_forced.py', 'exec'))     # defines N, Solid, Tile, stage1, face_maps, overlap, say, chk, FAILS, ...

R = {}


def vol(T_faces):
    """exact volume of a convex polytope from its faces (cone from the origin over each face)"""
    tot = N(0)
    for nn, h, ring in T_faces:
        a = ring[0]
        for b, c in zip(ring[1:-1], ring[2:]):
            tot = tot + dot(a, cross(b, c))
    return tot / 6


def tile_faces(S, T):
    return [(mv(T.A, nn), h + dot(mv(T.A, nn), T.b), [add(mv(T.A, x), T.b) for x in ring]) for nn, h, ring in S.faces]


def inside(T, x, strict=True):
    return all(((dot(n, x) - h).sign() < 0) if strict else ((dot(n, x) - h).sign() <= 0) for n, h in T.H)


S = stage1(9, 'lead: cube, three caps, C3v')
FN = {fi: fl(S.faces[fi][0]) for fi in range(len(S.faces))}
t = (N(2), N(2), N(2))                                   # the column translation (cube edge 2 along each axis)
S0 = Tile(S, I3, (N(0),) * 3)
col = {k: Tile(S, I3, mul(N(k), t)) for k in (-2, -1, 1, 2)}
anchors = S.anchors
k_ = S.K
cube = [vN(p) for p in itertools.product((1, -1), repeat=3)]


def step_column():
    say('--- 1. the column C = union of S + k(2,2,2)')
    chk('S = cube [-1,1]^3 + K: corners = {cube corner + K corner} hull (Solid construction)', len(S.V) == 15)
    chk('K corners are sqrt2/3 (-2,1,1), sqrt2/3 (1,1,-2), sqrt2/3 (1,-2,1) (side 2 = cube edge, in the plane x+y+z = 0)',
        sorted(fl(k) for k in k_) == sorted(fl(mul(N.sqrt_rational(2) / 3, vN(v))) for v in [(-2, 1, 1), (1, 1, -2), (1, -2, 1)]))
    V = vol(S.faces)
    chk('volume of S = 14 + 12 sqrt2 (exact)', V == N(14) + N(12) * N.sqrt_rational(2), str(V))
    # neck: face 9 of S (x+y+z = 3) equals face 3 of S + t
    f9 = sorted(S.faces[9][2], key=fl)
    f3t = sorted((add(x, t) for x in S.faces[3][2]), key=fl)
    chk('neck: face 9 of S (on x+y+z = 3) = face 3 of S+(2,2,2) (the same triangle K + (1,1,1))', f9 == f3t
        and f9 == sorted((add(k, (N(1),) * 3) for k in k_), key=fl))
    hts = sorted({dot(x, (N(1),) * 3) for x in S.V}, key=float)
    chk('S lies in the slab -3 <= x+y+z <= 3 and meets x+y+z = +-3 only in its triangles: the tiles of a column meet only at necks',
        hts[0] == -3 and hts[-1] == 3 and sum(1 for x in S.V if dot(x, (N(1),) * 3) == 3) == 3)
    # dihedral angles at the neck edges inside the column: 125.26 (S) + 144.74 (S+t) = 270: a 90-degree groove outside
    say('  neck edges: S has 125.26 deg (face 9 with the hexagons 4, 5, 10), S+t has 144.74 deg (face 3 with the squares 1, 2, 7):')
    groove = True
    for a, b in zip(S.faces[9][2], S.faces[9][2][1:] + S.faces[9][2][:1]):
        fa = [f for f in S.E[frozenset((a, b))] if f != 9][0]
        a2, b2 = sub(a, t), sub(b, t)
        fb = [f for f in S.E[frozenset((a2, b2))] if f != 3][0]
        n1 = S.faces[fa][0]
        n2 = S.faces[fb][0]
        d = dot(n1, n2)
        groove &= (d == 0)
        say(f'    neck edge {fl(a)}-{fl(b)}: outer faces {fa} (normal {FN[fa]}) of S and {fb} (normal {FN[fb]}) of S+t; '
            f'normals perpendicular: {d == 0}')
    chk('every neck edge is a 90-degree groove of the column (outer face normals perpendicular, exact)', groove)
    # non-convex: the midpoint of the centre of face 10 of S and of face 10 of S+t is not in C
    wit = None
    for v in S.V:
        for w in S.V:
            m = mul(N(Fr(1, 2)), add(v, add(w, t)))
            if all(not inside(T, m, strict=False) for T in [S0] + list(col.values())):
                wit = (v, add(w, t), m)
                break
        if wit:
            break
    chk('C is not convex: a corner of S and a corner of S+t have their midpoint outside every tile of the column (exact)',
        wit is not None, wit and tuple(tuple(str(c) for c in p) for p in wit))
    # cross-sections: slice of S at height x+y+z = c is (slice of the cube) + K, since K lies in the plane x+y+z = 0
    say('  cross-sections (x+y+z = c, local height a = c mod 6 in [-3,3]): cube slice P_a + K; P_a is a point at a = +-3, a triangle')
    say('  like K for 1 <= a <= 3, a hexagon for |a| <= 1, a triangle like -K for -3 <= a <= -1; at a = 3 (neck) the section is K.')
    say('  Every section is a hexagon or triangle with sides in the three directions of K (the face diagonals of the cube).')
    say('  Lateral faces: hexagons 10, 5, 4 (normals x, y, z; local heights -1..3), squares 0, 6, 8 (normals -x, -y, -z; -3..1),')
    say('  squares 1, 2, 7 (normals -(1,1,0)/sqrt2 types; -3..-1). No lateral face is parallel to the axis (every normal has')
    say('  a non-zero component along (1,1,1)).')
    chk('no lateral face normal is perpendicular to (1,1,1)', all(dot(S.faces[fi][0], (N(1),) * 3) != 0 for fi in range(11)))
    R['column'] = dict(volume='14 + 12 sqrt2', groove=groove, convex=False)


# ---------------------------------------------------------------------------------------------------------------------------
# 2. SEMI-ANCHOR faces 1, 2, 7 (squares of side 2; edges 135, 90, 135, 144.74). Lemma: if three edges of a square face f are not
#    face-capable (two opposite edges E1, E2 and a third edge E3) and the square has side s, then f is covered from the other side
#    by exactly one face, a square of side s lying exactly on f, provided (i) every face of S of minimal width < s is an anchor
#    face (cannot meet f, A1) and (ii) every face with a 90-degree corner and minimal width >= s other than the squares of side s
#    crosses E1 or E2 when its 90-degree corner sits at the corner E1/E3 with its edges along E1 and E3.
#    Proof (README): at a generic point of an open non-face-capable edge no covering face has it in its relative interior, so the
#    covering faces there have an edge on that line; at the corner c = E1 n E3 the covering faces' corners sum to 90 degrees, so
#    one face has a 90-degree corner at c with edges along E1 and E3; a square of side s there is f itself; (ii) excludes others.
# ---------------------------------------------------------------------------------------------------------------------------
def step_diag():
    say('--- 2. neighbours across the squares 1, 2, 7 (semi-anchors: edges 135, 90, 135, 144.74; only the 90 is face-capable)')
    fcap = S.fcap
    W2 = {fi: minwidth2(S, fi) for fi in range(len(S.faces))}
    sq = [fi for fi in range(len(S.faces)) if len(S.faces[fi][2]) == 4]
    chk('the squares are faces 0, 1, 2, 6, 7, 8, all of side 2 (minimal width^2 = 4)', sq == [0, 1, 2, 6, 7, 8] and all(W2[f] == 4 for f in sq))
    narrow = [fi for fi in range(len(S.faces)) if (W2[fi] - 4).sign() < 0]
    chk('(i) every face narrower than 2 is an anchor face (the triangles 3, 9)', sorted(narrow) == sorted(anchors), narrow)
    hexes = [fi for fi in range(len(S.faces)) if len(S.faces[fi][2]) == 6]
    # (ii) a hexagon with a 90-degree corner c, edges along E1 (from c) and E3: its next corner after the E3-edge (length 2) lies
    #     on the line of E2, and the following edge turns by 45 degrees, away from f (outward over E2) or back into f: check exactly
    #     that each hexagon's corner angles are 90 or 135 and that after a side 2 from a 90 corner the next corner is 135.
    ok2 = True
    for fi in hexes:
        ring = S.faces[fi][2]
        n = len(ring)
        for i in range(n):
            a, b, c = ring[i - 1], ring[i], ring[(i + 1) % n]
            u, v = sub(a, b), sub(c, b)
            if dot(u, v) == 0:                       # 90-degree corner at b
                for nb in (a, c):
                    L2 = dot(sub(nb, b), sub(nb, b))
                    nxt = ring[(ring.index(nb) + (1 if nb == c else -1)) % n]
                    w1, w2 = sub(b, nb), sub(nxt, nb)
                    cos2 = dot(w1, w2) * dot(w1, w2) / (dot(w1, w1) * dot(w2, w2))
                    ok2 &= (L2 == 4 and cos2 == Fr(1, 2) and dot(w1, w2).sign() < 0)
    chk('(ii) in each hexagon (4, 5, 10) every side from a 90-degree corner has length 2 and ends at a 135-degree corner: '
        'placed at the corner E1/E3 of a square face f, the hexagon reaches the line of E2 and its interior then contains points '
        'of the open edge E2 (the 135-degree turn keeps a wedge of it on both sides of that line)', ok2)
    cand_all = {}
    for fi in (1, 2, 7):
        ring = S.faces[fi][2]
        eds = [frozenset((a, b)) for a, b in zip(ring, ring[1:] + ring[:1])]
        cls = [S.deg(S.edge_class[e]) for e in eds]
        nfc = [S.edge_class[e] not in fcap for e in eds]
        chk(f'face {fi}: edge angles {[round(x, 2) for x in cls]}; exactly one face-capable edge (the 90)', sum(nfc) == 3)
        neck = [e for e in eds if abs(S.deg(S.edge_class[e]) - 144.7356) < 1e-3][0]
        cs = []
        nmaps = nrej = 0
        for fj in sq:
            for g in face_maps(S, fi, fj):
                nmaps += 1
                tt = sub(S.cen[fi], mv(g, S.cen[fj]))
                X = Tile(S, g, tt)
                # angle of X along each edge of f
                why = None
                for e in eds:
                    a, b = tuple(e)
                    pa = [x for x in S.V if add(mv(g, x), tt) == a][0]
                    pb = [x for x in S.V if add(mv(g, x), tt) == b][0]
                    kX = S.edge_class[frozenset((pa, pb))]
                    if e == neck:
                        if abs(S.deg(kX) - 90) > 1e-9:
                            why = f'angle {S.deg(kX):.2f} at the neck edge (125.26 + 144.74 there leave 90)'
                    elif not in_config(S, S.edge_class[e], kX):
                        why = f'angles {S.deg(S.edge_class[e]):.2f} + {S.deg(kX):.2f} in no configuration'
                    if why:
                        break
                if why is None:
                    for T in [S0] + list(col.values()):
                        ov, pt = overlap(T, X)
                        if ov:
                            why = f'overlaps a column tile at {tuple(str(c) for c in pt)}'
                            break
                if why:
                    nrej += 1
                    continue
                cs.append((fj, g, tt, X, gdet(g)))
        uniq = {}
        for c in cs:
            uniq.setdefault(c[3].key, c)
        cand_all[fi] = list(uniq.values())
        say(f'  face {fi}: square placements {nmaps}, rejected (angle or overlap with the column) {nrej}, distinct survivors {len(cand_all[fi])}')
        for fj, g, tt, X, _ in cand_all[fi]:
            det = dot(tuple(g[i][0] for i in range(3)), cross(tuple(g[i][1] for i in range(3)), tuple(g[i][2] for i in range(3))))
            gu = mv(g, (N(1),) * 3)
            say(f'    survivor: its face {fj} on face {fi}; det {det}; image of the axis (1,1,1) -> {tuple(str(c) for c in gu)}; '
                f'translation {tuple(str(c) for c in tt)}')
    R['diag'] = {fi: len(v) for fi, v in cand_all.items()}
    return cand_all


def anchor_cands():
    """faces 3, 9: the column rule (t3_caps_forced: one candidate each, the translate by -t / +t)"""
    out = {}
    for fi, fj in ((9, 3), (3, 9)):
        cs = []
        for g in face_maps(S, fi, fj):
            tt = sub(S.cen[fi], mv(g, S.cen[fj]))
            okE = True
            for a, b in zip(S.faces[fi][2], S.faces[fi][2][1:] + S.faces[fi][2][:1]):
                pa = [x for x in S.V if add(mv(g, x), tt) == a][0]
                pb = [x for x in S.V if add(mv(g, x), tt) == b][0]
                okE &= in_config(S, S.edge_class[frozenset((a, b))], S.edge_class[frozenset((pa, pb))])
            X = Tile(S, g, tt)
            if okE and not overlap(S0, X)[0]:
                cs.append((fj, g, tt, X, gdet(g)))
        u = {}
        for c in cs:
            u.setdefault(c[3].key, c)
        out[fi] = list(u.values())
        for c in out[fi]:
            say(f'  across face {fi}: face {c[0]}, det {c[4]}, A = {[[str(x) for x in r] for r in c[1]]}, t = {tuple(str(x) for x in c[2])}')
    chk('faces 9 and 3: one candidate each, the translates S + (2,2,2) and S - (2,2,2) (the map is a symmetry of S times the translation)',
        len(out[9]) == 1 and len(out[3]) == 1 and out[9][0][3].key == Tile(S, I3, t).key
        and out[3][0][3].key == Tile(S, I3, mul(N(-1), t)).key)
    return out


def column_clash(cand_diag, K=8):
    """a neighbour Y = gS + tt brings its whole column Y + k g(t) (the column rule holds at every tile). Remove a candidate if
    some tile of its column shares an exact interior point with some tile S + j t of the column of S (|j|, |k| <= K)."""
    say(f'--- 3a. whole columns: a candidate across a square 1, 2, 7 dies if its column meets the column of S (|j|, |k| <= {K})')
    left = {}
    for fi, cs in cand_diag.items():
        keep = []
        for c in cs:
            fj, g, tt, X, d = c
            gt = mv(g, t)
            hit = None
            for k in range(-K, K + 1):
                Yk = Tile(S, g, add(tt, mul(N(k), gt)))
                for j in range(-K, K + 1):
                    if j == 0 and k == 0:
                        continue
                    Xj = Tile(S, I3, mul(N(j), t))
                    if dot(sub(Yk.c, Xj.c), sub(Yk.c, Xj.c)) > 4 * 64:
                        continue
                    ov, pt = overlap(Xj, Yk)
                    if ov:
                        hit = (j, k, tuple(str(x) for x in pt))
                        break
                if hit:
                    break
            say(f'  face {fi}, candidate (its face {fj}, det {d}, axis -> {tuple(str(x) for x in mv(g, (N(1),) * 3))}): '
                + (f'column tile k = {hit[1]} meets S + {hit[0]} t at the exact point {hit[2]}: REMOVED' if hit else 'no clash'))
            if not hit:
                keep.append(c)
        left[fi] = keep
    R['column_clash'] = {fi: len(v) for fi, v in left.items()}
    return left


def step_patch(cand_diag, radius=float(os.environ.get('R9_RADIUS', '1.0')), cap=int(os.environ.get('R9_CAP', '4000'))):
    say(f'--- 3. joint choice and exhaustive search (radius {radius} diameters, node cap {cap})')
    cand = dict(anchor_cands())
    cand.update(cand_diag)
    open_f = [1, 2, 7]
    bad = {}
    for f1, f2 in itertools.combinations(open_f, 2):
        for i1, c1 in enumerate(cand[f1]):
            for i2, c2 in enumerate(cand[f2]):
                ov, pt = overlap(c1[3], c2[3])
                if ov:
                    bad[(f1, i1, f2, i2)] = tuple(str(x) for x in pt)
    alive = [ch for ch in itertools.product(*[range(len(cand[f])) for f in open_f])
             if not any((open_f[a], ch[a], open_f[b], ch[b]) in bad for a, b in itertools.combinations(range(3), 2))]
    say(f'  (C) joint choices across faces 1, 2, 7: {27}, overlapping pairs (exact) {len(bad)}, choices left {len(alive)}: {alive}')
    for k, v in bad.items():
        say(f'    overlap: face {k[0]} candidate {k[1]} with face {k[2]} candidate {k[3]} at {v}')
    diam2 = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
    R2 = diam2 * N(Fr(radius).limit_denominator(100)) * N(Fr(radius).limit_denominator(100))
    res = search(S, 'row 9', cand, S0, R2, node_cap=cap)
    R['patch'] = dict(joint_left=len(alive), alive=alive, search=res, radius=radius)
    return cand, alive, res


SQ2 = None


def Mz(z):
    """position of the near-tiling site z in Z^3: 2z + sqrt2 * (projection of z on the plane x+y+z = 0)"""
    s = N.sqrt_rational(2)
    zz = vN(z)
    m = sum(zz, N(0)) / 3
    return tuple(N(2) * zz[i] + s * (zz[i] - m) for i in range(3))


def site_tile(z):
    """near-tiling: S + Mz if sum z = 0 mod 3, -S + Mz if sum z = 1 mod 3, the cube Q + Mz if sum z = 2 mod 3"""
    r = sum(z) % 3
    if r == 0:
        return 'S', Tile(S, I3, Mz(z))
    if r == 1:
        return '-S', Tile(S, [[N(-1 if i == j else 0) for j in range(3)] for i in range(3)], Mz(z))
    return 'cube', None


def cube_tile(b):
    class Tq:
        pass
    T = Tq()
    T.Vx = [add(p, b) for p in cube]
    T.H = [(tuple(N(int(i == j) * s) for j in range(3)), N(1) + N(s) * b[i]) for i in range(3) for s in (1, -1)]
    T.c = b
    T.Hf = [(np.array(fl(n)), float(h)) for n, h in T.H]
    T.key = tuple(sorted(tuple(round(float(c), 9) for c in p) for p in T.Vx))
    return T


def edges_of(T):
    """edges as vertex pairs: two vertices on a common line of two facet planes"""
    out = []
    for a, b in itertools.combinations(T.Vx, 2):
        on = [i for i, (n, h) in enumerate(T.H) if dot(n, a) == h and dot(n, b) == h]
        if len(on) >= 2:
            out.append((a, b))
    return out


def separated(A, B):
    """exact: a plane with A on one closed side and B on the other (facet planes first, then edge-edge planes)"""
    for (P, Q) in ((A, B), (B, A)):
        for n, h in P.H:
            if all((dot(n, v) - h).sign() >= 0 for v in Q.Vx):
                return True
    for a1, a2 in edges_of(A):
        for b1, b2 in edges_of(B):
            n = cross(sub(a2, a1), sub(b2, b1))
            if all(x == 0 for x in n):
                continue
            h = dot(n, a1)
            sa = {(dot(n, v) - h).sign() for v in A.Vx} - {0}
            sb = {(dot(n, v) - h).sign() for v in B.Vx} - {0}
            if len(sa) <= 1 and len(sb) <= 1 and not (sa & sb):
                return True
    return False


def step_hole(rules):
    say('--- 4. the forced patch and the cube hole')
    # forced patch: apply the rules (faces 1, 2, 7, 3, 9) from S outward
    tiles = {S0.key: S0}
    todo = [S0]
    R2 = N(14 * 14)
    while todo:
        P = todo.pop()
        for fi, (g, tt) in rules.items():
            X = Tile(S, mm(P.A, g), add(mv(P.A, tt), P.b))
            if X.key in tiles or (dot(X.c, X.c) - R2).sign() > 0:
                continue
            tiles[X.key] = X
            todo.append(X)
    say(f'  forced patch within radius 14 of the centre of S: {len(tiles)} tiles')
    # every forced tile is a near-tiling tile S + Mz (sum z = 0) or -S + Mz (sum z = 1), and every such tile near S is forced
    near = {}
    for z in itertools.product(range(-5, 6), repeat=3):
        kind, T = site_tile(z)
        if T is not None:
            near[T.key] = (z, kind)
    allin = all(k in near for k, T in tiles.items() if (dot(T.c, T.c) - N(100)).sign() < 0)
    chk('every forced tile with centre within 10 is a tile S + Mz (sum z = 0 mod 3) or -S + Mz (sum z = 1 mod 3), Mz = 2z + sqrt2 (z - (sum z/3)(1,1,1))', allin)
    inner = [k for k, (z, kind) in near.items() if (dot(Mz(z), Mz(z)) - N(100)).sign() < 0]
    chk('every such tile with |Mz| < 10 is forced', all(k in tiles for k in inner), f'{len(inner)} tiles')
    # the hole: the cube Q + Mz0, z0 = (-1, 0, 0) (sum = 2 mod 3)
    z0 = (-1, 0, 0)
    H = cube_tile(Mz(z0))
    say(f'  hole: the cube [-1,1]^3 + Mz0, z0 = {z0}, Mz0 = {tuple(str(c) for c in Mz(z0))}')
    enc = []
    for n, h in H.H:
        corners = [v for v in H.Vx if dot(n, v) == h]
        assert len(corners) == 4
        found = None
        for k, T in tiles.items():
            if all((dot(n, v) - h).sign() >= 0 for v in T.Vx) and all(all((dot(m, c) - hh).sign() <= 0 for m, hh in T.H) for c in corners):
                found = (near[k], T)
                break
        enc.append(found)
        say(f'    face of the hole with outward normal {fl(n)}: ' + (f'lies inside a face of the forced tile {found[0][1]} + M{found[0][0]}, '
                                                                     f'which lies outside the hole' if found else 'NOT ENCLOSED'))
    ok = all(enc)
    chk('each of the six faces of the hole lies inside a face of a forced tile lying on the far side of that face (exact)', ok)
    chk('volume of S (14 + 12 sqrt2) > volume of the hole (8)', (vol(S.faces) - 8).sign() > 0)
    R['hole'] = dict(z0=z0, enclosed=ok, patch=len(tiles))
    return ok


def step_near_tiling():
    say('--- 5. control: S, -S and the cube tile space together (the near-tiling, exact)')
    det = N(2) * (N(2) + N.sqrt_rational(2)) * (N(2) + N.sqrt_rational(2))
    tot = N(2) * vol(S.faces) + N(8)
    chk('volume: 2 vol(S) + 8 = 3 det M (one S, one -S, one cube per period cell of the lattice M{z : sum z = 0 mod 3})',
        tot == N(3) * det, f'{tot} = 3 x {det}')
    reps = {'S': (0, 0, 0), '-S': (1, 0, 0), 'cube': (-1, 0, 0)}

    def mk(z):
        kind, T = site_tile(z)
        return kind, (T if T is not None else cube_tile(Mz(z)))
    allsep = True
    npairs = 0
    for kind, z in reps.items():
        _, A = mk(z)
        for w in itertools.product(range(-6, 7), repeat=3):
            if w == (0, 0, 0):
                continue
            zz = tuple(a + b for a, b in zip(z, w))
            _, B = mk(zz)
            if (dot(sub(A.c, B.c), sub(A.c, B.c)) - N(144)).sign() > 0:
                continue
            npairs += 1
            if not separated(A, B):
                allsep = False
                say(f'    NOT SEPARATED: {kind} at {z} and site {zz}')
    chk(f'each representative tile is separated from every other tile within centre distance 12 by an exact plane ({npairs} pairs)', allsep)
    D = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
    chk('centre distance 12 exceeds twice the diameter (12^2 > 4 diam^2), so farther tiles cannot meet; every tile centre is within 1 of its site Mz (checked), and |Mw| >= 2|w|, so every site w with centre distance <= 12 lies in the box |w_i| <= 6', (N(144) - 4 * D).sign() > 0 and all((dot(sub(mk(z)[1].c, Mz(z)), sub(mk(z)[1].c, Mz(z))) - 1).sign() < 0 for z in reps.values()), str(D))
    R['near_tiling'] = dict(volume_ok=tot == N(3) * det, separated=allsep, pairs=npairs)


def step_controls():
    say('--- 6. controls')
    Sc = stage1('cube', 'control: the cube, the three-cap of row 9 at cap size zero (cube + 0 K); its column, the cubes along a '
                'body diagonal, tiles space (the cube lattice 2Z^3 is the union of the columns z + Z(1,1,1))', S=Solid(pts=cube, name='cube'))
    semi = []
    for fi, (nn, h, ring) in enumerate(Sc.faces):
        eds = [frozenset((a, b)) for a, b in zip(ring, ring[1:] + ring[:1])]
        if sum(Sc.edge_class[e] not in Sc.fcap for e in eds) >= 3:
            semi.append(fi)
    chk('cube (tiles): no anchor face and no semi-anchor face, so the method forces nothing and cannot exclude it',
        not Sc.anchors and not semi)
    S8 = stage1(8, 'control: row 8 (fills space in no arrangement, 29 Dec, by the length balance)')
    r8 = stage2(S8, 'row 8')
    chk('row 8 (non-tiler): excluded by the same face step (no neighbour across its anchor faces)', r8['status'] == 'excluded')
    R['controls'] = dict(cube='not excluded (nothing forced)', row8=r8['status'])


def gdet(g):
    return dot(tuple(g[i][0] for i in range(3)), cross(tuple(g[i][1] for i in range(3)), tuple(g[i][2] for i in range(3))))


if __name__ == '__main__':
    if STEP in ('column', 'all'):
        step_column()
    if STEP in ('diag', 'patch', 'hole', 'all'):
        cd = step_diag()
    if STEP in ('patch', 'hole', 'all'):
        cd = column_clash(cd)
        chk('across each square 1, 2, 7 exactly one neighbour is left (the aligned copy of -S)', all(len(v) == 1 for v in cd.values()))
    if STEP in ('patch', 'all'):
        step_patch(cd)
    if STEP in ('hole', 'all'):
        rules = {fi: (c[0][1], c[0][2]) for fi, c in anchor_cands().items()}
        rules.update({fi: (c[0][1], c[0][2]) for fi, c in cd.items()})
        step_hole(rules)
    if STEP in ('near', 'all'):
        step_near_tiling()
    if STEP in ('controls', 'all'):
        step_controls()
    say('RESULT ' + json.dumps(R, default=str))
    say('FINAL ' + ('ok' if not FAILS else 'FAIL ' + str(FAILS)))
    if STEP == 'all':
        verdict = ('DOES NOT FILL SPACE' if (not FAILS and R.get('hole', {}).get('enclosed')) else 'OPEN')
        R['verdict'] = verdict
        say('VERDICT row 9: ' + verdict + (' (the forced tiles enclose a cube hole of volume 8 < vol S; no tile fits in it)'
                                           if verdict.startswith('DOES') else ''))
        json.dump(R, open(os.path.join(OUT, 't3_row9_columns.json'), 'w'), indent=1, default=str)
