import numpy as np, itertools
exec(open('x36g.py').read().split("fixed = np.array")[0])
inside = lambda p: np.all(H16[:, :3] @ p + H16[:, 3] <= 1e-9)
L, T1, T2, R = map(np.array, [(1.,3,1),(-1.,3,-1),(-3.,1,-1),(-3.,-1,1)])
hits = []
for b in np.linspace(1, 2, 11):
  for m in np.linspace(-3, 3, 25):
    for a in np.linspace(1.2, 2.2, 21):
      for w in np.linspace(-3, 3, 25):
        pts = [np.array(p) for p in [(2,2,b),(-2,-2,b),(1,1,m),(-1,-1,m),(a,a,w),(-a,-a,w)]]
        if not all(inside(p) for p in pts): continue
        V = np.vstack([L,T1,T2,R]+pts)
        try: cd = code(dedup(V)); vol = ConvexHull(V).volume
        except Exception: continue
        if cd[3] == '2024-28': hits.append((round(abs(vol-16),3), round(b,2), round(m,2), round(a,2), round(w,2), round(vol,3)))
hits.sort(); print(len(hits), hits[:10])
