"""Step 1 (29 Dec 2026): the family at the regular honeycomb D = 3/4, over the layer distance G = H^2. Controls: G > 1 must give
Part IV's 13-III row, G = 1 its 13-III-0 row. Purpose: find where Goldberg's 14-VI row (8 hexagons, 6 quadrilaterals; 24 corners of
degree 3; 36 edges) holds."""
from g14lib import *
import sys
ROWS = {'13-III': ((3, 0, 1, 0, 3, 6), (1, 0, 0, 18), 30), '13-III-0': ((0, 0, 4, 0, 3, 6), (1, 0, 3, 12), 27),
        '14-VI': ((0, 0, 8, 0, 6, 0), (0, 0, 0, 24), 36), '14-VII': ((0, 0, 6, 0, 6, 2), (0, 0, 3, 18), 33)}
name = lambda r: next((k for k, v in ROWS.items() if v == r), '')
D = Fr(3, 4); ok = True
for G in [Fr(4), Fr(2), Fr(1), Fr(9, 10), Fr(3, 4), Fr(1, 2), Fr(2, 5), Fr(3, 8), Fr(1, 3), Fr(3, 10), Fr(1, 4), Fr(1, 5), Fr(1, 8)]:
    try:
        Vs, F, H, tight = cell(D, G, R=4)
    except AssertionError as e:
        print('G =', G, 'assert', str(e)[:80]); continue
    r = row(Vs, F); vol = volume(Vs, F)
    print(f'G = {str(G):5s} faces {len(F)} row {r} {name(r):9s} frame volume {vol} (= half the lattice cell 3 D G / 2: {vol == 3 * D * G / 2})', flush=True)
