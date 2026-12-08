# Figure (§6): one oxygen cell cut into DICTO heptahedra, coloured by shape and by keyed kind. DICTO 8 Dec 2026. With Claude (Anthropic).
# Exact (Fractions) for every count; floats only for drawing. Cut exactly as exact_kinds_key2.py: each cell coned from its atom, every face
# split from its centroid into triangles; the tetrahedron (atom, centroid, two face corners), atom kept, is cut as in #126 (the other three
# corners cut off at a third). Shape = exact congruence class with the kept corner fixed (mirror images together); keyed kind = shape + the
# unordered pair of key marks at its two face corners (key of exact_key.py). Asserted: 60, 48, 54, 54 heptahedra; shapes per cell
# cc 3, hh 6, hc 7, ch 4, 8 in all; keyed kinds cc 7, hh 10, hc 11, ch 8, 16 in all; the heptahedra fill exactly 8/9 of each cell (the
# cut-off corners, 1/9, form the vertex stars at the cell's corners and face centroids).
# Drawn: the hc cell (h layer, next layer on its bonded side c), (a) heptahedra in place coloured by shape, (b) pulled apart by face and
# coloured by keyed kind, (c) the cut-off corners alone (the vertex stars). Colours label shapes and kinds only.
import itertools
import numpy as np
from fractions import Fraction as Fr
from figs_v2_common import exact_cell, hl, dot, sub, real, hull_polys, shade, card_axes, MARK
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from matplotlib.patches import Patch
WORDS = {'cc': 'ABCABCA', 'hh': 'BABABAB', 'hc': 'CABABCA', 'ch': 'ABCABAB'}    # upper atom of layer 3: own A, bonded side B
O = (Fr(0), Fr(0), Fr(0))
def tvol(T):
    a, b, c = (sub(T[s], T[0]) for s in (1, 2, 3))
    return abs(a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
def cut(T):
    """#126 piece of tetrahedron T = (kept, x, y, z): corners kept + each other corner moved a third toward each of the other three."""
    pts = [T[0]]
    for i in (1, 2, 3):
        for j in range(4):
            if j != i: pts.append(tuple(T[i][s] + (T[j][s] - T[i][s]) / 3 for s in range(3)))
    return pts
cells = {}; ok = True
for t, w in WORDS.items():
    ok &= hl(w, 3) + hl(w, 4) == t
    C = exact_cell(w, 3, 1); pieces = []; vol_cell = Fr(0); vol_hep = Fr(0)
    for q, f in C['faces'].items():
        P = [C['corners'][a] for a in f]; g = tuple(sum(p[s] for p in P) / len(P) for s in range(3)); v = C['nbr'][q]
        slanted = len(f) == 6 and (v[0], v[1]) != (0, 0)
        def mk(p):
            if not slanted or p[2] == g[2]: return 'bare'
            return ('bump ' + t[0]) if p[2] > g[2] else ('socket ' + t[1])     # upper atom: vertical bond below, away = above
        for s in range(len(P)):
            T = [O, g, P[s], P[(s + 1) % len(P)]]
            D = {(i, j): dot(sub(T[i], T[j]), sub(T[i], T[j])) for i in range(4) for j in range(4) if i != j}
            sig = min(tuple(D[(o[i], o[j])] for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
            mark = tuple(sorted((mk(P[s]), mk(P[(s + 1) % len(P)])))) if slanted else ()
            vt = tvol(T); vol_cell += vt; vol_hep += vt - sum(tvol([T[i]] + [tuple(T[i][u] + (T[j][u] - T[i][u]) / 3 for u in range(3)) for j in range(4) if j != i]) for i in (1, 2, 3))
            pieces.append(dict(T=T, sig=sig, mark=mark, face=q))
    ok &= vol_cell == C['vol']                                                     # the cones tile the cell exactly
    cells[t] = dict(C=C, pieces=pieces, vol=C['vol'], hep=vol_hep)
allsig = sorted({p['sig'] for c in cells.values() for p in c['pieces']})
allkk = sorted({(p['sig'], p['mark']) for c in cells.values() for p in c['pieces']})
for t in ('cc', 'hh', 'hc', 'ch'):
    ps = cells[t]['pieces']; cells[t]['n'] = (len(ps), len({p['sig'] for p in ps}), len({(p['sig'], p['mark']) for p in ps}))
    print(f'cell {t}: {cells[t]["n"][0]} heptahedra, {cells[t]["n"][1]} shapes, {cells[t]["n"][2]} keyed kinds; '
          f'heptahedra volume / cell volume = {cells[t]["hep"] / cells[t]["vol"]}')
want = {'cc': (60, 3, 7), 'hh': (48, 6, 10), 'hc': (54, 7, 11), 'ch': (54, 4, 8)}
ok &= all(cells[t]['n'] == want[t] for t in want) and len(allsig) == 8 and len(allkk) == 16
ok &= all(cells[t]['hep'] / cells[t]['vol'] == Fr(8, 9) for t in want)
# the cut-off pieces exactly: the tetrahedron minus the heptahedron = three corner tetrahedra (volume check per piece, exact)
def tip(T, i): return [T[i]] + [tuple(T[i][s] + (T[j][s] - T[i][s]) / 3 for s in range(3)) for j in range(4) if j != i]
corner_ok = all(tvol(p['T']) - sum(tvol(tip(p['T'], i)) for i in (1, 2, 3)) == Fr(8, 9) * tvol(p['T'])
                for c in cells.values() for p in c['pieces'])
ok &= corner_ok
print(f'all four cells: {len(allsig)} shapes, {len(allkk)} keyed kinds; counts as Proposition 5; heptahedra fill 8/9 of every cell: {ok}')
# ---------- draw the hc cell ----------
t = 'hc'; C = cells[t]['C']
SH = ['#c9a96e', '#7fa37a', '#8f8fc0', '#c27f7f', '#6fa6b8', '#b8b05a', '#a77fae', '#9a9a9a']          # 8 shape labels
shape_id = {s: i for i, s in enumerate(allsig)}
kk_here = sorted({(p['sig'], p['mark']) for p in cells[t]['pieces']}, key=lambda k: (shape_id[k[0]], k[1]))
KP = ['#c9a96e', '#5b8fc7', '#d9774a', '#7fa37a', '#a77fae', '#e0c341', '#6fb8b0', '#c25b6e', '#8c6d4f', '#9fb8d8', '#77777a', '#b9d68a']
KK = {k: KP[i] for i, k in enumerate(kk_here)}
ev, av = np.radians(22), np.radians(-50); VD = np.array([np.cos(ev) * np.cos(av), np.cos(ev) * np.sin(av), np.sin(ev)])
def front(pts):
    """faces of the convex piece with corners pts that face the viewer (back faces culled; reduces depth-sorting errors)."""
    c = np.mean(pts, axis=0); out = []
    for F in hull_polys(pts):
        n = np.cross(F[1] - F[0], F[2] - F[0])
        if n @ (F.mean(0) - c) < 0: n = -n
        if n @ VD > 0: out.append(F)
    return out
R = lambda p: real(p)
fig = plt.figure(figsize=(10.8, 6.4)); view = (22, -50); lim = 0.62
def panel(x0, polys, cols, title):
    ax = fig.add_axes([x0, 0.30, 0.32, 0.58], projection='3d')
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolor=(0.15, 0.15, 0.15), lw=0.3), autolim=False)
    card_axes(ax, lim); ax.set_box_aspect((1, 1, 1), zoom=1.35); ax.view_init(*view); ax.set_title(title, fontsize=10)
# (a) in place, by shape
polys, cols = [], []
for p in cells[t]['pieces']:
    for F in front([R(x) for x in cut(p['T'])]): polys.append(F); cols.append(shade(SH[shape_id[p['sig']]], F))
panel(0.0, polys, cols, f'(a) the {t} cell: {cells[t]["n"][0]} heptahedra in place,\ncoloured by shape ({cells[t]["n"][1]} of the 8)')
# (b) pulled apart by face, by keyed kind
polys, cols = [], []
for p in cells[t]['pieces']:
    v = C['nbr'][p['face']]; n = real(v); n /= np.linalg.norm(n)
    for F in front([R(x) + 0.15 * n for x in cut(p['T'])]): polys.append(F); cols.append(shade(KK[(p['sig'], p['mark'])], F))
panel(0.34, polys, cols, f'(b) pulled apart by face, coloured by keyed kind\n({cells[t]["n"][2]} keyed kinds in this cell)')
# (c) the cut-off corners: the vertex stars
polys, cols = [], []
for p in cells[t]['pieces']:
    T = p['T']
    for i in (1, 2, 3):
        for F in front([R(x) for x in tip(T, i)]): polys.append(F); cols.append(shade('#bdb6a6', F, 0.9))
panel(0.68, polys, cols, '(c) the cut-off corners (1/9 of the cell):\nvertex stars at the corners and face centroids')
fig.legend(handles=[Patch(facecolor=SH[i], edgecolor='k', label=f'shape {i + 1}') for i in range(8)], loc='upper left', ncol=2,
           fontsize=8.5, frameon=False, bbox_to_anchor=(0.0, 0.29), title='(a) shape colours (labels only;\nthe 8 shapes of all four cells)', title_fontsize=8.5)
def mtxt(m): return 'unkeyed face' if not m else ' + '.join(m)
fig.legend(handles=[Patch(facecolor=KK[k], edgecolor='k', label=f'shape {shape_id[k[0]] + 1}: {mtxt(k[1])}') for k in kk_here], loc='upper left',
           ncol=2, fontsize=8.5, frameon=False, bbox_to_anchor=(0.27, 0.29), title='(b) keyed kinds: shape + marks at its two face corners (labels only)', title_fontsize=8.5)
fig.suptitle('Heptahedra in the cells (Proposition 5): cc 60 / 3 / 7, hh 48 / 6 / 10, hc 54 / 7 / 11, ch 54 / 4 / 8'
             '\n(heptahedra / shapes / keyed kinds per cell)'
             '\n8 shapes and 16 keyed kinds in all; the heptahedra fill 8/9 of each cell; drawn: the hc cell' + MARK, fontsize=10, y=1.03)
fig.savefig('../figures/figs_v2_hepta.png', dpi=130, bbox_inches='tight')
print('FINAL ok' if ok else 'FINAL FAIL')
