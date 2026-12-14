"""Grid points per level (14 Dec 2026; with Claude (Anthropic)). Distinct points (2/3)(n1 X + n2 Y + n3 Z), n >= 0, n1+n2+n3 = d, over
all cones of a parent: the frequency-d subdivision of the parent scaled by 2d/3. Icosahedron: Mackay's shells (1962), expected
10 d^2 + 2 per shell, totals 1, 13, 55, 147, 309. FINAL ok iff the icosahedron matches."""
import itertools, numpy as np
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    tets = [np.array(T, float) for T in S[nm]]; per = []
    for d in range(5):
        pts = {tuple(np.round(2 / 3 * (n[0] * T[1] + n[1] * T[2] + n[2] * T[3]), 7)) for T in tets
               for n in itertools.product(range(d + 1), repeat=3) if sum(n) == d}
        per.append(len(pts))
    tot = list(np.cumsum(per)); print(f"{nm}: points per level {per}, totals {tot}")
    if nm == 'icosahedron': ok &= per == [1] + [10 * d * d + 2 for d in range(1, 5)] and tot == [1, 13, 55, 147, 309]
print('FINAL ok' if ok else 'FINAL FAIL')
