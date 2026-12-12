"""Figure (13 Dec 2026; with Claude (Anthropic)): James's tiling of the type-9 pentagon at w = 1/3 (D = 4 arctan 1/3),
from the exact cell (t9_exact.pkl): the six pentagons of one cell outlined bold, lattice copies around; three tile classes
in three neutral greys-blues, mirror images hatched; the corners that lie inside sides marked. Writes FIG-p3-james-tiling.png."""
import math, numpy as np, sympy as sp, itertools
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MP
exec(open('t9_cell.py').read().split("# a basis")[0])
def indep(u, v): return abs((u.conjugate() * v).imag) > 1e-6
e1 = cand[0]; e2 = next(x for x in cand if indep(e1[0], x[0]))
WV = 1 / 3
Bm = np.array([[e1[0].real, e2[0].real], [e1[0].imag, e2[0].imag]])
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
# classes under the p2 group: tiles related by a half-turn share a class: pair by (turn + 2 quarter turns)
kinds = sorted({k for _, _, k in tiles}); cls = {}
for kd in kinds:
    a, b, c = kd; partner = ((a + 2) % 4, b, c)
    cls[kd] = cls.get(partner, len(set(cls.values())))
cols = ['#c9d3dd', '#9fb3c8', '#e3ddd0']
fig, ax = plt.subplots(figsize=(7, 7))
for m, n in itertools.product(range(-2, 3), repeat=2):
    for pts, c, kd in tiles:
        q = [p + m * E1 + n * E2 for p in pts]
        ax.add_patch(MP([(p.real, p.imag) for p in q], closed=True, fc=cols[cls[kd] % 3], ec='#333333', lw=0.6,
                        hatch='////' if c < 0 else None, alpha=1.0 if (m, n) == (0, 0) else 0.55))
for pts, c, kd in tiles:
    ax.add_patch(MP([(p.real, p.imag) for p in pts], closed=True, fill=False, ec='#000000', lw=2.0))
p0 = tiles[0][0]
for L, p in zip('ABCDE', p0): ax.annotate(L, (p.real, p.imag), xytext=(3, 3), textcoords='offset points', fontsize=9)
allp = [p for pts, _, _ in tiles for p in pts]
cx = np.mean([p.real for p in allp]); cy = np.mean([p.imag for p in allp]); r = 2.6
ax.set_xlim(cx - r, cx + r); ax.set_ylim(cy - r, cy + r); ax.set_aspect('equal'); ax.axis('off')
fig.savefig('FIG-p3-james-tiling.png', dpi=220, bbox_inches='tight'); print('classes', cls, 'FINAL ok')
