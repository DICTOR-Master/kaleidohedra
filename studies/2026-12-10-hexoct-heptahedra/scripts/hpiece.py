# The h-tile piece at lambda = 3/8, exactly (DICTO 10 Dec 2026, HexOct and heptahedra study). With Claude (Anthropic).
# Lattice coordinates (u, v, z): Cartesian (u + v/2, v sqrt3/2, z sqrt(2/3)); z in layer units. Prints the exact corners of the
# h-tile pieces and of the c-tile cubes, the faces of each h piece, and compares the h piece with the cube cut at the layer plane.
import sys, os, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-10-29-hexoct-cover/scripts'))
from tiles import tile
D = (2/3) ** .5
cart = lambda p: np.array([float(p[0]) + float(p[1]) / 2, float(p[1]) * 3 ** .5 / 2, float(p[2]) * D])
def corners(X):
    P = np.array([cart(p) for p in X]); h = ConvexHull(P)
    keep = sorted(set(h.vertices)); return [X[i] for i in keep]
for t, w, L in (('c', 'ABC', 1), ('h', 'AB', 0)):
    for k, (kind, up, site, X, _) in enumerate(tile(w, L, Fr(3, 8))[0]):
        C = sorted(set(corners(X)), key=lambda p: (p[2], p[0], p[1]))
        print(f"{t} piece {k}: site {tuple(str(x) for x in site)}; {len(C)} corners (u, v, z):")
        for p in C: print("   ", tuple(str(x) for x in p))
