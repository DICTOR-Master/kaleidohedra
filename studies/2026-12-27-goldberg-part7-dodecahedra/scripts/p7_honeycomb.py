"""Part VII (27 Dec 2026): Goldberg's honeycomb cells, built exactly from his text (1981, pp. 80-82). A prism over a
parallelogram with corners +-u +-v (lateral edges from z = -H to z = H) capped at each end by four sloping quadrilaterals: the
upper layer's edges cross over a point e = b u + a v of the base (the centre, or not: "it need not be the center"), so the ridge
points lie on the sides at u + a v, -u + a v, b u + v, b u - v, the apex over e; each cap face (apex, ridge, corner, ridge) is
planar exactly when z_apex + z_corner = 2 z_ridge (exact: e + c = m + m' for every corner c). Rise r at each end (r_top, r_bot
may differ: "alternating heights"). H = 0 removes the lateral edges (the -0 forms). Rows from the exact hull. With Claude
(Anthropic)."""
import sys
from fractions import Fraction as F
src = open('p7_vii0.py').read(); g = {}; exec(src[:src.index('res = []')], g); counts = g['counts']
def cell(u, v, H, rt, rb, et=(0, 0), eb=(0, 0)):
    u = tuple(map(F, u)); v = tuple(map(F, v)); H = F(H)
    xy = lambda s, t: (s * u[0] + t * v[0], s * u[1] + t * v[1])
    P = []
    for sgn, r, (b, a) in ((1, F(rt), tuple(map(F, et))), (-1, F(rb), tuple(map(F, eb)))):
        zc = sgn * H; zm = zc + sgn * r; za = zc + 2 * sgn * r
        for s in (-1, 1):
            for t in (-1, 1): P.append((*xy(s, t), zc))
        for q in [xy(1, a), xy(-1, a), xy(b, 1), xy(b, -1)]: P.append((*q, zm))
        P.append((*xy(b, a), za))
    return list(dict.fromkeys(P))
rows = {'12-II': (28, (2, 16)), '12-II-0': (24, (6, 8)), '12-III': (28, (2, 16)), '12-III-0': (24, (6, 8)), '12-IV': (24, (6, 8)), '12-VII': (28, (2, 16)), '12-VII-0': (24, (6, 8))}
cases = [('12-II',    'rectangle, centred, equal caps',     ((2, 0), (0, 1), 1, F(1, 2), F(1, 2))),
         ('12-II',    'rectangle, centred, unequal caps',   ((2, 0), (0, 1), 1, F(1, 2), F(1, 3))),
         ('12-II-0',  'rectangle, no lateral edges',        ((2, 0), (0, 1), 0, F(1, 2), F(1, 2))),
         ('12-III',   'rhomb, eccentric (Fig. 2)',          ((1, 1), (1, -1), 1, F(1, 2), F(1, 3), (F(1, 3), F(1, 5)), (F(-1, 4), F(1, 6)))),
         ('12-III-0', 'rhomb, eccentric, no lateral edges', ((1, 1), (1, -1), 0, F(1, 2), F(1, 2), (F(1, 3), F(1, 5)), (F(1, 3), F(1, 5)))),
         ('12-IV',    'control: rhombic dodecahedron',      ((1, 0), (0, 1), 0, F(1), F(1))),
         ('12-VII',   'parallelogram, equal caps',          ((2, 0), (1, 1), 1, F(1, 2), F(1, 2))),
         ('12-VII-0', 'parallelogram, no lateral edges',    ((2, 0), (1, 1), 0, F(1, 2), F(1, 2)))]
ok = True
for name, what, args in cases:
    fc, e, dv, nv, nf = counts(cell(*args)); good = nf == 12 and (e, dv) == rows[name]; ok &= good
    print(f'{name:9s} {what:36s}: faces {nf} {fc} edges {e} corners {nv} degree 4, 3: {dv}  {"row as printed" if good else "DIFFERS from " + str(rows[name])}')
print('FINAL ok' if ok else 'FINAL FAIL')
