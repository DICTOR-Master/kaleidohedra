"""Parametric exact corner-surround search for a one-parameter family of affine octahedra Oct(T(a)), a > 0
(Goldberg's tetrahedral families, tet2oct.fam).  Same search as gxcorner.py (copied logic: search, sector, separated,
make_cone, place_lune, exact_sum_ok), with the number system replaced by

  L = Q(a)(sqrt g_1, ..., sqrt g_k),

g_i = rational primes and primitive irreducible integer polynomials in a, each positive on (0, oo).  Distinct primes
and distinct primitive irreducibles are multiplicatively independent modulo squares in Q(a)* (unique factorisation in
Q[a]), so [L : Q(a)] = 2^k (Kummer) and the monomial basis gives a canonical normal form: an element is zero iff every
coefficient (a reduced rational function, flint fmpq_poly pairs) is zero.  Generators are added when a square root is
first needed (unit vectors only; placements and lune rotations need no new roots).

Signs.  For f != 0 in L, clear denominators (D f, polynomial coefficients) and take the norm N to Q[a] by eliminating
one radical at a time (f0^2 - g f1^2).  Every zero of f in (0, oo) is a real root of N or of D.  Those roots are
isolated exactly (flint complex_roots, certified by an exact sign change and PARI polsturm = 1 on a rational interval).
A root where f is proved non-zero (arb ball at the refined root excludes 0) is dropped; the others are the
candidate zeros of f.  On the current piece P = (lo, hi) of the a-line: if a candidate zero lies inside P, the search on
P stops and P is split there (the point goes into E); otherwise f has constant sign on P, read at a rational sample point
with arb balls (precision raised until the ball excludes 0).

Gaps.  A gap at ray r from endd to nxt has exact cos/sin (cphi, sphi).  Every combination c of dihedral angles and pi
that can have sum <= 2 pi somewhere (strict lower bounds of every angle on (0, oo), proved by the sign routine) lies in
a finite list; combinations are grouped by their exact (cos, sin) pair (Cg, Sg).  h_g = Cg cphi + Sg sphi - 1 vanishes
exactly where e^{i S_c} = e^{i phi}.  If h_g = 0 identically, the members c of the group with S_c = phi at the sample
point are accepted on the whole piece (S_c - phi is a multiple of 2 pi and continuous on P, because the zeros of
cphi - 1 are split off first) and each is re-checked with gxcorner's exact_sum_ok vector identity.  If h_g is not
identically zero, every candidate zero of h_g inside P where some member could equal phi (arb) goes into E: at those
isolated a the point search could accept an extra decomposition, so they are left to a point search.

Usage: fam2param.py NAME CORNER pieces [CAP] [DEADLINE]   parametric search on (0, oo); writes the set E
       fam2param.py NAME CORNER points I0 I1 [CAP]          exact point searches at E[I0:I1]
       fam2param.py NAME CORNER at Q [CAP]                  exact point search at the rational a = Q
(NAME = goldberg2 | goldberg1, CORNER = u+ | v+ | w+.)  Point mode: every zero test is exact at the algebraic a
(zero_at), every sign is exact (zero_at, then arb); this is the exact point search at an algebraic a.
No float decides any verdict."""
import sys, os, math, time, functools, itertools, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction as Fr
from sympy import factorint, Add, expand, radsimp, fraction, together, Poly, Rational, sqrt as ssqrt, symbols
import flint
from flint import fmpq_poly, fmpz_poly, fmpq, arb, ctx
import cypari2
pari = cypari2.Pari()
ctx.prec = 256

ONEP = fmpq_poly([1]); XP = fmpq_poly([0, 1])
def Fq(x): return fmpq(x.numerator, x.denominator)
def qF(x): return Fr(int(x.p), int(x.q))

# ------------------------------------------------------------------ rational functions
class RF:
    __slots__ = ('n', 'd')
    def __init__(s, n, d=None, norm=True):
        if d is None: d = ONEP
        if norm:
            if n.is_zero(): d = ONEP
            elif not d.is_one():
                g = n.gcd(d)
                if not g.is_one(): n = n // g; d = d // g
                lc = d.leading_coefficient()
                if lc != 1: n = n / lc; d = d / lc
        s.n, s.d = n, d
    def __add__(s, o):
        if s.d == o.d: return RF(s.n + o.n, s.d)
        return RF(s.n * o.d + o.n * s.d, s.d * o.d)
    def __neg__(s): return RF(-s.n, s.d, False)
    def __sub__(s, o): return s + (-o)
    def __mul__(s, o):
        if s.d.is_one() and o.d.is_one(): return RF(s.n * o.n, ONEP, False)
        return RF(s.n * o.n, s.d * o.d)
    def inv(s):
        assert not s.n.is_zero(); return RF(s.d, s.n)
    def iszero(s): return s.n.is_zero()
    def key(s): return (str(s.n), str(s.d))

def horner(p, x):
    r = arb(0)
    for c in reversed(p.coeffs()): r = r * x + arb(c)
    return r

# ------------------------------------------------------------------ radicals
GENS = []      # descriptions
GENP = []      # fmpq_poly value of each generator
_GP = {}
def topari(p):
    cs = [qF(c) for c in p.coeffs()]
    return pari('Pol([' + ','.join('%d/%d' % (c.numerator, c.denominator) for c in reversed(cs)) + '])')

def positive_on_halfline(f):
    """f primitive integer poly (fmpq_poly), lc > 0: no root in (0, oo)  (PARI polsturm, exact)"""
    P = topari(f); n = int(pari.polsturm(P, [0, pari('+oo')]))
    if f(fmpq(0)) == 0: n -= 1
    return n == 0 and f.leading_coefficient() > 0

def gen_index(desc, poly):
    if desc in _GP: return _GP[desc]
    if desc[0] == 'f': assert positive_on_halfline(poly), ('radicand factor changes sign on (0,oo)', desc)
    GENS.append(desc); GENP.append(poly); _GP[desc] = len(GENS) - 1
    return len(GENS) - 1

_PROD = {}
def genprod(mask):
    if mask in _PROD: return _PROD[mask]
    p = ONEP; i = 0; m = mask
    while m:
        if m & 1: p = p * GENP[i]
        m >>= 1; i += 1
    _PROD[mask] = p; return p

def isqrt_split(n):
    a, m = 1, 1
    for p, e in factorint(int(n)).items():
        a *= int(p) ** (e // 2)
        if e % 2: m *= int(p)
    return a, m

# ------------------------------------------------------------------ field elements
class El:
    __slots__ = ('d',)
    def __init__(s, d=None): s.d = {m: c for m, c in (d or {}).items() if not c.iszero()}
    @staticmethod
    def base(rf): return El({0: rf})
    @staticmethod
    def rat(q): return El({0: RF(fmpq_poly([Fq(Fr(q))]))})
    def __add__(s, o):
        d = dict(s.d)
        for m, c in o.d.items(): d[m] = d[m] + c if m in d else c
        return El(d)
    def __neg__(s): return El({m: -c for m, c in s.d.items()})
    def __sub__(s, o): return s + (-o)
    def __mul__(s, o):
        d = {}
        for m1, c1 in s.d.items():
            for m2, c2 in o.d.items():
                c = c1 * c2; com = m1 & m2
                if com: c = c * RF(genprod(com), ONEP, False)
                m = m1 ^ m2
                d[m] = d[m] + c if m in d else c
        return El(d)
    def iszero(s): return not s.d
    def isbase(s): return all(m == 0 for m in s.d)
    def key(s): return tuple(sorted((m, c.key()) for m, c in s.d.items()))
    def ev(s, x):
        """arb value at the arb point x (x inside (0, oo))"""
        r = arb(0)
        for m, c in s.d.items():
            t = horner(c.n, x) / horner(c.d, x)
            i = 0; mm = m
            while mm:
                if mm & 1: t = t * horner(GENP[i], x).sqrt()
                mm >>= 1; i += 1
            r += t
        return r

def sqrt_base(rf):
    """sqrt of an element of Q(a), positive on (0, oo)"""
    num = rf.n * rf.d                     # sqrt(n/d) = sqrt(n d) / d
    c, facs = num.factor()
    assert c > 0, 'negative content'
    s_, sf = isqrt_split(int(c.p) * int(c.q))
    coef = fmpq(s_, int(c.q)); sq = fmpq_poly([coef]); mask = 0
    for p in factorint(sf): mask |= 1 << gen_index(('p', int(p)), fmpq_poly([int(p)]))
    for f, e in facs:
        assert f.leading_coefficient() > 0
        if e // 2: sq = sq * f ** (e // 2)
        if e % 2: mask |= 1 << gen_index(('f', str(f)), f)
    return El({mask: RF(sq, rf.d)})

Z = El(); ONE = El.rat(1)
def vdot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def vcross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def vsc(k, u): return tuple(k * x for x in u)
def vadd(u, v): return tuple(x + y for x, y in zip(u, v))
def vsub(u, v): return tuple(x - y for x, y in zip(u, v))
def vneg(u): return tuple(-x for x in u)
def viszero(u): return all(x.iszero() for x in u)
def veq(u, v): return viszero(vsub(u, v))
def vkey(u): return tuple(x.key() for x in u)
def unit(u):
    n2 = vdot(u, u); assert n2.isbase(), 'squared norm outside Q(a)'
    return vsc(sqrt_base(n2.d[0].inv()), u)
def cmul(z, w): return (z[0] * w[0] - z[1] * w[1], z[0] * w[1] + z[1] * w[0])

# ------------------------------------------------------------------ real algebraic numbers
def sgn_at(p, q):
    v = p(Fq(q)); return (v > 0) - (v < 0)

class Alg:
    """a positive real algebraic number: root of the primitive irreducible p in (lo, hi), or exact rational q"""
    def __init__(s, p, lo=None, hi=None, q=None):
        s.p, s.lo, s.hi, s.q = p, lo, hi, q
        s.ps = str(p)
    def refine(s, w):
        if s.q is not None: return
        while s.hi - s.lo > w:
            m = (s.lo + s.hi) / 2; sm = sgn_at(s.p, m)
            assert sm != 0
            if sm == sgn_at(s.p, s.lo): s.lo = m
            else: s.hi = m
    def ball(s, w=Fr(1, 2 ** 300)):
        if s.q is not None: return arb(Fq(s.q))
        s.refine(w); m = (s.lo + s.hi) / 2
        return arb(Fq(m), Fq((s.hi - s.lo) / 2))
    def bounds(s): return (s.q, s.q) if s.q is not None else (s.lo, s.hi)
    def f(s): return float(s.q) if s.q is not None else float((s.lo + s.hi) / 2)
    def desc(s):
        if s.q is not None: return 'a = %s' % s.q
        s.refine(Fr(1, 10 ** 12))
        return 'root of %s in [%s, %s] (~%.12g)' % (s.ps, float(s.lo), float(s.hi), s.f())

def alg_cmp(x, y):
    """-1, 0, 1 exactly"""
    if x.q is not None and y.q is not None: return (x.q > y.q) - (x.q < y.q)
    if x.ps == y.ps and x.q is None:
        lo, hi = max(x.lo, y.lo), min(x.hi, y.hi)
        if lo <= hi and int(pari.polsturm(topari(x.p), [pari(str(lo)), pari(str(hi))])) >= 1: return 0
    while True:
        xl, xh = x.bounds(); yl, yh = y.bounds()
        if xh < yl: return -1
        if yh < xl: return 1
        for t in (x, y):
            if t.q is None: t.refine((t.hi - t.lo) / 4)

def pos_roots(P):
    """all real roots in (0, oo) of the nonzero fmpq_poly P, as Alg"""
    out = []
    if P.degree() <= 0: return out
    c, facs = P.factor()
    for f, e in facs:
        if f.degree() == 1:
            cs = f.coeffs(); q = -qF(cs[0]) / qF(cs[1])
            if q > 0: out.append(Alg(f, q=q))
            continue
        fz = fmpz_poly([int(x.p) for x in f.coeffs()]) if all(x.q == 1 for x in f.coeffs()) else None
        assert fz is not None
        nreal = int(pari.polsturm(topari(f)))
        rts = [r for r, mlt in fz.complex_roots() if r.imag.contains(0)]
        got = []
        for r in rts:
            up = r.real.upper(); lw = r.real.lower()
            m1, e1 = up.mid().man_exp(); m2, e2 = lw.mid().man_exp()
            hi = Fr(int(m1)) * Fr(2) ** int(e1); lo = Fr(int(m2)) * Fr(2) ** int(e2)
            lo -= Fr(1, 2 ** 200); hi += Fr(1, 2 ** 200)
            if sgn_at(f, lo) * sgn_at(f, hi) < 0 and int(pari.polsturm(topari(f), [pari(str(lo)), pari(str(hi))])) == 1:
                got.append(Alg(f, lo, hi))
        assert len(got) == nreal, ('root isolation', str(f), len(got), nreal)
        for A in got:
            while A.lo < 0 < A.hi: A.refine((A.hi - A.lo) / 4)
            if A.lo > 0: out.append(A)
    return out

# ------------------------------------------------------------------ norms and candidate zeros
def norm_data(f):
    D = ONEP
    for c in f.d.values(): D = D * (c.d // D.gcd(c.d))
    g = El({m: RF(c.n * (D // c.d), ONEP, False) for m, c in f.d.items()})
    for i in reversed(range(len(GENS))):
        bit = 1 << i
        f1 = El({m ^ bit: c for m, c in g.d.items() if m & bit})
        if not f1.d: continue
        f0 = El({m: c for m, c in g.d.items() if not m & bit})
        g = f0 * f0 - f1 * f1 * El.base(RF(GENP[i], ONEP, False))
    assert g.isbase()
    return g.d[0].n, D

def base_zero_at(c, A):
    if A.q is not None:
        assert c.d(Fq(A.q)) != 0, 'pole'; return c.n(Fq(A.q)) == 0
    assert not (c.d % A.p).is_zero(), 'pole'
    return (c.n % A.p).is_zero()

ZA = {}
def zero_at(f, A):
    """EXACT test f(A) = 0 at the real algebraic A > 0, by recursion on the radicals: with f = f0 + f1 sqrt(g),
    g(A) > 0, f(A) = 0 iff f0(A), f1(A) are both 0, or both non-zero with opposite signs and (f0^2 - g f1^2)(A) = 0.
    Base case: a rational function vanishes at A iff the minimal polynomial of A divides its numerator."""
    if f.iszero(): return True
    k = (f.key(), id(A))
    if k in ZA: return ZA[k][0]
    if f.isbase(): r = base_zero_at(f.d[0], A)
    else:
        i = max(m.bit_length() for m in f.d) - 1; bit = 1 << i
        f1 = El({m ^ bit: c for m, c in f.d.items() if m & bit})
        f0 = El({m: c for m, c in f.d.items() if not m & bit})
        if zero_at(f1, A): r = zero_at(f0, A)
        elif zero_at(f0, A): r = False
        elif sign_nz(f0, A) == sign_nz(f1, A): r = False
        else: r = zero_at(f0 * f0 - f1 * f1 * El.base(RF(GENP[i], ONEP, False)), A)
    ZA[k] = (r, A); return r

def sign_nz(f, A):
    """sign of f(A), known to be non-zero (arb, precision raised until the ball excludes 0)"""
    pr = 256
    while True:
        ctx.prec = pr
        v = f.ev(A.ball(Fr(1, 2 ** (pr + 64))))
        ctx.prec = 256
        if v > 0: return 1
        if v < 0: return -1
        pr *= 2; assert pr < 200000

def sign_at(f, A):
    if f.iszero(): return 0
    ctx.prec = 256
    v = f.ev(A.ball()); 
    if v > 0: return 1
    if v < 0: return -1
    return 0 if zero_at(f, A) else sign_nz(f, A)

ZC = {}
STATS = dict(norms=0, normtime=0.0)
def zero_cands(f):
    """the zeros of f (f != 0) in (0, oo), exactly: the roots of N(f) where f vanishes (zero_at), and the poles"""
    k = f.key()
    if k in ZC: return ZC[k]
    t0 = time.time()
    N, D = norm_data(f)
    out = [A for A in pos_roots(N) if zero_at(f, A)] + pos_roots(D)
    STATS['norms'] += 1; STATS['normtime'] += time.time() - t0
    ZC[k] = out; return out

# ------------------------------------------------------------------ pieces
class Split(Exception):
    def __init__(s, pts, why): s.pts, s.why = pts, why

class Piece:
    def __init__(s, lo, hi): s.lo, s.hi = lo, hi; s.s = s.sample()   # lo: Alg or None (=0); hi: Alg or None (=oo)
    def inside(s, A):
        if s.lo is not None and alg_cmp(A, s.lo) <= 0: return False
        if s.hi is not None and alg_cmp(A, s.hi) >= 0: return False
        return True
    def sample(s):
        if s.lo is None and s.hi is None: return Fr(1)
        if s.hi is None:
            l = s.lo.bounds()[1]; return Fr(math.floor(l) + 1)
        h = s.hi
        if s.lo is None:
            while h.bounds()[0] <= 0: h.refine((h.hi - h.lo) / 4)
            return simplest(Fr(0), h.bounds()[0])
        while s.lo.bounds()[1] >= h.bounds()[0]:
            for t in (s.lo, h):
                if t.q is None: t.refine((t.hi - t.lo) / 4)
        return simplest(s.lo.bounds()[1], h.bounds()[0])
    def desc(s):
        return '(%s, %s)' % ('0' if s.lo is None else '%.10g' % s.lo.f(), 'oo' if s.hi is None else '%.10g' % s.hi.f())

def simplest(lo, hi):
    """simplest rational strictly between 0 <= lo < hi"""
    fl = math.floor(lo)
    if fl + 1 < hi: return Fr(fl + 1)
    if lo == fl: return fl + Fr(1, math.floor(1 / (hi - fl)) + 1)
    return fl + 1 / simplest(1 / (hi - fl), 1 / (lo - fl))

CUR = None; PT = None
def isz(f): return zero_at(f, PT) if PT is not None else f.iszero()     # zero on the piece / at the point
def vz(u): return all(isz(x) for x in u)
def veqm(u, v): return vz(vsub(u, v))
def sign(f):
    s = try_sign(f)
    if isinstance(s, list): raise Split(s, 'sign in ' + sys._getframe(1).f_code.co_name)
    return s

def try_sign(f):
    """exact sign of f, constant on the current piece, or the list of its zeros inside the piece;
    in point mode (PT = an algebraic a) the exact sign of f(PT)"""
    if PT is not None: return sign_at(f, PT)
    if f.iszero(): return 0
    ins = [A for A in zero_cands(f) if CUR.inside(A)]
    if ins: return ins
    pr = 256
    while True:
        ctx.prec = pr
        v = f.ev(arb(Fq(CUR.s)))
        ctx.prec = 256
        if v > 0: return 1
        if v < 0: return -1
        pr *= 2; assert pr < 100000

# ------------------------------------------------------------------ octahedron germs (gxcorner logic)
class Angle:
    def __init__(s, c, sn): s.c, s.s = c, sn
    def at(s, x):   # value in (0, pi) at the arb point x
        return arb.pi() / 2 - arb.atan2(s.c.ev(x), s.s.ev(x))
PI = Angle(-ONE, Z)
def rot(e, f, A): return vadd(vsc(A.c, e), vsc(A.s, f))

def octa(u, v, w):
    C = {}
    for nm, x in (('u', u), ('v', v), ('w', w)):
        C[nm + '+'] = x; C[nm + '-'] = vneg(x)
    faces = [(a, b, c) for a in ('u+', 'u-') for b in ('v+', 'v-') for c in ('w+', 'w-')]
    return C, faces

def germs_of(C, faces):
    G = {}; angles = []
    def aid(cs, sn):
        for i, A in enumerate(angles):
            if (A.c - cs).iszero() and (A.s - sn).iszero(): return i
        angles.append(Angle(cs, sn)); return len(angles) - 1
    for p in C:
        fs = [f for f in faces if p in f]
        nb = sorted({q for f in fs for q in f if q != p})
        rays = {q: unit(vsub(C[q], C[p])) for q in nb}
        inner = {}
        for f in fs:
            a, b, c = [C[q] for q in f]; n = vcross(vsub(b, a), vsub(c, a))
            if sign(vdot(n, vneg(a))) < 0: n = vneg(n)
            inner[f] = unit(n)
        edges = []
        for q in nb:
            two = [f for f in fs if q in f]; assert len(two) == 2
            ws = []
            for f in two:
                nu = inner[f]; t = vcross(nu, rays[q])
                other = [x for x in f if x not in (p, q)][0]
                if sign(vdot(t, vsub(C[other], C[p]))) < 0: t = vneg(t)
                ws.append((t, nu))
            cd = vdot(ws[0][0], ws[1][0]); sd = vdot(vcross(ws[0][0], ws[1][0]), rays[q])
            if sign(sd) < 0: sd = -sd
            edges.append((rays[q], ws[0], ws[1], aid(cd, sd)))
        G[p] = dict(v=p, rays=list(rays.values()), normals=list(inner.values()), edges=edges)
    return G, angles

def make_cone(g, edge, first, r, e, f, angles):
    u, wa, wb, k = edge
    w1, w2 = (wa, wb) if first == 0 else (wb, wa)
    tau = 1 if sign(vdot(vcross(w1[0], w2[0]), u)) > 0 else -1
    A = [u, w1[0], vcross(u, w1[0])]; B = [r, e, vsc(El.rat(tau), f)]
    def Q(x):
        c_ = [vdot(a, x) for a in A]
        return tuple(B[0][i] * c_[0] + B[1][i] * c_[1] + B[2][i] * c_[2] for i in range(3))
    pe = [(Q(uu), Q(x1[0]), Q(x2[0]), kk) for uu, x1, x2, kk in g['edges']]
    return dict(kind='cone', v=g['v'], normals=[Q(n) for n in g['normals']], gens=[Q(x) for x in g['rays']],
                rays=[Q(x) for x in g['rays']], edges_placed=pe, mirror=(tau < 0))

def place_lune(r, e, f, k, angles):
    A = angles[k]; ed = rot(e, f, A)
    n1 = f; n2 = vadd(vsc(A.s, e), vsc(-A.c, f))
    return dict(kind='lune', normals=[n1, n2], gens=[r, vneg(r), e, ed], rays=[r, vneg(r)], k=k, mirror=False)

def separated(A, B):
    cands = list(A['normals']) + list(B['normals'])
    for x in A['gens']:
        for y in B['gens']:
            c = vcross(x, y)
            if not vz(c): cands.append(c)
    # exact on the whole piece.  A candidate plane is decided when all its signs are constant on the piece; a decided
    # strict sign that violates both orientations rules it out on the whole piece.  Split only when no candidate
    # separates for sure and some candidate is undecided.
    pending = []
    for y in cands:
        sa = [try_sign(vdot(y, g)) for g in A['gens']]; sb = [try_sign(vdot(y, g)) for g in B['gens']]
        und = [t for t in sa + sb if isinstance(t, list)]
        da = [t for t in sa if not isinstance(t, list)]; db = [t for t in sb if not isinstance(t, list)]
        if not und:
            if all(t <= 0 for t in sa) and all(t >= 0 for t in sb): return True
            if all(t >= 0 for t in sa) and all(t <= 0 for t in sb): return True
            continue
        c1_dead = any(t > 0 for t in da) or any(t < 0 for t in db)
        c2_dead = any(t < 0 for t in da) or any(t > 0 for t in db)
        if c1_dead and c2_dead: continue
        for t in und: pending += t
    if pending: raise Split(pending, 'separating plane undecided')
    return False

def order_dirs(dirs, r):
    """indices of the sector starts dirs (unit, normal to r) sorted by angle from dirs[0] in [0, 2pi), which is
    gxcorner's half/cmp order.  Exact on the piece: the angle of each start from dirs[0] is continuous on the piece
    unless two starts meet, and the zeros of d_i.d_j - 1 inside the piece are split off first; so the order read at the
    sample point (arb, disjoint balls) holds on the whole piece.  Identically equal starts keep their index order."""
    n = len(dirs); same = set(); pts = []
    if PT is not None:          # point mode: gxcorner's own half/cmp with exact signs at the point
        e0 = dirs[0]; f0 = vcross(r, e0)
        def half(d):
            c, s_ = sign(vdot(d, e0)), sign(vdot(d, f0))
            return 0 if (s_ > 0 or (s_ == 0 and c > 0)) else 1
        def cmpd(i, j):
            h1, h2 = half(dirs[i]), half(dirs[j])
            if h1 != h2: return h1 - h2
            return -sign(vdot(vcross(dirs[i], dirs[j]), r))
        return sorted(range(n), key=functools.cmp_to_key(cmpd))
    for i in range(n):
        for j in range(i + 1, n):
            g = vdot(dirs[i], dirs[j]) - ONE
            if g.iszero(): same.add((i, j)); continue
            pts += [A for A in zero_cands(g) if CUR.inside(A)]
    if pts: raise Split(pts, 'sector starts meet')
    e0 = dirs[0]; f0 = vcross(r, e0); pr = 256
    while True:
        ctx.prec = pr; x = arb(Fq(CUR.s))
        ang = [arb(0)] + [arb.pi() + arb.atan2(-vdot(d, f0).ev(x), -vdot(d, e0).ev(x)) for d in dirs[1:]]
        ctx.prec = 256
        ok = all((i, j) in same or (ang[i] < ang[j]) or (ang[i] > ang[j]) for i in range(n) for j in range(i + 1, n))
        if ok: break
        pr *= 2; assert pr < 100000
    def cmp(i, j):
        if (min(i, j), max(i, j)) in same: return 0
        return -1 if ang[i] < ang[j] else 1
    return sorted(range(n), key=functools.cmp_to_key(cmp))

def sector(piece, r, angles):
    # lazy but exact on the piece: a normal with a constant negative sign puts r outside on the whole piece, whatever
    # the other signs do; only otherwise are undecided signs split
    act = []; ss = [try_sign(vdot(n, r)) for n in piece['normals']]
    if any(not isinstance(s, list) and s < 0 for s in ss): return None
    und = [A for s in ss if isinstance(s, list) for A in s]
    if und: raise Split(und, 'ray against a face plane')
    for n, s in zip(piece['normals'], ss):
        if s == 0: act.append(n)
    if not act: return 'in'
    if len(act) == 1:
        return (vneg(vcross(r, act[0])), PI)
    if piece['kind'] == 'lune':
        if veqm(r, piece['gens'][0]): return (piece['gens'][2], angles[piece['k']])
        return (piece['gens'][3], angles[piece['k']])
    for u, w1, w2, k in piece['edges_placed']:
        if veqm(u, r):
            if sign(vdot(vcross(w1, w2), r)) > 0: return (w1, angles[k])
            return (w2, angles[k])
    raise RuntimeError('ray on several faces but not an edge')

def exact_sum_ok(endd, nxt, r, combo, angles):
    f = vcross(r, endd); z = (ONE, Z)
    for i in combo:
        A = PI if i == -1 else angles[i]; z = cmul(z, (A.c, A.s))
    return veqm(vadd(vsc(z[0], endd), vsc(z[1], f)), nxt)

# ------------------------------------------------------------------ combinations, groups
def lower_bounds(angles):
    """for each angle, (l, const): angle > l pi/6 on all of (0, oo), or angle == l pi/6 identically; exact"""
    s3 = sqrt_base(RF(fmpq_poly([3])))
    cosk = {0: ONE, 1: s3 * El.rat(Fr(1, 2)), 2: El.rat(Fr(1, 2)), 3: Z, 4: El.rat(Fr(-1, 2)), 5: s3 * El.rat(Fr(-1, 2))}
    sink = {0: Z, 1: El.rat(Fr(1, 2)), 2: s3 * El.rat(Fr(1, 2)), 3: ONE, 4: s3 * El.rat(Fr(1, 2)), 5: El.rat(Fr(1, 2))}
    out = []
    for A in angles:
        best = None
        for l in range(5, -1, -1):
            d = A.c - cosk[l]
            if d.iszero() and (A.s - sink[l]).iszero(): best = (l, True); break
            if d.iszero(): continue
            if zero_cands(d): continue                     # cos A - cos(l pi/6) has no zero on (0, oo) ...
            ctx.prec = 256
            if d.ev(arb(1)) < 0: best = (l, False); break  # ... and is negative: A > l pi/6 throughout
        assert best is not None and (best[0] > 0), 'no positive lower bound'
        out.append(best)
    return out

def build_groups(angles):
    lb = lower_bounds(angles)
    items = list(range(len(angles))) + [-1]
    lbs = {i: lb[i] for i in range(len(angles))}; lbs[-1] = (6, True)
    combos = []
    def rec(j, s, allc, acc):
        if j == len(items):
            if acc and (s < 12 or (s == 12 and allc)): combos.append(tuple(acc))
            return
        i = items[j]; l, c = lbs[i]; k = 0
        while s + k * l < 12 or (s + k * l == 12 and allc and (c or k == 0)):
            rec(j + 1, s + k * l, allc and (c or k == 0), acc + [i] * k); k += 1
    rec(0, 0, True, [])
    exps = {(): (ONE, Z)}
    def ex(c):
        if c in exps: return exps[c]
        A = PI if c[-1] == -1 else angles[c[-1]]
        z = cmul(ex(c[:-1]), (A.c, A.s)); exps[c] = z; return z
    groups = {}
    for c in combos:
        z = ex(c); k = (z[0].key(), z[1].key())
        groups.setdefault(k, [z, []])[1].append(c)
    return lb, combos, list(groups.values())

def combo_at(c, angles, x):
    s = arb(0)
    for i in c: s += arb.pi() if i == -1 else angles[i].at(x)
    return s

# ------------------------------------------------------------------ the search
EXC = []   # (Alg, reason)
def gap_decomps(endd, nxt, r, angles, groups):
    cphi = vdot(endd, nxt); sphi = vdot(vcross(endd, nxt), r)
    assert isz(cphi * cphi + sphi * sphi - ONE)        # unit, normal to r (identically on a piece; exactly at a point)
    def phi_at(x): return arb.pi() + arb.atan2(-sphi.ev(x), -cphi.ev(x))
    if PT is not None:
        # point mode: c is accepted iff h_g(PT) = 0 exactly (then S_c - phi is a multiple of 2 pi, read from balls)
        xa = PT.ball(); pa = phi_at(xa); acc = []
        for z, cs in groups:
            if zero_at(z[0] * cphi + z[1] * sphi - ONE, PT):
                for c in cs:
                    d = combo_at(c, angles, xa) - pa
                    assert d.rad() < 1
                    if d.contains(0): assert exact_sum_ok(endd, nxt, r, c, angles); acc.append(c)
        return acc
    f = cphi - ONE
    ins = [A for A in zero_cands(f) if CUR.inside(A)]
    if ins: raise Split(ins, 'gap closes')
    xs = arb(Fq(CUR.s)); ps = phi_at(xs)
    acc = []
    for z, cs in groups:
        h = z[0] * cphi + z[1] * sphi - ONE
        if h.iszero():
            for c in cs:
                if (combo_at(c, angles, xs) - ps).contains(0):
                    assert exact_sum_ok(endd, nxt, r, c, angles); acc.append(c)
        else:
            for A in zero_cands(h):
                if not CUR.inside(A): continue
                xa = A.ball()
                pa = phi_at(xa)
                # h_g(A) = 0 exactly here, so S_c - phi is a multiple of 2 pi at A: the balls decide it
                hit = [c for c in cs if (combo_at(c, angles, xa) - pa).contains(0)]
                if hit:
                    EXC.append((A, 'gap %.6f (at sample) = combination %s at this a' % (float(ps.mid()), hit[0])))
    return acc

def search(G, angles, groups, start, cap=10 ** 5):
    out = dict(complete=0, flex=0, states=0, dead_gap=0, dead_overlap=0)
    def rec(T):
        out['states'] += 1
        if out['states'] > cap: raise RuntimeError('cap')
        rays = []
        for t in T:
            for r in t['rays']:
                if not any(veqm(r, q) for q in rays): rays.append(r)
        best = None; anyopen = False
        for r in rays:
            secs = []; closed = False
            for t in T:
                s = sector(t, r, angles)
                if s is None: continue
                if s == 'in': closed = True; break
                secs.append(s)
            if closed: continue
            order = order_dirs([s_[0] for s_ in secs], r)
            gaps = []
            for idx, i in enumerate(order):
                s, A = secs[i]; f = vcross(r, s); endd = rot(s, f, A)
                nxt = secs[order[(idx + 1) % len(order)]][0]
                if veqm(endd, nxt): continue
                gaps.append((endd, nxt))
            if not gaps: continue
            anyopen = True
            for endd, nxt in gaps:
                D = gap_decomps(endd, nxt, r, angles, groups)
                if not D: out['dead_gap'] += 1; return
                if any(-1 in d for d in D): continue
                firsts = sorted({p for d in D for p in d})
                if best is None or len(firsts) < len(best[2]): best = (r, endd, firsts)
        if not anyopen:
            out['complete'] += 1; return
        if best is None:
            out['flex'] += 1; return
        r, e, firsts = best; f = vcross(r, e)
        for k in firsts:
            cands = [place_lune(r, e, f, k, angles)]
            for g in G.values():
                for edge in g['edges']:
                    if edge[3] != k: continue
                    for first in (0, 1): cands.append(make_cone(g, edge, first, r, e, f, angles))
            seen = set()
            for c in cands:
                key = frozenset(vkey(n) for n in c['normals'])
                if key in seen: continue
                seen.add(key)
                if all(separated(c, t) for t in T): rec(T + [c])
                else: out['dead_overlap'] += 1
    try:
        rec(list(start)); out['status'] = 'done'
    except RuntimeError as ex:
        out['status'] = str(ex)
    return out

def start_piece(g):
    return dict(kind='cone', v=g['v'], normals=g['normals'], gens=g['rays'], rays=g['rays'],
                edges_placed=[(u, w1[0], w2[0], k) for u, w1, w2, k in g['edges']], mirror=False)

# ------------------------------------------------------------------ family input
def sym_to_el(e, a):
    e = expand(radsimp(e)); out = Z
    for t in Add.make_args(e):
        if t == 0: continue
        ind, dep = t.as_independent(a, as_Add=False)
        i2 = ind ** 2; assert i2.is_Rational, t
        n, d = fraction(together(dep))
        pn = fmpq_poly([Fq(Fr(int(x.p), int(x.q))) for x in reversed(Poly(n, a).all_coeffs())])
        pd = fmpq_poly([Fq(Fr(int(x.p), int(x.q))) for x in reversed(Poly(d, a).all_coeffs())])
        el = sqrt_base(RF(fmpq_poly([Fq(Fr(int(i2.p), int(i2.q)))])))
        if ind < 0: el = -el
        out = out + el * El.base(RF(pn, pd))
    return out

def family(name):
    import tet2oct as TO
    P = TO.fam[name]; m = TO.area_vectors(P); u, v, w = TO.oct_from_T(m)
    return [tuple(sym_to_el(x, TO.a) for x in vec) for vec in (u, v, w)]

def run_piece(U, corner, cap):
    C, faces = octa(*U)
    G, angles = germs_of(C, faces)
    lb, combos, groups = build_groups(angles)
    out = search(G, angles, groups, [start_piece(G[corner])], cap=cap)
    return out, angles, lb, len(combos), len(groups)

def cache_path(name): return os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'fam2param_%s.zc.json' % name)
def save_cache(name):
    """candidate-zero cache (a speed-up only: each entry is exactly what zero_cands computed)"""
    def ad(A): return dict(p=[str(c) for c in A.p.coeffs()], lo=str(A.lo), hi=str(A.hi), q=None if A.q is None else str(A.q))
    gens = [[g[0], str(g[1]), [str(c) for c in GENP[i].coeffs()]] for i, g in enumerate(GENS)]
    with open(cache_path(name) + '.tmp', 'w') as fh:
        json.dump(dict(gens=gens, zc={repr(k): [ad(A) for A in v] for k, v in ZC.items()}), fh)
    os.replace(cache_path(name) + '.tmp', cache_path(name))
def qpoly(cs): return fmpq_poly([fmpq(Fr(c).numerator, Fr(c).denominator) for c in cs])
def load_cache(name):
    import ast
    if not os.path.exists(cache_path(name)): return
    with open(cache_path(name)) as fh: d = json.load(fh)
    for i, (kind, ds, cs) in enumerate(d['gens']):   # generators in the cached order, so cached keys mean the same
        desc = (kind, int(ds)) if kind == 'p' else (kind, ds)
        if i < len(GENS): assert GENS[i] == desc and GENP[i] == qpoly(cs), 'cache generator order differs'
        else: gen_index(desc, qpoly(cs))
    for k, v in d['zc'].items():
        ZC[ast.literal_eval(k)] = [Alg(qpoly(x['p']), q=Fr(x['q'])) if x['q'] is not None
                                   else Alg(qpoly(x['p']), Fr(x['lo']), Fr(x['hi'])) for x in v]
    print('cache: %d entries loaded' % len(ZC), flush=True)

def epath(name, corner):
    return os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'fam2param_%s_%s.E.json' % (name, corner))

def alg_json(A): return dict(p=[str(c) for c in A.p.coeffs()], lo=str(A.lo), hi=str(A.hi), q=None if A.q is None else str(A.q))
def json_alg(x): return Alg(qpoly(x['p']), q=Fr(x['q'])) if x['q'] is not None else Alg(qpoly(x['p']), Fr(x['lo']), Fr(x['hi']))

def classify(A):
    """degree of a, and whether a^2 is rational (then cos^2 of every angle is rational: gxcorner/tetcorners apply)"""
    if A.q is not None: return 'a rational'
    cs = A.p.coeffs(); d = A.p.degree()
    even = all(cs[i] == 0 for i in range(1, len(cs), 2))
    return 'deg %d%s' % (d, ', a^2 rational (a^2 = %s)' % (-qF(cs[0]) / qF(cs[2])) if d == 2 and even else '')

def point_run(U, corner, cap, A, label):
    global CUR, PT
    CUR = None; PT = A; t0 = time.time()
    out, angles, lb, nc, ng = run_piece(U, corner, cap)
    ctx.prec = 64
    degs = sorted(round(float(ang.at(A.ball()).mid()) * 180 / math.pi, 4) for ang in angles)
    ctx.prec = 256
    print('  point %s [%s] angles %s: status %s states %d complete %d flex %d dead_gap %d dead_overlap %d | %.1fs'
          % (label, classify(A), degs, out['status'], out['states'], out['complete'], out['flex'], out['dead_gap'],
             out['dead_overlap'], time.time() - t0), flush=True)
    PT = None
    return out

def main():
    global CUR
    name, corner, mode = sys.argv[1], sys.argv[2], sys.argv[3]
    t0 = time.time()
    U = family(name)
    load_cache(name)
    print('%s corner %s mode %s' % (name, corner, mode), flush=True)
    if mode == 'at':                       # exact point search at a rational a (controls)
        q = Fr(sys.argv[4]); cap = int(sys.argv[5]) if len(sys.argv) > 5 else 20000
        point_run(U, corner, cap, Alg(XP - Fq(q), q=q), 'a = %s' % q); return
    if mode == 'points':                   # exact point searches at the points of E (indices I0..I1-1)
        with open(epath(name, corner)) as fh: E = json.load(fh)
        i0, i1 = int(sys.argv[4]), int(sys.argv[5]); cap = int(sys.argv[6]) if len(sys.argv) > 6 else 20000
        for i in range(i0, min(i1, len(E))):
            A = json_alg(E[i])
            point_run(U, corner, cap, A, '#%d %s (%s)' % (i, A.desc(), E[i]['why']))
        save_cache(name); return
    assert mode == 'pieces'
    cap = int(sys.argv[4]) if len(sys.argv) > 4 else 20000
    deadline = float(sys.argv[5]) if len(sys.argv) > 5 else 1e9
    pieces = [Piece(None, None)]; done = []; bounds = []
    while pieces:
        if time.time() - t0 > deadline:
            save_cache(name); print('PARTIAL: deadline reached, cache saved; rerun to continue'); return
        P = pieces.pop(0); CUR = P
        nexc = len(EXC)
        try:
            out, angles, lb, nc, ng = run_piece(U, corner, cap)
        except Split as sp:
            del EXC[nexc:]
            pts = []
            for A in sp.pts:
                if not any(alg_cmp(A, B) == 0 for B in pts): pts.append(A)
            pts.sort(key=functools.cmp_to_key(alg_cmp))
            for A in pts:
                if not any(alg_cmp(A, B) == 0 for B, _ in bounds): bounds.append((A, 'piece boundary: ' + sp.why))
            ends = [P.lo] + pts + [P.hi]
            new = [Piece(ends[i], ends[i + 1]) for i in range(len(ends) - 1)]
            print('  split %s at %s (%s)' % (P.desc(), ['%.10g' % A.f() for A in pts], sp.why), flush=True)
            pieces = new + pieces
            continue
        done.append((P, out))
        print('  piece %s sample a=%s: status %s states %d complete %d flex %d dead_gap %d dead_overlap %d | combos %d groups %d | %.1fs'
              % (P.desc(), P.s, out['status'], out['states'], out['complete'], out['flex'], out['dead_gap'],
                 out['dead_overlap'], nc, ng, time.time() - t0), flush=True)
    save_cache(name)
    print('radicals:', GENS)
    print('angle lower bounds (units pi/6, const):', lb)
    print('norms computed %d (%.1fs)' % (STATS['norms'], STATS['normtime']))
    allE = list(bounds)
    for A, why in EXC:
        if not any(alg_cmp(A, B) == 0 for B, _ in allE): allE.append((A, why))
    allE.sort(key=functools.cmp_to_key(lambda x, y: alg_cmp(x[0], y[0])))
    print('pieces %d: refuted (done, 0 complete, 0 flex) %d' % (len(done), sum(1 for P, o in done if o['status'] == 'done' and o['complete'] == 0 and o['flex'] == 0)))
    print('E (%d points: %d piece boundaries, %d gap coincidences):' % (len(allE), len(bounds), len(allE) - len(bounds)))
    for i, (A, why) in enumerate(allE):
        print('   #%d' % i, A.desc(), '|', classify(A), '|', why)
    with open(epath(name, corner), 'w') as fh:
        json.dump([dict(alg_json(A), why=why) for A, why in allE], fh)
    print('total %.1fs' % (time.time() - t0))

if __name__ == '__main__':
    main()
