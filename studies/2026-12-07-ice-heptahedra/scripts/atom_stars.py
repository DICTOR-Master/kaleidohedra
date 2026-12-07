# Atom stars (DICTO 7 Dec 2026: "the heptahedra h and c stars", "atom ones"): the #126 heptahedra of one atom's cell assembled round the
# atom (cubic-cubic cell: 60 pieces; hexagonal-hexagonal cell: 48), drawn whole, so the notches left by the cut corners show; volume share
# checked (8/9 of the cell). Faces split at their centroid (the foot of the perpendicular can lie off-centre on the mixed faces). With Claude (Anthropic). Float.
import itertools, numpy as np
exec(open('ice_kinds2.py').read().split('for label, fn in')[0])
from scipy.spatial import ConvexHull
def hepta(T):
    O, F, A, B = T; P = [O]
    for i, X in enumerate((F, A, B)):
        others = [O] + [Y for j, Y in enumerate((F, A, B)) if j != i]
        P += [X + (Y - X) / 3 for Y in others]
    return np.array(P)
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
fig = plt.figure(figsize=(12, 5.6)); ok = True
for j, (name, title, col) in enumerate((('cc', 'c atom (cubic layers): 60 heptahedra', (0.40, 0.60, 0.85)), ('hh', 'h atom (hexagonal layers): 48 heptahedra', (0.85, 0.45, 0.40)))):
    F = cellsF[name]; T = tets(F); polys = []; vol = 0
    for t in T:
        H = hepta(t); h = ConvexHull(H); vol += h.volume
        for s in h.simplices: polys.append(H[s])
    cellvol = ConvexHull(np.vstack(F)).volume; share = vol / cellvol; ok &= abs(share - 8 / 9) < 1e-6
    ax = fig.add_subplot(1, 2, j + 1, projection='3d')
    ax.add_collection3d(Poly3DCollection(polys, facecolors=[col + (0.95,)] * len(polys), edgecolor=(0.15, 0.15, 0.15, 0.25), lw=0.15))
    lim = 0.42; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1)); ax.view_init(16, 30); ax.set_axis_off()
    ax.set_title(f'{title}\nvolume {share:.4f} of the cell (8/9 = 0.8889)', fontsize=10)
fig.suptitle('Atom stars: one atom\'s DICTO heptahedra assembled (stacking axis vertical)  ·  DICTO', fontsize=11)
fig.savefig('../figures/atom_stars.png', dpi=110, bbox_inches='tight'); print('FINAL ok' if ok else 'FINAL FAIL (volume share)')
