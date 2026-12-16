"""INDEPENDENT cross-check, target types 3-8 (17 Dec 2026; DICTO "yes do types 3-9 too"), the same method as incl_affine_xcheck.py:
a lean of family 7-F to type T exists iff some pentagon of type T is an orientation-preserving affine image of the member (in some
labelling). The test is affine-invariant, so any affine image of a type-T normal form serves as the target: types 3, 6, 7, 8 = the
Lean families' own pentagons (incl_family fam3 (rational affine image), fam6, fam7, fam8; one parameter t), types 4, 5 = the
two-parameter forms of 7-IV and 7-V (incl_grid fam4(b1, b2), fam5(c1, c) rational image). Necessary: the five ear areas proportional
(4 equations). A common factor of the four in all unknowns is reported as a CURVE (e.g. the member itself when T = own type: the
untilted shape) and divided out; the rest is eliminated by resultants to a polynomial in the member parameter, whose real roots in the
convex range are tested DIRECTLY (affine map from three corners, the other two at 60 digits, det > 0, both pentagons strictly convex).
Type 9 from its definition (type9(): two angle parameters on one constraint curve; the constraint joins the elimination). With Claude (Anthropic). Usage: FAM [types]"""
import sys, itertools, sympy as sp, mpmath as mp
import incl_family as Fm
from incl_grid import fam4, fam5
mp.mp.dps = 60; T = Fm.T
fam_no = int(sys.argv[1]); types = [int(x) for x in sys.argv[2].split(',')] if len(sys.argv) > 2 else [3, 4, 5, 6, 7, 8, 9]
fam, own, _ = Fm.FAM[fam_no]; P = [sp.expand(z) for z in fam(T)]; INTS = Fm.convex_intervals(fam)
t, u, v = sp.symbols('t u v', real=True)
def type9():
    """type 9 (Rice 1977: b = c = d = e, 2A + C = 2 pi, D + 2E = 2 pi) from its definition: then B = A + E - pi, and with A, E the side
    directions are 0, -(A+E), A-E-pi, A+E, A+pi (sides AB, BC, CD, DE, EA, unit except EA). x = e^{iA}, y = e^{iE} by half-angle
    tangents u, v. Closure: a e^{i(A+pi)} = -(1 + 1/(xy) - x/y + xy), and a real gives ONE constraint G(u, v) = 0: a curve."""
    x = (1 + sp.I*u) / (1 - sp.I*u); y = (1 + sp.I*v) / (1 - sp.I*v)
    d1, d2, d3 = 1/(x*y), -x/y, x*y
    Bv = sp.Integer(1); Cv = Bv + d1; Dv = Cv + d2; Ev = Dv + d3
    a = sp.together(Ev / x)                                  # a e^{iA} ... E = a e^{iA} on the ray from A at angle A: a = E / x must be real
    G = sp.numer(sp.together(sp.expand_complex(sp.im(sp.expand_complex(a)))))
    return [sp.Integer(0), Bv, Cv, Dv, Ev], sp.factor(G)
P9, G9 = type9()
CONSTRAINT = {9: G9}
TARGET = {9: ([u, v], P9), 3: ([t], Fm.fam3(t)), 6: ([t], Fm.fam6(t)), 7: ([t], Fm.fam7(t)), 8: ([t], Fm.fam8(t)), 4: ([u, v], fam4(u, v)), 5: ([u, v], fam5(u, v))}
def xy(Z): return [(sp.cancel(sp.re(sp.expand(z))), sp.cancel(sp.im(sp.expand(z)))) for z in Z]
def ears(V):
    return [sp.cancel((V[i][0] - V[i-1][0]) * (V[(i+1) % 5][1] - V[i][1]) - (V[i][1] - V[i-1][1]) * (V[(i+1) % 5][0] - V[i][0])) for i in range(5)]
VP = xy(P); EP = ears(VP)
def labellings(V):
    for m in (0, 1):
        W = V if m == 0 else [(x, -y) for x, y in V[::-1]]
        for k in range(5): yield (m, k), W[k:] + W[:k]
def inrange(x): return any((a is None or x > a) and (b is None or x < b) for a, b in INTS)
def num(V, sub): return [(mp.mpf(sp.N(sp.sympify(x).subs(sub), 70)), mp.mpf(sp.N(sp.sympify(y).subs(sub), 70))) for x, y in V]
def convex(Z):
    d = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
    s = [d(Z[i], Z[j], Z[k]) for i, j, k in itertools.combinations(range(5), 3)]
    return all(x > 1e-40 for x in s) or all(x < -1e-40 for x in s)
def direct(A, B):
    M = mp.matrix([[A[1][0]-A[0][0], A[2][0]-A[0][0]], [A[1][1]-A[0][1], A[2][1]-A[0][1]]])
    N = mp.matrix([[B[1][0]-B[0][0], B[2][0]-B[0][0]], [B[1][1]-B[0][1], B[2][1]-B[0][1]]])
    if abs(mp.det(M)) < 1e-40: return mp.inf, 0, False
    L = N * mp.inverse(M)
    err = max(abs((L * mp.matrix([A[i][0]-A[0][0], A[i][1]-A[0][1]]))[j] - (B[i][j]-B[0][j])) for i in (3, 4) for j in (0, 1))
    sim = abs(L[0,0] - L[1,1]) < 1e-30 and abs(L[0,1] + L[1,0]) < 1e-30      # L = lambda x rotation: no squeeze, the member itself
    return err, mp.det(L), sim
def realroots(expr, x):
    p = sp.Poly(sp.N(sp.expand(expr), 80), x)
    return [sp.re(z) for z in (p.nroots(n=50, maxsteps=400) if p.degree() > 0 else []) if abs(sp.im(z)) < 1e-30]
for Tt in types:
    pars, Pt = TARGET[Tt]; Vt = xy(Pt)
    for lab, Vq in labellings(Vt):
        Eq = ears(Vq)
        F = [sp.expand(sp.numer(sp.cancel(EP[i] * Eq[0] - EP[0] * Eq[i]))) for i in range(1, 5)]
        nz = [sp.Poly(f, T, *pars) for f in F if f != 0]; g = None
        if nz:
            g = nz[0]
            for h_ in nz[1:]: g = g.gcd(h_)
        curves = []
        if g is not None and g.total_degree() > 0:
            for h, _ in sp.factor_list(g.as_expr())[1]:
                if h.has(T) or any(h.has(p) for p in pars): curves.append(str(h))
            F = [sp.quo(sp.Poly(f, T, *pars), g).as_expr() for f in F]
        msg = f'curve factors {curves} (member = target shape: own type/untilted if T, t equal); ' if curves else ''
        if all(sp.expand(f) == 0 for f in F): print(f'7-{fam_no} type {Tt} lab {lab}: {msg}nothing else', flush=True); continue
        if len(pars) == 1:
            R = [sp.resultant(F[0], F[j], t) for j in (1, 2, 3)]
        elif Tt in CONSTRAINT:
            Gc = sp.expand(CONSTRAINT[Tt]); gg = [h for h, _ in sp.factor_list(Gc)[1] if h.has(u) and h.has(v)]
            R1 = []
            for h in gg: R1 += [sp.resultant(h, F[j], u) for j in range(4)]
            R1 = [x for x in R1 if sp.expand(x) != 0]
            # clean: factors in T alone are candidate members for every v (kept as candidates); factors in v alone are target values
            # for every member (reported); the rest kept; pairwise common factors in (T, v) reported as curves and divided out
            Tonly, R1c = [], []
            for x in R1:
                core = sp.Integer(1)
                for h, _ in sp.factor_list(x)[1]:
                    if h.has(T) and not h.has(v): Tonly.append(h)
                    elif h.has(v) and not h.has(T): pass
                    elif h.has(T): core *= h
                if core != 1: R1c.append(sp.expand(core))
            R = []
            for j in range(1, len(R1c)):
                g2 = sp.gcd(R1c[0], R1c[j])
                if sp.Poly(g2, T, v).total_degree() > 0 and g2.has(v): curves.append('pair ' + str(sp.factor(g2))[:60])
                A_, B_ = sp.quo(R1c[0], g2), sp.quo(R1c[j], g2)
                if A_.has(v) and B_.has(v): R.append(sp.resultant(A_, B_, v))
            R = [x for x in R if sp.expand(x) != 0] + Tonly
            R1 = R1c if R1c else R1
            msg = f'curve factors {curves}; ' if curves else ''
        else:
            R1 = [sp.resultant(F[0], F[j], u) for j in (1, 2, 3)]
            R1 = [x for x in R1 if sp.expand(x) != 0]
            R = [sp.resultant(R1[0], R1[j], v) for j in range(1, len(R1))] if len(R1) > 1 else []
        R = [x for x in R if sp.expand(x) != 0]
        if not R: print(f'7-{fam_no} type {Tt} lab {lab}: {msg}elimination degenerate (CHECK)', flush=True); continue
        H = sp.Poly(R[0], T)
        if Tt in CONSTRAINT: H = sp.Poly(sp.prod([sp.Poly(x, T).as_expr() for x in R]), T)   # union of candidates (each tested directly)
        else:
            for x in R[1:]: H = sp.gcd(H, sp.Poly(x, T))
        Tc = sorted({x for f, _ in sp.factor_list(H.as_expr())[1] if f.has(T) for x in sp.Poly(f, T).real_roots() if inrange(x)}, key=float)
        verdicts = []
        for T0 in Tc:
            A = num(VP, {T: T0})
            if len(pars) == 1: sols = [{t: y} for y in realroots(F[0].subs(T, T0), t)]
            else:
                sols = []
                for y in realroots(R1[0].subs(T, T0), v):
                    src = CONSTRAINT[Tt] if Tt in CONSTRAINT else F[0]
                    sols += [{u: z, v: y} for z in realroots(sp.expand(src).subs({T: T0, v: y}), u)]
            for so in sols:
                B = num(Vq, so)
                if not convex(B): continue
                err, dt, sim = direct(A, B)
                if err < mp.mpf(10) ** -30 and dt > 0:
                    if Tt == own and abs(dt - 1) < 1e-30 and all(abs(A[i][j] - B[i][j]) < 1e-30 for i in range(5) for j in (0, 1)): continue
                    verdicts.append(('SIMILAR (no squeeze: the member itself is of this type) at' if sim else 'AFFINE IMAGE (a lean) at') + f' T = {sp.N(T0, 12)}, target {{{", ".join(f"{k} = {sp.N(w, 10)}" for k, w in so.items())}}} (det {mp.nstr(dt, 8)})')
        print(f'7-{fam_no} type {Tt} lab {lab}: {msg}{len(Tc)} candidate members; ' + ('; '.join(sorted(set(verdicts))) if verdicts else 'no affine image'), flush=True)
print(f'FINAL ok (7-{fam_no}, types {types})')
