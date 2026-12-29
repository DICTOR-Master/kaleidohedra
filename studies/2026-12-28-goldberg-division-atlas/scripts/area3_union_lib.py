"""exact data for the union instance: maps over Q(sqrt 3)[f, g]; s*s = 3"""
import sympy as sp, itertools
from sympy import Rational as Q
s, f, g = sp.symbols('s f g')
def red(e): return sp.expand(sp.rem(sp.expand(e), s**2 - 3, s))
H = Q(1, 2)
TR = [sp.Matrix(m) for m in ([[1,0,0],[0,1,0],[0,0,1]], [[-H,-s/2,0],[s/2,-H,0],[0,0,1]], [[-H,s/2,0],[-s/2,-H,0],[0,0,1]], [[1,0,0],[0,-1,0],[0,0,-1]],
      [[-H,-s/2,0],[-s/2,H,0],[0,0,-1]], [[-H,s/2,0],[s/2,H,0],[0,0,-1]])]
Z = sp.Matrix([0, 0, 0])
TRm = [(m, Z) for m in TR]
TAU = [(TR[0], Z), (sp.Matrix([[1,0,0],[0,1,0],[0,0,-1]]), sp.Matrix([0, 0, -2-2*g])),
       (sp.Matrix([[H,s/2,0],[s/2,-H,0],[0,0,1]]), sp.Matrix([H, -s/2, 0])), (sp.Matrix([[H,s/2,0],[s/2,-H,0],[0,0,-1]]), sp.Matrix([H, -s/2, -2-2*g]))]
GAM = [(TR[0], Z), (TR[1], sp.Matrix([Q(3,2), -s/2, 0])), (TR[2], sp.Matrix([Q(3,2), s/2, 0]))]
def comp(a, b):   # a after b
    return ((a[0] * b[0]).applyfunc(red), (a[0] * b[1] + a[1]).applyfunc(red))
def kmap(k, c, j): return comp(GAM[c], comp(TRm[k], TAU[j]))
def app(m, p): return tuple(red(x) for x in (m[0] * sp.Matrix(p) + m[1]))
PTS = [(1-3*f/2, s*f/2, -1), (3*f/2-H, s*f/2-s/2, -1), (0, 0, 0), (1, 0, 0), (1-3*f/2, -s*f/2, 1),
       (1, 0, -g-1), (1-3*f/2, s*f/2, -g-1), (3*f/2-H, s*f/2-s/2, -g-1), (0, 0, -g-1)]
BAS = [(3, 0, 0), (Q(3,2), 3*s/2, 0), (0, 0, 4+4*g)]
LSH = [(2, -1, -1, 0), (1, -2, 1, 0), (0, 0, 0, 2)]     # label shift of each basis vector
def levels(p): return (red((2*p[0]+1)/3), red((1-p[0]-s*p[1])/3), red((1-p[0]+s*p[1])/3), red((p[2]+1+g)/(2+2*g)) if False else (p[2]+1+g))
def label(m, gv=Q(7,10)):
    p = app(m, (0, 0, 0)); num = {s: sp.sqrt(3), g: gv}
    l = [sp.floor(sp.N(sp.sympify(x).subs(num), 30)) for x in ((2*p[0]+1)/3, (1-p[0]-s*p[1])/3, (1-p[0]+s*p[1])/3, (p[2]+1+g)/(2+2*g))]
    return tuple(int(x) for x in l)
Qs = [(k, c, j) for k in range(6) for c in range(3) for j in range(4)]
