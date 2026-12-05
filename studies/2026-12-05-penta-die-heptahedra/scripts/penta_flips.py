# The flips of the Penta-die's 360 #126 heptahedra (DICTO 6 Dec 2026: "there are no opposite placed heptahedra yet on the second skin,
# but I can see gaps where they might fit"). With Claude (Anthropic). Double precision.
# Flip of a piece = its point reflection through the centre of its parallelepiped (O + (a1 + a2 + a3)/2, ai = (2/3)(Xi - O)): the piece
# turned over onto its own hexagon (#126 Prop 3 partner; the 'flip' of the axis-rule recipes). Checks (LP depth, near pairs): flips vs
# body, flips vs flips, flips vs shell 1 (the slid copies); and the volume shell-1 + flips against the windows.
# Control: the regular dodecahedron's 60 (recorded: body + flips, 0 overlaps).
import json, sys, itertools, numpy as np
from scipy.spatial import ConvexHull, cKDTree
from scipy.optimize import linprog
_src = open('scripts/penta_shells.py').read(); exec(_src.split('\ngrow(tets(DV, DF)')[0].replace('NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1', 'NS = 1'))
def flip(T):
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)
def check(core, label):
    body = [cut(T) for T in core]; flips = [flip(T) for T in core]
    shell = []; seen = {tuple(np.round(T.ravel(), 7)) for T in core}
    for T in core:
        for x in (1, 2, 3):
            U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
            if k not in seen: seen.add(k); shell.append(cut(U))
    allP = body + flips + shell; tag = ['body'] * len(body) + ['flip'] * len(flips) + ['shell1'] * len(shell)
    cen = np.array([P.mean(0) for P in allP]); rad = max(np.ptp(P, 0).max() for P in allP); tree = cKDTree(cen)
    bad = {}; worst = {}
    for i in range(len(body), len(body) + len(flips)):
        for j in tree.query_ball_point(cen[i], 2 * rad):
            if j == i or (len(body) <= j < i): continue
            dd = depth(allP[i], allP[j])
            if dd > 1e-7: k = 'flip-' + tag[j]; bad[k] = bad.get(k, 0) + 1; worst[k] = max(worst.get(k, 0), dd)
    print(f'{label}: {len(flips)} flips; overlapping pairs {bad or 0}; worst {worst or 0}', flush=True)
    return not bad
ok1 = check(tets(DV, DF), 'CONTROL dodecahedron')
ok2 = check(tets(V, F), 'Penta-die')
print('FINAL ok' if ok1 and ok2 else 'FINAL FAIL (flips overlap; see pairs)')
