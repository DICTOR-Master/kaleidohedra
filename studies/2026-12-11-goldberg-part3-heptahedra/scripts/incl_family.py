"""Whole-family exact test (Part III, inclined prisms): the member parameter T stays a symbol.
For each target type and labelling: F(q, r, T) = 0, with s*(r - q^2) = 1 (a squeeze) and the image not the member itself
(two cases: q != 0, or q = 0 and r != 1). Lex Groebner basis s > s2 > q > r > T. A nonzero polynomial in T alone means only
finitely many members admit such a squeeze: its real roots inside the convex range are listed and each is tested as a single
member (incl_exact). A zero elimination ideal is reported as OPEN. Usage: incl_family.py GTYPE [targets...]"""
import sys, time
import sympy as sp
from sympy import I
import incl_exact as X
q, r, s = X.q, X.r, X.s
T = sp.Symbol('T', real=True); s2 = sp.Symbol('s2')

def fam8(t):
    pts = [(t**4-12*t**2+3, -6*t**3-6*t), (-t**4-8*t**2+9, 2*t**3+2*t), (t**4+4*t**2+3, 2*t**3+18*t),
           (-t**4-4*t**2-3, -2*t**3+14*t), (-t**4-20*t**2-3, -2*t**3-2*t)]
    return [x + I*y for x, y in pts]
def fam6(t):
    return [x + I*y for x, y in [(2*t**5 - 28*t**3 + 2*t, t**6 - 15*t**4 - 49*t**2 - 1), (-2*t**5 + 28*t**3 - 2*t, -3*t**6 - 55*t**4 - 21*t**2 - 1),
            (-2*t**5 + 28*t**3 - 2*t, -t**6 - 17*t**4 + 17*t**2 + 1), (-6*t**5 - 44*t**3 - 6*t, t**6 + 17*t**4 - 17*t**2 - 1),
            (-18*t**5 - 52*t**3 - 2*t, -3*t**6 - 7*t**4 - 37*t**2 - 1)]]
def fam7(t):
    return [x + I*y for x, y in [(t**6 - 29*t**4 + 3*t**2 + 1, -t**7 - 15*t**5 - 11*t**3 + 3*t), (7*t**6 - 19*t**4 + 5*t**2 - 1, t**7 - 9*t**5 - 5*t**3 + 5*t),
            (-3*t**6 - 25*t**4 + 7*t**2 - 3, -t**7 + t**5 + 5*t**3 + 3*t), (-t**6 - 35*t**4 - 3*t**2 - 1, t**7 + 15*t**5 + 11*t**3 - 3*t),
            (-t**6 - 19*t**4 + 13*t**2 - 1, t**7 - t**5 - 5*t**3 - 3*t)]]
def fam3(e):    # Lean t3Pts at height 0, after the affine map y -> y/sqrt3 (allowed: the squeeze covers every affine image), so rational
    h = sp.Rational(1, 2)
    return [x + I*y for x, y in [(0, 0), (e*h - 1, -e*h), (-h, -h), (h, -h), (e*h + h, e*h - h)]]
def fam9(w):    # Lean t9P0A..E (James's pentagon), as incl_exact.lean9
    Xw = -w**10 + 2*w**9 - 3*w**8 + 8*w**7 - 2*w**6 + 12*w**5 + 2*w**4 + 8*w**3 + 3*w**2 + 2*w + 1
    return [x + I*y for x, y in [(Xw, 0), (6*w**9 - 8*w**8 - 8*w**7 - 8*w**6 - 28*w**5 + 8*w**4 - 8*w**3 + 8*w**2 + 6*w, -4*w**9 - 16*w**8 - 16*w**6 + 8*w**5 + 16*w**4 + 16*w**2 - 4*w),
            (8*w**9 + 8*w**8 + 8*w**6 - 16*w**5 - 8*w**4 - 8*w**2 + 8*w, w**10 + 4*w**9 - 13*w**8 - 14*w**6 - 8*w**5 + 14*w**4 + 13*w**2 + 4*w - 1),
            (0, Xw), (0, 0)]]
FAM = {8: (fam8, 8, (0, 3)), 6: (fam6, 6, None), 7: (fam7, 7, None), 3: (fam3, 3, None), 9: (fam9, 10, None)}
def convex_intervals(f):
    """exact: the open T-intervals (endpoints real roots of the corner cross products) on which the pentagon is strictly convex"""
    P = f(T)
    cr = [sp.expand(sp.im(sp.conjugate(P[(i+1) % 5] - P[i]) * (P[(i+2) % 5] - P[(i+1) % 5]))) for i in range(5)]
    rts = sorted({x for c in cr for g, _ in sp.factor_list(c)[1] if g.has(T) for x in sp.Poly(g, T).real_roots()}, key=float)
    cuts = [None] + rts + [None]; out = []
    for lo, hi in zip(cuts, cuts[1:]):
        t0 = (sp.Rational(-10**6) if lo is None else sp.nsimplify(float(lo))) if hi is None and lo is None else None
        a_ = float(lo) if lo is not None else float(hi) - 1; b_ = float(hi) if hi is not None else float(lo) + 1
        t0 = sp.nsimplify((a_ + b_) / 2, rational=True, tolerance=(b_ - a_) / 10)
        sg = [sp.sign(c.subs(T, t0)) for c in cr]
        if all(x == sg[0] for x in sg) and sg[0] != 0: out.append((lo, hi))
    return out     # family, own type, search box for the convex range

def convex_range(f, box, n=4000):
    import numpy as np
    ok = []
    for k in range(1, n):
        t = box[0] + (box[1]-box[0])*k/n
        P = [complex(sp.N(z.subs(T, t))) for z in f(T)]
        cr = [((P[(i+1)%5]-P[i]).conjugate()*(P[(i+2)%5]-P[(i+1)%5])).imag for i in range(5)]
        ok.append((t, all(c > 0 for c in cr) or all(c < 0 for c in cr)))
    return ok

def elim(F):
    base = [sp.expand(x) for x in F if sp.expand(x) != 0] + [s*(r - q**2) - 1]
    out = []
    for extra in ([s2*q - 1], [q, s2*(r - 1) - 1]):
        G = sp.groebner(base + extra, s, s2, q, r, T, order='lex')
        if G.exprs == [1]: out.append('none'); continue
        uni = [g for g in G.exprs if g.free_symbols <= {T}]
        out.append(sp.factor(uni[0]) if uni else 'OPEN')
    return out

if __name__ == '__main__':
    gt = int(sys.argv[1]); f, own, box = FAM[gt]; t0 = time.time()
    cr = convex_range(f, box); inside = [t for t, k in cr if k]
    print(f'convex for T in about [{min(inside):.4f}, {max(inside):.4f}] (sampled; T > 0 side)', flush=True)
    P = f(T)
    a2 = sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))); print('twice area', a2, flush=True)
    if not (a2.subs(T, sp.Rational(1, 2)) > 0): P = P[::-1]
    targets = [int(x) for x in sys.argv[2:]] or list(range(2, 16))
    for wt in targets:
        for lb, Q in X.labellings(P):
            res = elim(X.polys(wt, X.squeezeS(Q)))
            if res != ['none', 'none']: print(f'  type {wt} {lb}: {res}', flush=True)
        print(f'target type {wt} done ({time.time()-t0:.0f} s)', flush=True)
# 16 Dec: 7-V restricted to the conic 3c1^2 - 10c1c - 10c1 - 9c^2 + 2c + 5 = 0 (candidate member curve of a type-4 lean, found by
# incl_cad2_types at (c1, c) = (5/4, -3/4)), parametrised rationally through that point by the slope m: c1 = 5/4 + t(m), c = -3/4 + m t(m)
def _conic_t():
    m, t = sp.symbols('m t')
    u, v = sp.Rational(5, 4) + t, sp.Rational(-3, 4) + m*t
    e = sp.expand(3*u**2 - 10*u*v - 10*u - 9*v**2 + 2*v + 5)
    pl = sp.Poly(e, t); assert pl.coeff_monomial(1) == 0
    return sp.simplify(-pl.coeff_monomial(t) / pl.coeff_monomial(t**2)), m
_TM, _M = _conic_t()
def fam51(x):
    tt = _TM.subs(_M, x); c1, c = sp.Rational(5, 4) + tt, sp.Rational(-3, 4) + x*tt
    pts = [(0, 0), (sp.Rational(1, 2), -sp.Rational(1, 2)), (c1, c), (3*c1/2 - 3*c/2 - 1, c1/2 + 3*c/2), (1, 0)]
    D = sp.denom(sp.together(_TM))   # scale by the denominator (a similarity): polynomial coordinates in m
    D = D.subs(_M, x)
    return [sp.expand(sp.cancel(sp.Integer(2) * D * X_) ) + sp.I*sp.expand(sp.cancel(sp.Integer(2) * D * Y_)) for X_, Y_ in pts]
FAM[51] = (fam51, 5, None)
