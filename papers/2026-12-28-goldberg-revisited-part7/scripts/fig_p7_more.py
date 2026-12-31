"""Goldberg's Space-Fillers Revisited, Part VII (31 Dec 2026): the figures of our own reconstructions (Figures 1 to 9 of the draft).
Every solid comes from the exact models of the Part VII study (studies/2026-12-27-goldberg-part7-dodecahedra/scripts), read
through fig_p7_figs.py (the script of the gallery and parents figures): p7_honeycomb.cell, p7_vi.solid, p7_viii.half, Part IV's
exact_16i (H16, wedge) as in p7_ix.py, p7_x.solid, Part V's pinunions9.tri_cluster, the rhombic dodecahedron RDV and its sweep.
Every number drawn or captioned is asserted here in exact rational arithmetic (Fractions) before anything is drawn; floats only
to draw. Figures:
  table  - Fig. 1: faces by number of sides of the sixteen rebuilt solids (Table 1), with edges and vertex degrees.
  honey  - Fig. 2: the six honeycomb cells of Section 4.1, each pulled apart into its prism and its two caps.
  layer  - Fig. 3: two layers of 12-II (rectangle (2, 0), (0, 1), H = 1, rises 1/2): the lattice 2u, 2v, (u + v, 2H + 2r).
  zono   - Fig. 4: 12-IV: the rhombic dodecahedron, one zone lengthened by 3/10, the cube swept along w = (1/2, 1, 3/2) from -w
           to w (the normal form of Theorem 1(c)), and a block of its lattice tiling by 2(e_i + w).
  bee    - Fig. 5: 12-VI, 12-VI-0 and the control (bottom half-turned: the rhombic dodecahedron); two layers locking.
  viii   - Fig. 6: halves of the truncated octahedron by -t x + y = 0, t = 0, 1/8, 1/4, 3/8, 1/2.
  ix     - Fig. 7: parts of 16-I between half-planes at 120 deg, t = -2, -2/3, 0, 1/6, 1/3, 2/3.
  union  - Fig. 8: the union of four 7-XXIX at f = 1/5, 1/4, 1/3, 2/5 and its plan: P = (f, 1 - 2f, f).
  type3  - Fig. 9: the 12-X layer: Kershner type-3 tiling by the turns about E1, E2, E3; three cells about E1; the next layer
           by the half-turn about E1 E2 at height L.
Usage: fig_p7_more.py STUDY_SCRIPTS_DIR WHAT OUT.png  (RENDER_CLEO and LOGO as for figs_part2_common). FINAL ok only if every
assertion passed. DICTO · dictospheres.com. With Claude (Anthropic)."""
import sys, os, itertools
from fractions import Fraction as F
STUDY = os.path.abspath(sys.argv[1]); WHAT = sys.argv[2]; OUT = os.path.abspath(sys.argv[3]); sys.argv = sys.argv[:1]
_p = os.path.join(STUDY, 'fig_p7_figs.py'); _s = open(_p).read()
_s = _s[:_s.index('allok = True')].replace("WHAT, OUT = sys.argv[1], sys.argv[2]; sys.argv = sys.argv[:1]", "")
G = {'__name__': 'p7more', '__file__': _p}
exec(compile(_s, _p, 'exec'), G)           # the models and checks of fig_p7_figs.py (chdir to the study scripts)
GAL, ROWS, CORRECTED, row, hullH, polytope, faces, volume, dot, cross = (G[k] for k in
    ('GAL', 'ROWS', 'CORRECTED', 'row', 'hullH', 'polytope', 'faces', 'volume', 'dot', 'cross'))
cell, vi_solid, half, TOV, x_solid, H16, wedge, vol16, RDV, rd_swept = (G[k] for k in
    ('cell', 'vi_solid', 'half', 'TOV', 'x_solid', 'H16', 'wedge', 'vol16', 'RDV', 'rd_swept'))
hexmetric, trimetric, fmt_printed = G['hexmetric'], G['trimetric'], G['fmt_printed']
import numpy as np
import figs_part2_common as FC
from PIL import Image, ImageDraw
PAL, panel, sheet, font, view = FC.PAL, FC.panel, FC.sheet, FC.font, FC.view
GREEN = np.array([72, 142, 72]) / 255       # the cube, in its agreed colour (element colours)
q = F(1, 2)
CHECKS = []
def check(ok, what):
    CHECKS.append((bool(ok), what)); print(('ok   ' if ok else 'FAIL ') + what, flush=True); assert ok, what
def fs(x): x = F(x); return str(x.numerator).replace('-', '−') if x.denominator == 1 else ('−' if x < 0 else '') + f'{abs(x.numerator)}/{x.denominator}'

# ---------------- exact solids ----------------
def edges_of(Fs): return {frozenset(e) for f in Fs for e in itertools.combinations(f, 2) if sum(1 for g in Fs if set(e) <= g) == 2}
class Solid:
    def __init__(s, V, H):
        s.V = list(V); s.H = list(H); s.Fs = faces(s.V, s.H); s.E = edges_of(s.Fs)
    def vol(s): return volume(s.V, s.Fs)
    def row(s): return row(s.V, s.Fs)
    def shift(s, t):
        t = tuple(F(x) for x in t)
        return Solid([tuple(v[i] + t[i] for i in range(3)) for v in s.V], [(n, d + dot(n, t)) for n, d in s.H])
def from_pts(P):
    Hh = hullH(sorted(set(tuple(F(x) for x in p) for p in P))); return Solid(polytope(Hh), Hh)
def from_H(Hh): return Solid(polytope(Hh), Hh)
def mapped(S, m): return from_pts([m(v) for v in S.V])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def ndir(v):
    k = next(x for x in v if x != 0); return tuple(F(x) / k for x in v)
def disjoint(A, B):
    """interiors disjoint (exact separating-axis test: face normals of A and B, then cross products of edge directions)"""
    def sep(n):
        a = [dot(n, v) for v in A.V]; b = [dot(n, v) for v in B.V]; return max(a) <= min(b) or max(b) <= min(a)
    if any(sep(n) for n, _ in A.H) or any(sep(n) for n, _ in B.H): return True
    da = {ndir(sub(*tuple(e))) for e in A.E}; db = {ndir(sub(*tuple(e))) for e in B.E}
    return any(sep(n) for x in da for y in db for n in [cross(x, y)] if any(n))
def all_disjoint(Ss): return all(disjoint(a, b) for a, b in itertools.combinations(Ss, 2))
def shared_faces(A, B): return [f for f in A.Fs if f in B.Fs]
def is_parallelogram(f):
    f = list(f); return len(f) == 4 and any(tuple(a + b for a, b in zip(f[0], f[i])) == tuple(a + b for a, b in zip(*[f[j] for j in range(1, 4) if j != i])) for i in (1, 2, 3))
def det3(a, b, c): return a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])
def form(S): return S.row()[3]

# Table 1 of the paper (faces 8, 7, 6, 5, 4, 3; vertices 4, 3; edges), typed from paper.html, and the study's scan reading
TABLE1 = {'12-I': ((0, 0, 0, 0, 4, 8), (2, 8), 20), '12-II': ((0, 0, 4, 0, 8, 0), (2, 16), 28), '12-II-0': ((0, 0, 0, 0, 12, 0), (6, 8), 24),
          '12-III': ((0, 0, 4, 0, 8, 0), (2, 16), 28), '12-III-0': ((0, 0, 0, 0, 12, 0), (6, 8), 24), '12-IV': ((0, 0, 0, 0, 12, 0), (6, 8), 24),
          '12-V': ((0, 0, 4, 0, 8, 0), (2, 16), 28), '12-V-0': ((0, 0, 0, 0, 12, 0), (6, 8), 24), '12-VI': ((0, 0, 0, 0, 12, 0), (6, 8), 24),
          '12-VI-0': ((0, 0, 0, 0, 6, 6), (9, 2), 21), '12-VII': ((0, 0, 4, 0, 8, 0), (2, 16), 28), '12-VII-0': ((0, 0, 0, 0, 12, 0), (2, 12), 24),
          '12-VIII': ((1, 0, 4, 1, 5, 1), (0, 20), 30), '12-IX': ((0, 0, 3, 1, 3, 5), (5, 10), 25), '12-X': ((0, 0, 0, 0, 12, 0), (6, 8), 24),
          '12-X-0': ((0, 0, 0, 0, 6, 6), (9, 2), 21)}
check(all((tuple(ROWS[k][0]), tuple(ROWS[k][1]), ROWS[k][2]) == TABLE1[k] for k in TABLE1), "the study's scanned rows agree with Table 1 of the paper")
def solid_row_ok(sym, S):
    fc, dv, e, fm, dg = S.row(); pf, pv, pe = TABLE1[sym]; wv = CORRECTED.get(sym, pv)
    return len(S.Fs) == 12 and fc == pf and e == pe and dv == wv and fm == fmt_printed(pf, wv)

# ---------------- drawing helpers ----------------
def fl(V, mp=None): return np.array([mp(p) if mp else [float(x) for x in p] for p in V])
def proj(R, lim, c, size, pts):
    v = (np.asarray(pts, float) - c) @ R.T; return np.c_[(v[:, 0] / lim + 1) * size / 2, (1 - v[:, 1] / lim) * size / 2]
def lim_of(arrs, R, c, pad=1.08): return max(np.abs((A - c) @ R.T)[:, :2].max() for A in arrs) * pad
SZ = 700
def dot_label(dr, xy, text, col=(30, 30, 30), off=(8, -22), r=5, sz=22, bold=True):
    x, y = xy; dr.ellipse((x - r, y - r, x + r, y + r), fill=col); dr.text((x + off[0], y + off[1]), text, fill=col, font=font(sz, bold))

# ====================================================================================================
if WHAT == 'table':
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    data = []
    for sym, desc, build, mp in GAL:
        S = from_pts(build()[0]); ok = solid_row_ok(sym, S)
        check(ok, f'{sym}: twelve faces, faces by sides {S.row()[0]}, edges {S.row()[2]}, vertices 4, 3 {S.row()[1]}, formula {form(S)}')
        data.append((sym, desc, S.row()[0], S.row()[1], S.row()[2], form(S)))
    SIDES = (8, 6, 5, 4, 3)          # no solid of the table has a heptagon (column 7 is 0 in every row)
    check(all(d[2][1] == 0 for d in data), 'no heptagons in any of the sixteen solids')
    COLS = {8: '#3f4450', 6: '#6fa8a0', 5: '#c08a5a', 4: '#d9d2c1', 3: '#8a8f99'}   # neutral label colours (labels only)
    NAME = {8: 'octagons', 6: 'hexagons', 5: 'pentagons', 4: 'quadrilaterals', 3: 'triangles'}
    fig, ax = plt.subplots(figsize=(9.6, 6.4)); n = len(data)
    for i, (sym, desc, fc, dv, e, fm) in enumerate(data):
        y = n - 1 - i; x = 0
        for s, cnt in zip((8, 7, 6, 5, 4, 3), fc):
            if not cnt: continue
            ax.barh(y, cnt, left=x, color=COLS[s], edgecolor='#222222', linewidth=0.6, height=0.72)
            ax.text(x + cnt / 2, y, str(cnt), ha='center', va='center', fontsize=8.5, color='white' if s in (8, 3, 6, 5) else '#222222')
            x += cnt
        assert x == 12
        pv = TABLE1[sym][1]; extra = f'  (printed {pv[0]}, {pv[1]})' if sym in CORRECTED else ''
        ax.text(12.35, y, f'{e} edges · vertices {dv[0]}, {dv[1]}{extra} · {fm}', va='center', fontsize=8, color='#222222')
    ax.set_yticks(range(n)); ax.set_yticklabels([f'{d[0]}  {d[1]}' for d in data][::-1], fontsize=8.5)
    ax.set_xlim(0, 27); ax.set_xticks(range(0, 13, 2)); ax.set_xlabel('number of faces (12 in every solid)', fontsize=9, x=6 / 27)
    for s in ('top', 'right'): ax.spines[s].set_visible(False)
    ax.spines['bottom'].set_bounds(0, 12)
    from matplotlib.patches import Patch
    ax.legend(handles=[Patch(facecolor=COLS[s], edgecolor='#222222', label=NAME[s]) for s in SIDES], loc='upper center',
              bbox_to_anchor=(0.45, 1.075), ncol=5, fontsize=8.5, frameon=False)
    ax.set_title("Faces by number of sides: Goldberg's sixteen dodecahedra, rebuilt exactly", fontsize=11, fontweight='bold', pad=26)
    fig.text(0.01, 0.01, 'Colours label the number of sides only. 12-I and 12-VII-0: the vertex counts of the solid, printed ones in brackets (Section 5).',
             fontsize=7.5, color='#555555', style='italic')
    fig.tight_layout(rect=(0, 0.03, 1, 1))
    lg = Image.open(FC.LOGO).convert('RGBA'); lg.thumbnail((52, 52))
    fig.text(0.955, 0.012, 'DICTO · dictospheres.com', ha='right', va='bottom', fontsize=7.5, color='#786e5f')
    fig.figimage(np.asarray(lg), xo=int(9.6 * 200) - 62, yo=6, origin='upper', zorder=10)
    fig.savefig(OUT, dpi=200, facecolor='white'); print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'honey':
    MEM = [('12-II', ((2, 0), (0, 1), 1, q, q), 'rectangle (2, 0), (0, 1); H = 1; rises 1/2, 1/2'),
           ('12-II-0', ((2, 0), (0, 1), 0, q, q), 'rectangle (2, 0), (0, 1); H = 0; rises 1/2, 1/2'),
           ('12-III', ((1, 1), (1, -1), 1, q, F(1, 3), (F(1, 3), F(1, 5)), (F(-1, 4), F(1, 6))), 'rhomb (1, 1), (1, −1); H = 1; rises 1/2, 1/3'),
           ('12-III-0', ((1, 1), (1, -1), 0, q, q, (F(1, 3), F(1, 5)), (F(1, 3), F(1, 5))), 'rhomb (1, 1), (1, −1); H = 0; rises 1/2, 1/2'),
           ('12-VII', ((2, 0), (1, 1), 1, q, q), 'parallelogram (2, 0), (1, 1); H = 1; rises 1/2, 1/2'),
           ('12-VII-0', ((2, 0), (1, 1), 0, q, q), 'parallelogram (2, 0), (1, 1); H = 0; rises 1/2, 1/2')]
    # the same members as the gallery (fig_p7_figs.GAL) and Section 4.1
    galargs = {'12-II': ((2, 0), (0, 1), 1, q, q), '12-II-0': ((2, 0), (0, 1), 0, q, q), '12-VII': ((2, 0), (1, 1), 1, q, q), '12-VII-0': ((2, 0), (1, 1), 0, q, q)}
    for sym, args in galargs.items(): assert dict((m[0], m[1]) for m in MEM)[sym] == args
    items = []; GAP = F(1, 2)
    for sym, args, lab in MEM:
        u, v, H, rt, rb = args[:5]; H = F(H); A = abs(F(u[0] * v[1] - u[1] * v[0]))
        S = from_pts(cell(*args)); check(solid_row_ok(sym, S), f'{sym} ({lab}): row {form(S)}, {S.row()[2]} edges')
        top = from_H(S.H + [((0, 0, -1), -H)]); bot = from_H(S.H + [((0, 0, 1), -H)])
        parts = [top, bot]; pr = None
        if H > 0: pr = from_H(S.H + [((0, 0, 1), H), ((0, 0, -1), H)]); parts.append(pr)
        check(top.vol() == 4 * A * rt and bot.vol() == 4 * A * rb and (pr is None or pr.vol() == 4 * A * 2 * H) and sum(p.vol() for p in parts) == S.vol(),
              f'{sym}: caps of volume 4|u x v| r = {4 * A * rt}, {4 * A * rb}; prism {4 * A * 2 * H}; parts add up to the cell, {S.vol()}')
        def sloping(C):
            out = []
            for f in C.Fs:
                a, b, c_ = list(f)[:3]; n = cross(sub(b, a), sub(c_, a))
                if n[2] != 0 and (n[0], n[1]) != (0, 0): out.append(f)
            return out
        check(all(len(sloping(C)) == 4 and all(len(f) == 4 for f in sloping(C)) for C in (top, bot)), f'{sym}: each cap has four sloping quadrilateral faces')
        items.append((sym, lab, S, top, bot, pr))
    R = view((0.78, -0.4, 0.5)); cells = []
    arrs = []
    for sym, lab, S, top, bot, pr in items:
        c = fl(S.V).mean(0); arrs.append([fl(top.V) + [0, 0, float(GAP)] - c, fl(bot.V) - [0, 0, float(GAP)] - c] + ([fl(pr.V) - c] if pr else []))
    lim = max(np.abs(np.vstack(a) @ R.T)[:, :2].max() for a in arrs) * 1.08     # one scale for all six cells
    for (sym, lab, S, top, bot, pr), a in zip(items, arrs):
        its = [(a[0], PAL[0]), (a[1], PAL[0])] + ([(a[2], PAL[1])] if pr else [])
        im = FC.render(its, R, lim, np.zeros(3), size=SZ)
        cells.append((im, sym, lab + f'\n{S.row()[2]} edges, vertices {S.row()[1][0]}, {S.row()[1][1]} · {form(S)}'))
    sheet(cells, 3, "The honeycomb cells of Section 4.1: prism and two caps, pulled apart", cell=440, lab=64, out=OUT,
          note='Tan: the caps of four quadrilaterals meeting over the crossing point; slate: the prism from z = −H to H (none when H = 0). One scale.')
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'layer':
    u, v, H, r = (2, 0), (0, 1), F(1), q
    C0 = from_pts(cell(u, v, H, r, r)); check(solid_row_ok('12-II', C0), '12-II cell (2, 0), (0, 1), H = 1, rises 1/2: row ' + form(C0))
    b1, b2, b3 = (4, 0, 0), (0, 2, 0), (2, 1, 2 * H + 2 * r)
    D = abs(det3(b1, b2, b3)); check(D == C0.vol() == 24, f'lattice 2u, 2v, (u + v, 2H + 2r) = (2, 1, 3): determinant {D} = volume of the cell {C0.vol()}')
    low = [C0.shift((4 * i, 2 * j, 0)) for i in (-1, 0, 1) for j in (-1, 0, 1)]
    up = [C0.shift((2 + 4 * i, 1 + 2 * j, 2 * H + 2 * r)) for i in (-1, 0) for j in (-1, 0)]
    check(all_disjoint(low + up), f'the {len(low)} + {len(up)} cells have disjoint interiors (exact separating planes)')
    U0 = C0.shift((2, 1, 2 * H + 2 * r)); sh = [sum(1 for f in U0.Fs if f in L.Fs) for L in low]
    check(sorted(sh) == [0] * 5 + [1] * 4, 'the upper cell over (2, 1) lies on four lower cells, one cap face on one cap face each')
    R = view((0.55, -0.8, 0.42)); allA = [fl(S.V) for S in low + up]; c = np.vstack(allA).mean(0)
    LIFT = 2.2
    A1 = [(fl(S.V), PAL[1]) for S in low] + [(fl(S.V), PAL[0]) for S in up]
    A2 = [(fl(S.V), PAL[1]) for S in low] + [(fl(S.V) + [0, 0, LIFT], PAL[0]) for S in up]
    lim = lim_of([a for a, _ in A2], R, c + [0, 0, LIFT / 2], 1.04)
    cells = [(FC.render(A1, R, lim, c + [0, 0, LIFT / 2], size=SZ), 'two layers of 12-II', 'nine cells below (slate), four above (tan)'),
             (FC.render(A2, R, lim, c + [0, 0, LIFT / 2], size=SZ), 'the upper layer lifted', 'each cap rests on four caps below, face on face')]
    sheet(cells, 2, "12-II in layers: the caps lock layer to layer", cell=560, lab=62, out=OUT,
          note='Rectangle (2, 0), (0, 1), H = 1, rises 1/2; translations (4, 0, 0), (0, 2, 0), (2, 1, 3).')
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'zono':
    p, qq, rr = q, F(1), F(3, 2); w = (p, qq, rr)
    def Z(p, q_, r):
        return from_pts([(s0 + t * p, s1 + t * q_, s2 + t * r) for s0 in (1, -1) for s1 in (1, -1) for s2 in (1, -1) for t in (1, -1)])
    RD = from_pts(RDV); RDL = from_pts(rd_swept(F(3, 10))); Z1 = Z(*w)
    cube = from_pts([(a, b, c_) for a in (1, -1) for b in (1, -1) for c_ in (1, -1)])
    for name, S in (('rhombic dodecahedron', RD), ('the same, zone (1, 1, 1) lengthened by 3/10', RDL), ('cube swept along w = (1/2, 1, 3/2)', Z1)):
        fc, dv, e, fm, dg = S.row()
        check(len(S.Fs) == 12 and all(is_parallelogram(f) for f in S.Fs) and e == 24 and dv == (6, 8), f'{name}: twelve parallelograms, 24 edges, vertices 6, 8 ({fm})')
    zl = {(ndir(sub(*tuple(e))), abs(sub(*tuple(e))[0])) for e in RDL.E}
    z0 = {(ndir(sub(*tuple(e))), abs(sub(*tuple(e))[0])) for e in RD.E}
    check(z0 == {((1, 1, 1), 1), ((1, -1, -1), 1), ((1, 1, -1), 1), ((1, -1, 1), 1)} and
          zl == {((1, 1, 1), F(13, 10)), ((1, -1, -1), 1), ((1, 1, -1), 1), ((1, -1, 1), 1)},
          'four zones, edges (+-1, +-1, +-1) of length sqrt3; lengthened: the zone (1, 1, 1) of length 13/10 x sqrt3, the others sqrt3')
    check(all(all(dot(n, x) <= d_ for n, d_ in Z1.H) for x in cube.V), 'the cube [-1, 1]^3 lies in its sweep')
    check(Z1.vol() == 8 * (1 + p + qq + rr) == 32, f'volume of the swept cube 8(1 + p + q + r) = {Z1.vol()}')
    B = [tuple(2 * ((i == j) + w[j]) for j in range(3)) for i in range(3)]
    check(abs(det3(*B)) == Z1.vol(), f'lattice 2(e_i + w) = {[tuple(map(str, b)) for b in B]}: determinant {abs(det3(*B))} = volume')
    pts = [tuple(sum(k[i] * B[i][j] for i in range(3)) for j in range(3)) for k in itertools.product((0, 1), repeat=3)]
    blk = [Z1.shift(t) for t in pts]; check(all_disjoint(blk), 'eight lattice translates of the swept cube: disjoint interiors')
    # drawing: RD and its lengthening with the (1, 1, 1) zone upright
    Qm = np.array([np.array([1, -1, 0]) / 2 ** 0.5, np.array([1, 1, -2]) / 6 ** 0.5, np.array([1, 1, 1]) / 3 ** 0.5])
    Rr = view((0.6, -0.45, 0.65)); a1 = fl(RD.V) @ Qm.T; a2 = fl(RDL.V) @ Qm.T
    limr = lim_of([a1 - a1.mean(0), a2 - a2.mean(0)], Rr, 0, 1.08)
    Rz = view((0.8, -0.45, 0.45)); zc = fl(Z1.V).mean(0); limz = lim_of([fl(Z1.V)], Rz, zc, 1.06)
    Rb = view((0.75, -0.5, 0.42)); blkA = [fl(S.V) for S in blk]; cb = np.vstack(blkA).mean(0)
    Ex = FC.explode(blkA, 0.35, cb); limb = lim_of(Ex, Rb, cb, 1.04)
    cells = [(FC.render([(a1, PAL[0])], Rr, limr, a1.mean(0), size=SZ), 'the rhombic dodecahedron', 'four zones, edges of length √3; (1, 1, 1) upright'),
             (FC.render([(a2, PAL[0])], Rr, limr, a2.mean(0), size=SZ), '12-IV: one zone lengthened', 'zone (1, 1, 1) lengthened by 3/10; same scale'),
             (FC.render([(fl(cube.V), GREEN)], Rz, limz, zc, glass=fl(Z1.V), size=SZ), 'the cube [−1, 1]³ and its sweep', 'swept from −w to w, w = (1/2, 1, 3/2)'),
             (FC.render([(fl(Z1.V), PAL[0])], Rz, limz, zc, size=SZ), '12-IV: the swept cube', f'twelve parallelograms · volume {Z1.vol()}'),
             (FC.render([(A, PAL[i % len(PAL)]) for i, A in enumerate(blkA)], Rb, limb, cb, size=SZ), 'eight lattice translates', 'lattice 2(eᵢ + w): (3, 2, 3), (1, 4, 3), (1, 2, 5)'),
             (FC.render([(A, PAL[i % len(PAL)]) for i, A in enumerate(Ex)], Rb, limb, cb, size=SZ), 'pulled apart', 'disjoint interiors; determinant 32 = volume')]
    assert [tuple(int(x) for x in b) for b in B] == [(3, 2, 3), (1, 4, 3), (1, 2, 5)]
    sheet(cells, 3, "12-IV, the four-zone dodecahedron: lengthened zone, swept cube, lattice tiling", cell=440, lab=62, out=OUT,
          note='Top: the drawn form. Bottom: the normal form of Theorem 1(c) and a block of its tiling by translations.')
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'bee':
    hm = hexmetric(3)
    S6 = from_pts(vi_solid(F(2), F(1))); S60 = from_pts(vi_solid(F(1), F(1))); SRD = from_pts(vi_solid(F(2), F(1), True))
    check(solid_row_ok('12-VI', S6), '12-VI at (L, d) = (2, 1): ' + form(S6) + f', {S6.row()[2]} edges')
    check(solid_row_ok('12-VI-0', S60), '12-VI-0 at L = d = 1: ' + form(S60) + f', {S60.row()[2]} edges')
    check(len(SRD.Fs) == 12 and all(is_parallelogram(f) for f in SRD.Fs) and SRD.row()[2] == 24 and SRD.row()[1] == (6, 8),
          'control (bottom half-turned): twelve parallelograms, 24 edges, 6, 8 (the rhombic dodecahedron, affinely)')
    M60 = lambda x: (x[0] - x[1], x[0])                       # c_k -> c_k+1 (a turn by 60 deg in the drawn metric)
    Cc = [(1, 0), (1, 1), (0, 1), (-1, 0), (-1, -1), (0, -1)]
    assert [M60(c) for c in Cc] == Cc[1:] + Cc[:1]
    def patch(L, d):
        S = from_pts(vi_solid(F(L), F(d)))
        low = [S.shift(t) for t in ((0, 0, 0), (2, 1, 0), (1, 2, 0))]
        upp = mapped(S, lambda x: (*(a + b for a, b in zip(M60(x), (1, 1))), x[2] + 2 * F(L)))
        check(S.vol() == 3 * 2 * F(L), f'(L, d) = ({fs(L)}, {fs(d)}): volume {S.vol()} = hexagon area 3 x 2L (one cell per lattice hexagon per layer of height 2L)')
        check(all_disjoint(low + [upp]), f'(L, d) = ({fs(L)}, {fs(d)}): three cells and the turned cell above: disjoint interiors')
        sh = [shared_faces(upp, Lc) for Lc in low]
        check(all(len(s) == 1 and len(s[0]) == 4 for s in sh), f'(L, d) = ({fs(L)}, {fs(d)}): the upper bottom cap lies on the three top caps below, rhomb on rhomb')
        return low, upp
    lo6, up6 = patch(2, 1); lo0, up0 = patch(1, 1)
    R = view((0.62, -0.5, 0.72)); cells = []
    singles = [(S6, '12-VI, (L, d) = (2, 1)', 'bottom cap the mirror image of the top'), (S60, '12-VI-0, L = d = 1', 'lateral edges shortened to nothing'),
               (SRD, 'control: bottom half-turned', 'the rhombic dodecahedron (12-IV)')]
    lim1 = lim_of([fl(S.V, hm) for S, _, _ in singles], R, 0, 1.08)
    for S, t1, t2 in singles:
        cells.append((FC.render([(fl(S.V, hm), PAL[0])], R, lim1, fl(S.V, hm).mean(0), size=SZ), t1, t2 + f'\n{S.row()[2]} edges · {form(S)}'))
    def pimg(low, upp, lift):
        A = [(fl(S.V, hm), PAL[1]) for S in low] + [(fl(upp.V, hm) + [0, 0, lift], PAL[0])]
        c = np.vstack([a for a, _ in A]).mean(0); return A, c
    A1, c1 = pimg(lo6, up6, 0); A2, c2 = pimg(lo6, up6, 2.5); A3, c3 = pimg(lo0, up0, 0)
    Rp = view((0.62, -0.5, 0.6)); lp = max(lim_of([a for a, _ in A2], Rp, c2, 1.04), lim_of([a for a, _ in A1], Rp, c1, 1.04))
    cells += [(FC.render(A1, Rp, lp, c1, size=SZ), '12-VI: two layers', 'three cells (slate), one cell above (tan)'),
              (FC.render(A2, Rp, lp, c2, size=SZ), 'the upper cell lifted', 'turned by 60°, raised by 2L; rhomb on rhomb'),
              (FC.render(A3, Rp, lp, c3, size=SZ), '12-VI-0: two layers', 'the same arrangement, L = d = 1')]
    sheet(cells, 3, "12-VI and 12-VI-0, the double bee-cell and the reduced one", cell=440, lab=64, out=OUT,
          note='Hexagonal prism with three-rhomb caps, drawn on the regular hexagon of radius 3; one scale per row.')
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'viii':
    TO = from_pts(TOV); check(TO.vol() == 32 and form(TO) == '8060-(24)', 'truncated octahedron (0, +-1, +-2): volume 32, 8060-(24)')
    WANT = {F(0): (10, 24), F(1, 8): (12, 30), F(1, 4): (12, 30), F(3, 8): (12, 30), F(1, 2): (11, 26)}
    cells = []; R = view((0.12, -0.32, 0.94)); c = fl(TO.V).mean(0); lim = lim_of([fl(TO.V)], R, c, 1.06)
    for t, (nf, ne) in WANT.items():
        Hf = from_pts(half((-t, 1, 0))); fc, dv, e, fm, dg = Hf.row()
        good = len(Hf.Fs) == nf and e == ne and Hf.vol() == 16 and all(-t * x[0] + x[1] >= 0 for x in Hf.V)
        if nf == 12: good &= solid_row_ok('12-VIII', Hf)
        check(good, f't = {t}: half on -t x + y >= 0 has {len(Hf.Fs)} faces, {e} edges, volume {Hf.vol()} ({fm})')
        lab = f'{len(Hf.Fs)} faces, {e} edges' + (' · Goldberg’s row' if nf == 12 else '')
        sub2 = {F(0): 'plane through two square faces', F(1, 2): 'plane through the corners (2, 1, ±1)', F(1, 4): 'the drawn member'}.get(t, '')
        im = FC.render([(fl(Hf.V), PAL[0])], R, lim, c, glass=c + 0.997 * (fl(TO.V) - c), size=SZ)
        cells.append((im, f't = {fs(t)}', lab + ('\n' + sub2 if sub2 else '\n' + fm)))
    sheet(cells, 3, "12-VIII: halves of the truncated octahedron by −t x + y = 0 through the 4-fold axis z", cell=440, lab=64, out=OUT,
          note="Twelve faces with Goldberg's row for every 0 < t < 1/2; ten at t = 0, eleven at t = 1/2. Glass: the whole truncated octahedron.")
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'ix':
    S16 = from_H(H16); check(S16.vol() == vol16 == 64 and len(S16.Fs) == 16, '16-I: sixteen faces, volume 64')
    WANT = [(F(-2), 12, 25), (F(-2, 3), 10, 19), (F(0), 10, 18), (F(1, 6), 12, 25), (F(1, 3), 9, 19), (F(2, 3), 12, 25)]
    cells = []; R = view((0.3, 0.8, 0.35)); c = fl(S16.V).mean(0); lim = lim_of([fl(S16.V)], R, c, 1.06)
    for t, nf, ne in WANT:
        W = from_H(H16 + wedge(t)); fc, dv, e, fm, dg = W.row()
        good = len(W.Fs) == nf and e == ne and 3 * W.vol() == vol16
        if nf == 12: good &= solid_row_ok('12-IX', W)
        check(good, f't = {t}: part with {len(W.Fs)} faces, {e} edges, a third by volume ({fm})')
        lab = f'{len(W.Fs)} faces, {e} edges' + (' · Goldberg’s row' if nf == 12 else (' · Part V’s 9-VIII' if nf == 9 else ''))
        im = FC.render([(fl(W.V), PAL[0])], R, lim, c, glass=c + 0.997 * (fl(S16.V) - c), size=SZ)
        cells.append((im, f't = {fs(t)}', lab + '\n' + fm))
    sheet(cells, 3, "12-IX: thirds of 16-I between half-planes at 120° about the 3-fold axis (1, 1, 1)", cell=440, lab=64, out=OUT,
          note="Half-planes through (1, −1, 0) + t (1, 1, −2) and its turns. Goldberg's row for t < −1, 0 < t < 1/3 and 1/3 < t < 1.")
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'union':
    PU = G['run'](os.path.join(G['P5'], 'pinunions9.py'), 'allok = True')
    Mof = FC.Mof; cells_top = []; cells_bot = []
    R = view((0.72, 0.48, 0.5)); data = []
    for f in (F(1, 5), F(1, 4), F(1, 3), F(2, 5)):
        pcs, gram = PU['tri_cluster'](f, F(0), True); four = [from_pts(pcs[j]) for j in (0, 6, 54, 60)]
        U = from_pts([x for s in four for x in s.V])
        check(all(len(s.Fs) == 7 and s.row()[2] == 12 for s in four) and all_disjoint(four) and sum(s.vol() for s in four) == U.vol(),
              f'f = {f}: four 7-XXIX (seven faces, 12 edges), disjoint interiors, volumes add up to the hull: the union is convex')
        check(len(U.Fs) == 12 and U.row()[2] == 21 and form(U) == '66-92' and solid_row_ok('12-X-0', U), f'f = {f}: the union has twelve faces, 21 edges, 66-92 (the row of 12-X-0)')
        zt = max(x[2] for x in U.V); Pt = [x for x in U.V if x[2] == zt]; check(len(Pt) == 1, f'f = {f}: one top corner P')
        P = Pt[0]; Es = sorted(set(y for e in U.E if P in e for y in e if y != P)); check(len(Es) == 3, f'f = {f}: P joined to three corners E')
        (x1, y1), (x2, y2), (x3, y3), (px, py) = [(e[0], e[1]) for e in Es] + [(P[0], P[1])]
        den = (y2 - y3) * (x1 - x3) + (x3 - x2) * (y1 - y3)
        l1 = ((y2 - y3) * (px - x3) + (x3 - x2) * (py - y3)) / den; l2 = ((y3 - y1) * (px - x3) + (x1 - x3) * (py - y3)) / den; bw = [l1, l2, 1 - l1 - l2]
        check(sorted(bw) == sorted([f, 1 - 2 * f, f]), f'f = {f}: P has barycentric coordinates {sorted(map(str, bw))} = (f, 1 - 2f, f) up to order')
        gm = [[gram[i][j] for j in range(2)] for i in range(2)]; ip = lambda a, b: sum(a[i] * gm[i][j] * b[j] for i in range(2) for j in range(2))
        check(ip(sub(Es[0][:2], Es[1][:2]), sub(Es[0][:2], Es[1][:2])) == ip(sub(Es[1][:2], Es[2][:2]), sub(Es[1][:2], Es[2][:2])) == ip(sub(Es[2][:2], Es[0][:2]), sub(Es[2][:2], Es[0][:2])),
              f'f = {f}: E1 E2 E3 equilateral in the true metric')
        Os = []
        for a, b in ((0, 1), (1, 2), (2, 0)):
            dd = sub(Es[b][:2], Es[a][:2]); pp = sub(P[:2], Es[a][:2]); tt = ip(pp, dd) / ip(dd, dd); foot = tuple(Es[a][k] + tt * dd[k] for k in range(2))
            O = tuple(2 * foot[k] - P[k] for k in range(2)); Os.append(O)
        check(all(any(x[:2] == O for x in U.V) for O in Os), f'f = {f}: the other three corners of the plan are the reflections of P in the sides')
        # order: E2 = the corner of weight 1 - 2f (at f = 1/3 all weights are equal: E2 = the corner in the place of E2 at f = 1/4)
        M = Mof(gram); Uf = fl(U.V) @ M.T; cU = Uf.mean(0)
        dirs = [(np.array([float(e[0]), float(e[1]), 0.0]) @ M.T)[:2] - cU[:2] for e in Es]; dirs = [x / np.linalg.norm(x) for x in dirs]
        if f != F(1, 3): i2 = [k for k in range(3) if bw[k] == 1 - 2 * f][0]; REF = dirs[i2]
        else: i2 = int(np.argmax([x @ REF for x in dirs]))
        order = [(i2 + 2) % 3, i2, (i2 + 1) % 3]
        data.append((f, four, U, M, P, Es, Os, order, bw))
    lim3 = max(lim_of([fl(U.V) @ M.T], R, (fl(U.V) @ M.T).mean(0), 1.08) for f, four, U, M, P, Es, Os, order, bw in data)
    allxy = np.vstack([(fl(U.V) @ M.T)[:, :2] - (fl(U.V) @ M.T)[:, :2].mean(0) for f, four, U, M, P, Es, Os, order, bw in data]); lim2 = np.abs(allxy).max() * 1.18
    for f, four, U, M, P, Es, Os, order, bw in data:
        Uf = fl(U.V) @ M.T; cU = Uf.mean(0)
        im = FC.render([(fl(s.V) @ M.T, PAL[i]) for i, s in enumerate(four)], R, lim3, cU, size=SZ)
        Pn = '(' + ', '.join(fs(bw[k]) for k in order) + ')'
        cells_top.append((im, f'f = {fs(f)}', 'four 7-XXIX, two of each hand\n' + ('twelve faces, 21 edges, 66-92')))
        # plan: the union seen along its axis, in the true metric
        cv = Image.new('RGB', (SZ, SZ), 'white'); dr = ImageDraw.Draw(cv)
        to2 = lambda x: (lambda y: ((y[0] - cU[0]) / lim2 * SZ / 2 + SZ / 2, SZ / 2 - (y[1] - cU[1]) / lim2 * SZ / 2))(np.array([float(x[0]), float(x[1]), 0.0]) @ M.T)
        hexa = [Es[0][:2], Os[0], Es[1][:2], Os[1], Es[2][:2], Os[2]]
        dr.polygon([to2(x) for x in hexa], fill=(236, 226, 204), outline=(40, 40, 40))
        for x in hexa: dr.line([to2(hexa[hexa.index(x) - 1]), to2(x)], fill=(40, 40, 40), width=3)
        tri = [to2(e[:2]) for e in Es]
        for k in range(3):
            a, b = tri[k], tri[(k + 1) % 3]; n_ = 14
            for s in range(n_):
                if s % 2 == 0: dr.line([(a[0] + (b[0] - a[0]) * s / n_, a[1] + (b[1] - a[1]) * s / n_), (a[0] + (b[0] - a[0]) * (s + 1) / n_, a[1] + (b[1] - a[1]) * (s + 1) / n_)], fill=(120, 120, 120), width=2)
        for e in Es: dr.line([to2(P[:2]), to2(e[:2])], fill=(40, 40, 40), width=3)
        pc = to2(P[:2]); cen = np.mean([to2(e[:2]) for e in Es], 0)
        for k, nm in zip(order, ('E1', 'E2', 'E3')):
            xy = to2(Es[k][:2]); dv_ = np.array(xy) - cen; dv_ = dv_ / np.linalg.norm(dv_) * 34
            dot_label(dr, xy, nm, off=(dv_[0] - 14, dv_[1] - 13), sz=24)
        dot_label(dr, pc, 'P', col=(150, 40, 35), off=(10, -30), r=7, sz=26)
        l2 = {F(1, 4): 'the point measured on Goldberg\u2019s Fig. 11', F(1, 3): 'the reduced double bee-cell 12-VI-0'}.get(f, 'kites P, E\u1d62, O\u1d62\u2c7c, E\u2c7c')
        cells_bot.append((cv, f'plan: P = {Pn}', ('at the centre' if f == F(1, 3) else 'on the median from E2') + '\n' + l2))
    sheet(cells_top + cells_bot, 4, "12-X-0 as the union of four 7-XXIX: the pinwheel parameter f moves P along a median", cell=400, lab=64, out=OUT,
          note='Top: the four pieces in colour (two of each hand). Bottom: the plan along the axis; dashed: the equilateral triangle E1 E2 E3.')
    print('wrote', OUT)

# ====================================================================================================
elif WHAT == 'type3':
    E = [(F(0), F(0)), (F(1), F(0)), (F(0), F(1))]; Pb = (F(1, 4), q, F(1, 4)); L, d = F(2), F(1); tm = trimetric(5)
    X = from_pts(x_solid(Pb, L, d)); check(solid_row_ok('12-X', X), '12-X at P = (1/4, 1/2, 1/4), L = 2, d = 1: ' + form(X) + f', {X.row()[2]} edges')
    def bary(w): return tuple(sum(wi * e[k] for wi, e in zip(w, E)) for k in range(2))
    def bc(p): return (1 - p[0] - p[1], p[0], p[1])
    def refl(i, j, p):
        w_ = list(bc(p)); k = 3 - i - j; v_ = [0, 0, 0]; v_[i] = w_[i] + w_[k]; v_[j] = w_[j] + w_[k]; v_[k] = -w_[k]; return bary(tuple(v_))
    rotE = [lambda p: refl(2, 0, refl(0, 1, p)), lambda p: refl(1, 2, refl(0, 1, p)), lambda p: refl(2, 0, refl(1, 2, p))]
    for k in range(3):
        check(rotE[k](E[k]) == E[k] and all(rotE[k](rotE[k](rotE[k](x))) == x and rotE[k](x) != x for x in (bary(Pb), (F(1, 7), F(2, 9)))), f'turn about E{k + 1}: fixes E{k + 1}, order 3')
    P2 = bary(Pb); O = [refl(0, 1, P2), refl(1, 2, P2), refl(2, 0, P2)]
    H0 = (E[0], O[0], E[1], O[1], E[2], O[2])
    # the layer: images of the hexagon under words in the three turns, within a radius
    tri = lambda x: np.array([float(x[0]) + float(x[1]) / 2, 3 ** 0.5 / 2 * float(x[1])])
    cen0 = tri((sum(x[0] for x in H0) / 6, sum(x[1] for x in H0) / 6))
    seen = {frozenset(H0): (H0, 0)}; front = [(H0, 0)]
    for depth in range(6):
        nxt = []
        for hx, cls in front:
            for k in range(3):
                for m, dc in ((rotE[k], 1), (lambda p, k=k: rotE[k](rotE[k](p)), 2)):
                    im_ = tuple(m(x) for x in hx); key = frozenset(im_)
                    cc = tri((sum(x[0] for x in im_) / 6, sum(x[1] for x in im_) / 6))
                    if key in seen or np.linalg.norm(cc - cen0) > 2.3: continue
                    seen[key] = (im_, (cls + dc) % 3); nxt.append((im_, (cls + dc) % 3))
        front = nxt
    hexes = list(seen.values())
    def area2(poly): return abs(sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1] for i in range(len(poly)))) / 2
    check(area2(H0) == 2 * area2(E), f'the type-3 hexagon has twice the area of the triangle E1 E2 E3 ({area2(H0)} and {area2(E)})')
    def dis2(A, B):
        for poly in (A, B):
            for i in range(len(poly)):
                a, b = poly[i], poly[(i + 1) % len(poly)]; n = (b[1] - a[1], a[0] - b[0])
                pa = [n[0] * x[0] + n[1] * x[1] for x in A]; pb = [n[0] * x[0] + n[1] * x[1] for x in B]
                if max(pa) <= min(pb) or max(pb) <= min(pa): return True
        return False
    check(all(dis2(a[0], b[0]) for a, b in itertools.combinations(hexes, 2)), f'{len(hexes)} hexagons of the layer generated by the turns: disjoint interiors')
    # 3D: three cells about E1 (same heights), and the next layer by the half-turn about E1 E2 at height L
    X1 = mapped(X, lambda x: (*rotE[0](x[:2]), x[2])); X2 = mapped(X1, lambda x: (*rotE[0](x[:2]), x[2]))
    check(all_disjoint([X, X1, X2]) and all(len(shared_faces(a, b)) == 1 for a, b in ((X, X1), (X1, X2), (X2, X))), 'three cells about E1: disjoint, each pair sharing one lateral face')
    Y = mapped(X, lambda x: (*refl(0, 1, x[:2]), 2 * L - x[2]))
    kite = frozenset({(*P2, L + d), (*E[0], L), (*O[0], L - d), (*E[1], L)})
    check(disjoint(X, Y) and shared_faces(X, Y) == [kite], 'the half-turn about E1 E2 at height L: the image lies across the kite (P, E1, O12, E2), sharing it')
    # plan drawing
    cv = Image.new('RGB', (SZ, SZ), 'white'); dr = ImageDraw.Draw(cv)
    allp = np.vstack([np.array([tri(x) for x in h]) for h, _ in hexes]); cc_ = cen0; s2 = np.abs(allp - cc_).max() * 1.03
    to2 = lambda x: ((tri(x)[0] - cc_[0]) / s2 * SZ / 2 + SZ / 2, SZ / 2 - (tri(x)[1] - cc_[1]) / s2 * SZ / 2)
    TONES = [(196, 200, 210), (214, 214, 214), (176, 186, 198)]
    for h, cls in hexes:
        dr.polygon([to2(x) for x in h], fill=(201, 180, 138) if frozenset(h) == frozenset(H0) else TONES[cls], outline=(40, 40, 40))
        for i in range(6): dr.line([to2(h[i]), to2(h[(i + 1) % 6])], fill=(40, 40, 40), width=2)
    for k in range(3): dr.line([to2(E[k]), to2(E[(k + 1) % 3])], fill=(110, 110, 110), width=1)
    for k in range(3): dr.line([to2(P2), to2(E[k])], fill=(60, 60, 60), width=1)
    for k, nm in enumerate(('E1', 'E2', 'E3')): dot_label(dr, to2(E[k]), nm, off=(-30 if k == 0 else 6, 4 if k != 2 else -30), sz=20)
    dot_label(dr, to2(P2), 'P', col=(150, 40, 35), off=(6, -26), r=6, sz=22)
    R = view((0.55, -0.75, 0.55)); A1 = [(fl(X.V, tm), PAL[0]), (fl(X1.V, tm), PAL[1]), (fl(X2.V, tm), PAL[2])]
    c1 = np.vstack([a for a, _ in A1]).mean(0); l1 = lim_of([a for a, _ in A1], R, c1, 1.06)
    gap = 1.0; A2 = [(fl(X.V, tm), PAL[0]), (fl(Y.V, tm) + [0, 0, gap], PAL[1])]
    c2 = np.vstack([a for a, _ in A2]).mean(0); R2 = view((0.6, -0.7, 0.3)); l2 = lim_of([a for a, _ in A2], R2, c2, 1.06)
    cells = [(cv, 'one layer: type-3 hexagons', 'turns by 120° about E1, E2, E3; P = (1/4, 1/2, 1/4)'),
             (FC.render(A1, R, l1, c1, size=SZ), 'three cells about E1', 'same heights: lateral faces match'),
             (FC.render(A2, R2, l2, c2, size=SZ), 'the next layer, lifted', 'half-turn about E1 E2 at height L: kite on kite')]
    sheet(cells, 3, "12-X: Goldberg's layer argument at P = (1/4, 1/2, 1/4), L = 2, d = 1", cell=440, lab=62, out=OUT,
          note='Plan: the cell (tan) and its images; the three tones label the three turned positions. Checked exactly (Section 4.8).')
    print('wrote', OUT)
else:
    raise SystemExit('unknown figure ' + WHAT)
print(f'{sum(ok for ok, _ in CHECKS)} checks passed')
print('FINAL ok' if all(ok for ok, _ in CHECKS) else 'FINAL FAIL')
