# Step 1 (DICTO 3 Dec 2026, with Claude (Anthropic)): exact coordinates of the three-piece solid (three heptahedra of the
# triangular bipyramid, mix_n.py stage 1). Each numeric piece is matched to the exact canonical piece (cone from the
# bipyramid's centre to one face, the three face corners cut at 1/3) by a similarity; the similarity is recognised exactly,
# and every claim is then rechecked in exact arithmetic (sympy): faces, convexity of the union, volumes, angles.
import json, sys, itertools
import numpy as np, sympy as sp
d = json.load(open(sys.argv[1])); NUM = [np.array(p['v'], float) for p in d['pieces']]
r3, r2 = sp.sqrt(3), sp.sqrt(2)
A = [sp.Matrix([sp.cos(t) / r3, sp.sin(t) / r3, 0]) for t in (0, 2 * sp.pi / 3, 4 * sp.pi / 3)]
N, S = sp.Matrix([0, 0, sp.sqrt(sp.Rational(2, 3))]), sp.Matrix([0, 0, -sp.sqrt(sp.Rational(2, 3))])
O = sp.zeros(3, 1)
face = [A[0], A[1], N]                       # one face of the bipyramid (all six are equivalent under its symmetry)
def piece(O, F):                              # O kept; each face corner cut at 1/3 of its three edges
    pts = [O]
    for i, X in enumerate(F):
        others = [O] + [F[j] for j in range(3) if j != i]
        pts += [X + (Y - X) / 3 for Y in others]
    return pts
CAN = piece(O, face)
canN = np.array([[float(c) for c in p] for p in CAN])
def dists(P): return np.linalg.norm(P[:, None] - P[None], axis=2)
out = []
for k, P in enumerate(NUM):
    s = np.linalg.norm(dists(P)) / np.linalg.norm(dists(canN))
    best = None
    for perm in itertools.permutations(range(10)):     # pruned below by the distance matrix
        break
    # match by distance profiles (pieces are rigid copies, scale s)
    DP, DC = dists(P) / s, dists(canN)
    order = []
    used = set()
    def rec(i):
        if i == 10: return True
        for j in range(10):
            if j in used: continue
            if all(abs(DP[i, order[m]] if False else DP[i, m] - DC[j, order[m]]) < 1e-6 for m in range(i)):
                used.add(j); order.append(j)
                if rec(i + 1): return True
                used.discard(j); order.pop()
        return False
    assert rec(0), k
    C = canN[order]; Pm, Cm = P.mean(0), C.mean(0)
    U, _, Vt = np.linalg.svd(((C - Cm) * s).T @ (P - Pm)); R = (U @ Vt).T
    t = Pm - R @ (Cm * s)
    err = np.abs((C * s) @ R.T + t - P).max()
    out.append(dict(order=order, s=s, R=R, t=t, err=err))
    print(f'piece {k}: scale {s:.9f}, det {np.linalg.det(R):+.0f}, fit error {err:.1e}')
json.dump([dict(order=o['order'], s=o['s'], R=o['R'].tolist(), t=o['t'].tolist()) for o in out], open(sys.argv[2], 'w'))
