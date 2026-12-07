# The 8 octant pieces of the gap (d) space (DICTO 7 Dec 2026: "do the octants have a form? is it a kind of invisible void Vacuus?").
# Piece = (hull(Sunstar) ∩ octant) minus (D0 ∩ octant). Faces: outer (hull), inner (D0, facing the void), and three cut faces on the
# coordinate planes (Pacioli's planes = the octahedron's Vacuus). Checks: the 8 pieces congruent (by the 3-fold turn and the
# coordinate reflections); volume = space / 8. Render ../figures/gap_d_octant.png. With Claude (Anthropic). Float.
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
hD = ConvexHull(D0); DnE, DhE = hD.equations[:, :3], -hD.equations[:, 3]
def clip(n, h, s):                                   # polytope {n.x <= h} ∩ octant with signs s
    N = np.vstack([n, -np.diag(s)]); d = np.r_[h, np.zeros(3)]
    V = HalfspaceIntersection(np.c_[N, -d], 0.05 * np.array(s, float)).intersections
    U = []
    for p in V:
        if not any(np.linalg.norm(p - q) < 1e-9 for q in U): U.append(p)
    return N, d, np.array(U)
def faces(N, d, V, keep):
    F = []
    for i in keep:
        on = np.array([p for p in V if abs(N[i] @ p - d[i]) < 1e-9])
        if len(on) < 3: continue
        c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(N[i], u)
        F.append(on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))])
    return F
s = (1, 1, 1)
NA, dA, VA = clip(Hn, Hh, s); NB, dB, VB = clip(DnE, DhE, s)
outer = faces(NA, dA, VA, range(len(Hn))); inner = faces(NB, dB, VB, range(len(DnE)))
cutA = faces(NA, dA, VA, range(len(Hn), len(Hn) + 3)); cutB = faces(NB, dB, VB, range(len(DnE), len(DnE) + 3))
vol = ConvexHull(VA).volume - ConvexHull(VB).volume
print(f'octant piece: outer faces {len(outer)} (sides {[len(f) for f in outer]}), inner faces toward D0 {len(inner)} (sides {[len(f) for f in inner]}), '
      f'3 cut faces (outer outline sides {[len(f) for f in cutA]}, minus inner {[len(f) for f in cutB]})')
print(f'volume {vol:.6f}; x 8 = {8 * vol:.6f}')
vols = []
for s2 in itertools.product((1, -1), repeat=3):
    a = clip(Hn, Hh, s2)[2]; b = clip(DnE, DhE, s2)[2]; vols.append(ConvexHull(a).volume - ConvexHull(b).volume)
    sa = np.sort(np.round(np.abs(a), 6), axis=0); sa0 = np.sort(np.round(VA, 6), axis=0)
print('8 octant volumes equal:', np.ptp(vols) < 1e-9)
# outer faces that are whole hull faces vs cut; corners of the piece
P = np.unique(np.round(np.vstack([VA, VB]), 9), axis=0); print(f'piece corners (outer {len(VA)}, inner {len(VB)})')
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
fig = plt.figure(figsize=(11, 5.2))
for k, (el, az) in enumerate([(22, 35), (22, 215)]):
    ax = fig.add_subplot(1, 2, k + 1, projection='3d')
    ax.add_collection3d(Poly3DCollection(outer, facecolor=(0.78, 0.70, 0.55, 0.55), edgecolor='k', lw=0.5))
    ax.add_collection3d(Poly3DCollection(inner, facecolor=(0.54, 0.36, 0.77, 0.85), edgecolor='k', lw=0.5))
    ax.add_collection3d(Poly3DCollection(cutA, facecolor=(0.85, 0.85, 0.85, 0.25), edgecolor=(0.3, 0.3, 0.3), lw=0.6, linestyle='--'))
    ax.set_xlim(0, 3.2); ax.set_ylim(0, 3.2); ax.set_zlim(0, 3.2); ax.set_box_aspect((1, 1, 1)); ax.view_init(el, az); ax.set_axis_off()
fig.suptitle('One of the 8 equal octant pieces of the space between D0 (violet, inner) and the Sunstar\'s hull (sand, outer);\n'
             'grey dashed: the three cuts on Pacioli\'s planes (the octahedron\'s Vacuus)  ·  DICTO', fontsize=10)
fig.savefig('../figures/gap_d_octant.png', dpi=110, bbox_inches='tight')
print('FINAL ok' if np.ptp(vols) < 1e-9 and abs(8 * vol - (ConvexHull(np.vstack(sun)).volume - hD.volume)) < 1e-6 else 'FINAL FAIL')
