"""Exact identities behind Proposition 5(d) of Part III v2 (17 Dec 2026; with Claude (Anthropic)): the type-13 lean in labelling (0,0)
has t = tan(5 pi/32), i.e. h = 56.25 deg; the two type-10 leans are carried onto each other by t -> (1-t)/(1+t) (B values sum to 180 deg)."""
import sympy as sp, incl_7II_inverse as INV
from incl_7II_stage2f import structure
t=INV.t
def facs(T, lab):
    P, sl, ex = INV.form(T)
    XY=[(sp.cancel(sp.re(z)), sp.cancel(sp.im(z))) for z in P]
    den=sp.lcm([sp.denom(c) for M in XY for c in M]); XYp=[tuple(sp.expand(sp.cancel(c*den)) for c in M) for M in XY]
    m,k=lab; Vs=[sp.Matrix(M) for M in XYp] if m==0 else [sp.Matrix([M[0],-M[1]]) for M in XYp[::-1]]
    V=Vs[k:]+Vs[:k]; return [f for f,_ in sp.factor_list(sp.expand(structure(V)[3]))[1] if sp.degree(f,t)==8]
m13=sp.Poly(t**8 + 8*t**7 - 28*t**6 - 56*t**5 + 70*t**4 + 56*t**3 - 28*t**2 - 8*t + 1, t)
F=facs(13,(0,0)); c13=[sp.Poly(f,t).monic()==m13.monic() for f in F]; print("type 13 (0,0): tan(5pi/32) root of a degree-8 factor:", any(sp.Poly(f,t).rem(m13).is_zero or sp.Poly(f,t).monic()==m13.monic() for f in F), [sp.Poly(f,t).monic()==m13.monic() for f in F])
A=facs(10,(0,1)); B=facs(10,(1,0))
x=sp.Symbol("x")
ok=[[sp.Poly(sp.numer(sp.together(f.subs(t,(1-x)/(1+x)))),x).monic()==sp.Poly(g.subs(t,x),x).monic() for g in B] for f in A]
print("type 10: t2 = (1-t1)/(1+t1) maps the (0,1) factor onto the (1,0) factor:", ok)
c10=any(any(r) for r in ok)
print("FINAL ok" if any(c13) and c10 else "FINAL FAIL (an identity did not hold)")
