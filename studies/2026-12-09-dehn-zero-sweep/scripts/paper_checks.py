# DICTO · dictospheres.com — exact checks of the facts used by hand in the proof of the paper "Which Golden Zonohedra Fill Space"
# (draft of 9 Dec 2026). With Claude (Anthropic). Exact in Q(sqrt5) (q5.py).
#  (A) Projection lemma: projected along any five-fold axis g, the other five axes fall on five distinct lines, any two at 36 or 72 degrees
#      (cos^2 = (3 + sqrt5)/8 or (3 - sqrt5)/8), five pairs of each: the lines at the multiples of 36 degrees.
#  (B) Angle arithmetic of the local filling lemma: non-negative integer solutions of
#      216 = 108 a + 144 b + 180 c  ->  only (2, 0, 0);   252 = 108 a + 144 b + 180 c  ->  only (1, 1, 0);   216 = 144 b + 180 c -> none.
#  (C) Constants of the ball count: 6^m > (m + 2)^3 first at m = 3 (216 > 125).
#  (E) Orbits: the 20 triples of axes, two orbits of 10 (a b c prolate, a b e oblate); 4- and 5-sets one orbit each.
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
# (E) the 20 triples of axes fall into two orbits of 10 under the rotations of the icosahedron (group built as in golden_zono.py)
from q5 import matmul, matvec, cross, det3, vkey
h = Fr(1, 2); iphi = PHI - 1
Pm = ((Z0, Z0, ONE), (ONE, Z0, Z0), (Z0, ONE, Z0)); Dm = ((ONE, Z0, Z0), (Z0, -ONE, Z0), (Z0, Z0, -ONE))
Mm = ((Q5(h), -PHI * h, iphi * h), (PHI * h, iphi * h, Q5(-h)), (iphi * h, Q5(h), PHI * h))
I3 = ((ONE, Z0, Z0), (Z0, ONE, Z0), (Z0, Z0, ONE)); QS = ((ONE, Z0, Z0), (Z0, Z0, ONE), (Z0, ONE, Z0)); Mm = matmul(QS, matmul(Mm, QS))
mk = lambda A: tuple(vkey(r) for r in A)
Gd = {mk(I3): I3}; fr = [I3]
while fr:
    nf = []
    for A in fr:
        for B in (Pm, Dm, Mm):
            C = matmul(A, B)
            if mk(C) not in Gd: Gd[mk(C)] = C; nf.append(C)
    fr = nf
line_of = lambda v: next(j for j, u in enumerate(AX) if all(x == Z0 for x in cross(u, v)))
perms = [tuple(line_of(matvec(A, v)) for v in AX) for A in Gd.values()]
orb = {}
for T in itertools.combinations(range(6), 3):
    orb.setdefault(min(tuple(sorted(p[i] for i in T)) for p in perms), []).append(T)
check(len(Gd) == 60 and sorted(len(v) for v in orb.values()) == [10, 10], f'60 rotations; the 20 triples of axes: orbits of sizes {sorted(len(v) for v in orb.values())}')
check(any((0, 1, 2) in v and (0, 1, 4) not in v for v in orb.values()), 'triples a b c and a b e lie in different orbits (prolate, oblate)')
for k in (4, 5):
    o = {min(tuple(sorted(p[i] for i in T)) for p in perms) for T in itertools.combinations(range(6), k)}
    check(len(o) == 1, f'{k}-sets of axes: one orbit')
print('FINAL ok' if ok else 'FINAL FAIL')
