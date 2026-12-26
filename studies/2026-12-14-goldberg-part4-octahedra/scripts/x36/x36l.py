# 8-XXXVI read from the hidden lines: Y ∩ {z >= -1} (back face in z = -1 through T1, T2, (1,1,-1), (-1,-1,-1)).
import numpy as np
src = open('x36f.py').read().split("rng = np.random")[0].split('Vc = verts')[0].replace('import sys\n','import sys; sys.argv=["","Y"]\n')
exec(src)
def build(t, cap):
    T = [(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)]; P = []
    for a in T:
        for b in T:
            if a != b: P.append(tuple(x + t*(y-x) for x,y in zip(a,b)))
        cen = tuple(a[i] + t*(sum(b[i] for b in T if b != a)/3 - a[i]) for i in range(3))
        P.append(tuple(cen[i] + cap*(a[i]-cen[i]) for i in range(3)))
    return np.array(P)
for t, cap in [(1/3, 1/4), (1/3, 0.5), (1/3, 0.1)]:
    P = build(t, cap); H = ConvexHull(P).equations; v16 = ConvexHull(P).volume
    z0 = -3 + 6*t                                  # height of T1, T2
    A = dedup(verts(np.vstack([H, [[1,-1,0,0]], [[0,0,-1, z0]]])))   # x - y <= 0, -z + z0 <= 0
    print("t=%.3f cap=%.2f  Y ∩ {z >= %.2f}: %s  volume fraction of 16-I %.4f" % (t, cap, z0, code(A), ConvexHull(A).volume / v16))
    print("   corners:", np.round(A, 3).tolist())
