"""DICTO 16 Dec 2026 ("breathing pyrochlore again perhaps"; "yes render it"): breathing pyrochlore, ratio 5 : 1, with the TT stars
(setting 2: a regular tetrahedron of edge 5 core edges, grooved) as the large tetrahedra and small regular tetrahedra (edge = 1 core
edge, the grooves' size) as the small ones, corner to corner. Construction: diamond net with bonds 6 b (b = (1,1,1), (1,-1,-1),
(-1,1,-1), (-1,-1,1)); a star centred at every A site (corners A - 5 b), a small tetrahedron at every B site (corners B + b); each
corner is shared by one star and one small tetrahedron. Exact checks: shared corners, no overlaps (LP). Open framework (the cages
between the tetrahedra stay empty, as in every pyrochlore). With Claude (Anthropic)."""
import itertools, os, sys, numpy as np
from fractions import Fraction as Fr
from scipy.optimize import linprog
exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0])
B4 = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
STAR = [TT] + [limb(i, 2) for i in range(4)]
corners0 = sorted({tuple(Fr(-5 * x) for x in b) for b in B4})
assert set(corners0) <= set(p for P in STAR for p in P), 'star corners are not at -5 b'
def tr(P, t): return [tuple(p[k] + t[k] for k in range(3)) for p in P]
def patch(nstar_shell):
    A = [(0, 0, 0)]
    if nstar_shell >= 1: A += [tuple(6 * (bi[k] - bj[k]) for k in range(3)) for bi, bj in itertools.permutations(B4, 2)]
    A = sorted(set(A)); Bs = set()
    for a in A:
        for b in B4: Bs.add(tuple(a[k] - 6 * b[k] for k in range(3)))
    stars = [[tr(P, a) for P in STAR] for a in A]
    smalls = [[tuple(Fr(c[k] + b[k]) for k in range(3)) for b in B4] for c in sorted(Bs)]
    return A, stars, smalls
A, stars, smalls = patch(1)
cs = [set(tuple(Fr(x) for x in p) for p in tr(corners0, a)) for a in A]
shared = all(sum(1 for s in smalls if c in set(s)) == 1 for cc in cs for c in cc)
allpieces = [P for st in stars for P in st] + smalls
Hs = [[(np.array(n, float), float(d)) for (n, d) in facets(P)] for P in allpieces]; over = 0
owner = [i for i, st in enumerate(stars) for _ in st] + [-1 - j for j in range(len(smalls))]
for i, j in itertools.combinations(range(len(Hs)), 2):
    if owner[i] == owner[j] and owner[i] >= 0: continue
    A_ = np.array([list(n) + [np.linalg.norm(n)] for n, d in Hs[i] + Hs[j]]); b_ = np.array([d for n, d in Hs[i] + Hs[j]])
    r = linprog([0, 0, 0, -1], A_ub=A_, b_ub=b_, bounds=[(None, None)] * 3 + [(0, None)])
    if r.success and r.x[3] > 1e-9: over += 1
print(f'{len(stars)} stars, {len(smalls)} small tetrahedra; every star corner shared with exactly one small tetrahedron: {shared}; overlapping pairs: {over}')
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
GOLDC, CORE2, BLUE = hex2rgb('#d9a521'), hex2rgb('#e8c25a'), hex2rgb('#5f8fc4')
fig, axs = plt.subplots(1, 2, figsize=(13, 7), dpi=150)
for ax, (nsh, title, az, el) in zip(axs, ((0, 'one star and its four small tetrahedra', 30, 22), (1, f'{len(stars)} stars (gold) and {len(smalls)} small tetrahedra (blue), corner to corner', 30, 22))):
    Ap, st, sm = patch(nsh); T = []; fid = 0
    for s in st:
        for k, P in enumerate(s): T += tris_of(P, CORE2 if k == 0 else GOLDC, fid); fid += 100
    for P in sm: T += tris_of(P, BLUE, fid); fid += 100
    ax.imshow(np.clip(render3d(T, View(az, el), 1000, 1000, ring_px=0.01, edge_px=1.6), 0, 1), interpolation='lanczos'); ax.axis('off'); ax.set_title(title, fontsize=9.5)
fig.suptitle('Star Pyrochlore (DICTO): a breathing pyrochlore 5 : 1 - TT-core stars (large, gold) and small tetrahedra (blue) sharing corners; open framework', fontsize=11)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.92, 0.02, 0.06, 0.06]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'star-pyrochlore.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if shared and over == 0 and len(stars) == 13 and len(smalls) == 28 else 'FINAL FAIL')
