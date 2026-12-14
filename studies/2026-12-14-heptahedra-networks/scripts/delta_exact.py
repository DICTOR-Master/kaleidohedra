"""Exact seam test for the three Johnson deltahedra (14 Dec 2026; with Claude (Anthropic)); Table 2 of paper 1.
Triaugmented triangular prism and gyroelongated square bipyramid: exact coordinates in radicals (edge 1, centre = symmetry centre);
each wall's coefficients (i, j, k) in Z' = iX + jY + kZ exactly (sympy), and a coefficient is a whole number iff its minimal
polynomial is x - n. Snub disphenoid: corners (+-t, r, 0), (0, -r, +-t), (+-1, -s, 0), (0, s, +-1) (symmetry centre 0); the edge
equations (all 18 edges equal) with each coefficient c written as c*den - num = 0; a lex Groebner basis eliminates r, s, t and
leaves a polynomial in c that every solution's c must satisfy; if it has no whole-number root, c is not whole for the real snub
disphenoid. The polynomial may carry factors from other solutions: the factor the real solid's c satisfies is picked by
evaluating every factor at the numerical c (it is ~0 there, the others are not); if that factor is irreducible of degree >= 2, c is
irrational, so not whole. Combinatorics (which corners make faces) from the numerical hull (delta.py).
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
for name, P in (('triaugmented triangular prism', TA), ('gyroelongated square bipyramid', GS)):
    V = [sp.Matrix(p) for p in P]; Pn = [[float(c) for c in p] for p in P]
    L = {round(float(sum(((V[i] - V[j]).T * (V[i] - V[j])))), 9) for i, j in itertools.combinations(range(len(V)), 2)}
    W = walls(Pn); seams = 0
    for A, B, C, D in W:
        c = sp.Matrix.hstack(V[A], V[B], V[C]).LUsolve(V[D])
        notwhole = [k for k in range(3) if not whole_roots(sp.minimal_polynomial(sp.nsimplify(sp.radsimp(c[k])), x))]
        seams += bool(notwhole)
    good = seams == len(W); ok &= good
    print(f"{name}: walls {len(W)}, seams (exact) {seams}", 'ok' if good else 'FAIL')
# snub disphenoid, by elimination
r, s, t = sp.symbols('r s t')
SV = [sp.Matrix(p) for p in [(t, r, 0), (-t, r, 0), (0, -r, t), (0, -r, -t), (1, -s, 0), (-1, -s, 0), (0, s, 1), (0, s, -1)]]
Pn = snub(); Pn = np.array(Pn)          # numeric solution, same corner order as SV
num = np.array([[float(sp.N(c.subs({r: 0, s: 0, t: 0}))) for c in v] for v in SV])
W = walls(Pn)
E = sorted({tuple(sorted(e)) for f in ConvexHull(Pn).simplices for e in itertools.combinations(f, 2)})
d2 = lambda i, j: sp.expand(((SV[i] - SV[j]).T * (SV[i] - SV[j]))[0])
eqs = list({sp.expand(d2(*e) - d2(*E[0])) for e in E[1:]}) 
eqs = [q for q in eqs if q != 0]
seams = 0
for A, B, C, D in W:
    M = sp.Matrix.hstack(SV[A], SV[B], SV[C]); den = sp.factor(M.det()); adj = M.adjugate() * SV[D]
    found = False
    cn = np.linalg.solve(np.array([Pn[A], Pn[B], Pn[C]]).T, Pn[D])        # the real solid's coefficients, numerically
    for k in range(3):
        G = sp.groebner(eqs + [sp.expand(x * den - adj[k])], r, s, t, x, order='lex')
        elim = [g for g in G.exprs if g.free_symbols <= {x}]
        if not elim: continue
        facs = [f for f, _ in sp.factor_list(elim[0])[1]]
        vals = [abs(float(sp.N(f.subs(x, cn[k]), 30))) for f in facs]
        best = int(np.argmin(vals)); others = min([v for q, v in enumerate(vals) if q != best], default=1.0)
        f = sp.Poly(facs[best], x)
        # the real solid's c is a root of exactly this irreducible factor (value ~0 there, the others clearly not);
        # an irreducible factor of degree >= 2 has no rational root, so c is not whole
        if vals[best] < 1e-8 and others > 1e-3 and f.degree() >= 2 and f.is_irreducible:
            found = True; print('   wall', (A, B, C, D), 'coefficient', k, 'root of irreducible degree', f.degree(), f.as_expr()); break
    seams += found
good = seams == len(W); ok &= good
print(f"snub disphenoid: walls {len(W)}, seams (exact, by elimination) {seams}", 'ok' if good else 'FAIL')
print('FINAL ok' if ok else 'FAIL')
