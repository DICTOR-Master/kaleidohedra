# 7-XXXII at lam = 1: the half x + y <= 0 of the pencil cube (cube [-1,1]^3 with apexes (0,0,+-2)). Six pencil cubes per
# period 4Z^3 (5 Dec study), motions cyclic permutations; each pencil cube is the half and its point reflection in the
# centre. All twelve matrices are +- permutation matrices, so they commute with every stretch along (1,1,1).
import itertools
from fractions import Fraction as F
PCZ = [p for p in itertools.product((-1, 1), repeat=3)] + [(0, 0, 2), (0, 0, -2)]
I = ((1,0,0),(0,1,0),(0,0,1)); CYC = ((0,0,1),(1,0,0),(0,1,0)); CYC2 = ((0,1,0),(0,0,1),(1,0,0))
def negm(A): return tuple(tuple(-x for x in r) for r in A)
mots = []
for ctr, g in [((2,0,0), CYC), ((0,2,2), CYC), ((0,2,0), CYC2), ((2,0,2), CYC2), ((0,0,2), I), ((2,2,0), I)]:
    mots.append((g, ctr)); mots.append((negm(g), ctr))
basis = [(4,0,0),(0,4,0),(0,0,4)]
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
ref = [tuple(F(c) for c in p) for p in PCZ]
H = []
for a, b, c in itertools.combinations(ref, 3):
    n = cross(sub(b, a), sub(c, a))
    if not any(n): continue
    l = dot(n, a); vals = [dot(n, v) for v in ref]
    if all(x <= l for x in vals): H.append((n, l))
    elif all(x >= l for x in vals): H.append((tuple(-x for x in n), -l))
H.append(((F(1), F(1), F(0)), F(0)))
PFX = 'hp'; OUT = '/tmp/hpcert.lean'
exec(open(__file__.replace('gen_pencil.py', 'gencert_core.py')).read())
