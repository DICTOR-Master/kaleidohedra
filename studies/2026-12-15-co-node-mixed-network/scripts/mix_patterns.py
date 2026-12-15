# DICTO 15 Dec: "yes work out the mixing patterns". Checkerboard of unit-step cubes (coordinates mod L, L even): black at
# i+j+k even, white odd. Each white cube is P (six pyramids: RD side) or R (hollow, six inward roofs: dodecahedron side); a black
# cell = its cube + one cap per face from its 6 white neighbours: pure RD (6 P), pure dodecahedron (6 R), else mixed (k roofs).
# Exact integer optimisation (scipy milp) over all colourings periodic mod L: (a) most pure cells with both kinds present;
# (b) most pure cells with equal numbers of the two kinds. Also: two black cells sharing a white neighbour cannot be pure of
# opposite kinds (proof by the shared white), so pure regions are separated by mixed cells. With Claude (Anthropic).
import itertools, sys, numpy as np
from scipy.optimize import milp, LinearConstraint, Bounds
L = int(sys.argv[1]) if len(sys.argv) > 1 else 4
cells = list(itertools.product(range(L), repeat=3))
B = [c for c in cells if sum(c) % 2 == 0]; W = [c for c in cells if sum(c) % 2 == 1]
wi = {w: i for i, w in enumerate(W)}
nbr = {b: [wi[tuple((b[k] + d * (k == a)) % L for k in range(3))] for a in range(3) for d in (1, -1)] for b in B}
nW, nB = len(W), len(B)
def solve(mode):
    # variables: x_w (1 = R), d_b (pure dodecahedron), p_b (pure RD)
    n = nW + 2 * nB; c = np.zeros(n); c[nW:] = -1
    A, lo, hi = [], [], []
    for j, b in enumerate(B):
        for w in nbr[b]:
            r = np.zeros(n); r[nW + j] = 1; r[w] = -1; A.append(r); lo.append(-np.inf); hi.append(0)         # d_b <= x_w
            r = np.zeros(n); r[nW + nB + j] = 1; r[w] = 1; A.append(r); lo.append(-np.inf); hi.append(1)      # p_b <= 1 - x_w
    r = np.zeros(n); r[nW:nW + nB] = 1; A.append(r); lo.append(1); hi.append(np.inf)
    r = np.zeros(n); r[nW + nB:] = 1; A.append(r); lo.append(1); hi.append(np.inf)
    if mode == 'equal':
        r = np.zeros(n); r[nW:nW + nB] = 1; r[nW + nB:] = -1; A.append(r); lo.append(0); hi.append(0)
    res = milp(c, constraints=LinearConstraint(np.array(A), lo, hi), integrality=np.ones(n), bounds=Bounds(0, 1))
    x = np.round(res.x).astype(int)
    xs = x[:nW]; d = x[nW:nW + nB]; p = x[nW + nB:]
    roofs = [sum(xs[w] for w in nbr[b]) for b in B]
    hist = {k: roofs.count(k) for k in range(7)}
    return d.sum(), p.sum(), hist, {W[i]: ('R' if xs[i] else 'P') for i in range(nW)}
for mode in ('max', 'equal'):
    nd, np_, hist, col = solve(mode)
    print(f'L={L} mode={mode}: black cells {nB}: pure dodecahedra {nd}, pure RDs {np_}, pure fraction {(nd + np_) / nB:.3f}; black cells by number of roof caps {hist}')
    print('   R whites:', sorted(w for w, v in col.items() if v == 'R'))
