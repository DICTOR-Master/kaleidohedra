# The 4 KEYED oxygen cells rendered from the EXACT cells, with the key exactly as defined and checked in exact_key.py (DICTO 8 Dec 2026).
# With Claude (Anthropic). Each cell drawn for an upper atom (its vertical bond, and the horizontal face across it, at the bottom).
# On each slanted hexagon: the two corners on the side away from the vertical bond (here the upper two) carry BUMPS of the cell's own
# letter, the two corners toward it (lower two) carry SOCKETS of the neighbour letter, the two level corners stay bare.
# Drawn: bump = small pyramid out of the face near its corner, socket = small pyramid into the face (h tall, red; c low, blue).
# Shapes and sizes of the key are illustrative; only which corner carries which mark is the definition.
import numpy as np
from exact_ice import exact_cell, hl, SF
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
WORDS = {'cc': 'ABCABCA', 'hh': 'BABABAB', 'hc': 'CABABCA', 'ch': 'ABCABAB'}   # atom: upper atom of layer 3 (own A, bonded side B)
H = {'h': (0.11, (0.85, 0.30, 0.30)), 'c': (0.055, (0.25, 0.45, 0.85))}
NAMES = {'cc': 'cubic, cubic', 'hh': 'hexagonal, hexagonal', 'hc': 'hexagonal then cubic', 'ch': 'cubic then hexagonal'}
fig = plt.figure(figsize=(16, 4.9)); ok = True
for j, t in enumerate(['cc', 'hh', 'hc', 'ch']):
    w = WORDS[t]; ok &= hl(w, 3) + hl(w, 4) == t
    C = exact_cell(w, 3, 1); R = np.array([[float(x) for x in p] for p in C['corners']]) * SF
    polys, cols = [], []; az = None
    for q, f in C['faces'].items():
        F = R[f]; v = C['nbr'][q]; n = np.array([float(x) for x in v]) * SF; n /= np.linalg.norm(n)
        polys.append(F); cols.append((0.88, 0.85, 0.76, 0.5) if len(f) != 9 else (0.92, 0.80, 0.78, 0.5))
        if len(f) != 6 or (v[0], v[1]) == (0, 0): continue                       # keys only on slanted hexagons
        zc = sum(C['corners'][a][2] for a in f) / 6; ctr = F.mean(0)
        if az is None: az = np.degrees(np.arctan2(n[1], n[0])) + 6; el = np.degrees(np.arcsin(n[2])) + 4           # look at one keyed hexagon nearly face-on
        for a, P in zip(f, F):
            z = C['corners'][a][2]
            if z == zc: continue
            bump = z > zc; letter = t[0] if bump else t[1]; hgt, col = H[letter]
            cen = ctr + 0.62 * (P - ctr); e1 = 0.2 * (P - ctr); e2 = 0.2 * np.cross(n, P - ctr)
            tri = [cen + e1, cen - 0.5 * e1 + 0.87 * e2, cen - 0.5 * e1 - 0.87 * e2]
            apex = cen + (1 if bump else -1) * hgt * n
            for s in range(3): polys.append(np.array([tri[s], tri[(s + 1) % 3], apex])); cols.append(col + ((1.0,) if bump else (0.8,)))
    ax = fig.add_subplot(1, 4, j + 1, projection='3d')
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolor=(0.15, 0.15, 0.15), lw=0.45))
    lim = 0.45; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1)); ax.view_init(el, az); ax.set_axis_off()
    ax.set_title(f'{NAMES[t]}\nbumps {t[0]}, sockets {t[1]}', fontsize=10)
fig.suptitle('The four keyed oxygen cells: vertical bond at the bottom; on each slanted hexagon bumps on the two upper corners, sockets on the two lower (h tall red, c low blue)  ·  DICTO', fontsize=10.5)
fig.savefig('../figures/ice_cells_keyed.png', dpi=120, bbox_inches='tight'); print('FINAL ok' if ok else 'FINAL FAIL (word letters)')
