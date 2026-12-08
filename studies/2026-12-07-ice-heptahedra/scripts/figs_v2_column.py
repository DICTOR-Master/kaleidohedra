# Figure (§1): a real stacking built from the four exact cells. DICTO 8 Dec 2026 ("Four cells also needs more figs"). With Claude (Anthropic).
# Stacking: the letter word hhcc repeated (positions ...ABABCACABCBC..., period 12 layers). One period, four layers h h c c, is drawn as
# a column of eight cells (lower and upper atom of each layer), the atoms chosen along one chain of bonds: each layer's vertical bond and,
# between layers, the sideways bond that lies in the vertical plane through the A, B, C positions (offset dx = 3 dy in u-coordinates).
# Every cell is computed exactly (exact_ice.py, distance certificate) at its own atom and coloured by its type (own letter, next letter on
# its bonded side); the colours label the four types only. Checks: each cell has Theorem 1's corners, face sizes and volume for its
# letters; all four types occur; consecutive cells of the chain share a face (the bond's bisector), i.e. the column is face to face.
import numpy as np
from fractions import Fraction as Fr
from figs_v2_common import (shade, exact_cell, hl, dot, sub, add, atom, real, ctype, matches_table, word_from_letters, face_polys, card_axes,
                            PAIR, PAIR_NAME, MARK)
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from matplotlib.patches import Patch
LET = 'hhcc' * 3; W = word_from_letters(LET)               # layer j has letter LET[j-1]
LAYERS = [5, 6, 7, 8]
ok = [hl(W, j) for j in LAYERS] == list('hhcc')
# the chain: start at column (0, 0) of layer 5 (lower atom), go up the vertical bond, then along the in-plane sideways bond
chain = []; m, n = 0, 0
for i in LAYERS:
    chain += [(i, 0, m, n), (i, 1, m, n)]
    if i == LAYERS[-1]: break
    XU = atom(W, i, 1, m, n)
    cand = [(mm, nn) for mm in range(m - 2, m + 3) for nn in range(n - 2, n + 3)
            if dot(sub(atom(W, i + 1, 0, mm, nn), XU), sub(atom(W, i + 1, 0, mm, nn), XU)) == Fr(3, 8)]
    ok &= len(cand) == 3                                     # three sideways bonds up
    inplane = [c for c in cand if (lambda d: d[0] == 3 * d[1])(sub(atom(W, i + 1, 0, *c), XU))]
    ok &= len(inplane) == 1; m, n = inplane[0]
cells = []
for (i, k, m, n) in chain:
    C = exact_cell(W, i, k); t = ctype(W, i, k); ok &= matches_table(C, t)
    sh = real(atom(W, i, k, m, n)) - real(atom(W, i, k))     # lattice translate of the column-(0,0) cell
    cells.append((i, k, t, C, sh, real(atom(W, i, k, m, n))))
types = [c[2] for c in cells]; ok &= set(types) == set(PAIR)
# face-to-face: consecutive atoms are bonded (3/8) and their cells share the face across that bond (same corner set, exactly)
def abs_corners(C, i, k, m, n):
    X = atom(W, i, k, m, n); return {add(X, p) for p in C['corners']}, X
share = True
for (a, b) in zip(chain, chain[1:]):
    Ca = exact_cell(W, a[0], a[1]); Cb = exact_cell(W, b[0], b[1])
    Sa, Xa = abs_corners(Ca, *a); Sb, Xb = abs_corners(Cb, *b)
    share &= dot(sub(Xa, Xb), sub(Xa, Xb)) == Fr(3, 8)
    qa = next(q for q, v in enumerate(Ca['nbr']) if add(Xa, v) == Xb)
    fa = {add(Xa, Ca['corners'][s]) for s in Ca['faces'][qa]}
    share &= fa <= Sb and len(fa) >= 3
ok &= share
print('stacking positions', W, '| letters', ''.join(hl(W, j) for j in range(1, len(W) - 1)))
print('column (layer, atom 0 lower / 1 upper, type):', [(c[0], c[1], c[2]) for c in cells])
print('every cell matches Theorem 1 for its letters; all four types; consecutive cells share their bond face:', ok)
# ---- draw ----
fig = plt.figure(figsize=(6.4, 6.6)); ax = fig.add_axes([0.0, 0.0, 1.0, 0.93], projection='3d')
gap = 0.22                                                     # pull-apart: each cell moved up by gap per position in the column
polys, cols = [], []
for s, (i, k, t, C, sh, X) in enumerate(cells):
    for q, F in face_polys(C, sh + np.array([0, 0, gap * s])).items():
        polys.append(F); cols.append(shade(PAIR[t], F))
ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolor=(0.12, 0.12, 0.12), lw=0.55))
Z = [X[2] + gap * s for s, (_, _, _, _, _, X) in enumerate(cells)]
ctr = np.mean([X + np.array([0, 0, gap * s]) for s, (*_, X) in enumerate(cells)], axis=0)
lim = (max(Z) - min(Z)) / 2 + 0.55; card_axes(ax, lim, ctr); ax.view_init(14, 128)
ax.set_box_aspect((1, 1, 1), zoom=1.45)
az = np.radians(128); right = np.array([-np.sin(az), np.cos(az), 0.0])          # screen-right direction of the view
allc = np.vstack([F for F in polys]); smin, smax = (allc @ right).min(), (allc @ right).max()
for s, (i, k, t, C, sh, X) in enumerate(cells):            # labels in one column right of the cells, at each cell's height
    P = X + np.array([0, 0, gap * s]); P = P + right * (smax + 0.12 - P @ right)
    ax.text(P[0], P[1], P[2], f'layer {i - LAYERS[0] + 1} ({hl(W, i)}), {"upper" if k else "lower"} atom:  {t}', fontsize=9, ha='left', va='center', color=tuple(0.6 * np.array(matplotlib.colors.to_rgb(PAIR[t]))))
ax.legend(handles=[Patch(facecolor=PAIR[t], edgecolor='k', label=f'{t}  ({PAIR_NAME[t]})') for t in ('cc', 'hh', 'hc', 'ch')],
          loc='upper left', bbox_to_anchor=(0.02, 0.9), fontsize=9, title='cell type (colours are labels)', title_fontsize=8.5, frameon=False)
fig.suptitle('A real stacking from the four exact cells: letters hhcc repeated (positions …ABABCACABCBC…)'
             '\none period: eight cells along one chain of bonds, pulled apart vertically' + MARK, fontsize=10)
fig.savefig('../figures/figs_v2_column.png', dpi=130, bbox_inches='tight')
print('FINAL ok' if ok else 'FINAL FAIL')
