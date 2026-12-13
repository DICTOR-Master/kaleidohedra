"""Part III figure (13 Dec 2026; with Claude (Anthropic)): James's tiling across its family, from the same exact cell as
fig_james.py (t9_exact.pkl, exact in w = tan(D/4)), at three members: w = 13/50 (D near 58 degrees), w = sqrt2 - 1 (D = 90
degrees: the square with one corner cut off) and w = 57/100 (D near 119 degrees); range sqrt5 - 2 < w < (sqrt5 - 1)/2.
Checks per member (shapely): the 25 cell translates have no overlaps and cover the central window. Same shading as Figure 7
(three classes, mirror images hatched; the cell bold). Writes FIG-p3-james-family.png. FINAL ok."""
import math, numpy as np, sympy as sp, itertools
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MP
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
exec(open('t9_cell.py').read().split("# a basis")[0])
def indep(u, v): return abs((u.conjugate() * v).imag) > 1e-6
e1 = cand[0]; e2 = next(x for x in cand if indep(e1[0], x[0]))
MEM = [(sp.Rational(13, 50), 'w = 13/50'), (sp.sqrt(2) - 1, 'w = √2 − 1 (D = 90°)'), (sp.Rational(57, 100), 'w = 57/100')]
lo, hi = sp.sqrt(5) - 2, (sp.sqrt(5) - 1) / 2
cols = ['#c9d3dd', '#9fb3c8', '#e3ddd0']; ok = True
fig, axs = plt.subplots(1, 3, figsize=(18, 6.4))
for ax, (WV, lab) in zip(axs, MEM):
    good = bool(lo < WV < hi)
    w0n = float(WV); Bm = np.array([[e1[0].real, e2[0].real], [e1[0].imag, e2[0].imag]])
    cell = []; seen = set()
    for k, (a, b, t, c) in sorted(EX.items()):
        tn = complex(sp.N(t.subs(w, w0))); co = np.linalg.solve(Bm, [tn.real, tn.imag]); fr = tuple(np.round(co - np.floor(co + 1e-9), 6) % 1)
        if (a, b, c, fr) not in seen: seen.add((a, b, c, fr)); cell.append(k)
    zv = complex(sp.N(z.subs(w, WV))); P = {L: complex(sp.N(PEX[L].subs(w, WV))) for L in 'ABCDE'}
    E1, E2 = complex(sp.N(e1[1].subs(w, WV))), complex(sp.N(e2[1].subs(w, WV)))
    tiles = []
    for k in cell:
        a, b, t, c = EX[k]; R = (1j) ** a * zv ** b; tv = complex(sp.N(t.subs(w, WV)))
        tiles.append(([R * (P[L] if c > 0 else P[L].conjugate()) + tv for L in 'ABCDE'], c, (a, b, c)))
    kinds = sorted({k for _, _, k in tiles}); cls = {}
    for kd in kinds:
        a, b, c = kd; partner = ((a + 2) % 4, b, c); cls[kd] = cls.get(partner, len(set(cls.values())))
    polys = []
    for m, n in itertools.product(range(-2, 3), repeat=2):
        for pts, c, kd in tiles:
            q = [p + m * E1 + n * E2 for p in pts]; polys.append(Polygon([(p.real, p.imag) for p in q]))
            ax.add_patch(MP([(p.real, p.imag) for p in q], closed=True, fc=cols[cls[kd] % 3], ec='#333333', lw=0.6,
                            hatch='////' if c < 0 else None, alpha=1.0 if (m, n) == (0, 0) else 0.55))
    for pts, c, kd in tiles: ax.add_patch(MP([(p.real, p.imag) for p in pts], closed=True, fill=False, ec='#000000', lw=2.0))
    allp = [p for pts, _, _ in tiles for p in pts]; cx = np.mean([p.real for p in allp]); cy = np.mean([p.imag for p in allp])
    ta = polys[0].area; over = max((a.intersection(b).area for a, b in itertools.combinations(polys, 2) if a.distance(b) < 1e-9), default=0)
    win = box(cx - 1.2, cy - 1.2, cx + 1.2, cy + 1.2); gap = win.difference(unary_union(polys)).area
    good &= over < 1e-9 * ta and gap < 1e-9 * win.area; ok &= good
    D = 4 * math.degrees(math.atan(float(WV)))
    print(lab, 'D = %.3f' % D, 'tiles per cell', len(tiles), 'overlap', over, 'gap', gap, 'ok' if good else 'FAIL')
    r = 2.6; ax.set_xlim(cx - r, cx + r); ax.set_ylim(cy - r, cy + r); ax.set_aspect('equal'); ax.axis('off')
    ax.set_title('%s, D = %.2f°' % (lab, D) if 'D =' not in lab else lab, fontsize=15)
fig.tight_layout(); fig.savefig('FIG-p3-james-family.png', dpi=170); print('FINAL ok' if ok else 'FINAL FAIL')
