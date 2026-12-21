# Renders of the corner variants (21 Dec 2026; with Claude (Anthropic)): row 1 the body (cones from one corner, #126 face split, each
# cut as in #126), row 2 body + whole shell 1 (pieces moved outward + the same piece turned in each window). Element colours
# (D violet, I blue, C green, T red, O yellow); turned window pieces in a darker shade. Usage: render_corner.py OUT.pdf
import sys; OUT = sys.argv[1]; sys.argv = [sys.argv[0], 'none']
src = open('whole_shells.py').read().split("if mode == 'check':")[0]; exec(src)
BODIES = {nm: setup(nm) for nm in ORDER}
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from matplotlib.patches import Patch
COL = dict(dodecahedron='#8a5cc4', icosahedron='#3a70cd', cube='#488e48', tetrahedron='#cd3e28', octahedron='#e8c852')
LET = dict(dodecahedron='D', icosahedron='I', cube='C', tetrahedron='T', octahedron='O')
fig = plt.figure(figsize=(16.5, 7.6))
fig.text(0.5, 0.975, "DICTO Heptahedra grown from a corner: the corner variants of the five Platonic solids", ha='center', va='top', fontsize=16, weight='bold')
fig.text(0.5, 0.935, "Each solid cut into cones from one corner (black dot) over the far faces (#126's face split); every cone cut at three corners by a third, keeping the corner.\n"
         "Top: the body.  Bottom: body + whole shell 1 (pieces moved outward, and the same piece turned, filling each window). Checked exactly to whole shell 3: no overlaps, no gaps.",
         ha='center', va='top', fontsize=9)
for k, nm in enumerate(ORDER):
    body, scale, _ = BODIES[nm]; base = np.array(matplotlib.colors.to_rgb(COL[nm])); dark = base * 0.5
    for row, D in enumerate((0, 1)):
        ax = fig.add_axes([0.005 + 0.198 * k, 0.47 - 0.43 * row, 0.19, 0.38], projection='3d')
        polys = []; cols = []
        for T in body:
            for d in range(D + 1):
                for n in comps(d):
                    P, _n = poly(T, 'H', tuple(2 * x for x in n)); polys.append((fl(P), base))
                if d >= 1:
                    for m in comps(d - 1):
                        P, _n = poly(T, 'W', tuple(2 * x for x in m)); polys.append((fl(P), dark))
        allp = np.vstack([p for p, c in polys]) * scale; ctr = (allp.max(0) + allp.min(0)) / 2; R = np.abs(allp - ctr).max()
        for P, c in polys:
            P = P * scale - ctr; faces = [P[F] for F in FACES]
            # order each face's corners round its centre
            fs = []
            for f in faces:
                cc = f.mean(0); nrm = np.cross(f[1] - f[0], f[2] - f[0]); u = f[0] - cc; w = np.cross(nrm, u)
                fs.append(f[np.argsort([np.arctan2(np.dot(x - cc, w), np.dot(x - cc, u)) for x in f])])
            ax.add_collection3d(Poly3DCollection(fs, facecolor=c, edgecolor='k', lw=0.25, alpha=1.0))
        ax.scatter(*(-ctr), s=40, color='k', depthshade=False, zorder=10)
        ax.set_xlim(-R, R); ax.set_ylim(-R, R); ax.set_zlim(-R, R); ax.set_box_aspect((1, 1, 1)); ax.view_init(elev=24, azim=-52); ax.set_axis_off()
        npc = len(body) * (1 if D == 0 else 5)
        ax.set_title(f"{LET[nm]} {nm.capitalize()}: " + (f"body, {len(body)} piece" + ("s" if len(body) > 1 else "") if D == 0 else f"+ whole shell 1, {npc} pieces"), fontsize=10)
fig.legend(handles=[Patch(facecolor='#999999', edgecolor='k', label='body piece / piece moved outward (element colour)'),
                    Patch(facecolor='#4d4d4d', edgecolor='k', label='the same piece turned, filling a window (darker shade)')], loc='lower center', ncol=2, fontsize=9, frameon=False)
fig.text(0.995, 0.005, "DICTO's construction (#126); corner variants and renders with Claude (Anthropic)", ha='right', fontsize=7)
fig.savefig(OUT); print('saved', OUT)
