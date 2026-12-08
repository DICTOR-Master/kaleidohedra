# Figure for #131 Version 2 (rigidity, §5): the one gap the published key leaves on bond faces, and why it cannot occur in a tiling.
# DICTO 9 Dec 2026. With Claude (Anthropic). Exact (Fractions, u-coordinates of exact_ice.py) for every claim; floats only for drawing.
# (a) A real contact across the bare horizontal hexagon of two cc cells (staggered): A = the cc prototype (upper atom, vertical bond
#     down), B = its true neighbour across the hexagon (a real placement of ice_place.py).
# (b) One of the 24 placements the key admits but which are not real: B turned 60 degrees about the vertical axis (eclipsed). At an edge
#     of the hexagon where A has a triangle, the triangle must be covered by a whole face of some cell C; drawn: C = the cell that covers it
#     in the real contact. Checked exactly (ice_close.py's test): all 48 placements of any of the four cells on that triangle overlap B;
#     the drawn overlap is the intersection of C and B (float, drawing only).
# (c) The optional edge mark, seen from above: on the bare horizontal hexagon of each c cell, the three edges shared with slanted
#     hexagons are marked. Each edge drawn twice: inner stroke = A's mark, outer stroke = B's. Real: every marked edge meets an unmarked
#     one; eclipsed: marked meets marked. Checked from the cells' own edge marks (ice_place.py 'hedge').
# Style as figs_v2_*.py of study 2026-12-07-ice-heptahedra (faces: triangles beige, hexagons blue; DICTO mark in the title).
import io, contextlib, sys, os
H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, H); sys.path.insert(0, os.path.join(H, '../../2026-12-07-ice-heptahedra/scripts'))
with contextlib.redirect_stdout(io.StringIO()):
    import ice_place as P
    import ice_close as Q
from fractions import Fraction as Fr
import numpy as np
from figs_v2_common import FACE, MARK, shade, card_axes, hull_polys
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import HalfspaceIntersection, ConvexHull
from scipy.optimize import linprog
SF = np.array([1.0, 3 ** .5, (2 / 3) ** .5]); I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); Z0 = (Fr(0),) * 3
ok = True
FA = P.PR['cc']['faces']
rp = next(p for p in P.ALL if p['ta'] == p['tb'] == 'cc' and p['fa']['cls'] == 'Hc' and p['real'] and p['proper'])
bp = next(p for p in Q.bad if p['ta'] == p['tb'] == 'cc' and p['proper'])
# B turned 60 degrees: the motion carrying the real B onto the eclipsed B fixes the vertical axis through A's atom, rotation of order 6
Lr, Tr = rp['L'], rp['T']; Lb, Tb = bp['L'], bp['T']
M = P.mm(Lb, P.inv(Lr)); Tm = P.sub(Tb, P.mv(M, Tr))
def pw(A, k):
    R_ = I3
    for _ in range(k): R_ = P.mm(R_, A)
    return R_
order = next((k for k in range(1, 13) if pw(M, k) == I3), None)
turn60 = P.det(M) > 0 and P.mv(M, P.EZ) == P.EZ and order == 6 and Tm == Z0
ok &= turn60
print("eclipsed B = real B turned about the vertical axis through A's atom; order", order, '; det', P.det(M), '; translation', Tm,
      '; a 60 degree turn:', turn60)
# the triangle edge and the cells C on A's triangle there
f = bp['fa']['f']
def tri_at(i):
    a, b = f[i], f[(i + 1) % 6]; return [j for j, d in enumerate(FA) if a in d['f'] and b in d['f'] and d['cls'] == 'T']
edge = next(i for i in range(6) if tri_at(i)); jt = tri_at(edge)[0]
Cs = Q.on_face('cc', jt)
PB = Q.poly(P.PR['cc']['faces'], Lb, Tb)
all_overlap = len(Cs) == 48 and all(Q.overlap(Q.poly(P.PR[q['tb']]['faces'], q['L'], q['T']), PB) for q in Cs)
creal = next(q for q in Cs if q['real'])
PC = Q.poly(P.PR[creal['tb']]['faces'], creal['L'], creal['T'])
PBr = Q.poly(P.PR['cc']['faces'], Lr, Tr)
real_free = not Q.overlap(PC, PBr) and not Q.overlap(PC, Q.poly(FA))
ok &= all_overlap and real_free and Q.overlap(PC, PB)
print(f'edge {edge} of the hexagon borders triangle face {jt} of A; placements on it: {len(Cs)}, all overlap eclipsed B: {all_overlap}; '
      f'drawn C = a real neighbour ({creal["tb"]}), overlaps eclipsed B: True, overlaps neither A nor real B: {real_free}')
# edge marks
def edge_pairs(p):
    out = []
    for i in range(6):
        pi = p['pi']; a0, a1 = pi[i], pi[(i + 1) % 6]
        ea = p['fa']['hedge'][a0] if (a1 - a0) % 6 == 1 else p['fa']['hedge'][a1]
        out.append((p['fa']['f'][a0], p['fa']['f'][a1], ea, p['fb']['hedge'][i]))
    return out
ER, EB = edge_pairs(rp), edge_pairs(bp)
ok &= all(a != b for *_, a, b in ER) and all(a == b for *_, a, b in EB) and sum(a for *_, a, _ in ER) == 3
print('real: every marked edge on an unmarked edge:', all(a != b for *_, a, b in ER), '| eclipsed: marked on marked, unmarked on unmarked:',
      all(a == b for *_, a, b in EB))
# ---------- draw ----------
def R(p): return np.array([float(x) for x in p]) * SF
def cellpolys(faces, L=I3, T=Z0): return [(d['cls'], np.array([R(P.add(P.mv(L, p), T)) for p in d['f']])) for d in faces]
def fcol(cls): return FACE[3] if cls == 'T' else FACE[6] if cls in ('S', 'Hc') else FACE[9]
def inter(Pa, Pb):
    Hs = [(np.array([float(x) for x in n]) / SF, float(d)) for n, d in Pa['H'] + Pb['H']]
    A = np.array([h[0] for h in Hs]); b = np.array([h[1] for h in Hs]); nr = np.linalg.norm(A, axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[A, nr], b_ub=b, bounds=[(None, None)] * 3 + [(0, 1)], method='highs')
    hs = HalfspaceIntersection(np.c_[A, -b], r.x[:3]); V = hs.intersections
    return hull_polys(V), V
fig = plt.figure(figsize=(11.2, 4.6))
VIEW = (16, -64)
def panel(rect, title):
    ax = fig.add_axes(rect, projection='3d', computed_zorder=False); ax.set_title(title, fontsize=9.5); return ax
def draw(ax, items, centre, lim=0.95):
    for polys, alpha, ec, col in items:
        cols = [shade(col or fcol(c), F, alpha) for c, F in polys]
        ax.add_collection3d(Poly3DCollection([F for _, F in polys], facecolors=cols, edgecolor=ec, lw=0.5))
    card_axes(ax, lim, centre); ax.view_init(*VIEW); ax.set_box_aspect((1, 1, 1), zoom=1.25)
def lab(ax, polys, name, dx=0.0, dz=0.0):
    c = np.mean(np.vstack([F for _, F in polys]), axis=0)
    ax.text(c[0] + dx, c[1], c[2] + dz, name, fontsize=11, ha='center', va='center', weight='bold', zorder=20)
cA = cellpolys(FA); cBr = cellpolys(P.PR['cc']['faces'], Lr, Tr); cBb = cellpolys(P.PR['cc']['faces'], Lb, Tb)
cC = cellpolys(P.PR[creal['tb']]['faces'], creal['L'], creal['T'])
hexc = np.mean([R(p) for p in f], axis=0)
ax = panel([0.0, 0.05, 0.36, 0.82], '(a) real contact (staggered):\ntwo cc cells across their bare horizontal hexagon')
draw(ax, [(cBr, 1.0, (0.15,) * 3, None), (cA, 1.0, (0.15,) * 3, None)], hexc)
lab(ax, cA, 'A'); lab(ax, cBr, 'B')
ax = panel([0.33, 0.05, 0.36, 0.82], '(b) admitted by the key, not real: B turned 60° (eclipsed);\n'
           "the cell C on A's triangle (grey) overlaps B (overlap dark)")
ov, V = inter(PC, PB)
draw(ax, [(cC, 0.20, (0.5,) * 3, (0.6, 0.6, 0.6)), (cBb, 0.25, (0.35,) * 3, None), (cA, 0.25, (0.35,) * 3, None),
          ([('x', F) for F in ov], 1.0, (0.0,) * 3, (0.12, 0.12, 0.12))], hexc)
lab(ax, cA, 'A'); lab(ax, cBb, 'B', dz=-0.15); lab(ax, cC, 'C', dz=-0.1)
print('overlap of C and eclipsed B: volume (float, drawing only)', ConvexHull(V).volume)
# (c) top view of the hexagon with the edge marks
ax = fig.add_axes([0.70, 0.12, 0.30, 0.66])
for k_, (E, ttl) in enumerate(((ER, 'real (staggered)'), (EB, 'eclipsed (one of the 24)'))):
    off = np.array([0.0, -1.25 * k_]); ctr2 = np.mean([R(a)[:2] for a, *_ in E], axis=0)
    for a, b, ea, eb in E:
        p, q = R(a)[:2] - ctr2, R(b)[:2] - ctr2; mid = (p + q) / 2; nrm = mid / np.linalg.norm(mid)
        for s, mk in ((-0.045, ea), (0.045, eb)):
            ax.plot(*np.c_[p + s * nrm + off, q + s * nrm + off], color='0.1' if mk else '0.72', lw=3.0 if mk else 1.0,
                    solid_capstyle='butt')
    ax.text(0.68, off[1], ttl, va='center', fontsize=8.5)
ax.text(-0.6, 0.62, "inner stroke: A's edge, outer stroke: B's edge; thick = marked", fontsize=8)
ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-0.65, 1.9); ax.set_ylim(-1.85, 0.7)
ax.set_title('(c) optional edge mark, from above:\nmarked meets unmarked', fontsize=9.5)
fig.suptitle('Rigidity: the one gap the key leaves on bond faces, and why no tiling contains it' + MARK, fontsize=10, y=1.0)
out = os.path.join(H, '../figures/figs_v2_rigidity.png')
fig.savefig(out, dpi=130, bbox_inches='tight')
print('FINAL ok' if ok else 'FINAL FAIL')
