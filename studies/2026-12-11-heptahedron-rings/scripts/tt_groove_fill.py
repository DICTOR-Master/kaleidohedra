"""DICTO 16 Dec 2026 ("1 yes": is each Star Pyrochlore star a tetrahedron carved along its edges, its grooves filled exactly by the
turned-over stars and the small tetrahedra?). In the TT-star tiling (tiling 1 of star_pair_exact.py: lattice (8,0,0), (4,20,0),
(0,12,4); stars up at 0, turned over at (2,6,2), small tetrahedra T at (6,6,2) and -T at (4,0,0)), take the up star at the origin and its
six grooves (tt_star_grooves.py: small regular tetrahedra of edge 2 sqrt2). For each groove: (a) is it exactly (same corners) a small
tetrahedron of the tiling or a piece (core or limb) of another star? (b) which bodies of the tiling meet its interior (LP), and the
volume of each intersection (halfspace intersection, float; must add up to the groove's volume 8/3).
With Claude (Anthropic)."""
import itertools, numpy as np
from fractions import Fraction as Fr
from scipy.optimize import linprog
from scipy.spatial import HalfspaceIntersection, ConvexHull
src = open('tt_star_grooves.py').read(); exec(src.split('inhull = ')[0])
grooves = tets
neg = lambda P: [tuple(-x for x in p) for p in P]
trn = lambda P, t: [tuple(p[k] + t[k] for k in range(3)) for p in P]
TET = [tuple(Fr(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
STAR = [TT] + [limb(i, 2) for i in range(4)]
BAS = [(8, 0, 0), (4, 20, 0), (0, 12, 4)]
BOD = [('up', STAR, (0, 0, 0)), ('down', [neg(P) for P in STAR], (2, 6, 2)), ('tet', [TET], (6, 6, 2)), ('tet-', [neg(TET)], (4, 0, 0))]
pieces = []
for m in itertools.product(range(-3, 4), repeat=3):
    v = tuple(sum(m[i] * BAS[i][k] for i in range(3)) for k in range(3))
    for kind, parts, t in BOD:
        tt = tuple(v[k] + t[k] for k in range(3))
        for j, P in enumerate(parts):
            Q = trn(P, tt)
            if min(sum(float(x) ** 2 for x in p) for p in Q) < 15 ** 2:
                pieces.append((kind if kind.startswith('tet') else f'{kind} {"core" if j == 0 else "limb"}', m, Q))
def hs(P):
    return [(np.array(n, float), float(d)) for (n, d) in facets(P)]
def ivol(A, B):
    H = hs(A) + hs(B); Am = np.array([list(n) + [np.linalg.norm(n)] for n, d in H]); b = np.array([d for n, d in H])
    r = linprog([0, 0, 0, -1], A_ub=Am, b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return 0.0
    hsp = np.array([list(n) + [-d] for n, d in H]); hi = HalfspaceIntersection(hsp, r.x[:3])
    return ConvexHull(hi.intersections).volume
tot_ok = True
for g, G in enumerate(grooves):
    same = [(k, m) for k, m, Q in pieces if set(Q) == set(G)]
    meet = [(k, m, ivol(G, Q)) for k, m, Q in pieces]
    meet = [x for x in meet if x[2] > 1e-9]; s = sum(x[2] for x in meet)
    tot_ok &= abs(s - 8 / 3) < 1e-9
    print(f'groove {g}: corners equal to a tiling piece: {same or "none"}; met by {len(meet)} pieces, volumes '
          + ', '.join(f'{k} {v:.6f}' for k, m, v in meet) + f'; sum {s:.9f} (8/3 = {8/3:.9f})', flush=True)
print('FINAL ok (every groove covered exactly)' if tot_ok else 'FINAL FAIL (a groove not covered exactly)')
# exact: the four grooves met by one limb lie inside it (every corner satisfies every facet inequality of the limb, Fractions),
# and their corners are corners of that limb (the limb's tip), with the limb's star named by its lattice cell
for g, G in enumerate(grooves):
    for k, m, Q in pieces:
        if k == 'up limb' and all(sum(n[i] * p[i] for i in range(3)) <= d for (n, d) in facets(Q) for p in G) and ivol(G, Q) > 1e-9:
            print(f'groove {g}: inside the limb of the up star in cell {m} (exact); its corners are corners of that limb: {set(G) <= set(Q)}')
