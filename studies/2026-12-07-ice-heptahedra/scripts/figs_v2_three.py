# Figure (§2): the hexagonal (hh) oxygen cell beside DICTO's three-heptahedra solid in the triangular bipyramid (Theorem 2).
# DICTO 8 Dec 2026. With Claude (Anthropic). The similarity is the EXACT one of exact_same.py (sympy; run here and its FINAL ok required):
# f(x) = Ms (x - CELL[b0]) + SOL[a0], scale 2/3, all 15 corners matched exactly. For drawing, the bipyramid and the three heptahedra are
# carried back by the rotation part of f only (no scaling), so both panels share one orientation and one scale: the solid appears as the
# cell shrunk by 2/3 about its atom. Colours of the three heptahedra label the pieces only. Checks: exact_same.py FINAL ok; scale^2 = 4/9;
# the three pieces' corners include all 15 corners of the solid and their union's hull has 15 corners and 11 faces (7 + 3 + 1).
import io, contextlib, runpy
import numpy as np, sympy as sp
from figs_v2_common import FACE, MARK, hull_polys, shade, card_axes
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
buf = io.StringIO()
with contextlib.redirect_stdout(buf): G = runpy.run_path('exact_same.py', run_name='exact_same')
out = buf.getvalue(); ok = 'FINAL ok' in out and G['sc2'] == sp.Rational(4, 9) and G['allmap']
Ms, CELL, SOL, A, N, O, piece = G['Ms'], G['CELL'], G['SOL'], G['A'], G['N'], G['O'], G['piece']
b0, a0 = G['b'][0], G['a'][0]
Q = np.array(Ms.evalf(), float) / (2 / 3)                         # orthogonal part (det -1)
ok &= np.allclose(Q.T @ Q, np.eye(3), atol=1e-12)
c0 = np.array([float(x) for x in CELL[b0]]); s0 = np.array([float(x) for x in SOL[a0]])
g = lambda y: (2 / 3) * c0 + (np.asarray(y, float) - s0) @ Q        # solid frame -> cell orientation, scale kept: g(f(x)) = (2/3) x
Cf = np.array([[float(t) for t in p] for p in CELL])
pieces = [np.array([g([float(t) for t in p]) for p in piece(O, [A[i], A[(i + 1) % 3], N])]) for i in range(3)]
S = np.unique(np.round(np.vstack(pieces), 9), axis=0)
H = hull_polys(S); hullc = {tuple(np.round(p, 7)) for F in H for p in F}
ok &= len(hullc) == 15 and len(H) == 11 and sorted(len(F) for F in H) == [3] * 7 + [6] * 3 + [9]
ok &= all(np.min(np.linalg.norm(Cf * (2 / 3) - p, axis=1)) < 1e-6 for p in np.array(sorted(hullc)))   # = cell x 2/3 about the atom
bip = [g([float(t) for t in p]) for p in A + [N, -N]]
bip_edges = [(0, 1), (1, 2), (2, 0)] + [(i, j) for i in range(3) for j in (3, 4)]
print(out.strip().splitlines()[-2]); print('drawing checks (hull of the three pieces = cell x 2/3, 15 corners, 7 triangles + 3 hexagons + 1 nine-gon):', ok)
# ---- draw ----
fig = plt.figure(figsize=(11, 5.0)); view = (30, -35); lim = 0.62
cen = np.mean([np.array(b) for b in bip], axis=0) * 0.5
ax = fig.add_axes([0.0, 0.0, 0.48, 0.80], projection='3d')
Hc = hull_polys(Cf)
ax.add_collection3d(Poly3DCollection(Hc, facecolors=[shade(FACE[len(F)], F, 0.92) for F in Hc], edgecolor='k', lw=0.6))
card_axes(ax, lim, cen); ax.view_init(*view)
ax.set_title('hexagonal-ice oxygen cell (a = 1)\n15 corners; 7 triangles, 3 hexagons, 1 nine-gon', fontsize=10)
ax = fig.add_axes([0.5, 0.0, 0.48, 0.80], projection='3d')
PC = ['#b9a37a', '#8fae86', '#9a9cc4']
polys, cols = [], []
for P, col in zip(pieces, PC):
    for F in hull_polys(P): polys.append(F); cols.append(shade(col, F, 0.95))
ax.add_collection3d(Line3DCollection([[bip[i], bip[j]] for i, j in bip_edges], colors=(0.45, 0.45, 0.45), lw=0.9, linestyles='--'))
ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolor=(0.15, 0.15, 0.15), lw=0.5))
card_axes(ax, lim, cen); ax.view_init(*view)
ax.set_title("DICTO's three-heptahedra solid in the bipyramid of edge 1 (dashed)\nthe same 15 corners at ratio 2/3", fontsize=10)
fig.text(0.49, 0.47, '× 2/3', fontsize=13, ha='center')
fig.suptitle('Theorem 2: the hexagonal-ice cell is similar to the three-heptahedra solid (ratio 2/3, all 15 corners matched exactly);'
             '\none orientation and one scale in both panels; the three heptahedra coloured as labels only' + MARK, fontsize=10, y=1.04)
fig.savefig('../figures/figs_v2_three.png', dpi=130, bbox_inches='tight')
print('FINAL ok' if ok else 'FINAL FAIL')
