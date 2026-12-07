# Step 3: the 4 KEYED oxygen cells rendered (DICTO 7 Dec 2026). With Claude (Anthropic). On each slanted bond hexagon: a BUMP over the
# far half (the 3 consecutive corners farthest in height from the cell's centre) shaped by the cell's own letter, and a SOCKET over the
# near half shaped by its neighbour letter (h: tall, red; c: low, blue). Bumps and sockets are pyramids over half-size triangles
# (drawn; volume-neutral pairing across a contact). Horizontal faces (nine-gon / hexagon) carry no key.
import itertools, numpy as np
exec(open('render_ice_cells.py').read().split('import matplotlib')[0])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
H = {'h': (0.10, (0.85, 0.30, 0.30)), 'c': (0.05, (0.25, 0.45, 0.85))}
def keyed(F, t):
    polys, cols = [], []
    for f in F:
        n = np.cross(f[1] - f[0], f[2] - f[0]); n /= np.linalg.norm(n)
        if n @ f.mean(0) < 0: n = -n
        polys.append(f); cols.append((0.85, 0.82, 0.72, 0.85))
        if len(f) != 6 or abs(abs(n[2]) - 1) < 1e-6: continue          # keys only on slanted hexagons
        best = max(range(6), key=lambda s: sum(abs(f[(s + q) % 6][2]) for q in range(3)))
        far = [f[(best + q) % 6] for q in range(3)]; near = [f[(best + 3 + q) % 6] for q in range(3)]
        fc = f.mean(0)
        for half, letter, sign in ((far, t[0], 1), (near, t[1], -1)):
            tri = [fc + 0.55 * (p - fc) for p in half]; cen = np.mean(tri, 0); hgt, col = H[letter]
            apex = cen + sign * hgt * n
            for a, b in ((0, 1), (1, 2), (2, 0)): polys.append(np.array([tri[a], tri[b], apex])); cols.append(col + ((1.0,) if sign > 0 else (0.45,)))
    return polys, cols
fig = plt.figure(figsize=(16, 4.8)); names = {'cc': 'cubic, cubic', 'hh': 'hexagonal, hexagonal', 'hc': 'hexagonal then cubic', 'ch': 'cubic then hexagonal'}
cellsF = {}
Pq, lq = build(list('ABCABCABCABC')); iq = {l: t for t, l in enumerate(lq)}; cellsF['cc'] = polys(Pq, iq[(6, 0, 0, 0)])
Pq, lq = build(list('ABABABABABAB')); iq = {l: t for t, l in enumerate(lq)}; cellsF['hh'] = polys(Pq, iq[(6, 0, 0, 0)])
for key, name in ((('h', 'c'), 'hc'), (('c', 'h'), 'ch')): i, kk = want[key]; cellsF[name] = polys(P, idx[(i, kk, 0, 0)])
for j, t in enumerate(['cc', 'hh', 'hc', 'ch']):
    pl, cl = keyed(cellsF[t], t); ax = fig.add_subplot(1, 4, j + 1, projection='3d')
    ax.add_collection3d(Poly3DCollection(pl, facecolors=cl, edgecolor=(0.2, 0.2, 0.2), lw=0.4))
    lim = 0.5; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1)); ax.view_init(16, 35); ax.set_axis_off()
    ax.set_title(f'{names[t]}\nbump {t[0]} · socket {t[1]}', fontsize=10)
fig.suptitle('The four KEYED oxygen cells of ice (swap key on slanted hexagons: bump = own letter, socket = neighbour letter; red h tall, blue c low)  ·  DICTO', fontsize=10.5)
fig.savefig('../figures/ice_cells_keyed.png', dpi=110, bbox_inches='tight'); print('FINAL ok' if len(cellsF) == 4 else 'FINAL FAIL')
