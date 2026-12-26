# 8-XXXVI, DICTO's square-face reading (27 Dec): the dashed T1 T2 M2 M1 (drawn 460 x 505 px) is one of the piece's two
# quadrilateral faces.  In 16-I it is the strip of the hexagon x - y + z = 3 between the lines T1M1 and T2M2; compressing
# 16-I by 1/2 normal to the hexagon -x + y + z = 3 makes it an exact square (checked below).  A linear map keeps codes and
# volume ratios, so cut the uncompressed 16-I: plane P1 through line T1M1, plane P2 through T2M2, keep the part holding the
# strip.  (a) mirror pairs (P2 = image of P1 under (x,y,z) -> (-y,-x,z), which swaps T1<->T2, M1<->M2); (b) all pairs.
# Report codes, volumes (16 = a quarter), 2024-28 hits.  Exact Fractions.
from fractions import Fraction as F
import itertools
exec(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)), 'x36z_hexagon_top.py')).read().split("hexa = [")[0])
T1, T2, M1, M2 = (1, -3, -1), (3, -1, -1), (-1, -1, 3), (1, 1, 3)
k = F(1, 2); n = (-1, 1, 1)
Sm = lambda v: tuple(v[i] + (k - 1) * sum(n[j] * v[j] for j in range(3)) * n[i] / 3 for i in range(3))
a_, b_ = sub(Sm(T2), Sm(T1)), sub(Sm(M1), Sm(T1))
SQ = dot(a_, a_) == dot(b_, b_) and dot(a_, b_) == 0
print('compressed strip: |T1T2|^2', dot(a_, a_), '|T1M1|^2', dot(b_, b_), 'T1T2.T1M1', dot(a_, b_), '-> square' if dot(a_, a_) == dot(b_, b_) and dot(a_, b_) == 0 else '-> not square')
R = lambda v: (-v[1], -v[0], v[2])
d1 = sub(M1, T1)                                   # (-2,2,4)
A, B = (1, 1, 0), (2, 0, 1)                         # both perpendicular to d1
assert dot(A, d1) == 0 and dot(B, d1) == 0
ts = sorted({F(p, q) for p in range(-8, 9) for q in (1, 2, 4)})
NUS = [tuple(A[i] + t * B[i] for i in range(3)) for t in ts] + [B]
def cut(nu1, nu2):
    c1 = dot(nu1, T1); s1 = -1 if dot(nu1, T2) > c1 else 1
    c2 = dot(nu2, T2); s2 = -1 if dot(nu2, T1) > c2 else 1
    if dot(nu1, T2) == c1 or dot(nu2, T1) == c2: return None
    return [(tuple(s1 * x for x in nu1), s1 * c1), (tuple(s2 * x for x in nu2), s2 * c2)]
seen = {}; hits = []
for nu1 in NUS:
    pl = cut(nu1, R(nu1))
    if pl is None: continue
    V = clip(S, pl)
    if len(V) < 4: continue
    i = info(V); v = vol(V); seen[i[3]] = seen.get(i[3], 0) + 1
    if i[3] == '2024-28': hits.append(('mirror', nu1, str(v)))
    if v == 16: print('mirror quarter-volume:', nu1, i[3])
print('(a) mirror pairs:', len(NUS), 'codes', sorted(seen.items(), key=lambda x: -x[1])[:10])
seen2 = {}
NP = NUS[::3] + [B]
for nu1, nu2r in itertools.product(NP, NP):
    pl = cut(nu1, R(nu2r))
    if pl is None: continue
    V = clip(S, pl)
    if len(V) < 4: continue
    i = info(V); seen2[i[3]] = seen2.get(i[3], 0) + 1
    if i[3] == '2024-28': hits.append(('pair', nu1, R(nu2r), str(vol(V))))
print("(b) pairs (every third slope):", len(NP) ** 2, 'codes', sorted(seen2.items(), key=lambda x: -x[1])[:12])
V = clip(S, cut(A, R(A))); assert T1 in V and T2 in V and M1 in V and M2 in V, 'strip not kept'
print('2024-28 hits:', len(hits)); [print(h) for h in hits[:20]]
print('FINAL ok' if SQ and len(seen) > 0 and len(seen2) > 0 else 'FINAL FAIL: square check or a search came back empty')
