"""Certificates for DehnJ17.lean and DehnJ84.lean (1 Jan 2027): quotients by the field relation for c^2 + s^2 = 1, and by
the relation of gamma and by 3 for the residues at the places above 3. Exact (sympy); run on the compute host."""
import sympy as sp
X=sp.Symbol('X'); R=sp.Rational
def q(e,rel):
    a,b=sp.div(sp.Poly(sp.expand(e),X),sp.Poly(rel,X)); assert b.is_zero,b; return a.as_expr()
g=X**4-2
for c,s in [(-R(1,3),2*X**2/3),((1-2*X**2)/3,2*X/3),((1-2*X-X**2)/3,(X**3+X**2-2)/3)]: print('17 cs',q(c**2+s**2-1,g))
r=2*X**6+11*X**4+4*X**2-1
for c,s in [((4*X**2-1)/3,(2*X**5+13*X**3+5*X)/3),(-3*X**2-2*X**4/3,X**5+31*X**3/6+7*X/6),(-(1+11*X**2+2*X**4)/3,-X**5/3-3*X**3/2+5*X/6)]: print('84 cs',q(c**2+s**2-1,r))
def cert(fac,e,lab):
    Q,Rm=sp.div(sp.Poly(sp.expand(e),X),sp.Poly(fac,X)); B=sp.Poly(Rm/3,X); assert all(c.is_integer for c in B.coeffs()),(lab,Rm); print(lab,'|',Q.as_expr(),'|',B.as_expr())
f=X**2+X+2; io=X-1
cert(f,X**4-2,'17root'); cert(f,io**2+1,'17iota')
for (C,Sn),v in zip([(-1,2*X**2),(1-2*X**2,2*X),(1-2*X-X**2,X**3+X**2-2)],[1,X,X+1]): cert(f,(C+io*Sn)*v-1,'17u')
m=X**3+11*X**2+8*X-4; io=X**2-X+1
cert(m,io**2+2*X,'84iota')
for (C,Sn),v in zip([(16*X-8,2*X**2+26*X+20),(-4*X**2-36*X,3*X**2+31*X+14),(-4*X**2-44*X-8,-X**2-9*X+10)],[X**2+X+1,-X**2-X,X]): cert(m,(C+io*Sn)*v-1,'84u')
