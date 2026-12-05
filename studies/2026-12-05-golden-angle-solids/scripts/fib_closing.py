# Fibonacci chains that close (DICTO 5 Dec "2 ok"): turn 2 pi F(n-2)/F(n) (5/13, 8/21, ..., 55/144) closes after F(n) steps, so each
# chain has a finite count of pieces per turn-period, as the dodecahedron has its 120; the golden angle is their limit. With Claude
# (Anthropic). Double precision. Piece = Voronoi cell of the helix points capped outside (R 1.3), rise 0.6, as the golden heptahedral wedge.
# Reported per chain: faces, neighbour steps, volume, and the distance of its corner set from the golden piece's (after centring).
import sys, json, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI); H = 0.6; R = 1.3; M = 40
def piece(a):
    ks = np.arange(-M, M + 1); p = np.array([1.0, 0, 0]); hs = []; lab = []
    for k in ks:
        if k == 0: continue
        q = np.array([np.cos(k * a), np.sin(k * a), k * H]); hs.append(np.r_[q - p, -(q @ q - p @ p) / 2]); lab.append(int(k))
    hs.append(np.r_[1.0, 0, 0, -R]); lab.append('cap'); hs = np.array(hs)
    V = HalfspaceIntersection(hs, np.array([0.99, 0, 0])).intersections; hull = ConvexHull(V)
    F = [lab[i] for i, eq in enumerate(hs) if (np.abs(V @ eq[:3] + eq[3]) < 1e-9 * max(1, np.linalg.norm(eq[:3]))).sum() >= 3]
    return V[hull.vertices], F, hull.volume
fib = [1, 1]
while len(fib) < 14: fib.append(fib[-1] + fib[-2])
Vg, Fg, volg = piece(GA)
rows = [{'chain': 'golden angle', 'turn_deg': float(np.degrees(GA)), 'faces': len(Fg), 'neighbours': sorted(k for k in Fg if k != 'cap'), 'volume': volg}]
for n in range(7, 13):
    a = 2 * np.pi * fib[n - 2] / fib[n]; V, F, vol = piece(a)
    dist = max(min(np.linalg.norm(Vg - v, axis=1)) for v in V) if len(V) == len(Vg) else None
    rows.append({'chain': f'{fib[n-2]}/{fib[n]} turn (closes after {fib[n]} steps)', 'turn_deg': float(np.degrees(a)), 'faces': len(F),
                 'neighbours': sorted(k for k in F if k != 'cap'), 'volume': vol, 'max_corner_distance_from_golden': dist})
for r in rows: print(r)
json.dump(rows, open(sys.argv[1], 'w'), indent=1)
print('FINAL ok' if len(rows) == 7 else 'FINAL FAIL')
