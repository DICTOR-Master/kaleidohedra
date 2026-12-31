"""Exact checks of the octahedron kit's law (sympy, no floats in any verdict)."""
import itertools
from sympy import (Matrix, Rational as R, symbols, simplify, sqrt, acos, pi, nsimplify, eye, ones, factor,
                   solve, Abs, cancel, together, S)

def proj(a, e):
    return a - e * (a.dot(e) / e.dot(e))

def dihedrals(u, v, w):
    """interior dihedral cosines of the octahedron with corners +-u, +-v, +-w (centre 0); one per opposite-edge pair"""
    out = {}
    names = {'u': u, 'v': v, 'w': w}
    for (a, A), (b, B) in itertools.combinations(names.items(), 2):
        c = [n for n in names if n not in (a, b)][0]; C = names[c]
        for sb in (1, -1):
            P, Q = A, sb * B
            e = Q - P
            r1 = proj(C - P, e); r2 = proj(-C - P, e)
            cs = simplify(r1.dot(r2) / sqrt(r1.dot(r1) * r2.dot(r2)))
            out[(a, ('+' if sb > 0 else '-') + b)] = cs
    return out

def law_test(u, v, w):
    """for each choice of axis: edges v+w, v-w, 2u; equal lengths and equal |cos| with the product sign rule"""
    res = []
    for ax, (U, V, W) in {'u': (u, v, w), 'v': (v, w, u), 'w': (w, u, v)}.items():
        E = [V + W, V - W, 2 * U]
        G = Matrix(3, 3, lambda i, j: E[i].dot(E[j]))
        eqlen = simplify(G[0, 0] - G[1, 1]) == 0 and simplify(G[0, 0] - G[2, 2]) == 0
        offs = [G[0, 1], G[0, 2], G[1, 2]]
        eqabs = all(simplify(Abs(offs[0]) - Abs(o)) == 0 for o in offs)
        cosang = simplify(Abs(offs[0]) / G[0, 0]) if eqlen and eqabs else None
        sign = simplify(offs[0] * offs[1] * offs[2])
        res.append((ax, eqlen, eqabs, cosang, sign))
    return res

print('=== 1. the stretched bipyramid (Goldberg 8-V) and the rhombohedron angle')
lam = symbols('lam', positive=True)
Sl = eye(3) + (lam - 1) / 3 * ones(3, 3)          # stretch by lam along (1,1,1): pcMap / stretch111 of Part IV
Gs = simplify(Sl.T * Sl)
print('S^T S =', Gs)
c = simplify(Gs[0, 1] / Gs[0, 0]); print('cos(rhombohedron angle) =', factor(c))
print('limits lam->0+, lam->oo:', c.subs(lam, 0), simplify(c.limit(lam, S.Infinity)))
print('d cos / d lam =', factor(simplify(c.diff(lam))), '(positive for lam > 0: strictly increasing, so a bijection (0,oo) -> (-1/2, 1), angle (0,120) deg)')
for deg, cv in ((60, R(1, 2)), (90, 0), (120, R(-1, 2))):
    print('  angle', deg, 'cos', cv, 'lam =', solve(c - cv, lam))
# corners of the bipyramid: square (+-1,+-1,0), apexes (0,0,+-1): half-diagonals
u0, v0, w0 = Matrix([0, 0, 1]), Matrix([1, 1, 0]), Matrix([1, -1, 0])
print('bipyramid half-diagonals pass the law:', law_test(u0, v0, w0)[0])
u1, v1, w1 = Sl * u0, Sl * v0, Sl * w0
print('8-V(lam) law test, axis u:', law_test(u1, v1, w1)[0])
print('8-V(lam) dihedral cosines:')
for k, val in dihedrals(u1, v1, w1).items(): print('  ', k, factor(val))

print('=== 2. converse identity: any (u,v,w) with the edge condition is L(bipyramid), L = [v+w, v-w, 2u]/2')
a = symbols('a0:3'); b = symbols('b0:3'); d = symbols('d0:3')
U, V, W = Matrix(a), Matrix(b), Matrix(d)
L = Matrix.hstack(V + W, V - W, 2 * U) / 2
print('L(0,0,1)=u:', simplify(L * u0 - U) == Matrix([0, 0, 0]), ' L(1,1,0)=v:', simplify(L * v0 - V) == Matrix([0, 0, 0]),
      ' L(1,-1,0)=w:', simplify(L * w0 - W) == Matrix([0, 0, 0]))
# sign changes of edges = L * diag(+-1): diag(+-1) maps the bipyramid's corner set onto itself
bip = [Matrix(p) for p in ((1, 1, 0), (1, -1, 0), (-1, -1, 0), (-1, 1, 0), (0, 0, 1), (0, 0, -1))]
ok = all(set(tuple(Matrix.diag(*s) * p) for p in bip) == set(tuple(p) for p in bip) for s in itertools.product((1, -1), repeat=3))
print('every diag(+-1,+-1,+-1) maps the bipyramid onto itself:', ok)
# rhombohedral Gram (equal diag g, equal off-diag g*cs) => L^T L = s^2 S(lam)^T S(lam) for the lam with c(lam)=cs
print('Gram of L*2e_i equal-diag, equal off-diag (after signs) <=> L^T L = s^2 * Gs(lam): polar decomposition L = Q s S(lam), Q orthogonal (mirror allowed)')

print('=== 3. the kit examples')
def halfdiags(P):
    P = [Matrix(p) for p in P]; cen = sum(P, Matrix([0, 0, 0])) / 6
    # pair opposite corners: q is opposite p iff p + q = 2 cen
    pairs = []; used = set()
    for i in range(6):
        if i in used: continue
        j = [j for j in range(6) if j != i and P[i] + P[j] == 2 * cen]
        assert len(j) == 1, 'not centrally symmetric'
        used |= {i, j[0]}; pairs.append(P[i] - cen)
    return pairs
EX = {'yangma60': [(0, 0, 0), (0, 0, 1), (0, 1, 1), (1, 0, 1), (1, 1, 1), (1, 1, 2)],
      'tetrapak90': [(0, 0, 0), (2, 0, 0), (0, 2, 0), (2, 2, 0), (1, 1, 1), (1, 1, -1)],
      'X (last shape)': [(1, 0, 1), (1, 2, 1), (1, 2, 3), (0, 3, 2), (0, 1, 2), (0, 1, 0)],
      'regular': [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]}
for name, P in EX.items():
    u, v, w = halfdiags(P)
    print(name, 'half-diagonals', [list(x) for x in (u, v, w)])
    for r in law_test(u, v, w): print('   axis', r[0], 'equal lengths', r[1], 'equal |cos|', r[2], 'cos', r[3], 'product sign', r[4])
    ds = dihedrals(u, v, w)
    angs = sorted(set(simplify(acos(x) * 180 / pi) for x in ds.values()), key=lambda t: float(t))
    print('   dihedral angles (deg, exact):', angs)
