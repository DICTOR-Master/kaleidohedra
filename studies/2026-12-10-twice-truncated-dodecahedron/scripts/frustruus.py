# DICTO 10 Dec 2026: "I see it as possibly a frustruus or hybrid vacuus or something along those lines". Test of the Frustruus
# reading (Frustruus = the space between two nested solids of different orders, parts = rooms): the cut planes (through a corner's
# three neighbours) of all 20 corners bound an icosahedron I*; core = D ∩ I*; what is the core, and how does D \ core fall apart?
# Are the twice-truncated solid's two removed caps rooms of it? With Claude (Anthropic). Float pilot.
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
p = (1 + 5 ** .5) / 2
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
V = np.array(V) * (p / 2)
hD = ConvexHull(V); eqD = np.unique(np.round(hD.equations, 9), axis=0)
cut = []
for v in V:
    nb = V[np.abs(np.linalg.norm(V - v, axis=1) - 1) < 1e-9]; u = v / np.linalg.norm(v); cut.append(np.r_[u, -(nb[0] @ u)])
cut = np.array(cut)
core = HalfspaceIntersection(np.vstack([eqD, cut]), np.zeros(3)).intersections
core = np.unique(np.round(core, 9), axis=0); hc = ConvexHull(core)
F = {}
for eq, s in zip(hc.equations, hc.simplices): F.setdefault(tuple(np.round(eq, 7)), set()).update(s)
print("core D ∩ I*:", len(hc.vertices), "corners,", len(F), "faces", sorted(len(x) for x in F.values()), "; volume", round(hc.volume, 6), "of D", round(hD.volume, 6))
r = sorted(set(np.round(np.linalg.norm(core[hc.vertices], axis=1), 6))); print("   corner radii:", r)
# I* alone vs D: is I* inside D, or do they cross?
Ist = HalfspaceIntersection(cut, np.zeros(3)).intersections; Ist = np.unique(np.round(Ist, 9), axis=0)
print("I*:", len(Ist), "corners; I* inside D:", bool(np.all(eqD[:, :3] @ Ist.T + eqD[:, 3:4] <= 1e-9)))
# the space D \ core: sample points, label by which cut planes they lie beyond
rng = np.random.default_rng(0); X = rng.uniform(-1.4, 1.4, size=(400000, 3))
inD = np.all(X @ eqD[:, :3].T + eqD[:, 3] <= 0, axis=1); X = X[inD]
beyond = (X @ cut[:, :3].T + cut[:, 3] > 0)
shell = X[beyond.any(1)]; sig = beyond[beyond.any(1)]
pat = {}
for s in sig: k = tuple(np.flatnonzero(s)); pat[k] = pat.get(k, 0) + 1
print("points of D beyond some cut plane, by how many cut planes they are beyond:", {n: sum(c for k, c in pat.items() if len(k) == n) for n in range(1, 5)})
print("=> the 20 corner caps", "OVERLAP (a point beyond 2+ cut planes exists)" if any(len(k) > 1 for k in pat) else "are disjoint")
# the core's faces: sides of its pentagons and of its six-sided faces
for key, vs in F.items():
    pass
kinds = {}
for key, vs in F.items():
    vs = list(vs); n = np.array(key[:3]); c = core[vs].mean(0); u = core[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
    vs.sort(key=lambda i: np.arctan2((core[i] - c) @ w, (core[i] - c) @ u)); Q = core[vs]; k = len(Q)
    s = tuple(np.round([np.linalg.norm(Q[i] - Q[(i + 1) % k]) for i in range(k)], 5)); kinds.setdefault((k, tuple(sorted(set(s)))), 0); kinds[(k, tuple(sorted(set(s))))] += 1
print("core faces:", kinds)
