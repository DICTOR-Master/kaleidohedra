# Pilot for 7-V (type-5 pentagon prisms): A = 60 deg, C = 120 deg, EA = AB, CD = BC (Reinhardt type 5). Frame of the 5 Dec
# study (hexagonal frame): A = 0, E = (1, 0) (scale and rotation fixed), B = R(-60) E, C = (c1, c2) free, D = C + R(-120)(B - C).
# Tiling: the six rotations by 60 degrees about A, lattice spanned by t = (I - R120) C and R60 t (rotations about C).
# Scan the convex domain in (c1, c2) (Euclidean C), check overlaps/volume and the lattice-coordinate extent. With Claude (Anthropic).
import numpy as np, itertools
from shapely.geometry import Polygon
s = 3 ** .5
def rot(t): return np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]])
R60, R120 = rot(np.pi / 3), rot(2 * np.pi / 3)
def pent(C):
    A = np.zeros(2); E = np.array([1., 0]); B = rot(-np.pi / 3) @ E
    D = C + rot(-2 * np.pi / 3) @ (B - C)
    return [A, B, C, D, E]
def convex(P):
    c2d = lambda u, v: u[0] * v[1] - u[1] * v[0]
    cr = [c2d(P[(i + 1) % 5] - P[i], P[(i + 2) % 5] - P[(i + 1) % 5]) for i in range(5)]
    return all(c > 1e-9 for c in cr) or all(c < -1e-9 for c in cr)
good = []; worst = 0; badcount = 0
for c1 in np.linspace(-2, 3, 61):
    for c2 in np.linspace(-3, 2, 61):
        P = pent(np.array([c1, c2]))
        if not convex(P): continue
        poly = Polygon(P)
        if not poly.is_valid or poly.area < 1e-6: continue
        copies = [Polygon([np.linalg.matrix_power(R60, k) @ p for p in P]) for k in range(6)]
        t = (np.eye(2) - R120) @ P[2]; L = np.column_stack([t, R60 @ t])
        det = abs(np.linalg.det(L))
        if abs(6 * poly.area - det) > 1e-9: badcount += 1; continue
        ovl = max(copies[i].intersection(copies[j]).area for i, j in itertools.combinations(range(6), 2))
        if ovl > 1e-9: badcount += 1; continue
        Li = np.linalg.inv(L); ext = np.max(np.abs(np.array([Li @ np.array(p) for c_ in copies for p in c_.exterior.coords])), axis=0)
        worst = max(worst, ext.max()); good.append((c1, c2, ext.max()))
print('convex samples', len(good), 'failing volume/overlap', badcount, 'largest lattice-coordinate extent', round(worst, 4))
ex = sorted(good, key=lambda g: -g[2])[:5]; print('largest extents at', [(round(a, 2), round(b, 2), round(c, 3)) for a, b, c in ex])
