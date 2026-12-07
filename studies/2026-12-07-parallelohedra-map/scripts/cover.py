# Direct tiling test (the decisive one): translates of the cell by the lattice of its 3 shortest independent face translations; volume
# ratio and random-point coverage. Applied to the DICTO FCC cell (skewed RD), skewed ED #16 and #18, with RD and TO controls.
# With Claude (Anthropic). Float.
import itertools, numpy as np
from scipy.spatial import ConvexHull, Delaunay
exec(open('place.py').read().split("TYPE = {")[0])
def test(Z):
    V, F = zonotope(Z); T = [2 * cF for _, cF, _ in F]; best = None
    for tri in itertools.combinations(sorted(T, key=np.linalg.norm)[:14], 3):
        d = abs(np.linalg.det(np.array(tri)))
        if d > 1e-6 and (best is None or d < best[0]): best = (d, np.array(tri).T)
    B = best[1]; volC = ConvexHull(V).volume; D = Delaunay(V); rng = np.random.default_rng(3); pts = rng.uniform(-.5, .5, size=(3000, 3)) @ B.T
    cov = np.zeros(len(pts), int)
    for m in itertools.product(range(-3, 4), repeat=3): cov += (D.find_simplex(pts - B @ np.array(m)) >= 0)
    return volC / best[0], int(np.sum(cov == 0)), int(np.sum(cov >= 2))
ok = True
for name, Z in (('CONTROL RD', [unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]),
                ('CONTROL truncated octahedron', [unit(v) for v in ([1, 1, 0], [1, -1, 0], [1, 0, 1], [1, 0, -1], [0, 1, 1], [0, 1, -1])]),
                ('DICTO skewed RD (DICTO FCC)', D4), ('DICTO skewed ED #16', D4 + [E16]), ('DICTO skewed ED #18', D4 + [E18])):
    r, gaps, dbl = test(Z); tiles = abs(r - 1) < 1e-9 and gaps == 0 and dbl == 0
    print(f'{name}: volume ratio {r:.9f}; points uncovered {gaps}, covered twice+ {dbl} -> ' + ('TILES by translations' if tiles else 'does not tile with this lattice'))
    if name.startswith('CONTROL'): ok &= tiles
print('FINAL ok' if ok else 'FINAL FAIL (control)')
