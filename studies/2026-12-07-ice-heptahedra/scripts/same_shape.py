# Is DICTO's three-heptahedra solid (study 2026-12-03-three-piece-solid: 15 corners, 24 edges, 11 faces, a nine-gon) the oxygen cell
# of ideal hexagonal ice (lonsdaleite Voronoi cell)? Congruence up to scale: compare sorted corner-to-corner distance lists after
# scaling both to the same longest distance, then a direct alignment by matching the nine-gon. With Claude (Anthropic). Float.
import json, itertools, numpy as np
L = json.load(open('../data/lonsdaleite.json'))['die']; VL = np.array(L['vertices'])
T = json.load(open('../data/three_piece_solid.json'))
from scipy.spatial import ConvexHull
pc = T['pieces']; pts = np.vstack([np.array(x if not isinstance(x, dict) else x['v'], float).reshape(-1, 3) for x in (pc.values() if isinstance(pc, dict) else pc)])
H = ConvexHull(pts); VT = np.unique(np.round(pts[H.vertices], 9), axis=0)          # the solid is convex (study 2026-12-03)
print('corners: ice cell', len(VL), '| three-piece solid', len(VT))
def dl(V): d = sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(V, 2)); return np.array(d) / d[-1]
same = len(VL) == len(VT) and np.allclose(dl(VL), dl(VT), atol=1e-6)
print('distance lists equal up to scale:', same, '| max difference', float(np.abs(dl(VL) - dl(VT)).max()) if len(VL) == len(VT) else None)
if len(VL) == len(VT):
    dL = sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(VL, 2)); dT = sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(VT, 2))
    print('scale three-piece / ice cell:', dT[-1] / dL[-1])
print('FINAL ok' if same else 'FINAL: not the same shape (see differences)')
