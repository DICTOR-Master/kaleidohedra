# Part IV (23 Dec 2026): 8-VI neighbour count as the ridge heights grow (the obstacle to a finite certificate for every member). Numeric diagnosis (LP), not a proof. With Claude (Anthropic).
# 8-VI: how many copies of the tiling meet the piece in a 2-dimensional face (or more), as e1 = e2 = t grows (numeric diagnosis)
import sympy as sp, numpy as np, itertools
from scipy.optimize import linprog
from scipy.spatial import ConvexHull
src = open("gen_pgable.py").read().split("F = pfam.Fam(")[0]
exec(src)
def touch(A, B):
    # copies sharing more than a line: the intersection of hulls has positive area -> LP over convex combos (numeric)
    hA = ConvexHull(A); hB = ConvexHull(B)
    eqA = hA.equations; eqB = hB.equations
    Aub = np.vstack([np.hstack([eqA[:, :3], np.ones((len(eqA), 1))]), np.hstack([eqB[:, :3], np.ones((len(eqB), 1))])])
    bub = -np.concatenate([eqA[:, 3], eqB[:, 3]])
    r = linprog([0, 0, 0, -1], A_ub=Aub, b_ub=bub, bounds=[(None, None)] * 3 + [(None, 1)])
    return r.status == 0 and -r.fun > -1e-9
for t in (1, 3, 9, 27):
    sb = {e1: t, e2: t}
    C = [np.array([[float(sp.sympify(x).subs(sb)) for x in c] for c in corners])]
    cells = []
    for f in mots:
        M = np.array(f[0].subs(sb), dtype=float); tt = np.array(f[1].subs(sb), dtype=float).ravel()
        cells.append(C[0] @ M.T + tt)
    Lv = [np.array(LA, dtype=float).ravel(), np.array(LB, dtype=float).ravel(), np.array(T.subs(sb), dtype=float).ravel()]
    n = 0; R = int(3 * t + 6)
    for q in range(len(cells)):
        for x in itertools.product(range(-R, R + 1), range(-R, R + 1), range(-2, 3)):
            sh = x[0] * Lv[0] + x[1] * Lv[1] + x[2] * Lv[2]
            B = cells[q] + sh
            if np.any(B.max(0) < C[0].min(0) - 1e-9) or np.any(B.min(0) > C[0].max(0) + 1e-9): continue
            if q == 0 and x == (0, 0, 0): continue
            if touch(C[0], B): n += 1
    print("e1 = e2 =", t, ": copies touching the piece (common point):", n)
