"""DICTO 16 Dec 2026 ("render it with the cages"): the Star Pyrochlore with its cages see-through. Left: one star (gold), its four
small tetrahedra (blue) and the four LARGE cages on its faces (see-through amber). Right: one SMALL cage (see-through blue) with the
four small tetrahedra on its triangles (the 'small tetrahedral star' DICTO saw). Geometry from star_pyro_cages.py (exact; the cages,
tetrahedra and stars tile space). Solids by the z-buffer renderer; cages drawn over it with the same projection, faces faint, edges
fine. With Claude (Anthropic)."""
import itertools, os, sys, numpy as np
from fractions import Fraction as Fr
exec(open('star_pyro_cages.py').read().split('out = []')[0])
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
GOLDC, CORE2, BLUE = hex2rgb('#d9a521'), hex2rgb('#e8c25a'), hex2rgb('#5f8fc4')
def tr(P, t): return [tuple(p[k] + t[k] for k in range(3)) for p in P]
def faces_xyz(P):
    out = []
    for (n, d), Q in facets(P).items(): out.append(np.array(Q, float))
    return out
def scene(ax, solids, cages, view, title, W=1000, cage_col='#c98a1a'):
    T = []; fid = 0
    for P, col in solids: T += tris_of(P, col, fid); fid += 100
    for P in cages:   # invisible (back-facing) triangles so the frame includes the cages
        Q = np.array(P, float); T += [([Q[0], Q[1], Q[2]], -5, -5, BLUE, view.f.copy()) for _ in [0]] + [([q, q, q], -5, -5, BLUE, view.f.copy()) for q in Q]
    img = np.clip(render3d(T, view, W, W, ring_px=0.01, edge_px=1.6), 0, 1)
    ax.imshow(img, interpolation='lanczos'); ax.axis('off'); ax.set_title(title, fontsize=9.5)
    allp = view.proj(np.vstack([np.array(t, float) for t, *_ in T])); lo, hi = allp[:, :2].min(0), allp[:, :2].max(0); c0 = (lo + hi) / 2
    pad = 0.07; scale = min(W * (1 - 2 * pad) / (hi[0] - lo[0]), W * (1 - 2 * pad) / (hi[1] - lo[1]))
    for P in cages:
        for Q in faces_xyz(P):
            c = Q.mean(0); nrm = np.cross(Q[1] - Q[0], Q[2] - Q[0]); u = Q[0] - c; w = np.cross(nrm, u)
            Q = Q[np.argsort([np.arctan2((q - c) @ w, (q - c) @ u) for q in Q])]
            X = view.proj(Q); x = (X[:, 0] - c0[0]) * scale + W / 2; y = W / 2 - (X[:, 1] - c0[1]) * scale
            ax.fill(x, y, color=cage_col, alpha=0.07, lw=0); ax.plot(np.r_[x, x[:1]], np.r_[y, y[:1]], color=cage_col, lw=0.8, alpha=0.75)
STAR = [TT] + [limb(i, 2) for i in range(4)]
small_at = [tuple(-6 * x for x in b) for b in B4]
smalls = [[tuple(Fr(c[k] + bb[k]) for k in range(3)) for bb in B4] for c in small_at]
large_cages = [cage(tuple(6 * x for x in b))[0] for b in B4]
fig, axs = plt.subplots(1, 2, figsize=(14, 7.4), dpi=150)
solids = [(P, CORE2 if k == 0 else GOLDC) for k, P in enumerate(STAR)] + [(P, BLUE) for P in smalls]
scene(axs[0], solids, large_cages, View(55, 30), 'one star (gold), its four small tetrahedra (blue)\nand the four large cages on its faces (see-through)')
sc = tuple(-12 * x for x in B4[0]); small_cage = cage(sc)[0]
# the four small tetrahedra on the small cage's triangles: centres B with sc = B - 6 b
sm2 = []
for b in B4:
    Bc = tuple(sc[k] + 6 * b[k] for k in range(3)); sm2.append([tuple(Fr(Bc[k] + bb[k]) for k in range(3)) for bb in B4])
scene(axs[1], [(P, BLUE) for P in sm2], [small_cage], View(75, 38), 'one small cage (see-through) with the small tetrahedra on its four\ntriangles - the small tetrahedral star', cage_col='#2f5f99')
fig.suptitle('Star Pyrochlore with its cages: stars, small tetrahedra, large and small cages fill space exactly (per repeat 1000/3 + 8/3 + 2216 + 904 = 3456)', fontsize=10.5)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.93, 0.02, 0.055, 0.055]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'star-pyrochlore-cages.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if os.path.exists(os.path.join(OUT, 'star-pyrochlore-cages.png')) and len(large_cages) == 4 and len(small_cage) == 12 else 'FINAL FAIL')
