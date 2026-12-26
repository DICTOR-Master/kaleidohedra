# Does another member of the 16-I construction (truncation t, cap height) make the drawn halving an 8-faced 2024-28?
import numpy as np
src = open('x36f.py').read().split("rng = np.random")[0].split('Vc = verts')[0].replace('import sys\n','import sys; sys.argv=["","Y"]\n')
exec(src)
def run(t, cap):
    T = [(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)]; P = []
    for a in T:
        for b in T:
            if a != b: P.append(tuple(x + t*(y-x) for x,y in zip(a,b)))
        cen = tuple(a[i] + t*(sum(b[i] for b in T if b != a)/3 - a[i]) for i in range(3))
        P.append(tuple(cen[i] + cap*(a[i]-cen[i]) for i in range(3)))
    P = np.array(P); H = ConvexHull(P).equations; HYl = np.vstack([H, [[1,-1,0,0]]])
    VYl = dedup(verts(HYl)); vY = ConvexHull(VYl).volume
    T1 = np.array([-3+6*t*(1)-0, 0, 0])  # placeholder
    # T1, T2: the truncation vertices on the edge (-3,3,-3)-(3,3,3) and (-3,3,-3)-(-3,-3,3)
    c0 = np.array([-3,3,-3.]); T1 = c0 + t*(np.array([3,3,3.])-c0); T2 = c0 + t*(np.array([-3,-3,3.])-c0)
    out = []
    for ang in np.linspace(0.02, np.pi-0.02, 300):
        n = np.array([-np.cos(ang), np.cos(ang), np.sin(ang)])   # normal of a plane through T1 T2 (direction (1,1,0))
        c = n @ T1
        A = verts(np.vstack([HYl, np.r_[-n, c]]))
        if A is None: continue
        A = dedup(A); v = ConvexHull(A).volume
        out.append((abs(v - vY/2), code(A), round(ang,3)))
    out.sort(key=lambda r: r[0]); return out[0], vY
for t in [1/3, 0.3, 0.25]:
    for cap in [0.0, 0.1, 0.2, 0.25, 0.3, 0.4, 0.5]:
        best, vY = run(t, cap)
        print("t=%.3f cap=%.2f  halving piece code %s (vol err %.3f)" % (t, cap, best[1], best[0]))
