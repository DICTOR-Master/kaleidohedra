"""Figures of the stretches, drawn from the exact results (stretches.json: corners of the equal-edged stretch, faces from
the exact hull).  Purpose: one picture per stretch (contact sheets) and larger pictures of the regular-faced and five-fold rows.
Colours: kept faces by polygon (triangle gold, square teal, pentagon violet, hexagon blue, octagon green, decagon rose);
belt faces (rhombi and belt squares) lilac; faces of P lying along the slide, widened, orange.  The slide axis is vertical.
usage: python render.py RESULTS_DIR FIG_DIR
"""
import sys, os, json
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

R, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
res = json.load(open(os.path.join(R, 'stretches.json')))
COL = dict(triangle='#e3b448', square='#4fa39a', pentagon='#7b5ea7', hexagon='#4a78c2', octagon='#3c9a5f', decagon='#b5546a',
           belt='#cdbfe6', stretched='#e8955a')


def frame(axis):
    z = np.array(axis, float)
    z /= np.linalg.norm(z)
    t = np.array([1.0, 0.3, 0.1])
    x = t - (t @ z) * z
    x /= np.linalg.norm(x)
    y = np.cross(z, x)
    return np.array([x, y, z])


def draw(ax, r, elev=18, azim=-60):
    X = np.array(r['corners_float'])
    X = X - X.mean(axis=0)
    X = X @ frame(r['axis_float']).T
    polys = [X[f] for f in r['faces']]
    cols = [COL.get(k, '#999999') for k in r['face_kinds']]
    pc = Poly3DCollection(polys, facecolors=cols, edgecolors='#222222', linewidths=0.5, alpha=1.0)
    ax.add_collection3d(pc)
    m = np.abs(X).max()
    for s in (ax.set_xlim, ax.set_ylim, ax.set_zlim):
        s(-m, m)
    ax.set_box_aspect((1, 1, 1))
    ax.view_init(elev=elev, azim=azim)
    ax.set_axis_off()


def title(r):
    return f"{r['solid']}\n{r['axis']}-fold" + ('' if r['equal_edged'] else ' (2e edges)') + (' · regular-faced' if r['regular_faced'] else '')


# contact sheets: Platonic, octahedral Archimedean, icosahedral Archimedean
groups = [('sheet-platonic', [r for r in res if r['kind'] == 'Platonic']),
          ('sheet-octahedral', [r for r in res if r['kind'] == 'Archimedean' and r['field'] in ('Q', 'Q(sqrt2)', 'Q(t)')]),
          ('sheet-icosahedral', [r for r in res if r['kind'] == 'Archimedean' and r['field'] in ('Q(phi)', 'Q(xi)')])]
for name, rs in groups:
    n = len(rs)
    cols = 3
    rows = (n + cols - 1) // cols
    fig = plt.figure(figsize=(cols * 2.6, rows * 2.75), dpi=150)
    for k, r in enumerate(rs):
        ax = fig.add_subplot(rows, cols, k + 1, projection='3d')
        draw(ax, r)
        ax.set_title(title(r), fontsize=7.5, pad=0)
    fig.subplots_adjust(wspace=0.02, hspace=0.12, left=0.01, right=0.99, top=0.97, bottom=0.01)
    fig.savefig(os.path.join(OUT, name + '.png'))
    plt.close(fig)
    print('wrote', name)

# larger: the four regular-faced stretches, and the eight five-fold rows (two views each)
for name, rs in [('regular-faced', [r for r in res if r['regular_faced']]),
                 ('five-fold', [r for r in res if r['axis'] == 5])]:
    n = len(rs)
    fig = plt.figure(figsize=(2 * 2.4 * 2, ((n + 1) // 2) * 2.5), dpi=170)
    for k, r in enumerate(rs):
        for v, (el, az) in enumerate([(15, -60), (75, -60)]):
            ax = fig.add_subplot((n + 1) // 2, 4, 2 * k + v + 1, projection='3d')
            draw(ax, r, el, az)
            if v == 0:
                ax.set_title(r['solid'] + f", {r['axis']}-fold", fontsize=8, loc='left', pad=0)
    fig.subplots_adjust(wspace=0.0, hspace=0.1, left=0.01, right=0.99, top=0.96, bottom=0.01)
    fig.savefig(os.path.join(OUT, name + '.png'))
    plt.close(fig)
    print('wrote', name)
