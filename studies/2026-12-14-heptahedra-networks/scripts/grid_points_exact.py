"""Grid points per level, exact (14 Dec 2026; with Claude (Anthropic)); replaces the floating-point grid_points.py. Distinct points
(2/3)(n1 X + n2 Y + n3 Z), n >= 0, n1+n2+n3 = d, over all cones of a parent (exact fans and keys, exact_fans.py: two cone points are
the same point iff their keys agree): the frequency-d subdivision of the parent scaled by 2d/3. Icosahedron: Mackay's shells (1962),
expected 10 d^2 + 2 per shell, totals 1, 13, 55, 147, 309. FINAL ok iff the icosahedron matches."""
import itertools
from fractions import Fraction as Fr
from exact_fans import fan, key
ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    G, cones, F, _ = fan(nm); per = []
    for d in range(5):
        per.append(len({key(c, n) for c in cones for n in itertools.product(range(d + 1), repeat=3) if sum(n) == d}))
    tot = list(itertools.accumulate(per)); print(f"{nm}: points per level {per}, totals {tot}")
    if nm == 'icosahedron': ok &= per == [1] + [10 * d * d + 2 for d in range(1, 5)] and tot == [1, 13, 55, 147, 309]
print('FINAL ok' if ok else 'FINAL FAIL')
