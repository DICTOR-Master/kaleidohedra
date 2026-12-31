# Exact corner-surround search (independent re-implementation, exact arithmetic in K = Q(sqrt2, sqrt3)).
# Necessary condition for a tiling by isometric copies (mirror images allowed, no face-to-face, no grid):
# the germs at a point p of the copies containing p (vertex cones, edge lunes, half-spaces) tile the sphere of directions.
# Branching rule: at a ray r of a placed germ whose angular gap g (after the sector ending at direction e) admits no
# decomposition using 180, the germ next to e around r has an edge along r starting flush at e: a lune or a vertex cone
# (proper or mirror placement). Every such placement is enumerated. Half-spaces are never placed; a state in which every
# open gap admits 180 is reported as FLEX (not refuted). Completions (solid angle = 4 pi) are reported as COMPLETE.
import os, sys, json, itertools
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from geom import hull, dot as idot, sub as isub, cross as icross

class K:
    __slots__ = ('a', 'b', 'c', 'd')          # a + b r2 + c r3 + d r6
    def __init__(s, a=0, b=0, c=0, d=0):
        s.a, s.b, s.c, s.d = Fr(a), Fr(b), Fr(c), Fr(d)
    def __add__(s, o): o = kk(o); return K(s.a+o.a, s.b+o.b, s.c+o.c, s.d+o.d)
    __radd__ = __add__
    def __neg__(s): return K(-s.a, -s.b, -s.c, -s.d)
    def __sub__(s, o): return s + (-kk(o))
    def __rsub__(s, o): return kk(o) - s
    def __mul__(s, o):
        o = kk(o); a, b, c, d = s.a, s.b, s.c, s.d; e, f, g, h = o.a, o.b, o.c, o.d
        return K(a*e + 2*b*f + 3*c*g + 6*d*h,
                 a*f + b*e + 3*c*h + 3*d*g,
                 a*g + c*e + 2*b*h + 2*d*f,
                 a*h + d*e + b*g + c*f)
    __rmul__ = __mul__
    def key(s): return (s.a, s.b, s.c, s.d)
    def __eq__(s, o): return (s - kk(o)).key() == (0, 0, 0, 0)
    def __hash__(s): return hash(s.key())
    def sign(s):
        def s2(r, t):   # sign of r + t sqrt2
            if r >= 0 and t >= 0: return (r > 0 or t > 0) and 1 or 0
            if r <= 0 and t <= 0: return -1
            v = r*r - 2*t*t
            return (1 if r > 0 else -1) if v > 0 else (1 if t > 0 else -1)
        # P + Q sqrt3, P = a + b r2, Q = c + d r2
        sp_, sq = s2(s.a, s.b), s2(s.c, s.d)
        if sq == 0: return sp_
        if sp_ == 0: return sq
        if sp_ == sq: return sp_
        # compare P^2 and 3 Q^2 in Q(sqrt2)
        P2 = (s.a*s.a + 2*s.b*s.b, 2*s.a*s.b); Q2 = (s.c*s.c + 2*s.d*s.d, 2*s.c*s.d)
        v = s2(P2[0] - 3*Q2[0], P2[1] - 3*Q2[1])
        return sp_ if v > 0 else sq
    def f(s): return float(s.a) + float(s.b)*2**.5 + float(s.c)*3**.5 + float(s.d)*6**.5
def kk(x): return x if isinstance(x, K) else K(x)
R2, R3, R6 = K(0, 1), K(0, 0, 1), K(0, 0, 0, 1)
def vdot(u, v): return u[0]*v[0] + u[1]*v[1] + u[2]*v[2]
def vcross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def vsc(k, u): return tuple(k*x for x in u)
def vadd(u, v): return tuple(x+y for x, y in zip(u, v))
def vneg(u): return tuple(-x for x in u)
def veq(u, v): return all(x == y for x, y in zip(u, v))
def vkey(u): return tuple(x.key() for x in u)
SQRT = {1: K(1), 2: R2, 3: R3, 6: R6}
def unit(iv):
    m = idot(iv, iv)
    for q in (1, 2, 3, 6):
        if m % q == 0:
            r = m // q; s = int(round(r**.5))
            if s*s == r:
                inv = SQRT[q] * Fr(1, s*q)            # 1/(s sqrt q) = sqrt q / (s q)
                return tuple(K(x)*inv for x in iv)
    raise ValueError('norm outside K: %s' % m)
# cos, sin of k*15 degrees, exact in K
def cs(k):
    k %= 24
    base = {0: (K(1), K(0)), 1: (K(0, Fr(1, 4), 0, Fr(1, 4)), K(0, -Fr(1, 4), 0, Fr(1, 4))),
            2: (K(0, 0, Fr(1, 2)), K(Fr(1, 2))), 3: (K(0, Fr(1, 2)), K(0, Fr(1, 2))),
            4: (K(Fr(1, 2)), K(0, 0, Fr(1, 2))), 5: (K(0, -Fr(1, 4), 0, Fr(1, 4)), K(0, Fr(1, 4), 0, Fr(1, 4)))}
    q, r = divmod(k, 6); c, s = base[r]
    for _ in range(q): c, s = -s, c
    return c, s
CS = [cs(k) for k in range(24)]
def angle_units(cv, sv):
    for k in range(24):
        if CS[k][0] == cv and CS[k][1] == sv: return k
    return None
def rot(e, f, k):  # direction at k*15 deg from e towards f (f = r x e)
    c, s = CS[k % 24]; return vadd(vsc(c, e), vsc(s, f))

# ------------------------------------------------------------------ germs of the solid
def solid_germs(P):
    V, F = hull(P); germs = []
    dihs = set()
    for v in V:
        fs = [(n, vs) for n, d, vs in F if v in vs]
        nbr = []
        for (n1, v1), (n2, v2) in itertools.combinations(fs, 2):
            c = [p for p in v1 if p in v2]
            if len(c) == 2: nbr.append((next(p for p in c if p != v), n1, n2))
        rays = []; edges = []
        for w, n1, n2 in nbr:
            u = unit(isub(w, v)); rays.append(u)
            ws = []
            for n in (n1, n2):
                nu = unit(tuple(-x for x in n))       # inward unit normal
                t = vcross(nu, u)
                # the other neighbour of v in that face
                face = next(vs for nn, vs in fs if nn == n)
                other = [q for q, a, b in nbr if q != w and q in face][0]
                if vdot(t, unit(isub(other, v))).sign() < 0: t = vneg(t)
                ws.append((t, nu))
            cd = vdot(ws[0][0], ws[1][0]); sd = vdot(vcross(ws[0][0], ws[1][0]), u)
            k = angle_units(cd, sd if sd.sign() >= 0 else -sd)
            assert k is not None, 'dihedral not a multiple of 15 deg'
            dihs.add(k)
            edges.append((u, ws[0], ws[1], k))
        normals = [unit(tuple(-x for x in n)) for n, vs in fs]
        ksum = sum(e[3] for e in edges) - 12*(len(edges) - 2)
        ends = [tuple(K(x) for x in isub(w, v)) for w, n1, n2 in nbr]
        faces = [(unit(tuple(-x for x in n)), [tuple(K(x) for x in isub(q, v)) for q in vs]) for n, vs in fs]
        germs.append(dict(v=v, rays=rays, normals=normals, edges=edges, units=ksum, ends=ends, faces=faces))
    return germs, sorted(dihs)

def place_cone(g, edge, first, r, e, f):
    u, wa, wb, k = edge
    w1, w2 = (wa, wb) if first == 0 else (wb, wa)
    tau = 1 if vdot(vcross(w1[0], w2[0]), u).sign() > 0 else -1
    A = [u, w1[0], vcross(u, w1[0])]
    B = [r, e, vsc(K(tau), f)]
    def Q(x):  # Q = B A^T
        cs_ = [vdot(a, x) for a in A]
        return tuple(sum((B[j][i]*cs_[j] for j in range(3)), K(0)) for i in range(3))
    return dict(kind='cone', v=g['v'], normals=[Q(n) for n in g['normals']], gens=[Q(x) for x in g['rays']],
                rays=[Q(x) for x in g['rays']], units=g['units'], mirror=(tau < 0))
def place_lune(r, e, f, k):
    ed = rot(e, f, k); c, s = CS[k]
    n1 = f; n2 = vadd(vsc(s, e), vsc(-c, f))
    return dict(kind='lune', normals=[n1, n2], gens=[r, vneg(r), e, ed], rays=[r, vneg(r)], units=2*k, mirror=False)

def separated(A, B):
    cands = list(A['normals']) + list(B['normals'])
    for x in A['gens']:
        for y in B['gens']:
            c = vcross(x, y)
            if any(t.key() != (0, 0, 0, 0) for t in c): cands.append(c)
    for y in cands:
        sa = [vdot(y, g).sign() for g in A['gens']]; sb = [vdot(y, g).sign() for g in B['gens']]
        if all(t <= 0 for t in sa) and all(t >= 0 for t in sb): return True
        if all(t >= 0 for t in sa) and all(t <= 0 for t in sb): return True
    return False

def perp_basis(r):
    # some unit-free e perpendicular to r is not needed: sectors give their own directions
    pass

def sector(piece, r):
    """('in') if r interior; None if r outside; else (start dir, size units) ccw around r."""
    act = [];
    for n in piece['normals']:
        s = vdot(n, r).sign()
        if s < 0: return None
        if s == 0: act.append(n)
    if not act: return 'in'
    if len(act) == 1:
        n = act[0]; t = vcross(r, n)   # direction in the face plane, perpendicular to r
        # half-plane {x: n.x >= 0} around r: from t ccw (towards r x t = n side) by 180? r x t = r x (r x n) = -n (unit r)
        # so ccw from t goes towards -n: start at -t instead
        return (vneg(t), 12)
    # r lies on an edge: two (or more) active planes; find the two bounding in-plane directions
    if piece['kind'] == 'lune':
        e, ed = piece['gens'][2], piece['gens'][3]
        f = vcross(r, e)
        k = piece['units'] // 2
        if veq(r, piece['gens'][0]):
            return (e, k)
        else:  # r = -a: orientation reverses; the sector runs from ed to e ccw around -a
            return (ed, k)
    for ed in piece['edges_placed']:
        u, w1, w2, k = ed
        if veq(u, r):
            if vdot(vcross(w1, w2), r).sign() > 0: return (w1, k)
            return (w2, k)
    raise RuntimeError('ray on several faces but not an edge')

def finalize(piece, g=None, Qmap=None):
    return piece

def f2f_ok(c, t):
    # shared ray => same edge (same endpoint); shared ray with a face on the same side of it in the same plane => same face
    for i, r in enumerate(c['rays']):
        for j, q in enumerate(t['rays']):
            if veq(r, q):
                if not veq(c['ends'][i], t['ends'][j]): return False
    # faces with opposite normals whose polygons share a ray and the same in-face direction must coincide:
    # test: opposite normals and the two vertex sets share >= 2 non-origin vertex directions collinear... use exact rule:
    for n1, F1 in c['faces']:
        for n2, F2 in t['faces']:
            if veq(n1, vneg(n2)):
                if F1 == F2: continue
                # overlapping in 2D? sample: a vertex of one strictly inside the other polygon's cone, or a shared ray
                # with the two polygons on the same side.  Conservative: reject only if they share an edge ray and lie
                # on the same side of it.
                for r in c['rays']:
                    if vdot(r, n1).sign() != 0: continue
                    if not any(veq(r, q) for q in t['rays']): continue
                    # in-face sides: centroid directions of the two polygons relative to r
                    s1 = sum_side(F1, r, n1); s2 = sum_side(F2, r, n1)
                    if s1 != 0 and s1 == s2: return False
    return True
def sum_side(F, r, n):
    # side of the polygon F (vertex keys) relative to the line r in the plane with normal n
    tot = [K(0), K(0), K(0)]
    for key in F:
        x = tuple(K(*k) for k in key)
        tot = [a + b for a, b in zip(tot, x)]
    return vdot(vcross(r, tuple(tot)), n).sign()
DECOMP = {}
def decomps(g, parts):
    key = (g, parts)
    if key in DECOMP: return DECOMP[key]
    res = set()
    if g == 0: res = {()}
    else:
        for p in parts:
            if p <= g:
                for t in decomps(g - p, parts): res.add(tuple(sorted(t + (p,))))
    DECOMP[key] = res; return res

def search(P, vidx, cap=10**6, verbose=False):
    germs, dihs = solid_germs(P)
    parts = tuple(sorted(set(dihs)))   # face to face: no 180, no lunes, no half-spaces
    def cone_with_edges(pc, g, edge, first, r, e, f):
        return pc
    # placed pieces need edges in placed coordinates: recompute by mapping
    def make_cone(g, edge, first, r, e, f):
        u, wa, wb, k = edge
        w1, w2 = (wa, wb) if first == 0 else (wb, wa)
        tau = 1 if vdot(vcross(w1[0], w2[0]), u).sign() > 0 else -1
        A = [u, w1[0], vcross(u, w1[0])]; B = [r, e, vsc(K(tau), f)]
        def Q(x):
            c_ = [vdot(a, x) for a in A]
            return tuple(sum((B[j][i]*c_[j] for j in range(3)), K(0)) for i in range(3))
        pe = [(Q(uu), Q(x1[0]), Q(x2[0]), kk_) for uu, x1, x2, kk_ in g["edges"]]
        return dict(ends=[Q(x) for x in g["ends"]], faces=[(Q(n), frozenset(vkey(Q(x)) for x in vs)) for n, vs in g["faces"]], kind="cone", v=g["v"], normals=[Q(n) for n in g['normals']], gens=[Q(x) for x in g['rays']],
                    rays=[Q(x) for x in g['rays']], units=g['units'], mirror=(tau < 0), edges_placed=pe)
    g0 = germs[vidx]
    start = dict(ends=g0["ends"], faces=[(n, frozenset(vkey(x) for x in vs)) for n, vs in g0["faces"]], kind="cone", v=g0["v"], normals=g0['normals'], gens=g0['rays'], rays=g0['rays'], units=g0['units'],
                 mirror=False, edges_placed=[(u, w1[0], w2[0], k) for u, w1, w2, k in g0['edges']])
    out = dict(complete=[], flex=[], states=0, dead_gap=0, dead_overlap=0, dead_area=0)
    def rec(T, tot):
        out['states'] += 1
        if out['states'] > cap: raise RuntimeError('cap')
        if tot > 48: out['dead_area'] += 1; return
        rays = []
        for t in T:
            for r in t['rays']:
                if not any(veq(r, q) for q in rays): rays.append(r)
        best = None; anyopen = False
        for r in rays:
            secs = []; closed = False
            for t in T:
                s = sector(t, r)
                if s is None: continue
                if s == 'in': closed = True; break
                secs.append(s)
            if closed: continue
            tot_units = sum(k for _, k in secs)
            if tot_units == 24:
                continue
            anyopen = True
            # order sectors by angle from secs[0] start; compute gaps
            e0 = secs[0][0]; f0 = vcross(r, e0)
            def ang(d):   # exact ordering key: (half, comparison) via sorting with cmp
                return d
            import functools
            def half(d):
                c, s = vdot(d, e0), vdot(d, f0)
                ss, sc = s.sign(), c.sign()
                return 0 if (ss > 0 or (ss == 0 and sc > 0)) else 1
            def cmp(d1, d2):
                h1, h2 = half(d1), half(d2)
                if h1 != h2: return h1 - h2
                x = vdot(vcross(d1, d2), r).sign()
                return -x
            order = sorted(range(len(secs)), key=functools.cmp_to_key(lambda i, j: cmp(secs[i][0], secs[j][0])))
            gaps = []
            for idx, i in enumerate(order):
                s, k = secs[i]; f = vcross(r, s); endd = rot(s, f, k)
                j = order[(idx + 1) % len(order)]; nxt = secs[j][0]
                gk = angle_units(vdot(endd, nxt), vdot(vcross(endd, nxt), r))
                if gk is None: out['dead_gap'] += 1; return       # gap not a multiple of 15 deg
                if len(order) == 1: gk = 24 - k
                gaps.append((endd, gk))
            if sum(g for _, g in gaps) + tot_units != 24:
                out['dead_overlap'] += 1; return
            for endd, gk in gaps:
                if gk == 0: continue
                D = decomps(gk, parts)
                if not D: out['dead_gap'] += 1; return
                if any(12 in d for d in D): continue
                firsts = sorted({p for d in D for p in d})
                if best is None or len(firsts) < len(best[3]): best = (r, endd, gk, firsts)
        if not anyopen:
            if tot == 48: out['complete'].append([(t['kind'], t.get('v'), t['mirror']) for t in T])
            else: out['flex'].append(('all rays closed', tot))
            return
        if best is None:
            out['flex'].append([(t['kind'], t.get('v'), t['mirror']) for t in T]); return
        r, e, gk, firsts = best; f = vcross(r, e)
        for k in firsts:
            cands = []
            for g in germs:
                for edge in g['edges']:
                    if edge[3] != k: continue
                    for first in (0, 1):
                        cands.append(make_cone(g, edge, first, r, e, f))
            seen = set()
            for c in cands:
                key = (frozenset(vkey(n) for n in c['normals']), frozenset(F for n, F in c['faces']))
                if key in seen: continue
                seen.add(key)
                if tot + c['units'] > 48: out['dead_area'] += 1; continue
                if all(separated(c, t) and f2f_ok(c, t) for t in T):
                    rec(T + [c], tot + c['units'])
                else: out['dead_overlap'] += 1
    try:
        rec([start], start['units'])
        out['status'] = 'done'
    except RuntimeError as ex:
        out['status'] = str(ex)
    return germs, out

if __name__ == '__main__':
    S = {s['id']: s['corners'] for s in json.load(open(sys.argv[1]))}
    ids = sys.argv[2].split(',')
    for sid in ids:
        germs, _ = solid_germs(S[sid])
        for vi, g in enumerate(germs):
            if len(sys.argv) > 3 and str(tuple(g['v'])).replace(' ','') not in sys.argv[3].split(';'): continue
            _, out = search(S[sid], vi)
            print(sid, 'corner', g['v'], 'solid angle units(15deg)', g['units'], 'dihedrals', sorted(e[3]*15 for e in g['edges']),
                  '| status', out['status'], 'states', out['states'], 'complete', len(out['complete']), 'flex', len(out['flex']),
                  'dead(gap,overlap,area)', out['dead_gap'], out['dead_overlap'], out['dead_area'], flush=True)
