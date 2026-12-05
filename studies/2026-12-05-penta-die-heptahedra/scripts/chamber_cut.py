# The Penta-die's 120 smallest mirror pieces, with corners cut, and the edge-closure test (DICTO 5 Dec 2026: "I wonder if it was 120
# pieces for the Penta-die with cut corners if it might be possible to build shells"). With Claude (Anthropic). Double precision.
# Mirror piece = half of the symmetry heptahedron (data/symmetry_heptahedron.json) cut by the mirror through the centre, the three-fold
# axis and the two-fold axis between its two five-fold axes. Cut: every corner except the centre is cut by the plane through the points
# one third along its edges (as #126 cuts a tetrahedron's outer corners; a corner of degree > 3 is cut by the best-fit plane only if the
# three-or-more points are coplanar, else reported). Test: every edge angle of the cut piece must close to 360 or 180 degrees with
# non-negative integer combinations of the piece's own angles (necessary for filling space with the piece and its mirror image).
import json, itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
un = lambda v: np.asarray(v, float) / np.linalg.norm(v); phi = (1 + 5 ** .5) / 2
d = json.load(open('data/symmetry_heptahedron.json')); P = np.array(d['vertices'], float)
def hull_faces(P):
    h = ConvexHull(P); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    out = []
    for k, idx in pl.items():
        n = np.array(k[:3]); idx = list(idx); c = P[idx].mean(0); e1 = un(P[idx[0]] - c); e2 = np.cross(n, e1)
        idx.sort(key=lambda i: np.arctan2((P[i] - c) @ e2, (P[i] - c) @ e1)); out.append((n, k[3], idx))
    return out
def halfspaces(P): return [np.r_[n, off] for n, off, _ in hull_faces(P)]
# the mirror: the piece's own mirror plane (find the improper symmetry: reflection fixing the centre mapping vertex set to itself)
best = None
for i, j in itertools.combinations(range(len(P)), 2):
    m = un(P[i] - P[j]); R = np.eye(3) - 2 * np.outer(m, m); Q = P @ R.T
    if all(np.min(np.linalg.norm(P - q, axis=1)) < 1e-7 for q in Q): best = m; break
assert best is not None, 'no mirror found'
half = halfspaces(P) + [np.r_[best, 0.0]]
c0 = P.mean(0); c0 = c0 - (c0 @ best) * best - 0.01 * best   # interior point on the kept side
C = HalfspaceIntersection(np.array(half), c0).intersections; C = C[ConvexHull(C).vertices]
F = hull_faces(C); print('mirror piece: corners', len(C), 'faces', len(F), 'sizes', sorted(len(f) for *_, f in F),
                        'volume', round(ConvexHull(C).volume, 10), 'x 120 =', round(120 * ConvexHull(C).volume, 8))
# cut every corner except the centre (the corner at the origin)
nbr = {i: set() for i in range(len(C))}
for *_, f in F:
    for k in range(len(f)): nbr[f[k]].add(f[k - 1]); nbr[f[k - 1]].add(f[k])
cuts = []; report = []
for v in range(len(C)):
    if np.linalg.norm(C[v]) < 1e-9: continue
    pts = np.array([C[v] + (C[w] - C[v]) / 3 for w in nbr[v]])
    n = un(np.cross(pts[1] - pts[0], pts[2] - pts[0])) if len(pts) >= 3 else None
    flat = len(pts) == 3 or all(abs(n @ (p - pts[0])) < 1e-9 for p in pts)
    report.append((v, len(pts), flat))
    if not flat: continue
    if n @ (C[v] - pts[0]) < 0: n = -n
    cuts.append(np.r_[n, -(n @ pts[0])])
print('corners cut (corner, degree, plane exists):', report)
X = HalfspaceIntersection(np.array(halfspaces(C) + cuts), 0.9 * C.mean(0)).intersections; X = X[ConvexHull(X).vertices]
FX = hull_faces(X); print('cut piece: faces', len(FX), 'sizes', sorted(len(f) for *_, f in FX))
E = {}
for fi, (n, _, f) in enumerate(FX):
    for k in range(len(f)): E.setdefault(tuple(sorted((f[k - 1], f[k]))), []).append(fi)
T = []
for e, (a, b) in E.items():
    th = np.pi - np.arccos(np.clip(FX[a][0] @ FX[b][0], -1, 1))
    if not any(abs(th - t) < 1e-6 for t in T): T.append(th)
T.sort(); print('distinct edge angles (deg):', [round(np.degrees(t), 4) for t in T])
blocked = []
for j, t in enumerate(T):
    bestmiss = 9
    for n in itertools.product(*[range(int(2 * np.pi // x) + 1) for x in T]):
        if n[j] < 1: continue
        s = sum(a * b for a, b in zip(n, T))
        if s > 2 * np.pi + 1e-3: continue
        bestmiss = min(bestmiss, abs(s - np.pi), abs(s - 2 * np.pi))
    print(f'  {np.degrees(t):10.4f} deg: closest miss {np.degrees(bestmiss):.6f} deg')
    if bestmiss > 1e-4: blocked.append((np.degrees(t), np.degrees(bestmiss)))
print('VERDICT:', f'OBSTRUCTED by {len(blocked)} edge angle(s): {blocked} -> the cut piece cannot fill space (so no unbounded shells)'
      if blocked else 'no edge obstruction (necessary test only; filling space stays open)')
json.dump({'mirror_piece': C.tolist(), 'cut_piece': X.tolist(), 'angles_deg': [np.degrees(t) for t in T], 'blocked': blocked},
          open('data/chamber_cut.json', 'w'), indent=1)
print('FINAL ok' if abs(120 * ConvexHull(C).volume - 60 * d['volume'] * 2) < 1e-6 else 'FINAL FAIL')
