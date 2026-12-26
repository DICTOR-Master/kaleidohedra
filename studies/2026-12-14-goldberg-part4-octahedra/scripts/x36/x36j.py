# 8-XXXVI: Y = 16-I ∩ {y >= x}; back cut by a plane through the edge T1 T2 = (-1,3,-1)(-3,1,-1), invariant under Y's
# mirror (x,y,z) -> (-y,-x,z): q z + p (y - x) >= 4p - q  (passes T1: p(4) + q(-1)).  Find the volume halving; codes.
import numpy as np
from fractions import Fraction as Fr
exec(open('x36g.py').read().split("fixed = np.array")[0])
volY = ConvexHull(VY).volume; print("vol Y", round(volY, 6))
def piece(p, q):
    c = 4*p - q
    A = verts(np.vstack([HY, [[p, -p, -q, c]]]))          # -(p(y-x) + q z) + c <= 0  i.e. p(y-x)+qz >= c
    B = verts(np.vstack([HY, [[-p, p, q, -c]]]))
    return (dedup(A) if A is not None else None), (dedup(B) if B is not None else None)
rows = []
for ang in np.linspace(0.01, np.pi - 0.01, 400):
    p, q = np.cos(ang), np.sin(ang)
    A, B = piece(p, q)
    if A is None or B is None or len(A) < 4 or len(B) < 4: continue
    rows.append((ang, ConvexHull(A).volume, code(A), code(B)))
for r in rows[::25]: print(round(r[0], 3), round(r[1], 3), r[2], r[3])
# bisection for volume 16
f = lambda ang: ConvexHull(piece(np.cos(ang), np.sin(ang))[0]).volume - volY/2
lo, hi = None, None
for i in range(len(rows)-1):
    if (rows[i][1] - volY/2) * (rows[i+1][1] - volY/2) <= 0: lo, hi = rows[i][0], rows[i+1][0]; break
for _ in range(60):
    mid = (lo+hi)/2
    if f(lo)*f(mid) <= 0: hi = mid
    else: lo = mid
p, q = np.cos(lo), np.sin(lo); A, B = piece(p, q)
print("HALVING: ang", lo, "p/q", p/q, "front part", code(A), "back part", code(B), "vols", ConvexHull(A).volume, ConvexHull(B).volume)
print("front corners:", np.round(A, 4).tolist())
print("back corners:", np.round(B, 4).tolist())
