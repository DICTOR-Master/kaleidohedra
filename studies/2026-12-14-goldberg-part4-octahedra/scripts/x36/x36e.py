# 8-XXXVI: search EVERY plane direction that halves the 11-faced mirror half Y = 16-I ∩ {y >= x} by volume;
# record the face codes of both parts; Goldberg's 8-XXXVI: F8 E16, 2 hex, 2 quad, 4 tri, vertex formula 28.
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
T = [(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)]; P = []
t, cap = 1/3, 1/4
for a in T:
    for b in T:
        if a != b: P.append(tuple(x + t*(y-x) for x,y in zip(a,b)))
    cen = tuple(a[i] + t*(sum(b[i] for b in T if b != a)/3 - a[i]) for i in range(3))
    P.append(tuple(cen[i] + cap*(a[i]-cen[i]) for i in range(3)))
P = np.array(P)
H16 = ConvexHull(P).equations                       # a.x + d <= 0
HY = np.vstack([H16, [[1, -1, 0, 0]]])              # x - y <= 0
def poly(H):
    c = np.array([-1.5, 1.0, 0.5]) if False else None
    # interior point by LP-free trick: average of vertices of Y computed once
    return H
from scipy.optimize import linprog
def cheb(H):
    A = H[:, :3]; b = -H[:, 3]; nrm = np.linalg.norm(A, axis=1)
    r = linprog([0,0,0,-1], A_ub=np.c_[A, nrm], b_ub=b, bounds=[(None,None)]*3+[(0,None)])
    return r.x[:3] if r.success and r.x[3] > 1e-9 else None
def verts(H, ip=None):
    ip = cheb(H)
    if ip is None: return None
    try: return HalfspaceIntersection(H, ip).intersections
    except Exception: return None
VY = verts(HY, np.array([-1.0, 1.0, 0.5]))
ipY = VY.mean(0); volY = ConvexHull(VY).volume
def code(V):
    h = ConvexHull(V); eq = np.round(h.equations, 6)
    planes = {}
    for e in eq: planes[tuple(e)] = 1
    faces = []; degs = np.zeros(len(V), int)
    for e in planes:
        on = np.where(np.abs(V @ np.array(e[:3]) + e[3]) < 1e-6)[0]
        faces.append(len(on)); degs[on] += 1
    Vn = len(V); E = sum(faces)//2
    cnt = [faces.count(k) for k in (6,5,4,3)]
    return len(faces), E, Vn, "".join(map(str, cnt)).lstrip("0") + "-" + "".join(str(int((degs==d).sum())) for d in (4,3)).lstrip("0")
def dedup(V):
    out = []
    for v in V:
        if not any(np.linalg.norm(v-w) < 1e-7 for w in out): out.append(v)
    return np.array(out)
rng = np.random.default_rng(7); hits = {}
for it in range(2500):
    n = rng.normal(size=3); n /= np.linalg.norm(n)
    s = VY @ n; lo, hi = s.min(), s.max()
    for _ in range(30):
        c = (lo+hi)/2
        H = np.vstack([HY, np.r_[n, -c]])
        V = verts(H)
        v = ConvexHull(V).volume if V is not None and len(V) >= 4 else 0
        if v < volY/2: lo = c
        else: hi = c
    A = verts(np.vstack([HY, np.r_[n, -c]]))
    B = verts(np.vstack([HY, np.r_[-n, c]]))
    if A is None or B is None: continue
    A, B = dedup(A), dedup(B)
    ca, cb = code(A), code(B)
    key = (ca[3], cb[3])
    if ca[3] == '2024-28' or cb[3] == '2024-28':
        hits.setdefault(key, []).append(tuple(np.round(n, 3)) + (round(c, 3),))
    else:
        hits.setdefault(key, 0) if False else None
print("parts with 2024-28:", {k: len(v) for k, v in hits.items()})
for k, v in hits.items(): print(k, v[:5])
