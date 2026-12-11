# The simplest DICTO heptahedron in security rings, two ways of tying (DICTO 11 Dec 2026: "B1NR three per ring and six, both
# renders, as they will be slightly different scale and appearance"): six ties per ring (two per shared side, at 1/4 and 3/4,
# the ring pulled into a sharp triangle) and B1NR (three ties per ring, one at the middle of each shared side; the free
# corners stay round). Same layout as render_rings.py (120 rings of side 1/2, a cut face = 4 rings). The solid is convex, so a
# face is wholly in front or wholly behind: rings and tie heads are drawn over the shaded front faces.
# B1NR corrected (DICTO 11 Dec: "three connections per ring, not three zip ties"): each ring spans the midpoints of its
# grid triangle and is joined tip to tip to its three neighbours (one connection at each grid-edge midpoint); open gaps round
# every grid point (V − E + F = 2: 62 gaps). With the same rings the B1NR build is twice as large across as the six-tie build.
# Usage (compute host): LOGO=<dicto-logo.png> python3 render_ties.py <outdir>. With Claude (Anthropic).
import os, sys, math, numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.path import Path; from matplotlib.patches import PathPatch, Polygon
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); LOGO = os.environ.get('LOGO')
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'render_rings.py')).read()
src = src[:src.index('# ---- render')]
g = {'__name__': 'rr', 'sys': sys}; sys.argv = [sys.argv[0], OUT]; exec(compile(src, 'render_rings', 'exec'), g)
faces, cen, total = g['faces'], g['cen'], g['total']
# shared sides: every ring side is shared by exactly two rings (closed surface)
key = lambda p, q: tuple(sorted((tuple(np.round(p, 6)), tuple(np.round(q, 6)))))
sides = {}
for fi, (nm, rings) in enumerate(faces):
    for T in rings:
        for n in range(3): sides.setdefault(key(T[n], T[(n + 1) % 3]), []).append(1)
assert all(len(v) == 2 for v in sides.values()) and len(sides) == 3 * total // 2
print('rings', total, 'shared sides', len(sides), 'ties: six', 2 * len(sides), 'B1NR', len(sides))
def view(az, el):
    a, e = math.radians(az), math.radians(el)
    f = -np.array([math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)])
    r = np.cross(f, [0, 0, 1.0]); r /= np.linalg.norm(r); u = np.cross(r, f)
    L = -f * 0.55 + u * 0.65 - r * 0.45; L /= np.linalg.norm(L)
    return f, r, u, L
def rounded(P, k):
    verts, codes = [], []
    for n in range(3):
        a, b, c = P[n - 1], P[n], P[(n + 1) % 3]
        verts += [b + (a - b) * k, b, b + (c - b) * k]
        codes += ([Path.MOVETO] if not codes else [Path.LINETO]) + [Path.CURVE3, Path.CURVE3]
    verts.append(verts[0]); codes.append(Path.CLOSEPOLY); return Path(verts, codes)
STYLE = {'six': dict(k=0.10, ts=(0.25, 0.75), shrink=0.035, title='six ties per ring (two per side): 120 rings, 360 ties'),
         'b1nr': dict(k=0.14, ts=(), tips=True, shrink=0.0, mid=True,
                      title='B1NR, three connections per ring, tip to tip: 120 rings, 180 connections, 62 open gaps')}
FACE, CUT, RING, TIE, EDGE = np.array([0.85, 0.66, 0.2]), np.array([0.95, 0.85, 0.55]), '#f7f7f2', '#111111', '#1c1c1c'
for name, st in STYLE.items():
    fig, axs = plt.subplots(1, 2, figsize=(12, 6.3), dpi=160)
    for ax, (az, el, vt) in zip(axs, ((215, -30, 'kept corner in front'), (35, 28, 'base hexagon and cut faces (light)'))):
        f, r, u, L = view(az, el); pr = lambda P: np.array([[p @ r, p @ u] for p in P])
        for fi, (nm, rings) in enumerate(faces):
            n = np.cross(rings[0][1] - rings[0][0], rings[0][2] - rings[0][0]); n /= np.linalg.norm(n)
            if n @ (rings[0][0] - cen) < 0: n = -n
            if n @ f > -1e-9: continue
            shade = 0.55 + 0.45 * max(0.0, float(n @ L)); base = (CUT if nm.startswith('cut') else FACE) * shade
            for T in rings:
                ax.add_patch(Polygon(pr(T), closed=True, fc=np.clip(base, 0, 1), ec='none', zorder=1))
            for T in rings:
                if st.get('mid'): T = [(T[m] + T[(m + 1) % 3]) / 2 for m in range(3)]   # B1NR: the ring spans the midpoints
                c3 = sum(T) / 3; Ti = [c3 + (p - c3) * (1 - st['shrink']) for p in T]
                ax.add_patch(PathPatch(rounded(pr(Ti), st['k']), fc='none', ec=RING, lw=2.2, zorder=2, capstyle='round'))
                ax.add_patch(PathPatch(rounded(pr(Ti), st['k']), fc='none', ec='#5a5a52', lw=0.5, zorder=3))
                for m in range(3):
                    a, b = Ti[m], Ti[(m + 1) % 3]
                    for t in st['ts']:
                        p = pr([a + (b - a) * t])[0]; ax.plot(*p, marker='s', ms=2.2, color=TIE, zorder=4)
                if st.get('tips'):
                    for p in pr(Ti): ax.plot(*p, marker='s', ms=2.4, color=TIE, zorder=4)
        ax.set_aspect('equal'); ax.autoscale_view(); ax.axis('off'); ax.set_title(vt, fontsize=10)
    fig.suptitle(f'Simplest DICTO heptahedron in security rings, {st["title"]}', fontsize=10)
    if LOGO:
        lg = plt.imread(LOGO); a2 = fig.add_axes([0.9, 0.02, 0.08, 0.08]); a2.imshow(lg); a2.axis('off')
    fig.savefig(os.path.join(OUT, f'heptahedron-rings-{name}.png'), dpi=160, bbox_inches='tight'); plt.close(fig)
ok = len(sides) == 180 and total == 120 and all(os.path.exists(os.path.join(OUT, f'heptahedron-rings-{n}.png')) for n in STYLE)
print('FINAL ok' if ok else 'FINAL FAIL: counts or images missing')
