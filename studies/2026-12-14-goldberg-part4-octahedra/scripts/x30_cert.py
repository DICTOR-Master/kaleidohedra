# 8-XXX certificate: rational frame (x/L, y/sqrt3, z), member z9 = -3/4.
# Purpose: produce the Lean Cert for the column tiling found from Goldberg's drawing and simulate Cert.check exactly.
import sys; sys.path.insert(0, sys.argv[1])
from fractions import Fraction as Fr
import gen_certs as G
F = Fr
corners = [(0,0,-1), (1,0,-1), (0,0,F(-3,4)), (1,0,F(-3,4)), (0,F(1,4),F(-3,4)), (1,F(1,4),F(-3,4)),
           (F(1,12),F(1,2),F(-1,2)), (F(11,12),F(1,2),F(-1,2)), (F(5,12),F(1,2),F(1,2)), (F(7,12),F(1,2),F(1,2)),
           (F(1,2),0,F(3,4)), (F(1,2),F(1,4),F(3,4))]
corners = [tuple(F(v) for v in p) for p in corners]
D = lambda a,b,c: ((a,0,0),(0,b,0),(0,0,c))
h = F(1,2)
mots = [(D(1,1,1),(0,0,0)), (D(1,-1,1),(0,0,0)), (D(1,1,-1),(h,0,0)), (D(1,-1,-1),(h,0,0))]
mots = [(tuple(tuple(F(x) for x in r) for r in A), tuple(F(x) for x in t)) for A,t in mots]
basis = [tuple(F(x) for x in b) for b in [(1,0,0),(0,1,0),(0,F(1,2),F(3,2))]]
c = G.build(corners, mots, basis, reach=int(sys.argv[2]) if len(sys.argv) > 2 else 1)
print("facets", sorted(len(cyc) for nm, cyc in G.facets(corners)))
ok = c.check() if hasattr(c, 'check') else None
print("simulated check:", ok)
print(G.lean("x30", c))
