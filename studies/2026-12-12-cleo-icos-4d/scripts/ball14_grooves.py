# Grooves for the 14-cap rim-node ball (DICTO 13 Dec: "is there a suitable line configuration as surface grooves which could
# help orient the user", as the other DICTOspheres carry the RD diamonds, the cuboctahedron squares and truncated triangles,
# and 12 pentagons). Same caps as ball14.py (seed 3). (a) the face of each cap: the points of the sphere nearer to it than to
# any other cap (spherical Voronoi), sides per face; (b) the tie lines (caps that touch, ball14.py's list) as grooves: the
# faces of that net. Prints both; FINAL ok if the Voronoi faces close (total sides = 2 x edges, Euler 14 - E + V = 2).
# With Claude (Anthropic).
import numpy as np
src = open('ball14.py').read().split("NAMES += ['closing cap'] * 8")[0]
exec(src)
from scipy.spatial import SphericalVoronoi, ConvexHull
sv = SphericalVoronoi(W, radius=1.0); sv.sort_vertices_of_regions()
sides = [len(r) for r in sv.regions]
NAMES2 = NAMES + ['closing cap'] * 8
print('min angle between caps', round(amin, 2))
print('(a) faces (sides per cap):', {i + 1: s for i, s in enumerate(sides)})
from collections import Counter; print('    counts:', dict(Counter(sides)))
hull = ConvexHull(W); E = set()
for t in hull.simplices:
    for a, b in ((t[0], t[1]), (t[1], t[2]), (t[0], t[2])): E.add((min(a, b), max(a, b)))
touch = amin + 3.0
ties = {(i, j) for i in range(14) for j in range(i + 1, 14) if np.degrees(np.arccos(np.clip(W[i] @ W[j], -1, 1))) <= max(touch, 60.5)}
print('    neighbours across a face side:', len(E), '; of them tied:', len(E & ties), '; ties not neighbours:', len(ties - E))
extra = sorted((i + 1, j + 1, round(float(np.degrees(np.arccos(W[i] @ W[j]))), 1)) for i, j in E - ties)
print('    face sides between caps that are NOT tied:', extra)
# (b) faces of the tie net: count faces by Euler (ties planar on the sphere if no two cross)
V, Et = 14, len(ties); print('(b) tie net: caps 14, ties', Et, '-> faces', 2 - V + Et, '; degrees', dict(Counter(sum(1 for t in ties if k in t) for k in range(14))))
ok = sum(sides) == 2 * len(E) and 14 - len(E) + len(sv.vertices) == 2
print('FINAL ok' if ok else 'FINAL fail')
