"""Lean gaps Parts III-VI (29 Dec 2026): Goldberg's text for 14-VIII checked SYMBOLICALLY on region R3 of the 13-I family
(all a, D with t < D < 1/4 + t^2, 0 < a <= 1/4): corners as rational functions of a, D (gen_reg13.Region('R3')); squared
side lengths in the true metric x^2 + y^2 + D zeta^2; rhomb / kite identities by sympy simplification; the inclination of the
eight inclined faces; the plane cell of the projected orbit. With Claude (Anthropic)."""
import sys, itertools
import sympy as sp
sys.path.insert(0, '.')
from gen_reg13 import Region, NEAR, xyz, A, Dm
R = Region('R3')
C = [tuple(x / cr['q'] for x in cr['num']) for cr in R.corners]   # (x, y, zeta)
nv = len(C)
def d2(i, k): return sp.cancel(sum((C[i][c] - C[k][c]) ** 2 * (Dm if c == 2 else 1) for c in range(3)))
ok = True
for j in R.fac:
    on = [i for i in range(nv) if j in R.inc[i]]
    adj = {i: [k for k in on if k != i and len([f for f in R.fac if f in R.inc[i] and f in R.inc[k]]) >= 2] for i in on}
    cyc = [on[0]]
    while len(cyc) < len(on):
        nxt = [k for k in adj[cyc[-1]] if k not in cyc]; cyc.append(nxt[0])
    s = [d2(cyc[k], cyc[(k + 1) % len(cyc)]) for k in range(len(cyc))]
    X, Y, Z = xyz(j, A)
    nh2 = sp.expand((X - A) ** 2 + (Y - (sp.Rational(1, 2) - A)) ** 2)
    if len(cyc) == 4:
        rh = all(sp.simplify(x - s[0]) == 0 for x in s)
        kite = (sp.simplify(s[0] - s[1]) == 0 and sp.simplify(s[2] - s[3]) == 0) or (sp.simplify(s[1] - s[2]) == 0 and sp.simplify(s[3] - s[0]) == 0)
        orient = 'vertical' if Z == 0 else 'horizontal' if nh2 == 0 else 'inclined'
        print(NEAR[j], '4-gon', orient, 'rhomb for every member' if rh else ('kite for every member' if kite else 'NEITHER'))
    else:
        print(NEAR[j], f'{len(cyc)}-gon, horizontal part of normal squared {sp.factor(nh2)}, vertical part D * {Z}^2')
