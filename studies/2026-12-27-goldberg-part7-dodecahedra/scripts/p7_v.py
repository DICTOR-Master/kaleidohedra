"""Part VII (27 Dec 2026): 12-V (trapezoidal honeycomb cell) and 12-V-0 (lateral edges reduced to zero), from Part IV's exact
rebuild of Goldberg's Fig. 4 (exact_xx.py: isosceles trapezoid C B G H, A its circumcentre, four cap faces of equal slope k; corners
at z = T on top and z = -B below). 12-V-0: T = B = 0. Rows: 12-V four hexagons and eight quadrilaterals, 28 edges, vertices 2, 16;
12-V-0 twelve quadrilaterals, 24 edges, 6, 8. Members with c + g = 2 (the cells that tile, Part IV exact_12v_tiling.py). FINAL ok
when every member has its row. With Claude (Anthropic)."""
import sys, itertools
sys.path.insert(0, '../../2026-12-14-goldberg-part4-octahedra/scripts')
from fractions import Fraction as R
import exact_xx as X
from exact_parts import polytope, faces
def row(V, F):
    E = {frozenset((p, q)) for f in F for p, q in itertools.combinations(f, 2) if sum(1 for h in F if p in h and q in h) == 2}
    deg = [sum(v in e for e in E) for v in V]
    return sorted((len(f) for f in F), reverse=True), len(E), (deg.count(4), deg.count(3))
want = {'12-V': ([6] * 4 + [4] * 8, 28, (2, 16)), '12-V-0': ([4] * 12, 24, (6, 8))}
ok = True
for name, prm in [('12-V', (R(3, 2), R(1, 2), 2, 2, R(1, 3), R(1, 3))), ('12-V', (R(3, 2), R(1, 2), 2, R(5, 2), R(1, 3), R(1, 5))),
                  ('12-V-0', (R(3, 2), R(1, 2), 0, 0, R(1, 3), R(1, 3))), ('12-V-0', (R(5, 4), R(3, 4), 0, 0, R(1, 4), R(1, 4))),
                  ('12-V-0', (R(7, 5), R(3, 5), 0, 0, R(2, 7), R(1, 2)))]:
    H, A, K = X.cell(*prm); V = polytope(H); F = faces(V, H); fc, e, dv = row(V, F); good = (fc, e, dv) == want[name]; ok &= good
    print(f'{name:7s} c, g, T, B, k, k\' = {[str(x) for x in prm]}: faces {len(fc)} {fc} edges {e} vertices {dv} {"row as printed" if good else "DIFFERS"}')
print('FINAL ok' if ok else 'FINAL FAIL')
