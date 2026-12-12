# The 6-cap rim node (DICTO 12 Dec: 42 and 31 caps "completely impractical"): the four strut caps (pit strut, two side rim
# struts, the edge rim strut) and two filler caps halfway across the 120-degree gaps, a closed ring in which every contact is
# 60 degrees apart (pit strut to the side caps 58.28) as on DICTO's rhombic-dodecahedron node. Tie holes per cap on a clock
# dial, read from outside, 12 o'clock toward the outward direction of the sphere at the node. With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
X = ico[0]; nbr = [Y for Y in ico if abs(np.linalg.norm(Y - X) - 2) < 1e-9]
Y = nbr[0]; Z1, Z2 = [Z for Z in nbr if abs(np.linalg.norm(Z - Y) - 2) < 1e-9]
P = X + (Y - X) / 3; n = lambda v: v / np.linalg.norm(v); out = n(P)
S = {1: n(2 * X / 3 - P), 2: n(X + (Z1 - X) / 3 - P), 3: n((n(Y + (X - Y) / 3 - P) + n(X + (Z1 - X) / 3 - P))),
     4: n(Y + (X - Y) / 3 - P), 5: n((n(Y + (X - Y) / 3 - P) + n(X + (Z2 - X) / 3 - P))), 6: n(X + (Z2 - X) / 3 - P)}
NAME = {1: 'pit strut cap', 2: 'side rim strut cap', 3: 'filler', 4: 'edge rim strut cap', 5: 'filler', 6: 'side rim strut cap'}
ring = [(1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 1)]
nb = {c: [] for c in S}
for a, b in ring: nb[a].append(b); nb[b].append(a)
def ang(c, t):
    q = S[c]; up = out - out @ q * q; up /= np.linalg.norm(up); right = np.cross(up, q)
    d = S[t] - S[t] @ q * q; return np.degrees(np.arctan2(d @ right, d @ up)) % 360
def hm(a):
    m = round(a * 2); h, mm = divmod(m, 60); h %= 12; return f'{h or 12}:{mm:02d}'
rows = {c: sorted((ang(c, t), t) for t in nb[c]) for c in S}
for a, b in ring: print(f'contact {a}-{b}: {np.degrees(np.arccos(np.clip(S[a] @ S[b], -1, 1))):.2f} deg apart')
for c in S: print(f'cap {c} ({NAME[c]}): ' + ', '.join(f'{hm(x)} to cap {t}' for x, t in rows[c]))
fig, axs = plt.subplots(2, 4, figsize=(15, 8)); axs = axs.ravel()
for ax, c in zip(axs, S):
    ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-1.5, 1.5); ax.set_ylim(-1.5, 1.6)
    ax.add_patch(plt.Circle((0, 0), 1, fc='#e9e2d0' if 'filler' not in NAME[c] else '#f6f2e8', ec='#333333', lw=1.5))
    for hh in range(12):
        t = np.radians(90 - 30 * hh); ax.plot([0.88 * np.cos(t), np.cos(t)], [0.88 * np.sin(t), np.sin(t)], color='#666666', lw=1)
    ax.text(0, 1.08, '12', ha='center', fontsize=8, color='#666666')
    for a, o in rows[c]:
        t = np.radians(90 - a); ax.scatter([0.94 * np.cos(t)], [0.94 * np.sin(t)], s=70, c='black', zorder=5)
        ax.text(1.28 * np.cos(t), 1.28 * np.sin(t), f'{hm(a)}\n→ cap {o}', ha='center', va='center', fontsize=9)
    ax.text(0, 0.05, f'cap {c}', ha='center', va='center', fontsize=13, weight='bold'); ax.set_title(NAME[c], fontsize=10)
axs[6].axis('off'); axs[7].axis('off')
axs[6].text(0, 0.95, 'Rim node, 6 caps in a closed ring:\n1 pit strut - 2 side - 3 filler - 4 edge - 5 filler - 6 side - back to 1\n\n'
            'Every contact 60° apart (1-2 and 6-1: 58.3°),\nas between neighbouring caps on your\nrhombic-dodecahedron node.\n\n'
            'Struts: pit strut into cap 1; rim struts into\ncaps 2, 4, 6. Caps 3 and 5 hold the ring.\n\n'
            'A ring tied once per contact can hinge:\ntwo holes per contact keep it rigid.', fontsize=10, va='top', transform=axs[6].transAxes)
fig.suptitle("Rim node: 6 caps. Holes read from OUTSIDE each cap, 12 o'clock toward the outside of the sphere (1 minute = 0.5°)", fontsize=12)
fig.text(0.5, 0.01, '60 rim nodes x 6 = 360 caps. With Claude (Anthropic). DICTO', ha='center', fontsize=9, color='#555555')
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight'); print('saved')
