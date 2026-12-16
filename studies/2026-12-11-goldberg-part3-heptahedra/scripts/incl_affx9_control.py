"""Positive control for the type-9 cross-check (incl_affine_xcheck2.py), 17 Dec 2026, with Claude (Anthropic): a planted one-parameter
"family" whose member at T = 0 is an exact NON-similar affine image of a type-9 pentagon. u0 = 6/5 (rational), v0 the root > 1 of
G9(u0, v) = 0 (in Q(sqrt D)); the pentagon P9(u0, v0) is squeezed by S0 = [[1, 1/3], [1/3, 2]] and its first corner moved by T (1, 1).
The cross-check must report an AFFINE IMAGE (a lean) at T = 0. FINAL ok only then."""
import sys, sympy as sp
import incl_family as Fm
sys.argv = ['x', '99', '9']
src = open('incl_affine_xcheck2.py').read()
pre, post = src.split("fam_no = int(sys.argv[1])")
exec(pre)
t, u, v = sp.symbols('t u v', real=True)
exec(src[src.index('def type9():'):src.index('P9, G9 = type9()')])
P9_, G9_ = type9()
u0 = sp.Rational(6, 5); vs = [x for x in sp.solve(sp.expand(G9_.subs(u, u0)), v) if x.is_real and x > 1]
v0 = vs[0]; print('u0', u0, 'v0', v0, sp.N(v0, 12))
Q = [sp.nsimplify(sp.expand(z.subs({u: u0, v: v0}))) for z in P9_]
def fam99(Tv):
    out = []
    for i, z in enumerate(Q):
        x, y = sp.expand(sp.radsimp(sp.re(z))), sp.expand(sp.radsimp(sp.im(z))); X_, Y_ = x + y/3, x/3 + 2*y
        if i == 0: X_, Y_ = X_ + Tv, Y_ + Tv
        out.append(sp.expand(X_ + sp.I*Y_))
    return out
Fm.FAM[99] = (fam99, 0, None)
LOG = []
import builtins
_p = builtins.print
def print(*a, **k):
    LOG.append(' '.join(map(str, a))); _p(*a, **k)
Fm.convex_intervals = lambda f: [(None, None)]          # control only: candidates are tested for convexity directly anyway
def nreal(f):                                            # control only (coefficients in Q(sqrt D)): numeric real roots, 60 digits
    return [sp.re(z) for z in sp.Poly(sp.N(sp.expand(f), 80), T).nroots(n=60, maxsteps=3000) if abs(sp.im(z)) < 1e-40]
exec("fam_no = int(sys.argv[1])" + post.replace("sp.Poly(f, T).real_roots()", "nreal(f)").replace("print(f'FINAL ok (7-{fam_no}, types {types})')", "print('FINAL ok (type-9 control: planted lean found)' if any('AFFINE IMAGE (a lean)' in l for l in LOG) else 'FINAL FAIL (type-9 control: planted lean NOT found)')"))
