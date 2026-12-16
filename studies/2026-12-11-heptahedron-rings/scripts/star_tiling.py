"""DICTO 16 Dec 2026: "could stars interlock". Test: stars (TO core + four heptahedra, settings A and B of render_tet_star.py) placed
at every point of the cubic lattice 4Z^3, all the same way up. Argument: the TO tiling has its cells at 4Z^3 and at 4Z^3 + (2,2,2); a
star's four heptahedra each lie inside one of the cells 4Z^3 + (2,2,2) (checked below), and each such cell receives exactly four
heptahedra, from the stars at its four alternate hexagon neighbours. Volume per lattice point: star 64 = two TO cells. So the stars fill
space iff the four heptahedra entering one cell fill it without overlap. Exact here: containment (every corner inside the cell, by the
cell's inequalities) and volumes (sum = 32); overlap of interiors: LP on the exact inequalities (float LP, margin 1e-9).
With Claude (Anthropic)."""
import itertools, numpy as np
from fractions import Fraction as Fr
from scipy.optimize import linprog
exec(open('render_tet_star.py').read().split('vTO = vol(TO)')[0])
c = (2, 2, 2)
def inTO(p):   # cell centred at c: |x|+|y|+|z| <= 3 in every sign pattern, |x_i| <= 2
    q = [p[k] - c[k] for k in range(3)]
    return all(abs(x) <= 2 for x in q) and sum(abs(x) for x in q) <= 3
res = []
for mode in 'AB':
    starts = [(0, 0, 0), (0, 4, 4), (4, 0, 4), (4, 4, 0)]
    pieces = []
    for s in starts:
        for n in NS:
            a = [tuple(p[k] + s[k] for k in range(3)) for p in arm(n, mode)]
            if all(inTO(p) for p in a) and any(p != tuple(Fr(x) for x in c) for p in a) and sum(a[i][k] for i in range(len(a)) for k in range(3)) != 0:
                if sum(1 for p in a if inTO(p)) == len(a): pieces.append(a)
    # keep only heptahedra that actually lie in this cell (one per star)
    pieces = [a for a in pieces if all(inTO(p) for p in a)]
    vols = [vol(a) for a in pieces]
    H = [[(np.array(n, float), float(d)) for (n, d) in facets(a)] for a in pieces]
    over = False
    for i, j in itertools.combinations(range(len(pieces)), 2):
        A = np.array([list(n) + [np.linalg.norm(n)] for n, d in H[i] + H[j]]); b = np.array([d for n, d in H[i] + H[j]])
        r = linprog([0, 0, 0, -1], A_ub=A, b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
        if r.success and r.x[3] > 1e-9: over = True
    ok = len(pieces) == 4 and sum(vols) == 32 and not over
    res.append(ok)
    print(f'{mode}: heptahedra inside the cell at (2,2,2): {len(pieces)}, volumes {vols} (sum {sum(vols)} of 32), overlapping interiors: {over} -> stars {"FILL SPACE (cubic lattice 4Z^3, all alike)" if ok else "do not fill space this way"}')
print("FINAL ok (test ran; answer above)" if len(res) == 2 else "FINAL FAIL")
