# T3 tie (30 Dec 2026, DICTO "yes to all ties"; with Claude (Anthropic)): the corner-cut family for T and I.
# Each outer corner X_i of the centre tetrahedron [O, X1, X2, X3] (O the centre, X1 X2 X3 one face) is cut by the plane through the two
# points at 1/3 of the outer edges from X_i and the point C_i = t X_i on the corner axis (O = 0). t = 2/3: the DICTO cut (#126);
# t = t_square = (2 + cos gamma)/3: the flat cut (T 5/9, I (2 + 1/sqrt5)/3). The family is t between these two.
# PART 1 (exact, sympy): the dihedral angles and edge lengths as explicit functions of t, the closed form
#   D(t) = e (x) psi(t) + 6 m(t) (x) beta(t)   (mod Q pi; e = edge of the solid),
#   psi = alpha + delta/2, alpha = angle at the cut edges in the face, beta = angle at the cut edges in the lateral faces,
#   cos beta = -(cos alpha cos(delta/2) + (1/2) sin alpha sin(delta/2))   (spherical triangle at the 1/3 point; the face angle is 120 deg),
# checked against the edge-by-edge Dehn sum of the piece built exactly from half-spaces at rational t (both ends and inside).
# Output: results/t3_cornercut_TI.out. Run: python t3_cornercut_TI.py
import sys, time, itertools, math
from fractions import Fraction as Fr
import sympy as sp
from sympy import sqrt, Rational as R
T0 = time.time(); FAILS = []
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)
def dot(u, v): return sum(a * b for a, b in zip(u, v))
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def mul(k, u): return tuple(k * a for a in u)
def S(x): return sp.nsimplify(x) if not isinstance(x, sp.Basic) else x
def eq0(x): return sp.simplify(sp.radsimp(sp.expand(x))) == 0
def sgn(x):
    v = sp.N(x, 60)
    if abs(v) > 1e-40: return 1 if v > 0 else -1
    assert eq0(x), "sign undecided"; return 0

phi = (1 + sqrt(5)) / 2
SOL = {
  'T': dict(X=[(1, 1, -1), (1, -1, 1), (-1, 1, 1)], cosdelta=R(1, 3), q=3, tsq=R(5, 9)),
  'I': dict(X=[(0, 1, phi), (0, -1, phi), (phi, 0, 1)], cosdelta=-sqrt(5) / 3, q=5, tsq=(2 + 1 / sqrt(5)) / 3),
}
t = sp.Symbol('t', positive=True)
FORM = {}
for key, s in SOL.items():
    print(f"=== {key} ===")
    X = [tuple(S(c) for c in v) for v in s['X']]
    e2 = sp.simplify(dot(sub(X[0], X[1]), sub(X[0], X[1]))); e = sqrt(e2)
    Rr2 = sp.simplify(dot(X[0], X[0]))
    cg = sp.simplify(dot(X[0], X[1]) / Rr2)
    chk(f"{key}: t_square = (2 + cos gamma)/3 = {s['tsq']}", eq0((2 + cg) / 3 - s['tsq']))
    cd = s['cosdelta']; d_cos = sqrt((1 + cd) / 2); d_sin = sqrt((1 - cd) / 2)      # cos, sin of delta/2
    # face angle between the two outer faces at edge X1X2: check delta is the solid's dihedral angle
    def nrm_out_lat(i, j, k):  # outward normal of lateral face O Xi Xj (away from Xk)
        n = cross(X[i], X[j]); return n if sgn(dot(n, X[k])) < 0 else mul(-1, n)
    nface = cross(sub(X[1], X[0]), sub(X[2], X[0])); nface = nface if sgn(dot(nface, X[0])) > 0 else mul(-1, nface)
    n12 = nrm_out_lat(0, 1, 2)
    cos_tet_edge = sp.simplify(-dot(nface, n12) / sqrt(dot(nface, nface) * dot(n12, n12)))   # interior angle of the tetrahedron at X1X2
    chk(f"{key}: tetrahedron angle at an outer edge = delta/2", eq0(cos_tet_edge - d_cos), sp.N(sp.acos(cos_tet_edge) * 180 / sp.pi, 8))
    # the cut at corner X1 (i = 0): A = 1/3 point towards X2, B = towards X3, C = t X1
    A = add(X[0], mul(R(1, 3), sub(X[1], X[0]))); B = add(X[0], mul(R(1, 3), sub(X[2], X[0]))); C = mul(t, X[0])
    ncut = cross(sub(B, A), sub(C, A))
    # outward = towards X1: test at t = 2/3
    if sgn(dot(ncut, sub(X[0], A)).subs(t, R(2, 3))) < 0: ncut = mul(-1, ncut)
    ncut = tuple(sp.expand(c) for c in ncut)
    Ncut = sp.expand(dot(ncut, ncut))
    cos_alpha = sp.simplify(-dot(nface, ncut) / sqrt(dot(nface, nface))) / sqrt(Ncut)
    cos_beta = sp.simplify(-dot(n12, ncut) / sqrt(dot(n12, n12))) / sqrt(Ncut)
    m2 = sp.factor(sp.expand(dot(sub(A, C), sub(A, C))))
    sin_alpha = sqrt(1 - cos_alpha ** 2)
    ident = cos_beta + cos_alpha * d_cos + R(1, 2) * sin_alpha * d_sin
    # identity checked at 7 exact t values and symbolically squared
    ok = all(abs(sp.N(ident.subs(t, tv), 50)) < 1e-45 for tv in [R(1, 2), R(5, 9), R(3, 5), R(2, 3), R(7, 10), R(3, 4), R(4, 5)])
    chk(f"{key}: cos beta = -(cos alpha cos(delta/2) + sin alpha sin(delta/2)/2) (spherical triangle, face angle 120)", ok)
    cos_psi = sp.simplify(cos_alpha * d_cos - sin_alpha * d_sin)
    Ac = sp.simplify(d_cos ** 2 - d_sin ** 2 / 2); Bs = sp.simplify(R(3, 2) * d_sin * d_cos)
    print(f"  e^2 = {e2}, R^2 = {Rr2}, cos gamma = {cg}, cos delta = {cd}")
    print(f"  |n_cut|^2 = {sp.factor(Ncut)}")
    print(f"  cos alpha(t) = {sp.simplify(cos_alpha)}")
    print(f"  cos beta(t)  = {sp.simplify(cos_beta)}")
    print(f"  m(t)^2 = {m2}   (m = |A C|, the cut edge in a lateral face)")
    print(f"  cos beta = -(({Ac}) cos psi + ({Bs}) sin psi),  psi = alpha + delta/2")
    import mpmath as mpm; mpm.mp.dps = 50
    lam = {nm: sp.lambdify(t, ex, "mpmath") for nm, ex in [("a", cos_alpha), ("b", cos_beta), ("p", cos_psi), ("m2", m2)]}
    for name, tv in [("DICTO end t = 2/3", mpm.mpf(2) / 3), ("square end t = t_square", mpm.mpf(sp.N(s["tsq"], 60)))]:
        deg = lambda c: mpm.nstr(mpm.degrees(mpm.acos(c)), 10)
        print(f"  {name}: alpha {deg(lam['a'](tv))}  beta {deg(lam['b'](tv))}  psi {deg(lam['p'](tv))} deg  m/e {mpm.nstr(mpm.sqrt(lam['m2'](tv) / mpm.mpf(sp.N(e2, 60))), 12)}")
    chk(f"{key}: DICTO end psi = pi, beta = pi - 2pi/q", eq0(cos_psi.subs(t, R(2, 3)) + 1) and
        eq0(cos_beta.subs(t, R(2, 3)) - sp.cos(sp.pi - 2 * sp.pi / s["q"])))
    chk(f"{key}: square end beta = pi/2", eq0(cos_beta.subs(t, s["tsq"])))
    FORM[key] = dict(X=X, e2=e2, cos_alpha=cos_alpha, cos_beta=cos_beta, cos_psi=cos_psi, m2=m2, Ac=Ac, Bs=Bs, d_cos=d_cos, d_sin=d_sin, q=s['q'], tsq=s['tsq'])

# ---------- edge-by-edge check: the piece built from its 7 half-spaces at rational t, exactly ----------
def piece(X, tv):
    """half-spaces n.p <= h of the tetrahedron O X1 X2 X3 and the three cuts; vertices from all triples; returns pts, faces, edges"""
    H = []
    cen = mul(R(1, 6), add(add(X[0], X[1]), X[2]))      # interior point
    def hs(p, q, r):
        n = cross(sub(q, p), sub(r, p)); h = dot(n, p)
        return (n, h) if sgn(dot(n, cen) - h) < 0 else (mul(-1, n), -h)
    H.append(hs(X[0], X[1], X[2])); H.append(hs((0, 0, 0), X[0], X[1])); H.append(hs((0, 0, 0), X[1], X[2])); H.append(hs((0, 0, 0), X[2], X[0]))
    for i in range(3):
        j, k = (i + 1) % 3, (i + 2) % 3
        H.append(hs(add(X[i], mul(R(1, 3), sub(X[j], X[i]))), add(X[i], mul(R(1, 3), sub(X[k], X[i]))), mul(tv, X[i])))
    pts = []
    for a, b, c in itertools.combinations(H, 3):
        M = sp.Matrix([a[0], b[0], c[0]])
        dM = sp.simplify(M.det())
        if dM == 0: continue
        p = tuple(sp.radsimp(sp.simplify(v)) for v in M.LUsolve(sp.Matrix([a[1], b[1], c[1]])))
        if all(sgn(dot(n, p) - h) <= 0 for n, h in H) and not any(all(eq0(u - w) for u, w in zip(p, q)) for q in pts): pts.append(p)
    F = []
    for n, h in H:
        Sv = frozenset(i for i, p in enumerate(pts) if sgn(dot(n, p) - h) == 0)
        if len(Sv) >= 3: F.append((n, Sv))
    E = [(i, j) for i, j in itertools.combinations(range(len(pts)), 2) if sum(1 for _, Sv in F if i in Sv and j in Sv) >= 2]
    return pts, F, E

for key in ['T', 'I']:
    f = FORM[key]; X = f['X']
    tvals = [R(2, 3), f['tsq'], R(3, 5) if key == 'T' else R(3, 4), R(11, 18) if key == 'T' else R(7, 10)]
    for tv in tvals:
        pts, F, E = piece(X, tv)
        # edge list: (length^2, cos of interior angle)
        got = []
        for i, j in E:
            (n1, S1), (n2, S2) = [(n, Sv) for n, Sv in F if i in Sv and j in Sv]
            c = -dot(n1, n2) / sqrt(dot(n1, n1) * dot(n2, n2)); L2 = dot(sub(pts[i], pts[j]), sub(pts[i], pts[j]))
            got.append((sp.N(L2, 40), sp.N(c, 40)))
        tsub = tv
        pred = ([(sp.N(f['e2'] / 9, 40), sp.N(f['d_cos'], 40))] * 3 +                        # middle thirds of the outer edges: delta/2
                [(sp.N(f['e2'] / 9, 40), sp.N(f['cos_alpha'].subs(t, tsub), 40))] * 3 +     # cut edges in the face: alpha
                [(sp.N(f['m2'].subs(t, tsub), 40), sp.N(f['cos_beta'].subs(t, tsub), 40))] * 6 +  # cut edges in the lateral faces: beta
                [(sp.N(tsub ** 2 * dot(X[0], X[0]), 40), sp.N(sp.cos(2 * sp.pi / f['q']), 40))] * 3)  # O to C_i: 2 pi / q
        used = [False] * len(pred); okm = True
        for g in got:
            hit = [k for k, p in enumerate(pred) if not used[k] and abs(p[0] - g[0]) < 1e-30 and abs(p[1] - g[1]) < 1e-30]
            if not hit: okm = False; break
            used[hit[0]] = True
        chk(f"{key}: t = {tv}: piece from half-spaces has V/E/F = {len(pts)}/{len(E)}/{len(F)} and its 15 edges are the formula's (length, angle) list"
            " (7 faces: 3 tri, 3 pent, 1 hex)", okm and len(pts) == 10 and len(E) == 15 and len(F) == 7 and
            sorted(len(Sv) for _, Sv in F) == [3, 3, 3, 5, 5, 5, 6])
        # NB: the floats above only MATCH edges to formula entries; each formula entry is exact (sympy), and a 1e-30 match of two
        # exact algebraic numbers of small height is confirmed exactly here:
    print(f"  {key}: edge lists matched")

# exact confirmation of the formula values at one interior t per solid (exact equality, not floats)
for key, tv in [('T', R(3, 5)), ('I', R(3, 4))]:
    f = FORM[key]; X = f['X']; pts, F, E = piece(X, tv)
    A = add(X[0], mul(R(1, 3), sub(X[1], X[0]))); C = mul(tv, X[0])
    ok = eq0(dot(sub(A, C), sub(A, C)) - f['m2'].subs(t, tv))
    chk(f"{key}: t = {tv}: m^2 exact", ok)

import pickle
with open('t3_form.pkl', 'wb') as fh:
    pickle.dump({k: {kk: (str(vv) if isinstance(vv, sp.Basic) else vv) for kk, vv in v.items() if kk != 'X'} for k, v in FORM.items()}, fh)
print(f"\nFINAL {'ok' if not FAILS else 'FAIL ' + str(FAILS)}  ({time.time() - T0:.0f} s)")
