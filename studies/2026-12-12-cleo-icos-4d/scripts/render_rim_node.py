# Build sheet: the rim node of the twenty-hexagon Cleo-Icos sphere in PET (DICTO 12 Dec: "yes make the rim node build sheet").
# 60 of them; 4 sockets: 1 red (down into its pit), 3 blue (two round the pit's pentagon, one along the hexagon edge to the
# next pit). Views: 3D, top (looking in along the radius at the tangent plane) with plan angles, side (tilts). With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
X = ico[0]; nb = [Y for Y in ico if abs(np.linalg.norm(Y - X) - 2) < 1e-9]
Y = nb[0]; Z1, Z2 = [Z for Z in nb if abs(np.linalg.norm(Z - Y) - 2) < 1e-9]
P = X + (Y - X) / 3
D = {'red': (2 * X / 3) - P, 'blue P1': (X + (Z1 - X) / 3) - P, 'blue P2': (X + (Z2 - X) / 3) - P, 'blue H': (Y + (X - Y) / 3) - P}
U = {k: v / np.linalg.norm(v) for k, v in D.items()}
out = P / np.linalg.norm(P)
# tangent frame: e1 along the plan direction of blue H, e2 = out x e1
h = U['blue H'] - (U['blue H'] @ out) * out; e1 = h / np.linalg.norm(h); e2 = np.cross(out, e1)
plan = {k: np.degrees(np.arctan2(v @ e2, v @ e1)) for k, v in U.items()}
tilt = {k: np.degrees(np.arcsin(v @ out)) for k, v in U.items()}       # + above the tangent plane, - below
ang = {(a, b): np.degrees(np.arccos(np.clip(U[a] @ U[b], -1, 1))) for a, b in itertools.combinations(U, 2)}
COL = {'red': '#c8322b', 'blue P1': '#2b5fa8', 'blue P2': '#2b5fa8', 'blue H': '#163f7a'}
LAB = {'red': 'red: down into the pit', 'blue P1': 'blue: pentagon side', 'blue P2': 'blue: pentagon side', 'blue H': 'blue: hexagon edge'}
fig = plt.figure(figsize=(15, 8.4))
ax = fig.add_axes([0.0, 0.42, 0.33, 0.55], projection='3d')
for k, v in U.items():
    ax.plot([0, v[0]], [0, v[1]], [0, v[2]], color=COL[k], lw=6, solid_capstyle='round')
ax.plot([0, out[0] * 0.9], [0, out[1] * 0.9], [0, out[2] * 0.9], color='#999999', lw=1.5, ls='--')
ax.text(*(out * 0.95), 'outward', fontsize=9, color='#666666')
ax.scatter([0], [0], [0], s=300, c='#f3ecd8', edgecolors='#333333')
ax.set_xlim(-1, 1); ax.set_ylim(-1, 1); ax.set_zlim(-1, 1); ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()
ax.view_init(*[float(x) for x in (np.degrees(np.arcsin(out[2])) + 25, np.degrees(np.arctan2(out[1], out[0])) + 40)])
ax.set_title('the node in 3D', fontsize=12)
ax2 = fig.add_axes([0.33, 0.42, 0.3, 0.55]); ax2.set_aspect('equal'); ax2.axis('off')
for k in U:
    a = np.radians(plan[k]); L = np.cos(np.radians(tilt[k]))
    ax2.plot([0, L * np.cos(a)], [0, L * np.sin(a)], color=COL[k], lw=6, solid_capstyle='round')
    ax2.text(1.12 * L * np.cos(a), 1.12 * L * np.sin(a), f'{LAB[k]}\n{abs(tilt[k]):.2f}° below', fontsize=9, ha='center', va='center')
ks = sorted(U, key=lambda k: plan[k])
for i in range(len(ks)):
    a, b = ks[i], ks[(i + 1) % len(ks)]
    d = (plan[b] - plan[a]) % 360; mid = np.radians(plan[a] + d / 2)
    ax2.text(0.38 * np.cos(mid), 0.38 * np.sin(mid), f'{d:.1f}°', fontsize=10, ha='center', va='center', color='#444444', weight='bold')
ax2.scatter([0], [0], s=300, c='#f3ecd8', edgecolors='#333333', zorder=5)
ax2.set_xlim(-1.6, 1.6); ax2.set_ylim(-1.5, 1.5); ax2.set_title('top view (looking in at the sphere): plan angles', fontsize=12)
t = fig.add_axes([0.64, 0.05, 0.36, 0.92]); t.axis('off')
rows = [('Rim node: 60 per sphere, 4 sockets', 15, 'bold'),
        ('1 red (short red, 0.951 x blue) and 3 blue (26 cm unit).', 11, 'normal'), ('', 8, 'normal'),
        ('Angles between the struts (true, in space):', 11, 'bold')]
names = {'red': 'red', 'blue P1': 'pentagon blue', 'blue P2': 'pentagon blue', 'blue H': 'hexagon blue'}
for (a, b), v in ang.items(): rows.append((f'   {names[a]} / {names[b]}: {v:.2f}°', 11, 'normal'))
rows += [('', 8, 'normal'), ('Tilts (from the plane touching the sphere at the node):', 11, 'bold')]
for k in U: rows.append((f'   {LAB[k]}: {abs(tilt[k]):.2f}° below', 11, 'normal'))
rows += [('', 8, 'normal'),
         ('So the three blues form a very shallow cone (11.64° down); seen', 11, 'normal'),
         (f'from above they are {min((plan["blue P2"] - plan["blue P1"]) % 360, (plan["blue P1"] - plan["blue P2"]) % 360):.1f}° apart (the two pentagon blues) and', 11, 'normal'),
         (f'{min((plan["blue H"] - plan["blue P1"]) % 360, (plan["blue P1"] - plan["blue H"]) % 360):.1f}° from each to the hexagon blue. The red goes steeply', 11, 'normal'),
         (f'into the pit ({abs(tilt["red"]):.2f}° below the plane), straight away from the hexagon blue.', 11, 'normal'), ('', 8, 'normal'),
         ('Making it from caps: a cap per socket, axis along the strut.', 11, 'normal'),
         ('Red and each pentagon blue are 58.3° apart, close to the 60°', 11, 'normal'),
         ('of neighbouring caps on your rhombic-dodecahedron node, so', 11, 'normal'),
         ('those caps can touch and be tied rim to rim; the blues are', 11, 'normal'),
         ('108° and 120° apart and need a spacer (a fifth cap or a core)', 11, 'normal'),
         ('between them. Print the top view at full size as a jig.', 11, 'normal'), ('', 8, 'normal'),
         ('The other nodes: centre and pits are your dodecahedral node', 11, 'normal'),
         ('(pit: spoke in one cap, the 5 rim reds in the ring round the', 11, 'normal'),
         ('opposite cap, which stays empty).', 11, 'normal'),
         ('With Claude (Anthropic). DICTO', 9, 'normal')]
y = 0.98
for s, size, wgt in rows:
    t.text(0.0, y, s, fontsize=size, weight=wgt, color='#222222', va='top'); y -= 0.034 if s else 0.016
# side view: profile through the red and the hexagon blue
ax3 = fig.add_axes([0.05, 0.03, 0.5, 0.36]); ax3.set_aspect('equal'); ax3.axis('off')
for k in ('red', 'blue H', 'blue P1'):
    v = U[k]; xh = v @ e1; yv = v @ out
    ax3.plot([0, xh], [0, yv], color=COL[k], lw=6, solid_capstyle='round')
ax3.plot([-1.2, 1.2], [0, 0], color='#999999', lw=1, ls='--'); ax3.text(1.22, 0, 'plane touching the sphere', fontsize=9, va='center', color='#666666')
ax3.plot([0, 0], [0, 0.8], color='#999999', lw=1, ls=':'); ax3.text(0.02, 0.82, 'outward', fontsize=9, color='#666666')
ax3.scatter([0], [0], s=300, c='#f3ecd8', edgecolors='#333333', zorder=5)
ax3.set_xlim(-1.4, 2.4); ax3.set_ylim(-1.0, 0.95); ax3.set_title('side view (through the red and the hexagon blue)', fontsize=12)
fig.savefig(sys.argv[1], dpi=150, bbox_inches='tight')
print('plan', {k: round(v, 2) for k, v in plan.items()}, 'tilt', {k: round(v, 2) for k, v in tilt.items()})
