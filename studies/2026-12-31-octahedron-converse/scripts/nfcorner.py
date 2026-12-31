"""EXACT corner-surround search for an affine octahedron Oct(T) whose coordinates lie in a general real number field L
(built by nfbuild.py).  The search is gxcorner.py's (same branching rule, same FLEX and COMPLETE notions, same exact
separating-plane overlap test); only the number system and the gap test change, as in cyccorner.py.

Field and frame: L = Q(gamma) absolute (nffield.py: canonical polynomials mod P, exact equality; signs by arb balls at a
rigorously refined enclosure of gamma, precision doubled until 0 is excluded).  The frame is cyccorner.py's:
nu_1 = (1, 0, 0), nu_2 = (g12, s12, 0), nu_3 = (g13, (g23 - g12 g13)/s12, sqrt(D)/s12); g_ij, s_ij, sqrt(D) lie in L, so
every unit normal (+-nu_k), unit edge direction ((nu_i x nu_j)/s_ij), in-face edge normal, placement and lune rotation
lies in L^3: no further square roots.

Gap test (the dihedral angles are not rational multiples of pi): a gap between unit directions e, e' about the unit ray r
has exact (cos, sin) = (e . e', (e x e') . r) in L.  Candidate decompositions (multisets of the octahedron's dihedral
angles and pi) are enumerated with arb INTERVAL arithmetic: every multiset whose interval sum meets the interval of the
gap angle (rigorous: a true decomposition always meets it).  Each candidate is then CONFIRMED EXACTLY: the product of
the exact rotations (cos, sin) of its parts must equal the gap's exact (cos, sin) in L (together with the interval
overlap, this proves sum = gap, since |sum - gap| < 2 pi).  A gap with no confirmed decomposition is DEAD.  No float
decides any verdict.  A search that reaches its cap reports `cap` and is never complete.

Usage: python3 nfcorner.py NAME CORNERS [CAP]   (NAME.json from nfbuild.py in ~/octconv/nf; CORNERS u+,v+,w+ or all)"""
import sys, os, math, time, json, itertools, functools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction
from flint import arb, ctx
import nffield as NFm
from nffield import NF, nsign, FLD, set_field
import mq
import gxcorner as X
ctx.prec = 128          # working precision of the ball-first sign tests (rigorous at any precision)

KNOWN = []
def nunit(x):
    for U in KNOWN:
        if X.viszero(X.vcross(U, x)) and nsign(X.vdot(U, x)) > 0: return U
    raise RuntimeError('unit: direction is not a known unit vector')
def vkey(u): return tuple(c.key() for c in u)

def patch():
    X.sign = nsign; X.unit = nunit; X.vkey = vkey
    X.Z = NF(); X.ONE = NF.rat(1); X.PI = X.Angle(-X.ONE, X.Z, math.pi)
    X.MQ = NF; mq.MQ = NF

def det3(r0, r1, r2): return X.vdot(r0, X.vcross(r1, r2))

def load(nm):
    info = json.load(open(os.path.expanduser('~/octconv/nf/%s.json' % nm)))
    set_field(info['P'], Fraction(info['root'][0]), Fraction(info['root'][1]))
    patch()
    el = {k: NF.from_list(v) for k, v in info['el'].items()}
    return info, el

def octa(el):
    """cyccorner.octa_from_T with g_ij, s_ij, sqrt(D) given (faces 1..4 = indices 0..3)"""
    Z, O = X.Z, X.ONE
    g = {}; s = {}
    for i in range(4):
        for j in range(i + 1, 4):
            g[i, j] = g[j, i] = el['g%d%d' % (i, j)]; s[i, j] = s[j, i] = el['s%d%d' % (i, j)]
    sqrtD = el['sqrtD']
    D = 1 + 2 * g[0, 1] * g[0, 2] * g[1, 2] - g[0, 1] * g[0, 1] - g[0, 2] * g[0, 2] - g[1, 2] * g[1, 2]
    assert (sqrtD * sqrtD - D).iszero() and nsign(sqrtD) > 0
    for k in s: assert (s[k] * s[k] + g[k] * g[k] - O).iszero() and nsign(s[k]) > 0
    nu1 = (O, Z, Z); nu2 = (g[0, 1], s[0, 1], Z)
    nu3 = (g[0, 2], (g[1, 2] - g[0, 1] * g[0, 2]) / s[0, 1], sqrtD / s[0, 1])
    nus = [nu1, nu2, nu3]
    for i in range(3):
        for j in range(3):
            assert (X.vdot(nus[i], nus[j]) - (O if i == j else g[i, j])).iszero()
    G3 = [[O if i == j else g[i, j] for j in range(3)] for i in range(3)]
    rhs = [-g[0, 3], -g[1, 3], -g[2, 3]]
    def d3(m): return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
                       + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))
    dG = d3(G3); assert (dG - D).iszero()
    A = []
    for c in range(3):
        m = [[rhs[i] if j == c else G3[i][j] for j in range(3)] for i in range(3)]
        A.append(d3(m) / dG)
    A.append(O)
    assert all(nsign(x) > 0 for x in A), 'not a tetrahedron'
    nu4 = X.vneg(X.vadd(X.vadd(X.vsc(A[0], nu1), X.vsc(A[1], nu2)), X.vsc(A[2], nu3)))
    nus.append(nu4)
    assert (X.vdot(nu4, nu4) - O).iszero()
    for k in range(3): assert (X.vdot(nu4, nus[k]) - g[k, 3]).iszero()
    KNOWN.clear()
    for v in nus: KNOWN.extend([v, X.vneg(v)])
    for i, j in itertools.combinations(range(4), 2):
        e = X.vsc(s[i, j].inv(), X.vcross(nus[i], nus[j]))
        assert (X.vdot(e, e) - O).iszero()
        KNOWN.extend([e, X.vneg(e)])
    m = [X.vsc(A[k], nus[k]) for k in range(4)]
    n0, n1, n2, n3 = X.vneg(m[3]), m[0], m[1], m[2]
    h = NF.rat(Fraction(1, 2))
    aa, bb, cc = X.vsc(h, X.vsub(n0, n1)), X.vsc(h, X.vsub(n0, n2)), X.vsc(h, X.vsub(n0, n3))
    dd = det3(aa, bb, cc).inv()
    u = X.vsc(dd, X.vcross(bb, cc)); v = X.vsc(dd, X.vcross(cc, aa)); w = X.vsc(dd, X.vcross(aa, bb))
    for p, q in itertools.product((aa, bb, cc), (u, v, w)):
        t = X.vdot(p, q); assert t.iszero() or (t - O).iszero()
    return u, v, w

# ---------------------------------------------------------------- ball-first sign tests (same results as gxcorner's)
# A sign is read from the rigorous ball (cached per element) when the ball excludes 0; otherwise it is decided by the
# exact element (nsign).  So every sign equals the exact sign; only the work is reduced.
def bvec(u): return tuple(c.qb() for c in u)
def bdot(ub, vb): return ub[0] * vb[0] + ub[1] * vb[1] + ub[2] * vb[2]
def bcross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def sdot(u, v):
    b = bdot(bvec(u), bvec(v))
    if b > 0: return 1
    if b < 0: return -1
    return nsign(X.vdot(u, v))
def striple(a, b, c):
    """sign of (a x b) . c"""
    t = bdot(bcross(bvec(a), bvec(b)), bvec(c))
    if t > 0: return 1
    if t < 0: return -1
    return nsign(X.vdot(X.vcross(a, b), c))

_KC = {}
def K(v):
    """canonical exact key of a vector (equal vectors have equal keys), cached per object (object kept alive)"""
    t = _KC.get(id(v))
    if t is None or t[0] is not v:
        t = (v, vkey(v)); _KC[id(v)] = t
    return t[1]

def fsector(piece, r, angles):
    act = []
    for n in piece['normals']:
        s = sdot(n, r)
        if s < 0: return None
        if s == 0: act.append(n)
    if not act: return 'in'
    if len(act) == 1:
        return (X.vneg(X.vcross(r, act[0])), X.PI)
    if piece['kind'] == 'lune':
        if K(r) == K(piece["gens"][0]): return (piece['gens'][2], angles[piece['k']])
        return (piece['gens'][3], angles[piece['k']])
    rk = K(r)
    for u, w1, w2, k in piece["edges_placed"]:
        if K(u) == rk:
            if striple(w1, w2, r) > 0: return (w1, angles[k])
            return (w2, angles[k])
    raise RuntimeError('ray on several faces but not an edge')

def fseparated(A, B):
    """gxcorner.separated with ball-first signs and early exit (a pure predicate: same value)"""
    Ag, Bg = A['gens'], B['gens']
    Agb, Bgb = [bvec(g) for g in Ag], [bvec(g) for g in Bg]
    def test(y, yb, yexact):
        p1 = p2 = True                      # p1: A <= 0 <= B ; p2: A >= 0 >= B
        for gl, gbl, side in ((Ag, Agb, 0), (Bg, Bgb, 1)):
            for g, gb in zip(gl, gbl):
                b = bdot(yb, gb)
                if b > 0: t = 1
                elif b < 0: t = -1
                else: t = nsign(X.vdot(yexact(), g))
                if side == 0:
                    if t > 0: p1 = False
                    if t < 0: p2 = False
                else:
                    if t < 0: p1 = False
                    if t > 0: p2 = False
                if not p1 and not p2: return False
        return True
    for n in list(A['normals']) + list(B['normals']):
        if test(n, bvec(n), lambda n=n: n): return True
    for x, xb in zip(Ag, Agb):
        for y, yb in zip(Bg, Bgb):
            cb = bcross(xb, yb)
            memo = []
            def ex(x=x, y=y, memo=memo):
                if not memo: memo.append(X.vcross(x, y))
                return memo[0]
            if not any(c > 0 or c < 0 for c in cb):
                if X.viszero(ex()): continue
            if test(None, cb, ex): return True
    return False

# ---------------------------------------------------------------- exact gap decompositions
PREC = 192
def aball(c, s_, prec):
    """rigorous ball for the angle in (0, 2pi) with exact (cos, sin) = (c, s_), unit vector, not angle 0"""
    sg = nsign(s_)
    old = ctx.prec; ctx.prec = prec
    if sg == 0:
        assert (c + 1).iszero(); b = arb.pi()
    else:
        b = arb.atan2(s_.ball(prec), c.ball(prec))
        if sg < 0: b = b + 2 * arb.pi()
    ctx.prec = old
    return b

class Gaps:
    def __init__(s, angles):
        s.angles = angles; s.cache = {}; s.prod = {}; s.stats = dict(gaps=0, cand=0, confirmed=0, rejected=0)
        s.parts = [(i, A.c, A.s) for i, A in enumerate(angles)] + [(-1, X.ONE * -1, X.Z)]
        s.pballs = {}
    def pball(s, prec):
        if prec not in s.pballs:
            s.pballs[prec] = [aball(c, sn, prec) for _, c, sn in s.parts]
        return s.pballs[prec]
    def exact_rot(s, combo):
        if combo not in s.prod:
            if not combo: z = (X.ONE, X.Z)
            else:
                z0 = s.exact_rot(combo[:-1]); i = combo[-1]
                A = (X.ONE * -1, X.Z) if i == -1 else (s.angles[i].c, s.angles[i].s)
                z = (z0[0] * A[0] - z0[1] * A[1], z0[0] * A[1] + z0[1] * A[0])
            s.prod[combo] = z
        return s.prod[combo]
    def decomps(s, c, s_):
        key = (c.key(), s_.key())
        if key in s.cache: return s.cache[key]
        s.stats['gaps'] += 1
        prec = PREC
        while True:
            phi = aball(c, s_, prec); pb = s.pball(prec)
            if phi.rad() < arb(2) ** -40 and all(b.rad() < arb(2) ** -40 for b in pb): break
            prec *= 2
        old = ctx.prec; ctx.prec = prec
        cands = []
        idx = [p[0] for p in s.parts]
        def rec(j, tot, acc):
            if j == len(idx):
                if acc and tot.overlaps(phi): cands.append(tuple(acc))
                return
            k = 0
            while True:
                t = tot + k * pb[j]
                if t > phi: break                    # certainly larger: prune
                rec(j + 1, t, acc + [idx[j]] * k); k += 1
                if k > 64: raise RuntimeError('enumeration runaway')
        rec(0, arb(0), [])
        ctx.prec = old
        out = []
        for cb in cands:
            s.stats['cand'] += 1
            z = s.exact_rot(cb)
            if (z[0] - c).iszero() and (z[1] - s_).iszero(): out.append(cb); s.stats['confirmed'] += 1
            else: s.stats['rejected'] += 1
        s.cache[key] = out
        return out

_MC = {}
def fmake_cone(g, edge, first, r, e, f, angles):
    """gxcorner.make_cone with the germ-side coordinates (dot products with the germ frame A) computed once per
    (germ, edge, first); the placed vectors are then B-combinations of them: the same exact vectors."""
    key = (g['v'], id(edge), first)
    h = _MC.get(key)
    if h is None or h[0] is not edge:
        u, wa, wb, k = edge
        w1, w2 = (wa, wb) if first == 0 else (wb, wa)
        tau = 1 if nsign(X.vdot(X.vcross(w1[0], w2[0]), u)) > 0 else -1
        A = [u, w1[0], X.vcross(u, w1[0])]
        co = lambda x: tuple(X.vdot(a, x) for a in A)
        data = dict(tau=tau, A=A, normals=[co(n) for n in g['normals']], rays=[co(x) for x in g['rays']],
                    edges=[(co(uu), co(x1[0]), co(x2[0]), kk) for uu, x1, x2, kk in g['edges']])
        h = _MC[key] = (edge, data)
    d = h[1]; tau = d['tau']
    B = [r, e, X.vsc(NF.rat(tau), f)]
    def Q(c): return tuple(B[0][i] * c[0] + B[1][i] * c[1] + B[2][i] * c[2] for i in range(3))
    rays = [Q(c) for c in d['rays']]
    return dict(kind='cone', v=g['v'], normals=[Q(c) for c in d['normals']], gens=rays, rays=rays,
                edges_placed=[(Q(a), Q(b), Q(c), kk) for a, b, c, kk in d['edges']], A=d['A'], B=B, tau=tau,
                mirror=(tau < 0))


def search(G, angles, start, cap=10 ** 5, keep=False, gaps=None):
    out = dict(complete=[], flex=[], states=0, dead_gap=0, dead_overlap=0)
    vdot, vcross, veq, sign = X.vdot, X.vcross, X.veq, nsign
    gaps = gaps or Gaps(angles)
    SEC = {}; GAPC = {}
    def sec(t, r, rk):
        """fsector, cached per (piece, ray key); the sector end (rotation of its start) is cached with it"""
        h = SEC.get((id(t), rk))
        if h is not None and h[0] is t: return h[1]
        s = fsector(t, r, angles)
        if isinstance(s, tuple):
            e, A = s; s = (e, A, X.rot(e, vcross(r, e), A))
        SEC[(id(t), rk)] = (t, s)            # the piece is kept alive, so its id is never reused
        return s
    def gapd(endd, nxt, r, rk):
        k = (K(endd), K(nxt), rk)
        if k not in GAPC: GAPC[k] = gaps.decomps(vdot(endd, nxt), vdot(vcross(endd, nxt), r))
        return GAPC[k]
    def rec(T):
        out["states"] += 1
        if out["states"] > cap: raise RuntimeError("cap")
        rays = []; rseen = set()
        for t in T:
            for r in t["rays"]:
                rk = K(r)
                if rk not in rseen: rseen.add(rk); rays.append((r, rk))
        best = None; anyopen = False
        for r, rk in rays:
            secs = []; closed = False
            for t in T:
                s = sec(t, r, rk)
                if s is None: continue
                if s == 'in': closed = True; break
                secs.append(s)
            if closed: continue
            e0 = secs[0][0]; f0 = vcross(r, e0)
            def half(d):
                c, s_ = sdot(d, e0), sdot(d, f0)
                return 0 if (s_ > 0 or (s_ == 0 and c > 0)) else 1
            def cmp(d1, d2):
                h1, h2 = half(d1), half(d2)
                if h1 != h2: return h1 - h2
                return -striple(d1, d2, r)
            order = sorted(range(len(secs)), key=functools.cmp_to_key(lambda i, j: cmp(secs[i][0], secs[j][0])))
            gl = []
            for idx, i in enumerate(order):
                s, A, endd = secs[i]
                nxt = secs[order[(idx + 1) % len(order)]][0]
                if K(endd) == K(nxt): continue
                gl.append((endd, nxt))
            if not gl: continue
            anyopen = True
            for endd, nxt in gl:
                D = gapd(endd, nxt, r, rk)
                if not D: out['dead_gap'] += 1; return
                if any(-1 in d for d in D): continue
                firsts = sorted({p for d in D for p in d})
                if best is None or len(firsts) < len(best[2]): best = (r, endd, firsts)
        if not anyopen:
            out['complete'].append(list(T) if keep else len(T)); return
        if best is None:
            out['flex'].append(len(T)); return
        r, e, firsts = best; f = vcross(r, e)
        for k in firsts:
            cands = [X.place_lune(r, e, f, k, angles)]
            for g in G.values():
                for edge in g['edges']:
                    if edge[3] != k: continue
                    for first in (0, 1): cands.append(fmake_cone(g, edge, first, r, e, f, angles))
            seen = set()
            for c in cands:
                key = frozenset(vkey(n) for n in c['normals'])
                if key in seen: continue
                seen.add(key)
                if all(fseparated(c, t) for t in T): rec(T + [c])
                else: out['dead_overlap'] += 1
    try:
        rec(list(start)); out['status'] = 'done'
    except RuntimeError as ex:
        if str(ex) != 'cap': raise
        out['status'] = 'cap'
    out['gapstats'] = dict(gaps.stats)
    return out

def build(nm):
    info, el = load(nm)
    u, v, w = octa(el)
    C, faces = X.octa(u, v, w)
    G, angles = X.germs_of(C, faces)
    return info, C, faces, G, angles

if __name__ == '__main__':
    nm = sys.argv[1]
    corners = sys.argv[2].split(',') if len(sys.argv) > 2 and sys.argv[2] != 'all' else ['u+', 'v+', 'w+']
    cap = int(sys.argv[3]) if len(sys.argv) > 3 else 20000
    t0 = time.time()
    info, C, faces, G, angles = build(nm)
    print('[%s] field degree %d | octahedron dihedral angles (deg) %s | setup %.1fs' % (
        nm, FLD.deg, sorted(round(A.v * 180 / math.pi, 6) for A in angles), time.time() - t0), flush=True)
    gaps = Gaps(angles)
    for p in corners:
        t1 = time.time()
        out = search(G, angles, [X.start_piece(G[p])], cap=cap, gaps=gaps)
        sa = (sum(angles[e[3]].v for e in G[p]['edges']) - 2 * math.pi) * 180 / math.pi
        dead = out['status'] == 'done' and not out['complete'] and not out['flex']
        print('   %s solid angle %.4f deg | status %s states %d complete %d flex %d dead(gap,overlap) %d %d | gaps %s | %.1fs%s' % (
            p, sa, out['status'], out['states'], len(out['complete']), len(out['flex']), out['dead_gap'],
            out['dead_overlap'], out['gapstats'], time.time() - t1,
            '  => EXACT: this corner cannot be surrounded' if dead else ''), flush=True)
