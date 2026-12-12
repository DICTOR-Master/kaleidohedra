# Pilot for 7-III (type-3 pentagon prisms): normal form, tiling check and lattice-coordinate extent over the family (float).
# Type 3: A = C = D = 120 deg, EA = AB, CD = BC + DE. Frame of the 5 Dec study (C = 0, D = (c+e, 0), B = (-c, c), E = (c+e, e),
# hexagonal frame) with c + e = 1, carried to Euclidean coordinates and moved so that A = 0. Tiling: the three rotations by
# 120 degrees about A; lattice from the rotations about C and D: (I - R)(C - A), (I - R)(D - A). With Claude (Anthropic).
import numpy as np, itertools
from shapely.geometry import Polygon
s = 3 ** .5
def pent(e):
    c = 1 - e
    F = {'B': (-c, c), 'C': (0, 0), 'D': (1, 0), 'E': (1, e)}
    eu = lambda p: np.array([p[0] + p[1] / 2, s * p[1] / 2])
    P = {k: eu(v) for k, v in F.items()}
    B, E = P['B'], P['E']; m = (B + E) / 2; w = (E - B) / 2
    A = m + np.array([-w[1], w[0]]) / s          # apex of the 120-degree isosceles triangle (outside: check orientation)
    P['A'] = A
    return [P[k] - A for k in 'ABCDE']
R = np.array([[-.5, -s / 2], [s / 2, -.5]])
for e in (0.02, 0.1, 0.3, 0.5, 0.7, 0.9, 0.98):
    Pts = pent(e); A, B, C, D, E = Pts
    poly = Polygon(Pts)
    ang = lambda p, q, r: np.degrees(np.arccos(np.dot(p - q, r - q) / np.linalg.norm(p - q) / np.linalg.norm(r - q)))
    angles = [ang(Pts[i - 1], Pts[i], Pts[(i + 1) % 5]) for i in range(5)]
    copies = [Polygon([R @ R @ p if k == 2 else (R @ p if k == 1 else p) for p in Pts]) for k in range(3)]
    I2 = np.eye(2); L = np.column_stack([(I2 - R) @ C, (I2 - R) @ D])
    det = abs(np.linalg.det(L)); area = poly.area
    ovl = max(copies[i].intersection(copies[j]).area for i, j in itertools.combinations(range(3), 2))
    near = 0; bad = 0
    for x in itertools.product(range(-4, 5), repeat=2):
        t = L @ np.array(x)
        for i in range(3):
            for j in range(3):
                if x == (0, 0) and i == j: continue
                a = copies[i].intersection(Polygon([p + t for p in copies[j].exterior.coords[:-1]])).area
                if a > 1e-9: bad += 1
    Li = np.linalg.inv(L); ext = np.max(np.abs(np.array([Li @ p for c_ in copies for p in c_.exterior.coords])), axis=0)
    print(f'e={e}: angles {np.round(angles, 2)}; 3*area {3 * area:.6f} vs |det L| {det:.6f}; max overlap {ovl:.2e}; '
          f'overlaps with translates {bad}; lattice-coordinate extent {np.round(ext, 3)}')
