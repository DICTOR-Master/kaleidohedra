# DICTO 26 Dec: "two pieces together top and bottom are half". Fit the full drawn octagon to every kind of 11-faced half
# of 16-I from every direction: the family cut through the 2-fold axis z at angle alpha (227-610; 2036-66 at 0, 1207-58 at 45),
# and the 1127-55 half (plane found from special points).
import numpy as np, itertools
exec(open('x36i.py').read().split("cands = {")[0])
oct8 = np.array([[2260,1310],[2570,1310],[2737,1470],[2740,1798],[2582,1960],[2267,1960],[2095,1806],[2100,1472]], float)
def bestfit(V):
    res = []
    for th in np.linspace(0, np.pi, 61):
        for ph in np.linspace(0, 2*np.pi, 121):
            v = np.array([np.sin(th)*np.cos(ph), np.sin(th)*np.sin(ph), np.cos(th)])
            e1 = np.cross(v, [0.31, 0.52, 0.79]); e1 /= np.linalg.norm(e1); e2 = np.cross(v, e1)
            sc = match(outline(np.stack([V @ e1, V @ e2], 1)), oct8)
            if sc < 1e8: res.append((round(sc, 1), tuple(np.round(v, 2))))
    res.sort(); return res[0] if res else None
for deg in range(0, 91, 5):
    a = np.radians(deg); n = np.array([np.sin(a), -np.cos(a), 0.0])
    V = dedup(verts(np.vstack([H16, np.r_[n, 0]])))
    print("half through z at alpha %2d deg" % deg, code(V)[3], "best fit", bestfit(V))
# 1127-55: search special-point planes of 16-I for it
V0 = dedup(verts(H16))
for a, b, c in itertools.combinations(range(len(V0)), 3):
    n = np.cross(V0[b]-V0[a], V0[c]-V0[a]); nn = np.linalg.norm(n)
    if nn < 1e-9: continue
    n = n/nn; d = -n @ V0[a]
    for sg in (1, -1):
        A = verts(np.vstack([H16, sg*np.r_[n, d]]))
        if A is None: continue
        A = dedup(A)
        if len(A) >= 4 and abs(ConvexHull(A).volume - 32) < 1e-6 and code(A)[3] not in ("2036-66", "1207-58", "227-610"):
            print("half", code(A)[3], "plane", np.round(sg*np.r_[n, d], 3), "best fit", bestfit(A))
