# Census of DICTO heptahedra on every Bravais lattice (DICTO 7 Dec 2026: "sounds worthwhile"). With Claude (Anthropic). Float.
# Each of the 14 Bravais lattices with generic parameters in its class (irrational-looking values, so no extra symmetry): its own Voronoi
# cell (face count = Fedorov type), the #126 heptahedra of its centre cones (faces split at the foot of the perpendicular), and the number of
# kinds (apex-fixed corner matching, mirror images together). Controls: fcc 1, bcc 2, simple cubic 1 (bcc_hepta.py).
import itertools, numpy as np
src = open('bcc_hepta.py').read(); exec(src.split("bcc = np.array")[0])
def conv(a, b, c, al, be, ga):
    al, be, ga = np.radians([al, be, ga]); ax = np.array([a, 0, 0]); bx = np.array([b * np.cos(ga), b * np.sin(ga), 0])
    cx = c * np.cos(be); cy = c * (np.cos(al) - np.cos(be) * np.cos(ga)) / np.sin(ga); cz = np.sqrt(c * c - cx * cx - cy * cy)
    return np.array([ax, bx, [cx, cy, cz]]).T
C = {'P': [np.eye(3)], 'I': [np.array([[-.5, .5, .5], [.5, -.5, .5], [.5, .5, -.5]]).T], 'F': [np.array([[0, .5, .5], [.5, 0, .5], [.5, .5, 0]]).T],
     'C': [np.array([[.5, .5, 0], [-.5, .5, 0], [0, 0, 1]]).T]}
a, b, c = 1.0, 1.137, 1.291
L = [('triclinic P', conv(a, b, c, 77.3, 84.1, 69.7), 'P'), ('monoclinic P', conv(a, b, c, 90, 103.7, 90), 'P'), ('monoclinic C', conv(a, b, c, 90, 103.7, 90), 'C'),
     ('orthorhombic P', conv(a, b, c, 90, 90, 90), 'P'), ('orthorhombic C', conv(a, b, c, 90, 90, 90), 'C'), ('orthorhombic I', conv(a, b, c, 90, 90, 90), 'I'),
     ('orthorhombic F', conv(a, b, c, 90, 90, 90), 'F'), ('tetragonal P', conv(a, a, c, 90, 90, 90), 'P'), ('tetragonal I', conv(a, a, c, 90, 90, 90), 'I'),
     ('trigonal R', conv(a, a, a, 71.3, 71.3, 71.3), 'P'), ('hexagonal P', conv(a, a, c, 90, 90, 120), 'P'),
     ('cubic P', np.eye(3), 'P'), ('cubic I', np.eye(3), 'I'), ('cubic F', np.eye(3), 'F')]
TY = {6: 'box', 8: 'hexagonal prism', 12: 'RD or elongated dodecahedron', 14: 'truncated octahedron'}
res = {}
for name, A, cen in L:
    B = A @ C[cen][0]; B = B / np.cbrt(abs(np.linalg.det(B))); F = lattice_cell(B); T = tets(F); k = len({kind(t) for t in T}); res[name] = k
    print(f'{name:16s}: cell {len(F):2d} faces ({TY.get(len(F), "?")}), {len(T)} heptahedra in {k} kinds')
ok = res['cubic F'] == 1 and res['cubic I'] == 2 and res['cubic P'] == 1
print('FINAL ok' if ok else 'FINAL FAIL (cubic controls)')
