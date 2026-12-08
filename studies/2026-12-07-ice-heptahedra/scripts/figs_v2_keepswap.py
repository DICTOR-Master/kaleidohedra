# Figure (§4-§5): keep and swap on the bond graph, and one real sideways contact of two keyed cells. DICTO 8 Dec 2026.
# With Claude (Anthropic). Exact (Fractions) for every claim; floats only for drawing.
# (a) The stacking of figs_v2_column.py (letters hhcc repeated). Drawn: the vertical plane through the A, B, C positions (it contains, for
#     every atom on it, its vertical bond and exactly one of its three sideways bonds); six layers, two periods along the plane. Every atom
#     is labelled by its ordered pair (Theorem 4: upper atom of layer i (x_i, x_i+1), lower atom (x_i, x_i-1)); checked: the label equals
#     the cell type of Theorem 1, every drawn bond has length 3c/8 exactly, KEEP holds on every vertical bond, SWAP on every sideways bond.
# (b) A real sideways contact: the upper atom of a c layer (cell ch) and the lower atom of the h layer above it (cell hc), bonded; the two
#     exact cells share one slanted hexagon (same six corners, checked). Key as exact_key.py: each cell carries bumps of its own letter on the
#     two corners of the hexagon AWAY from its vertical bond, sockets of its neighbour letter on the two corners TOWARD it, level corners
#     bare. Checked on this contact: every bump meets a socket of its letter, the level corners meet each other. The two cells are drawn
#     pulled apart along the bond; key marks as Figure 2 (h tall red, c low blue); key shapes illustrative.
import numpy as np
from fractions import Fraction as Fr
from figs_v2_common import (exact_cell, hl, dot, sub, add, atom, real, ctype, word_from_letters, face_polys, card_axes, shade,
                            PAIR, KEY, MARK)
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
LET = 'hhcc' * 3; W = word_from_letters(LET)
ok = True
# ---------- (a) the slice ----------
T0 = {'A': Fr(0), 'B': Fr(1, 3), 'C': Fr(2, 3)}            # position along the plane in units of sqrt3 (real t = sqrt3 * T)
LAY = list(range(4, 10))
def label(i, k): return (hl(W, i), hl(W, i + 1 if k else i - 1))
atoms = []                                                   # (i, k, T): T in units of sqrt3
for i in LAY:
    for r in range(-1, 3):
        T = T0[W[i]] + r
        if -Fr(1, 6) <= T <= Fr(13, 6): atoms += [(i, 0, T), (i, 1, T)]
def upos(i, k, T):                                           # u-coordinates of the atom at plane position T: (x, y) = T * (3/2, 1/2)
    return (Fr(3, 2) * T, Fr(1, 2) * T, Fr(i) + (Fr(3, 4) if k else 0))
def on_lattice(d): return (2 * d[1]).denominator == 1 and (d[0] - d[1]).denominator == 1 and d[2] == 0   # d = m a1 + n a2
ok &= all(on_lattice(sub(upos(i, k, T), atom(W, i, k))) for i, k, T in atoms)                             # every drawn atom is a real site
for i, k, T in atoms: ok &= ''.join(label(i, k)) == ctype(W, i, k)
vbonds, sbonds = [], []
S = {(i, k, T) for i, k, T in atoms}
for a in atoms:
    for b in atoms:
        if a >= b: continue
        d = sub(upos(*a), upos(*b))
        if dot(d, d) != Fr(3, 8): continue
        (vbonds if a[0] == b[0] else sbonds).append((a, b))
keep = all(label(a[0], a[1])[0] == label(b[0], b[1])[0] for a, b in vbonds)
swap = all(label(a[0], a[1]) == label(b[0], b[1])[::-1] for a, b in sbonds)
deg = {a: 0 for a in atoms}
for a, b in vbonds + sbonds: deg[a] += 1; deg[b] += 1
ok &= keep and swap and len(vbonds) == len(atoms) // 2
inner = [x for x in atoms if Fr(1, 3) <= x[2] <= Fr(5, 3) and LAY[0] < x[0] < LAY[-1]]
one_side = all(deg[x] <= 2 for x in atoms) and all(deg[x] == 2 for x in inner)       # vertical bond + exactly one in-plane sideways bond
ok &= one_side
print('every atom in the plane has its vertical bond and at most one sideways bond in it; every inner atom exactly one:', one_side, len(inner))
print(f'slice: {len(atoms)} atoms, {len(vbonds)} vertical bonds (keep holds: {keep}), {len(sbonds)} sideways bonds (swap holds: {swap})')
# ---------- (b) the contact ----------
iU = next(i for i in range(5, 9) if hl(W, i) == 'c' and hl(W, i + 1) == 'h')
U = exact_cell(W, iU, 1); L = exact_cell(W, iU + 1, 0); XU = U['X']
tU, tL = ctype(W, iU, 1), ctype(W, iU + 1, 0); ok &= (tU, tL) == ('ch', 'hc')
def marks(C, k, t, q):
    f = C['faces'][q]; pts = [C['corners'][a] for a in f]; zc = sum(p[2] for p in pts) / len(pts); out = []
    for p in pts:
        if p[2] == zc: out.append((p, 'bare', None)); continue
        away = (p[2] > zc) if k == 1 else (p[2] < zc)        # upper atom: vertical bond below it; lower atom: above it
        out.append((p, 'bump' if away else 'sock', t[0] if away else t[1]))
    return out
best = None
for q, f in U['faces'].items():
    v = U['nbr'][q]
    if len(f) != 6 or (v[0], v[1]) == (0, 0): continue
    XL = add(XU, v)
    if XL[2] != Fr(iU + 1): continue
    best = (q, v, XL); break
q, v, XL = best
sh = sub(XL, L['X'])                                         # lattice translate of L's column-(0,0) cell to the bonded atom
qL = next(r for r, w in enumerate(L['nbr']) if w == sub(XU, XL))
mU = {add(XU, p): (r, l) for p, r, l in marks(U, 1, tU, q)}; mL = {add(add(L['X'], sh), p): (r, l) for p, r, l in marks(L, 0, tL, qL)}
same = set(mU) == set(mL)
fit = same and all((mU[p][0] == mL[p][0] == 'bare') or ({mU[p][0], mL[p][0]} == {'bump', 'sock'} and mU[p][1] == mL[p][1]) for p in mU)
roles = sorted((mU[p], mL[p]) for p in mU) if same else []
ok &= same and fit and dot(v, v) == Fr(3, 8)
print(f'contact: upper atom of layer {iU} ({tU}) | lower atom of layer {iU + 1} ({tL}); shared hexagon identical: {same}; key fits: {fit}')
print('  corner roles (upper cell, lower cell):', roles)
# ---------- draw ----------
fig = plt.figure(figsize=(10.5, 5.6))
ax = fig.add_axes([0.0, 0.0, 0.5, 0.86])
P2 = lambda a: (float(a[2]) * 3 ** .5, float((Fr(a[0]) + (Fr(3, 4) if a[1] else 0)) * Fr(1)) * (2 / 3) ** .5)
for a, b in vbonds:
    (x1, y1), (x2, y2) = P2(a), P2(b); ax.plot([x1, x2], [y1, y2], color='0.25', lw=3.2, solid_capstyle='round', zorder=1)
for a, b in sbonds:
    (x1, y1), (x2, y2) = P2(a), P2(b); ax.plot([x1, x2], [y1, y2], color='0.35', lw=1.6, ls=(0, (3, 2)), zorder=1)
for a in atoms:
    x, y = P2(a); t = ''.join(label(a[0], a[1]))
    ax.text(x, y, t, ha='center', va='center', fontsize=8.5, zorder=3,
            bbox=dict(boxstyle='round,pad=0.22', facecolor=PAIR[t], edgecolor='k', lw=0.5))
for i in LAY:
    ax.text(-0.85, (i + 0.375) * (2 / 3) ** .5, f'layer {hl(W, i)}', ha='right', va='center', fontsize=9)
ax.plot([2.3, 2.6], [LAY[0] * 0.8165 - 0.25] * 2, color='0.25', lw=3.2); ax.text(2.65, LAY[0] * 0.8165 - 0.25, 'vertical bond: keep', va='center', fontsize=8.5)
ax.plot([2.3, 2.6], [LAY[0] * 0.8165 - 0.5] * 2, color='0.35', lw=1.6, ls=(0, (3, 2))); ax.text(2.65, LAY[0] * 0.8165 - 0.5, 'sideways bond: swap', va='center', fontsize=8.5)
ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-1.9, 4.2)
ax.set_title('(a) bond graph in the vertical plane through the A, B, C positions\n(letters hhcc repeated); each atom labelled by its pair', fontsize=10)
# (b) the shared hexagon opened like a book about a vertical hinge: left as the upper cell carries it, right as the lower cell carries it
ax = fig.add_axes([0.52, 0.04, 0.46, 0.78])
Hx = [add(XU, p) for p, _, _ in marks(U, 1, tU, q)]
Rh = np.array([real(p) for p in Hx]); ctr = Rh.mean(0); nv = real(v); nv /= np.linalg.norm(nv)
up = np.array([0, 0, 1.0]) - nv[2] * nv; up /= np.linalg.norm(up); sd = np.cross(up, nv)        # in-plane axes
xy = [((P - ctr) @ sd, (P - ctr) @ up) for P in Rh]
D = 0.62
def draw_mark(x, y, role, letter):
    if role == 'bare':
        ax.plot(x, y, 'o', ms=4, color='0.45', zorder=4); return
    hgt, col = KEY[letter]; ms = 15 if letter == 'h' else 9
    ax.plot(x, y, '^', ms=ms, color=col, mfc=col if role == 'bump' else 'white', mew=1.8, zorder=4)
for side, mk, name in ((-1, mU, f'{tU} cell\n(upper atom of the c layer)'), (1, mL, f'{tL} cell\n(lower atom of the h layer)')):
    pts = [(side * D - side * x, y) for x, y in xy]          # each face as seen from outside its own cell (mirror images)
    ax.add_patch(plt.Polygon(pts, closed=True, facecolor=PAIR[tU if side < 0 else tL], alpha=0.35, edgecolor='k', lw=1.0))
    for (X, Y), p in zip(pts, Hx):
        role, letter = mk[p]; draw_mark(X, Y, role, letter)
        lab = 'bare' if role == 'bare' else f'{"bump" if role == "bump" else "socket"} {letter}'
        ax.text(X + side * 0.07, Y + (0.06 if Y >= 0 else -0.06), lab, fontsize=8, ha='left' if side > 0 else 'right',
                va='bottom' if Y >= 0 else 'top')
    ax.text(side * D, -0.62, name + ('\nvertical bond below:\naway = upper pair' if side < 0 else '\nvertical bond above:\naway = lower pair'),
            ha='center', va='top', fontsize=8.5)
for (x, y) in xy:                                                                               # corners that coincide in the contact
    ax.plot([-D + x, D - x], [y, y], color='0.6', lw=0.6, ls=':', zorder=1)
ax.plot([0, 0], [-0.5, 0.5], color='0.3', lw=0.8, ls='--'); ax.text(0, 0.53, 'hinge', ha='center', fontsize=8, color='0.3')
ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-1.35, 1.35); ax.set_ylim(-1.0, 0.65)
ax.set_title(f'(b) the shared slanted hexagon of a real sideways bond\n{tU} | {tL}, opened like a book; filled: bump, open: socket;\ndotted lines join corners that coincide', fontsize=10)
fig.suptitle('Keep and swap: the cell types on the bond graph, and the key at one real sideways bond'
             '\n(key marks: h large red, c small blue; pair colours are labels)' + MARK, fontsize=10, y=1.0)
fig.savefig('../figures/figs_v2_keepswap.png', dpi=130, bbox_inches='tight')
print('FINAL ok' if ok else 'FINAL FAIL')
