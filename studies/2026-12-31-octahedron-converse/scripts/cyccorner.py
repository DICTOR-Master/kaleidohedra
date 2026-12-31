"""EXACT corner-surround search for affine octahedra whose dihedral angles are rational multiples of pi (the shapes of
numcorners.py, which runs the same search with 50-digit floats).  The search itself is gxcorner.py's; only the number
system and the gap recognition change.

Field.  The tetrahedron T has dihedral angles alpha_ij = pi a_ij / N.  Put K = Q(theta), theta = 2 cos(pi / (2N)), the
real cyclotomic field Q(zeta_4N)+; it contains cos(k pi / N) = T_2k / 2 and sin(k pi / N) = T_(N-2k) / 2, where
T_j = 2 cos(j pi / (2N)) (T_0 = 2, T_1 = theta, T_(j+1) = theta T_j - T_(j-1)).  The unit outer normals nu_1..nu_4 of T
satisfy nu_k . nu_l = G_kl = -cos alpha_kl.  In the orthonormal frame
    nu_1 = (1, 0, 0),  nu_2 = (g12, s12, 0),  nu_3 = (g13, (g23 - g12 g13) / s12, sqrt(D) / s12),
with s12 = sin alpha_12 and D = det G[1..3, 1..3] in K, every coordinate lies in F = K(sqrt D) (F = K when D is a square
in K; decided with PARI's nfroots).  nu_4 = -(A1 nu_1 + A2 nu_2 + A3 nu_3) with (A1, A2, A3, 1) the kernel of G (exact
linear algebra in K; nu_4 . nu_4 = 1 and nu_4 . nu_k = g_k4 are asserted exactly).  The octahedron is built as in
numcorners.py (n1..n3 = A_k nu_k, n0 = nu_4 ... dual basis).  Every unit vector the search uses lies in F^3:
unit face normals are +-nu_k, unit edge directions are +-(nu_i x nu_j) / sin alpha_ij, in-face edge normals are
nu x e; the placements are orthogonal maps between orthonormal frames of such vectors, and lunes rotate by angles whose
cos and sin lie in K.  So the whole search runs in F^3 with no further square roots.

Exactness.  An element of F is a pair (x, y) of polynomials over Q in theta reduced modulo the minimal polynomial of
theta (flint's cos_minpoly), meaning x + y sqrt(D); this form is canonical, so zero tests and equality are exact.  The
sign of a nonzero element comes from arb ball arithmetic (rigorous enclosures of theta and sqrt(D)), with the precision
doubled until the ball excludes 0; this terminates because a nonzero element of a number field has a nonzero image
under the real embedding.  Gap recognition: every angle of every germ is k pi / N for an integer k (each dihedral angle
of the octahedron is identified EXACTLY by its (cos, sin) pair from a table); a gap between unit directions e, e' about
the unit ray r has exact (cos, sin) = (e . e', (e x e') . r); the gap is accepted as m pi / N only if this pair equals
(cos m pi / N, sin m pi / N) exactly, else it is DEAD (every sum of dihedral angles and pi is a multiple of pi / N).
Decompositions are then integer partitions of m.  No float decides any verdict; floats are used only for printing.
A search that reaches its cap reports `cap` and is never counted as complete.

Usage: python3 cyccorner.py kkpr.txt WHICH [CORNERS] [CAP]
   WHICH: survivor indices as in numcorners.py (0 = Y, 1..28 sporadic), e.g. 0 or 3,5,9 or 1-28;
          'controls' = 8-V at 60 and 90 degrees; 'X' or 'T0' = the grid shapes settled by gxcorner.py (X also runs the
          two-corner argument of settle_x.py at its 150-degree corner).
   CORNERS: u+,v+,w+ (default all three); CAP: states per corner (default 20000)."""
import sys, os, math, time, itertools, functools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction
from flint import fmpq_poly, fmpz_poly, fmpq, arb, ctx
import cypari2
import mq
import gxcorner as X

PARI = cypari2.Pari()

# ---------------------------------------------------------------- the field F = K(sqrt D)
class Fld: pass
FLD = Fld()

def setup_field(N):
    FLD.N = N; FLD.M = 4 * N
    FLD.P = fmpq_poly(fmpz_poly.cos_minpoly(FLD.M)); FLD.deg = FLD.P.degree()
    FLD.D = None; FLD.Dsq = None; FLD.balls = {}
    th = fmpq_poly([0, 1]) % FLD.P
    T = [fmpq_poly([2]), th]
    for j in range(1, FLD.M + 1): T.append((th * T[j] - T[j - 1]) % FLD.P)
    FLD.T = T

def Tj(j):
    j = abs(j) % FLD.M
    return FLD.T[j]

def kcos(k): return NF(Tj(2 * k) * fmpq(1, 2))
def ksin(k): return NF(Tj(FLD.N - 2 * k) * fmpq(1, 2))

def theta_ball(prec):
    if prec not in FLD.balls:
        old = ctx.prec; ctx.prec = prec
        th = 2 * arb.cos_pi(arb(1) / (2 * FLD.N))
        sd = None
        if FLD.D is not None and FLD.Dsq is None:
            dv = pev(FLD.D, th); assert dv > 0; sd = dv.sqrt()
        FLD.balls[prec] = (th, sd); ctx.prec = old
    return FLD.balls[prec]

def pev(p, t):
    """rigorous ball for the fmpq_poly p at the ball t"""
    return p.numer()(t) / arb(int(p.denom()))

ZP = fmpq_poly([])

class NF:
    __slots__ = ('x', 'y')
    def __init__(s, x=None, y=None):
        s.x = ZP if x is None else x; s.y = ZP if y is None else y
    @staticmethod
    def rat(q):
        q = Fraction(q); return NF(fmpq_poly([fmpq(q.numerator, q.denominator)]))
    def __add__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return NF(s.x + o.x, s.y + o.y)
    __radd__ = __add__
    def __neg__(s): return NF(-s.x, -s.y)
    def __sub__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return NF(s.x - o.x, s.y - o.y)
    def __rsub__(s, o): return NF.rat(o) - s
    def __mul__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        P = FLD.P
        if s.y.is_zero() and o.y.is_zero(): return NF((s.x * o.x) % P)
        x = (s.x * o.x + ((s.y * o.y) % P) * FLD.D) % P
        y = (s.x * o.y + s.y * o.x) % P
        return NF(x, y)
    __rmul__ = __mul__
    def inv(s):
        P = FLD.P
        den = (s.x * s.x - ((s.y * s.y) % P) * FLD.D) % P if not s.y.is_zero() else s.x
        g, a, b = den.xgcd(P); assert g.degree() == 0 and not g.is_zero()
        di = (a * (1 / g.coeffs()[0])) % P
        if s.y.is_zero(): return NF(di)
        return NF((s.x * di) % P, (-s.y * di) % P)
    def __truediv__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return s * o.inv()
    def iszero(s): return s.x.is_zero() and s.y.is_zero()
    def isrational(s): return s.y.is_zero() and s.x.degree() <= 0
    def key(s): return (tuple(s.x.coeffs()), tuple(s.y.coeffs()))
    def ball(s, prec):
        th, sd = theta_ball(prec)
        old = ctx.prec; ctx.prec = prec
        b = pev(s.x, th)
        if not s.y.is_zero(): b = b + pev(s.y, th) * sd
        ctx.prec = old
        return b
    def f(s): return float(s.ball(128).mid())
    def __repr__(s): return '(%s) + (%s)*sqrtD' % (s.x, s.y)

def nsign(e):
    if e.iszero(): return 0
    prec = 128
    while True:
        b = e.ball(prec)
        if b > 0: return 1
        if b < 0: return -1
        prec *= 2

def vkey(u): return tuple(c.key() for c in u)

KNOWN = []
def nunit(x):
    for U in KNOWN:
        if X.viszero(X.vcross(U, x)) and nsign(X.vdot(U, x)) > 0: return U
    raise RuntimeError('unit: direction is not a known unit vector')

def patch():
    X.sign = nsign; X.unit = nunit; X.vkey = vkey
    X.Z = NF(); X.ONE = NF.rat(1); X.PI = X.Angle(-X.ONE, X.Z, math.pi); X.PI.k = FLD.N
    X.MQ = NF; mq.MQ = NF

def det3(r0, r1, r2): return X.vdot(r0, X.vcross(r1, r2))

# ---------------------------------------------------------------- the octahedron from T
def octa_from_T(N, a):
    """a = (a12, a34, a13, a24, a14, a23) in units pi/N; the convention of numcorners.py (G_ij = -cos alpha_ij)"""
    setup_field(N)
    a12, a34, a13, a24, a14, a23 = a
    g = {}
    for (k, l), t in {(1, 2): a12, (3, 4): a34, (1, 3): a13, (2, 4): a24, (1, 4): a14, (2, 3): a23}.items():
        g[(k, l)] = g[(l, k)] = -kcos(t)
    s12 = ksin(a12)
    assert (s12 * s12 - (1 - g[1, 2] * g[1, 2])).iszero()
    D = 1 + 2 * g[1, 2] * g[1, 3] * g[2, 3] - g[1, 2] * g[1, 2] - g[1, 3] * g[1, 3] - g[2, 3] * g[2, 3]
    assert D.y.is_zero()
    FLD.D = D.x; patch()
    # is D a square in K?  (PARI nfroots over nf = Q[y]/(P(y)))
    ps = lambda p: '+'.join('(%s)*y^%d' % (c, i) for i, c in enumerate(p.coeffs())) or '0'
    nf = PARI.nfinit(PARI(ps(FLD.P)))
    rts = PARI.nfroots(nf, PARI('x^2 - (%s)' % ps(FLD.D)))
    if len(rts) > 0:
        cs = [Fraction(str(c)) for c in PARI.Vecrev(PARI.lift(rts[0]))]
        r = NF(fmpq_poly([fmpq(c.numerator, c.denominator) for c in cs]) % FLD.P)
        assert (r * r - D).iszero()
        if nsign(r) < 0: r = -r
        FLD.Dsq = r; sqrtD = r
    else:
        sqrtD = NF(ZP, fmpq_poly([1]))
    assert nsign(D) > 0
    Z, O = X.Z, X.ONE
    nu1 = (O, Z, Z); nu2 = (g[1, 2], s12, Z)
    y3 = (g[2, 3] - g[1, 2] * g[1, 3]) / s12
    nu3 = (g[1, 3], y3, sqrtD / s12)
    nus = [nu1, nu2, nu3]
    for i in range(3):
        for j in range(3):
            assert (X.vdot(nus[i], nus[j]) - (O if i == j else g[i + 1, j + 1])).iszero()
    # kernel (A1, A2, A3, 1): G3 A = -(g14, g24, g34), Cramer
    G3 = [[O if i == j else g[i + 1, j + 1] for j in range(3)] for i in range(3)]
    rhs = [-g[1, 4], -g[2, 4], -g[3, 4]]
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
    for k in range(3): assert (X.vdot(nu4, nus[k]) - g[k + 1, 4]).iszero()
    KNOWN.clear()
    for v in nus: KNOWN.extend([v, X.vneg(v)])
    for i, j in itertools.combinations(range(4), 2):
        aij = {(0, 1): a12, (2, 3): a34, (0, 2): a13, (1, 3): a24, (0, 3): a14, (1, 2): a23}[(i, j)]
        e = X.vsc(ksin(aij).inv(), X.vcross(nus[i], nus[j]))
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

def label_angles(angles):
    """attach the exact integer k (angle = k pi / N) to every dihedral angle; exact (cos, sin) table lookup"""
    N = FLD.N
    tab = {}
    for k in range(2 * N):
        tab.setdefault((kcos(k).key(), ksin(k).key()), k)
    FLD.tab = tab
    for A in angles:
        k = tab.get((A.c.key(), A.s.key()))
        assert k is not None, 'dihedral angle is not a multiple of pi/N'
        A.k = k; A.v = k * math.pi / N

def build(N, a):
    u, v, w = octa_from_T(N, a)
    C, faces = X.octa(u, v, w)
    G, angles = X.germs_of(C, faces)
    label_angles(angles)
    return C, faces, G, angles

# ---------------------------------------------------------------- exact search (gxcorner.search, exact gaps)
def idecomps(m, parts):
    """all multisets of part indices (index -1 = pi) with integer sum m (units pi/N); order as gxcorner.decomps"""
    vals = [(i, A.k) for i, A in enumerate(parts)] + [(-1, FLD.N)]
    out = []
    def rec(j, s, acc):
        if j == len(vals):
            if s == m and acc: out.append(tuple(acc))
            return
        i, x = vals[j]; k = 0
        while s + k * x <= m:
            rec(j + 1, s + k * x, acc + [i] * k); k += 1
    rec(0, 0, [])
    return out

def search(G, angles, start, cap=10 ** 5, keep=True):
    out = dict(complete=[], flex=[], states=0, dead_gap=0, dead_overlap=0)
    vdot, vcross, veq, sign = X.vdot, X.vcross, X.veq, nsign
    def rec(T):
        out['states'] += 1
        if out['states'] > cap: raise RuntimeError('cap')
        rays = []
        for t in T:
            for r in t['rays']:
                if not any(veq(r, q) for q in rays): rays.append(r)
        best = None; anyopen = False
        for r in rays:
            secs = []; closed = False
            for t in T:
                s = X.sector(t, r, angles)
                if s is None: continue
                if s == 'in': closed = True; break
                secs.append(s)
            if closed: continue
            e0 = secs[0][0]; f0 = vcross(r, e0)
            def half(d):
                c, s_ = sign(vdot(d, e0)), sign(vdot(d, f0))
                return 0 if (s_ > 0 or (s_ == 0 and c > 0)) else 1
            def cmp(d1, d2):
                h1, h2 = half(d1), half(d2)
                if h1 != h2: return h1 - h2
                return -sign(vdot(vcross(d1, d2), r))
            order = sorted(range(len(secs)), key=functools.cmp_to_key(lambda i, j: cmp(secs[i][0], secs[j][0])))
            gaps = []
            for idx, i in enumerate(order):
                s, A = secs[i]; f = vcross(r, s); endd = X.rot(s, f, A)
                nxt = secs[order[(idx + 1) % len(order)]][0]
                if veq(endd, nxt): continue
                m = FLD.tab.get((vdot(endd, nxt).key(), vdot(vcross(endd, nxt), r).key()))
                gaps.append((endd, nxt, m))
            if not gaps: continue
            anyopen = True
            for endd, nxt, m in gaps:
                D = idecomps(m, angles) if m is not None else []
                if not D: out['dead_gap'] += 1; return
                if any(-1 in d for d in D): continue
                firsts = sorted({p for d in D for p in d})
                if best is None or len(firsts) < len(best[3]): best = (r, endd, m, firsts)
        if not anyopen:
            out['complete'].append(list(T) if keep else len(T)); return
        if best is None:
            out['flex'].append(len(T)); return
        r, e, m, firsts = best; f = vcross(r, e)
        for k in firsts:
            cands = [X.place_lune(r, e, f, k, angles)]
            for g in G.values():
                for edge in g['edges']:
                    if edge[3] != k: continue
                    for first in (0, 1): cands.append(X.make_cone(g, edge, first, r, e, f, angles))
            seen = set()
            for c in cands:
                key = frozenset(vkey(n) for n in c['normals'])
                if key in seen: continue
                seen.add(key)
                if all(X.separated(c, t) for t in T): rec(T + [c])
                else: out['dead_overlap'] += 1
    try:
        rec(list(start)); out['status'] = 'done'
    except RuntimeError as ex:
        if str(ex) != 'cap': raise
        out['status'] = 'cap'
    return out

# ---------------------------------------------------------------- two-corner argument (settle_x.py, exact here)
def settle(C, faces, G, angles, P, cap=50000):
    import settle_x as SX
    out = search(G, angles, [X.start_piece(G[P])], cap=cap, keep=True)
    lines = ['  settle at %s: status %s, surrounds %d, FLEX %d' % (P, out['status'], len(out['complete']), len(out['flex']))]
    if out['status'] != 'done': return False, lines
    nbrs = sorted({q for f in faces if P in f for q in f if q != P})
    allref = True
    for si, comp in enumerate(out['complete']):
        fixed = []
        for pc in comp[1:]:
            if pc['kind'] != 'cone': continue
            Q = SX.qmap(pc); v = pc['v']
            pos = {q: X.vadd(C[P], Q(X.vsub(C[q], C[v]))) for q in C}
            fixed.append((pc, Q, pos))
        nl = sum(1 for pc in comp if pc['kind'] == 'lune')
        lines.append('   surround %d: original + %d fixed copies (corner at P) + %d lunes (ignored)' % (si + 1, len(fixed), nl))
        refuted = False
        for Pn in nbrs:
            pt = C[Pn]; germs = [X.start_piece(G[Pn])]; why = None
            for pc, Q, pos in fixed:
                wh = SX.where(pt, pos, faces)
                if wh == 'interior': why = 'corner %s lies inside a fixed copy' % Pn; break
                if wh.startswith('corner'): germs.append(SX.place_germ(G[wh.split()[1]], Q))
            if why is None and any(not X.separated(germs[i], germs[j]) for i in range(len(germs)) for j in range(i)):
                why = 'germs at %s overlap' % Pn
            if why is None:
                r = search(G, angles, germs, cap=cap, keep=False)
                lines.append('     %s: %d germs given, search %s, states %d, surrounds %d, FLEX %d' % (
                    Pn, len(germs), r['status'], r['states'], len(r['complete']), len(r['flex'])))
                if r['status'] == 'done' and not r['complete'] and not r['flex']: why = 'corner %s cannot be surrounded' % Pn
            if why: refuted = True; lines.append('     -> surround %d impossible: %s' % (si + 1, why)); break
        allref &= refuted
    return allref and not out['flex'], lines

# ---------------------------------------------------------------- driver
def survivors(kkpr):
    from rational import parse_table, tests
    surv = [('Y = family 2 at pi/4', 12, (7, 5, 5, 5, 3, 3))]
    for N, a in parse_table(kkpr):
        th, Om, ef, cf = tests(N, a)
        if not ef and not cf and (N, a) not in ((12, (3, 4, 3, 4, 6, 8)), (12, (3, 6, 4, 6, 4, 6))):
            surv.append(('sporadic', N, a))
    return surv

def run(label, nm, N, a, corners, cap, two_corner=False):
    t0 = time.time()
    C, faces, G, angles = build(N, a)
    degs = sorted({A.k * 180 / N for A in angles})
    fdeg = 'F = K(sqrt D)' if FLD.Dsq is None else 'F = K (D is a square)'
    print('[%s] %s N=%d alpha=%s | oct angles %s | K = Q(cos pi/%d), degree %d; %s' % (
        label, nm, N, a, [round(d, 4) for d in degs], 2 * N, FLD.deg, fdeg), flush=True)
    res = {}
    for p in corners:
        t1 = time.time()
        out = search(G, angles, [X.start_piece(G[p])], cap=cap, keep=False)
        sa = sum(angles[e[3]].k for e in G[p]['edges']) - 2 * N
        res[p] = out
        print('   %s solid angle %s deg | status %s states %d complete %d flex %d dead(gap,overlap) %d %d | %.1fs%s' % (
            p, Fraction(180 * sa, N), out['status'], out['states'], len(out['complete']), len(out['flex']),
            out['dead_gap'], out['dead_overlap'], time.time() - t1,
            '  => EXACT: this corner cannot be surrounded' if out['status'] == 'done' and not out['complete'] and not out['flex'] else ''), flush=True)
    dead = [p for p, o in res.items() if o['status'] == 'done' and not o['complete'] and not o['flex']]
    verdict = 'EXACTLY REFUTED at corner %s (no surround, no FLEX, search complete)' % dead[0] if dead else 'not refuted by a single corner'
    if two_corner and not dead:
        P = max(G, key=lambda p: sum(angles[e[3]].k for e in G[p]['edges']) if p.endswith('+') else -1)
        ok, lines = settle(C, faces, G, angles, P)
        for l in lines: print(l)
        if ok: verdict = 'EXACTLY REFUTED by the two-corner argument at %s' % P
    print('   VERDICT [%s]: %s | %.1fs' % (label, verdict, time.time() - t0), flush=True)
    return dead

if __name__ == '__main__':
    kk = sys.argv[1]; which = sys.argv[2]
    corners = sys.argv[3].split(',') if len(sys.argv) > 3 and sys.argv[3] != 'all' else ['u+', 'v+', 'w+']
    cap = int(sys.argv[4]) if len(sys.argv) > 4 else 20000
    if which == 'controls':
        run('control', '8-V at 60 deg (Hill x = pi/4)', 12, (6, 6, 6, 4, 3, 3), corners, cap)
        run('control', '8-V at 90 deg (Hill x = pi/3)', 12, (6, 6, 4, 4, 4, 4), corners, cap)
    elif which == 'X':
        run('X', 'X = H2(pi/4)', 12, (3, 4, 3, 4, 6, 8), corners, cap, two_corner=True)
    elif which == 'T0':
        run('T0', 'T0', 12, (3, 6, 4, 6, 4, 6), corners, cap)
    else:
        S = survivors(kk); idx = []
        for part in which.split(','):
            if '-' in part: lo, hi = part.split('-'); idx += list(range(int(lo), int(hi) + 1))
            else: idx.append(int(part))
        for i in idx:
            nm, N, a = S[i]
            run(str(i), nm, N, a, corners, cap)
