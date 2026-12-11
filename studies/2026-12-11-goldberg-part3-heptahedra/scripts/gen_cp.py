# the capped square prism CP(L): prism [-1,1]^2 x [0,L] with apex (0,0,L+1).
# L = 1: two make a pencil cube (cube [-1,1]^3 with apexes (0,0,+-2)); six pencil cubes per period 4Z^3 (5 Dec study).
# L = 2, 4: the six arms of Stein's 7-cube (13-cube) cross; the crosses tile by x + a y + b z = 0 mod m (cube centres).
import sys, itertools
from fractions import Fraction as F
L = int(sys.argv[1])
ref = [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (0, L)] + [(0, 0, L + 1)]
ref = [tuple(F(c) for c in p) for p in ref]
I = ((1,0,0),(0,1,0),(0,0,1)); CYC = ((0,0,1),(1,0,0),(0,1,0)); CYC2 = ((0,1,0),(0,0,1),(1,0,0)); HX = ((1,0,0),(0,-1,0),(0,0,-1))
def mm(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def mv(A, v): return tuple(sum(A[i][j] * v[j] for j in range(3)) for i in range(3))
mots = []
if L == 1:
    for ctr, g in [((2,0,0), CYC), ((0,2,2), CYC), ((0,2,0), CYC2), ((2,0,2), CYC2), ((0,0,2), I), ((2,2,0), I)]:
        mots.append((g, ctr)); mots.append((mm(g, HX), ctr))
    basis = [(4,0,0),(0,4,0),(0,0,4)]
else:
    m, (a1, a2, a3) = {2: (7, (1,2,3)), 4: (13, (1,3,4))}[L]
    t0 = (HX, (0, 0, L + 1))                      # CP(L) onto the arm +z: apex at the cross centre, prism from z = 1 to 1 + L
    for g in [I, HX, CYC, mm(CYC, HX), mm(CYC, CYC), mm(mm(CYC, CYC), HX)]:
        mots.append((mm(g, t0[0]), mv(g, t0[1])))
    basis = [(2*m, 0, 0), (-2*a2, 2*a1, 0), (-2*a3, 0, 2*a1)]
    if L == 4: basis = [(-2, -2, 2), (-4, 4, -2), (-4, -2, -4)]   # a reduced basis of the same lattice (smaller reach)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
H = []
for a, b, c in itertools.combinations(ref, 3):
    n = cross(sub(b, a), sub(c, a))
    if not any(n): continue
    l = dot(n, a); vals = [dot(n, v) for v in ref]
    if all(x <= l for x in vals): H.append((n, l))
    elif all(x >= l for x in vals): H.append((tuple(-x for x in n), -l))
PFX = 'cp%d' % L; OUT = '/tmp/cp%dcert.lean' % L
exec(open(__file__.replace('gen_cp.py', 'gencert_core.py')).read())
