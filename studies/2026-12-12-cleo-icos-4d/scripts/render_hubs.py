# Hubs for the twenty-hexagon sphere in PET (DICTO 12 Dec: "a 3D node similar to the Zome tool with only the holes it uses
# rendered as circular to accommodate pet bottles"). A ball with a round socket for each bottle that meets the node: rim node
# (4: the pit strut and three rim struts), pit node (6: the spoke and five rim struts; 5 without the spoke), centre (12 spokes).
# Hole size for a bottle neck of 28 mm; ball radius chosen so the closest two holes keep a 6 mm wall between them.
# With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
n = lambda v: v / np.linalg.norm(v)
X = ico[0]; nbr = [Y for Y in ico if abs(np.linalg.norm(Y - X) - 2) < 1e-9]
Y = nbr[0]; Z1, Z2 = [Z for Z in nbr if abs(np.linalg.norm(Z - Y) - 2) < 1e-9]
P = X + (Y - X) / 3
rim = {'pit strut': n(2 * X / 3 - P), 'rim strut (round the pit)': n(X + (Z1 - X) / 3 - P),
       'rim strut (round the pit) ': n(X + (Z2 - X) / 3 - P), 'rim strut (to the next pit)': n(Y + (X - Y) / 3 - P)}
pit = {'spoke (to the centre)': n(-X)}
for k, Yk in enumerate(nbr): pit[f'rim strut {k + 1}'] = n(Yk)
centre = {f'spoke {k + 1}': n(v) for k, v in enumerate(ico)}
HUBS = [('Rim node (60 needed)', rim, n(P)), ('Pit node (12 needed)', pit, n(X)), ('Centre node (1)', centre, np.array([0, 0, 1.]))]
NECK = 28.0; WALL = 6.0
def ball_radius(D):
    a = min(np.arccos(np.clip(u @ v, -1, 1)) for u, v in itertools.combinations(D.values(), 2))
    r = NECK / 2; return (r + WALL / 2) / np.sin(a / 2), np.degrees(a)
fig = plt.figure(figsize=(17, 9))
for col, (title, D, up) in enumerate(HUBS):
    R, amin = ball_radius(D); r = NECK / 2; alpha = np.arcsin(r / R)
    for row, view in enumerate(('front', 'back')):
        ax = fig.add_axes([0.02 + col * 0.33, 0.52 - row * 0.45, 0.3, 0.42], projection='3d')
        uu, vv = np.mgrid[0:2 * np.pi:60j, 0:np.pi:30j]
        ax.plot_surface(R * np.cos(uu) * np.sin(vv), R * np.sin(uu) * np.sin(vv), R * np.cos(vv), color='#e8e1cf', alpha=0.35, lw=0, shade=True)
        for k, (name, d) in enumerate(D.items()):
            e1 = n(np.cross(d, [0.3, 0.7, 0.2])); e2 = np.cross(d, e1)
            ring = [R * (np.cos(alpha) * d + np.sin(alpha) * (np.cos(t) * e1 + np.sin(t) * e2)) for t in np.linspace(0, 2 * np.pi, 48)]
            ax.add_collection3d(Poly3DCollection([ring], facecolor='#3a3a3a', edgecolor='#111111', lw=0.8, alpha=0.95))
            ax.plot(*zip(R * d, (R + 32) * d), color='#8a6d3b', lw=5, alpha=0.5, solid_capstyle='round')
            ax.text(*((R + 40) * d), str(k + 1), fontsize=10, weight='bold', ha='center')
        lim = R + 30; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()
        az = np.degrees(np.arctan2(up[1], up[0])); el = np.degrees(np.arcsin(up[2]))
        if view == 'front': ax.view_init(el * 0.4 + 15, az + 30)
        else: ax.view_init(-(el * 0.4 + 15), az + 210)
        if row == 0: ax.set_title(f'{title}\nball Ø {2 * R:.0f} mm, holes Ø {NECK:.0f} mm; closest holes {amin:.1f}° apart', fontsize=11)
    names = list(D)
    txt = '\n'.join(f'{k + 1}: {nm.strip()}' for k, nm in enumerate(names)) if len(names) <= 6 else 'holes 1-12: the 12 spokes'
    angs = sorted({round(float(np.degrees(np.arccos(np.clip(D[a] @ D[b], -1, 1)))), 1) for a, b in itertools.combinations(names, 2)})
    fig.text(0.04 + col * 0.33, 0.02, txt + '\nangles between holes: ' + ', '.join(f'{a}°' for a in angs), fontsize=9, va='bottom')
fig.suptitle('Hubs for the twenty-hexagon sphere: a ball with round sockets only where bottles meet (front and back views)', fontsize=13, y=1.04)
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight'); print('saved')
for title, D, up in HUBS:
    R, amin = ball_radius(D); print(title, f'ball diameter {2 * R:.1f} mm, closest holes {amin:.2f} deg')
