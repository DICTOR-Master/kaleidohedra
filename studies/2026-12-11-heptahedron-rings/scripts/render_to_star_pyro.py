"""DICTO 16 Dec 2026 ("two star pyrochlores?!"): the second Star Pyrochlore, from the TO-core star (render_tet_star.py setting A: a
regular tetrahedron of edge 6 TO edges with six wedge grooves; corners at 3 n, n = (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1)) and small
regular tetrahedra of one TO edge (sqrt2), corner to corner: a breathing pyrochlore 6 : 1. Diamond net with bonds 7/2 n: star at every
A site (corners A + 3n), small tetrahedron at every B = A + 7/2 n (corners B - n/2). Exact checks (shared corners, no overlaps), render
beside the TT one. With Claude (Anthropic)."""
import itertools, os, sys, numpy as np
from fractions import Fraction as Fr
from scipy.optimize import linprog
exec(open('render_tet_star.py').read().split('vTO = vol(TO)')[0])
STAR = [TO] + [arm(n, 'A') for n in NS]
h = Fr(7, 2)
def tr(P, t): return [tuple(p[k] + t[k] for k in range(3)) for p in P]
gen = [tuple(h * (ni[k] - nj[k]) for k in range(3)) for ni, nj in itertools.permutations(NS, 2)]
A = sorted({(Fr(0),) * 3} | {g for g in gen})
stars = [[tr(P, a) for P in STAR] for a in A]
Bs = sorted({tuple(a[k] + h * n[k] for k in range(3)) for a in A for n in NS})
smalls = [[tuple(c[k] - Fr(n[k], 2) for k in range(3)) for n in NS] for c in Bs]
cs = [tuple(a[k] + 3 * n[k] for k in range(3)) for a in A for n in NS]
shared = all(sum(1 for s in smalls if c in set(s)) == 1 for c in cs)
allp = [P for st in stars for P in st] + smalls
owner = [i for i, st in enumerate(stars) for _ in st] + [-1 - j for j in range(len(smalls))]
Hs = [[(np.array(n, float), float(d)) for (n, d) in facets(P)] for P in allp]; over = 0
for i, j in itertools.combinations(range(len(Hs)), 2):
    if owner[i] == owner[j] and owner[i] >= 0: continue
    A_ = np.array([list(n) + [np.linalg.norm(n)] for n, d in Hs[i] + Hs[j]]); b_ = np.array([d for n, d in Hs[i] + Hs[j]])
    r = linprog([0, 0, 0, -1], A_ub=A_, b_ub=b_, bounds=[(None, None)] * 3 + [(0, None)])
    if r.success and r.x[3] > 1e-9: over += 1
print(f'TO Star Pyrochlore: {len(stars)} stars, {len(smalls)} small tetrahedra; every star corner shared with exactly one: {shared}; overlaps: {over}')
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
GOLDC, CORE2, BLUE, TOC = hex2rgb('#d9a521'), hex2rgb('#e8c25a'), hex2rgb('#5f8fc4'), hex2rgb('#7fa6cf')
fig, axs = plt.subplots(1, 2, figsize=(13, 7), dpi=150)
T = []; fid = 0
for st in stars:
    for k, P in enumerate(st): T += tris_of(P, TOC if k == 0 else GOLDC, fid); fid += 100
for P in smalls: T += tris_of(P, BLUE, fid); fid += 100
axs[0].imshow(np.clip(render3d(T, View(30, 22), 1000, 1000, ring_px=0.01, edge_px=1.6), 0, 1), interpolation='lanczos'); axs[0].axis('off')
axs[0].set_title(f'TO Star Pyrochlore (6 : 1): {len(stars)} TO-core stars, {len(smalls)} small tetrahedra', fontsize=9.5)
ns = {}
exec(open('render_breathing.py').read().split('A, stars, smalls = patch(1)')[0], ns)
Ap2, st2, sm2 = ns['patch'](1); T2 = []; fid = 0
for st in st2:
    for k, P in enumerate(st): T2 += tris_of(P, CORE2 if k == 0 else GOLDC, fid); fid += 100
for P in sm2: T2 += tris_of(P, BLUE, fid); fid += 100
axs[1].imshow(np.clip(render3d(T2, View(30, 22), 1000, 1000, ring_px=0.01, edge_px=1.6), 0, 1), interpolation='lanczos'); axs[1].axis('off')
axs[1].set_title(f'TT Star Pyrochlore (5 : 1): {len(st2)} TT-core stars, {len(sm2)} small tetrahedra', fontsize=9.5)
fig.suptitle('Two Star Pyrochlores: grooved-tetrahedron stars (gold) and small tetrahedra (blue) corner to corner', fontsize=11)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.92, 0.02, 0.06, 0.06]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'two-star-pyrochlores.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if shared and over == 0 else 'FINAL FAIL')
