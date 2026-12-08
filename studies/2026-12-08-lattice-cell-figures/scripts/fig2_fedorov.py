# DICTO · dictospheres.com — Figure: the five Fedorov cell types cut into DICTO heptahedra (Theorem 2's cut: centre cones, each face
# split at its centre = the foot of the perpendicular, each cone tetrahedron cut as in #126 with the centre corner kept), pieces coloured
# by kind. Samples: census.py's (float, generic parameters) for the truncated octahedron (triclinic P), hexagonal prism (monoclinic P)
# and box (orthorhombic P); the gap pilot's elongated dodecahedron (tetragonal I, c/a = 2, make_cells.py); fcc's rhombic dodecahedron
# (exact: integer lattice, rational corners; its kind count is also checked in Fractions). Asserted: pieces = sum of the face sides;
# kinds = the census table (18, 9, 6, 1) and, for the elongated dodecahedron, 3 (not in the table; at most 14 by Theorem 2).
# Kinds by the Gram matrix of the three edge vectors from the kept corner up to simultaneous permutation, rounded keys checked against a
# tolerance clustering. Writes renders/html/fig2.html (one scene per cell). With Claude (Anthropic).
import os, json
from fractions import Fraction
import numpy as np
from common import *

OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
g = census_env(); conv, C, a, b, c, lattice_cell = g['conv'], g['C'], g['a'], g['b'], g['c'], g['lattice_cell']
CASES = [('truncated octahedron', 'triclinic P', conv(a, b, c, 77.3, 84.1, 69.7), 'P', 18, 14),
         ('elongated dodecahedron', 'tetragonal I, c/a = 2', conv(a, a, 2.0, 90, 90, 90), 'I', 3, 12),
         ('rhombic dodecahedron', 'cubic F (fcc)', np.eye(3), 'F', 1, 12),
         ('hexagonal prism', 'monoclinic P', conv(a, b, c, 90, 103.7, 90), 'P', 9, 8),
         ('box', 'orthorhombic P', conv(a, b, c, 90, 90, 90), 'P', 6, 6)]
DIRS = [[0.30, 0.45, 0.84], [0.55, 0.30, 0.78], [0.42, 0.30, 0.86], [0.35, 0.55, 0.76], [0.45, 0.38, 0.81]]
scenes, info, ok = [], [], True
for (name, lat, A, cen, kexp, fexp), dv in zip(CASES, DIRS):
    B = A @ C[cen][0]; B = B / np.cbrt(abs(np.linalg.det(B))); F = lattice_cell(B); T = face_cones(F)
    lab, k = kinds_checked(T); sides = sum(len(f) for _, f in F); E = sides // 2
    ok &= len(F) == fexp and len(T) == sides and k == kexp and k <= E // 2
    if name == 'rhombic dodecahedron':                                           # exact recount in Fractions (corners are rational)
        fr = lambda p: [Fraction(float(x)).limit_denominator(1000) for x in p / np.cbrt(4)]   # undo the volume scaling: fcc corners in Q
        kx = {gram_key([Fraction(0)] * 3, fr(S), fr(P), fr(Q), nd=None) for _, S, P, Q, _ in T}; ok &= len(kx) == 1
    R = max(np.linalg.norm(p) for _, f in F for p in f); parts = []
    for t, l in zip(T, lab):
        n = t[1] / np.linalg.norm(t[1]); parts.append(hepta_part(t, KIND[l], shift=0.035 * R * n, shrink=0.95, rad=0.0030))
    P = np.vstack([np.array(p['v']) for p in parts]); Ex, d = frame(P, dv, 1.06)
    scenes.append({'E': Ex, 'dir': d, 'parts': parts}); info.append((name, lat, len(F), len(T), k))
    print(f'{name} ({lat}): {len(F)} faces, {len(T)} pieces = sum of face sides {sides}, {k} kinds (bound {E // 2})')
write(os.path.join(OUT, 'fig2.html'), scenes); json.dump(info, open(os.path.join(OUT, 'fig2.json'), 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
