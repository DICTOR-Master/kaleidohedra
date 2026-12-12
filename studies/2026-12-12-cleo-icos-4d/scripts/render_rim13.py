# Build sheet: the 13-cap rim node (DICTO 12 Dec: "yes make the 13 cap rim node build sheet"). A mirror-symmetric patch of a
# rhombic-triacontahedron cap node: one cap per 2-fold direction on the faces (neighbours 36 deg apart, tied rim to rim), and
# the red cap seated on the 5 caps round a 5-fold corner. Cap diameter d; caps on faces at radius d / (2 sin 18 deg) = 1.618 d
# so that neighbours touch. With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib, networkx as nx
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
src = open(__file__.replace('render_rim13.py', 'rt_patch.py')).read()
g = {'__file__': __file__}; exec(src.split('print(')[0], g)    # geometry only (two, G, faces, terms, ring, H, P1, P2, red)
two, G, terms, ring, H, P1, P2, red, face = g['two'], g['G'], g['terms'], g['ring'], g['H'], g['P1'], g['P2'], g['red'], g['face']
n = np.cross(red, two[H]); n /= np.linalg.norm(n); refl = lambda v: v - 2 * (v @ n) * n
mir = {i: face(refl(two[i])) for i in range(30)}
others = [i for i in range(30) if i not in terms]
pairs = sorted({tuple(sorted((i, mir[i]))) for i in others})
best = None
for k in range(6):
    for extra in itertools.combinations(pairs, k):
        S = set(terms) | {x for pr in extra for x in pr}
        if nx.is_connected(G.subgraph(S)) and (best is None or len(S) < len(best)): best = S
    if best: break
caps = sorted(best); fill = sorted(best - terms)
R = 1 / (2 * np.sin(np.radians(18)))
role = {}
for i in caps: role[i] = 'socket blue (pentagon)' if i in (P1, P2) else 'socket blue (hexagon)' if i == H else 'rosette' if i in ring else 'filler'
# numbering: rosette 1-5 (round the red), red cap 6, then sockets, then fillers
order = sorted(ring, key=lambda i: np.arctan2(two[i] @ np.cross(red, two[H]), two[i] @ (two[H] - (two[H] @ red) * red)))
order += ['red'] + [P1, P2, H] + fill
num = {c: k + 1 for k, c in enumerate(order)}
ties = [(num[a], num[b]) for a, b in G.subgraph(best).edges()] + [(num['red'], num[i]) for i in ring]
COL = {'rosette': '#d9d0bd', 'filler': '#f1ead9', 'socket blue (pentagon)': '#2b5fa8', 'socket blue (hexagon)': '#163f7a'}
def disc(c, nrm, rad, k=40):
    u = np.cross(nrm, [0.3, 0.5, 0.8]); u /= np.linalg.norm(u); w = np.cross(nrm, u)
    return [c + rad * (np.cos(t) * u + np.sin(t) * w) for t in np.linspace(0, 2 * np.pi, k)]
fig = plt.figure(figsize=(15, 8.4))
ax = fig.add_axes([0.0, 0.03, 0.55, 0.94], projection='3d')
centres = {}
for i in caps:
    c = R * two[i]; centres[num[i]] = c
    ax.add_collection3d(Poly3DCollection([disc(c, two[i], 0.5)], facecolor=COL[role[i]], edgecolor='#555555', lw=0.8, alpha=0.95))
# red cap: on the red axis, outside the rosette (seated on the 5 ring caps)
ringc = np.array([R * two[i] for i in ring]); hr = (ringc @ red).mean() + 0.35
cr = hr * red; centres[num['red']] = cr
ax.add_collection3d(Poly3DCollection([disc(cr, red, 0.5)], facecolor='#c8322b', edgecolor='#555555', lw=0.8, alpha=0.95))
for a, b in ties:
    pa, pb = centres[a], centres[b]; ax.plot(*zip(pa + 0.0, pb + 0.0), color='#8a6d3b', lw=1.2, ls=':')
for c, d_, col in ((cr, red, '#c8322b'), (R * two[P1], two[P1], '#2b5fa8'), (R * two[P2], two[P2], '#2b5fa8'), (R * two[H], two[H], '#163f7a')):
    ax.plot(*zip(c, c + 1.6 * d_), color=col, lw=6, solid_capstyle='round')
for k, c in centres.items():
    ax.text(*(c * 1.12), str(k), fontsize=11, weight='bold', zorder=10, bbox=dict(boxstyle='round,pad=0.12', fc='white', ec='#999999', lw=0.5))
allp = np.array(list(centres.values())); cen = allp.mean(0); span = 2.6
ax.set_xlim(cen[0] - span, cen[0] + span); ax.set_ylim(cen[1] - span, cen[1] + span); ax.set_zlim(cen[2] - span, cen[2] + span)
ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()
v = cen / np.linalg.norm(cen); ax.view_init(float(np.degrees(np.arcsin(v[2]))) + 10, float(np.degrees(np.arctan2(v[1], v[0]))))
t = fig.add_axes([0.56, 0.03, 0.44, 0.94]); t.axis('off')
lines = [('Rim node: 13 caps (60 per sphere)', 15, 'bold'),
         ('A patch of a rhombic-triacontahedron cap node, symmetric about the', 11, 'normal'),
         ('plane through the red strut and the hexagon blue.', 11, 'normal'), ('', 8, 'normal'),
         ('Caps 1-5: the rosette round one 5-fold corner (grey).', 11, 'normal'),
         ('Cap 6: the red socket, seated on the rosette, tied to 1-5.', 11, 'normal'),
         ('Caps 7, 8: pentagon blue sockets; cap 9: hexagon blue socket.', 11, 'normal'),
         ('Caps 10-13: fillers (pale) joining the sockets to the rosette.', 11, 'normal'), ('', 8, 'normal'),
         ('Every face cap touches its neighbours 36° apart (on your', 11, 'normal'),
         ('rhombic-dodecahedron node they are 60° apart): with cap', 11, 'normal'),
         (f'diameter d, cap centres sit {R:.3f} d from the node centre.', 11, 'normal'), ('', 8, 'normal'),
         (f'Ties ({len(ties)}, dotted): ' + ', '.join(f'{a}-{b}' for a, b in sorted(ties)[:12]), 10, 'normal'),
         ('   ' + ', '.join(f'{a}-{b}' for a, b in sorted(ties)[12:]), 10, 'normal'), ('', 8, 'normal'),
         ('Struts: red (short red) into cap 6, down into the pit; blues into', 11, 'normal'),
         ('caps 7, 8 (round the pit) and 9 (along the hexagon edge).', 11, 'normal'),
         ('Angles: red/pentagon blue 58.28°, red/hexagon blue 121.72°,', 11, 'normal'),
         ('pentagon/pentagon 108°, pentagon/hexagon 120°.', 11, 'normal'), ('', 8, 'normal'),
         ('Sphere: 60 rim nodes x 13 = 780 caps; centre and 12 pits are', 11, 'normal'),
         ('your dodecahedral node (156 caps); 162 bottles (150 skin).', 11, 'normal'),
         ('With Claude (Anthropic). DICTO', 9, 'normal')]
y = 0.97
for s, size, wgt in lines:
    t.text(0.0, y, s, fontsize=size, weight=wgt, color='#222222', va='top'); y -= 0.036 if s else 0.016
fig.savefig(sys.argv[1], dpi=150, bbox_inches='tight'); print('saved; caps', len(caps) + 1, 'ties', len(ties))
