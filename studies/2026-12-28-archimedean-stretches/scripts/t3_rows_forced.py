"""Rows 13, 53 (and 10, 11) by forced patches (30 Dec 2026; with Claude (Anthropic)). README section
"ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)".
Reuses the exact machinery of t3_caps_forced.py (solid, faces, dihedral classes, configurations, face maps, exact overlap).
Exact arithmetic decides everything (mq.py numbers); floats only propose (interior points, which are then checked exactly,
and a coarse prefilter that can only skip a check, never cause an exclusion).
Usage: python t3_rows_forced.py RESULTS STEP ROW   (STEP = info | rules | patch | ...; see __main__)
"""
import sys, os, json, itertools, math, time
from fractions import Fraction as Fr

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
STEP = sys.argv[2] if len(sys.argv) > 2 else 'info'
ROWARG = sys.argv[3] if len(sys.argv) > 3 else '13'
_src = open(os.path.join(HERE, 't3_caps_forced.py')).read().split("\nif __name__ == '__main__':")[0]
_src = _src.replace("LOG = open(os.path.join(OUT, 't3_caps_forced.log'), 'w')",
                    "LOG = open(os.path.join(OUT, 't3_rows_forced-' + ROWARG + '-' + STEP + '.log'), 'w')")
_src = _src.replace("OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'", "")
exec(compile(_src, 't3_caps_forced.py', 'exec'))     # defines N, Solid, Tile, stage1, face_maps, overlap, say, chk, FAILS, ...

T0 = time.time()
R = {}


# --------------------------------------------------------------------------------------------------------------------------
# configurations: a pair of classes at a common edge segment must occur together in one configuration (360, or 180 beside
# the face of a third tile); an edge lying inside a face of another tile must be face-capable.
# --------------------------------------------------------------------------------------------------------------------------
def pair_ok(S, k1, k2):
    i1, i2 = S.classes.index(k1), S.classes.index(k2)
    for half, counts, ok in S.confs:
        c = list(counts)
        c[i1] -= 1
        c[i2] -= 1
        if min(c) >= 0:
            return True
    return False


def gdet(g):
    return dot(tuple(g[i][0] for i in range(3)), cross(tuple(g[i][1] for i in range(3)), tuple(g[i][2] for i in range(3))))


class WTile(Tile):
    """a tile with its faces in world coordinates (ring, outward normal, offset, class of each ring edge)"""
    def __init__(self, S, A, b):
        Tile.__init__(self, S, A, b)
        self.F = []
        for nn, h, ring in S.faces:
            rw = [add(mv(A, x), b) for x in ring]
            cl = [S.edge_class[frozenset((x, y))] for x, y in zip(ring, ring[1:] + ring[:1])]
            n2 = mv(A, nn)
            self.F.append((n2, h + dot(n2, b), rw, cl))
        self.Ff = [(np.array(fl(n)), float(h), [np.array(fl(p)) for p in rw]) for n, h, rw, cl in self.F]
        self.cf = np.array(fl(self.c))


def mk(S, A, b):
    return WTile(S, A, b)


def _ps(p):
    return '(' + ', '.join(str(x) for x in p) + ')'


def _cr2(o, a, b):
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])


def frame(n, ring):
    u = sub(ring[1], ring[0])
    w = cross(n, u)
    return u, w


def to2(p, u, w):
    return (dot(p, u), dot(p, w))


def seg_meets_open_poly(a, b, P):
    """open segment ab meets the open convex polygon P (2D exact, P counter-clockwise or clockwise)"""
    s = _cr2(P[0], P[1], P[2]).sign()
    lo, hi = N(0), N(1)
    for p, q in zip(P, P[1:] + P[:1]):
        fa = _cr2(p, q, a) * s
        fb = _cr2(p, q, b) * s
        # need fa + t (fb - fa) > 0
        d = fb - fa
        if d.sign() == 0:
            if fa.sign() <= 0:
                return False
            continue
        t0 = (N(0) - fa) / d
        if d.sign() > 0:
            if (t0 - lo).sign() > 0:
                lo = t0
        else:
            if (t0 - hi).sign() < 0:
                hi = t0
        if (hi - lo).sign() <= 0:
            return False
    return (hi - lo).sign() > 0


def polys_overlap(P, Q):
    """convex polygons (2D exact) have interiors in common: no edge line of either separates them (weakly)"""
    for A, B in ((P, Q), (Q, P)):
        s = _cr2(A[0], A[1], A[2]).sign()
        for p, q in zip(A, A[1:] + A[:1]):
            if all((_cr2(p, q, x) * s).sign() <= 0 for x in B):
                return False
    return True


def collinear_overlap(a, b, c, d):
    """3D segments ab and cd lie on one line and share a segment of positive length"""
    ab = sub(b, a)
    if any(x != 0 for x in cross(ab, sub(c, a))) or any(x != 0 for x in cross(ab, sub(d, a))):
        return False
    L = dot(ab, ab)
    tc, td = dot(sub(c, a), ab) / L, dot(sub(d, a), ab) / L
    lo, hi = min(tc, td), max(tc, td)
    return (min(hi, N(1)) - max(lo, N(0))).sign() > 0


def contact_ok(S, T1, T2, why=False):
    """local consistency of two tiles with disjoint interiors (exact): (i) an edge of one lying in a face plane of the other and
    meeting the relative interior of that face must be face-capable; (ii) collinear edges sharing a segment must occur together in
    one configuration. Float prefilter only selects candidate pairs (tolerance 1e-6); every failure is decided exactly."""
    for A_, B_ in ((T1, T2), (T2, T1)):
        for (n, h, rw, cl), (nf, hf, rwf) in zip(B_.F, B_.Ff):
            P2 = None
            for (n1, h1, rw1, cl1), (_, _, rwf1) in zip(A_.F, A_.Ff):
                for j in range(len(rw1)):
                    if cl1[j] in S.fcap:
                        continue
                    pa, pb = rwf1[j], rwf1[(j + 1) % len(rw1)]
                    if abs(nf @ pa - hf) > 1e-6 * np.linalg.norm(nf) or abs(nf @ pb - hf) > 1e-6 * np.linalg.norm(nf):
                        continue
                    a, b = rw1[j], rw1[(j + 1) % len(rw1)]
                    if dot(n, a) != h or dot(n, b) != h:
                        continue
                    if P2 is None:
                        u, w = frame(n, rw)
                        P2 = [to2(p, u, w) for p in rw]
                    if seg_meets_open_poly(to2(a, u, w), to2(b, u, w), P2):
                        return (False, f'edge {_ps(a)}-{_ps(b)} of class {S.deg(cl1[j]):.2f} (not face-capable) meets the relative interior of the face with corners {[_ps(p) for p in rw]} of the other tile') if why else False
    for (n1, h1, rw1, cl1), (_, _, rwf1) in zip(T1.F, T1.Ff):
        for (n2, h2, rw2, cl2), (_, _, rwf2) in zip(T2.F, T2.Ff):
            for i in range(len(rw1)):
                a, b = rwf1[i], rwf1[(i + 1) % len(rw1)]
                ab = b - a
                for j in range(len(rw2)):
                    c, d = rwf2[j], rwf2[(j + 1) % len(rw2)]
                    if np.linalg.norm(np.cross(ab, c - a)) > 1e-6 or np.linalg.norm(np.cross(ab, d - a)) > 1e-6:
                        continue
                    if pair_ok(S, cl1[i], cl2[j]):
                        continue
                    if collinear_overlap(rw1[i], rw1[(i + 1) % len(rw1)], rw2[j], rw2[(j + 1) % len(rw2)]):
                        return (False, f'collinear edges {_ps(rw1[i])}-{_ps(rw1[(i + 1) % len(rw1)])} (class {S.deg(cl1[i]):.2f}) and {_ps(rw2[j])}-{_ps(rw2[(j + 1) % len(rw2)])} (class {S.deg(cl2[j]):.2f}) share a segment; the two classes are in no configuration') if why else False
    return (True, '') if why else True


# --------------------------------------------------------------------------------------------------------------------------
# CORNER LEMMA. Let f be a face of S and c a corner of f at which both edges E1, E2 of f are NOT face-capable; alpha the corner
# angle. Suppose every face that can touch f has all its corner angles >= alpha. Then exactly one face of another tile touches f
# near c; it has a corner at c of angle alpha with its two sides along E1 and E2 (the neighbour "at corner c of f").
# Proof. (a) at a generic point of open E1 or E2 no face of another tile has the point in its relative interior (the edge would lie
# inside a face; its class is in no 180-configuration); so near such a point the touching faces have an edge on that line.
# (b) a touching face containing c in its relative interior, or in the relative interior of one of its sides, contains points of
# open E1 or E2 in its relative interior (alpha < 180), so c is a corner of every touching face containing c, and no such face
# crosses the rays E1, E2 (it would contain points of open E1 or E2 in its relative interior): the corners at c tile the angle
# alpha. Each is >= alpha, so there is exactly one, equal to alpha, with sides along E1 and E2. (c) An anchor face touching f
# contains f (A1); this is excluded exactly by area or width where stated. The neighbour is then one of finitely many rigid
# placements: a face fj of a copy, a corner cj of fj of angle alpha, its two sides on the rays E1, E2 (two ways), outward
# normals opposite.
# --------------------------------------------------------------------------------------------------------------------------
def scos(S_, a, b):
    """signed cos^2 key of the angle between vectors a, b: (cos^2, sign)"""
    d = dot(a, b)
    return (d * d / (dot(a, a) * dot(b, b)), d.sign())


def cos_ge(k1, k2):
    """cos(angle1) >= cos(angle2), exact on (cos^2, sign) keys (i.e. angle1 <= angle2)"""
    c1, s1 = k1
    c2, s2 = k2
    v1 = c1 * s1
    v2 = c2 * s2
    return (v1 - v2).sign() >= 0       # cos^2 * sign is monotone in cos


def corners_of(S, fi):
    ring = S.faces[fi][2]
    k = len(ring)
    out = []
    for ci in range(k):
        c, p1, p2 = ring[ci], ring[(ci + 1) % k], ring[ci - 1]
        e1, e2 = frozenset((c, p1)), frozenset((c, p2))
        out.append(dict(ci=ci, c=c, p1=p1, p2=p2, k1=S.edge_class[e1], k2=S.edge_class[e2],
                        ang=scos(S, sub(p1, c), sub(p2, c))))
    return out


def touchable(S, fi):
    """faces of a copy that can touch face fi (non-anchor fi): non-anchor faces; anchors only if they could contain fi"""
    A2 = {fj: area2(S, fj) for fj in range(len(S.faces))}
    W2 = {fj: minwidth2(S, fj) for fj in range(len(S.faces))}
    out, anc_bad = [], []
    for fj in range(len(S.faces)):
        if fj in S.anchors:
            if (A2[fj] - A2[fi]).sign() >= 0 and (W2[fj] - W2[fi]).sign() >= 0:
                anc_bad.append(fj)
            continue
        out.append(fj)
    return out, anc_bad


def corner_lemma_faces(S):
    """(fi, ci) pairs to which the corner lemma applies (exactly checked hypotheses)"""
    res = []
    for fi in range(len(S.faces)):
        if fi in S.anchors:
            continue
        T, bad = touchable(S, fi)
        for cc in corners_of(S, fi):
            if cc['k1'] in S.fcap or cc['k2'] in S.fcap:
                continue
            if bad:
                say(f'  face {fi} corner {cc["ci"]}: an anchor face could contain it ({bad}); lemma not used')
                continue
            ok = all(cos_ge(cc['ang'], c2['ang']) for fj in T for c2 in corners_of(S, fj))
            if ok:
                res.append((fi, cc['ci']))
            else:
                say(f'  face {fi} corner {cc["ci"]}: some touchable face has a smaller corner; lemma not used')
    return res


def corner_cands(S, fi, ci, S0, extra=()):
    cc = corners_of(S, fi)[ci]
    c, v1, v2 = cc['c'], sub(cc['p1'], cc['c']), sub(cc['p2'], cc['c'])
    nf = S.faces[fi][0]
    T, _ = touchable(S, fi)
    out, nmaps, nrej = [], 0, {}
    for fj in T:
        for c2 in corners_of(S, fj):
            if c2['ang'] != cc['ang']:
                continue
            q, q1, q2 = c2['c'], sub(c2['p1'], c2['c']), sub(c2['p2'], c2['c'])
            for u1, u2 in ((q1, q2), (q2, q1)):
                a = mul(N.sqrt_rational((dot(u1, u1) / dot(v1, v1)).q()), v1)
                b = mul(N.sqrt_rational((dot(u2, u2) / dot(v2, v2)).q()), v2)
                src = minv(mat_cols(u1, u2, cross(u1, u2)))
                for d in (1, -1):
                    g = mm(mat_cols(a, b, mul(N(d), cross(a, b))), src)
                    gt = [[g[j][i] for j in range(3)] for i in range(3)]
                    if mm(gt, g) != I3:
                        continue
                    if dot(mv(g, S.faces[fj][0]), nf).sign() >= 0:
                        continue
                    nmaps += 1
                    t = sub(c, mv(g, q))
                    X = mk(S, g, t)
                    why = None
                    if overlap(S0, X)[0]:
                        why = 'overlaps S'
                    else:
                        ok, w = contact_ok(S, S0, X, why=True)
                        if not ok:
                            why = w
                    if why is None:
                        for Y in extra:
                            if overlap(Y, X)[0]:
                                why = 'overlaps a forced tile'
                                break
                    if why:
                        nrej[why.split(' (')[0][:40]] = nrej.get(why.split(' (')[0][:40], 0) + 1
                        continue
                    out.append((fj, g, t, X))
    u = {}
    for o in out:
        u.setdefault(o[3].key, o)
    return list(u.values()), nmaps, nrej


def anchor_cands(S, fi, S0):
    """neighbours across an anchor face (t3_caps_forced stage 2 rules (A1), (A2)); then (E) and the contact check"""
    A2 = {fj: area2(S, fj) for fj in range(len(S.faces))}
    W2 = {fj: minwidth2(S, fj) for fj in range(len(S.faces))}
    inner = [fj for fj in range(len(S.faces)) if A2[fj] <= A2[fi] and W2[fj] <= W2[fi]
             and (fj not in S.anchors or face_maps(S, fi, fj))]
    combos = area_combos(S, fi, inner)
    assert combos and all(sum(k.values()) == 1 for k in combos), 'anchor face not resolved'
    out = []
    for fj in [fj for k in combos for fj in k]:
        for g in face_maps(S, fi, fj):
            t = sub(S.cen[fi], mv(g, S.cen[fj]))
            X = mk(S, g, t)
            if overlap(S0, X)[0] or not contact_ok(S, S0, X):
                continue
            out.append((fj, g, t, X))
    u = {}
    for o in out:
        u.setdefault(o[3].key, o)
    return list(u.values())


# --------------------------------------------------------------------------------------------------------------------------
# propagation and exhaustive search over obligations: at every tile P and every obligation o (an anchor face, or a corner of a
# face to which the corner lemma applies) one of the candidate placements for o, moved by P, must be a tile. Two tiles are
# incompatible if they share an exact interior point or fail the contact check.
# --------------------------------------------------------------------------------------------------------------------------
class Patch:
    def __init__(self, S, obl, R2):
        self.S, self.obl, self.R2 = S, obl, R2
        self.diam2 = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
        self.d2f = float(self.diam2)
        self.cache = {}

    def moved(self, P, g, t):
        return mk(self.S, mm(P.A, g), add(mv(P.A, t), P.b))

    def bad(self, X, Y):
        k = (X.key, Y.key) if X.key < Y.key else (Y.key, X.key)
        if k not in self.cache:
            if float(np.sum((X.cf - Y.cf) ** 2)) > self.d2f + 1e-6:
                self.cache[k] = None
            else:
                ov, pt = overlap(X, Y)
                if ov:
                    self.cache[k] = ('overlap', tuple(str(c) for c in pt))
                else:
                    ok, w = contact_ok(self.S, X, Y, why=True)
                    self.cache[k] = None if ok else ('contact', w)
        return self.cache[k]


def propagate(S, obl, S0, R2, cap=3000, log=True):
    """apply every obligation with a single candidate from S outward (within R2); return tiles and the first clash"""
    P = Patch(S, obl, R2)
    rules = {o: c[0] for o, c in obl.items() if len(c) == 1}
    tiles = {S0.key: S0}
    todo = [S0]
    while todo and len(tiles) < cap:
        T = todo.pop(0)
        for o, (fj, g, t, X) in rules.items():
            Xn = P.moved(T, g, t)
            if Xn.key in tiles or (dot(Xn.c, Xn.c) - R2).sign() > 0:
                continue
            tiles[Xn.key] = Xn
            todo.append(Xn)
    tl = list(tiles.values())
    clash = None
    for i in range(len(tl)):
        for j in range(i + 1, len(tl)):
            b = P.bad(tl[i], tl[j])
            if b:
                clash = (tl[i], tl[j], b)
                break
        if clash:
            break
    return tl, clash, P


def search(S, obl, S0, R2, node_cap=20000, time_cap=90, seed=None, explain=False):
    """exhaustive DFS: every placed tile with centre within R2 must meet every obligation; returns ('found', tiles) or
    ('none', None) or ('cap', None)"""
    P = Patch(S, obl, R2)
    placed = dict(seed or {S0.key: S0})
    nodes = [0]
    t0 = time.time()

    def options(T, o):
        out = []
        for fj, g, t, X in obl[o]:
            Xn = P.moved(T, g, t)
            if Xn.key in placed:
                return None
            if not any(P.bad(Xn, Y) for Y in placed.values()):
                out.append(Xn)
        return out

    def rec():
        nodes[0] += 1
        if nodes[0] > node_cap or time.time() - t0 > time_cap:
            raise TimeoutError
        best = None
        for T in list(placed.values()):
            if (dot(T.c, T.c) - R2).sign() > 0:
                continue
            for o in obl:
                op = options(T, o)
                if op is None:
                    continue
                if best is None or len(op) < len(best):
                    best = op
                if not op:
                    if explain:
                        say(f'    node {nodes[0]}, {len(placed)} tiles placed: tile at {tuple(str(x) for x in T.b)} '
                            f'(det {gdet(T.A)}) has no option for obligation {o}:')
                        for fj, g, t, X in obl[o]:
                            Xn = P.moved(T, g, t)
                            for Y in placed.values():
                                b = P.bad(Xn, Y)
                                if b:
                                    say(f'      candidate (its face {fj}, det {gdet(g)}) vs placed tile at '
                                        f'{tuple(str(x) for x in Y.b)} (det {gdet(Y.A)}): {b}')
                                    break
                    return False
        if best is None:
            return True
        for X in best:
            placed[X.key] = X
            if rec():
                return True
            del placed[X.key]
        return False
    try:
        r = rec()
        return ('found' if r else 'none'), (list(placed.values()) if r else None), nodes[0]
    except TimeoutError:
        return 'cap', None, nodes[0]


def solid_for(row):
    if row in ('TO', 'RD'):
        return stage1(row, 'control', S=control_solid(row))
    return stage1(int(row), f'row {row}')


def build_obligations(S, S0, verbose=True):
    obl = {}
    for fi in S.anchors:
        obl[('A', fi)] = anchor_cands(S, fi, S0)
        if verbose:
            say(f'  anchor face {fi}: {len(obl[("A", fi)])} candidates')
    cl = corner_lemma_faces(S)
    for fi, ci in cl:
        cs, nm, nr = corner_cands(S, fi, ci, S0)
        obl[('C', fi, ci)] = cs
        if verbose:
            cc = corners_of(S, fi)[ci]
            say(f'  corner lemma: face {fi} corner {ci} (edges {S.deg(cc["k1"]):.2f}, {S.deg(cc["k2"]):.2f}; angle '
                f'{math.degrees(math.acos(cc["ang"][1] * math.sqrt(float(cc["ang"][0])))):.2f}): placements {nm}, rejected {nr}, '
                f'distinct candidates {len(cs)}')
            for fj, g, t, X in cs:
                say(f'     its face {fj}, det {gdet(g)}, t = {tuple(str(x) for x in t)}')
    return obl




# --------------------------------------------------------------------------------------------------------------------------
# FIRST CORONA: S needs one candidate for each of its own obligations, all pairwise compatible (a tile may serve two
# obligations). If no joint choice exists, S is in no tiling. The smallest unsatisfiable set of obligations is printed with the
# exact reason for every pair of its candidates (an exact interior point, or the edge/face data of the failed contact check).
# --------------------------------------------------------------------------------------------------------------------------
def first_corona(S, obl, S0):
    P = Patch(S, obl, None)
    keys = list(obl)
    C = {o: [X for fj, g, t, X in obl[o]] for o in keys}

    def comp(X, Y):
        return X.key == Y.key or P.bad(X, Y) is None

    def solvable(sub_):
        sub_ = sorted(sub_, key=lambda o: len(C[o]))
        ch = []

        def rec(i):
            if i == len(sub_):
                return True
            for X in C[sub_[i]]:
                if all(comp(X, Y) for Y in ch):
                    ch.append(X)
                    if rec(i + 1):
                        return True
                    ch.pop()
            return False
        return rec(0)
    if any(not C[o] for o in keys):
        o = [o for o in keys if not C[o]][0]
        say(f'  first corona: obligation {o} has no candidate at all')
        return dict(result='none', core=[o])
    if solvable(keys):
        return dict(result='consistent')
    for k in range(2, len(keys) + 1):
        for sub_ in itertools.combinations(keys, k):
            if not solvable(sub_):
                say(f'  first corona: NO joint choice; smallest unsatisfiable set of obligations of S: {list(sub_)}')
                for o in sub_:
                    for i, X in enumerate(C[o]):
                        say(f'    {o} candidate {i}: det {gdet(X.A)}, translation {_ps(X.b)}, matrix {[[str(x) for x in r] for r in X.A]}')
                for o1, o2 in itertools.combinations(sub_, 2):
                    for i, X in enumerate(C[o1]):
                        for j, Y in enumerate(C[o2]):
                            b = None if X.key == Y.key else P.bad(X, Y)
                            say(f'    {o1}[{i}] with {o2}[{j}]: ' + ('compatible' if b is None else f'{b[0]}: {b[1]}'))
                return dict(result='none', core=[str(o) for o in sub_], core_keys=list(sub_))
    return dict(result='none?')


def recheck_core(S, obl, core):
    """independent recheck (sympy, separate code path) of every incompatible pair of the unsatisfiable set: an overlap point is
    re-tested strictly inside both tiles; a failed contact is re-found from scratch: dihedral angle of every edge recomputed from
    the normals of its two faces, then collinear edges sharing a segment whose two angles are in no configuration, or a sample
    point of an edge of a non-face-capable angle strictly inside a face of the other tile. Zero tests by sympy expand (canonical
    in Q(sqrt p)); sign tests by sympy comparison of algebraic numbers."""
    import sympy as sp
    Z = lambda e: sp.expand(e) == 0
    cosv = [sp.Integer(k[1]) * sp.sqrt(k[0].sympy()) for k in S.classes]
    Sedges = []
    for ed, (f1, f2) in S.E.items():
        n1 = sp.Matrix([x.sympy() for x in S.faces[f1][0]])
        n2 = sp.Matrix([x.sympy() for x in S.faces[f2][0]])
        c = -(n1.T * n2)[0] / sp.sqrt((n1.T * n1)[0] * (n2.T * n2)[0])
        ia = [i for i, v in enumerate(cosv) if Z(sp.radsimp(c - v))]
        assert len(ia) == 1
        a, b = tuple(ed)
        Sedges.append((sp.Matrix([x.sympy() for x in a]), sp.Matrix([x.sympy() for x in b]), ia[0]))
    fcap_i = {i for half, counts, ok in S.confs if half for i, k in enumerate(counts) if k}

    def pair_in_conf(i, j):
        for half, counts, ok in S.confs:
            c = list(counts)
            c[i] -= 1
            c[j] -= 1
            if min(c) >= 0:
                return True
        return False

    def tile_sp(X):
        A = sp.Matrix([[x.sympy() for x in r] for r in X.A])
        b = sp.Matrix([x.sympy() for x in X.b])
        faces = []
        for nn, h, ring in S.faces:
            n2 = A * sp.Matrix([x.sympy() for x in nn])
            rw = [sp.expand(A * sp.Matrix([x.sympy() for x in p]) + b) for p in ring]
            faces.append((n2, sp.expand((n2.T * rw[0])[0]), rw))
        edges = [(sp.expand(A * a + b), sp.expand(A * bb + b), i) for a, bb, i in Sedges]
        return faces, edges

    def inside_strict(F, p):
        return all(sp.expand((n.T * p)[0] - h) < 0 for n, h, r in F)

    def in_open_face(n, h, rw, p):
        if not Z((n.T * p)[0] - h):
            return False
        s = 1 if sp.expand(((rw[1] - rw[0]).cross(rw[2] - rw[0])).dot(n)) > 0 else -1     # ring orientation (flips under mirrors)
        return all(s * sp.expand(((v - u).cross(p - u)).dot(n)) > 0 for u, v in zip(rw, rw[1:] + rw[:1]))
    P = Patch(S, obl, None)
    C = {o: [X for fj, g, t, X in obl[o]] for o in obl}
    allok = True
    samples = [sp.Rational(k, 16) for k in range(1, 16)]
    for o1, o2 in itertools.combinations(core, 2):
        for i, X in enumerate(C[o1]):
            for j, Y in enumerate(C[o2]):
                if X.key == Y.key:
                    continue
                (FX, EX), (FY, EY) = tile_sp(X), tile_sp(Y)
                b = P.bad(X, Y)
                ok, how = False, 'no violation re-found'
                if b and b[0] == 'overlap':
                    pt = sp.Matrix([sp.Rational(s) for s in b[1]])
                    ok = inside_strict(FX, pt) and inside_strict(FY, pt)
                    how = 'the point is strictly inside both tiles (sympy)'
                if not ok:
                    for E1, F2 in ((EX, FY), (EY, FX)):
                        for a, bb, ia in E1:
                            if ia in fcap_i:
                                continue
                            for n, h, rw in F2:
                                if not (Z((n.T * a)[0] - h) and Z((n.T * bb)[0] - h)):
                                    continue
                                for s in samples:
                                    if in_open_face(n, h, rw, sp.expand(a + s * (bb - a))):
                                        ok, how = True, (f'a point of an edge of angle {S.deg(S.classes[ia]):.2f} (not face-capable) is '
                                                         f'strictly inside a face of the other tile (sympy)')
                                        break
                                if ok:
                                    break
                            if ok:
                                break
                        if ok:
                            break
                if not ok:
                    for a, bb, ia in EX:
                        d = bb - a
                        for a2, b2, ib in EY:
                            if pair_in_conf(ia, ib):
                                continue
                            if not all(Z(x) for x in d.cross(a2 - a)) or not all(Z(x) for x in d.cross(b2 - a)):
                                continue
                            L = d.dot(d)
                            t1, t2 = sp.radsimp(d.dot(a2 - a) / L), sp.radsimp(d.dot(b2 - a) / L)
                            lo, hi = (t1, t2) if t1 < t2 else (t2, t1)
                            if (hi if hi < 1 else 1) - (lo if lo > 0 else 0) > 0:
                                ok, how = True, (f'collinear edges share a segment, angles {S.deg(S.classes[ia]):.2f} and '
                                                 f'{S.deg(S.classes[ib]):.2f}: in no configuration (sympy)')
                                break
                        if ok:
                            break
                say(f'    recheck {o1}[{i}] with {o2}[{j}]: ' + ('CONFIRMED, ' if ok else 'NOT CONFIRMED, ') + how)
                allok &= ok
    return allok


def control_ED():
    rd = set(itertools.product((1, -1), repeat=3)) | {p for i in range(3) for s in (2, -2)
                                                       for p in [tuple(s if j == i else 0 for j in range(3))]}
    pts = rd | {(x, y, z + 2) for x, y, z in rd}
    S = Solid(pts=[vN(p) for p in pts], name='ED')
    # edge lengths sqrt3 and 2 are not rational multiples of each other: lengths are only printed (rounded), never used
    S.elen = lambda ed: round(math.sqrt(float(dot(sub(*tuple(ed)), sub(*tuple(ed))) / S.e2)), 6)
    return S


def row50_tiling_contacts():
    """the known tiling of row 50 (section "Row 50 fills space"; check_tiling_row50.py): pieces sg*U0 + t, U0 = -S/2 + (2,2,2),
    periods (10,10,0), (3,1,2), (2,4,4) (index 60); here scaled by 2. Every pair of tiles near the six reference pieces must
    pass the overlap and contact checks: a non-face-to-face tiling the checks must accept."""
    S = stage1(50, 'control: row 50 (fills space), its known tiling')
    pieces = [(1, (0, 0, 0)), (-1, (3, 2, 1)), (1, (5, 5, 2)), (-1, (5, 6, 1)), (1, (7, 9, 2)), (-1, (10, 11, 3))]
    L = [(10, 10, 0), (3, 1, 2), (2, 4, 4)]

    def tile(sg, t, z):
        b = tuple(N(sg * 4 + 2 * t[i] + 2 * sum(z[k] * L[k][i] for k in range(3))) for i in range(3))
        return mk(S, [[N(-sg if i == j else 0) for j in range(3)] for i in range(3)], b)
    refs = [tile(sg, t, (0, 0, 0)) for sg, t in pieces]
    diam2 = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
    allt = {}
    for z in itertools.product(range(-2, 3), repeat=3):
        for sg, t in pieces:
            X = tile(sg, t, z)
            if min(float(np.sum((X.cf - r.cf) ** 2)) for r in refs) <= float(diam2) + 1e-6:
                allt[X.key] = X
    P = Patch(S, {}, None)
    npairs, bad, nface = 0, [], 0
    for r in refs:
        for X in allt.values():
            if X.key == r.key:
                continue
            if float(np.sum((X.cf - r.cf) ** 2)) > float(diam2) + 1e-6:
                continue
            npairs += 1
            b = P.bad(r, X)
            if b:
                bad.append(b)
            # partial face contacts (coplanar opposite faces overlapping in area but not equal): the tiling is not face to face
            for (n1, h1, rw1, _), (n2, h2, rw2, _) in itertools.product(r.F, X.F):
                if any(c != 0 for c in cross(n1, n2)) or dot(n1, n2).sign() >= 0 or any(dot(n1, p) != h1 for p in rw2):
                    continue
                u, w = frame(n1, rw1)
                if polys_overlap([to2(p, u, w) for p in rw1], [to2(p, u, w) for p in rw2]) and \
                        sorted(rw1, key=fl) != sorted(rw2, key=fl):
                    nface += 1
    vol6 = 6 * vol_faces(S.faces)
    Lc = [tuple(N(2 * x) for x in v) for v in L]
    detL = dot(Lc[0], cross(Lc[1], Lc[2]))
    chk(f'row 50 known tiling: 6 vol(S) = {vol6} = |det| of the period lattice {detL} (density one; with no overlap: a tiling)',
        vol6 == detL or vol6 == -detL)
    chk(f'row 50 known tiling: {npairs} pairs of nearby tiles, none overlapping or failing the contact check; '
        f'{nface} partial (not face-to-face) face contacts among them', not bad and nface > 0, bad[:2])
    return dict(pairs=npairs, bad=len(bad), partial_face_contacts=nface)


def vol_faces(F):
    tot = N(0)
    for nn, h, ring in F:
        a = ring[0]
        for b, c in zip(ring[1:-1], ring[2:]):
            tot = tot + dot(a, cross(b, c))
    return tot / 6


def run_row(row, label, expect=None):
    S = solid_for(row) if not isinstance(row, Solid) else row
    S0 = mk(S, I3, (N(0),) * 3)
    obl = build_obligations(S, S0)
    out = dict(obligations={str(k): len(v) for k, v in obl.items()})
    if not obl:
        say(f'  {label}: no anchor face and no corner to which the corner lemma applies: nothing is forced')
        out['result'] = 'nothing forced'
        return out
    fc = first_corona(S, obl, S0)
    out['first_corona'] = fc
    say(f'  {label}: first corona {fc["result"]}')
    if fc['result'] == 'consistent':
        rad = Fr(os.environ.get('RAD', '1'))
        diam2 = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
        R2 = diam2 * N(rad) * N(rad)
        res, tiles, nodes = search(S, obl, S0, R2, node_cap=int(os.environ.get('CAP', '20000')),
                                   time_cap=float(os.environ.get('TCAP', '80')))
        say(f'  {label}: exhaustive search, every tile within {rad} diameter(s) of S meets every obligation: {res}, {nodes} nodes'
            + (f', consistent patch of {len(tiles)} tiles' if tiles else ''))
        out['search'] = dict(res=res, nodes=nodes, tiles=len(tiles) if tiles else None, radius=str(rad))
        out['result'] = {'found': 'consistent', 'none': 'excluded', 'cap': 'cap'}[res]
    else:
        out['result'] = 'excluded'
        if len(fc.get('core_keys', [])) >= 2 and STEP == 'recheck':
            ok = recheck_core(S, obl, fc['core_keys'])
            chk(f'{label}: every incompatible pair of the unsatisfiable set confirmed by the independent recheck', ok)
            out['recheck'] = ok
    return out


if __name__ == '__main__':
    if STEP == 'info':
        S = solid_for(ROWARG)
        S0 = mk(S, I3, (N(0),) * 3)
        for fi, (nn, h, ring) in enumerate(S.faces):
            say(f'  face {fi}: {[_ps(p) for p in ring]}')
        obl = build_obligations(S, S0)
        R['obl'] = {str(k): len(v) for k, v in obl.items()}
    elif STEP in ('row', 'recheck'):
        R[ROWARG] = run_row(ROWARG, f'row {ROWARG}')
        if ROWARG in ('8', '12'):
            chk(f'row {ROWARG} (does not fill space, known): excluded', R[ROWARG]['result'] == 'excluded', R[ROWARG]['result'])
        if ROWARG == '50':
            chk('row 50 (fills space): not excluded', R[ROWARG]['result'] != 'excluded', R[ROWARG]['result'])
        if ROWARG in ('TO', 'RD'):
            chk(f'{ROWARG} (tiles): not excluded, consistent patch found', R[ROWARG]['result'] == 'consistent', R[ROWARG]['result'])
    elif STEP == 'ED':
        S = stage1('ED', 'positive control: elongated dodecahedron (tiles; the corner lemma applies at the hexagon tips)',
                   S=control_ED())
        R['ED'] = run_row(S, 'ED')
        chk('ED: the corner lemma applies (some corner obligations)', any('C' in k for k in R['ED']['obligations']))
        chk('ED (tiles): not excluded, consistent patch found', R['ED']['result'] == 'consistent', R['ED']['result'])
    elif STEP == 'tiling50':
        R['tiling50'] = row50_tiling_contacts()
    say(f'time {time.time() - T0:.1f} s')
    say('RESULT ' + json.dumps(R, default=str))
    say('FINAL ' + ('ok' if not FAILS else 'FAIL ' + str(FAILS)))
