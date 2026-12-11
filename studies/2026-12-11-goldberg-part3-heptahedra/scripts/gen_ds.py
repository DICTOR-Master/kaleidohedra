# 7-XIV-0, the diamond-seven: 6-XX and its mirror in y = 0. The 8 motions of the 6-XX certificate (HexaXX.lean) pair
# up (copy 0 = copy 1 after the mirror, 3 = 2, 4 = 5, 6 = 7, up to lattice vectors), so 4 copies of the diamond-seven tile.
import itertools
from fractions import Fraction as F
ref = [(-1,0,0),(1,0,0),(0,1,1),(0,F(1,2),0),(0,-1,1),(0,F(-1,2),0)]
ref = [tuple(F(x) for x in p) for p in ref]
mots = [(((1,0,0),(0,1,0),(0,0,1)),(0,0,0)), (((1,0,0),(0,1,0),(0,0,-1)),(1,1,1)),
        (((0,0,-1),(0,1,0),(1,0,0)),(2,1,0)), (((0,0,1),(0,1,0),(-1,0,0)),(0,1,0))]
basis = [(-1,-1,1),(-2,0,0),(-1,-1,-1)]
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
H = []
for a, b, c in itertools.combinations(ref, 3):
    n = cross(sub(b, a), sub(c, a))
    if not any(n): continue
    l = dot(n, a); vals = [dot(n, v) for v in ref]
    if all(x <= l for x in vals): h = (n, l)
    elif all(x >= l for x in vals): h = (tuple(-x for x in n), -l)
    else: continue
    H.append(h)
PFX = 'ds7'; OUT = '/tmp/ds7cert.lean'
exec(open(__file__.replace('gen_ds.py', 'gencert_core.py')).read())
