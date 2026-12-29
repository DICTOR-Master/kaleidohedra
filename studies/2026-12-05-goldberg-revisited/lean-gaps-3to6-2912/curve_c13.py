"""Lean gaps Parts III-VI (29 Dec 2026): the curve in the (a, h^2) plane on which the Dirichlet region of the 13-I family has
the row of 13-I-0: where a corner of the region comes to lie on the bisector plane of one more orbit point. Exact
(sympy); a computation, not a proof. Run on the compute host: python curve_c13.py. With Claude (Anthropic)."""
import itertools, sys
from sympy import symbols, Rational as Q, Matrix, factor, together, numer, simplify
from fdlib import *
A, Dm = symbols('a D')
def orbit(a, k, l, m, n):
    TX = [a, a - Q(1, 2), -a, Q(1, 2) - a]; TY = [Q(1, 2) - a, a, a - Q(1, 2), -a]; PAR = [0, 1, 0, 1]
    return (l + TX[k], m + TY[k], PAR[k] + 2 * n)
def plane(a, D, i):
    o = orbit(a, *i); p = (a, Q(1, 2) - a, 0)
    return (2 * (o[0] - p[0]), 2 * (o[1] - p[1]), 2 * D * o[2]), o[0] ** 2 + o[1] ** 2 + D * o[2] ** 2 - p[0] ** 2 - p[1] ** 2
# the member 13-I-0 (a = 1/8, D = 1/4): its corners and the planes through each
a0, D0 = R(1, 8), R(1, 4)
cand = [(k, l, m, n) for k in range(4) for l in range(-2, 3) for m in range(-2, 3) for n in range(-2, 3) if (k, l, m, n) != (0, 0, 0, 0)]
C = [tuple(R(x) for x in c.split(',')) for c in "-1/3,1/6,0;-3/10,1/10,0;0,0,-1/2;0,0,1/2;0,1/2,-1;0,1/2,1;1/10,3/10,-1;1/10,3/10,1;1/6,1/3,-1;1/6,1/3,1;1/5,2/5,-1;1/5,2/5,1;3/10,-1/10,0;1/3,5/6,0;2/5,4/5,0;1/2,0,0;1/2,1/2,-1/2;1/2,1/2,1/2;3/5,1/5,0".split(';')]
def pl(a, D, i):
    n, d = plane(Q(a.numerator, a.denominator), Q(D.numerator, D.denominator), i); return [R(int(x.p), int(x.q)) for x in n], R(int(d.p), int(d.q))
seen = set()
for c in C:
    on = [i for i in cand if (lambda nd: dot(nd[0], c) == nd[1])(pl(a0, D0, i))]
    if len(on) <= 3: continue
    for trip in itertools.combinations(on, 3):
        M = Matrix([list(plane(A, Dm, i)[0]) for i in trip])
        if M.det() == 0: continue
        v = M.LUsolve(Matrix([plane(A, Dm, i)[1] for i in trip]))
        for o in on:
            if o in trip: continue
            n, d = plane(A, Dm, o)
            e = factor(numer(together(n[0] * v[0] + n[1] * v[1] + n[2] * v[2] - d)))
            seen.add(str(e))
        break
for s in sorted(seen, key=len)[:8]: print(s)
