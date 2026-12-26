# Which view of Part IV's 16-I (and of variants) gives Goldberg's drawn outline on p. 335?
# Drawn outline (page px): top side 310, diagonal sides 226 at 45 deg, vertical sides ~330 (octagon; lower half dashed).
import numpy as np, itertools, sys
from scipy.spatial import ConvexHull
sys.path.insert(0, '.')
from fractions import Fraction as F
def sixteen(t, cap):
    T = [(3,3,3),(3,-3,-3),(-3,3,-3),(-3,-3,3)]; P = []
    for a in T:
        for b in T:
            if a != b: P.append(tuple(x + t*(y-x) for x,y in zip(a,b)))
        cen = tuple(a[i] + t*(sum(b[i] for b in T if b != a)/3 - a[i]) for i in range(3))
        P.append(tuple(cen[i] + cap*(a[i]-cen[i]) for i in range(3)))
    return np.array(P, float)
drawn = np.array([[2260,1310],[2570,1310],[2737,1470],[2737,1800],[2585,1955],[2265,1955],[2103,1800],[2100,1472]], float)
def sig(Q):
    Q = Q - Q.mean(0); h = ConvexHull(Q); V = Q[h.vertices]
    # merge nearly collinear vertices
    keep = []
    n = len(V)
    for i in range(n):
        a, b, c = V[i-1], V[i], V[(i+1)%n]
        u, w = b-a, c-b; cr = abs(u[0]*w[1]-u[1]*w[0]) / (np.linalg.norm(b-a)*np.linalg.norm(c-b) + 1e-12)
        if cr > 0.02: keep.append(b)
    return np.array(keep)
def score(V):
    if len(V) != 8: return 1e9
    d = sig(drawn); best = 1e9
    s = np.sqrt(np.abs(np.linalg.det(np.cov(d.T)))) ** .5 / np.sqrt(np.abs(np.linalg.det(np.cov(V.T)))) ** .5
    for k in range(8):
        for flip in (1, -1):
            W = np.roll(V[::flip], k, axis=0) * s
            # best rotation (Procrustes) of W onto d
            A = W - W.mean(0); B = d - d.mean(0)
            U, S, Vt = np.linalg.svd(A.T @ B); R = U @ Vt
            if np.linalg.det(R) < 0: continue
            best = min(best, np.sqrt(((A @ R - B) ** 2).sum(1).mean()))
    return best
for t, cap in [(1/3, 1/4), (1/4, 1/4), (1/4, 1/3), (0.27, 0.25)]:
    P = sixteen(t, cap); res = []
    for th in np.linspace(0, np.pi, 91):
        for ph in np.linspace(0, np.pi, 91):
            v = np.array([np.sin(th)*np.cos(ph), np.sin(th)*np.sin(ph), np.cos(th)])
            e1 = np.cross(v, [0.3, 0.5, 0.7]); e1 /= np.linalg.norm(e1); e2 = np.cross(v, e1)
            Q = np.stack([P @ e1, P @ e2], 1); V = sig(Q)
            sc = score(V)
            if sc < 1e8: res.append((sc, tuple(np.round(v, 3))))
    res.sort(); print("t=%.3f cap=%.3f best views:" % (t, cap), res[:4])

# --- labelled view along z of the half x >= 0 (Part IV's 11-faced half), mapped onto the drawing
print("\nLABELLED VIEW along z, t=1/3 cap=1/4")
P = sixteen(1/3, 1/4)
Q2 = P[:, :2]                     # project along z: (x, y)
V = sig(Q2); d = sig(drawn)
s = np.sqrt(np.abs(np.linalg.det(np.cov(d.T)))) ** .5 / np.sqrt(np.abs(np.linalg.det(np.cov(V.T)))) ** .5
best = None
for k in range(8):
    for flip in (1, -1):
        W = np.roll(V[::flip], k, axis=0) * s
        A = W - W.mean(0); B = d - d.mean(0)
        U, S, Vt = np.linalg.svd(A.T @ B); R = U @ Vt
        if np.linalg.det(R) < 0: continue
        e = np.sqrt(((A @ R - B) ** 2).sum(1).mean())
        if best is None or e < best[0]: best = (e, R, W.mean(0), V.mean(0))
e, R, Wm, Vm = best
def img(p2): return (np.asarray(p2) - Vm) * s @ R + d.mean(0)
print("rms", round(e, 2), "scale px/unit", round(s, 1))
for p in P:
    print(tuple(np.round(p, 3)), "->", tuple(np.round(img(p[:2]), 0)))
for p in [(0,0,0),(1,0,0),(0,1,0),(3,0,0),(0,3,0)]:
    print("axis point", p, "->", tuple(np.round(img(np.array(p[:2], float)), 0)))
