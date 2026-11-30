# Is the tetrahedron body (four cut face pyramids of the regular tetrahedron) the Voronoi cell of diamond? (1 Dec 2026, referee lead;
# with Claude (Anthropic)). Compare: face counts by sides, vertex radii / max, volume / (max radius)^3, after scaling.
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
def faces(P):
    h = ConvexHull(P); F = {}
    for s, e in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(e, 7)), set()).update(s)
    return h, sorted(len(v) for v in F.values())
def inv(P):
    P = np.array(P); c = P.mean(0); P = P - c; h, f = faces(P); V = P[h.vertices]; r = np.linalg.norm(V, axis=1); R = r.max()
    return f, np.round(np.sort(r / R), 6), round(h.volume / R ** 3, 6), V / R
body = np.vstack([cut(T) for T in solids()['tetrahedron']])
fb, rb, vb, Vb = inv(body)
pts = []
for p in itertools.product(range(-2, 3), repeat=3):
    for b in (np.zeros(3), np.array([1, 1, 1]) / 4):
        q = (np.array(p) + b)
        for f in (np.zeros(3), np.array([0, .5, .5]), np.array([.5, 0, .5]), np.array([.5, .5, 0])):
            x = q + f
            if 0 < np.linalg.norm(x) < 1.2: pts.append(x)
pts = np.unique(np.round(pts, 9), axis=0)
H = np.array([np.r_[x, -x @ x / 2] for x in pts])
cell = HalfspaceIntersection(H, np.zeros(3)).intersections
cell = np.unique(np.round(cell, 9), axis=0)
fd, rd, vd, Vd = inv(cell)
print("T body   faces", fb, "radii", rb, "vol/R^3", vb)
print("diamond  faces", fd, "radii", rd, "vol/R^3", vd)
# congruence: try rotations taking a hexagon-centre direction set onto the other (tetrahedral frames, both chiralities)
def frame(V):
    r = np.linalg.norm(V, axis=1); far = V[np.isclose(r, r.max())]
    return far
same = fb == fd and np.allclose(rb, rd, atol=1e-5) and abs(vb - vd) < 1e-5
print("SAME SHAPE (invariants)" if same else "DIFFERENT")
print("FINAL ok" if same else "FINAL FAIL (shapes differ)")
