# Face shapes of DICTO's octet heptahedron (the one 7-faced piece of enum). With Claude (Anthropic).
import json, itertools, numpy as np
from scipy.spatial import ConvexHull
r = [x for x in json.load(open('enum.json')) if x['faces'] == 7][0]
pts = np.array(sorted({tuple(p) for c in r['cells'] for p in c}), float) / 2 ** .5   # edge 1
h = ConvexHull(pts); F = {}
for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 7)), set()).update(s)
for key, vs in sorted(F.items(), key=lambda kv: len(kv[1])):
    V = pts[list(vs)]; n = np.array(key[:3]); c = V.mean(0); u = V[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
    V = V[np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in V])]
    sides = [np.linalg.norm(V[i] - V[(i + 1) % len(V)]) for i in range(len(V))]
    # merge collinear corners
    keep = [i for i in range(len(V)) if np.linalg.norm(np.cross(V[i] - V[i - 1], V[(i + 1) % len(V)] - V[i])) > 1e-9]
    W = V[keep]; s2 = [round(float(np.linalg.norm(W[i] - W[(i + 1) % len(W)])), 4) for i in range(len(W))]
    print(f"face: {len(W)} corners, sides {s2}, area {0.5*np.linalg.norm(sum(np.cross(W[i], W[(i+1)%len(W)]) for i in range(len(W)))):.4f} (unit triangle {3**.5/4:.4f})")
print("corners", len(h.vertices), "volume", round(h.volume, 6), "= 11 unit tetrahedra:", round(h.volume / (2 ** .5 / 12), 6))
