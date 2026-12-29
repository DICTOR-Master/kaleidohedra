"""Area 3 Lean (29 Dec 2026): exact Python checks of the data behind lean/Area3XFam*.lean.
(1) the corners typed in Lean (area3_12xfam_lib.corners) are the corners of area 4's cell (area3_gen_12x.corners / fa4_12x.py)
    for the three certified members and 200 random rational (P, L, d);
(2) the members of lean/Area3Cell12X*.lean are cellX at (a, b, L, d) = (1/3, 7/15, 3, 1/2), (1/3, 7/15, 3/2, 3/2), (1/2, 1/4, 2, 1);
(3) control: with the half-turn at height L - 1/4 (the upper layer lowered into the cell) no separating plane exists for the copy above the cell (the generator stops).
Run on the compute host. With Claude (Anthropic)."""
import os, sys, random
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import area3_12xfam_lib as lib
import area3_gen_12x as g12
import area3_gen_12xfam as fam
ok = True; random.seed(7); S = [((Fr(1, 5), Fr(1, 3), Fr(7, 15)), Fr(3), Fr(1, 2)), ((Fr(1, 5), Fr(1, 3), Fr(7, 15)), Fr(3, 2), Fr(3, 2)), ((Fr(1, 4), Fr(1, 2), Fr(1, 4)), Fr(2), Fr(1))]
for _ in range(200):
    a = Fr(random.randint(1, 97), 100); b = Fr(random.randint(1, 99 - int(a * 100)), 100); L = Fr(random.randint(1, 40), 10); S.append(((1 - a - b, a, b), L, L * Fr(random.randint(0, 10), 10)))
bad = [s for s in S if set(lib.corners(s[0][1], s[0][2], s[1], s[2])) != set(g12.corners(*s)) or set(g12.corners(*s)) != g12.fa4_corners(*s)]
print(f'(1), (2) corners of cellX = corners of the area 4 cell: {len(S) - len(bad)} of {len(S)}'); ok &= not bad
old = lib.trans; lib.trans = lambda k, L: (0, 0, 0) if k < 3 else (2 * L - Fr(1, 2),) * 3
try: fam.find(3, (0, 0, 0)); stopped = False
except SystemExit as e: stopped = True; print('(3) control, half-turn at height L - 1/4:', e)
lib.trans = old; ok &= stopped
try: fam.find(3, (0, 0, 0)); print('(3) with the true height a plane is found'); 
except SystemExit: ok = False
print('FINAL ok' if ok else 'FINAL FAIL')
