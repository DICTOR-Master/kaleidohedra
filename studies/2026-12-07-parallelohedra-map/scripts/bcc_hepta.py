# BCC (DICTO 7 Dec 2026: "what about bcc"): heptahedra of the truncated octahedron (bcc's own Voronoi cell) vs bcc reached as the Bain
# image of fcc's RD tiling; simple cubic's cube as reference. With Claude (Anthropic). Float. Same cut and kind test as sheared_hepta.py.
import itertools, numpy as np
src = open('sheared_hepta.py').read(); exec(src.split("# a cubic frame")[0])
def lattice_cell(B):
    pts = [B @ np.array(m) for m in itertools.product(range(-3, 4), repeat=3)]; P = np.array(pts); j = int(np.argmin(np.linalg.norm(P, axis=1)))
    return cell_polys(P, j)
bcc = np.array([[-1, 1, 1], [1, -1, 1], [1, 1, -1]]).T * 0.5; sc = np.eye(3); fcc = np.array([[0, 1, 1], [1, 0, 1], [1, 1, 0]]).T * 0.5
for name, B in (('fcc (RD)', fcc), ('bcc (truncated octahedron)', bcc), ('simple cubic (cube)', sc)):
    F = lattice_cell(B / np.cbrt(abs(np.linalg.det(B)))); T = tets(F)
    print(f'{name}: {len(F)} faces, {len(T)} heptahedra in {len({kind(t) for t in T})} kinds')
print('bcc as the Bain image of the fcc RD tiling: 12 kinds per RD (sheared_hepta.py)')
print('FINAL ok' if len(lattice_cell(bcc)) == 14 else 'FINAL FAIL')
