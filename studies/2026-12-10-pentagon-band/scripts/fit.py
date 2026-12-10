# DICTO's build (10 Dec 2026): "six pentagons meet as two sets of three from a regular dodecahedron exactly mirroring each other,
# there is a central band of alternating squares and hexagons" (3 squares, 3 regular hexagons; with straight pieces the build
# would be all regular faces; his model's triangle pieces twist). With Claude (Anthropic). Pilot, float.
# Question: does the rim of a three-pentagon dodecahedron cap (edge 1) match exactly the top rim of the band of vertical
# regular squares and hexagons (edge 1, three-fold symmetry, mirror in the middle plane)?
import numpy as np, itertools
p = (1 + 5 ** .5) / 2
# regular dodecahedron, edge 2/phi in these coordinates -> scale to edge 1
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
V = np.array(V) * (p / 2)                      # edge 1
E = [(i, j) for i, j in itertools.combinations(range(20), 2) if abs(np.linalg.norm(V[i] - V[j]) - 1) < 1e-9]
top = V[np.argmax(V @ np.array([1, 1, 1]))]     # a vertex on the 3-fold axis (1,1,1)
ax = top / np.linalg.norm(top)
nb = [j for i, j in E if np.allclose(V[i], top)] + [i for i, j in E if np.allclose(V[j], top)]
# the cap: pentagons containing `top`; rim = their vertices except `top`
faces = []
for a, b in itertools.combinations(nb, 2):
    # pentagon through top, a, b: vertices within the plane of top, V[a], V[b]
    n = np.cross(V[a] - top, V[b] - top); n /= np.linalg.norm(n)
    F = [k for k in range(20) if abs((V[k] - top) @ n) < 1e-9]
    if len(F) == 5: faces.append(F)
rim = sorted({k for F in faces for k in F if not np.allclose(V[k], top)})
h = lambda X: X @ ax
R = V[rim]; c = R.mean(0)
def plan(X):
    u = np.cross(ax, [1, 0, 0]); u /= np.linalg.norm(u); w = np.cross(ax, u)
    return np.array([[(x - c) @ u, (x - c) @ w, (x - c) @ ax] for x in X])
cap = plan(R)
print("cap rim: 9 vertices; heights (relative):", sorted(np.round(cap[:, 2] - cap[:, 2].min(), 6)), "radii:", sorted(np.round(np.hypot(cap[:, 0], cap[:, 1]), 6)))
# the band: vertical regular squares (edge 1) and hexagons (edge 1, two vertical edges), plan = equiangular hexagon, sides 1, sqrt3
s3 = 3 ** .5
# plan hexagon corners (vertical edges of the band), sides alternate 1 (square) and sqrt3 (hexagon), all angles 120 degrees
pts = [np.zeros(2)]; d = np.array([1.0, 0]); L = [1, s3] * 3
for k in range(6):
    pts.append(pts[-1] + L[k] * d); th = np.pi / 3; d = np.array([d[0] * np.cos(th) - d[1] * np.sin(th), d[0] * np.sin(th) + d[1] * np.cos(th)])
pts = np.array(pts[:6]); pts -= pts.mean(0)
band = []
for k in range(6):
    a, b = pts[k], pts[(k + 1) % 6]
    band += [[*a, .5], [*b, .5]]
    if L[k] > 1.5: m = (a + b) / 2; band.append([*m, 1.0])   # hexagon tip
band = np.unique(np.round(np.array(band), 9), axis=0)
print("band rim: ", len(band), "vertices; heights:", sorted(np.round(band[:, 2] - band[:, 2].min(), 6)), "radii:", sorted(np.round(np.hypot(band[:, 0], band[:, 1]), 6)))
same_h = np.allclose(sorted(cap[:, 2] - cap[:, 2].min()), sorted(band[:, 2] - band[:, 2].min()), atol=1e-6)
same_r = np.allclose(sorted(np.hypot(cap[:, 0], cap[:, 1])), sorted(np.hypot(band[:, 0], band[:, 1])), atol=1e-6)
print("rims congruent in heights:", same_h, "; in radii:", same_r)
