# Q1 exact (DICTO 10 Dec 2026): at lambda = 3/8 each c-tile piece is a cube of edge 1/sqrt2 with its body diagonal along the
# stacking axis; and the h piece = that cube squared off at the layer plane (exact volumes). With Claude (Anthropic).
# Squared distances in lattice coordinates (u, v, z) are rational: (du + dv/2)^2 + 3 dv^2/4 + 2 dz^2/3.
import sys, os, itertools
from fractions import Fraction as Fr
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-10-29-hexoct-cover/scripts'))
from tiles import tile
d2 = lambda p, q: (p[0]-q[0] + (p[1]-q[1])/2)**2 + Fr(3, 4)*(p[1]-q[1])**2 + Fr(2, 3)*(p[2]-q[2])**2
def is_cube_vertical(C):
    if len(C) != 8: return False
    D = sorted(d2(p, q) for p, q in itertools.combinations(C, 2)); e = D[0]
    if not (D[:12] == [e]*12 and D[12:24] == [2*e]*12 and D[24:] == [3*e]*4): return False, e
    top, bot = max(C, key=lambda p: p[2]), min(C, key=lambda p: p[2])
    vertical = top[0] == bot[0] and top[1] == bot[1] and d2(top, bot) == 3*e   # same (u, v): the diagonal is vertical
    return vertical, e
def corners(X):
    import numpy as np; from scipy.spatial import ConvexHull
    cart = lambda p: [float(p[0]) + float(p[1])/2, float(p[1])*3**.5/2, float(p[2])*(2/3)**.5]
    h = ConvexHull(np.array([cart(p) for p in X])); return sorted({tuple(X[i]) for i in h.vertices})
ok = True
c = tile('ABC', 1, Fr(3, 8))[0]; h = tile('AB', 0, Fr(3, 8))[0]
for k, piece in enumerate(c):
    C = corners(piece[3]); v, e = is_cube_vertical(C); print(f"c piece {k}: cube with vertical body diagonal {v}, edge^2 = {e}"); ok &= v and e == Fr(1, 2)
# h piece 1 = (cube 1 with z >= 0) plus the projections of its three z = 1/2 corners to z = 0
C1 = set(corners(c[1][3])); H1 = set(corners(h[1][3]))
keep = {p for p in C1 if p[2] >= 0}; ring = {p for p in C1 if p[2] == Fr(1, 2)}; proj = {(p[0], p[1], Fr(0)) for p in ring}
print("h piece 1 corners = cube corners with z >= 0, plus the 3 ring corners dropped to z = 0:", H1 == keep | proj); ok &= H1 == keep | proj
# h piece 0 is the mirror of h piece 1 in the layer plane z = 0
H0 = set(corners(h[0][3])); print("h piece 0 = mirror of h piece 1 in z = 0:", H0 == {(p[0], p[1], -p[2]) for p in H1}); ok &= H0 == {(p[0], p[1], -p[2]) for p in H1}
print("FINAL ok" if ok else "FINAL FAIL")
