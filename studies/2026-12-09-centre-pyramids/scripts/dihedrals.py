# DICTO · dictospheres.com — which Platonic and Catalan solids have a centre pyramid with Dehn invariant zero (paper draft "Dehn Zero,
# Yet No Tiling, Until the Heptahedral Cut", DICTO 9 Dec 2026). With Claude (Anthropic).
# Facts used (proved in the paper): a Platonic or Catalan solid S, taken in its canonical form (midsphere), has one dihedral angle theta,
# and cos theta = 1/(2 R^2) - 1, where R is the circumradius of its dual (Platonic or Archimedean, edge 1): the face normals of S at an
# edge are the directions of the two ends of the dual's edge. The centre pyramid's base dihedrals are theta/2 and its lateral dihedrals
# are 2 pi / k, so its Dehn invariant is (perimeter) (x) theta/2 modulo Q pi: zero exactly when theta is a rational multiple of pi.
# Test (exact): theta in Q pi <=> z = e^{i theta} is a root of unity <=> 2 cos theta is an algebraic integer all of whose conjugates lie
# in [-2, 2] (Kronecker). The minimal polynomial of 2 cos theta is found exactly (sympy; resultants over the defining cubics for the two
# snubs). R^2: the classical closed forms, each checked here against an independent numerical construction (vertex orbits; for the
# snubs a vertex of the chiral group's orbit solved for equal edges) to 1e-9.
import itertools, sympy as sp, numpy as np
from scipy.optimize import least_squares
from scipy.spatial import ConvexHull
x, y = sp.symbols('x y')
s2, s5 = sp.sqrt(2), sp.sqrt(5); ph = (1 + s5) / 2
t = sp.Symbol('t'); TRIB = t**3 - t**2 - t - 1          # tribonacci constant (snub cube)
k = sp.Symbol('k'); f = sp.Symbol('f'); XI = k**3 + 2 * k**2 - f**2; PHI_ = f**2 - f - 1   # snub dodecahedron: k^3 + 2k^2 = phi^2
# dual (edge 1) -> exact R^2 of the dual; S name
R2 = {
 'tetrahedron (dual: tetrahedron)': sp.Rational(3, 8),
 'cube (dual: octahedron)': sp.Rational(1, 2),
 'octahedron (dual: cube)': sp.Rational(3, 4),
 'dodecahedron (dual: icosahedron)': (ph + 2) / 4,
 'icosahedron (dual: dodecahedron)': 3 * ph**2 / 4,
 'triakis tetrahedron (dual: truncated tetrahedron)': sp.Rational(11, 8),
 'rhombic dodecahedron (dual: cuboctahedron)': sp.Integer(1),
 'triakis octahedron (dual: truncated cube)': (7 + 4 * s2) / 4,
 'tetrakis hexahedron (dual: truncated octahedron)': sp.Rational(5, 2),
 'deltoidal icositetrahedron (dual: rhombicuboctahedron)': (5 + 2 * s2) / 4,
 'disdyakis dodecahedron (dual: truncated cuboctahedron)': (13 + 6 * s2) / 4,
 'pentagonal icositetrahedron (dual: snub cube)': 'snubcube',
 'rhombic triacontahedron (dual: icosidodecahedron)': ph**2,
 'triakis icosahedron (dual: truncated dodecahedron)': (37 + 15 * s5) / 8,
 'pentakis dodecahedron (dual: truncated icosahedron)': (29 + 9 * s5) / 8,
 'deltoidal hexecontahedron (dual: rhombicosidodecahedron)': (11 + 4 * s5) / 4,
 'disdyakis triacontahedron (dual: truncated icosidodecahedron)': (31 + 12 * s5) / 4,
 'pentagonal hexecontahedron (dual: snub dodecahedron)': 'snubdodeca',
}
# --- numerical constructions of the duals (independent of the closed forms)
P = float((1 + 5 ** .5) / 2)
def perms(v, even_only=False):
    out = set()
    for p in itertools.permutations(range(3)):
        if even_only and p not in ((0, 1, 2), (1, 2, 0), (2, 0, 1)): continue
        for sg in itertools.product((1, -1), repeat=3):
            out.add(tuple(round(sg[i] * v[p[i]], 12) for i in range(3)))
    return out
def pts(gens, even=False, filt=None):
    S = set()
    for g in gens: S |= perms(g, even)
    S = np.array(sorted(S)); return S if filt is None else np.array([q for q in S if filt(q)])
r2, r5 = 2 ** .5, 5 ** .5
NUM = {
 'tetrahedron (dual: tetrahedron)': pts([(1, 1, 1)], filt=lambda q: np.prod(np.sign(q)) > 0),
 'cube (dual: octahedron)': pts([(1, 0, 0)]),
 'octahedron (dual: cube)': pts([(1, 1, 1)]),
 'dodecahedron (dual: icosahedron)': pts([(0, 1, P)], True),
 'icosahedron (dual: dodecahedron)': pts([(1, 1, 1), (0, 1 / P, P)], True),
 'triakis tetrahedron (dual: truncated tetrahedron)': pts([(3, 1, 1)], filt=lambda q: np.prod(np.sign(q)) > 0),
 'rhombic dodecahedron (dual: cuboctahedron)': pts([(1, 1, 0)]),
 'triakis octahedron (dual: truncated cube)': pts([(r2 - 1, 1, 1)]),
 'tetrakis hexahedron (dual: truncated octahedron)': pts([(0, 1, 2)]),
 'deltoidal icositetrahedron (dual: rhombicuboctahedron)': pts([(1, 1, 1 + r2)]),
 'disdyakis dodecahedron (dual: truncated cuboctahedron)': pts([(1, 1 + r2, 1 + 2 * r2)]),
 'rhombic triacontahedron (dual: icosidodecahedron)': pts([(0, 0, P), (.5, P / 2, P * P / 2)], True),
 'triakis icosahedron (dual: truncated dodecahedron)': pts([(0, 1 / P, 2 + P), (1 / P, P, 2 * P), (P, 2, P + 1)], True),
 'pentakis dodecahedron (dual: truncated icosahedron)': pts([(0, 1, 3 * P), (1, 2 + P, 2 * P), (P, 2, 2 * P + 1)], True),
 'deltoidal hexecontahedron (dual: rhombicosidodecahedron)': pts([(1, 1, P ** 3), (P * P, P, 2 * P), (2 + P, 0, P * P)], True),
 'disdyakis triacontahedron (dual: truncated icosidodecahedron)': pts([(1 / P, 1 / P, 3 + P), (2 / P, P, 1 + 2 * P), (1 / P, P * P, 3 * P - 1), (2 * P - 1, 2, 2 + P), (P, 3, 2 * P)], True),
}
def rot_group(gen_mats):
    G = [np.eye(3)]; frontier = [np.eye(3)]
    while frontier:
        nxt = []
        for A in frontier:
            for g in gen_mats:
                B = g @ A
                if not any(np.allclose(B, C) for C in G): G.append(B); nxt.append(B)
        frontier = nxt
    return G
def rot(axis, ang):
    a = np.asarray(axis, float); a /= np.linalg.norm(a); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K
def snub(G, seed):
    """a vertex p whose orbit under the rotation group G has all hull edges equal (two edge classes made equal)"""
    def hull_edges(p):
        Q = np.array([g @ p for g in G]); H = ConvexHull(Q); E = set()
        for s in H.simplices:
            for a, b in ((0, 1), (1, 2), (0, 2)): E.add(tuple(sorted((s[a], s[b]))))
        L = np.array([np.linalg.norm(Q[a] - Q[b]) for a, b in E]); return Q, L
    def res(q):
        p = np.array([q[0], q[1], 1.0]); Q, L = hull_edges(p); L = np.sort(L)
        n5 = len(Q) * 5 // 2; return (L[:n5] - L[:n5].mean()) / L[:n5].mean()
    sol = least_squares(res, seed, method='lm', xtol=1e-15, ftol=1e-15, gtol=1e-15)
    p = np.array([sol.x[0], sol.x[1], 1.0]); Q, L = hull_edges(p); L = np.sort(L)[: len(Q) * 5 // 2]
    return Q / L.mean(), np.std(L) / L.mean()
GO = rot_group([rot((0, 0, 1), np.pi / 2), rot((1, 1, 1), 2 * np.pi / 3)])
GI = rot_group([rot((0, 1, P), 2 * np.pi / 5), rot((1, 1, 1), 2 * np.pi / 3)])
assert len(GO) == 24 and len(GI) == 60
def r2_num(Q):
    D = np.linalg.norm(Q[:, None] - Q[None], axis=2); e = np.min(D[D > 1e-9]); return float(np.mean(np.sum(Q * Q, 1)) / e**2), Q, e
# --- exact rationality test
def minpoly_2cos(name):
    v = R2[name]
    if v == 'snubcube':   # R^2 = (3 - t) / (4 (2 - t)) (edge 1); 2 cos theta = 1/R^2 - 2
        expr = sp.together(4 * (2 - t) / (3 - t) - 2); n, d = sp.fraction(expr)
        res = sp.resultant(sp.expand(y * d - n), TRIB, t)
    elif v == 'snubdodeca':   # R^2 = (2 - k) / (4 (1 - k)), k^3 + 2 k^2 = phi^2
        expr = sp.together(4 * (1 - k) / (2 - k) - 2); n, d = sp.fraction(expr)
        r1 = sp.resultant(sp.expand(y * d - n), XI, k); res = sp.resultant(r1, PHI_, f)
    else:
        return sp.minimal_polynomial(1 / v - 2, y)
    fac = [g for g, _ in sp.factor_list(res, y)[1]]
    val = {'snubcube': 1 / snubR2[0] - 2, 'snubdodeca': 1 / snubR2[1] - 2}[v]
    g = min(fac, key=lambda g: abs(float(sp.Poly(g, y).eval(val))))
    assert abs(float(sp.Poly(g, y).eval(val))) < 1e-9
    return g
def rational_angle(mp):
    p = sp.Poly(mp, y); c = p.all_coeffs(); lc = c[0]
    monic_int = all((ci / lc).is_integer for ci in c)
    if not monic_int: return False, 'not an algebraic integer'
    roots = [complex(r) for r in sp.Poly(mp, y).nroots(n=50)]
    inside = all(abs(r.imag) < 1e-30 and -2 <= r.real <= 2 for r in roots)
    return inside, ('algebraic integer, conjugates in [-2, 2]: root of unity' if inside else 'algebraic integer, a conjugate outside [-2, 2]')
tc = float(sp.nsolve(TRIB, t, 1.84)); xi = float(sp.nsolve(XI.subs(f, (1 + sp.sqrt(5)) / 2), k, 0.94))
snubR2 = ((3 - tc) / (4 * (2 - tc)), (2 - xi) / (4 * (1 - xi)))
ok = True; rational = []
for name in R2:
    if R2[name] == 'snubcube':
        Q, err = snub(GO, [0.6, 0.35]); num = float(np.max(np.sum(Q * Q, 1))); ex = snubR2[0]
    elif R2[name] == 'snubdodeca':
        Q, err = snub(GI, [0.3, 0.2]); num = float(np.max(np.sum(Q * Q, 1))); ex = snubR2[1]
    else:
        num, Q, e = r2_num(NUM[name]); ex = float(R2[name]); err = 0.0
    agree = abs(num - ex) < 1e-9 and err < 1e-9
    mp = minpoly_2cos(name); rat, why = rational_angle(mp)
    th = float(np.degrees(np.arccos(1 / (2 * ex) - 1)))
    print(f'{name:66s} R^2 num {num:.12f} exact {ex:.12f} {"ok" if agree else "MISMATCH"} | theta {th:9.4f} deg | 2cos minpoly {sp.Poly(mp, y).as_expr()} | {"RATIONAL" if rat else "irrational"} ({why})')
    ok &= agree
    if rat: rational.append((name.split(' (')[0], round(th, 9)))
print('rational dihedral (Dehn-zero centre pyramid):', rational)
ok &= sorted(n for n, _ in rational) == ['cube', 'rhombic dodecahedron', 'rhombic triacontahedron'] and sorted(a for _, a in rational) == [90.0, 120.0, 144.0]
# controls: the regular tetrahedron's dihedral arccos(1/3) must test irrational, 2 cos(2 pi / 7) must test rational
c1 = rational_angle(sp.minimal_polynomial(sp.Rational(2, 3), y))[0] is False
c2 = rational_angle(sp.minimal_polynomial(2 * sp.cos(2 * sp.pi / 7), y))[0] is True
print('controls: arccos(1/3) irrational', c1, '| 2 pi / 7 rational', c2)
print('FINAL ok' if ok and c1 and c2 else 'FINAL FAIL')
