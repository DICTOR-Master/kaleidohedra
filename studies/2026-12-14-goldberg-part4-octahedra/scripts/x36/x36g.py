# 8-XXXVI as drawn: hull of the eight drawn 16-I corners and A1 = (a, a, w), A2 = (-a, -a, w) (mirror pair on x = y).
# Find (a, w) giving Goldberg's F8 E16 2024-28 and a quarter of 16-I (volume 16 of 64), inside 16-I.
import numpy as np
exec(open('x36f.py').read().split("rng = np.random")[0].replace('import sys\n','import sys; sys.argv=["","Y"]\n').split('Vc = verts')[0])
fixed = np.array([(1,3,1),(-1,3,-1),(-3,1,-1),(-3,-1,1),(2,2,2),(1,1,3),(-1,-1,3),(-2,-2,2)], float)
print("hull of the eight:", code(fixed), "vol", round(ConvexHull(fixed).volume, 4))
inside = lambda p: np.all(H16[:, :3] @ p + H16[:, 3] <= 1e-9)
best = []
for a in np.linspace(0.0, 3.0, 61):
    for w in np.linspace(-3.0, 3.0, 121):
        A1 = np.array([a, a, w]); A2 = np.array([-a, -a, w])
        if not (inside(A1) and inside(A2)): continue
        V = np.vstack([fixed, A1, A2])
        try: cd = code(V); vol = ConvexHull(V).volume
        except Exception: continue
        if cd[3] == '2024-28': best.append((abs(vol-16), round(a,3), round(w,3), round(vol,3)))
best.sort(); print("2024-28 hits (|vol-16|, a, w, vol):", len(best), best[:8])
