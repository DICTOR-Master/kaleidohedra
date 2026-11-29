# Which faces of the five DICTO Heptahedra are congruent to each other? (30 Nov 2026, DICTO "is it possible that any sides of the
# five heptahedra could meet with each other"; with Claude (Anthropic)). All five solids at edge 3 (so the cuts make edges of 1).
# A face = cyclic list of (side length, angle); congruent if equal up to rotation or reversal (1e-9).
import itertools, numpy as np
from scipy.spatial import ConvexHull
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); order = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
def polys(V):
    h = ConvexHull(V); g = {}
    for s, e in zip(h.simplices, h.equations): g.setdefault(tuple(np.round(e, 8)), set()).update(s)
    out = []
    for e, vs in g.items():
        P = V[list(vs)]; c = P.mean(0); n = np.array(e[:3]); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        P = P[np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in P])]
        sig = []
        for i in range(len(P)):
            a, b, d = P[i - 1], P[i], P[(i + 1) % len(P)]
            ang = np.degrees(np.arccos(np.clip((a - b) @ (d - b) / np.linalg.norm(a - b) / np.linalg.norm(d - b), -1, 1)))
            sig.append((round(float(np.linalg.norm(d - b)), 6), round(float(ang), 4)))
        out.append(sig)
    return out
def canon(sig):
    n = len(sig); best = None
    for seq in (sig, [(sig[(i - 1) % n][0], sig[i][1]) for i in range(n)][::-1]):
        for r in range(n):
            c = tuple(seq[r:] + seq[:r]); best = c if best is None or c < best else best
    return best
faces = {}
for nm in order:
    T = np.array(S[nm][0]); H = cut(list(T))
    for sig in polys(H): faces.setdefault(canon(sig), set()).add((nm, len(sig)))
shared = [(k, v) for k, v in faces.items() if len({x[0] for x in v}) > 1]
names = {3: 'triangle', 4: 'quadrilateral', 5: 'pentagon', 6: 'hexagon'}
for k, v in shared:
    print(f"{names[len(k)]} (sides {[s for s, _ in k]}) shared by: {sorted({x[0] for x in v})}")
print(f"distinct face shapes over the five pieces: {len(faces)}; shared between different pieces: {len(shared)}")
print("FINAL ok" if len(faces) > 5 else "FINAL FAIL (face list too short)")
