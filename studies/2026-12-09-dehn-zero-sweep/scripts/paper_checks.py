# DICTO · dictospheres.com — exact checks of the facts used by hand in the proof of the paper "Which Golden Zonohedra Fill Space"
# (draft of 9 Dec 2026). With Claude (Anthropic). Exact in Q(sqrt5) (q5.py).
#  (A) Projection lemma: projected along any five-fold axis g, the other five axes fall on five distinct lines, any two at 36 or 72 degrees
#      (cos^2 = (3 + sqrt5)/8 or (3 - sqrt5)/8), five pairs of each: the lines at the multiples of 36 degrees.
#  (B) Angle arithmetic of the local filling lemma: non-negative integer solutions of
#      216 = 108 a + 144 b + 180 c  ->  only (2, 0, 0);   252 = 108 a + 144 b + 180 c  ->  only (1, 1, 0);   216 = 144 b + 180 c -> none.
#  (C) Constants of the ball count: 6^m > (m + 2)^3 first at m = 3 (216 > 125).
#  (D) Belt angles from (A): k - 1 of the five line directions mod 180, sorted, give exterior angles = gaps; for k = 5 the gaps are
#      36, 36, 36, 72 for every choice (interior 144, 144, 144, 108, each twice round the octagon); k = 6: all 36 (144).
import itertools, os, sys
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI, dot, vsub, vmul

ok = True
def check(c, m):
    global ok
    print(('  ok   ' if c else '  FAIL ') + m, flush=True); ok &= bool(c)

Z0, ONE = Q5(0), Q5(1)
AX = []
for cyc in range(3):
    for s in (1, -1):
        w = [Z0, ONE, s * PHI]; AX.append(tuple(w[-cyc:] + w[:-cyc]) if cyc else tuple(w))
C36, C72 = Q5(Fr(3, 8), Fr(1, 8)), Q5(Fr(3, 8), Fr(-1, 8))
for gi, g in enumerate(AX):
    pr = [vsub(u, vmul(dot(u, g) / dot(g, g), g)) for j, u in enumerate(AX) if j != gi]
    c2 = [dot(a, b) * dot(a, b) / (dot(a, a) * dot(b, b)) for a, b in itertools.combinations(pr, 2)]
    check(sum(1 for x in c2 if x == C36) == 5 and sum(1 for x in c2 if x == C72) == 5,
          f'axis {gi}: the other five project to five lines, 5 pairs at 36 deg and 5 at 72 deg')
sol = lambda T, A: [s for s in itertools.product(range(4), repeat=len(A)) if sum(a * x for a, x in zip(A, s)) == T]
check(sol(216, (108, 144, 180)) == [(2, 0, 0)], '360 - 144 = 216 = 108 + 108 only')
check(sol(252, (108, 144, 180)) == [(1, 1, 0)], '360 - 108 = 252 = 108 + 144 only')
check(sol(216, (144, 180)) == [], '360 - 144 = 216: no sum of 144s and 180s (six axes)')
check(min(m for m in range(1, 20) if 6 ** m > (m + 2) ** 3) == 3, '6^m > (m + 2)^3 first at m = 3 (216 > 125)')
dirs = [0, 36, 72, 108, 144]                      # the five projected lines, as directions mod 180 (A)
for k in (3, 4, 5, 6):
    res = set()
    for S in itertools.combinations(dirs, k - 1):
        gaps = [S[i + 1] - S[i] for i in range(len(S) - 1)] + [180 - S[-1] + S[0]]
        res.add(tuple(sorted(180 - x for x in gaps)))
    print(f'  k = {k}: interior belt angles (half the belt) {sorted(res)}')
    if k == 5: check(res == {(108, 144, 144, 144)}, 'k = 5: every belt octagon has angles 144, 144, 144, 108 (twice)')
    if k == 6: check(res == {(144,) * 5}, 'k = 6: every belt decagon has all angles 144')
print('FINAL ok' if ok else 'FINAL FAIL')
