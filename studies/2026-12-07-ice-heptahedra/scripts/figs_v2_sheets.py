# Figure (§3): the mid-plane sections. DICTO 8 Dec 2026. With Claude (Anthropic). Exact (Fractions), floats only for drawing.
# The mid-plane of a layer passes through the midpoints of its vertical bonds. Drawn: the horizontal faces of the exact cells lying in
# that plane (the faces across vertical neighbours, as in exact_census.py), over a patch of the layer, for one h layer and one c layer
# of the stacking ABCABACBCBABCAB used in exact_census.py. Checks (exact): per lattice cell the faces cover exactly 1 of the h mid-plane
# (one nine-gon and one triangle per lattice cell) and exactly 3/4 of the c mid-plane (one regular hexagon of side 1/2 per site).
from fractions import Fraction as Fr
import numpy as np
from figs_v2_common import exact_cell, hl, real, FACE, MARK
from exact_ice import A1, A2
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
word = 'ABCABACBCBABCAB'
def mid_faces(i):
    """exact horizontal faces in the mid-plane of layer i, one lattice cell's worth (u-coordinates, absolute)."""
    z0 = Fr(i) + Fr(3, 8); out = []
    for j in (i - 1, i, i + 1):
        for k in (0, 1):
            C = exact_cell(word, j, k); X = C['X']
            for q, f in C['faces'].items():
                v = C['nbr'][q]
                if v[2] <= 0 or v[0] != 0 or v[1] != 0: continue          # face across the vertical neighbour above: counted once
                if not all(C['corners'][a][2] + X[2] == z0 for a in f): continue
                out.append([(X[0] + C['corners'][a][0], X[1] + C['corners'][a][1]) for a in f])
    return out
def area(P): return abs(sum(P[t][0] * P[(t + 1) % len(P)][1] - P[(t + 1) % len(P)][0] * P[t][1] for t in range(len(P)))) / 2
pick = {}
for i in range(4, len(word) - 4):
    pick.setdefault(hl(word, i), i)
ok = True; res = {}
for L, i in sorted(pick.items()):
    F = mid_faces(i); cov = sum(area(P) for P in F) / Fr(1, 2)                  # lattice cell u-area 1/2 (real areas share the factor sqrt3)
    sizes = sorted(len(P) for P in F); res[L] = (i, F, cov, sizes)
    ok &= cov == (1 if L == 'h' else Fr(3, 4))
    if L == 'c':                                                                  # regular hexagon of side 1/2: all real sides squared 1/4
        ok &= sizes == [6] and all((P[t][0] - P[t - 1][0]) ** 2 + 3 * (P[t][1] - P[t - 1][1]) ** 2 == Fr(1, 4) for P in F for t in range(6))
    print(f'layer {i} ({L}): faces per site {sizes}; coverage {cov}')
print('h mid-plane covered exactly 1, c mid-plane exactly 3/4 by regular hexagons of side 1/2:', ok)
# ---- draw ----
fig, axs = plt.subplots(1, 2, figsize=(11, 5.4))
for ax, L in zip(axs, ('h', 'c')):
    i, F, cov, sizes = res[L]
    for m in range(-4, 5):
        for n in range(-4, 5):
            sh = (m * A1[0] + n * A2[0], m * A1[1] + n * A2[1])
            for P in F:
                R = np.array([[float(x + sh[0]), float(y + sh[1]) * 3 ** .5] for x, y in P])
                ax.add_patch(Polygon(R, closed=True, facecolor=FACE[len(P)], edgecolor='k', lw=0.6))
    cell = np.array([[0, 0], [1, 0], [1.5, 3 ** .5 / 2], [0.5, 3 ** .5 / 2]]) + np.array([-0.25, -0.2])
    ax.add_patch(Polygon(cell, closed=True, fill=False, edgecolor='k', lw=1.4, ls='--'))
    ax.set_xlim(-1.6, 2.4); ax.set_ylim(-1.5, 2.0); ax.set_aspect('equal'); ax.set_xticks([]); ax.set_yticks([])
    for sp_ in ax.spines.values(): sp_.set_visible(False)
    if L == 'h':
        ax.set_title(f'mid-plane of an h layer: nine-gons and triangles\ncover it exactly (coverage {cov})', fontsize=10)
    else:
        ax.set_title(f'mid-plane of a c layer: regular hexagons of side 1/2\ncover exactly {cov}; across the white rest the cells interlock on slanted faces', fontsize=10)
fig.suptitle('The flat sheets: horizontal faces of the exact cells in the mid-plane of a layer (seen from above; dashed: one lattice cell)' + MARK, fontsize=10)
fig.savefig('../figures/figs_v2_sheets.png', dpi=130, bbox_inches='tight')
print('FINAL ok' if ok else 'FINAL FAIL')
