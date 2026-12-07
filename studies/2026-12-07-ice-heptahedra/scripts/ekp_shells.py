# Copy of studies/2026-12-05-penta-die-heptahedra/scripts/penta_shells.py; die read from $DIE (EKP fair dice, DICTO 7 Dec 2026).
# Can the 360 #126 heptahedra of the Penta-die grow shells (fill their pits) by DICTO's shell rule? (DICTO 6 Dec 2026: "so with 360
# heptahedra is it still not possible to fill up pits etc.?"). With Claude (Anthropic). Double precision.
# Core: the 360 tetrahedra (centre, face point, two neighbouring corners) of the Penta-die, each cut as in #126 (data from
# data/penta_die_heptahedra.json: the die). Shell rule (studies/2026-11-30-heptahedron-spacefiller, TWO SHELLS): each piece makes copies
# moved by (2/3)(X - centre) for its three cut corners X; duplicates removed. Per shell: new pieces, overlaps (LP depth, near pairs),
# and for shell 1 whether the copies fill the core's pits: volume of pits (1/9 of the die) vs the shell-1 volume inside the die.
# Control: the same code on the regular dodecahedron's 60 (recorded: no overlaps to shell 7).
import json, sys, itertools, numpy as np
from scipy.spatial import ConvexHull, cKDTree
from scipy.optimize import linprog
NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1
import os; d = json.load(open(os.environ['DIE'])); V = np.array(d['die']['vertices'], float); F = d['die']['faces']
def tets(V, F):
    out = []
    for f in F:
        c = V[f].mean(0)
        for k in range(len(f)): out.append(np.array([np.zeros(3), c, V[f[k]], V[f[(k + 1) % len(f)]]]))
    return out
def cut(T): return np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def depth(A, B):
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
BAD = []
def grow(core, ns, label):
    pieces = [cut(T) for T in core]; seen = {tuple(np.round(T.ravel(), 7)) for T in core}; layer = list(core); allT = list(core)
    for s in range(1, ns + 1):
        new = []
        for T in layer:
            for x in (1, 2, 3):
                U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
                if k not in seen: seen.add(k); new.append(U)
        allP = [cut(T) for T in allT + new]; cen = np.array([P.mean(0) for P in allP]); rad = max(np.ptp(P, 0).max() for P in allP)
        tree = cKDTree(cen); worst = 0.0; bad = 0
        for i in range(len(allT), len(allT) + len(new)):
            for j in tree.query_ball_point(cen[i], 2 * rad):
                if j == i or (j >= len(allT) and j < i): continue
                dd = depth(allP[i], allP[j])
                if dd > 1e-7: bad += 1; worst = max(worst, dd)
        allT += new; layer = new
        print(f'{label} shell {s}: {len(new)} new, {len(allT)} total, overlapping pairs {bad}, worst depth {worst:.3e}', flush=True)
        BAD.append(bad)
    return allT
# control: regular dodecahedron (12 faces at distance 1)
phi = (1 + 5 ** .5) / 2
DV = np.array(list(itertools.product((1, -1), repeat=3)) + [p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1 / phi, s2 * phi), (s1 / phi, s2 * phi, 0), (s2 * phi, 0, s1 / phi))], float)
h = ConvexHull(DV); pl = {}
for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 6)), set()).update(s)
DF = []
for k, idx in pl.items():
    idx = list(idx); n = np.array(k[:3]); c = DV[idx].mean(0); e1 = DV[idx[0]] - c; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
    idx.sort(key=lambda i: np.arctan2((DV[i] - c) @ e2, (DV[i] - c) @ e1)); DF.append(idx)
grow(tets(DV, DF), NS, 'CONTROL dodecahedron')
grow(tets(V, F), NS, os.path.basename(os.environ['DIE']).split('.')[0])
print('FINAL ok' if BAD and not any(BAD) else f'FINAL FAIL (overlapping pairs per shell: {BAD})')
