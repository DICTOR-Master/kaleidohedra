# 8-XXXVI from the drawing: Y = 16-I ∩ {y >= x} (the 11-faced mirror half); second cut invariant under Y's mirror
# (x,y,z) -> (-y,-x,z), through the drawn corners L = (1,3,1) and R = (-3,-1,1): lam (x - y) + z = 1 - 2 lam.
import sys; sys.path.insert(0, '.')
from fractions import Fraction as F
exec(open('x36a.py').read().split("for t, cap in")[0])
import numpy as np
from scipy.spatial import ConvexHull
S = sixteen(F(1,3), F(1,4)); Y = clip(S, (1,-1,0), 0)
print("Y:", describe(Y), "vol", ConvexHull(np.array(Y, float)).volume, "16-I vol", ConvexHull(np.array(S, float)).volume)
def parts(lam):
    lam = F(lam)
    n = (lam, -lam, F(1)); c = 1 - 2*lam
    A = clip(Y, n, c); B = clip(Y, tuple(-x for x in n), -c)
    return A, B
for lam in [F(k, 8) for k in range(-16, 17)]:
    A, B = parts(lam)
    if len(A) < 4 or len(B) < 4: continue
    va = ConvexHull(np.array(A, float)).volume; vb = ConvexHull(np.array(B, float)).volume
    print("lam", lam, "A", describe(A), round(va, 4), " B", describe(B), round(vb, 4))
