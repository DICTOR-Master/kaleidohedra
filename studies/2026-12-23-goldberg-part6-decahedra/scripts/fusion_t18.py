"""Part VI (23 Dec 2026): 10-III as two 7-XVIII. Purpose: Goldberg's table derives 10-III (17 edges, 46-72) from two 7-XIV
or 7-XVIII; 7-XVIII was not in the round-1 grids. 7-XVIII is built as in Part III (t18_pilot.py, 12 Dec 2026): the quarter
x, y >= 0 of the cell over the rhombus |x|/p + |y|/q <= 1 with corners at z = +-H/2, apices +-(H/2 + a) and ridge
midpoints u, v (u + v = a). Every whole-face join of two copies (mirror or direct) with a convex union is computed exactly
on a grid of members; the ten-faced unions are listed against Goldberg's rows 10-II to 10-VIII. With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from collections import Counter
from fusion import glue_all, key_of, mirror, TARGET10
I3 = [[Fr(int(i == j)) for j in range(3)] for i in range(3)]
def cell(p, q, H, a, u, v):
    h2 = H / 2
    P = [(Fr(0), Fr(0), h2 + a), (Fr(0), Fr(0), -h2 - a)]
    for c in [(p, 0), (-p, 0), (0, q), (0, -q)]:
        P += [(Fr(c[0]), Fr(c[1]), h2), (Fr(c[0]), Fr(c[1]), -h2)]
    for (x, y) in [(p / 2, q / 2), (-p / 2, -q / 2)]: P += [(x, y, h2 + u), (x, y, -h2 - v)]
    for (x, y) in [(p / 2, -q / 2), (-p / 2, q / 2)]: P += [(x, y, h2 + v), (x, y, -h2 - u)]
    return sorted(set(P))
def quarter(p, q, H, a, u, v): return [x for x in cell(p, q, H, a, u, v) if x[0] >= 0 and x[1] >= 0]
hits = Counter(); n = 0; sevens = Counter()
for p, q in [(Fr(1), Fr(1)), (Fr(1), Fr(2)), (Fr(2), Fr(3)), (Fr(1), Fr(3))]:
    for H in (Fr(1, 2), Fr(1), Fr(2)):
        for a in (Fr(1, 2), Fr(1), Fr(2)):
            for t in (Fr(1, 5), Fr(1, 3), Fr(2, 5)):
                u, v = a * t, a * (1 - t)
                pts = quarter(p, q, H, a, u, v); n += 1
                for lab, Q in (('mirror', mirror(pts, I3)), ('direct', pts)):
                    for VU, FU, pr, img in glue_all(pts, Q, I3):
                        F_, E_, code = key_of(VU, FU); sevens[F_] += 1
                        if F_ == 10: hits[(lab, f'{E_} {code}', (p, q, H, a, u, v))] += 1
print(f'7-XVIII: {n} members (p, q, H, a, u, v); ten-faced convex unions of two copies: {len(hits)}')
for k in sorted(hits, key=str)[:60]: print('   ', k[0], k[1], TARGET10.get(k[1], ''), 'at', tuple(str(x) for x in k[2]))
found = sorted({TARGET10[k[1]] for k in hits if k[1] in TARGET10})
print('control: convex unions found, by number of faces:', dict(sorted(sevens.items())), '| faces of the quarter:', key_of(*__import__('exact_cuts').piece(__import__('exact_cuts').hullH(quarter(Fr(1), Fr(2), Fr(1), Fr(1), Fr(1, 3), Fr(2, 3)))))[:2])
print('Goldberg rows met:', found if found else 'none')
print('FINAL ok' if n == 108 and sum(sevens.values()) > 0 else 'FINAL FAIL (grid incomplete)')
