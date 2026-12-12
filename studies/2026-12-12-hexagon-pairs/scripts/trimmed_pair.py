# DICTO 12 Dec 2026: the six-ball pair with "the two sticking out tetrahedra removed" (each piece's point cut off through the
# middle balls of its three long edges = the tetrahedron cut at all four corners at 1/3). Pilot (float 1e-9): is the union
# convex, what are its faces, is it centrally symmetric. All five pieces. With Claude (Anthropic).
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
exec(open(sys.argv[1]).read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids()
def trunc(T):
    T = [np.array(t) for t in T]; return np.array([2 / 3 * T[i] + 1 / 3 * T[j] for i in range(4) for j in range(4) if i != j])
def faces(V):
    h = ConvexHull(V); g = {}
    for s, e in zip(h.simplices, h.equations): g.setdefault(tuple(np.round(e, 7)), set()).update(s)
    out = []
    for e, vs in g.items():
        P = V[list(vs)]; c = P.mean(0); n = np.array(e[:3]); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        P = P[np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in P])]
        # drop straight-angle vertices
        keep = [P[i] for i in range(len(P)) if np.linalg.norm(np.cross(P[i] - P[i - 1], P[(i + 1) % len(P)] - P[i])) > 1e-7 * np.linalg.norm(P[i] - P[i - 1]) * np.linalg.norm(P[(i + 1) % len(P)] - P[i])]
        if len(keep) >= 3: out.append(np.array(keep))
    return out
ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    T = np.array(S[nm][0]); O, X, Y, Z = T; X, Y, Z = X - O, Y - O, Z - O
    A = trunc([np.zeros(3), X, Y, Z]); m = (X + Y) / 3; B = 2 * m - A
    U = []
    for q in np.vstack([A, B]):                       # merge near-duplicates by distance (rounding can split them)
        if not any(np.linalg.norm(q - r) < 1e-7 for r in U): U.append(q)
    U = np.array(U)
    vA = ConvexHull(A).volume; hu = ConvexHull(U); convex = abs(hu.volume / (2 * vA) - 1) < 1e-7  # float hull; exact reason in README
    Fs = faces(U); kinds = sorted(len(f) for f in Fs)
    cs = all(np.min(np.linalg.norm(U - (2 * m - p), axis=1)) < 1e-8 for p in U)
    tri = [f for f in Fs if len(f) == 3]
    tri_info = [round(float(np.linalg.norm(f.mean(0) - m)), 4) for f in tri]
    nverts = len(np.unique(np.round(np.vstack(Fs), 8), axis=0))
    print(f"{nm}: hull/union {hu.volume / (2 * vA):.12f}; convex {convex}; faces {kinds} ({len(Fs)} faces, {nverts} corners); centrally symmetric {cs}")
    ok &= convex and cs
print('FINAL ok' if ok else 'FINAL fail')
