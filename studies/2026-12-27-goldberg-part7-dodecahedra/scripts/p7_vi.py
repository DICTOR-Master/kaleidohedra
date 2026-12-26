"""Part VII (27 Dec 2026): 12-VI (trapezo-rhombic dodecahedron, the double bee-cell) and 12-VI-0 (reduced), built exactly from
Goldberg's text: a hexagonal prism (affine-regular hexagon, corners c0..c5) capped top and bottom by bee-cell caps of three rhombs
(apex over the centre; rhomb apex, c_k, c_k+1, c_k+2 planar iff z_apex + z_odd = 2 z_even). Top: even corners at L, odd at L - d,
apex L + d; bottom the mirror image in z = 0 (this makes the lateral faces trapezoids; the half-turned bottom gives the rhombic
dodecahedron). Shortening the lateral edges to zero (d = L) gives 12-VI-0. Counts from the exact hull. With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as F
sys.path.insert(0, '.')
src = open('p7_vii0.py').read(); g = {}; exec(src[:src.index('res = []')], g); counts = g['counts']
C = [(1, 0), (1, 1), (0, 1), (-1, 0), (-1, -1), (0, -1)]
def solid(L, d, rd=False):
    P = []
    for k, (x, y) in enumerate(C):
        zt = L if k % 2 == 0 else L - d
        zb = -(L if (k % 2 == 0) != rd else L - d)
        P += [(F(x), F(y), F(zt)), (F(x), F(y), F(zb))]
    P += [(F(0), F(0), F(L + d)), (F(0), F(0), -F(L + d))]
    return list(dict.fromkeys(P))
out = {}
for name, args in [('12-VI', (F(2), F(1))), ('12-VI', (F(3), F(1, 2))), ('12-VI-0', (F(1), F(1))), ('12-VI-0', (F(5, 2), F(5, 2))),
                   ('control RD (12-IV)', (F(2), F(1), True))]:
    fc, e, dv, nv, nf = counts(solid(*args)); out.setdefault(name, []).append((nf, e, dv))
    print(f'{name:19s} L, d = {args[:2]}: faces {nf} {fc} edges {e} corners {nv} degree 4, 3: {dv}')
ok = all(r == (12, 24, (6, 8)) for r in out['12-VI']) and all(r == (12, 21, (9, 2)) for r in out['12-VI-0']) and out['control RD (12-IV)'][0] == (12, 24, (6, 8))
print('rows 12-VI (24 edges, 6, 8) and 12-VI-0 (21 edges, 9, 2) as printed' if ok else 'a row differs')
print('FINAL ok' if ok else 'FINAL FAIL')
