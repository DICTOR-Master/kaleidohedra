import sys; sys.path.insert(0, '.')
from polylib import *
import itertools, sympy as sp
c16 = [(-3,-1,1),(-3,1,-1),(-2,-2,2),(-2,2,-2),(-1,-3,1),(-1,-1,3),(-1,1,-3),(-1,3,-1),(1,-3,-1),(1,-1,-3),(1,1,3),(1,3,1),(2,-2,-2),(2,2,2),(3,-1,-1),(3,1,1)]
C = hull(c16)
deg = {v: sum(1 for on in C.faces.values() if v in on) for v in C.verts}
d3 = sorted(v for v, k in deg.items() if k == 3)
print('16-I corners of degree 3:', d3)
Q = cut(C, ((0,-1,-1),0), ((-1,0,-1),0), ((-1,-1,0),0))
cs = [tuple(map(F, c)) for c in d3]; me = tuple(map(F, (2,2,2)))
near = all(dot(v, me) >= dot(v, c) for v in Q.verts for c in cs)
print('cell16Quarter = the part of 16-I nearest the corner (2,2,2) among the four:', near and 4*Q.volume() == C.volume() and (me in Q.verts))
# 12-V-0 top planes: z = (X - K).(A - K)/3, A = (0, 1/2); slope |A - K|/3 = sqrt10/6
A = (F(0), F(1,2)); h = F(1,2)
trap = hull([(F(-3,2),1,0),(-1,0,F(-5,12)),(-1,0,F(5,12)),(F(-1,2),-1,0),(0,-1,F(-1,12)),(0,-1,F(1,12)),(0,h,F(-5,6)),(0,h,F(5,6)),(0,1,F(-3,4)),(0,1,F(3,4)),(h,-1,0),(1,0,F(-5,12)),(1,0,F(5,12)),(F(3,2),1,0)])
ok = True
for K in [(F(3,2),F(1)),(F(-3,2),F(1)),(F(1,2),F(-1)),(F(-1,2),F(-1))]:
    g = ((A[0]-K[0])/3, (A[1]-K[1])/3)
    plane = canon((-g[0], -g[1], F(1)), -g[0]*K[0] - g[1]*K[1])
    ok = ok and plane in trap.faces and (g[0]**2 + g[1]**2) == F(10, 36)
print('12-V-0 top faces are z = (X - K).(A - K)/3 with A = (0, 1/2), slope sqrt10/6:', ok)
print('A = (0,1/2) is the circumcentre of the plan:', len({(K[0]-A[0])**2 + (K[1]-A[1])**2 for K in [(F(3,2),1),(F(-3,2),1),(F(1,2),-1),(F(-1,2),-1)]}) == 1)
