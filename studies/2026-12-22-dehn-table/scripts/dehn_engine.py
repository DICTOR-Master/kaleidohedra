"""Exact Dehn invariants in one basis (DICTO decision 1a, 21 Dec 2026).

Purpose: read every edge of a convex polyhedron from exact coordinates, express each dihedral angle exactly in the
fixed basis  T = arccos(1/3),  A = arccos(1/sqrt5),  B = arccos((3 - sqrt5)/sqrt(3(10 - 2 sqrt5)))  modulo Q*pi
(the basis of the Dehn Canon library: T = tetDihedral, A = wordAlpha, B = wordBeta), and return the Dehn invariant
as one exact real coefficient per basis angle:  D(P) = L_T (x) T + L_A (x) A + L_B (x) B   in  R (x)_Q (R / Q pi).
(R (x)_Q span{T, A, B} is R^3, so the three real coefficients determine the invariant on this span.)

Angle step: PSLQ (mpmath, 80 digits) proposes integers with m*theta + c1*pi + c2*T + c3*A + c4*B = 0; the relation is
then CERTIFIED EXACTLY: sin(m*theta + c2*T + c3*A + c4*B) is expanded with exact cos/sin values and its minimal
polynomial is checked to be x (so the combination is an integer multiple of pi).  An angle with no relation is
reported as NEW (numerical evidence only) and added to the basis.
Coefficients L are exact radicals; equalities and zeros are decided by minimal polynomials (sympy), never by floats.
Exact edge pass (22 Dec recheck): no step guesses a closed form.  Coordinates must be exact (a float raises); squared
lengths and cosines are only rewritten by exact identities (expand, radsimp); the face structure read from the float hull
is verified exactly (every face corner on the exact face plane, every other corner strictly inside); a displayed simpler
form (nsimplify / sqrtdenest) is used only after it is proved equal to the raw exact value by its minimal polynomial.
(The earlier pass applied nsimplify to squared lengths and to totals, which can return a numerically guessed nested
radical; seen on the truncated cuboctahedron in heptahedra_rows.py.)
"""
import itertools, functools
import sympy as sp
import mpmath as mp
import numpy as np
from scipy.spatial import ConvexHull

mp.mp.dps = 80
s2, s3, s5 = sp.sqrt(2), sp.sqrt(3), sp.sqrt(5)
phi = (1 + s5) / 2
X = sp.Symbol('x')

# ---- the basis -----------------------------------------------------------------------------------------------
BASIS = {  # name -> (cos, sin) exact
    'T': (sp.Rational(1, 3), 2 * s2 / 3),
    'A': (1 / s5, 2 / s5),
    'B': (sp.sqrt((5 - 2 * s5) / 15), sp.sqrt((10 + 2 * s5) / 15)),
}
NAMES = ['T', 'A', 'B']
NEWLOG = []


def is_zero(e):
    """exact: e == 0 iff its minimal polynomial is x (no numerical decision)."""
    e = sp.expand(sp.sympify(e))
    if e == 0:
        return True
    if e.is_Rational:
        return False
    return sp.minimal_polynomial(e, X) == X


def exact_num(x):
    """an exact sympy number from an int or sympy expression; floats are refused (no guessing)."""
    if isinstance(x, sp.Basic):
        if x.has(sp.Float):
            raise ValueError(f'inexact coordinate {x}')
        return x
    if isinstance(x, int):
        return sp.Integer(x)
    raise ValueError(f'inexact coordinate {x!r}')


def mpval(e):
    return mp.mpf(sp.N(e, 90).__str__()) if e.is_real else mp.mpc(sp.N(e, 90))


def cexp_pow(c, s, k):
    """(c + i s)^k exactly, k integer (negative -> conjugate)."""
    if k < 0:
        s, k = -s, -k
    re, im = sp.Integer(1), sp.Integer(0)
    for _ in range(k):
        re, im = sp.expand(re * c - im * s), sp.expand(re * s + im * c)
    return re, im


@functools.lru_cache(maxsize=None)
def identify(cos_key):
    """cos_key: srepr of an exact cosine. Returns (dict name->Fraction coefficient, certified flag)."""
    c = sp.sympify(cos_key)
    s = sp.sqrt(sp.expand(1 - c * c))
    th = mp.acos(mpval(c))
    vec = [th, mp.pi] + [mp.acos(mpval(BASIS[n][0])) for n in NAMES]
    rel = mp.pslq(vec, maxcoeff=10 ** 6, maxsteps=10 ** 6)
    if rel is None or rel[0] == 0:
        name = f'N{len(NAMES) - 2}'
        BASIS[name] = (c, s)
        NAMES.append(name)
        NEWLOG.append((name, str(c), float(th)))
        return {name: sp.Rational(1)}, 'new-basis-angle'
    m, cp, cs_ = rel[0], rel[1], rel[2:]
    # certify: sin(m th + sum c_k b_k) == 0 exactly
    re, im = cexp_pow(c, s, m)
    for n, k in zip(NAMES, cs_):
        if k:
            r2, i2 = cexp_pow(BASIS[n][0], BASIS[n][1], k)
            re, im = sp.expand(re * r2 - im * i2), sp.expand(re * i2 + im * r2)
    ok = is_zero(im)
    coeffs = {n: sp.Rational(-k, m) for n, k in zip(NAMES, cs_) if k}
    return coeffs, ('certified' if ok else 'NOT-CERTIFIED')


# ---- polyhedra -------------------------------------------------------------------------------------------------
class Poly:
    def __init__(self, name, verts, note=''):
        self.name, self.note = name, note
        self.V = [tuple(exact_num(x) for x in v) for v in verts]
        self.Vf = np.array([[float(x) for x in v] for v in self.V])
        self._faces()

    def _faces(self):
        h = ConvexHull(self.Vf)
        faces = {}
        for eq in h.equations:
            key = tuple(np.round(eq, 7))
            faces[key] = eq
        self.faces = []
        for eq in faces.values():
            on = [i for i in range(len(self.V)) if abs(self.Vf[i] @ eq[:3] + eq[3]) < 1e-7]
            self.faces.append(on)
        # exact outward normals
        cen = [sum(v[k] for v in self.V) / len(self.V) for k in range(3)]
        self.N = []
        for f in self.faces:
            a, b = self.V[f[0]], None
            for i, j in itertools.combinations(f[1:], 2):
                u = [self.V[i][k] - a[k] for k in range(3)]
                w = [self.V[j][k] - a[k] for k in range(3)]
                n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]
                if max(abs(float(x)) for x in n) > 1e-9:
                    break
            n = [sp.expand(x) for x in n]
            if float(sum(n[k] * (a[k] - cen[k]) for k in range(3))) < 0:
                n = [-x for x in n]
            self.N.append(n)
        # exact verification of the face structure read from the float hull
        for f, n in zip(self.faces, self.N):
            a = self.V[f[0]]
            for i in range(len(self.V)):
                val = sp.expand(sum(n[k] * (self.V[i][k] - a[k]) for k in range(3)))
                if i in f:
                    assert is_zero(val), (self.name, 'face corner off its plane')
                else:
                    assert not is_zero(val) and float(val) < 0, (self.name, 'corner not strictly inside a face plane')
        self.edges = []
        for p, q in itertools.combinations(range(len(self.faces)), 2):
            common = sorted(set(self.faces[p]) & set(self.faces[q]))
            if len(common) >= 2:
                assert len(common) == 2, (self.name, common)
                self.edges.append((p, q, common[0], common[1]))
        assert len(self.V) - len(self.edges) + len(self.faces) == 2, self.name

    def volume_float(self):
        return ConvexHull(self.Vf).volume

    def edge_data(self):
        out = []
        for p, q, i, j in self.edges:
            d2 = sp.radsimp(sp.expand(sum((self.V[i][k] - self.V[j][k]) ** 2 for k in range(3))))
            L = sp.sqrt(d2)
            n1, n2 = self.N[p], self.N[q]
            dot = sp.expand(sum(n1[k] * n2[k] for k in range(3)))
            nn = sp.expand(sum(x * x for x in n1) * sum(x * x for x in n2))
            c = sp.radsimp(-dot / sp.sqrt(nn))  # interior dihedral angle = pi - angle(normals); exact, not denested
            out.append((L, c))
        return out

    def dehn(self):
        """dict basis-name -> exact real coefficient; plus list of (length, cos, coeffs, status) kinds."""
        tot, kinds = {}, {}
        for L, c in self.edge_data():
            key = sp.srepr(c)
            coeffs, st = identify(key)
            for n, q in coeffs.items():
                tot[n] = tot.get(n, 0) + q * L
            kk = (sp.srepr(L), key)
            kinds.setdefault(kk, [L, c, coeffs, st, 0])[4] += 1
        return {n: simp(v) for n, v in tot.items()}, list(kinds.values())


def simp(e):
    """a shorter form of the exact value e, used only if proved equal to e (minimal polynomial of the difference)."""
    e = sp.expand(sp.sympify(e))
    best = e
    for f in (lambda u: sp.radsimp(u), lambda u: sp.sqrtdenest(sp.radsimp(u)), lambda u: sp.nsimplify(u),
              lambda u: sp.sqrtdenest(sp.nsimplify(u))):
        try:
            c = f(e)
        except Exception:
            continue
        if c.has(sp.Float) or sp.count_ops(c) >= sp.count_ops(best):
            continue
        if is_zero(sp.expand(c - e)):
            best = c
    return best


def scale(verts, t):
    return [tuple(t * x for x in v) for v in verts]


def cyc_signs(base):
    out = []
    for r in range(3):
        v = base[r:] + base[:r]
        for sg in itertools.product([1, -1], repeat=3):
            w = tuple(sg[k] * v[k] for k in range(3))
            if w not in out:
                out.append(w)
    return out


def dvec_add(*terms):
    """terms: (coefficient, dehn-dict). Exact linear combination."""
    out = {}
    for k, d in terms:
        for n, v in d.items():
            out[n] = out.get(n, 0) + k * v
    return {n: simp(v) for n, v in out.items()}


def dvec_is_zero(d):
    return all(is_zero(sp.expand(v)) for v in d.values())


def dvec_eq(d1, d2):
    return dvec_is_zero(dvec_add((1, d1), (-1, d2)))
