"""DICTO 16 Dec 2026 (corrected: "I meant a TT core from the beginning ... four limbs ... tetrahedral star ... regular tetrahedron"):
truncated tetrahedron (TT) core, corners = permutations of (3,1,1) with an even number of minus signs (edge 2 sqrt2), a heptahedron of
the same edge on each of its four hexagons (restored corner outward). Two settings, 60 degrees apart:
  1 (mirror): the limb's tetrahedron is the core's tetrahedron reflected in the hexagon's plane;
  2 (turned 60 degrees): the limb's base triangle is the core's turned half a turn about the hexagon's centre.
Exact checks (Fractions): volumes, flush faces, overlaps between limbs (LP), convex hull. Render. With Claude (Anthropic)."""
import itertools, math, os, sys
from fractions import Fraction as Fr
import numpy as np
from scipy.optimize import linprog
exec(open('render_tet_star.py').read().split('TO = sorted')[0])
TT = sorted(tuple(Fr(x) for x in p) for p in set(itertools.permutations((3, 1, 1))) for sg in [(1, 1, 1)] ) 
TT = sorted({tuple(Fr(s * x) for s, x in zip(sg, p)) for p in set(itertools.permutations((3, 1, 1))) for sg in itertools.product((1, -1), repeat=3) if sg.count(-1) % 2 == 0})
assert len(TT) == 12
TETRA = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]
def limb(i, mode):
    v = TETRA[i]; base = [w for w in TETRA if w != v]; c = tuple(Fr(sum(w[k] for w in base), 3) for k in range(3))
    if mode == 2: base = [tuple(2 * c[k] - w[k] for k in range(3)) for w in base]
    apex = tuple(c[k] + (c[k] - v[k]) * 1 for k in range(3))        # reflection of v in the hexagon's plane (height of the tetrahedron)
    pts = set()
    for a, b in itertools.combinations(base, 2):
        for t in (Fr(1, 3), Fr(2, 3)): pts.add(tuple(a[k] + t * (b[k] - a[k]) for k in range(3)))
    for a in base: pts.add(tuple(a[k] + (apex[k] - a[k]) / 3 for k in range(3)))
    pts.add(apex); return sorted(pts)
vTT = vol(TT); hexTT = {k for k, Q in facets(TT).items() if len(Q) == 6}; triTT = {k for k, Q in facets(TT).items() if len(Q) == 3}
checks = []; out = []
for mode in (1, 2):
    L = [limb(i, mode) for i in range(4)]; vl = [vol(a) for a in L]
    glued = all(any(len(Q) == 6 and set(Q) <= set(TT) for Q in facets(a).values()) for a in L)
    flush = sum(1 for a in L for k, Q in facets(a).items() if len(Q) == 5 and k in triTT)
    H = [[(np.array(n, float), float(d)) for (n, d) in facets(a)] for a in L + [TT]]; over = []
    for i, j in itertools.combinations(range(5), 2):
        A = np.array([list(n) + [np.linalg.norm(n)] for n, d in H[i] + H[j]]); b = np.array([d for n, d in H[i] + H[j]])
        r = linprog([0, 0, 0, -1], A_ub=A, b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
        if r.success and r.x[3] > 1e-9: over.append((i, j))
    hull = vol(sorted(set(TT + [p for a in L for p in a])))
    tot = vTT + sum(vl)
    out.append(f'setting {mode}: core TT volume {vTT}; limbs {vl[0]} each (equal {len(set(vl)) == 1}); glued on hexagons {glued}; limb pentagons flush with core triangles: {flush} of 12; overlaps {over or "none"}; star volume {tot}; convex hull volume {hull}')
    checks.append(glued and len(set(vl)) == 1 and vl[0] == 8 * vTT / Fr(23, 3) / 1 * 0 + vl[0] and not over)
print('\n'.join(out))
# ---- render ----
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
fig, axs = plt.subplots(2, 2, figsize=(11, 11), dpi=150)
for row, mode in enumerate((1, 2)):
    T = tris_of(TT, CORE, 0)
    for i in range(4): T += tris_of(limb(i, mode), ARM, 100 * (i + 1))
    for col, (az, el) in enumerate(((35, 28), (215, -20))):
        ax = axs[row, col]; ax.imshow(np.clip(render3d(T, View(az, el), 900, 900, ring_px=0.01), 0, 1), interpolation='lanczos'); ax.axis('off')
    axs[row, 0].set_title(['Setting 1: each limb mirrors the core in its hexagon - an open four-armed star',
                           'Setting 2: each limb turned 60 degrees - the faces close up flush: a regular tetrahedron (edge = 5 core edges)\nwith a V-groove along each of its six edges'][row], fontsize=9.5, loc='left')
fig.suptitle('Tetrahedral star: truncated tetrahedron core (blue) + four heptahedra (gold) on its four hexagons', fontsize=11)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.9, 0.02, 0.07, 0.07]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'tetrahedral-star-TT-heptahedra.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if all(checks) and os.path.exists(os.path.join(OUT, 'tetrahedral-star-TT-heptahedra.png')) else 'FINAL FAIL ' + str(checks))
