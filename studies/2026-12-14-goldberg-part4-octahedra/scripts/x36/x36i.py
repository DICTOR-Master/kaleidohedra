# Which known quarter of 16-I, seen from which direction, gives Goldberg's drawn outline of 8-XXXVI (upper half of the
# octagon: hexagon T1 T2 R BR BL L)?  Candidates: the quarters Part IV found (125-44, 224-36, 404-28) and others.
import numpy as np
exec(open('x36g.py').read().split("fixed = np.array")[0])
from scipy.spatial import ConvexHull
drawn = np.array([[2260,1310],[2570,1310],[2737,1470],[2740,1650],[2100,1650],[2100,1472]], float)
def outline(Q):
    h = ConvexHull(Q); V = Q[h.vertices]; keep = []
    for i in range(len(V)):
        a, b, c = V[i-1], V[i], V[(i+1) % len(V)]; u, w = b-a, c-b
        if abs(u[0]*w[1]-u[1]*w[0]) / (np.linalg.norm(u)*np.linalg.norm(w)+1e-12) > 0.02: keep.append(b)
    return np.array(keep)
def match(V, d):
    if len(V) != len(d): return 1e9
    best = 1e9
    for k in range(len(V)):
        for fl in (1, -1):
            W = np.roll(V[::fl], k, 0); A = W - W.mean(0); B = d - d.mean(0)
            s = np.sqrt((B**2).sum() / (A**2).sum()); A = A*s
            U, S, Vt = np.linalg.svd(A.T @ B); Rm = U @ Vt
            if np.linalg.det(Rm) < 0: continue
            best = min(best, np.sqrt(((A @ Rm - B)**2).sum(1).mean()))
    return best
cands = {
 '125-44 (x>=0, y<=0)': [[-1,0,0,0],[0,1,0,0]],
 '224-36 (x>=0, y<=-z)': [[-1,0,0,0],[0,1,1,0]],
 '404-28 (y>=z, y>=-z)': [[0,-1,1,0],[0,-1,-1,0]],
 'mirror half y>=x': [[1,-1,0,0]],
 '11-faced x>=0': [[-1,0,0,0]],
}
for name, extra in cands.items():
    V = dedup(verts(np.vstack([H16, np.array(extra, float)])))
    res = []
    for th in np.linspace(0, np.pi, 73):
        for ph in np.linspace(0, 2*np.pi, 145):
            v = np.array([np.sin(th)*np.cos(ph), np.sin(th)*np.sin(ph), np.cos(th)])
            e1 = np.cross(v, [0.31, 0.52, 0.79]); e1 /= np.linalg.norm(e1); e2 = np.cross(v, e1)
            sc = match(outline(np.stack([V @ e1, V @ e2], 1)), drawn)
            if sc < 1e8: res.append((round(sc, 1), tuple(np.round(v, 2))))
    res.sort(); print(name, code(V), "best:", res[:3])
