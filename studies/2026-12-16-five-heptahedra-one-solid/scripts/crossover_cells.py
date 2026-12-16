"""DICTO 16 Dec 2026: "could the crossover be a useful aid to construction rather than hinder". Where the five concentric solids of
the 600-cell shadow cross (I inside D but through C and T, etc.), their face planes cut each other: the COMMON REFINEMENT. Every
solid is then a union of cells of this refinement, so the cells are a block set that builds all five (an upper bound for the fewest
blocks; the Dehn lower bound is 4). We cut the union of the five solids by all their face planes and count the cell shapes up to
congruence (mirror images together). Float; shapes keyed by sorted edge lengths, volume and face count. With Claude (Anthropic)."""
import itertools, json, numpy as np, sys
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
from collections import Counter
S6 = json.loads(open('s600.js').read().split('=', 1)[1].rstrip(';\n'))
SOL = {k: np.unique(np.array([p for P in S6[k] for p in P]), axis=0) for k in ('I1', 'D', 'C', 'T', 'O')}
def planes(V):
    h = ConvexHull(V); return np.unique(np.round(h.equations, 9), axis=0)
PL = np.unique(np.vstack([planes(V) for V in SOL.values()]), axis=0)
print(len(PL), 'face planes of the five solids', flush=True)
def interior(H):
    A = H[:, :3]; b = -H[:, 3]; r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    return (r.x[:3], r.x[3]) if r.success else (None, 0)
start = [planes(SOL[k]) for k in SOL]          # each cell lies in the union: start from each solid, then dedupe by centroid
cells = []
for H0 in [np.vstack(start)[:0]]: pass
# start from the hull of the union and cut by every plane; keep cells inside at least one solid
cells = [ConvexHull(np.vstack(list(SOL.values()))).equations]
for p in PL:
    new = []
    for H in cells:
        for sg in (1, -1):
            H2 = np.r_[H, [sg * p]]
            x, r = interior(H2)
            if x is not None and r > 1e-7: new.append(H2)
    cells = new
print(len(cells), 'cells of the arrangement in the hull', flush=True)
def inside(x, V): return np.all(planes(V)[:, :3] @ x + planes(V)[:, 3] <= 1e-9)
keys = Counter(); per = {k: Counter() for k in SOL}
for H in cells:
    x, r = interior(H); Vc = HalfspaceIntersection(H, x).intersections; hc = ConvexHull(Vc)
    mem = [k for k in SOL if inside(Vc.mean(0), SOL[k])]
    if not mem: continue
    P = hc.points[hc.vertices]
    key = (round(hc.volume, 7), len(hc.vertices), tuple(sorted(np.round([np.linalg.norm(a - b) for a, b in itertools.combinations(P, 2)], 5))))
    keys[key] += 1
    for k in mem: per[k][key] += 1
names = {k: i for i, k in enumerate(sorted(keys))}
print(f'{sum(keys.values())} cells inside the union; {len(keys)} distinct cell shapes (congruence, mirrors together)')
for k in SOL: print(f'  {k}: {sum(per[k].values())} cells of {len(per[k])} shapes')
print('FINAL ok' if keys else 'FINAL FAIL')
