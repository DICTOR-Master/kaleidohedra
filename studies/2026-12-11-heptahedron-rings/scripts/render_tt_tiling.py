"""DICTO 16 Dec 2026 (pyrochlore idea): the space-filling found by star_pair_search.py and proved exact by star_pair_exact.py (tiling 1):
TT-core stars (setting 2) in both orientations ('up' gold, 'down' amber) and small regular tetrahedra (blue) fill space; per period
two stars and two tetrahedra (volumes 2 x 952/3 + 2 x 8/3 = 640 = covolume). Left: the four bodies of one period. Right: every body
whose centre lies within a radius of the origin (a patch of the tiling). With Claude (Anthropic). Usage: render_tt_tiling.py OUTDIR"""
import itertools, os, sys, numpy as np
from fractions import Fraction as Fr
exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0])
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); LOGO = os.environ.get('LOGO')
TET = [tuple(Fr(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
neg = lambda P: [tuple(-x for x in p) for p in P]
tr = lambda P, t: [tuple(p[k] + t[k] for k in range(3)) for p in P]
STAR = [TT] + [limb(i, 2) for i in range(4)]
L, t1, t2, t3 = (8, 4, 0, 20, 12, 4), (2, 6, 2), (6, 6, 2), (4, 0, 0)       # tiling 1: tetrahedron 'T' at t2, '-T' at t3
a, b, c, d, e, f = L; basis = [(a, 0, 0), (b, d, 0), (c, e, f)]
BODIES = [('up', STAR, (0, 0, 0)), ('down', [neg(P) for P in STAR], t1), ('tet', [TET], t2), ('tet', [neg(TET)], t3)]
def cen(parts): pts = [p for P in parts for p in P]; return np.mean(np.array(pts, float), axis=0)
def patch(rad):
    out = []
    for m in itertools.product(range(-6, 7), repeat=3):
        v = tuple(sum(m[i] * basis[i][k] for i in range(3)) for k in range(3))
        for kind, parts, t in BODIES:
            tt = tuple(v[k] + t[k] for k in range(3)); P = [tr(Q, tt) for Q in parts]
            if np.linalg.norm(cen(P)) <= rad: out.append((kind, P))
    return out
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
COL = {'up': hex2rgb('#d9a521'), 'down': hex2rgb('#b8751c'), 'tet': hex2rgb('#5f8fc4')}
one = [(k, [tr(Q, t) for Q in parts]) for k, parts, t in BODIES]
big = patch(13)
print(f'period bodies {len(one)}; patch bodies {len(big)}: stars up {sum(1 for k, _ in big if k == "up")}, down {sum(1 for k, _ in big if k == "down")}, tetrahedra {sum(1 for k, _ in big if k == "tet")}')
fig, axs = plt.subplots(1, 2, figsize=(13, 7), dpi=150)
for ax, (B, title) in zip(axs, ((one, 'one period: a star up (gold), a star turned over (amber), two small tetrahedra (blue)'), (big, f'a patch of the tiling: {len(big)} bodies'))):
    T = []; fid = 0
    for k, P in B:
        for Q in P: T += tris_of(Q, COL[k], fid); fid += 100
    ax.imshow(np.clip(render3d(T, View(30, 22), 1000, 1000, ring_px=0.01, edge_px=1.4), 0, 1), interpolation='lanczos'); ax.axis('off'); ax.set_title(title, fontsize=9.5)
fig.suptitle('TT-core stars and small tetrahedra fill space (DICTO): two stars, up and down, and two tetrahedra per period; exact (star_pair_exact.py)', fontsize=11)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.92, 0.02, 0.06, 0.06]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'tt-star-tiling.png'), dpi=150, bbox_inches='tight'); print('FINAL ok (render; eye-check)')
