# 7-XXI (1/12 of the truncated octahedron) and 7-XXII-0 (1/8 of it, t = 1/2): exact certificates
import sys
from fractions import Fraction as F
from itertools import permutations, product
which=sys.argv[1]
TO=[((s,0,0),F(2)) for s in (1,-1)]+[((0,s,0),F(2)) for s in (1,-1)]+[((0,0,s),F(2)) for s in (1,-1)]
TO+=[((a,b,c),F(3)) for a in (1,-1) for b in (1,-1) for c in (1,-1)]
TO=[(tuple(F(x) for x in n),l) for n,l in TO]
basis=[(4,0,0),(0,4,0),(2,2,2)]
def M(rows): return tuple(tuple(r) for r in rows)
if which=='XXI':
    H=TO+[((F(-1),F(1),F(0)),F(0)),((F(-1),F(0),F(1)),F(0)),((F(0),F(-1),F(-1)),F(0))]
    perms=[(0,1,2),(1,2,0),(2,0,1)]
    mots=[]
    for p in perms:
        for s in [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]:
            A=[[0]*3 for _ in range(3)]
            for i in range(3): A[i][p[i]]=s[i]
            mots.append((M(A),(0,0,0)))
    PFX='t21'
else:
    t=F(1,2)
    H=TO+[((F(0),F(0),F(-1)),F(0)),((t,F(-1),F(0)),F(0)),((F(-1),-t,F(0)),F(0))]
    Rz=[[0,-1,0],[1,0,0],[0,0,1]]; Hx=[[1,0,0],[0,-1,0],[0,0,-1]]
    def mm(A,B): return [[sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
    Rs=[[[1,0,0],[0,1,0],[0,0,1]]]
    for _ in range(3): Rs.append(mm(Rz,Rs[-1]))
    mots=[(M(A),(0,0,0)) for A in Rs]+[(M(mm(Hx,A)),(0,0,0)) for A in Rs]
    PFX='t22'
OUT='/tmp/%scert.lean'%PFX
exec(open(__file__.replace('gen7XXI.py','gencert_core.py')).read())
