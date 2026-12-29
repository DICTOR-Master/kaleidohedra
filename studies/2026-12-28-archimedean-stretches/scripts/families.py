"""Caps in one-parameter families: K turned about one fixed axis (29 Dec 2026).

Purpose: the caps step listed only positions of K (regular triangle or tetrahedron) fixed by symmetry.  Here K is placed with one of
its own rotation axes on a rotation axis a of P and turned through every angle theta about a.  Families, for every solid P and every
class of rotation axes a of P:
  tri3   the triangle with its normal (3-fold axis) on a;
  tri2+- the triangle with an in-plane 2-fold axis on a, the corner on that axis towards +a or -a;
  tet3+- the tetrahedron with a 3-fold axis on a, the corner towards +a or -a;
  tet2   the tetrahedron with a 2-fold axis on a.
(The +- versions are one family when a symmetry of P reverses a.)  With R(theta) the rotation about a and c = cos theta,
s' = sin theta / |a|, every quantity n.R v (n a vector of P, v a vector of K) is A + B c + C s' with A, B, C in the field of P(K);
tau = tan(theta/2)/|a| gives c = (1 - L tau^2)/(1 + L tau^2), s' = 2 tau/(1 + L tau^2), L = |a|^2, so it vanishes at the roots of
(A - B) L tau^2 + 2 C tau + (A + B) (tau = infinity, theta = pi, when A = B).

Walls (README, "Caps in general positions"): the face structure of P + R K changes only where a face plane of P becomes parallel to
an edge of R K (n_f . R k = 0) or a face plane of R K to an edge of P (R m_g . d = 0), and only when the normal of the one lies on
the actual normal arc of the other ("genuine" wall; a root where the normal is on the other half of the great circle changes nothing).
Between consecutive genuine walls the structure is constant (Proposition 1' and the fan argument).

Face structure (exact rule, the common refinement of the two normal fans):
  faces of P + R K  =  faces of P (each kept, widened by an edge of R K, or merged with a parallel face of R K)
                     + faces of R K not merged with a face of P (kept, or widened by an edge of P)
                     + one parallelogram per proper crossing of a normal arc of P with a normal arc of R K;
  each face has as many sides as there are different oriented edge directions in its two summands; E = (sum of sides)/2,
  V = 2 - F + E (Euler).  An edge is 2e exactly where an edge direction of P and of R K coincide on a face (merged side).
Classes: the elements g of Sym(P) with g a = +-a act on theta by theta -> eps theta + phi_g (eps = det g * (+-1)), together with
the turns of K onto itself; arcs and walls are taken up to this action.
Numbers: every sign is evaluated at 100 digits; a value below 10^-40 is decided exactly in the field (identically zero in the family,
a shared root found by exact polynomial gcd, or the exact value at the rational sample point).  The exact convex hull at the
sample point of an arc class is a cross-check (caps.py's exact routine).
Regular faces in an arc: possible only if every face is a kept face of P or K or a parallelogram and every parallelogram is a square
(d . R k = 0): a linear system in (c, s') solved exactly, then c^2 + L s'^2 = 1 and the arc are checked.
usage: python families.py RESULTS_DIR ABBR [ABBR ...] [hulls=N] [dps=D] [fams=i:j] [hullmode=full|counts]
       (writes RESULTS_DIR/families/<ABBR>.json and .log; with fams=i:j only the hull checks of families i..j-1, <ABBR>.hulls-i-j.*)
hullmode=counts (30 Dec): the hull check compares V, E, F and the 2e edges of the exact hull with the rule, as in full mode, but
skips caps.cap's face types, dihedral angles and symmetry (in degree 24 these take about 10 minutes per sample; the counts about 12 s).
"""
import sys, os, json, itertools, math, time
from fractions import Fraction as Fr
import mpmath as mp
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom
import caps as C
from nfext import sqrt_in, _solve
vscale = C.vscale

mp.mp.dps = int(next((a.split("=")[1] for a in sys.argv if a.startswith("dps=")), 100))
ZERO = mp.mpf(10) ** -40
ARGS = [a for a in sys.argv[1:] if '=' not in a]
OPTS = dict(a.split('=') for a in sys.argv[1:] if '=' in a)
RDIR = ARGS[0]
OUTD = os.path.join(RDIR, 'families')
os.makedirs(OUTD, exist_ok=True)
NHULL = int(OPTS.get('hulls', 2))
HMODE = OPTS.get('hullmode', 'full')   # 'counts' (30 Dec): exact hull + exact edge kinds only, see caps.cap(counts_only)
assert HMODE in ('full', 'counts')


# ---- general quadratic extension F(sqrt r), r in F ------------------------------------------------------------------
_EXT = {}


class ExtR:
    def __init__(self, F, r):
        d = F.d
        rv = r.val()
        if d == 1:
            q = r.c[0]
            E = Field(f'Q(sqrt({q}))', [-q, 0, 1], mp.sqrt(rv))
            self.E, self.sq = E, E.g
            self.emb = lambda x, E=E: E.c(x.c[0])
            return

        def mul(x, y):
            return (x[0] * y[0] + x[1] * y[1] * r, x[0] * y[1] + x[1] * y[0])
        vec = lambda x: list(x[0].c) + list(x[1].c)
        for c in (1, 2, 3, -1, 5):
            h = (F.g, F.c(c))
            pows = [(F.one, F.zero)]
            for _ in range(2 * d):
                pows.append(mul(pows[-1], h))
            M = [[vec(pows[j])[i] for j in range(2 * d)] for i in range(2 * d)]
            try:
                top = _solve(M, vec(pows[2 * d]))
                gG = _solve(M, vec((F.g, F.zero)))
                gS = _solve(M, vec((F.zero, F.one)))
            except StopIteration:
                continue
            minpoly = [-x for x in top] + [Fr(1)]
            r0 = F.root + c * mp.sqrt(rv)
            with mp.workdps(2 * mp.mp.dps + 60):   # refine the real root on its minimal polynomial (nested fields lose digits)
                r0 = mp.findroot(lambda x: sum(mp.mpf(co.numerator) / co.denominator * x ** k for k, co in enumerate(minpoly)), r0)
            # x^2 - r may split over F (sqrt r already in F but missed by sqrt_in): then the minimal polynomial of
            # h = g + c sqrt r is reducible; keep the irreducible factor that vanishes at h (exact afterwards: asserts below)
            import sympy as _sp
            _x = _sp.Symbol("x")
            _P = sum(_sp.Rational(co.numerator, co.denominator) * _x ** k for k, co in enumerate(minpoly))
            _fl = _sp.factor_list(_P)[1]
            if len(_fl) > 1 or _fl[0][1] > 1:
                _best = min((f for f, _ in _fl), key=lambda f: abs(mp.mpf(str(_sp.N(f.subs(_x, _sp.Float(str(r0), 120)), 110)))))
                _co = _sp.Poly(_best, _x).all_coeffs()[::-1]
                _lc = _co[-1]
                minpoly = [Fr(int(_sp.fraction(c / _lc)[0]), int(_sp.fraction(c / _lc)[1])) for c in _co]
            E = Field(f'{F.name}[sqrt]{len(_EXT)}', minpoly, r0)
            G = E.from_poly(gG)
            S = E.from_poly(gS)

            def emb(x, G=G, E=E):
                acc = E.zero
                for co in reversed(x.c):
                    acc = acc * G + E.c(co)
                return acc
            acc = E.zero
            for co in reversed(F.m):
                acc = acc * G + E.c(co)
            assert acc.is_zero() and (S * S - emb(r)).is_zero()
            assert abs(G.val() - F.root) < mp.mpf(10) ** -70 and abs(S.val() - mp.sqrt(rv)) < mp.mpf(10) ** -70
            self.E, self.sq, self.emb = E, S, emb
            return
        raise AssertionError('no primitive element')


def with_sqrt(E, emb, r):
    """E contains the field of P via emb; return (E2, emb2, sqrt(r) in E2) for r in the field of P, r > 0."""
    re = emb(r)
    y = sqrt_in(E, re)
    if y is not None:
        return E, emb, y, (lambda x: x)
    key = (E.name, re.key())
    if key not in _EXT:
        _EXT[key] = ExtR(E, re)
    X = _EXT[key]
    return X.E, (lambda x, X=X, emb=emb: X.emb(emb(x))), X.sq, X.emb


# ---- exact polynomial gcd (degree <= 2) over a field ----------------------------------------------------------------
def pstrip(p):
    p = list(p)
    while p and p[-1].is_zero():
        p.pop()
    return p


def pmod(a, b):
    a = pstrip(a)
    b = pstrip(b)
    while len(a) >= len(b) and a:
        f = a[-1] / b[-1]
        sh = len(a) - len(b)
        a = [a[i] - (f * b[i - sh] if i >= sh else a[i] * 0) for i in range(len(a))]
        a = pstrip(a)
    return a


def pgcd(a, b):
    a, b = pstrip(a), pstrip(b)
    while b:
        a, b = b, pmod(a, b)
    return a


# ---- one family -----------------------------------------------------------------------------------------------------------
class Family:
    def __init__(self, sol, a, order, ktype, sigma):
        F = sol['field']
        self.sol, self.F, self.ktype, self.sigma, self.order = sol, F, ktype, sigma, order
        self.a, self.L = a, dot(a, a)
        # b perpendicular to a
        for i in range(3):
            v = tuple(F.one if j == i else F.zero for j in range(3))
            b = cross(a, v)
            if not vzero(b):
                break
        B = dot(b, b)
        L = self.L
        ab = cross(a, b)
        E, emb = F, (lambda x: x)
        q = F.c
        if ktype == 'tri3':
            E, emb, r1, _ = with_sqrt(E, emb, q(3) / L)
            ev = lambda v: tuple(emb(x) for x in v)
            bE, abE = ev(b), ev(ab)
            K = [bE, vadd(vscale(bE, -Fr(1, 2)), vscale(abE, r1 / 2)), vsub(vscale(bE, -Fr(1, 2)), vscale(abE, r1 / 2))]
        elif ktype == 'tri2':
            E, emb, r1, _ = with_sqrt(E, emb, q(3) * L / B)
            ev = lambda v: tuple(emb(x) for x in v)
            aE, bE = ev(vscale(a, sigma)), ev(b)
            K = [aE, vadd(vscale(aE, -Fr(1, 2)), vscale(bE, r1 / 2)), vsub(vscale(aE, -Fr(1, 2)), vscale(bE, r1 / 2))]
        elif ktype == 'tet3':
            E, emb, r1, _ = with_sqrt(E, emb, q(8) * L / B)
            E, emb, r2, up = with_sqrt(E, emb, q(24) / B)
            r1 = up(r1)
            ev = lambda v: tuple(emb(x) for x in v)
            aE, bE, abE = ev(vscale(a, sigma)), ev(b), ev(ab)
            base = vneg(aE)
            K = [vscale(aE, 3), vadd(base, vscale(bE, r1)),
                 vadd(vadd(base, vscale(bE, -r1 / 2)), vscale(abE, r2 / 2)), vsub(vadd(base, vscale(bE, -r1 / 2)), vscale(abE, r2 / 2))]
        elif ktype == 'tet2':
            E, emb, r1, _ = with_sqrt(E, emb, q(2) * L / B)
            E, emb, r2, up = with_sqrt(E, emb, q(2) / B)
            r1 = up(r1)
            ev = lambda v: tuple(emb(x) for x in v)
            aE, bE, abE = ev(a), ev(b), ev(ab)
            K = [vadd(aE, vscale(bE, r1)), vsub(aE, vscale(bE, r1)), vadd(vneg(aE), vscale(abE, r2)), vsub(vneg(aE), vscale(abE, r2))]
        assert C.is_regular_simplex(K), ('K not regular', ktype)
        self.E, self.emb, self.K0 = E, emb, K
        self.aE, self.LE = tuple(emb(x) for x in a), emb(L)
        self._setup()

    @staticmethod
    def _reembed(r1, emb_old, emb_new, rr):
        """r1 = sqrt(rr) in the old field; return sqrt(rr) in the new field (exact)."""
        E2 = emb_new(rr).F
        y = sqrt_in(E2, emb_new(rr))
        assert y is not None
        return y

    # -- vectors of P and K, exact and numeric
    def _setup(self):
        sol, emb = self.sol, self.emb
        H = sol['hull']
        P = sol['verts']
        ev = lambda v: tuple(emb(x) for x in v)
        self.Pn = [ev(n) for n in H['normals']]
        self.Pv = [ev(v) for v in P]
        self.Pfaces = H['faces']
        self.Pedges = H['edges']
        self.Pd = [cross(self.Pn[f1], self.Pn[f2]) for _, _, f1, f2 in H['edges']]  # direction of the arc's circle, n1 x n2
        # side lookup: for face f, ordered sides (i -> j), the edge index and the other face
        eidx = {}
        for ei, (i, j, f1, f2) in enumerate(H['edges']):
            eidx[(i, j)] = (ei, f1, f2)
            eidx[(j, i)] = (ei, f1, f2)
        self.fsides = []
        for fi, f in enumerate(H['faces']):
            ss = []
            for t in range(len(f)):
                i, j = f[t], f[(t + 1) % len(f)]
                ei, f1, f2 = eidx[(i, j)]
                ss.append((ei, f2 if f1 == fi else f1, vsub(self.Pv[j], self.Pv[i])))
            self.fsides.append(ss)
        K = self.K0
        nK = len(K)
        self.kedges = [(i, j, vsub(K[j], K[i])) for i, j in itertools.combinations(range(nK), 2)]
        if nK == 3:
            m = cross(vsub(K[1], K[0]), vsub(K[2], K[0]))
            self.kfaces = [([0, 1, 2], m), ([0, 2, 1], vneg(m))]       # ccw about the normal
            # outward in-plane normal of each edge
            self.kout = []
            for i, j, k in self.kedges:
                o = [x for x in range(3) if x not in (i, j)][0]
                w = vsub(K[i], K[o])
                self.kout.append(vsub(w, vscale(k, dot(w, k) / dot(k, k))))
            self.karc = None
        else:
            cen = K[0][0].F.zero
            self.kfaces = []
            for tri in itertools.combinations(range(4), 3):
                o = [x for x in range(4) if x not in tri][0]
                m = cross(vsub(K[tri[1]], K[tri[0]]), vsub(K[tri[2]], K[tri[0]]))
                tri = list(tri)
                if dot(m, vsub(K[o], K[tri[0]])).sign() > 0:
                    m = vneg(m)
                    tri = [tri[0], tri[2], tri[1]]
                self.kfaces.append((tri, m))
            self.karc = []
            for i, j, k in self.kedges:
                gs = [g for g, (tri, m) in enumerate(self.kfaces) if i in tri and j in tri]
                self.karc.append(gs)
            self.kout = None
        # rotation pieces: v = par + perp, R v = par + c perp + s' (a x v)
        a, L = self.aE, self.LE

        def pieces(v):
            par = vscale(a, dot(v, a) / L)
            return (par, vsub(v, par), cross(a, v))
        self.kvecs = {}
        for j, (_, _, k) in enumerate(self.kedges):
            self.kvecs[('k', j)] = pieces(k)
        for g, (_, m) in enumerate(self.kfaces):
            self.kvecs[('m', g)] = pieces(m)
        for i, p in enumerate(K):
            self.kvecs[('p', i)] = pieces(p)
        if self.kout:
            for j, o in enumerate(self.kout):
                self.kvecs[('o', j)] = pieces(o)
        nm = lambda v: tuple(x.val() for x in v)
        self.kvecs_n = {key: tuple(nm(x) for x in val) for key, val in self.kvecs.items()}
        self.Pn_n = [nm(v) for v in self.Pn]
        self.Pd_n = [nm(v) for v in self.Pd]
        self.Pv_n = [nm(v) for v in self.Pv]
        self.absa = mp.sqrt(L.val())
        self._coef_exact = {}

    # -- coefficients of w . R v = A + B c + C s'
    def coef_n(self, w, key):
        par, perp, cr = self.kvecs_n[key]
        d = lambda x, y: x[0] * y[0] + x[1] * y[1] + x[2] * y[2]
        return (d(w, par), d(w, perp), d(w, cr))

    def coef_x(self, w, key):
        par, perp, cr = self.kvecs[key]
        return (dot(w, par), dot(w, perp), dot(w, cr))

    def quad_x(self, w, key):
        A, B, Cc = self.coef_x(w, key)
        return [A + B, Cc * 2, (A - B) * self.LE]   # low -> high in tau

    # -- roots in theta (numeric) of w . R v = 0; None if identically zero
    def roots(self, w_n, key):
        A, B, Cc = self.coef_n(w_n, key)
        L = self.LE.val()
        al, be, ga = (A - B) * L, 2 * Cc, A + B
        sc = max(abs(A), abs(B), abs(Cc), mp.mpf(1))
        if abs(al) < ZERO * sc and abs(be) < ZERO * sc and abs(ga) < ZERO * sc:
            return None, (al, be, ga)
        out = []
        if abs(al) < ZERO * sc:
            out.append(mp.pi)
            if abs(be) > ZERO * sc:
                out.append(2 * mp.atan(self.absa * (-ga / be)))
        else:
            disc = be * be - 4 * al * ga
            if disc > ZERO * sc * sc:
                sq = mp.sqrt(disc)
                for t in ((-be + sq) / (2 * al), (-be - sq) / (2 * al)):
                    out.append(2 * mp.atan(self.absa * t))
            elif abs(disc) <= ZERO * sc * sc:
                out.append(2 * mp.atan(self.absa * (-be / (2 * al))))
        return out, (al, be, ga)

    # -- rotation at theta: numeric (c, s') and exact at rational tau
    def cs_n(self, th):
        return mp.cos(th), mp.sin(th) / self.absa

    def cs_x(self, tau):
        if tau is None:  # theta = pi
            return self.E.c(-1), self.E.zero
        L = self.LE
        t = self.E.c(tau)
        den = L * t * t + 1
        return (1 - L * t * t) / den, (t * 2) / den


def rot_apply_x(fam, cs, key):
    par, perp, cr = fam.kvecs[key]
    c, s = cs
    return tuple(par[i] + perp[i] * c + cr[i] * s for i in range(3))


# ---- the face structure at one parameter value ----------------------------------------------------------------------------
class Evaluator:
    """values w . R v at one theta: numeric first, exact fallback (arcs: exact at the rational sample; walls: shared root by gcd)."""

    def __init__(self, fam, th, cs_exact=None, wall=None):
        self.fam, self.th = fam, th
        self.c, self.s = fam.cs_n(th)
        self.cs_exact = cs_exact
        self.wall = wall          # list of exact quadratics vanishing at this wall (for zero tests), or None
        self.cache = {}
        self.exact_used = 0

    def val(self, w_n, key):
        A, B, Cc = self.fam.coef_n(w_n, key)
        return A + B * self.c + Cc * self.s

    def sign_basic(self, w_n, w_x, key):
        """sign of w . R v, w a vector of P (numeric w_n, exact w_x)."""
        v = self.val(w_n, key)
        if abs(v) > ZERO:
            return 1 if v > 0 else -1
        # decide exactly
        self.exact_used += 1
        A, B, Cc = self.fam.coef_x(w_x, key)
        if A.is_zero() and B.is_zero() and Cc.is_zero():
            return 0
        if self.cs_exact is not None:
            c, s = self.cs_exact
            x = A + B * c + Cc * s
            return x.sign()
        # at theta = pi the value is A - B exactly (c = -1, s' = 0)
        if abs(self.th - mp.pi) < mp.mpf(10) ** -30:
            return (A - B).sign()
        # at another wall: zero iff the quadratic shares the wall's root (exact gcd with an event quadratic of this wall)
        qd = self.fam.quad_x(w_x, key)
        t = mp.tan(self.th / 2) / self.fam.absa
        for wq in self.wall:
            g = pgcd(qd, wq)
            if len(g) >= 2 and abs(sum(x.val() * t ** i for i, x in enumerate(g))) < mp.mpf(10) ** -30:
                return 0
        raise AssertionError(('near-zero value not explained exactly', float(v)))


def structure(fam, ev):
    """face structure at the evaluator's theta (see module docstring)."""
    P_n, P_x = fam.Pn_n, fam.Pn
    nK = len(fam.K0)
    nf = len(P_n)
    tri = nK == 3
    # signs n_f . R k_j
    NK = [[ev.sign_basic(P_n[f], P_x[f], ('k', j)) for j in range(len(fam.kedges))] for f in range(nf)]
    # support of K in direction n_f: corners maximizing n_f . R p ; ties exactly <=> NK zero on that edge
    faces = []
    sides_total = 0
    merged_sides = 0
    coincident = set()
    kinds = {}

    def add_kind(k):
        kinds[k] = kinds.get(k, 0) + 1
    NGON = C.NGON
    nonreg = 0
    for f in range(nf):
        vals = [ev.val(P_n[f], ('p', i)) for i in range(nK)]
        imax = max(range(nK), key=lambda i: vals[i])
        sup = [imax]
        for i in range(nK):
            if i != imax:
                j = next(jj for jj, (a_, b_, _) in enumerate(fam.kedges) if {a_, b_} == {i, imax})
                if NK[f][j] == 0:
                    sup.append(i)
        n = len(fam.Pfaces[f])
        if len(sup) == 1:
            sides_total += n
            add_kind(f'{NGON[n]} (kept face of P)')
            continue
        if len(sup) == 2:
            j = next(jj for jj, (a_, b_, _) in enumerate(fam.kedges) if {a_, b_} == set(sup))
            mrg = 0
            for (ei, fo, evec) in fam.fsides[f]:
                if NK[fo][j] == 0:      # R k parallel to this side
                    mrg += 1
            sides_total += n + 2 - mrg
            merged_sides += mrg   # each 2e edge is a merged side of both faces at it
            nonreg += 1
            add_kind(f'{n + 2 - mrg}-gon from {NGON[n]} widened by an edge of K' + (f' ({mrg} side{"s" if mrg > 1 else ""} 2e)' if mrg else ''))
            continue
        # a face of K parallel to f, same orientation
        g = next(gg for gg, (tri_, m) in enumerate(fam.kfaces) if set(tri_) == set(sup) and ev.val(P_n[f], ('m', gg)) > 0)
        coincident.add(g)
        mrg = 0
        anti = 0
        tri_ = fam.kfaces[g][0]
        kdirs = []
        for t in range(len(tri_)):
            i, j2 = tri_[t], tri_[(t + 1) % len(tri_)]
            jj = next(x for x, (a_, b_, _) in enumerate(fam.kedges) if {a_, b_} == {i, j2})
            sgn = 1 if fam.kedges[jj][0] == i else -1
            kdirs.append((jj, sgn))
        for (ei, fo, evec) in fam.fsides[f]:
            for jj, sgn in kdirs:
                if NK[fo][jj] == 0:
                    # parallel: same direction or opposite (numeric dot is far from zero here)
                    kp = fam.kvecs_n[('k', jj)]
                    kn = [kp[0][x] + kp[1][x] * ev.c + kp[2][x] * ev.s for x in range(3)]
                    en = [y.val() for y in evec]
                    dd = sgn * sum(kn[x] * en[x] for x in range(3))
                    assert abs(dd) > ZERO
                    if dd > 0:
                        mrg += 1
                    else:
                        anti += 1
        ns = n + 3 - mrg
        sides_total += ns
        merged_sides += mrg
        regular_hex = (n == 3 and mrg == 0 and anti == 3)
        if not regular_hex:
            nonreg += 1
        add_kind(f'{ns}-gon from {NGON[n]} and a face of K' + (' (regular hexagon)' if regular_hex else '') + (f' ({mrg} sides 2e)' if mrg else ''))
    # faces of K
    ne = len(fam.Pedges)
    DM = {}
    for g, (tri_, m) in enumerate(fam.kfaces):
        if g in coincident:
            continue
        # support of P in direction R m_g
        vals = [ev.val(fam.Pv_n[i], ('m', g)) for i in range(len(fam.Pv_n))]
        imax = max(range(len(vals)), key=lambda i: vals[i])
        # corners tied with imax: along edges at imax with d . R m = 0 (exact), then their neighbours (a face has >= 3)
        sup = {imax}
        changed = True
        while changed:
            changed = False
            for ei, (i, j, f1, f2) in enumerate(fam.Pedges):
                if (i in sup) != (j in sup):
                    key_ = (ei, g)
                    if key_ not in DM:
                        d_x = vsub(fam.Pv[j], fam.Pv[i])
                        d_n = tuple(x.val() for x in d_x)
                        DM[key_] = ev.sign_basic(d_n, d_x, ('m', g))
                    if DM[key_] == 0:
                        sup |= {i, j}
                        changed = True
        if len(sup) == 1:
            sides_total += 3
            add_kind('triangle (kept face of K)')
        elif len(sup) == 2:
            i, j = sorted(sup)
            d_x = vsub(fam.Pv[j], fam.Pv[i])
            mrg = 0
            for t in range(3):
                a_, b_ = tri_[t], tri_[(t + 1) % 3]
                jj = next(x for x, (p_, q_, _) in enumerate(fam.kedges) if {p_, q_} == {a_, b_})
                # R k parallel to d: both faces of P at that edge vanish against k
                ei = next(x for x, (p_, q_, f1, f2) in enumerate(fam.Pedges) if {p_, q_} == {i, j})
                f1, f2 = fam.Pedges[ei][2], fam.Pedges[ei][3]
                if NK[f1][jj] == 0 and NK[f2][jj] == 0:
                    mrg += 1
            sides_total += 5 - mrg
            merged_sides += mrg
            nonreg += 1
            add_kind(f'{5 - mrg}-gon from a face of K widened by an edge of P' + (f' ({mrg} side 2e)' if mrg else ''))
        else:
            raise AssertionError('face of K parallel to a face of P not caught from the P side')
    # proper crossings
    def endpoint_ok(ei, gs):
        i, j, _, _ = fam.Pedges[ei]
        d_x = vsub(fam.Pv[j], fam.Pv[i])
        d_n = tuple(x.val() for x in d_x)
        return any(ev.sign_basic(d_n, d_x, ('m', g)) == 0 for g in gs)
    X = 0
    squares = 0
    cross_pairs = []
    for ei, (i, j, f1, f2) in enumerate(fam.Pedges):
        for jj in range(len(fam.kedges)):
            s1, s2 = NK[f1][jj], NK[f2][jj]
            if s1 == 0 or s2 == 0 or s1 == s2:
                continue
            # p = s2 [(n2.Rk) n1 - (n1.Rk) n2] lies inside the P arc; is it inside the K arc?
            v1 = ev.val(P_n[f1], ('k', jj))
            v2 = ev.val(P_n[f2], ('k', jj))
            if tri:
                w = s2 * (v2 * ev.val(P_n[f1], ('o', jj)) - v1 * ev.val(P_n[f2], ('o', jj)))
                inside = w > ZERO
                if abs(w) <= ZERO:  # the crossing point is the corner +-Rm of the fan of K: allowed only if Rm lies on this arc exactly
                    assert endpoint_ok(ei, [0, 1]), 'crossing on the end of a half-circle not explained'
            else:
                g1, g2 = fam.karc[jj]
                pm1 = s2 * (v2 * ev.val(P_n[f1], ('m', g1)) - v1 * ev.val(P_n[f2], ('m', g1)))
                pm2 = s2 * (v2 * ev.val(P_n[f1], ('m', g2)) - v1 * ev.val(P_n[f2], ('m', g2)))
                m1, m2 = fam.kfaces[g1][1], fam.kfaces[g2][1]
                mm11, mm22, mm12 = dot(m1, m1).val(), dot(m2, m2).val(), dot(m1, m2).val()
                t1 = mm11 * pm2 - mm12 * pm1
                t2 = pm1 * mm22 - pm2 * mm12
                inside = t1 > ZERO and t2 > ZERO
                if abs(t1) <= ZERO or abs(t2) <= ZERO:
                    assert endpoint_ok(ei, [g1, g2]), 'crossing at a corner of the fan of K not explained'
            if inside:
                X += 1
                cross_pairs.append((ei, jj))
    sides_total += 4 * X
    for ei, jj in cross_pairs:
        i, j, _, _ = fam.Pedges[ei]
        d_x = vsub(fam.Pv[j], fam.Pv[i])
        d_n = tuple(x.val() for x in d_x)
        if ev.sign_basic(d_n, d_x, ('k', jj)) == 0:
            squares += 1
    nF = nf + len(fam.kfaces) - len(coincident) + X
    assert sides_total % 2 == 0
    nE = sides_total // 2
    nV = 2 - nF + nE
    if X - squares:
        add_kind('rhombus')
    if squares:
        kinds['square (parallelogram)'] = squares
    if X - squares:
        kinds['rhombus'] = X - squares
    return dict(V=nV, E=nE, F=nF, crossings=X, squares=squares, merged_edges=merged_sides // 2, coincident_faces=len(coincident),
                kinds=kinds, nonregular_nonparallelogram=nonreg, cross_pairs=cross_pairs)


# ---- a whole family -------------------------------------------------------------------------------------------------------
def run_family(fam, log):
    t0 = time.time()
    sol = fam.sol
    P_n, P_x = fam.Pn_n, fam.Pn
    # basic quantities and their roots
    basics = []
    for f in range(len(P_n)):
        for j in range(len(fam.kedges)):
            basics.append(('nk', f, j, P_n[f], P_x[f], ('k', j)))
    for ei, (i, j, f1, f2) in enumerate(fam.Pedges):
        d_x = vsub(fam.Pv[j], fam.Pv[i])
        d_n = tuple(x.val() for x in d_x)
        for g in range(len(fam.kfaces)):
            basics.append(('dm', ei, g, d_n, d_x, ('m', g)))
    events = []        # (theta, basic index)
    persistent = 0
    for bi, (kind, x, y, w_n, w_x, key) in enumerate(basics):
        rts, _ = fam.roots(w_n, key)
        if rts is None:
            A, B, Cc = fam.coef_x(w_x, key)
            assert A.is_zero() and B.is_zero() and Cc.is_zero(), 'numerically zero quantity not exactly zero'
            persistent += 1
            continue
        for th in rts:
            th = (th + mp.pi) % (2 * mp.pi) - mp.pi   # (-pi, pi]
            if th <= -mp.pi + mp.mpf(10) ** -50:
                th = mp.pi
            events.append((th, bi))
    events.sort(key=lambda e: e[0])
    # group equal roots (exact check by gcd)
    walls = []
    for th, bi in events:
        if walls and abs(th - walls[-1]['theta']) < mp.mpf(10) ** -40:
            walls[-1]['events'].append(bi)
        else:
            walls.append(dict(theta=th, events=[bi]))
    if len(walls) > 1 and abs((walls[0]['theta'] + 2 * mp.pi) - walls[-1]['theta']) < mp.mpf(10) ** -40:
        walls[0]['events'] += walls.pop()['events']
    exact_pairs = 0
    for w in walls:
        if len(w['events']) > 1:
            q0 = fam.quad_x(basics[w['events'][0]][4], basics[w['events'][0]][5])
            for bi in w['events'][1:]:
                g = pgcd(q0, fam.quad_x(basics[bi][4], basics[bi][5]))
                assert len(g) >= 2 or (abs(w['theta'] - mp.pi) < 1e-30), 'roots equal to 40 digits but no common factor'
                exact_pairs += 1
    for i in range(len(walls) - 1):
        assert walls[i + 1]['theta'] - walls[i]['theta'] > mp.mpf(10) ** -30, 'walls too close'
    # genuine walls: the event's normal lies on the actual normal arc of the other summand (numeric at the root, closed arcs)
    def genuine(w):
        th = w['theta']
        c, s = fam.cs_n(th)
        val = lambda wn, key: (lambda A, B, Cc: A + B * c + Cc * s)(*fam.coef_n(wn, key))
        for bi in w['events']:
            kind, x, y, w_n, w_x, key = basics[bi]
            if kind == 'nk':
                f, j = x, y
                if fam.kout is not None:
                    if val(P_n[f], ('o', j)) >= -ZERO:
                        return True
                else:
                    g1, g2 = fam.karc[j]
                    pm1, pm2 = val(P_n[f], ('m', g1)), val(P_n[f], ('m', g2))
                    m1, m2 = fam.kfaces[g1][1], fam.kfaces[g2][1]
                    mm11, mm22, mm12 = dot(m1, m1).val(), dot(m2, m2).val(), dot(m1, m2).val()
                    if mm11 * pm2 - mm12 * pm1 >= -ZERO and pm1 * mm22 - pm2 * mm12 >= -ZERO:
                        return True
            else:
                ei, g = x, y
                i, j, f1, f2 = fam.Pedges[ei]
                n1, n2 = P_n[f1], P_n[f2]
                # R m_g in the closed arc n1 -> n2 : (n1 x Rm).(n1 x n2) >= 0 and (Rm x n2).(n1 x n2) >= 0 (Binet-Cauchy)
                rm1, rm2 = val(n1, ('m', g)), val(n2, ('m', g))
                n11 = sum(t * t for t in n1)
                n22 = sum(t * t for t in n2)
                n12 = sum(n1[t] * n2[t] for t in range(3))
                if n11 * rm2 - n12 * rm1 >= -ZERO and rm1 * n22 - rm2 * n12 >= -ZERO:
                    return True
        return False
    walls = [w for w in walls if genuine(w)]
    nw = len(walls)
    # arcs and their rational samples
    arcs = []
    if nw == 0:
        arcs.append(dict(lo=-mp.pi, hi=mp.pi, tau=None, theta=mp.pi))
    else:
        for i in range(nw):
            lo = walls[i]['theta']
            hi = walls[i + 1]['theta'] if i + 1 < nw else walls[0]['theta'] + 2 * mp.pi
            mid = (lo + hi) / 2
            m2 = (mid + mp.pi) % (2 * mp.pi) - mp.pi
            if abs(abs(m2) - mp.pi) < (hi - lo) / 4:
                arcs.append(dict(lo=lo, hi=hi, tau=None, theta=mp.pi))
                continue
            t = mp.tan(m2 / 2) / fam.absa
            width = (hi - lo) / 4
            den = 1
            while True:
                tq = Fr(int(mp.nint(t * den)), den)
                th = 2 * mp.atan(fam.absa * (mp.mpf(tq.numerator) / tq.denominator))
                thw = th
                while thw < lo:
                    thw += 2 * mp.pi
                if lo + width / 2 < thw < hi - width / 2:
                    break
                den *= 2
            arcs.append(dict(lo=lo, hi=hi, tau=tq, theta=th))
    # symmetry maps theta -> eps theta + phi
    G = sol['G']
    maps = []
    emb = fam.emb
    K0 = fam.K0
    a, L = fam.aE, fam.LE
    keys0 = None
    for g in G:
        ga = matvec(g, fam.a)
        if not C.parallel(ga, fam.a):
            continue
        eps = (1 if det3(g) == fam.F.one else -1) * (1 if dot(ga, fam.a).sign() > 0 else -1)
        gE = tuple(tuple(emb(x) for x in r) for r in g)
        gK = [matvec(gE, p) for p in K0]
        gkeys = set(vkey(p) for p in gK)
        q = next(p_ for p_ in K0 if not vzero(vsub(p_, vscale(a, dot(p_, a) / L))))
        qpar = vscale(a, dot(q, a) / L)
        qp = vsub(q, qpar)
        for p in gK:
            ppar = vscale(a, dot(p, a) / L)
            if not vzero(vsub(ppar, qpar)):
                continue
            pp = vsub(p, ppar)
            n2 = dot(qp, qp)
            if not (dot(pp, pp) - n2).is_zero():
                continue
            c = dot(pp, qp) / n2
            s = dot(pp, cross(a, qp)) / (L * n2)
            img = [tuple(vscale(a, dot(v, a) / L)[i] + (v[i] - vscale(a, dot(v, a) / L)[i]) * c + cross(a, v)[i] * s for i in range(3)) for v in K0]
            if set(vkey(v) for v in img) == gkeys:
                phi = mp.atan2(s.val() * fam.absa, c.val())
                maps.append((eps, phi))
    assert any(abs(p) < 1e-30 and e == 1 for e, p in maps), 'identity map missing'
    uniq = []
    for e_, p_ in maps:
        if not any(e_ == e2 and abs((p_ - p2 + mp.pi) % (2 * mp.pi) - mp.pi) < mp.mpf(10) ** -30 for e2, p2 in uniq):
            uniq.append((e_, p_))
    maps = uniq

    def norm(th):
        return (th + mp.pi) % (2 * mp.pi) - mp.pi

    def arc_of(th):
        if nw == 0:
            return 0
        for i, A_ in enumerate(arcs):
            x = th
            while x < A_['lo']:
                x += 2 * mp.pi
            while x >= A_['lo'] + 2 * mp.pi:
                x -= 2 * mp.pi
            if A_['lo'] < x < A_['hi']:
                assert x - A_['lo'] > mp.mpf(10) ** -20 and A_['hi'] - x > mp.mpf(10) ** -20
                return i
        raise AssertionError('image of a sample not in an arc')

    def wall_of(th):
        for i, w in enumerate(walls):
            if abs(norm(th - w['theta'])) < mp.mpf(10) ** -25:
                return i
        raise AssertionError('image of a wall is not a wall')
    par = list(range(len(arcs)))
    find = lambda x: x if par[x] == x else find(par[x])
    for i, A_ in enumerate(arcs):
        for eps, phi in maps:
            j = arc_of(norm(eps * A_['theta'] + phi))
            par[find(i)] = find(j)
    acls = {}
    for i in range(len(arcs)):
        acls.setdefault(find(i), []).append(i)
    wpar = list(range(nw))
    wfind = lambda x: x if wpar[x] == x else wfind(wpar[x])
    for i, w in enumerate(walls):
        for eps, phi in maps:
            j = wall_of(norm(eps * w['theta'] + phi))
            wpar[wfind(i)] = wfind(j)
    wcls = {}
    for i in range(nw):
        wcls.setdefault(wfind(i), []).append(i)
    # structures of the class representatives
    out_arcs = []
    for r, members in sorted(acls.items(), key=lambda kv: kv[0]):
        A_ = arcs[r]
        csx = fam.cs_x(A_['tau'])
        ev = Evaluator(fam, A_['theta'], cs_exact=csx)
        st = structure(fam, ev)
        reg = None
        if st['nonregular_nonparallelogram'] == 0 and st['crossings'] > st['squares']:
            reg = regular_member(fam, st, A_)
        elif st['nonregular_nonparallelogram'] == 0 and st['crossings'] == st['squares']:
            reg = 'whole arc regular-faced'
        out_arcs.append(dict(members=len(members), theta_deg=float(mp.degrees(A_['theta'])), tau=str(A_['tau']) if A_['tau'] is not None else 'inf',
                             lo_deg=float(mp.degrees(A_['lo'])), hi_deg=float(mp.degrees(A_['hi'])),
                             V=st['V'], E=st['E'], F=st['F'], kinds=st['kinds'], merged_edges=st['merged_edges'],
                             equal_edged=st['merged_edges'] == 0, regular_member=reg, exact_decisions=ev.exact_used))
    out_walls = []
    for r, members in sorted(wcls.items(), key=lambda kv: kv[0]):
        w = walls[r]
        qs = [fam.quad_x(basics[bi][4], basics[bi][5]) for bi in w['events']]
        ev = Evaluator(fam, w['theta'], wall=qs)
        st = structure(fam, ev)
        reg = (st['nonregular_nonparallelogram'] == 0 and st['crossings'] == st['squares'])
        evk = {}
        for bi in w['events']:
            k = 'face of P parallel to an edge of K' if basics[bi][0] == 'nk' else 'face of K parallel to an edge of P'
            evk[k] = evk.get(k, 0) + 1
        out_walls.append(dict(members=len(members), theta_deg=float(mp.degrees(w['theta'])), events=evk,
                              V=st['V'], E=st['E'], F=st['F'], kinds=st['kinds'], merged_edges=st['merged_edges'],
                              equal_edged=st['merged_edges'] == 0, regular_faced=reg, exact_decisions=ev.exact_used))
    return dict(walls=nw, arcs=len(arcs), symmetry_maps=len(maps), persistent_zero_quantities=persistent,
                coincident_root_pairs_checked_exactly=exact_pairs, arc_classes=out_arcs, wall_classes=out_walls,
                _arcs=arcs, _acls=acls, _walls=walls, _wcls=wcls, seconds=round(time.time() - t0, 1))


def regular_member(fam, st, A_):
    """all parallelograms squares: d . R k = 0 for every crossing pair; linear in (c, s'); exact."""
    eqs = []
    for ei, jj in st['cross_pairs']:
        i, j, _, _ = fam.Pedges[ei]
        d_x = vsub(fam.Pv[j], fam.Pv[i])
        eqs.append(fam.coef_x(d_x, ('k', jj)))
    # find two independent equations
    for (A1, B1, C1), (A2, B2, C2) in itertools.combinations(eqs, 2):
        D = B1 * C2 - B2 * C1
        if not D.is_zero():
            c = (-A1 * C2 + A2 * C1) / D
            s = (-B1 * A2 + B2 * A1) / D
            if not (c * c + fam.LE * s * s - 1).is_zero():
                return None
            if not all((A + B * c + Cc * s).is_zero() for A, B, Cc in eqs):
                return None
            th = mp.atan2(s.val() * fam.absa, c.val())
            x = th
            while x < A_['lo']:
                x += 2 * mp.pi
            return f'theta = {float(mp.degrees(th)):.6f} deg' if A_['lo'] < x < A_['hi'] else None
    # rank <= 1: one equation A + B c + C s' = 0 on the circle: a quadratic in tau (exact coefficients), roots decided against the arc
    nz = [e for e in eqs if not (e[0].is_zero() and e[1].is_zero() and e[2].is_zero())]
    if not nz:
        return 'every member'
    A1, B1, C1 = nz[0]
    for A2, B2, C2 in nz[1:]:   # all equations proportional, or no solution
        if not ((A1 * B2 - A2 * B1).is_zero() and (A1 * C2 - A2 * C1).is_zero() and (B1 * C2 - B2 * C1).is_zero()):
            return None
    q = [A1 + B1, C1 * 2, (A1 - B1) * fam.LE]
    out = []
    qa, qb, qc = q[2].val(), q[1].val(), q[0].val()
    if q[2].is_zero():
        cands = [] if q[1].is_zero() else [-qc / qb]
    else:
        disc = qb * qb - 4 * qa * qc
        if (q[1] * q[1] - q[2] * q[0] * 4).sign() < 0:
            cands = []
        else:
            sq = mp.sqrt(disc)
            cands = [(-qb + sq) / (2 * qa), (-qb - sq) / (2 * qa)]
    if q[2].is_zero():
        cands = cands + [mp.inf]   # theta = pi
    for tau in cands:
        th = mp.pi if tau == mp.inf else 2 * mp.atan(tau * fam.absa)
        x = th
        while x < A_['lo']:
            x += 2 * mp.pi
        while x >= A_['lo'] + 2 * mp.pi:
            x -= 2 * mp.pi
        assert abs(x - A_['lo']) > mp.mpf(10) ** -30 and abs(x - A_['hi']) > mp.mpf(10) ** -30
        if A_['lo'] < x < A_['hi']:
            out.append(f'theta = {float(mp.degrees(th)):.6f} deg')
    return '; '.join(out) if out else None


# ---- driver ---------------------------------------------------------------------------------------------------------------
def families_of(sol):
    F = sol['field']
    G = sol['G']
    lines = C.group_parts(G, F)[0]
    reps = []
    for ax, o in lines:
        if not any(C.parallel(matvec(g, ax), r[0]) for r in reps for g in G):
            reps.append((ax, o))
    out = []
    for ax, o in sorted(reps, key=lambda r: -r[1]):
        rev = any(C.parallel(matvec(g, ax), ax) and dot(matvec(g, ax), ax).sign() < 0 for g in G)
        for kt, signed in (('tri3', False), ('tri2', True), ('tet3', True), ('tet2', False)):
            for sg in ((1, -1) if signed and not rev else (1,)):
                out.append((ax, o, kt, sg))
    return out


def hull_check(fam, A_, st_row, name, sol):
    """exact hull at the arc's rational sample, through caps.cap with this family's field."""
    cs = fam.cs_x(A_['tau'])
    K = [rot_apply_x(fam, cs, ('p', i)) for i in range(len(fam.K0))]
    tag = ('fam', fam.E.name)
    if (name, tag) not in C._CTX:
        emb = fam.emb
        ev = lambda v: tuple(emb(x) for x in v)
        H = sol['hull']

        class X_:
            pass
        X = X_()
        X.emb = emb
        full = HMODE == 'full'   # counts mode: caps.cap uses only verts, faces, edges, e2 (G and normals serve the steps it skips)
        C._CTX[(name, tag)] = dict(F=fam.E, X=X, k=tag, verts=[ev(v) for v in sol['verts']], G=[tuple(ev(r) for r in g) for g in sol['G']] if full else None,
                                   faces=H['faces'], normals=[ev(n) for n in H['normals']] if full else None, edges=H['edges'], e2=emb(sol['e2']))
    r = C.cap(name, sol, dict(kind='triangle' if len(K) == 3 else 'tetrahedron', k=tag, K=K, how='family sample'), counts_only=(HMODE == 'counts'))
    return (r['V'], r['E'], r['F']) == (st_row['V'], st_row['E'], st_row['F']) and (r['edges_by_kind']['merged'] == st_row['merged_edges']), r


def main():
    S = geom.solids()
    by_abbr = {S[n]['abbr']: n for n in S}
    caps_rows = json.load(open(os.path.join(RDIR, 'caps.json')))
    for ab in ARGS[1:]:
        name = by_abbr[ab]
        sol = C.prepare(S, name)
        log = open(os.path.join(OUTD, ab + ('' if 'fams' not in OPTS else '.hulls-' + OPTS['fams'].replace(':', '-')) + '.log'), 'w')

        def say(*x):
            s_ = ' '.join(str(y) for y in x)
            print(s_, flush=True)
            log.write(s_ + '\n')
            log.flush()
        t0 = time.time()
        res = []
        fams_done = []
        nh = nh_ok = 0
        SUB = OPTS.get("fams")
        flist = families_of(sol)
        idx = range(len(flist)) if SUB is None else range(int(SUB.split(":")[0]), min(len(flist), int(SUB.split(":")[1])))
        for fi_ in idx:
            ax, o, kt, sg = flist[fi_]
            fam = Family(sol, ax, o, kt, sg)
            r = run_family(fam, log)
            label = f'{kt}{"+" if sg > 0 and kt in ("tri2", "tet3") else ("-" if sg < 0 else "")} on a {o}-fold axis'
            # hull cross-check on the first NHULL arc classes
            hc = []
            for k_, (rep, members) in enumerate(sorted(r['_acls'].items(), key=lambda kv: kv[0])):
                if k_ >= NHULL:
                    break
                ok, hr = hull_check(fam, r['_arcs'][rep], r['arc_classes'][k_], name, sol)
                hc.append(ok)
                nh += 1
                nh_ok += ok
                if not ok:
                    say(f'  HULL MISMATCH {label} arc class {k_}: rule {r["arc_classes"][k_]["V"], r["arc_classes"][k_]["E"], r["arc_classes"][k_]["F"]} '
                        f'hull {hr["V"], hr["E"], hr["F"]} merged {hr["edges_by_kind"]}')
            row = dict(solid=name, abbr=ab, family=label, ktype=kt, sigma=sg, axis_order=o, axis=[repr(x) for x in ax], field=fam.E.name,
                       field_degree=fam.E.d, **{k: v for k, v in r.items() if not k.startswith('_')}, hull_checks=hc)
            res.append(row)
            say(f'{name} | {label:22s} | field degree {fam.E.d:2d} | genuine walls {r["walls"]:4d}, arcs {r["arcs"]:4d} | classes: arcs {len(r["arc_classes"]):3d}, '
                f'walls {len(r["wall_classes"]):3d} | maps {r["symmetry_maps"]:2d} | persistent zeros {r["persistent_zero_quantities"]} | '
                f'hull checks {sum(hc)}/{len(hc)} | {r["seconds"]} s')
            for ac in r['arc_classes']:
                say(f'    arc  x{ac["members"]:3d} theta {ac["lo_deg"]:9.4f}..{ac["hi_deg"]:9.4f}: V={ac["V"]} E={ac["E"]} F={ac["F"]} {ac["kinds"]}'
                    f'{" regular member: " + str(ac["regular_member"]) if ac["regular_member"] else ""}')
            for wc in r['wall_classes']:
                say(f'    wall x{wc["members"]:3d} theta {wc["theta_deg"]:9.4f}: V={wc["V"]} E={wc["E"]} F={wc["F"]} 2e={wc["merged_edges"]} '
                    f'{"REGULAR " if wc["regular_faced"] else ""}{wc["events"]} {wc["kinds"]}')
            fams_done.append((fam, r, label))
        if SUB is not None:  # a part run (hull checks of some families): no controls, own output file
            json.dump([dict(family=x["family"], hull_checks=x["hull_checks"]) for x in res], open(os.path.join(OUTD, f"{ab}.hulls-{SUB.replace(chr(58), chr(45))}.json"), "w"), indent=1)
            say(f"{name} families {SUB}: hull checks {nh_ok}/{nh} (hull mode {HMODE})")
            say("FINAL ok" if nh_ok == nh else "FINAL FAIL")
            continue
        # CONTROL: every stored cap position of this solid (caps.json) must sit in a family with the same V, E, F
        import numpy as np
        rows = [x for x in caps_rows if x['abbr'] == ab]
        Gf = [np.array([[float(x) for x in rr] for rr in g]) for g in sol['G']]
        nctrl = nctrl_ok = 0
        for x in rows:
            Kx = np.array(x['K_float'], float)
            Kx = Kx - Kx.mean(axis=0)
            Kx = Kx / np.linalg.norm(Kx, axis=1).max()
            hits = []
            for fam, r, label in fams_done:
                if len(fam.K0) != len(Kx):
                    continue
                K0 = np.array([[float(c.val()) for c in p] for p in fam.K0])
                K0 = K0 / np.linalg.norm(K0, axis=1).max()
                ah = np.array([float(c.val()) for c in fam.aE])
                ah = ah / np.linalg.norm(ah)
                qi = max(range(len(K0)), key=lambda i: np.linalg.norm(K0[i] - (K0[i] @ ah) * ah))
                q = K0[qi]
                qp = q - (q @ ah) * ah
                found = None
                for g in Gf:
                    Y = Kx @ g.T
                    for y in Y:
                        if abs(y @ ah - q @ ah) > 1e-8:
                            continue
                        yp = y - (y @ ah) * ah
                        if abs(np.linalg.norm(yp) - np.linalg.norm(qp)) > 1e-8:
                            continue
                        c = (qp @ yp) / (qp @ qp)
                        s = (np.cross(ah, qp) @ yp) / (qp @ qp)
                        th = math.atan2(s, c)
                        Rm = c * np.eye(3) + s * np.array([[0, -ah[2], ah[1]], [ah[2], 0, -ah[0]], [-ah[1], ah[0], 0]]) + (1 - c) * np.outer(ah, ah)
                        Z = K0 @ Rm.T
                        if all(np.min(np.linalg.norm(Y - z, axis=1)) < 1e-7 for z in Z):
                            found = th
                            break
                    if found is not None:
                        break
                if found is None:
                    continue
                # locate: wall or arc
                cls = None
                for k_, (rep, members) in enumerate(sorted(r['_wcls'].items(), key=lambda kv: kv[0])):
                    for mi in members:
                        d = (found - float(r['_walls'][mi]['theta']) + math.pi) % (2 * math.pi) - math.pi
                        if abs(d) < 1e-7:
                            cls = ('wall', r['wall_classes'][k_])
                if cls is None:
                    for k_, (rep, members) in enumerate(sorted(r['_acls'].items(), key=lambda kv: kv[0])):
                        for mi in members:
                            A_ = r['_arcs'][mi]
                            t = found
                            while t < float(A_['lo']):
                                t += 2 * math.pi
                            while t >= float(A_['lo']) + 2 * math.pi:
                                t -= 2 * math.pi
                            if float(A_['lo']) < t < float(A_['hi']):
                                cls = ('arc', r['arc_classes'][k_])
                same = cls is not None and (cls[1]['V'], cls[1]['E'], cls[1]['F'], cls[1]['merged_edges']) == (x['V'], x['E'], x['F'], x['edges_by_kind']['merged'])
                hits.append((label, cls[0] if cls else None, same))
            ok = bool(hits) and all(h[2] for h in hits)
            nctrl += 1
            nctrl_ok += ok
            say(f'  CONTROL {"PASS" if ok else "FAIL"} stored position {x["caps"]} caps {x["symmetry"]:4s} V={x["V"]} E={x["E"]} F={x["F"]} '
                f'({"; ".join(x["hows"])[:70]}) found in {[(h[0], h[1]) for h in hits]}')
        json.dump(res, open(os.path.join(OUTD, ab + '.json'), 'w'), indent=1)
        say(f'{name}: {len(res)} families; hull checks {nh_ok}/{nh}; {time.time() - t0:.0f} s')
        say(f'controls: stored cap positions found in a family with equal V, E, F, 2e edges: {nctrl_ok}/{nctrl}')
        say('FINAL ok' if nh_ok == nh and nctrl_ok == nctrl else 'FINAL FAIL')


if __name__ == '__main__':
    main()
