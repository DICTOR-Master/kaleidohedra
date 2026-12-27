"""Part VII (27 Dec 2026): 12-X, 'modified Type 3 hexagonal prism', and 12-X-0 (lateral edges reduced to zero), from Goldberg's
Fig. 11 top view (measured at 400 dpi): the three corners joined to the inner point P form an equilateral triangle E1 E2 E3 (sides
314, 309, 315 px; hexagon angles there 118.5, 120.3, 120.3 deg), and the other three corners are the reflections of P in its
sides (within 3 px of the drawing): Kershner's type-3 hexagon (B = D = F = 120 deg, a = b, c = d, e = f), P free. Drawn P has
barycentric coordinates (0.242, 0.502, 0.256), i.e. (1/4, 1/2, 1/4). Exact build in an affine frame (reflections are affine, so in
barycentric coordinates the reflection of (a, b, c) in E1 E2 is (a + c, b + c, -c)): E1 = (0,0), E2 = (1,0), E3 = (0,1). Top cap:
the three kites (P, E_k, O_k, E_k+1), planar exactly when z_O = 2 z_E - z_P; corners E at height L, P at L + d, O at L - d; bottom
the mirror image (as the double bee-cell 12-VI; 12-X-0 when d = L). Rows: 12-X twelve quadrilaterals, 24 edges, vertices 6, 8;
12-X-0 six quadrilaterals and six triangles, 21 edges, 9, 2. Control: P at the centre (1/3, 1/3, 1/3) is an affine 12-VI.
FINAL ok when every member has its row. With Claude (Anthropic)."""
from fractions import Fraction as F
src = open('p7_vii0.py').read(); g = {}; exec(src[:src.index('res = []')], g); counts = g['counts']
E = [(F(0), F(0)), (F(1), F(0)), (F(0), F(1))]
def bary(w): return tuple(sum(wi * e[k] for wi, e in zip(w, E)) for k in range(2))
def solid(Pb, L, d):
    a, b, c = Pb; P = bary(Pb)
    O = [bary((a + c, b + c, -c)), bary((-a, b + a, c + a)), bary((a + b, -b, c + b))]   # reflections in E1E2, E2E3, E3E1
    pts = []
    for s in (1, -1):
        pts += [(*e, s * F(L)) for e in E] + [(*o, s * (F(L) - F(d))) for o in O] + [(*P, s * (F(L) + F(d)))]
    return list(dict.fromkeys(pts))
want = {'12-X': ([4] * 12, 24, (6, 8)), '12-X-0': ([4] * 6 + [3] * 6, 21, (9, 2))}
ok = True
for name, Pb, L, d in [('12-X', (F(1, 4), F(1, 2), F(1, 4)), 2, 1), ('12-X', (F(1, 5), F(1, 3), F(7, 15)), 3, F(1, 2)),
                       ('12-X-0', (F(1, 4), F(1, 2), F(1, 4)), 1, 1), ('12-X-0', (F(1, 5), F(1, 3), F(7, 15)), F(3, 2), F(3, 2)),
                       ('12-X', (F(1, 3), F(1, 3), F(1, 3)), 2, 1)]:
    fc, e, dv, nv, nf = counts(solid(Pb, L, d)); good = (fc, e, dv) == want[name]; ok &= good
    tag = ' (control: P at the centre, an affine 12-VI)' if Pb == (F(1, 3),) * 3 else ''
    print(f'{name:7s} P = {[str(x) for x in Pb]} L = {L} d = {d}: faces {nf} {fc} edges {e} vertices {dv} {"row as printed" if good else "DIFFERS"}{tag}')
print('FINAL ok' if ok else 'FINAL FAIL')
