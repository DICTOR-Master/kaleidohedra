# 8-XXXVI lead: 16-I is invariant under the rotary reflection S4 about z ((x,y,z)->(y,-x,-z)), which carries the wedge
# {alpha <= theta <= alpha+90deg} to the next one: every such wedge is a congruent quarter, every 180deg wedge a congruent half.
# Codes of the quarter and half for every alpha; outline match of the quarter to the drawn piece from every direction.
import numpy as np
exec(open('x36i.py').read().split("cands = {")[0])
def wedge(a, span):
    n1 = np.array([np.sin(a), -np.cos(a), 0.0])            # theta >= a   : -n1.p <= 0 ... use halfspace form A p + b <= 0
    b = a + span; n2 = np.array([-np.sin(b), np.cos(b), 0.0])  # theta <= b
    return np.vstack([H16, np.r_[n1, 0], np.r_[n2, 0]]) if span < np.pi else np.vstack([H16, np.r_[n1, 0]])
seen = {}
for deg in np.arange(0, 90.01, 0.5):
    a = np.radians(deg)
    Q = dedup(verts(wedge(a, np.pi/2))); Hh = dedup(verts(wedge(a, np.pi)))
    k = (code(Q)[3], code(Hh)[3])
    seen.setdefault(k, []).append(deg)
for k, v in seen.items(): print("quarter", k[0], " half", k[1], " alpha deg", v[0], "..", v[-1], "(%d values)" % len(v))
