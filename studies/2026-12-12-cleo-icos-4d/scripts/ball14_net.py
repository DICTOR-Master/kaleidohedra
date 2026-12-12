# Net of the 14-cap rim-node ball (DICTO 13 Dec: "make a net of how 14 cap cylinders connect inside sphere"): stereographic
# projection from the centre of cap 13 (circles stay circles, touching caps stay touching), so cap 14 and the sockets sit in the
# middle and cap 13 is everything outside the outer circle. Caps drawn at true size (angular radius 25.1 deg); every tie of
# ball14.py drawn as a bar between the two cap rims, labelled with the gap between the rims in degrees of the ball (0 = touching);
# the face grooves (12 pentagons, 2 hexagons) drawn thin. With Claude (Anthropic).
import sys, itertools, numpy as np
src = open('ball14.py').read().split("NAMES += ['closing cap'] * 8")[0]
exec(src)
from scipy.spatial import SphericalVoronoi
NM = NAMES + ['closing cap'] * 8
rho = np.arcsin(0.5 / 1.18)
pole = W[12]                                             # project from cap 13
e1 = n(np.cross(pole, [0.3, 0.5, 0.8])); e2 = np.cross(pole, e1)
def st(v):                                               # stereographic projection from the pole onto the tangent plane at -pole
    t = 2.0 / (1.0 - v @ pole); q = pole + t * (v - pole) if False else None
    d = 1.0 - v @ pole; return np.array([(v @ e1) / d, (v @ e2) / d])
def circ(c, r, k=180):
    a = n(np.cross(c, [0.3, 0.5, 0.8])); b = np.cross(c, a)
    return np.array([st(np.cos(r) * c + np.sin(r) * (np.cos(t) * a + np.sin(t) * b)) for t in np.linspace(0, 2 * np.pi, k)])
touch = amin + 3.0
TOUCH = 4.0                                              # rim gap (deg) at or below which caps touch; gaps fall 0.1-2.4 then 5.4-9.9
col = lambda g: '#2e8b3e' if g <= TOUCH else '#e07b00'
ang = lambda i, j: float(np.degrees(np.arccos(np.clip(W[i] @ W[j], -1, 1))))
ties = [(i, j) for i, j in itertools.combinations(range(14), 2) if ang(i, j) <= max(touch, 60.5)]
fig, ax = plt.subplots(figsize=(13, 13))
sv = SphericalVoronoi(W, radius=1.0); sv.sort_vertices_of_regions()
def arc(a, b, k=40):
    om = np.arccos(np.clip(a @ b, -1, 1)); return np.array([st((np.sin((1 - s) * om) * a + np.sin(s * om) * b) / np.sin(om)) for s in np.linspace(0, 1, k)])
E = set()
for r in sv.regions:
    for i in range(len(r)): a, b = r[i], r[(i + 1) % len(r)]; E.add((min(a, b), max(a, b)))
for a, b in E:
    P = arc(sv.vertices[a], sv.vertices[b])
    if np.abs(P).max() < 60: ax.plot(P[:, 0], P[:, 1], color='#999', lw=1, ls='--', zorder=1)
for i, j in ties:                                        # bar from rim to rim along the great circle
    om = np.radians(ang(i, j)); gap = np.degrees(om - 2 * rho)
    s0, s1 = rho / om, 1 - rho / om
    P = np.array([st((np.sin((1 - s) * om) * W[i] + np.sin(s * om) * W[j]) / np.sin(om)) for s in np.linspace(s0 - 0.02, s1 + 0.02, 20)])
    if 12 in (i, j):
        continue
    ax.plot(P[:, 0], P[:, 1], color=col(gap), lw=6, solid_capstyle='round', zorder=2)
    m = P[len(P) // 2]; ax.text(m[0], m[1], f'{gap:.0f}°', fontsize=8, color='white', ha='center', va='center', zorder=6,
                                bbox=dict(boxstyle='round,pad=0.15', fc=col(gap), ec='none'))
for k in range(14):
    if k == 12: continue
    C = circ(W[k], rho); c = '#7a4a1e' if k < 6 else '#e8dfcc'
    ax.add_patch(plt.Polygon(C, closed=True, fc=c, ec='#c0392b' if k == 13 else '#333', lw=3 if k == 13 else 1.2, zorder=3))
    p = st(W[k]); ax.text(p[0], p[1] + 0.02, str(k + 1), ha='center', va='center', fontsize=15, weight='bold', color='white' if k < 6 else 'black', zorder=4)
    pass
C13 = circ(W[12], rho)                                   # cap 13's rim maps to a circle round everything
ax.plot(C13[:, 0], C13[:, 1], color='#c0392b', lw=3)
R = np.abs(C13).max()
nb13 = [j for i, j in ties if i == 12] + [i for i, j in ties if j == 12]
for k in nb13:                                           # ties to cap 13: bars from the cap to the outer circle
    p = st(W[k]); d = p / np.linalg.norm(p); q0 = st(np.cos(rho) * W[k] + np.sin(rho) * n(pole - (pole @ W[k]) * W[k]))
    g = ang(k, 12) - 2 * np.degrees(rho); m = (q0 + d * R) / 2
    ax.plot([q0[0], d[0] * R * 0.985], [q0[1], d[1] * R * 0.985], color=col(g), lw=6, solid_capstyle='round', zorder=2)
    ax.text(m[0], m[1], f'{g:.0f}°', fontsize=8, color='white', ha='center', va='center', zorder=6, bbox=dict(boxstyle='round,pad=0.15', fc=col(g), ec='none'))
ax.text(0, -R * 1.06, 'outer red circle = rim of cap 13 (the back hexagon): the net is opened out from it', ha='center', fontsize=11, color='#c0392b')
ax.set_title('Net of the 14-cap rim-node ball: which caps tie to which\n'
             'brown = 6 sockets, pale = closing caps, red = the two hexagon caps 13 and 14; GREEN = touching tie (rim gap 2.4° or less, under 0.05 of a cap width),\n'
             'ORANGE = bridging tie (rim gap 5.4° to 9.9°, the tie spans the gap); dashed = face grooves. Circles and contacts are true (stereographic projection).', fontsize=11)
ax.set_aspect('equal'); ax.axis('off'); lim = R * 1.1; ax.set_xlim(-lim, lim); ax.set_ylim(-lim * 1.12, lim)
key = '\n'.join(f'{k + 1}: {NM[k]}' for k in range(14))
ax.text(-lim, -lim * 1.1, key, fontsize=9, va='bottom', family='monospace')
fig.text(0.5, 0.02, 'With Claude (Anthropic). DICTO', ha='center', fontsize=9)
gaps = [ang(i, j) - 2 * np.degrees(rho) for i, j in ties]
print('touching', sum(g <= TOUCH for g in gaps), 'bridging', sum(g > TOUCH for g in gaps), 'max touching', round(max(g for g in gaps if g <= TOUCH), 2), 'min bridging', round(min(g for g in gaps if g > TOUCH), 2))
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight')
print('ties', len(ties), 'gaps', sorted(round(ang(i, j) - 2 * np.degrees(rho), 1) for i, j in ties))
