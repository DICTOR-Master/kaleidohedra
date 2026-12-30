"""T3 caps by forced neighbours (30 Dec 2026; with Claude (Anthropic)): caps.json rows 9-13 (cube, three caps) and 53 (truncated
tetrahedron, four caps, C3v); controls row 50 (fills space, known) and row 8 (fills space in no arrangement, 29 Dec).
Everything that decides is exact: multi-quadratic numbers (mq.py) for the solids, sympy minimal polynomials for angle sums;
floating point only proposes (configurations, interior points).
Stage 1: exact solid S = P + K from the caps.json position; exact dihedral angles; every multiset of them with
sum 360 (edge in no face) or 180 (edge inside a face of another tile); "face-capable" angle classes; ANCHOR faces (no edge
face-capable). Stage 2: neighbours across anchor faces (comment block before stage2; README section "CAPS 9-13, 53 BY FORCED NEIGHBOURS (30 Dec)").
Usage: python t3_caps_forced.py RESULTS
"""
import sys, os, json, itertools, math
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mq import N, sqfree

OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
LOG = open(os.path.join(OUT, 't3_caps_forced.log'), 'w')
FAILS = []
DATA = {}


def say(s=''):
    print(s, flush=True)
    LOG.write(s + '\n')
    LOG.flush()


def chk(name, ok, extra=''):
    say(('PASS ' if ok else 'FAIL ') + name + (('  ' + str(extra)) if extra != '' else ''))
    if not ok:
        FAILS.append(name)
    return ok


def add(a, b): return tuple(x + y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def mul(c, a): return tuple(c * x for x in a)
def dot(a, b): return sum((x * y for x, y in zip(a, b)), N(0))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def fl(v): return tuple(float(x) for x in v)
def vN(v): return tuple(x if isinstance(x, N) else N(x) for x in v)


ROWS = json.load(open(os.path.join(OUT, 'caps.json')))


def parse_term(s, g):
    tot = N(0)
    for t in s.split(' + '):
        t = t.strip()
        if t.endswith('*g'):
            tot = tot + N(Fr(t[:-2])) * g
        elif t == 'g':
            tot = tot + g
        else:
            tot = tot + N(Fr(t))
    return tot


def P_vertices(abbr):
    if abbr == 'C':
        return [vN(v) for v in itertools.product((1, -1), repeat=3)], 4          # edge 2
    if abbr == 'TT':
        out = []
        for v in itertools.permutations((3, 1, 1)):
            for sg in itertools.product((1, -1), repeat=3):
                if sg.count(-1) % 2 == 0:
                    out.append(vN(tuple(a * b for a, b in zip(v, sg))))
        return sorted(set(out), key=fl), 8                                    # edge 2 sqrt2
    raise ValueError(abbr)


def hull(pts):
    """exact convex hull of points in R^3 (multi-quadratic coordinates): faces as (outward normal, offset, ordered corners)"""
    n = len(pts)
    seen = {}
    for i, j, k in itertools.combinations(range(n), 3):
        nn = cross(sub(pts[j], pts[i]), sub(pts[k], pts[i]))
        if all(x == 0 for x in nn):
            continue
        h = dot(nn, pts[i])
        s = [(dot(nn, p) - h).sign() for p in pts]
        if any(x > 0 for x in s) and any(x < 0 for x in s):
            continue
        on = frozenset(m for m in range(n) if s[m] == 0)
        if on in seen:
            continue
        if any(x > 0 for x in s):
            nn, h = mul(N(-1), nn), -h
        seen[on] = (nn, h)
    faces = []
    for on, (nn, h) in seen.items():
        P = sorted({pts[m] for m in on}, key=fl)
        u = sub(P[1], P[0])
        w = cross(nn, u)
        coords = sorted({(dot(p, u), dot(p, w), p) for p in P}, key=lambda t: (float(t[0]), float(t[1])))
        # exact monotone chain (lexicographic exact sort first)
        import functools

        def cmpk(a, b):
            for x, y in ((a[0], b[0]), (a[1], b[1])):
                s = (x - y).sign()
                if s:
                    return s
            return 0
        coords.sort(key=functools.cmp_to_key(cmpk))

        def turn(o, a, b):
            return ((a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])).sign()
        lo, hi = [], []
        for c in coords:
            while len(lo) >= 2 and turn(lo[-2], lo[-1], c) <= 0:
                lo.pop()
            lo.append(c)
        for c in reversed(coords):
            while len(hi) >= 2 and turn(hi[-2], hi[-1], c) <= 0:
                hi.pop()
            hi.append(c)
        ring = [c[2] for c in lo[:-1] + hi[:-1]]
        # orient counter-clockwise seen from outside (normal towards the viewer)
        if dot(cross(sub(ring[1], ring[0]), sub(ring[2], ring[0])), nn).sign() < 0:
            ring = ring[::-1]
        faces.append((nn, h, ring))
    return faces


class Solid:
    def __init__(self, row=None, pts=None, name=None):
        if row is None:
            self.row, self.r = name, None
            self.e2 = None
            self.faces = hull(sorted(set(pts), key=fl))
        else:
            r = ROWS[row]
            self.row = row
            self.r = r
            g = N.sqrt_rational(r['ext_sqrt']) if r['ext_sqrt'] != 1 else N(1)
            Kg = [vN(tuple(parse_term(s, g) for s in k)) for k in r['K']]
            PV, e2 = P_vertices(r['abbr'])
            sg2 = dot(sub(Kg[0], Kg[1]), sub(Kg[0], Kg[1]))
            assert sg2.rational()
            lam = N.sqrt_rational(Fr(e2) / sg2.q())
            self.K = [mul(lam, k) for k in Kg]
            self.e2 = N(e2)
            pts = sorted({add(p, k) for p in PV for k in self.K}, key=fl)
            self.faces = hull(pts)
        V = []
        for _, _, ring in self.faces:
            for x in ring:
                if x not in V:
                    V.append(x)
        self.V = sorted(V, key=fl)
        E = {}
        for fi, (_, _, ring) in enumerate(self.faces):
            for a, b in zip(ring, ring[1:] + ring[:1]):
                E.setdefault(frozenset((a, b)), []).append(fi)
        assert all(len(v) == 2 for v in E.values())
        self.E = E
        if self.e2 is None:
            self.e2 = min(dot(sub(*tuple(ed)), sub(*tuple(ed))) for ed in E)
        # dihedral classes (cos^2, sign of cos)
        self.edge_class = {}
        self.classes = []
        for ed, (f1, f2) in E.items():
            n1, n2 = self.faces[f1][0], self.faces[f2][0]
            d = dot(n1, n2)
            c2 = d * d / (dot(n1, n1) * dot(n2, n2))
            key = (c2, -d.sign())
            if key not in self.classes:
                self.classes.append(key)
            self.edge_class[ed] = key
        self.classes.sort(key=lambda k: self.angle(k))
        self.cen = {}
        for fi, (_, _, ring) in enumerate(self.faces):
            self.cen[fi] = mul(N(Fr(1, len(ring))), tuple(sum((x[i] for x in ring), N(0)) for i in range(3)))

    @staticmethod
    def angle(key):
        c2, s = key
        return math.acos(s * math.sqrt(float(c2)))

    def deg(self, key):
        return math.degrees(self.angle(key))

    def elen(self, ed):
        a, b = tuple(ed)
        L2 = dot(sub(a, b), sub(a, b)) / self.e2
        assert L2.rational()
        q = L2.q()
        s, r = sqfree(q.numerator * q.denominator)
        assert r == 1
        return Fr(s, q.denominator)


def configurations(S):
    """all multisets of dihedral angles with sum 2 pi (half = 0) or pi (half = 1, an edge inside a face of another tile).
    floats propose; each solution is proved exactly (prod (cos + i sin)^k = (-1)^half by minimal polynomials, sympy);
    each non-solution is at least 1e-9 from the target (checked)."""
    import sympy as sp
    th = [S.angle(k) for k in S.classes]
    out = []
    for half in (0, 1):
        target = 2 * math.pi - half * math.pi
        maxk = [int(math.floor(target / t + 1e-9)) for t in th]
        for counts in itertools.product(*[range(m + 1) for m in maxk]):
            if not any(counts):
                continue
            tot = sum(c * t for c, t in zip(counts, th))
            if abs(tot - target) < 1e-9:
                z = sp.Integer(1)
                for (c2, sg), k in zip(S.classes, counts):
                    if not k:
                        continue
                    c = sg * sp.sqrt(c2.sympy())
                    s = sp.sqrt(1 - c ** 2)
                    z = sp.expand(z * (c + sp.I * s) ** k)
                re, im = sp.re(z), sp.im(z)
                x = sp.Symbol('x')
                ok = sp.minimal_polynomial(sp.nsimplify(re - (-1) ** half), x) == x and \
                    (im == 0 or sp.minimal_polynomial(im, x) == x)
                out.append((half, counts, ok))
            else:
                assert abs(tot - target) > 1e-9
    return out


def fmt_conf(S, half, counts):
    return ('face + ' if half else '') + ' + '.join(f'{k} x {S.deg(S.classes[i]):.2f}' for i, k in enumerate(counts) if k)


def stage1(row, label, S=None):
    S = S or Solid(row)
    r = S.r
    say(f"=== row {row} ({label})" + (f": {r['solid']}, {r['caps']} caps, {r['symmetry']}" if r else "") +
        f"; field of the true solid: {sorted({k for v in S.V for x in v for k in x.c})}")
    nv, ne, nf = len(S.V), len(S.E), len(S.faces)
    if r is None:
        say(f"  V/E/F {nv}/{ne}/{nf}")
    if r: chk(f'row {row}: V/E/F {nv}/{ne}/{nf} = caps.json {r["V"]}/{r["E"]}/{r["F"]}', (nv, ne, nf) == (r['V'], r['E'], r['F']))
    if r:
        cf = sorted(tuple(round(x, 6) for x in p) for p in r["corners_float"])
        mine = sorted(tuple(round(float(x), 6) for x in p) for p in S.V)
        chk(f'row {row}: the exact corners equal caps.json corners_float (6 digits)', cf == mine)
    # classes
    L = {k: Fr(0) for k in S.classes}
    cnt = {k: 0 for k in S.classes}
    for ed, k in S.edge_class.items():
        L[k] += S.elen(ed)
        cnt[k] += 1
    for i, k in enumerate(S.classes):
        say(f'  angle class {i}: {S.deg(k):.4f} deg, cos^2 {k[0]}, sign of cos {k[1]:+d}, {cnt[k]} edges, length {L[k]} e')
    confs = configurations(S)
    for half, counts, ok in confs:
        say(f'  configuration {fmt_conf(S, half, counts)}  exact {ok}')
    chk(f'row {row}: every configuration proved exactly', all(ok for _, _, ok in confs), f'{len(confs)} configurations')
    fcap = {S.classes[i] for half, counts, _ in confs if half for i, k in enumerate(counts) if k}
    say('  face-capable classes (may lie inside a face of another tile): ' + (', '.join(f'{S.deg(k):.2f}' for k in S.classes if k in fcap) or 'none'))
    anchors = []
    for fi, (nn, h, ring) in enumerate(S.faces):
        eds = [frozenset((a, b)) for a, b in zip(ring, ring[1:] + ring[:1])]
        sides = [S.elen(ed) for ed in eds]
        angs = [S.deg(S.edge_class[ed]) for ed in eds]
        anc = all(S.edge_class[ed] not in fcap for ed in eds)
        if anc:
            anchors.append(fi)
        say(f'  face {fi}: normal {fl(nn)}, {len(ring)} sides {[str(s) for s in sides]} (e), edge angles {[round(a, 2) for a in angs]}'
            + ('  ANCHOR' if anc else ''))
    say(f'  anchor faces: {anchors}')
    S.confs, S.fcap, S.anchors = confs, fcap, anchors
    return S


# ---------------------------------------------------------------------------------------------------------------------------
# Stage 2: neighbours across ANCHOR faces.
# (A1) If no edge of face f of S is face-capable, no face of another tile can reach across an edge of f (it would put that edge
#      inside a face, configuration "face + ..."); so every face f' of a tile touching f (positive area, opposite side) lies
#      inside f. If f' is itself an anchor face, also f lies inside f': f' = f exactly.
# (A2) A face f' inside f needs area(f') <= area(f) and minimal width(f') <= minimal width(f) (exact). If no non-anchor face
#      passes, f is covered by exactly one congruent anchor face: the neighbour across f is X = gS + t with g(f') + t = f,
#      outward normals opposite; all such g are enumerated exactly. Otherwise f is reported "not resolved" and not used.
# (E)  along each edge of f the two angles (S and X) occur together in one 360-configuration (anchor edges are not face-capable).
# (O)  X shares no interior point with S / with forced tiles: an overlap is claimed only with an exact rational interior point
#      (floating LP proposes it; every strict inequality checked exactly).
# (R)  a face with one surviving candidate gives a RULE; rules are isometry invariant, so they hold at every tile; the forced
#      patch (rules applied from S outward) may make further faces unique (new rules), repeated until nothing changes.
# (X)  a face with no surviving candidate, or two forced tiles overlapping (exact point), excludes S.
# ---------------------------------------------------------------------------------------------------------------------------
import numpy as np
from scipy.optimize import linprog


def area2(S, fi):
    nn, h, ring = S.faces[fi]
    A = (N(0), N(0), N(0))
    for a, b in zip(ring, ring[1:] + ring[:1]):
        A = add(A, cross(a, b))
    return dot(A, A) / 4


def minwidth2(S, fi):
    nn, h, ring = S.faces[fi]
    best = None
    for a, b in zip(ring, ring[1:] + ring[:1]):
        w = cross(nn, sub(b, a))
        vals = [dot(p, w) for p in ring]
        hi, lo = max(vals), min(vals)
        w2 = (hi - lo) * (hi - lo) / dot(w, w)
        if best is None or w2 < best:
            best = w2
    return best


def mat_cols(*v): return [[v[j][i] for j in range(3)] for i in range(3)]
def mm(A, B): return [[sum((A[i][k] * B[k][j] for k in range(3)), N(0)) for j in range(3)] for i in range(3)]
def mv(A, x): return tuple(sum((A[i][k] * x[k] for k in range(3)), N(0)) for i in range(3))


def minv(M):
    a = M
    d = dot(tuple(a[0][j] for j in range(3)), cross(tuple(a[1][j] for j in range(3)), tuple(a[2][j] for j in range(3))))
    cof = [[(a[(j + 1) % 3][(i + 1) % 3] * a[(j + 2) % 3][(i + 2) % 3] - a[(j + 1) % 3][(i + 2) % 3] * a[(j + 2) % 3][(i + 1) % 3]) / d
            for j in range(3)] for i in range(3)]
    return cof


I3 = [[N(int(i == j)) for j in range(3)] for i in range(3)]


def face_maps(S, fi, fj):
    """all isometries g (proper or improper) with g(face fj about its centre) = face fi about its centre, g n_fj . n_fi < 0"""
    nf, _, rf = S.faces[fi]
    np_, _, rp = S.faces[fj]
    if len(rf) != len(rp):
        return []
    cf, cp = S.cen[fi], S.cen[fj]
    u = [sub(x, cp) for x in rp]
    v = [sub(x, cf) for x in rf]
    k = len(u)
    src = minv(mat_cols(u[0], u[1], cross(u[0], u[1])))
    out = []
    vs = sorted(v, key=fl)
    for s in range(k):
        for d in (1, -1):
            a, b = v[s], v[(s + d) % k]
            for eps in (1, -1):
                g = mm(mat_cols(a, b, mul(N(eps), cross(a, b))), src)
                gt = [[g[j][i] for j in range(3)] for i in range(3)]
                if mm(gt, g) != I3:
                    continue
                if sorted((mv(g, x) for x in u), key=fl) != vs:
                    continue
                if dot(mv(g, np_), nf).sign() >= 0:
                    continue
                out.append(g)
    return out


class Tile:
    def __init__(self, S, A, b):
        self.A, self.b = A, b
        self.H = [(mv(A, n), h + dot(mv(A, n), b)) for n, h, _ in S.faces]
        self.Vx = sorted((add(mv(A, x), b) for x in S.V), key=lambda p: tuple(round(float(c), 9) for c in p))
        self.key = tuple(tuple(round(float(c), 9) for c in p) for p in self.Vx)
        self.c = mul(N(Fr(1, len(S.V))), tuple(sum((x[i] for x in self.Vx), N(0)) for i in range(3)))
        self.Hf = [(np.array(fl(n)), float(h)) for n, h in self.H]


def overlap(T1, T2):
    """True with an exact rational interior point of both; False if the LP finds none (float: never used to exclude)"""
    rows = T1.Hf + T2.Hf
    Aub = np.array([list(n) + [np.linalg.norm(n)] for n, _ in rows])
    bub = np.array([h for _, h in rows])
    r = linprog([0, 0, 0, -1], A_ub=Aub, b_ub=bub, bounds=[(None, None)] * 3 + [(None, 10)], method='highs')
    if r.status != 0 or r.x[3] < 1e-7:
        return False, None
    x = tuple(N(Fr(float(c)).limit_denominator(10 ** 6)) for c in r.x[:3])
    if all((dot(n, x) - h).sign() < 0 for n, h in T1.H + T2.H):
        return True, x
    return None, None


def area_combos(S, fi, inner):
    """all multisets of faces in `inner` whose areas sum exactly to area(fi) (the faces touching an anchor face lie inside it and
    cover it with disjoint interiors). floats propose; each proposal is proved exactly (sympy, minimal polynomial of the
    difference of the square roots of the exact squared areas); every rejected multiset is at least 1e-9 away."""
    import sympy as sp
    x = sp.Symbol('x')
    A = {fj: math.sqrt(float(area2(S, fj))) for fj in inner + [fi]}
    out = []
    maxk = [int(A[fi] / A[fj] + 1e-9) for fj in inner]
    for ks in itertools.product(*[range(m + 1) for m in maxk]):
        if not any(ks):
            continue
        tot = sum(k * A[fj] for k, fj in zip(ks, inner))
        if abs(tot - A[fi]) < 1e-9:
            expr = sum((k * sp.sqrt(area2(S, fj).sympy()) for k, fj in zip(ks, inner) if k), sp.Integer(0)) - sp.sqrt(area2(S, fi).sympy())
            assert sp.minimal_polynomial(expr, x) == x, 'area proposal not exact'
            out.append({fj: k for k, fj in zip(ks, inner) if k})
        else:
            assert abs(tot - A[fi]) > 1e-9
    return out


def in_config(S, k1, k2):
    for half, counts, ok in S.confs:
        if half:
            continue
        c = list(counts)
        i1, i2 = S.classes.index(k1), S.classes.index(k2)
        c[i1] -= 1
        c[i2] -= 1
        if min(c) >= 0:
            return True
    return False


def stage2(S, tag, radius_diam=2, max_tiles=600):
    res = dict(rules=[], unresolved=[], dead=[], forced_overlap=None)
    anc = S.anchors
    if not anc:
        say(f'  {tag}: no anchor faces: stage 2 forces nothing (every face may meet several faces of other tiles)')
        res['status'] = 'no anchors'
        return res
    A2 = {fi: area2(S, fi) for fi in range(len(S.faces))}
    W2 = {fi: minwidth2(S, fi) for fi in range(len(S.faces))}
    S0 = Tile(S, I3, (N(0),) * 3)
    cand = {}
    for fi in anc:
        inner = [fj for fj in range(len(S.faces)) if A2[fj] <= A2[fi] and W2[fj] <= W2[fi]
                 and (fj not in anc or face_maps(S, fi, fj))]
        combos = area_combos(S, fi, inner)
        single = all(sum(k.values()) == 1 for k in combos) and combos
        say(f'  {tag} anchor face {fi}: faces that fit inside it (area, width; anchors only if congruent) {inner}; '
            f'exact area decompositions {[{str(j): v for j, v in k.items()} for k in combos]}')
        if not single:
            say(f'  {tag} anchor face {fi}: NOT RESOLVED (several smaller faces could cover it)')
            res['unresolved'].append(fi)
            continue
        cong = [fj for k in combos for fj in k]
        cs = []
        nmaps = nE = 0
        for fj in cong:
            for g in face_maps(S, fi, fj):
                nmaps += 1
                t = sub(S.cen[fi], mv(g, S.cen[fj]))
                ok = True
                for a, b in zip(S.faces[fi][2], S.faces[fi][2][1:] + S.faces[fi][2][:1]):
                    pa = [x for x in S.V if add(mv(g, x), t) == a]
                    pb = [x for x in S.V if add(mv(g, x), t) == b]
                    assert len(pa) == 1 and len(pb) == 1
                    if not in_config(S, S.edge_class[frozenset((a, b))], S.edge_class[frozenset((pa[0], pb[0]))]):
                        ok = False
                if not ok:
                    nE += 1
                    continue
                X = Tile(S, g, t)
                ov, _ = overlap(S0, X)
                if ov:
                    continue
                cs.append((fj, g, t, X))
        uniq = {}
        for c in cs:
            uniq.setdefault(c[3].key, c)
        cand[fi] = list(uniq.values())
        say(f'  {tag} anchor face {fi}: congruent anchor-face maps {nmaps}, removed by (E) {nE}, '
            f'by (O) with S {nmaps - nE - len(cs)}; distinct candidates {len(cand[fi])}')
        if not cand[fi]:
            res['dead'].append((fi, 'no candidate'))
    if res['dead']:
        res['status'] = 'excluded'
        return res
    diam2 = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
    R2 = diam2 * (radius_diam * radius_diam)
    rules = {fi: cand[fi][0] for fi in cand if len(cand[fi]) == 1}
    it = 0
    while True:
        it += 1
        tiles = {S0.key: S0}
        todo = [S0]
        while todo and len(tiles) < max_tiles:
            P = todo.pop()
            for fi, (fj, g, t, X) in rules.items():
                Xn = Tile(S, mm(P.A, g), add(mv(P.A, t), P.b))
                if Xn.key in tiles or dot(Xn.c, Xn.c) > R2:
                    continue
                tiles[Xn.key] = Xn
                todo.append(Xn)
        patch = list(tiles.values())
        say(f'  {tag} round {it}: rules for faces {sorted(rules)}; forced patch {len(patch)} tiles'
            + (' (tile cap reached)' if len(tiles) >= max_tiles else ''))
        for X, Y in itertools.combinations(patch, 2):
            if dot(sub(X.c, Y.c), sub(X.c, Y.c)) > 4 * diam2:
                continue
            ov, pt = overlap(X, Y)
            if ov:
                res['forced_overlap'] = tuple(str(c) for c in pt)
                say(f'  {tag}: two forced tiles share the exact interior point {res["forced_overlap"]}: EXCLUDED')
                res['status'] = 'excluded'
                return res
        new = False
        for fi in cand:
            if fi in rules:
                continue
            keep = []
            for c in cand[fi]:
                hit = None
                for Y in patch:
                    if Y.key == S0.key:
                        continue
                    ov, pt = overlap(c[3], Y)
                    if ov:
                        hit = pt
                        break
                if hit is None:
                    keep.append(c)
                else:
                    say(f'    face {fi}: candidate with its face {c[0]} on it meets a forced tile at the exact point {tuple(str(x) for x in hit)}')
            cand[fi] = keep
            say(f'  {tag} anchor face {fi}: candidates left after the forced patch {len(keep)}')
            if not keep:
                res['dead'].append((fi, 'all candidates meet forced tiles'))
            elif len(keep) == 1:
                rules[fi] = keep[0]
                new = True
        if res['dead']:
            res['status'] = 'excluded'
            break
        if not new:
            # (C) joint choice: one candidate per remaining anchor face of S; two chosen tiles must not overlap (exact point)
            open_f = [fi for fi in cand if fi not in rules]
            nprod = 1
            for fi in open_f:
                nprod *= len(cand[fi])
            if open_f and nprod <= 5000:
                pair_bad = {}
                for (f1, f2) in itertools.combinations(open_f, 2):
                    for i1, c1 in enumerate(cand[f1]):
                        for i2, c2 in enumerate(cand[f2]):
                            ov, pt = overlap(c1[3], c2[3])
                            if ov:
                                pair_bad[(f1, i1, f2, i2)] = tuple(str(x) for x in pt)
                alive = [ch for ch in itertools.product(*[range(len(cand[fi])) for fi in open_f])
                         if not any((open_f[a], ch[a], open_f[b], ch[b]) in pair_bad for a, b in itertools.combinations(range(len(open_f)), 2))]
                say(f'  {tag} (C) joint choices across faces {open_f}: {nprod}, overlapping pairs (exact) {len(pair_bad)}, '
                    f'choices left {len(alive)}')
                res['joint'] = dict(faces=open_f, total=nprod, left=len(alive), bad_pairs=len(pair_bad))
                if not alive:
                    res['dead'].append(('joint', 'every joint choice has two overlapping neighbours'))
                    res['status'] = 'excluded'
                    break
                # a candidate used by no surviving joint choice is removed; a face left with one candidate gives a new rule
                for a, fi in enumerate(open_f):
                    used = sorted({ch[a] for ch in alive})
                    if len(used) < len(cand[fi]):
                        cand[fi] = [cand[fi][i] for i in used]
                        if len(cand[fi]) == 1:
                            rules[fi] = cand[fi][0]
                            new = True
                if new:
                    continue
            res['status'] = 'not excluded'
            break
    if res.get('status') == 'not excluded' and any(len(cand[fi]) > 1 for fi in cand):
        res['search'] = search(S, tag, cand, S0, R2)
        if res['search']['result'] == 'none':
            res['status'] = 'excluded'
            res['dead'].append(('search', 'no consistent choice of anchor neighbours within the radius'))
    res['rules'] = sorted(rules)
    res['cand'] = {fi: len(cand[fi]) for fi in cand}
    res['patch'] = len(patch)
    res['rule_maps'] = {fi: dict(face=rules[fi][1 - 1], A=[[str(x) for x in row] for row in rules[fi][1]],
                                 t=[str(x) for x in rules[fi][2]]) for fi in rules}
    return res


def search(S, tag, cand, S0, R2, node_cap=20000):
    """(D) exhaustive depth-first search: every tile whose centre lies within the radius needs, across each anchor face, one of
    that face's candidates (moved with the tile); a candidate is allowed if it is already placed or shares no interior point
    (exact) with any placed tile. 'none' = no consistent patch exists, so S does not tile."""
    rel = {fi: [(c[1], c[2]) for c in cand[fi]] for fi in cand}
    placed = {S0.key: S0}
    ovc = {}
    nodes = [0]

    def ov(X, Y):
        k = (X.key, Y.key) if X.key < Y.key else (Y.key, X.key)
        if k not in ovc:
            if dot(sub(X.c, Y.c), sub(X.c, Y.c)) > 4 * DIAM2[0]:
                ovc[k] = False
            else:
                ovc[k] = bool(overlap(X, Y)[0])
        return ovc[k]

    def options(P, fi):
        out = []
        for g, t in rel[fi]:
            X = Tile(S, mm(P.A, g), add(mv(P.A, t), P.b))
            if X.key in placed:
                return None                       # obligation already met
            if not any(ov(X, Y) for Y in placed.values()):
                out.append(X)
        return out

    def rec():
        nodes[0] += 1
        if nodes[0] > node_cap:
            raise TimeoutError
        best = None
        for P in list(placed.values()):
            if dot(P.c, P.c) > R2:
                continue
            for fi in rel:
                o = options(P, fi)
                if o is None:
                    continue
                if best is None or len(o) < len(best):
                    best = o
                if not o:
                    return False
        if best is None:
            return True
        for X in best:
            placed[X.key] = X
            if rec():
                return True
            del placed[X.key]
        return False
    DIAM2[0] = max(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(S.V, 2))
    try:
        ok = rec()
        result = 'found' if ok else 'none'
    except TimeoutError:
        result = 'cap'
    say(f'  {tag} (D) exhaustive search of anchor neighbours within the radius: {result} ({nodes[0]} nodes'
        + (f', consistent patch of {len(placed)} tiles' if result == 'found' else '') + ')')
    return dict(result=result, nodes=nodes[0], tiles=len(placed) if result == 'found' else None)


DIAM2 = [None]


def control_solid(name):
    if name == 'TO':
        pts = {p for q in itertools.permutations((0, 1, 2)) for p in itertools.product(*[(v, -v) if v else (0,) for v in q])}
    elif name == 'RD':
        pts = set(itertools.product((1, -1), repeat=3)) | {p for i in range(3) for s in (2, -2) for p in [tuple(s if j == i else 0 for j in range(3))]}
    return Solid(pts=[vN(p) for p in pts], name=name)


if __name__ == '__main__':
    SUMMARY = {}
    for name, label, must in [('TO', 'positive control: truncated octahedron (tiles, all faces anchors)', 'tile'),
                              ('RD', 'positive control: rhombic dodecahedron (tiles, all faces anchors)', 'tile')]:
        S = stage1(name, label, S=control_solid(name))
        res = stage2(S, name)
        ok = res['status'] == 'not excluded' and all(v >= 1 for v in res['cand'].values())
        chk(f'{name} (must tile): not excluded, every anchor face keeps a candidate', ok, res['status'])
        SUMMARY[name] = res
    for row, label in [(50, 'control, fills space'), (8, 'control, fills space in no arrangement'),
                       (9, 'lead'), (10, 'lead'), (11, 'lead'), (12, 'lead'), (13, 'lead'), (53, 'lead')]:
        S = stage1(row, label)
        res = stage2(S, f'row {row}')
        SUMMARY[row] = res
        if row == 50:
            chk('row 50 (fills space): not excluded by stage 2', res['status'] != 'excluded', res['status'])
        if row == 8:
            chk('row 8 (fills space in no arrangement): excluded by stage 2', res['status'] == 'excluded', res['status'])
    for row in (9, 10, 11, 12, 13, 53):
        res = SUMMARY[row]
        if res['status'] == 'excluded':
            v = 'DOES NOT FILL SPACE (no tile can lie across anchor face(s) ' + str([d[0] for d in res['dead']]) + ')'
        elif res['status'] == 'no anchors':
            v = 'OPEN (no anchor face: every face has a 90-degree edge, so neighbours may touch faces partially and slide)'
        else:
            v = (f'OPEN (anchor rules for faces {res["rules"]} give a consistent forced patch'
                 + (f', search {res["search"]["result"]}' if 'search' in res else '') + '; the other faces have face-capable edges and partial contacts)')
        say(f'VERDICT row {row}: {v}')
    chk('row 12: excluded (anchor face 11 has no possible neighbour)', SUMMARY[12]['status'] == 'excluded')
    say('SUMMARY ' + json.dumps({str(k): {kk: (vv if kk != 'rule_maps' else len(vv)) for kk, vv in v.items()} for k, v in SUMMARY.items()}, default=str))
    json.dump({str(k): v for k, v in SUMMARY.items()}, open(os.path.join(OUT, 't3_caps_forced.json'), 'w'), indent=1, default=str)
    say('FINAL ' + ('ok' if not FAILS else 'FAIL ' + str(FAILS)))
