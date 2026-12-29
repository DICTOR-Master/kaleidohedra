"""Figures of the cap solids, drawn from the exact results (caps.json: true-size corners of the exact hull, faces, face kinds).
Purpose: one picture per cap solid (contact sheets) and a larger sheet of the nine Dehn-zero solids that pass the edge-angle test.
Colours: kept faces of P by polygon (triangle gold, square teal, pentagon violet, hexagon blue, octagon green, decagon rose);
belt faces (parallelograms from an edge of P and an edge of K) lilac; faces of P widened by an edge of K orange;
faces of K kept (the cap triangles) red; a face of P merged with a parallel face of K dark blue; a face of K widened by an edge of P pink.
No exact claim rests on the pictures; they are drawn from the floating corners of the exact hulls.
usage: python render_caps.py RESULTS_DIR FIG_DIR
"""
import sys, os, json
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

R, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
res = json.load(open(os.path.join(R, 'caps.json')))
POLY = {3: '#e3b448', 4: '#4fa39a', 5: '#7b5ea7', 6: '#4a78c2', 8: '#3c9a5f', 10: '#b5546a'}
KIND = {'belt': '#cdbfe6', 'P+edge': '#e8955a', 'cap': '#c8423b', 'P+cap': '#2f4f8f', 'P+cap regular': '#2f4f8f', 'cap+edge': '#e7a1b0'}
LEADS = [8, 9, 10, 11, 12, 13, 50, 53, 75]


def draw(ax, r, elev=20, azim=-62):
    X = np.array(r['corners_float'], float)
    X = X - X.mean(axis=0)
    polys = [X[f] for f in r['faces']]
    cols = [POLY.get(len(f), '#999999') if k == 'P' else KIND.get(k, '#999999') for f, k in zip(r['faces'], r['face_kinds'])]
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='#222222', linewidths=0.45, alpha=1.0))
    m = np.abs(X).max()
    for s in (ax.set_xlim, ax.set_ylim, ax.set_zlim):
        s(-m, m)
    ax.set_box_aspect((1, 1, 1))
    ax.view_init(elev=elev, azim=azim)
    ax.set_axis_off()


def title(i, r):
    return (f"{i}. {r['abbr']} {r['caps']} caps {r['symmetry']}\n{r['V']}/{r['E']}/{r['F']}"
            + ('' if r['equal_edged'] else ' (2e)') + (' D=0' if r['dehn_zero'] else ''))


def sheet(name, idx, cols=6, size=1.9):
    n = len(idx)
    rows = (n + cols - 1) // cols
    fig = plt.figure(figsize=(cols * size, rows * (size + 0.25)), dpi=150)
    for k, i in enumerate(idx):
        ax = fig.add_subplot(rows, cols, k + 1, projection='3d')
        draw(ax, res[i])
        ax.set_title(title(i, res[i]), fontsize=6.2, pad=0)
    fig.subplots_adjust(wspace=0.02, hspace=0.18, left=0.01, right=0.99, top=0.985, bottom=0.005)
    fig.savefig(os.path.join(OUT, name + '.png'))
    plt.close(fig)
    print('wrote', name, n)


PLAT = ('T', 'C', 'O', 'D', 'I')
OCT = ('TT', 'CO', 'TC', 'TO', 'RCO', 'TCO', 'SC')
sheet('caps-platonic', [i for i, r in enumerate(res) if r['abbr'] in PLAT])
sheet('caps-octahedral', [i for i, r in enumerate(res) if r['abbr'] in OCT])
sheet('caps-icosahedral', [i for i, r in enumerate(res) if r['abbr'] not in PLAT + OCT])
# the nine leads, two views each
fig = plt.figure(figsize=(4 * 2.3, 5 * 2.45), dpi=170)
for k, i in enumerate(LEADS):
    for v, (el, az) in enumerate([(20, -62), (70, -30)]):
        ax = fig.add_subplot(5, 4, 2 * k + v + 1, projection='3d')
        draw(ax, res[i], el, az)
        if v == 0:
            ax.set_title(title(i, res[i]).replace('\n', ', '), fontsize=7.5, loc='left', pad=0)
fig.subplots_adjust(wspace=0.0, hspace=0.12, left=0.01, right=0.99, top=0.975, bottom=0.01)
fig.savefig(os.path.join(OUT, 'caps-leads.png'))
plt.close(fig)
print('wrote caps-leads')
