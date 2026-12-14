"""Exact seam test for the three Johnson deltahedra (14 Dec 2026; with Claude (Anthropic)); Table 2 of paper 1.
Triaugmented triangular prism and gyroelongated square bipyramid: exact coordinates in radicals (edge 1, centre = symmetry centre);
each wall's coefficients (i, j, k) in Z' = iX + jY + kZ exactly (sympy), and a coefficient is a whole number iff its minimal
polynomial is x - n. Snub disphenoid: exact algebraic coordinates from the equal-edge system, the solid certified exactly (see the
section below); no floating-point value decides anything (floats only propose the combinatorics, which are then certified). Combinatorics (which corners make faces) from the numerical hull (delta.py).
A wall is a seam if some coefficient is not whole. FINAL ok iff every wall of the three solids is a seam."""
import itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull
exec(open('delta.py').read().split("I=[(0,a,b*phi)")[0])    # numeric constructions: tatp(), gsb(), snub()
x = sp.symbols('x')
def walls(Pnum):
    F = [tuple(f) for f in ConvexHull(np.array(Pnum, float)).simplices]; out = []
    for f, g in itertools.combinations(F, 2):
        e = set(f) & set(g)
        if len(e) == 2:
            a, b = sorted(e); out.append((a, b, (set(f) - e).pop(), (set(g) - e).pop()))
    return out
def whole_roots(poly):
    P = sp.Poly(poly, x); return [r for r in sp.roots(P, filter='Q') if sp.Rational(r).q == 1]
ok = True
s2, s3 = sp.sqrt(2), sp.sqrt(3)
# triaugmented triangular prism, exact
a = 1 / s3; d = 1 / (2 * s3) + 1 / s2
TA = [(a * sp.cos(2 * sp.pi * k / 3), a * sp.sin(2 * sp.pi * k / 3), z) for k in range(3) for z in (sp.Rational(1, 2), -sp.Rational(1, 2))]
TA += [(d * sp.cos(2 * sp.pi * k / 3 + sp.pi / 3), d * sp.sin(2 * sp.pi * k / 3 + sp.pi / 3), 0) for k in range(3)]
# gyroelongated square bipyramid, exact
R = 1 / s2; h = 2 ** sp.Rational(-1, 4)
GS = [(R * sp.cos(k * sp.pi / 2), R * sp.sin(k * sp.pi / 2), h / 2) for k in range(4)]
GS += [(R * sp.cos(k * sp.pi / 2 + sp.pi / 4), R * sp.sin(k * sp.pi / 2 + sp.pi / 4), -h / 2) for k in range(4)]
GS += [(0, 0, h / 2 + R), (0, 0, -h / 2 - R)]
# the tetrahedron, the bipyramids (regular, edge 1) and the icosahedron, exact
TE = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
def bipyr(n):
    Rn = 1 / (2 * sp.sin(sp.pi / n)); hn = sp.sqrt(1 - Rn ** 2)
    return [(Rn * sp.cos(2 * sp.pi * k / n), Rn * sp.sin(2 * sp.pi * k / n), 0) for k in range(n)] + [(0, 0, hn), (0, 0, -hn)]
ph = (1 + sp.sqrt(5)) / 2
IC = [p_ for s1 in (1, -1) for s2 in (1, -1) for p_ in ((0, s1, s2 * ph), (s1, s2 * ph, 0), (s2 * ph, 0, s1))]
EXPECT = {'tetrahedron': (6, 0), 'triangular bipyramid': (9, 0), 'octahedron': (12, 0), 'pentagonal bipyramid': (15, 10),
          'icosahedron': (30, 30), 'triaugmented triangular prism': (21, 21), 'gyroelongated square bipyramid': (24, 24)}
for name, P in (('tetrahedron', TE), ('triangular bipyramid', bipyr(3)), ('octahedron', bipyr(4)), ('pentagonal bipyramid', bipyr(5)),
                ('icosahedron', IC), ('triaugmented triangular prism', TA), ('gyroelongated square bipyramid', GS)):
    V = [sp.Matrix(p) for p in P]; Pn = [[float(c) for c in p] for p in P]
    L = {round(float(sum(((V[i] - V[j]).T * (V[i] - V[j])))), 9) for i, j in itertools.combinations(range(len(V)), 2)}
    W = walls(Pn); seams = 0
    # faces certified exactly: for each hull triangle every other corner strictly on one side (zero excluded by minimal
    # polynomial, sign of the nonzero radical by evaluation to 50 digits)
    def sgnR(z):
        z = sp.nsimplify(sp.radsimp(z))
        if sp.minimal_polynomial(z, x) == x: return 0
        return 1 if sp.N(z, 50) > 0 else -1
    Fh = [tuple(int(v) for v in f) for f in ConvexHull(np.array(Pn, float)).simplices]
    cert = all(len({sgnR(sp.Matrix.hstack(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]], V[k] - V[f[0]]).det()) for k in range(len(V)) if k not in f} - {99}) == 1
               and 0 not in {sgnR(sp.Matrix.hstack(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]], V[k] - V[f[0]]).det()) for k in range(len(V)) if k not in f} for f in Fh)
    print(f'{name}: hull faces certified exactly: {cert}')
    for A, B, C, D in W:
        c = sp.Matrix.hstack(V[A], V[B], V[C]).LUsolve(V[D])
        notwhole = [k for k in range(3) if not whole_roots(sp.minimal_polynomial(sp.nsimplify(sp.radsimp(c[k])), x))]
        seams += bool(notwhole)
    good = (len(W), seams) == EXPECT[name] and cert; ok &= good
    print(f"{name}: walls {len(W)}, seams (exact) {seams}", 'ok' if good else 'FAIL')
# snub disphenoid, exactly, in a number field. Corners (+-t, r, 0), (0, -r, +-t), (+-1, -s, 0), (0, s, +-1); its 18 edges have squared
# lengths 4t^2, 4s^2 + 2, (r+s)^2 + (t-1)^2, (r-s)^2 + t^2 + 1. Equal edges, lex Groebner basis (printed): q(t) = 8t^3 - 4t^2 - 3t + 1
# (the factor t + 1 gives t < 0, no solid), 2s^2 = 2t^2 - 1, r = s(8t^3 + 4t^2 - 3t). Exact arithmetic in K = Q(t)(s): elements
# a + b s, a, b polynomials in t reduced mod q (q irreducible: checked), s^2 = t^2 - 1/2; [K : Q] = 6 (the resultant giving s's
# polynomial is irreducible of degree 6: checked), so 1, t, t^2, s, ts, t^2 s are independent and a + b s is a whole number iff
# b = 0 and a is a whole constant. Signs: an element of Q(t) is zero iff its remainder is zero, otherwise its sign at the chosen
# real root of q is decided by interval arithmetic on a rational isolating interval, refined until the sign is certain; the sign
# of a + b sqrt(D) from the signs of a, b and a^2 - b^2 D. The solid: every real root of q with D > 0, and s > 0 (s < 0 is its
# mirror image through the plane y = 0 after r -> -r, s -> -s); kept if exactly the 12 triangles of the numerical hull are certified
# as its faces (every other corner strictly on one side of each) and every edge lies in two of them.
from fractions import Fraction as Fq
T_, S_, R_ = sp.symbols('t s r')
GB = sp.groebner([sp.expand(q - 4 * T_ ** 2) for q in (4 * S_ ** 2 + 2, (R_ + S_) ** 2 + (T_ - 1) ** 2, (R_ - S_) ** 2 + T_ ** 2 + 1)], R_, S_, T_, order='lex')
print('snub disphenoid, Groebner basis:', [str(sp.factor(g)) for g in GB.exprs])
qP = sp.Poly(8 * T_ ** 3 - 4 * T_ ** 2 - 3 * T_ + 1, T_, domain='QQ'); assert qP.is_irreducible
assert sp.expand(GB.exprs[-1] - (T_ + 1) * qP.as_expr()) == 0
assert sp.expand(GB.exprs[1] - (2 * S_ ** 2 - 2 * T_ ** 2 + 1)) == 0 and sp.expand(GB.exprs[0] - (R_ - S_ * (8 * T_ ** 3 + 4 * T_ ** 2 - 3 * T_))) == 0
res = sp.Poly(sp.resultant(qP.as_expr(), S_ ** 2 - T_ ** 2 + sp.Rational(1, 2), T_), S_); assert res.degree() == 6 and res.is_irreducible
P0 = lambda e: sp.Poly(e, T_, domain='QQ').rem(qP)
DD = P0(T_ ** 2 - sp.Rational(1, 2))
class K:
    def __init__(s, a, b=0): s.a, s.b = P0(a if not isinstance(a, sp.Poly) else a.as_expr()), P0(b if not isinstance(b, sp.Poly) else b.as_expr())
    def __add__(s, o): return K((s.a + o.a).as_expr(), (s.b + o.b).as_expr())
    def __sub__(s, o): return K((s.a - o.a).as_expr(), (s.b - o.b).as_expr())
    def __mul__(s, o): return K((s.a * o.a + s.b * o.b * DD).as_expr(), (s.a * o.b + s.b * o.a).as_expr())
    def inv(s):
        n = (s.a * s.a - s.b * s.b * DD).rem(qP); ni = sp.invert(n.as_expr(), qP.as_expr(), T_)
        return K((s.a.as_expr() * ni), (-s.b.as_expr() * ni))
def ieval(f, lo, hi):
    c = [Fq(int(x.p), int(x.q)) for x in f.all_coeffs()]; L = H = Fq(0)
    for a in c:
        prods = [L * lo, L * hi, H * lo, H * hi]; L, H = min(prods) + a, max(prods) + a
    return L, H
def sgnF(f, root):
    f = f.rem(qP)
    if f.is_zero: return 0
    lo, hi = root
    while True:
        L, H = ieval(f, Fq(lo.p, lo.q) if hasattr(lo, 'p') else Fq(lo), Fq(hi.p, hi.q) if hasattr(hi, 'p') else Fq(hi))
        if L > 0: return 1
        if H < 0: return -1
        lo, hi = qP.refine_root(lo, hi, eps=(hi - lo) / 1000)
def sgnK(z, root):
    a, b = sgnF(z.a, root), sgnF(z.b, root)
    if b == 0: return a
    if a == 0: return b
    if a == b: return a
    d = sgnF(z.a * z.a - z.b * z.b * DD, root)
    return a if d > 0 else b
one, tK, sK = K(1), K(T_), K(0, 1); zero = K(0); rK = K(0, 8 * T_ ** 3 + 4 * T_ ** 2 - 3 * T_)
neg = lambda z: zero - z
SVK = [(tK, rK, zero), (neg(tK), rK, zero), (zero, neg(rK), tK), (zero, neg(rK), neg(tK)), (one, neg(sK), zero), (neg(one), neg(sK), zero), (zero, sK, one), (zero, sK, neg(one))]
vsub = lambda u, w: tuple(a - b for a, b in zip(u, w))
def detK(u, v, w):
    return u[0] * (v[1] * w[2] - v[2] * w[1]) - u[1] * (v[0] * w[2] - v[2] * w[0]) + u[2] * (v[0] * w[1] - v[1] * w[0])
Pn = np.array(snub(), float); H = ConvexHull(Pn)
FACES = [tuple(sorted(int(v) for v in f)) for f in H.simplices]
ed = {}
for f in FACES:
    for e in itertools.combinations(f, 2): ed[e] = ed.get(e, 0) + 1
closed = len(FACES) == 12 and all(v == 2 for v in ed.values()) and len(ed) == 18
roots = []
for (lo, hi), _ in qP.intervals():
    root = (lo, hi)
    if sgnF(DD, root) <= 0 or sgnF(P0(T_), root) <= 0: continue
    okf = all(len({sgnK(detK(vsub(SVK[f[1]], SVK[f[0]]), vsub(SVK[f[2]], SVK[f[0]]), vsub(SVK[k], SVK[f[0]])), root) for k in range(8) if k not in f}) == 1
              and 0 not in {sgnK(detK(vsub(SVK[f[1]], SVK[f[0]]), vsub(SVK[f[2]], SVK[f[0]]), vsub(SVK[k], SVK[f[0]])), root) for k in range(8) if k not in f} for f in FACES)
    if okf and closed: roots.append(root)
print('snub disphenoid: real roots of q certified as the solid (12 faces, convex):', len(roots), [tuple(float(x) for x in r_) for r_ in roots])
W = walls(Pn); seams = 0
if len(roots) == 1:
    for A, B, C, D in W:
        M = [SVK[A], SVK[B], SVK[C]]; dM = detK(*M); di = dM.inv()
        cs = [detK(*[SVK[D] if m == k else M[m] for m in range(3)]) * di for k in range(3)]
        whole = lambda z: z.b.is_zero and z.a.degree() <= 0 and sp.Rational(z.a.as_expr()).q == 1
        seams += any(not whole(c) for c in cs)
good = len(roots) == 1 and seams == len(W); ok &= good
print(f"snub disphenoid: walls {len(W)}, seams (exact, in Q(t, s)) {seams}", 'ok' if good else 'FAIL')
print('FINAL ok' if ok else 'FAIL')
