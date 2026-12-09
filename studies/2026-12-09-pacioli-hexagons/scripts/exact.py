# DICTO · dictospheres.com — exact special angles and certified hulls for every event found by scan.py (Pacioli-hexagon study, DICTO
# 9 Dec 2026). For each event: tanθ exactly (a coincidence of two corners gives a linear equation; a new coplanar face gives the
# cubic det(p2 − p1, p3 − p1, p4 − p1) = 0 in tanθ, factored over the base field); every corner exact in the number field it generates;
# the hull certified (each face's corners exactly coplanar, every other corner strictly inside by interval arithmetic, no further
# corner on a face plane); then faces by type, edge lengths and dihedral types (exact classes), the full symmetry group (orientation-
# reversing elements verified exactly), chirality, isogonal / isohedral, regular-faced, and the combinatorial type against the
# Platonic and Archimedean solids (graph isomorphism of the face–corner incidence). Also one generic angle per interval (the
# one-parameter families). With Claude (Anthropic).
# usage: exact.py KIND GROUP [--generic]
import os, sys, json, math, itertools, time
from collections import Counter, defaultdict
import numpy as np
import sympy as sp
from sympy import QQ
from mpmath import iv
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
LOG = os.path.join(HERE, '..', 'logs')
from pacioli import GROUPS, FAMILY, merged_faces, polygon_order, controls
iv.dps = 40
t_ = sp.Symbol('t')


def ks(x):
    a, b, c, d = x.v; return sp.Rational(a) + sp.Rational(b) * sp.sqrt(2) + sp.Rational(c) * sp.sqrt(5) + sp.Rational(d) * sp.sqrt(10)


def sqrt_atoms(e):
    return {p for p in sp.sympify(e).atoms(sp.Pow) if p.exp == sp.Rational(1, 2)}


class Field:
    """sympy algebraic field with certified interval values (primitive element isolated exactly)."""
    def __init__(self, gens):
        self.gens = list(gens)
        self.D = QQ.algebraic_field(*self.gens) if self.gens else None
        if self.D is not None:
            mod = [QQ.to_sympy(c) for c in self.D.mod.to_list()]
            x = sp.Symbol('x'); P = sp.Poly(mod, x)
            val = sp.N(self.D.ext.as_expr(), 60)
            for (a, b), mlt in P.intervals(eps=sp.Rational(1, 10 ** 45)):
                if a <= val <= b: self.root = iv.mpf([str(sp.N(a, 50)), str(sp.N(b, 50))]); break
            else: raise ValueError('root not isolated')
            # widen a hair to be safe with decimal conversion
            w = iv.mpf(10) ** -44; self.root = iv.mpf([self.root.a - w, self.root.b + w])
            self.deg = P.degree()
    def el(self, e):
        """sympy expression -> field element, by arithmetic on cached square-root atoms (fast)."""
        e = sp.sympify(e)
        if not hasattr(self, '_c'): self._c = {}
        if e in self._c: return self._c[e]
        if e.is_Rational: r = self.D.convert(QQ(int(e.p), int(e.q)))
        elif e.is_Add:
            r = self.D.zero
            for a in e.args: r = r + self.el(a)
        elif e.is_Mul:
            r = self.D.one
            for a in e.args: r = r * self.el(a)
        elif e.is_Pow and e.exp.is_Integer:
            b = self.el(e.base); n = int(e.exp); r = self.D.one
            for _ in range(abs(n)): r = r * b
            if n < 0: r = self.D.one / r
        elif e.is_Pow and e.exp == sp.Rational(-1, 2): r = self.D.one / self.el(sp.sqrt(e.base))
        else: r = self.D.from_sympy(e)
        self._c[e] = r; return r
    def ivl(self, a):
        if self.D is None: return iv.mpf(sp.Rational(a).p) / sp.Rational(a).q
        acc = iv.mpf(0)
        for c in a.to_list():
            q = QQ.to_sympy(c); acc = acc * self.root + iv.mpf(int(q.p)) / int(q.q)
        return acc
    def zero(self, a): return (not a) if self.D is not None else a == 0
    def key(self, a): return tuple(a.to_list()) if self.D is not None else (a,)
    def sym(self, a): return self.D.to_sympy(a) if self.D is not None else a


class TE:
    """element of a tower field B[t]/(fac): a Poly over the base algebraic field, reduced mod fac."""
    __slots__ = ('p', 'T')
    def __init__(self, p, T): self.p = p.rem(T.fac) if p.degree() >= T.n else p; self.T = T
    def __add__(s, o): return TE(s.p + o.p, s.T)
    def __sub__(s, o): return TE(s.p - o.p, s.T)
    def __neg__(s): return TE(-s.p, s.T)
    def __mul__(s, o): return TE(s.p * o.p, s.T)
    def __truediv__(s, o): return TE(s.p * o.p.invert(s.T.fac), s.T)
    def __pow__(s, n):
        r = s.T.one
        for _ in range(n): r = r * s
        return r


class Tower:
    """F0(u) for a root u of the irreducible polynomial fac over F0 (u ≈ uf). Equality exact (mod fac, valid for every root since fac
    is irreducible); u enclosed in a certified interval (sign change of fac at its ends, other roots far away)."""
    def __init__(self, F0, fac, uf):
        self.F0 = F0; self.fac = fac; self.n = fac.degree(); self.deg = F0.deg * self.n
        self.one = TE(sp.Poly([F0.D.one], t_, domain=F0.D), self)
        cs = [F0.D.from_sympy(c) for c in fac.all_coeffs()]
        civ = [F0.ivl(c) for c in cs]
        import mpmath
        mpmath.mp.dps = 50
        rts = mpmath.polyroots([mpmath.mpf(c.mid) for c in civ], maxsteps=200, extraprec=200)
        r = min((x for x in rts if abs(mpmath.im(x)) < 1e-20), key=lambda x: abs(mpmath.re(x) - uf)); r = mpmath.re(r)
        others = [x for x in rts if abs(x - r) > 1e-30]
        assert all(abs(x - r) > 1e-8 for x in others)
        d = mpmath.mpf(10) ** -32
        def fv(x):
            acc = iv.mpf(0)
            for c in civ: acc = acc * x + c
            return acc
        lo, hi = fv(iv.mpf(r - d)), fv(iv.mpf(r + d))
        assert (lo.b < 0 < hi.a) or (hi.b < 0 < lo.a), 'root not certified'
        self.root = iv.mpf([r - d, r + d]); self.uf = float(r)
        self.u = TE(sp.Poly([F0.D.one, F0.D.zero], t_, domain=F0.D), self)
    def lift(self, a): return TE(sp.Poly([a], t_, domain=self.F0.D), self)
    def el(self, e): return self.lift(self.F0.el(e))
    def ivl(self, a):
        acc = iv.mpf(0)
        for c in a.p.rep.to_list(): acc = acc * self.root + self.F0.ivl(c)
        return acc
    def zero(self, a): return a.p.is_zero
    def key(self, a): return tuple(tuple(c.to_list()) for c in a.p.rep.to_list())
    def sym(self, a): return None
    def describe(self):
        cs = [sp.radsimp(c) for c in self.fac.monic().all_coeffs()]
        return ' + '.join(f'({c})·u^{self.n - i}' for i, c in enumerate(cs))


def vsub(p, q): return [x - y for x, y in zip(p, q)]
def vadd(p, q): return [x + y for x, y in zip(p, q)]
def vdot(p, q): return p[0] * q[0] + p[1] * q[1] + p[2] * q[2]
def vcross(p, q): return [p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0]]


def load(kd, g):
    from kinds import KINDS
    r = KINDS[kd]; fam = '3' if '3' in r['place'] else FAMILY[g]
    A = [sp.Matrix(a) for a in r['place'][fam]['A']]; m = sp.Matrix(r['place'][fam]['m'])
    B = [m.cross(a) for a in A]
    G = [[[ks(x) for x in row] for row in M] for M in GROUPS[g]]
    gens = set()
    for a in A + B:
        for z in a: gens |= sqrt_atoms(z)
    gens |= {sp.sqrt(5)}
    gens = sorted(gens, key=lambda e: (sp.count_ops(e), str(e)))
    return r, A, B, m, G, gens


def labels(A, B, G, m):
    """Same labelling as scan.py (representatives of corners that coincide for all θ)."""
    Af = np.array([[float(z) for z in a] for a in A]); Bf = np.array([[float(z) for z in b] for b in B]) / float(m.norm())
    Gf = np.array([[[float(x) for x in row] for row in M] for M in G])
    GA = np.einsum('gij,kj->gki', Gf, Af).reshape(-1, 3); GB = np.einsum('gij,kj->gki', Gf, Bf).reshape(-1, 3)
    P = lambda t: math.cos(t) * GA + math.sin(t) * GB
    P1, P2 = P(0.3711), P(1.1234); rep = list(range(len(GA)))
    for i in range(len(GA)):
        for j in range(i):
            if rep[j] == j and np.abs(P1[i] - P1[j]).max() < 1e-9 and np.abs(P2[i] - P2[j]).max() < 1e-9: rep[i] = j; break
    keep = sorted(set(rep)); return keep, GA[keep], GB[keep]


def exact_points(F, A, B, G, keep, nA):
    """corner label l = g·nA + k  ->  (g·A_k, g·B_k) exact in F (B = m × A, unnormalised)."""
    Ae = [[F.el(z) for z in a] for a in A]; Be = [[F.el(z) for z in b] for b in B]
    Ge = {}
    out = []
    for l in keep:
        gi, k = divmod(l, nA)
        if gi not in Ge: Ge[gi] = [[F.el(x) for x in row] for row in G[gi]]
        M = Ge[gi]
        out.append(([vdot(M[i], Ae[k]) for i in range(3)], [vdot(M[i], Be[k]) for i in range(3)]))
    return out


def solve_event(F0, AB, th, Pf, m2):
    """Exact tan-parameter u = tanθ/|m| of an event near θ = th (float). Returns ('inf', None) at θ = 90°, (u in F0) or a polynomial
    over F0 (irreducible) with the float root."""
    if abs(math.cos(th)) < 1e-9: return 'inf', None, 'θ = 90°'
    uf = math.tan(th) / math.sqrt(m2)
    n = len(Pf)
    # 1) coincidences: linear
    for i in range(n):
        for j in range(i):
            if np.abs(Pf[i] - Pf[j]).max() < 1e-6:
                (ai, bi), (aj, bj) = AB[i], AB[j]
                da, db = vsub(ai, aj), vsub(bi, bj)
                for c in range(3):
                    if not F0.zero(db[c]):
                        u = -da[c] / db[c]
                        if all(F0.zero(da[k] + u * db[k]) for k in range(3)): return 'lin', u, f'corners {i}, {j} coincide'
    # 2) a new coplanar face: cubic in u
    faces, ext = merged_faces(Pf, 1e-7)
    D = F0.D
    for f in sorted(faces, key=len, reverse=True):
        if len(f) < 4: break
        for quad in itertools.combinations(f, 4):
            ps = [[sp.Poly([AB[q][1][c], AB[q][0][c]], t_, domain=D) for c in range(3)] for q in quad]
            d1, d2, d3 = (vsub(ps[k], ps[0]) for k in (1, 2, 3))
            det = vdot(d1, vcross(d2, d3))
            if det.is_zero: continue
            for fac, mult in det.factor_list()[1]:
                if fac.degree() == 1:
                    cs = [D.from_sympy(c) for c in fac.all_coeffs()]; u = -cs[1] / cs[0]
                    if abs(float(F0.ivl(u).mid) - uf) < 1e-6 * max(1, abs(uf)): return 'lin', u, f'face {quad} coplanar (linear factor)'
                else:
                    # numeric roots of the factor
                    cf = [complex(sp.N(c, 30)) for c in fac.all_coeffs()]
                    rts = np.roots(cf)
                    if any(abs(r.imag) < 1e-9 * max(1, abs(uf)) and abs(r.real - uf) < 1e-6 * max(1, abs(uf)) for r in rts):
                        return 'poly', fac, f'face {quad} coplanar (degree {fac.degree()} factor)'
            break
    return None, None, 'no exact cause found'


def extend(F0, fac, uf):
    """Tower F0(u), u the root of the irreducible factor fac near uf."""
    T = Tower(F0, fac, uf)
    desc = f'root u ≈ {T.uf:.15f} of {T.describe()} = 0 (irreducible over the base field)'
    return T, T.u, desc


def certify(F, P, Pf, faces):
    """P exact points (lists in F), Pf floats; faces (index tuples). Exact coplanarity, strict inside by intervals."""
    Piv = [[F.ivl(z) for z in p] for p in P]; extras = {}
    for fi, f in enumerate(faces):
        a = P[f[0]]; nrm = None
        for b, c in itertools.combinations(f[1:], 2):
            w = vcross(vsub(P[b], a), vsub(P[c], a))
            if not all(F.zero(z) for z in w): nrm = w; break
        if nrm is None: extras.setdefault(fi, None); continue      # a flat sliver of collinear corners from the float hull: no face
        for j in f:
            if not F.zero(vdot(nrm, vsub(P[j], a))): return False, ('not coplanar', f, j), extras
        ni = [F.ivl(z) for z in nrm]; ai = Piv[f[0]]; fs = set(f); sg = None
        for j in range(len(P)):
            if j in fs: continue
            v = sum(((Piv[j][k] - ai[k]) * ni[k] for k in range(3)), iv.mpf(0))
            if v.a > 0: s = 1
            elif v.b < 0: s = -1
            else:
                if F.zero(vdot(nrm, vsub(P[j], a))): extras.setdefault(fi, []).append(j); continue   # on the face plane: in the face
                return False, ('sign not certified', f, j), extras
            if sg is None: sg = s
            elif s != sg: return False, ('not supporting', f, j), extras
    return True, None, extras


# ------------------------------------------------------------------ symmetry, chirality ----------------------------------------
def symmetries(U, tol=1e-7):
    """All orthogonal maps (about the origin) taking the corner set U (float) onto itself: list of (matrix, det)."""
    n = len(U); nr = np.linalg.norm(U, axis=1)
    i0 = 0
    i1 = next(i for i in range(n) if np.linalg.norm(np.cross(U[i0], U[i])) > 1e-3)
    i2 = next(i for i in range(n) if abs(np.linalg.det(np.array([U[i0], U[i1], U[i]]))) > 1e-3)
    B = np.array([U[i0], U[i1], U[i2]]).T; Bi = np.linalg.inv(B)
    G = U @ U.T
    out = []
    from scipy.spatial import cKDTree
    tree = cKDTree(U)
    c0 = np.where(np.abs(nr - nr[i0]) < tol)[0]
    for a in c0:
        c1 = np.where((np.abs(nr - nr[i1]) < tol) & (np.abs(G[a] - G[i0, i1]) < tol))[0]
        for b in c1:
            c2 = np.where((np.abs(nr - nr[i2]) < tol) & (np.abs(G[a] - G[i0, i2]) < tol) & (np.abs(G[b] - G[i1, i2]) < tol))[0]
            for c in c2:
                M = np.array([U[a], U[b], U[c]]).T @ Bi
                if np.abs(M @ M.T - np.eye(3)).max() > 1e-6: continue
                d, idx = tree.query(U @ M.T)
                if d.max() < 1e-6 and len(set(idx.tolist())) == n: out.append((M, round(np.linalg.det(M)), idx, (a, b, c)))
    return out, (i0, i1, i2)


def verify_improper_exact(F, P, sym, base):
    """Exact check of one orientation-reversing symmetry: M maps the three base corners as found; M = W·V⁻¹ in F; M·P = P as a set."""
    for M, d, idx, (a, b, c) in sym:
        if d != -1: continue
        V = [P[base[0]], P[base[1]], P[base[2]]]; W = [P[a], P[b], P[c]]
        # solve M·V_k = W_k via adjugate: M = W · V^{-1}; V columns = V_k
        Vm = [[V[k][i] for k in range(3)] for i in range(3)]; Wm = [[W[k][i] for k in range(3)] for i in range(3)]
        det = vdot([Vm[0][0], Vm[1][0], Vm[2][0]], vcross([Vm[0][1], Vm[1][1], Vm[2][1]], [Vm[0][2], Vm[1][2], Vm[2][2]]))
        cols = [[Vm[i][j] for i in range(3)] for j in range(3)]
        # inverse rows = cross products of columns / det
        inv = [vcross(cols[1], cols[2]), vcross(cols[2], cols[0]), vcross(cols[0], cols[1])]
        Mx = [[sum((Wm[i][k] * inv[k][j] for k in range(3)), F.el(0)) / det for j in range(3)] for i in range(3)]
        keys = {tuple(F.key(z) for z in p) for p in P}
        if all(tuple(F.key(z) for z in [vdot(Mx[i], p) for i in range(3)]) in keys for p in P): return True
        return False
    return None


# ------------------------------------------------------------------ references -------------------------------------------------
def references():
    s2, ph = math.sqrt(2), (1 + 5 ** 0.5) / 2; tb = 1.839286755214161
    def perms(v, even_only=False, signs=True):
        out = set()
        ps = [(0, 1, 2), (1, 2, 0), (2, 0, 1)] if even_only else list(itertools.permutations(range(3)))
        for p in ps:
            for s in itertools.product((1, -1), repeat=3) if signs else [(1, 1, 1)]:
                out.add(tuple(round(s[i] * v[p[i]], 12) for i in range(3)))
        return out
    R = {}
    R['tetrahedron'] = {(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)}
    R['cube'] = perms((1, 1, 1)); R['octahedron'] = perms((1, 0, 0))
    R['icosahedron'] = perms((0, 1, ph), True); R['dodecahedron'] = perms((1, 1, 1)) | perms((0, 1 / ph, ph), True)
    R['truncated tetrahedron'] = {p for p in perms((3, 1, 1)) if (p[0] * p[1] * p[2]) > 0}
    R['cuboctahedron'] = perms((1, 1, 0)); R['truncated cube'] = perms((s2 - 1, 1, 1)); R['truncated octahedron'] = perms((0, 1, 2))
    R['rhombicuboctahedron'] = perms((1, 1, 1 + s2)); R['truncated cuboctahedron'] = perms((1, 1 + s2, 1 + 2 * s2))
    sc = set()
    for p in itertools.permutations(range(3)):
        par = sum(1 for i in range(3) for j in range(i + 1, 3) if p[i] > p[j]) % 2
        for s in itertools.product((1, -1), repeat=3):
            neg = s.count(-1) % 2
            if (par == 0 and neg == 1) or (par == 1 and neg == 0):
                v = (1, 1 / tb, tb); sc.add(tuple(round(s[i] * v[p[i]], 12) for i in range(3)))
    R['snub cube'] = sc
    R['icosidodecahedron'] = perms((0, 0, ph)) | perms((0.5, ph / 2, ph * ph / 2), True)
    R['truncated dodecahedron'] = perms((0, 1 / ph, 2 + ph), True) | perms((1 / ph, ph, 2 * ph), True) | perms((ph, 2, ph * ph), True)
    R['truncated icosahedron'] = perms((0, 1, 3 * ph), True) | perms((1, 2 + ph, 2 * ph), True) | perms((ph, 2, ph ** 3), True)
    R['rhombicosidodecahedron'] = perms((1, 1, ph ** 3), True) | perms((ph * ph, ph, 2 * ph), True) | perms((2 + ph, 0, ph * ph), True)
    R['truncated icosidodecahedron'] = (perms((1 / ph, 1 / ph, 3 + ph), True) | perms((2 / ph, ph, 1 + 2 * ph), True) | perms((1 / ph, ph * ph, -1 + 3 * ph), True)
                                        | perms((2 * ph - 1, 2, 2 + ph), True) | perms((ph, 3, 2 * ph), True))
    out = {}
    for nm, S in R.items():
        P = np.array(sorted(S), float); faces, ext = merged_faces(P, 1e-7)
        out[nm] = comb_graph(len(P), [polygon_order(P, f) for f in faces])
    exp = {'tetrahedron': 4, 'cube': 6, 'octahedron': 8, 'icosahedron': 20, 'dodecahedron': 12, 'truncated tetrahedron': 8, 'cuboctahedron': 14,
           'truncated cube': 14, 'truncated octahedron': 14, 'rhombicuboctahedron': 26, 'truncated cuboctahedron': 26, 'snub cube': 38,
           'icosidodecahedron': 32, 'truncated dodecahedron': 32, 'truncated icosahedron': 32, 'rhombicosidodecahedron': 62, 'truncated icosidodecahedron': 62}
    for nm, (g, fv) in out.items(): assert sum(fv.values()) == exp[nm], (nm, fv)
    return out


def comb_graph(nv, faces):
    """Oriented map: faces as cyclic corner lists (all counter-clockwise seen from outside)."""
    return (nv, [list(f) for f in faces]), Counter(len(f) for f in faces)


def _darts(faces):
    nxt, owner = {}, {}
    for fi, f in enumerate(faces):
        k = len(f)
        for i in range(k):
            d = (f[i], f[(i + 1) % k]); nxt[d] = (f[(i + 1) % k], f[(i + 2) % k]); owner[d] = fi
    return nxt


def map_isomorphic(fa, fb):
    """Combinatorial equivalence of two polyhedral maps (oriented face lists): try every dart of b (both orientations) as the image
    of one dart of a and propagate along 'next in face' and 'twin'; exact, no search beyond the first dart."""
    na = _darts(fa); d0 = next(iter(na))
    for rev in (False, True):
        fbb = [f[::-1] for f in fb] if rev else fb
        nb = _darts(fbb)
        if len(nb) != len(na): return False
        for e0 in nb:
            m = {d0: e0}; vm = {}; stack = [d0]; good = True
            while stack and good:
                d = stack.pop(); e = m[d]
                for f_a, f_b in ((na[d], nb[e]), ((d[1], d[0]), (e[1], e[0]))):
                    if f_b not in nb: good = False; break
                    if f_a in m:
                        if m[f_a] != f_b: good = False; break
                    else: m[f_a] = f_b; stack.append(f_a)
                for x, y in zip(d, e):
                    if vm.setdefault(x, y) != y: good = False
            if good and len(m) == len(na) and len(set(vm.values())) == len(vm): return True
    return False


def identify(nv, faces, refs):
    g, fv = comb_graph(nv, faces); hits = []
    for nm, ((hn, hf), hfv) in refs.items():
        if hfv != fv or hn != nv: continue
        if map_isomorphic(faces, hf): hits.append(nm)
    return hits


# ------------------------------------------------------------------ one configuration -----------------------------------------
def analyse(F, AB, u, m2, Pf, refs, sg=1, tolf=1e-7):
    """AB exact (A, B) per label in F; u exact (None = θ = ±90°). The corners are sg·(A + u·B) (sg = sign of cosθ; at ±90°, sg·B with
    sg = sign of sinθ): a common factor |cosθ| (resp. 1/|m|) is left out. Returns the record."""
    s_ = F.el(sg)
    if u is None: P = [[s_ * z for z in b] for a, b in AB]
    else: P = [[s_ * z for z in vadd(a, [u * z for z in b])] for a, b in AB]
    # floats from the exact corners (not from the scan angle), rescaled to the scan's size for the tolerances
    Pe = np.array([[float(F.ivl(z).mid) for z in p] for p in P]); Pf = Pe * (np.abs(Pf).max() / np.abs(Pe).max())
    # coincident corners: float clusters, each verified exactly; distinct ones certified apart by intervals
    n = len(P); cl = list(range(n))
    for i in range(n):
        for j in range(i):
            if cl[j] == j and np.abs(Pf[i] - Pf[j]).max() < 1e-6:
                assert all(F.zero(x - y) for x, y in zip(P[i], P[j])), ('float coincidence not exact', i, j)
                cl[i] = j; break
    U = sorted(set(cl)); PU = [P[i] for i in U]; PfU = Pf[U]
    for tolf in (1e-7, 1e-9, 1e-11, 1e-5, 1e-4):          # first float face merge that the exact certificate accepts
        faces, ext = merged_faces(PfU, tolf)
        ok, why, extras = certify(F, PU, PfU, faces)
        if ok: break
    if not ok: return {'certified': False, 'why': str(why), 'points': len(U)}
    # each face = convex polygon of all points exactly on its plane; points exactly on a side (collinear) are not corners
    clean = []
    for fi, f in enumerate(faces):
        if fi in extras and extras[fi] is None: continue
        S = sorted(set(f) | set(extras.get(fi, [])))
        # extreme points of the face: 2D float hull, then exact checks (collinear points dropped below; every dropped point verified
        # inside or on the polygon by exact signs)
        X = PfU[S]; c = X.mean(0); nf = np.cross(X[1] - X[0], X[2] - X[0])
        for a_, b_ in itertools.combinations(range(len(S)), 2):
            w = np.cross(X[a_] - c, X[b_] - c)
            if np.linalg.norm(w) > np.linalg.norm(nf): nf = w
        nf /= np.linalg.norm(nf); nf = nf if nf @ c > 0 else -nf
        e1 = X[int(np.argmax(np.linalg.norm(X - c, axis=1)))] - c; e1 /= np.linalg.norm(e1); e2 = np.cross(nf, e1)
        from scipy.spatial import ConvexHull as CH2
        h2 = CH2(np.c_[(X - c) @ e1, (X - c) @ e2])
        f = [S[i] for i in h2.vertices]                     # counter-clockwise seen from outside
        changed = True
        while changed and len(f) > 3:
            changed = False
            for i in range(len(f)):
                a, b, c = PU[f[i - 1]], PU[f[i]], PU[f[(i + 1) % len(f)]]
                if all(F.zero(z) for z in vcross(vsub(a, b), vsub(c, b))): f = f[:i] + f[i + 1:]; changed = True; break
        a0 = PU[f[0]]; nrm = vcross(vsub(PU[f[1]], a0), vsub(PU[f[2]], a0))
        if F.ivl(vdot(nrm, a0)).b < 0: f = f[::-1]; a0 = PU[f[0]]; nrm = vcross(vsub(PU[f[1]], a0), vsub(PU[f[2]], a0))
        for p in S:                                          # every other point of the face plane lies in the polygon (exact signs)
            if p in f: continue
            for i in range(len(f)):
                a, b = PU[f[i]], PU[f[(i + 1) % len(f)]]
                v = vdot(vcross(vsub(b, a), vsub(PU[p], a)), nrm)
                if not F.zero(v) and F.ivl(v).b < 0: return {'certified': False, 'why': 'face point outside its polygon', 'points': len(U)}
        if frozenset(f) not in {frozenset(c) for c in clean}: clean.append(f)   # a plane split by the float merge counts once
    faces = clean
    ext = sorted({v for f in faces for v in f})
    nonext = len(U) - len(ext)
    # edges and their exact squared lengths (scaled to the true size)
    if u is None: sc = F.el(1) / F.el(m2)
    else: sc = F.el(1) / (F.el(1) + F.el(m2) * u * u)
    E = defaultdict(list)
    for fi, f in enumerate(faces):
        for i in range(len(f)): E[tuple(sorted((f[i], f[(i + 1) % len(f)])))].append(fi)
    if not all(len(v) == 2 for v in E.values()):
        return {'certified': False, 'why': f'edge not in two faces {[(k, v) for k, v in E.items() if len(v) != 2][:3]} faces {[list(f) for f in faces]} tol {tolf}', 'points': len(U)}
    Lcls = {}; Ecls = []
    for (a, b), fs in E.items():
        d = vsub(PU[a], PU[b]); L2 = vdot(d, d) * sc; k = F.key(L2)
        if k not in Lcls: Lcls[k] = (L2, 0)
        Lcls[k] = (Lcls[k][0], Lcls[k][1] + 1); Ecls.append(k)
    lens = sorted(((float(F.ivl(v).mid), c, v) for v, c in Lcls.values()), key=lambda x: x[0])
    # face normals (exact) for dihedral classes
    N = []
    for f in faces:
        a = PU[f[0]]; N.append(vcross(vsub(PU[f[1]], a), vsub(PU[f[2]], a)))
    dih = Counter()
    for ((a, b), (f1, f2)), lk in zip(E.items(), Ecls):
        n1, n2 = N[f1], N[f2]; c2 = vdot(n1, n2) ** 2 / (vdot(n1, n1) * vdot(n2, n2))
        sg = 1 if float(F.ivl(vdot(n1, n2)).mid) > 0 else -1
        cosv = sg * math.sqrt(float(F.ivl(c2).mid))
        ang = round(180 - math.degrees(math.acos(max(-1, min(1, cosv)))), 6)    # interior dihedral angle
        dih[(tuple(sorted((len(faces[f1]), len(faces[f2])))), round(float(F.ivl(Lcls[lk][0]).mid), 9), ang)] += 1
    # regular faces?
    reg = len(Lcls) == 1
    if reg:
        for f in faces:
            k = len(f); dots = {F.key(vdot(vsub(PU[f[i - 1]], PU[f[i]]), vsub(PU[f[(i + 1) % k]], PU[f[i]]))) for i in range(k)}
            if len(dots) != 1: reg = False; break
    # symmetry
    Ue = PfU[ext]; extE = [PU[i] for i in ext]
    sym, base = symmetries(Ue)
    nprop = sum(1 for s in sym if s[1] == 1); nimp = len(sym) - nprop
    achiral_exact = verify_improper_exact(F, extE, sym, base) if nimp else None
    chir = 'achiral' if nimp and achiral_exact else ('chiral' if not nimp else 'achiral (float only!)')
    inv = any(np.abs(s[0] + np.eye(3)).max() < 1e-9 for s in sym)
    gname = {(12, 12): 'T', (24, 12): 'Th' if inv else 'Td', (24, 24): 'O', (48, 24): 'Oh', (60, 60): 'I', (120, 60): 'Ih'}.get((len(sym), nprop), f'order {len(sym)}')
    # vertex and face orbits under the full symmetry group
    pos = {v: i for i, v in enumerate(ext)}
    orb_v = len({min(int(s[2][i]) for s in sym) for i in range(len(ext))})
    fsets = [frozenset(pos[v] for v in f) for f in faces]; fidx = {fs: i for i, fs in enumerate(fsets)}
    forb = set()
    for i, fs in enumerate(fsets):
        forb.add(min(fidx[frozenset(int(s[2][v]) for v in fs)] for s in sym))
    # vertex configurations
    vf = defaultdict(list)
    for f in faces:
        for v in f: vf[v].append(len(f))
    vconf = Counter(tuple(sorted(x)) for x in vf.values())
    ident = identify(len(ext), [tuple(pos[v] for v in f) for f in faces], refs)
    return {'certified': ok, 'why': why, 'points': len(U), 'corners': len(ext), 'not_corners': nonext,
            'faces': dict(sorted(Counter(len(f) for f in faces).items())), 'edges': len(E),
            'edge_lengths': [{'len2': repr_num(F, v), 'value': round(math.sqrt(x), 10), 'count': c} for x, c, v in lens],
            'dihedral_types': [{'faces': list(k[0]), 'len2': k[1], 'angle_deg': k[2], 'count': c} for k, c in sorted(dih.items())],
            'sym_order': len(sym), 'rotations': nprop, 'sym_group': gname, 'chirality': chir, 'vertex_orbits': orb_v, 'face_orbits': len(forb),
            'isogonal': orb_v == 1, 'isohedral': len(forb) == 1, 'regular_faced': reg,
            'vertex_configs': {'.'.join(map(str, k)): c for k, c in sorted(vconf.items())}, 'identified': ident,
            '_P': PfU[ext].tolist(), '_F': [[pos[v] for v in f] for f in faces]}


def repr_num(F, v):
    """closed form when the base field is small and sympy finds a short one; it is converted back and checked equal exactly."""
    if isinstance(F, Tower) or F.D is None: return f'≈ {float(F.ivl(v).mid):.12f} (exact in the field)'
    if F.deg <= 8:
        try:
            e = sp.radsimp(sp.simplify(F.sym(v)))
            if len(str(e)) < 90 and F.key(F.el(e)) == F.key(v): return str(e)
        except Exception: pass
    return f'≈ {float(F.ivl(v).mid):.12f} (exact in the field)'


def run(kd, g, generic=False):
    sc = json.load(open(os.path.join(LOG, f'scan_k{kd}_{g}.json')))
    r, A, B, m, G, gens = load(kd, g); m2 = int(m.dot(m))
    keep, GA, GB = labels(A, B, G, m); assert len(keep) == sc['labels']
    F0 = Field(gens); AB0 = exact_points(F0, A, B, G, keep, len(A))
    refs = references(); out = []
    items = [('interval', 0.5 * (math.radians(iv_['from_deg']) + math.radians(iv_['to_deg']))) for iv_ in sc['intervals']] if generic else \
            [('event', e['theta']) for e in sc['events']]
    seen = {}
    lim = int(os.environ.get('PILOT', '0')) or len(items)
    for ii, (kind_, th) in enumerate(items[:lim]):
        print(f'PROGRESS {ii}/{len(items)} kind {kd} {g}', flush=True)
        t0 = time.time()
        Pf = math.cos(th) * GA + math.sin(th) * GB
        if kind_ == 'interval':
            # a rational point inside the interval: u = tanθ/|m| rounded to a nearby simple rational
            uf = math.tan(th) / math.sqrt(m2); u = F0.el(sp.Rational(round(uf * 1000), 1000)) if abs(math.cos(th)) > 1e-6 else F0.el(1000)
            th = math.atan(float(sp.Rational(round(uf * 1000), 1000)) * math.sqrt(m2)); Pf = math.cos(th) * GA + math.sin(th) * GB
            how, F, AB, cause, uexp = 'lin', F0, AB0, 'generic sample', sp.Rational(round(uf * 1000), 1000)
        else:
            how, u, cause = solve_event(F0, AB0, th, Pf, m2)
            if how is None:
                out.append({'theta_deg': math.degrees(th), 'cause': cause, 'certified': False}); print('  ?', math.degrees(th), cause); continue
            if how == 'inf': F, AB, u, uexp = F0, AB0, None, 'inf'
            elif how == 'lin':
                F, AB = F0, AB0; uexp = sp.radsimp(sp.simplify(F0.sym(u)))
                assert F0.key(F0.el(uexp)) == F0.key(u)
            else:
                uf = math.tan(th) / math.sqrt(m2)
                F, u, uexp = extend(F0, u, uf); AB = [([F.lift(z) for z in a], [F.lift(z) for z in b]) for a, b in AB0]
        sg = (1 if math.sin(th) > 0 else -1) if abs(math.cos(th)) < 1e-9 else (1 if math.cos(th) > 0 else -1)
        rec = analyse(F, AB, u, m2, Pf, refs, sg)
        tan_exact = 'inf' if uexp == 'inf' else (f'√{m2} × u, {uexp}' if isinstance(uexp, str) else sp.radsimp(sp.simplify(uexp * sp.sqrt(m2))))
        rec.update({'theta_deg': math.degrees(th) % sc['period_deg'], 'tan_theta': str(tan_exact), 'cause': cause, 'field_degree': getattr(F, 'deg', 1),
                    'kind': kd, 'group': g, 'type': kind_})
        out.append(rec)
        if not rec['certified']:
            print(f"  {kind_} θ = {rec['theta_deg']:.9f}° NOT CERTIFIED: {rec['why']}", flush=True); continue
        print(f"  {kind_} θ = {rec['theta_deg']:.9f}° tanθ = {rec['tan_theta']} | certified {rec['certified']} {rec['why'] or ''} | corners {rec['corners']} faces {rec['faces']}"
              f" | edges {[e['len2'] for e in rec['edge_lengths']]} | sym {rec['sym_group']} ({rec['chirality']}) | isog {rec['isogonal']} isoh {rec['isohedral']} reg {rec['regular_faced']}"
              f" | {rec['identified']} | {rec['vertex_configs']} | {time.time() - t0:.1f}s", flush=True)
    return out


if __name__ == '__main__':
    kd, g = int(sys.argv[1]), sys.argv[2]; generic = '--generic' in sys.argv
    print(f'kind {kd} group {g} {"generic samples" if generic else "events"}', flush=True)
    out = run(kd, g, generic)
    json.dump(out, open(os.path.join(LOG, f'exact_k{kd}_{g}{"_generic" if generic else ""}.json'), 'w'), indent=1, default=str)
    allok = all(r.get('certified') for r in out)
    print('all certified:', allok)
    print('FINAL ok' if controls() and allok else 'FINAL FAIL')
