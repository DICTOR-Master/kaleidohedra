"""Inclined 7-II off the glide axes, targets 10-15, by the inverse route (replaces the heavy elimination of stage 3, whose four-parameter
resultants ran out of memory). P (type 2) and S with SP = P' of type T  <=>  P' of type T and S^-1 P' of type 2. By the structure lemma
of incl_7II_stage2f.py (Fable, 16 Dec): for a convex P' without parallel sides, some affine image of P' is of type 2 in labelling L iff
Phi_L(P') = 0 (and then every metric with G(u,u) = G(v,v) works). Types 10-15 have at most one parameter up to similarity, so this is a
question about the roots of one polynomial per labelling.
Normal forms built here from the definitions (incl_all15.wres; sides a = EA, b = AB, c = BC, d = CD, e = DE, corners counterclockwise):
interior angles as functions of one angle (half-angle h, e^{ih} = (1 + i t)/(1 - i t), t rational parameter), side directions by turning
left by pi - angle at each corner, side lengths from closure + the side conditions + scale (linear, exact). Types 14 and 15: the extra
condition fixes t (14) or is consistent (15). Each form is checked against the TRUE type-T conditions at 60 digits at sample t.
For each type, labelling L: Phi_L(P'(t)) factored; real roots t where P'(t) is convex (all ten corner triples) with no parallel sides;
at each, a type-2 image is built (G = I + k w w^T with G(u,u) = G(v,v)) and checked by the TRUE type-2 conditions at 60 digits.
With Claude (Anthropic). Usage: incl_7II_inverse.py [types]"""
import sys, itertools, sympy as sp, mpmath as mp
import incl_exact as X
from incl_7II_stage2f import structure
mp.mp.dps = 60; t = sp.Symbol('t', real=True); I = sp.I; pi = sp.pi
eh = (1 + I*t) / (1 - I*t)                     # e^{ih}
def E(k2, kpi=0):                              # e^{i (k2 h + kpi pi/2)}, k2 integer, kpi integer
    return sp.expand(eh**k2) * I**kpi if k2 >= 0 else sp.expand((1/eh)**(-k2)) * I**kpi
# angles as (k2, kpi): angle = k2 h + kpi pi/2; also fixed-angle type 15 in degrees
ANG = {10: [(0, 1), (2, 0), (-1, 2), (1, 1), (-2, 2)],          # A = 90, B = 2h, C = 180 - h, D = 90 + h, E = 180 - 2h
       11: [(0, 1), (2, 0), (-4, 4), (-2, 3), (4, -2)],          # A = 90, B = 2h, C = 360 - 4h, D = 270 - 2h, E = 4h - 180
       12: [(0, 1), (2, 0), (-4, 4), (-2, 3), (4, -2)],
       13: [(2, 0), (0, 1), (2, 0), (-4, 4), (0, 1)],            # A = 2h, B = 90, C = 2h, D = 360 - 4h, E = 90
       14: [(0, 1), (2, 0), (-4, 4), (-2, 3), (4, -2)]}
SIDEC = {10: lambda a, b, c, d, e: [a - b, a - c - e], 11: lambda a, b, c, d, e: [2*a + c - d, d - e],
         12: lambda a, b, c, d, e: [2*a - d, d - c - e], 13: lambda a, b, c, d, e: [d - 2*a, a - e],
         14: lambda a, b, c, d, e: [2*a - 2*c, 2*a - d, d - e], 15: lambda a, b, c, d, e: [a - c, a - e, b - 2*a]}
def turn(ang):                                 # e^{i (pi - angle)}
    if isinstance(ang, tuple): k2, kpi = ang; return sp.expand(-E(-k2, -kpi))
    return sp.exp(I*(pi - ang))
def form(T):
    ang = ANG.get(T) or [sp.Rational(x)*pi/180 for x in (150, 60, 135, 105, 90)]
    a, b, c, d, e = L = sp.symbols('sa sb sc sd se', real=True)
    dAB = sp.Integer(1); dBC = sp.expand(dAB*turn(ang[1])); dCD = sp.expand(dBC*turn(ang[2])); dDE = sp.expand(dCD*turn(ang[3])); dEA = sp.expand(dDE*turn(ang[4]))
    clo = sp.expand(b*dAB + c*dBC + d*dCD + e*dDE + a*dEA)
    eqs = [sp.re(clo), sp.im(clo)] + SIDEC[T](a, b, c, d, e) + [b - 1]
    eqs = [sp.together(sp.expand(x)) for x in eqs]
    if T in (14, 15):
        sol = sp.solve(eqs[:2] + eqs[2:4] + [eqs[-1]], L, dict=True)[0]
        extra = sp.factor(sp.together(eqs[4].subs(sol))) if T == 14 else sp.simplify(eqs[4].subs(sol))
    else: sol = sp.solve(eqs, L, dict=True)[0]; extra = None
    sl = [sp.factor(sp.together(sol[x])) for x in L]
    A0 = sp.Integer(0); B0 = A0 + sl[1]*dAB; C0 = B0 + sl[2]*dBC; D0 = C0 + sl[3]*dCD; E0 = D0 + sl[4]*dDE
    return [sp.together(sp.expand(z)) for z in (A0, B0, C0, D0, E0)], sl, extra
def numP(P, tv): return [mp.mpc(sp.N(sp.re(z).subs(t, tv), 70), sp.N(sp.im(z).subs(t, tv), 70)) for z in P]
def convex_ok(Z):
    det = lambda p, q_, r_: (q_.real-p.real)*(r_.imag-p.imag) - (q_.imag-p.imag)*(r_.real-p.real)
    cv = all(det(Z[i], Z[j], Z[k]) > 0 for i, j, k in itertools.combinations(range(5), 3))
    Ed = [Z[(i+1) % 5] - Z[i] for i in range(5)]
    par = any(abs(Ed[i].real*Ed[j].imag - Ed[i].imag*Ed[j].real) < mp.mpf(10)**-40 for i, j in itertools.combinations(range(5), 2))
    return cv, par
def true_res(T, Z):
    return X.true_check(T, [sp.Float(str(z.real), 60) + I*sp.Float(str(z.imag), 60) for z in Z])
types = ([int(x) for x in sys.argv[1].split(',')] if len(sys.argv) > 1 else [10, 11, 12, 13, 14, 15]) if __name__ == '__main__' else []
for T in types:
    P, sl, extra = form(T)
    tvals = [sp.Rational(1, 5), sp.Rational(2, 5), sp.Rational(3, 5), sp.Rational(1, 3), sp.Rational(3, 4)]
    if T == 14:
        roots = [x for f, _ in sp.factor_list(sp.numer(extra))[1] for x in sp.Poly(f, t).real_roots()]
        tvals = [x for x in roots if convex_ok(numP(P, x))[0]]
        print(f'type 14: closure condition {str(extra)[:120]}; convex roots t = {tvals}')
    if T == 15: print(f'type 15: closure consistency residual {extra}'); tvals = [0]
    good = [x for x in tvals if convex_ok(numP(P, x))[0] and all(sp.N(s_.subs(t, x)) > 0 for s_ in sl)]
    rc = [true_res(T, numP(P, x)) for x in good[:2]]
    print(f'type {T}: normal form built; convex sample t: {good[:3]}; TRUE type-{T} residuals there: {[sp.N(x, 3) for x in rc]}', flush=True)
    XY = [sp.Matrix([sp.cancel(sp.re(z)), sp.cancel(sp.im(z))]) for z in P]       # real coordinates, rational in t, once
    den = sp.lcm([sp.denom(c) for M in XY for c in M]); bad = [x for f, _ in sp.factor_list(den)[1] for x in sp.Poly(f, t).real_roots()]
    XY = [M.applyfunc(lambda c: sp.expand(sp.cancel(c*den))) for M in XY]   # polynomial coordinates (Phi is homogeneous: same zeros where den != 0)
    def labs():
        for m in (0, 1):
            V = XY if m == 0 else [sp.Matrix([M[0], -M[1]]) for M in XY[::-1]]
            Pc = P if m == 0 else [sp.conjugate(z) for z in P[::-1]]
            for k in range(5): yield (m, k), V[k:] + V[:k], Pc[k:] + Pc[:k]
    for lab, V, Q in labs():
        if len(sys.argv) > 2 and f'{lab[0]},{lab[1]}' not in sys.argv[2].split(';'): continue
        u, v, W, Phi, Sg, duv = structure(V)
        num = sp.expand(Phi)
        if num == 0: print(f'  lab {lab}: Phi = 0 identically (P\' itself type 2 here?) CHECK', flush=True); continue
        if T in (14, 15):
            val = sp.N(num.subs(t, tvals[0]), 40) if tvals else None
            print(f'  lab {lab}: Phi at the shape = {val}', flush=True); continue
        hits = []
        for f, _ in sp.factor_list(num)[1]:
            if not f.has(t): continue
            for x in sp.Poly(f, t).real_roots():
                if x in bad: continue
                Z = numP(P, x); cv, par = convex_ok(Z)
                if cv and not par and all(sp.N(s_.subs(t, x)) > 0 for s_ in sl): hits.append(x)
        if not hits: print(f'  lab {lab}: no convex root without parallel sides', flush=True); continue
        for x in hits:
            Z = numP(P, x); Ql = numP(Q, x)
            uu, vv = Ql[2] - Ql[1], Ql[4] - Ql[3]
            w = mp.mpc(1, 0) if abs(abs(uu.real) - abs(vv.real)) > 1e-20 else mp.mpc(0, 1)
            dw = lambda z: z.real*w.real + z.imag*w.imag
            k = (abs(vv)**2 - abs(uu)**2) / (dw(uu)**2 - dw(vv)**2)
            G = mp.matrix([[1 + k*w.real**2, k*w.real*w.imag], [k*w.real*w.imag, 1 + k*w.imag**2]])
            ev = mp.eigsy(G)[0]
            if min(ev) <= 0: print(f'  lab {lab}: root t = {sp.N(x, 15)}: chosen metric not positive (CHECK)'); continue
            Ev, Vc = mp.eigsy(G); Sq = Vc * mp.diag([mp.sqrt(e_) for e_ in Ev]) * Vc.T
            img = [mp.mpc(Sq[0, 0]*z.real + Sq[0, 1]*z.imag, Sq[1, 0]*z.real + Sq[1, 1]*z.imag) for z in Ql]
            print(f'  lab {lab}: ROOT t = {sp.N(x, 20)}: P\' convex, no parallel sides; TRUE type-{T} of P\' {sp.N(true_res(T, Z), 3)}; '
                  f'its image TRUE type 2 {sp.N(true_res(2, img), 3)} -> NEW inclined 7-II lean (to prove exactly)', flush=True)
if types: print('FINAL ok (inverse route done for types ' + ','.join(map(str, types)) + ')')
