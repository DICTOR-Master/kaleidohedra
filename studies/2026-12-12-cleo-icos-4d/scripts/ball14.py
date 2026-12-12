# A 14-cap closed ball for the rim node (DICTO 12 Dec: "my difficulty is building it into a sphere by hand, having made 14 cap
# spheres by hand previously it would help"): the 6 socket caps at the exact directions (pit strut, three rim struts, two to the
# hexagon middles) and 8 more caps closing the ball, placed with the sockets' mirror symmetry so the ball is symmetric, spread as
# evenly as possible (largest smallest angle). Output: numbered render, the neighbour list (caps that touch), and the angles.
# With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
from scipy.optimize import minimize
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
n = lambda v: v / np.linalg.norm(v)
X = ico[0]; nbr = [Y for Y in ico if abs(np.linalg.norm(Y - X) - 2) < 1e-9]
Y = nbr[0]; Z1, Z2 = [Z for Z in nbr if abs(np.linalg.norm(Z - Y) - 2) < 1e-9]
P = X + (Y - X) / 3; out = n(P)
F = [n(2 * X / 3 - P), n(X + (Z1 - X) / 3 - P), n((X + Y + Z1) / 3 - P), n(Y + (X - Y) / 3 - P), n((X + Y + Z2) / 3 - P), n(X + (Z2 - X) / 3 - P)]
NAMES = ['pit strut', 'rim strut (round the pit)', 'strut to hexagon middle', 'rim strut (to the next pit)', 'strut to hexagon middle', 'rim strut (round the pit)']
mir = n(np.cross(F[0], F[3]))                      # normal of the mirror plane (through the pit strut and the edge rim strut)
refl = lambda v: v - 2 * (v @ mir) * mir
# free caps: 3 mirror pairs + 2 in the plane (8 caps)
def build(z):
    z = z.reshape(5, 3); W = list(F)
    for k in range(3): v = n(z[k]); W += [v, refl(v)]
    for k in range(3, 5): v = z[k] - (z[k] @ mir) * mir; W.append(n(v))
    return np.array(W)
def mind(W): G = W @ W.T; iu = np.triu_indices(len(W), 1); return np.degrees(np.arccos(np.clip(G[iu], -1, 1))).min()
rng = np.random.default_rng(3); best = None
for trial in range(400):
    def energy(z):
        W = build(z); G = W @ W.T; iu = np.triu_indices(14, 1); d = np.arccos(np.clip(G[iu], -1, 1)); m = (iu[0] >= 6) | (iu[1] >= 6)
        return np.sum(np.exp(-14 * d[m]))
    r = minimize(energy, rng.normal(size=15), method='L-BFGS-B')
    W = build(r.x); mm = mind(W)
    if best is None or mm > best[0]: best = (mm, W)
amin, W = best
NAMES += ['closing cap'] * 8
touch = amin + 3.0                                   # caps this close (within 3 degrees of the closest pair) are tied
ties = [(i, j, float(np.degrees(np.arccos(np.clip(W[i] @ W[j], -1, 1))))) for i, j in itertools.combinations(range(14), 2)]
ties = [t for t in ties if t[2] <= max(touch, 60.5)]
print(f'smallest angle {amin:.1f} deg (14 caps can reach at most 55.7); ties: {len(ties)}')
nb = {i: [] for i in range(14)}
for i, j, a in ties: nb[i].append((j, a)); nb[j].append((i, a))
for i in range(14): print(f'cap {i + 1:2d} ({NAMES[i]}): touches ' + ', '.join(f'{j + 1} ({a:.0f}°)' for j, a in sorted(nb[i])))
R = 1 / (2 * np.sin(np.radians(amin / 2)))           # cap diameter 1: centres at this radius so the closest caps touch
fig = plt.figure(figsize=(18, 8.5))
for k, (el, az) in enumerate(((65, 20), (5, 90))):
    ax = fig.add_axes([0.0 + 0.21 * k, 0.05, 0.22, 0.88], projection='3d')
    e2 = mir; e1 = n(np.cross(out, mir)) if abs(out @ mir) < 0.99 else n(np.cross([0, 0, 1], mir))
    basis = np.array([n(np.cross(e2, out)), e2, out])            # view frame: outward up
    Wv = W @ basis.T
    for i, d in enumerate(Wv):
        u1 = n(np.cross(d, [0.3, 0.5, 0.8])); u2 = np.cross(d, u1)
        ring = [R * d + 0.5 * (np.cos(t) * u1 + np.sin(t) * u2) for t in np.linspace(0, 2 * np.pi, 40)]
        col = '#7a4b1e' if i < 6 else '#e9e2d0'
        ax.add_collection3d(Poly3DCollection([ring], facecolor=col, edgecolor='#333333', lw=0.8, alpha=0.9))
        if i < 6: ax.plot(*zip(R * d, (R + 1.4) * d), color='#7a4b1e', lw=5, alpha=0.6)
        ax.text(*((R + 0.75) * d), str(i + 1), fontsize=11, weight='bold', ha='center', zorder=10,
                bbox=dict(boxstyle='round,pad=0.12', fc='white', ec='#999999', lw=0.5))
    for i, j, a in ties: ax.plot(*zip(R * Wv[i], R * Wv[j]), color='#999999', lw=0.8, ls=':')
    L = R + 1.2; ax.set_xlim(-L, L); ax.set_ylim(-L, L); ax.set_zlim(-L, L); ax.set_box_aspect((1, 1, 1)); ax.set_axis_off(); ax.view_init(el, az)
    ax.set_title(['from outside the sphere', 'from the side (outward up)'][k], fontsize=11)
# flat map: the ball opened out round cap 13 (stereographic projection from cap 13; 13 is the ring all round)
axm = fig.add_axes([0.42, 0.05, 0.24, 0.88]); axm.set_aspect('equal'); axm.axis('off')
pole = W[12]
Q = {}
for i in range(14):
    if i == 12: continue
    d = W[i]; e1 = n(np.cross(pole, [0.31, 0.53, 0.79])); e2 = np.cross(pole, e1)
    q = (d - (d @ pole) * pole) / (1 - d @ pole); Q[i] = np.array([q @ e1, q @ e2])
sc = 1 / max(np.linalg.norm(v) for v in Q.values())
for i in Q: Q[i] = Q[i] * sc
for i, j, a in ties:
    if i == 12 or j == 12: continue
    axm.plot(*zip(Q[i], Q[j]), color='#888888', lw=1.2, zorder=1)
for i, j, a in ties:
    if 12 in (i, j):
        k = j if i == 12 else i; v = Q[k] / np.linalg.norm(Q[k]); axm.plot(*zip(Q[k], 1.35 * v), color='#888888', lw=1.2, ls='--', zorder=1)
axm.add_patch(plt.Circle((0, 0), 1.38, fill=False, ec='#999999', ls=':', lw=1))
axm.text(0, -1.52, 'outer ring = cap 13 (dashed ties go to 13)', ha='center', fontsize=9, color='#555555')
for i, q in Q.items():
    axm.scatter(*q, s=650, c='#7a4b1e' if i < 6 else '#e9e2d0', edgecolors='#333333', zorder=3)
    axm.text(*q, str(i + 1), ha='center', va='center', fontsize=11, weight='bold', color='white' if i < 6 else '#222222', zorder=4)
axm.set_xlim(-1.6, 1.6); axm.set_ylim(-1.65, 1.5); axm.set_title('flat map of the ties (opened out round cap 13)', fontsize=11)
t = fig.add_axes([0.66, 0.03, 0.34, 0.92]); t.axis('off')
lines = [('Rim node as a closed ball of 14 caps', 15, 'bold'),
         ('Brown: the 6 socket caps (bottles screw in); pale: 8 closing caps.', 10.5, 'normal'),
         (f'Symmetric about one plane. Closest caps {amin:.0f}° apart; with cap diameter d', 10.5, 'normal'),
         (f'the cap centres sit {R:.2f} d from the middle of the ball.', 10.5, 'normal'), ('', 6, 'normal'),
         ('Which caps touch (tie these):', 11, 'bold')]
for i in range(14): lines.append((f'{i + 1:2d} {NAMES[i][:26]:26s} ' + ', '.join(str(j + 1) for j, a in sorted(nb[i])), 9.5, 'normal'))
lines += [('', 6, 'normal'), ('Sockets: 1 pit strut; 2, 4, 6 rim struts; 3, 5 struts to the', 10.5, 'normal'),
          ('hexagon middles (leave empty if the hexagons are not braced).', 10.5, 'normal'), ('With Claude (Anthropic). DICTO', 9, 'normal')]
y = 0.98
for s, size, wgt in lines:
    t.text(0.0, y, s, fontsize=size, weight=wgt, color='#222222', va='top', family='DejaVu Sans Mono' if size == 9.5 else None); y -= 0.036 if s else 0.014
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight'); print('saved')
