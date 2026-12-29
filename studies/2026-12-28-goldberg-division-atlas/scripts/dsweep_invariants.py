"""Drawing sweep, Part VI (29 Dec 2026): parallel-projection invariants that decide NOT MATCHED for drawings no view of our member
can give. Purpose: a read-pose fit that fails could be a bad fit; an invariant that fails is a fact. Every parallel projection
(orthographic or oblique, any affine image of the solid too) keeps the ratio of lengths of parallel segments, and maps the mean of
points to the mean of their images. For each test: the exact ratio in our member (fractions, from models.json) and the ratio in
Goldberg's drawing (corners read by hand from 3x gridded enlargements, page px of g10m-PAGE-PAGE.png at 200 dpi; same readings
as dsweep_readpose_rows.json where they overlap). Prints one line per test; FINAL ok = every test ran. With Claude (Anthropic).
Run on the compute host from ~/scratch/dsweep."""
import json
import numpy as np
from fractions import Fraction as Fr
M = json.load(open('models.json'))
def P(sym, key='P'): return {tuple(Fr(c).limit_denominator(1000) for c in p) for p in M[sym][key]}
def has(sym, pts, key='P'):
    S = P(sym, key); return all(tuple(Fr(c) for c in p) in S for p in pts)
def L(a, b): return float(np.hypot(b[0] - a[0], b[1] - a[1]))
def ang(a, b): return float(np.degrees(np.arctan2(b[1] - a[1], b[0] - a[0])))
def L3(a, b): return np.linalg.norm(np.array(b, float) - np.array(a, float))
n = 0
# 10-II: A, D = (0, +-1, 1), B, C = (+-1, 0, 0), E, F = (0, +-1/2, 0), G, H = (+-1/2, 0, 1) (labels by degree: A-D, B-C degree 5)
A, D, B, C, E, F, G, H = (732, 701), (725, 934), (603, 832), (822, 831), (720, 801), (710, 864), (821, 792), (653, 805)
assert has('10-II', [(0, 1, 1), (0, -1, 1), (1, 0, 0), (-1, 0, 0), (0, Fr(1, 2), 0), (0, Fr(-1, 2), 0), (Fr(1, 2), 0, 1), (Fr(-1, 2), 0, 1)])
print(f'10-II  EF : AD (both along y)  ours 1/2   drawn {L(E, F) / L(A, D):.3f}  (directions {ang(E, F):.0f} / {ang(A, D):.0f} deg)')
print(f'10-II  GH : BC (both along x)  ours 1/2   drawn {L(G, H) / L(B, C):.3f}  (directions {ang(H, G):.0f} / {ang(B, C):.0f} deg)')
print(f'10-II  top face AGDH: diagonal midpoints {L(((A[0] + D[0]) / 2, (A[1] + D[1]) / 2), ((G[0] + H[0]) / 2, (G[1] + H[1]) / 2)):.1f} px apart '
      f'(ours: a rhombus, every parallel view a parallelogram, 0 px); bottom BECF: '
      f'{L(((B[0] + C[0]) / 2, (B[1] + C[1]) / 2), ((E[0] + F[0]) / 2, (E[1] + F[1]) / 2)):.1f} px'); n += 3
# 10-XV, 10-XVII: parent = double bee-cell (Q). Cap height = |apex - mean of its three neighbours| (the neighbours' lateral offsets
# cancel in every parallel view); long lateral edge = edge from an apex neighbour to the far end (parallel to the axis).
Q = [tuple(Fr(c).limit_denominator(1000) for c in p) for p in M['10-XV']['Q']]
ap, nb = (Fr(1, 2),) * 3, [(Fr(-1, 3), Fr(2, 3), Fr(2, 3)), (Fr(2, 3), Fr(-1, 3), Fr(2, 3)), (Fr(2, 3), Fr(2, 3), Fr(-1, 3))]
assert has('10-XV', [ap] + nb + [(0, 0, -1)], 'Q') and P('10-XV', 'Q') == P('10-XVII', 'Q')
cap = L3(ap, np.mean(np.array(nb, float), 0)); edge = L3(nb[2], (0, 0, -1)); r = cap / edge
for sym, top, tn, bot, bn, le in [
        ('10-XV', (1391, 516), [(1310, 577), (1477, 568), (1396, 567)], (1392, 813), [(1306, 770), (1472, 760), (1394, 751)],
         [((1310, 577), (1306, 770)), ((1477, 568), (1472, 760))]),
        ('10-XVII', (400, 1022), [(328, 1083), (487, 1078), (405, 1077)], (408, 1322), [(326, 1277), (490, 1262), (409, 1263)],
         [((328, 1083), (326, 1277)), ((487, 1078), (490, 1262))])]:
    e = np.mean([L(a, b) for a, b in le]); ct = L(top, np.mean(tn, 0)); cb = L(bot, np.mean(bn, 0))
    print(f'{sym}  cap height : long lateral edge   ours {r:.4f} (= 1/4)   drawn top cap {ct / e:.3f}, bottom cap {cb / e:.3f} '
          f'(long edges {", ".join(f"{L(a, b):.0f}" for a, b in le)} px)'); n += 1
# 10-XVIII: a long edge of each rectangle (a whole edge of the truncated octahedron, length sqrt 2) is parallel to the segment
# joining the two hexagon centres beside it (length 2 sqrt 2): ratio 1/2 in every parallel view of any affine image.
assert has('10-XVIII', [(2, 0, 1), (2, 1, 0), (1, -1, 1), (1, 1, -1), (-1, 1, 1), (0, 0, 0)])
print(f'10-XVIII  ours: edge (2,0,1)-(2,1,0) {L3((2, 0, 1), (2, 1, 0)):.4f} : centres (1,-1,1)-(1,1,-1) {L3((1, -1, 1), (1, 1, -1)):.4f} = 1/2')
hc = {'TL': (787, 1189), 'TR': (933, 1192), 'B': (857, 1293)}
for name, (a, b), long_edges in [('top', ('TL', 'TR'), [((832, 1155), (888, 1153)), ((832, 1181), (888, 1181))]),
                                 ('left', ('TL', 'B'), [((809, 1226), (830, 1259)), ((785, 1237), (809, 1275))]),
                                 ('right', ('TR', 'B'), [((913, 1234), (885, 1256)), ((928, 1248), (896, 1276))])]:
    s = L(hc[a], hc[b])
    print(f'10-XVIII  {name} rectangle: long edges {", ".join(f"{L(p, q):.0f}" for p, q in long_edges)} px against centres {s:.0f} px: '
          f'drawn {", ".join(f"{L(p, q) / s:.3f}" for p, q in long_edges)} (ours 0.5); directions '
          f'{", ".join(f"{ang(p, q) % 180:.0f}" for p, q in long_edges)} vs {ang(hc[a], hc[b]) % 180:.0f} deg'); n += 1
print('FINAL ok' if n == 8 else 'FINAL FAIL')
