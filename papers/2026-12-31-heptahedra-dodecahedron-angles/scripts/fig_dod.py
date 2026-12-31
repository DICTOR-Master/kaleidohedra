# Figures of the dodecahedron angles paper. DICTO · dictospheres.com. With Claude (Anthropic).
# Geometry exact: the study's own module dgeo.py (cones, types, class keys in Z[phi]), read from the study record
# (studies/2026-12-21-heptahedra-whole-shells/results/dodecahedron-formula-2312.md, section "Programs"); every count drawn or
# captioned is asserted here against the paper (terms, Psi, i3, marks of the dial, the map A, the construction of Section 7).
# Floats only to draw. Usage: python3 fig_dod.py STUDY_RECORD.md TABLE.tsv OUTDIR [figure numbers, e.g. 1,2,3]
import sys, os, math, re, itertools
from fractions import Fraction as Fr
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
from matplotlib.patches import Polygon as MPoly, Patch, Rectangle
MD, TSV, OUT = sys.argv[1], sys.argv[2], os.path.abspath(sys.argv[3])
WHICH = set(int(x) for x in sys.argv[4].split(',')) if len(sys.argv) > 4 else set(range(1, 13))
src = open(MD).read()
dgeo = re.search(r'### dgeo\.py\n```python\n(.*?)\n```', src, re.S).group(1)
exec(dgeo)                     # CONES, TYPE, AXIS, ZC, V, FACES, B1..B3, triples, dkey, zof, prim, mul, add, ...
# ---------------- house style (counts paper, fig_counts.py) ----------------
BG = '#15151c'; FG = '#e8e6df'; DIM = '#9a9aa5'
VIO = '#8a5cc4'                                   # dodecahedron violet (app colour)
NEU = ['#e8e6df', '#6fa8a0', '#c08a5a', '#8a8f99', '#d8c27a']   # neutral label palette (labels only, no solid)
def shade(h, f):
    c = np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
    return tuple(np.clip(c * f, 0, 1)) if f <= 1 else tuple(c + (1 - c) * (f - 1))
def mark(fig): fig.text(0.995, 0.01, 'DICTO · dictospheres.com', ha='right', va='bottom', color='#c9a24a', fontsize=7)
def save(fig, name): mark(fig); fig.savefig(f'{OUT}/{name}', dpi=170, facecolor=BG); plt.close(fig); print('wrote', name)
PH = (1 + 5 ** 0.5) / 2
def qf(x): return x[0] + x[1] * PH                 # dgeo pairs: a + b phi
def vfl(X): return np.array([qf(c) for c in X])
# ---------------- the table of the paper ----------------
rows = [l.split('\t') for l in open(TSV).read().strip().split('\n')[1:]]
TA = [int(r[1]) for r in rows]; TF = [int(r[2]) for r in rows]; TX = [int(r[3]) for r in rows]; TXL = [int(r[4]) for r in rows]
assert len(TA) == 321 and TA[:5] == [162, 648, 1596, 2844, 4788] and TA[320] == 23330652 and TX[320] == 5484 and TF[320] == 23336136
LP = 700
phi_ = list(range(LP + 1))
for p_ in range(2, LP + 1):
    if phi_[p_] == p_:
        for k in range(p_, LP + 1, p_): phi_[k] -= phi_[k] // p_
def Psi(n): return sum(phi_[m] for m in range(2, n + 2)) + sum(phi_[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def Fcl(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
assert all(Fcl(n) == TF[n] for n in range(321)) and all(TF[n] - TA[n] == TX[n] for n in range(321))
# ---------------- exact geometry ----------------
assert len(CONES) == 60 and sum(AXIS) == 12
from collections import Counter
tc = Counter(TYPE)
assert sorted(tc) == list(range(12)) and all(tc[t] == (3 if t in (2, 5, 6, 9) else 6) for t in range(12))
assert all(AXIS[c] == (TYPE[c] in (0, 11)) for c in range(60))
GF = [np.array([vfl(G) for G in T]) / 5.0 for T in CONES]          # rows C, P, Q (floats, drawing only)
Af = vfl(A); Bf = [vfl(B) for B in (B1, B2, B3)]
W1f, W2f = Bf[0] - Bf[1], Bf[2] - Bf[1]
OM = complex(-0.5, 3 ** 0.5 / 2)
def zfl(X): return np.dot(X, W1f) + OM * np.dot(X, W2f)      # the paper's z: a similarity of the projection across the axis
def zq(z):  # exact z = (x, y) in Z[phi]^2 -> complex
    return qf(z[0]) + OM * qf(z[1])
def present(t, n):  # Proposition 2, primitive t with entries >= 0
    s = sum(t); odd = sum(x % 2 for x in t); pe = any(x % 2 == 0 and x > 0 for x in t)
    return (n % s == 0) or ((n + 1) % s == 0) or (all(x > 0 for x in t) and (n + 2) % s == 0) or \
        (odd == 1 and pe and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
def classes(n):
    K = {}
    for ci in range(60):
        for tr in triples(n):
            z = zof(ci, tr)
            if z == ((0, 0), (0, 0)): continue
            K.setdefault(dkey(*z), set()).add((ci, prim(tr)))
    return K
# piece faces (fig_counts.py): offsets OFFS of dgeo, 7 faces by the functionals FUN
FUN = [((1, 0, 0), 0), ((0, 1, 0), 0), ((0, 0, 1), 0), ((-1, 0, 0), -2), ((0, -1, 0), -2), ((0, 0, -1), -2), ((-1, -1, -1), -3)]
PFACES = [[j for j, o in enumerate(OFFS) if sum(l * x for l, x in zip(L, o)) == c] for L, c in FUN]
assert all(len(f) >= 3 for f in PFACES)
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def piece_polys(ci, kind, c):
    G = GF[ci]
    tr = [tuple(c[i] + o[i] for i in range(3)) for o in OFFS] if kind == 'H' else [tuple(c[i] + 2 - o[i] for i in range(3)) for o in OFFS]
    P = [np.dot(np.array(t, float), G) / 3.0 for t in tr]
    out = []
    for F in PFACES:
        pts = np.array([P[j] for j in F]); cen = pts.mean(0)
        nv = np.cross(pts[1] - pts[0], pts[2] - pts[0]); nv /= np.linalg.norm(nv)
        u = pts[0] - cen; u /= np.linalg.norm(u); v = np.cross(nv, u)
        out.append(pts[np.argsort([math.atan2(np.dot(p - cen, v), np.dot(p - cen, u)) for p in pts])])
    return out
def shell_pieces(n):
    P = [('H', tuple(2 * x for x in k)) for k in comps(n)]
    if n >= 1: P += [('W', tuple(2 * x for x in k)) for k in comps(n - 1)]
    return P
LIGHT = np.array([0.45, 0.25, 0.86]) / np.linalg.norm([0.45, 0.25, 0.86])
def lit(F, base):
    nv = np.cross(F[1] - F[0], F[2] - F[0]); nv /= np.linalg.norm(nv)
    return tuple(np.clip(np.array(base[:3]) * (0.62 + 0.38 * abs(np.dot(nv, LIGHT))), 0, 1))
def ax3(fig, pos, lim, el, az):
    ax = fig.add_subplot(*pos, projection='3d'); ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(el, az); ax.set_axis_off(); ax.set_facecolor(BG); return ax
Vf = [vfl(v) for v in V]
def face_poly(f):
    pts = np.array([Vf[i] for i in f]); cen = pts.mean(0); nv = cen / np.linalg.norm(cen)
    u = pts[0] - cen; u /= np.linalg.norm(u); v = np.cross(nv, u)
    return pts[np.argsort([math.atan2(np.dot(p - cen, v), np.dot(p - cen, u)) for p in pts])]
DFACES = [face_poly(f) for f in FACES]
DEDGES = [(Vf[i], Vf[j]) for i, j in EDGES]
EL, AZ = 18, 28
# ---------------- Figure 1: the body ----------------
def fig1():
    fig = plt.figure(figsize=(12, 5.6), facecolor=BG)
    ci = next(c for c in range(60) if TYPE[c] == 1)
    G = GF[ci]; O = np.zeros(3)
    ax = ax3(fig, (1, 2, 1), 1.0, 24, 40)
    ctr = np.mean([O, *G], 0); s = 1.0 / np.max(np.linalg.norm(np.array([O, *G]) - ctr, axis=1))
    tet = [[O, G[0], G[1]], [O, G[1], G[2]], [O, G[2], G[0]], [G[0], G[1], G[2]]]
    polys = [np.array(p) for p in tet]; cols = [(*shade(VIO, 1.5), 0.16)] * 4
    pp = piece_polys(ci, 'H', (0, 0, 0)); polys += pp; cols += [lit(F, shade(VIO, 1.0)) + (1.0,) for F in pp]
    polys = [(p - ctr) * s for p in polys]
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='#d9c9f0', linewidths=0.6))
    for lab, X in zip('OCPQ', [O, *G]):
        Y = (X - ctr) * s * 1.13; ax.text(*Y, lab, color=FG, fontsize=13, ha='center', va='center')
    ax.set_title('one centre tetrahedron (O; C, P, Q), see-through,\nand its piece, the DICTO Dodecahedron Heptahedron',
                 color=FG, fontsize=10.5)
    ax = ax3(fig, (1, 2, 2), 1.45, EL, AZ)
    polys = [p for p in DFACES]; cols = [(*shade(VIO, 1.5), 0.10)] * 12
    for c in range(60):
        pp = piece_polys(c, 'H', (0, 0, 0)); polys += pp; cols += [lit(F, shade(VIO, 1.0)) + (1.0,) for F in pp]
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='#2a2030', linewidths=0.35))
    ax.add_collection3d(Line3DCollection(DEDGES, colors='#d9c9f0', linewidths=0.7, alpha=0.8))
    ax.set_title('whole shell 0, the body: the 60 pieces,\none in each of the 60 cones (dodecahedron see-through)', color=FG, fontsize=10.5)
    plt.subplots_adjust(left=0.0, right=1.0, top=0.9, bottom=0.0, wspace=0.0)
    save(fig, 'FIG-dod-body.png')
# ---------------- Figure 2: whole shells 0..3 ----------------
def fig2():
    lt, dk = shade(VIO, 1.0), shade(VIO, 0.52)
    fig = plt.figure(figsize=(12, 3.9), facecolor=BG)
    for n in range(4):
        ax = ax3(fig, (1, 4, n + 1), 1.1 + 0.62 * n, EL, AZ)
        polys, cols = [], []
        for c in range(60):
            for kind, off in shell_pieces(n):
                for F in piece_polys(c, kind, off): polys.append(F); cols.append(lit(F, lt if kind == 'H' else dk))
        ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='#1c1622', linewidths=0.25))
        nh = 60 * (n + 1) * (n + 2) // 2; nw = 60 * n * (n + 1) // 2
        assert nh + nw == 60 * (n + 1) ** 2 == 60 * len(shell_pieces(n))
        ax.set_title(f'whole shell {n}' + (': the body' if n == 0 else '') + f'\n{nh} outward + {nw} turned = {nh + nw}', color=FG, fontsize=9.5)
    fig.legend(handles=[Patch(color=lt, label='pieces moved outward (shell n)'), Patch(color=dk, label='pieces turned, filling the windows')],
               loc='lower center', ncol=2, frameon=False, labelcolor=FG, fontsize=9.5)
    plt.subplots_adjust(left=0.0, right=1.0, top=0.86, bottom=0.1, wspace=0.0)
    save(fig, 'FIG-dod-whole-shells.png')
# ---------------- Figure 3: the 60 cones seen along the axis, types ----------------
def fig3():
    fig, axs = plt.subplots(1, 2, figsize=(12, 6.3), facecolor=BG)
    hts = [np.dot(GF[c][0], Af) for c in range(60)]
    zB = [zfl(b) for b in Bf]
    halves = [[c for c in range(60) if hts[c] > 0], [c for c in range(60) if hts[c] < 0]]
    assert len(halves[0]) == 30 and len(halves[1]) == 30
    R = max(abs(zfl(v)) for v in Vf)
    for ax, H, ttl in zip(axs, halves, ['the 30 cones of the half towards A', 'the 30 cones of the half towards −A (seen through)']):
        for c in H:
            zs = [zfl(G) for G in GF[c]]
            fc = shade(VIO, 1.0) if AXIS[c] else shade(VIO, 0.42)
            ax.add_patch(MPoly([(z.real, z.imag) for z in zs], closed=True, fc=fc, ec='#d9c9f0', lw=0.6))
            m = sum(zs) / 3; ax.text(m.real, m.imag, str(TYPE[c]), color=FG, fontsize=9, ha='center', va='center')
        for z in zB:
            for sgn_ in (1, -1):
                e = sgn_ * z / abs(z) * R * 1.08; ax.plot([0, e.real], [0, e.imag], color=NEU[0], lw=0.6, ls=(0, (4, 3)), alpha=0.7)
        ax.plot([0], [0], 'o', color=FG, ms=4)
        ax.text(0.02 * R, -0.07 * R, 'A' if H is halves[0] else '−A', color=FG, fontsize=10)
        ax.set_xlim(-1.12 * R, 1.12 * R); ax.set_ylim(-1.12 * R, 1.12 * R); ax.set_aspect('equal'); ax.axis('off')
        ax.set_title(ttl, color=FG, fontsize=11)
        tt = sorted(Counter(TYPE[c] for c in H).items())
        ax.text(0.5, -0.02, '   '.join(f'type {t}: {k}' for t, k in tt), transform=ax.transAxes, ha='center', va='top', color=DIM, fontsize=8.5)
    fig.legend(handles=[Patch(color=shade(VIO, 1.0), label='the 12 axis cones (types 0 and 11)'), Patch(color=shade(VIO, 0.42), label='the 48 middle cones (types 1 to 10)'),
                        plt.Line2D([], [], color=NEU[0], ls=(0, (4, 3)), lw=0.8, label='the six mirror half-planes')],
               loc='lower center', ncol=3, frameon=False, labelcolor=FG, fontsize=9.5)
    plt.subplots_adjust(left=0.01, right=0.99, top=0.93, bottom=0.12, wspace=0.04)
    save(fig, 'FIG-dod-cones-types.png')
    return {t: tc[t] for t in range(12)}
# ---------------- Figure 4: one middle cone, its corner triples by level ----------------
def i3(n): return math.comb(n - 1, 2) + 4 * math.comb(n, 2) + 4 * math.comb(n + 1, 2)
def fig4(n=2):
    S = triples(n)
    lev = {}
    for t in S: lev.setdefault(sum(t), []).append(t)
    assert sorted(lev) == [2 * n, 2 * n + 1, 2 * n + 2, 2 * n + 3, 2 * n + 4]
    ev = lambda t: all(x % 2 == 0 for x in t); one_odd = lambda t: sum(x % 2 for x in t) == 1
    # Proposition 1, checked on the level sets
    assert all(ev(t) for t in lev[2 * n]) and len(lev[2 * n]) == math.comb(n + 2, 2)
    assert all(ev(t) for t in lev[2 * n + 2]) and len(lev[2 * n + 2]) == math.comb(n + 3, 2)
    assert all(ev(t) and min(t) >= 2 for t in lev[2 * n + 4])
    assert all(one_odd(t) for t in lev[2 * n + 3] + lev[2 * n + 1])
    ray = {}
    for t in S: ray.setdefault(prim(t), []).append(t)
    inner = [r for r in ray if min(r) > 0]
    assert len(inner) == i3(n) == 16
    fig = plt.figure(figsize=(12, 5.4), facecolor=BG)
    h = math.sqrt(3) / 2
    def bxy(t):  # barycentric: C bottom left, P bottom right, Q top
        s = sum(t); return (t[1] + t[2] / 2) / s, t[2] * h / s
    names = {2 * n: '(E0) all even', 2 * n + 1: '(O1) one odd entry', 2 * n + 2: '(E1) all even', 2 * n + 3: '(O3) one odd entry', 2 * n + 4: '(E2) all even, all ≥ 2'}
    order = [2 * n, 2 * n + 1, 2 * n + 2, 2 * n + 3, 2 * n + 4]
    for k, L in enumerate(order):
        ax = fig.add_axes([0.005 + k * 0.198, 0.40, 0.19, 0.50]); ax.set_facecolor(BG)
        ax.add_patch(MPoly([(0, 0), (1, 0), (0.5, h)], closed=True, fc=(*shade(VIO, 0.5), 0.35), ec=VIO, lw=1))
        for a in range(L + 1):
            for b in range(L + 1 - a):
                x, y = bxy((a, b, L - a - b)); ax.plot(x, y, '.', color='#3a3a46', ms=2)
        for t in lev[L]:
            x, y = bxy(t); ax.plot(x, y, 'o', color=NEU[k], ms=5.5)
        ax.text(-0.04, -0.05, 'C', color=FG, fontsize=9, ha='right'); ax.text(1.04, -0.05, 'P', color=FG, fontsize=9); ax.text(0.5, h + 0.03, 'Q', color=FG, fontsize=9, ha='center')
        ax.set_xlim(-0.1, 1.1); ax.set_ylim(-0.12, h + 0.1); ax.set_aspect('equal'); ax.axis('off')
        ax.set_title(f'level {L}\n{names[L]}: {len(lev[L])}', color=FG, fontsize=9)
    ax = fig.add_axes([0.30, 0.0, 0.40, 0.40]); ax.set_facecolor(BG)
    ax.add_patch(MPoly([(0, 0), (1, 0), (0.5, h)], closed=True, fc=(*shade(VIO, 0.5), 0.35), ec=VIO, lw=1))
    for r in ray:
        x, y = bxy(r); col = FG if min(r) > 0 else DIM
        ax.plot(x, y, 'o', color=col, ms=4 if min(r) > 0 else 3)
    ax.set_xlim(-0.1, 1.1); ax.set_ylim(-0.05, h + 0.05); ax.set_aspect('equal'); ax.axis('off')
    nw = sum(1 for r in ray if min(r) == 0)
    fig.text(0.70, 0.22, f'all five levels as rays from O\n(one dot per primitive triple):\n{len(inner)} rays strictly inside (white):\ni₃(2) = (9·4 − 6 + 2)/2 = {i3(2)}\n{nw} rays on the walls and corners (grey)',
             color=FG, fontsize=11, va='center')
    fig.text(0.02, 0.22, f'the corners of whole shell {n} in one cone,\n3X = αC + βP + γQ, level α + β + γ;\none triangle per level, dot = triple', color=FG, fontsize=11.5, va='center')
    save(fig, 'FIG-dod-cone-levels.png')
    return {L: len(lev[L]) for L in order}, len(inner), nw
# ---------------- Figure 5: an axis cone, reduced pairs ----------------
def fig5(n=3):
    ci = next(c for c in range(60) if AXIS[c] and CONES[c][1] == tuple(sc(5, x) for x in A))   # P = A
    pairs = {}
    for t in triples(n):
        al, ga = t[0], t[2]
        if al > 0 and ga > 0:
            g = math.gcd(al, ga); pairs[(al // g, ga // g)] = 1
    assert len(pairs) == Psi(n) == 21
    # the class depends only on the pair: exact keys
    keys = {dkey(*zof(ci, t)) for t in triples(n) if t[0] > 0 and t[2] > 0}
    assert len(keys) == Psi(n)
    fig, axs = plt.subplots(1, 2, figsize=(12, 5.6), facecolor=BG, gridspec_kw=dict(width_ratios=[1, 1.15]))
    ax = axs[0]; M = 2 * n + 3
    for p in range(1, M):
        for q in range(1, M):
            if p + q > M: continue
            red = math.gcd(p, q) == 1; m = p + q
            if not red: ax.plot(p, q, '.', color='#3a3a46', ms=4); continue
            if m <= n + 1: ax.plot(p, q, 'o', color=NEU[0], ms=8)
            elif m % 2: ax.plot(p, q, 'o', color=NEU[1], ms=8)
            else: ax.plot(p, q, 'o', mfc='none', mec=DIM, ms=7)
    for m, lab in [(n + 1, f'p + q = n + 1 = {n + 1}'), (2 * n + 3, f'p + q = 2n + 3 = {2 * n + 3}')]:
        ax.plot([0.5, m - 0.5], [m - 0.5, 0.5], color=DIM, lw=0.7, ls="--"); ax.text(0.55, m - 0.3, lab, color=DIM, fontsize=8.5, rotation=-45, ha="left", va="bottom", rotation_mode="anchor")
    ax.set_xlim(0, M + 0.6); ax.set_ylim(0, M + 0.6); ax.set_aspect('equal'); ax.set_facecolor(BG)
    ax.tick_params(colors=DIM, labelsize=8); [s.set_color('#55555f') for s in ax.spines.values()]
    ax.set_xlabel('p (coefficient of C)', color=DIM, fontsize=9); ax.set_ylabel('q (coefficient of B)', color=DIM, fontsize=9)
    ax.set_title(f'reduced pairs (p, q), whole shell {n}', color=FG, fontsize=11)
    ax.legend(handles=[plt.Line2D([], [], marker='o', ls='', color=NEU[0], label='present: p + q ≤ n + 1'),
                       plt.Line2D([], [], marker='o', ls='', color=NEU[1], label='present: p + q odd, ≤ 2n + 3'),
                       plt.Line2D([], [], marker='o', ls='', mfc='none', mec=DIM, label='reduced, not present'),
                       plt.Line2D([], [], marker='.', ls='', color='#3a3a46', label='not reduced')], loc='upper right', frameon=False, labelcolor=FG, fontsize=8.5)
    ax = axs[1]; ax.set_facecolor(BG)
    zC, zB_ = zq(ZC[ci][0]), zq(ZC[ci][2])
    for (p, q) in pairs:
        z = p * zC + q * zB_; z = z / abs(z)
        ax.plot([0, z.real], [0, z.imag], color=NEU[0] if p + q <= n + 1 else NEU[1], lw=0.9)
    for z, lab in [(zC, 'C'), (zB_, 'B')]:
        u = z / abs(z); ax.plot([0, 1.08 * u.real], [0, 1.08 * u.imag], color=VIO, lw=2); ax.text(1.15 * u.real, 1.15 * u.imag, lab, color=FG, fontsize=11, ha='center', va='center')
    ax.plot(0, 0, "o", color=FG, ms=4); ax.text(-0.04, 0, "axis (A)", color=FG, fontsize=9, ha="right", va="center")
    ax.set_aspect('equal'); ax.axis('off'); ax.set_xlim(-0.3, 1.25); ax.set_ylim(-0.3, 1.25)
    zz = [zC / abs(zC), zB_ / abs(zB_)]; xs = [0] + [z.real for z in zz]; ys = [0] + [z.imag for z in zz]
    ax.set_xlim(min(xs) - 0.25, max(xs) + 0.25); ax.set_ylim(min(ys) - 0.25, max(ys) + 0.25)
    ax.set_title(f'the same pairs as half-planes round the axis,\nin one axis cone (C, A, B) seen along the axis: Ψ({n}) = {Psi(n)} classes', color=FG, fontsize=11)
    plt.subplots_adjust(left=0.06, right=0.99, top=0.9, bottom=0.09, wspace=0.08)
    save(fig, 'FIG-dod-axis-cone-pairs.png')
    return Psi(n)
# ---------------- Figure 6: the dial, whole shells 0..3 ----------------
def fig6():
    fig = plt.figure(figsize=(12, 6.0), facecolor=BG)
    ax = fig.add_axes([-0.21, 0.02, 0.96, 0.96], projection='polar')
    ref = math.degrees(math.atan2(zfl(Bf[0]).imag, zfl(Bf[0]).real))
    # orientation: put the neighbouring mirror line at +60
    others = [math.degrees(math.atan2(s * zfl(b).imag, s * zfl(b).real)) for b in Bf[1:] for s in (1, -1)]
    sgn60 = 1 if any(abs(((o - ref) % 360) - 60) < 1e-6 for o in others) else -1
    info = []
    for n in range(4):
        K = classes(n); assert len(K) == TA[n], (n, len(K))
        angs = []
        for k, mem in K.items():
            ci, t = next(iter(mem)); z = zq(zof(ci, t))
            d = (sgn60 * (math.degrees(math.atan2(z.imag, z.real)) - ref)) % 360
            if d > 360 - 1e-9: d -= 360
            angs.append(d)
        ins = [a for a in angs if a < 60 + 1e-9 or a > 360 - 1e-9]
        info.append(len(ins))
        r0, r1 = 1 + n, 1.82 + n
        ax.plot(np.radians(np.linspace(0, 60, 200)), [r0] * 200, color='#55555f', lw=0.6)
        for a in ins:
            a = 0 if a > 300 else a; ax.plot([math.radians(a)] * 2, [r0, r1], color=VIO, lw=0.55)
        ax.text(math.radians(-1.2), r0 + 0.41, f'{n}', color=FG, fontsize=9, ha='center', va='top')
    assert all(6 * (info[n] - 1) == TA[n] for n in range(4)) and info == [28, 109, 267, 475]
    ax.set_thetamin(-3); ax.set_thetamax(63); ax.set_rlim(0, 4.9)
    for b in (0, 60): ax.plot([math.radians(b)] * 2, [0.15, 4.9], color=NEU[0], lw=0.6, ls=(0, (4, 3)), alpha=0.7)
    ax.set_rticks([]); ax.set_thetagrids([0, 15, 30, 45, 60], color=DIM, fontsize=8); ax.set_facecolor(BG)
    ax.grid(color='#33333d', lw=0.5); [ax.spines[k].set_color('#55555f') for k in ('polar', 'start', 'end')]
    lines = [f'whole shell {n}: {info[n]} marks in 0°–60°' + f', a({n}) = {TA[n]} all round' for n in range(4)]
    fig.text(0.56, 0.5, '\n'.join(lines), color=FG, fontsize=12, va='center')
    save(fig, 'FIG-dod-dial.png')
    return info
# ---------------- Figure 7: one golden coincidence in space (map A, types 2 -> 8) ----------------
def fig7():
    t, u = (1, 2, 1), (13, 3, 4)
    a_, b_, c_ = t; assert (3 * a_ + 10 * c_, 3 * b_ - 3 * c_, 3 * b_ - 2 * c_) == u and math.gcd(math.gcd(*u[:2]), u[2]) == 1 and sum(u) == 20
    pairs = []
    for j in range(60):
        if TYPE[j] != 2: continue
        kj = dkey(*zof(j, t))
        hit = [i for i in range(60) if TYPE[i] == 8 and dkey(*zof(i, u)) == kj]
        pairs.append((j, hit))
    assert len(pairs) == 3 and all(len(h) == 1 for _, h in pairs), pairs
    # type 9 -> 3 by the same map (the other 3 of the 6 ordered pairs (2,8)/(9,3) of map A)
    p93 = [(j, [i for i in range(60) if TYPE[i] == 3 and dkey(*zof(i, u)) == dkey(*zof(j, t))]) for j in range(60) if TYPE[j] == 9]
    sw = lambda x: (x[0], x[2], x[1])
    p93s = [(j, [i for i in range(60) if TYPE[i] == 3 and dkey(*zof(i, sw(u))) == dkey(*zof(j, sw(t)))]) for j in range(60) if TYPE[j] == 9]
    print("9 -> 3 in the frame order of the study: as written", [len(h) for _, h in p93], "; last two entries exchanged", [len(h) for _, h in p93s])
    ns = [n for n in range(1, 60) if present(t, n) and present(u, n)]
    assert 19 in ns
    j, (i,) = pairs[0]
    Xj = np.dot(np.array(t, float), GF[j]); Xi = np.dot(np.array(u, float), GF[i]); Xj = 1.45 * Xj / np.linalg.norm(Xj); Xi = 1.45 * Xi / np.linalg.norm(Xi)
    fig = plt.figure(figsize=(12, 6.4), facecolor=BG)
    for k, (el, az) in enumerate([(8, -90), (90, -90)]):
        ax = fig.add_subplot(1, 2, k + 1, projection='3d')
        # view: axis A vertical in panel 1 (so the half-plane is seen edge-on-ish) -> rotate coordinates so A is z
        e3 = Af / np.linalg.norm(Af); w = Xj - np.dot(Xj, e3) * e3; e1 = w / np.linalg.norm(w); e2 = np.cross(e3, e1)
        Rm = np.array([e1, e2, e3])
        def rt(P): return np.dot(np.array(P), Rm.T)
        lim = 1.55; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1))
        ax.view_init(el, az); ax.set_axis_off(); ax.set_facecolor(BG); ax.computed_zorder = False
        polys = [rt(p) for p in DFACES]; cols = [(*shade(VIO, 1.5), 0.06)] * 12
        for c, al in ((j, 0.55), (i, 0.55)):
            G = GF[c]; O = np.zeros(3)
            for tri in ([O, G[0], G[1]], [O, G[1], G[2]], [O, G[2], G[0]], [G[0], G[1], G[2]]): polys.append(rt(tri)); cols.append((*shade(VIO, 1.0), 0.28))
        r = 1.5; hp = [rt(-r * e3 * 1.0), rt(r * e3), rt(r * e3 + r * e1), rt(-r * e3 + r * e1)]
        polys.append(np.array(hp)); cols.append((*shade(NEU[0], 1.0), 0.13))
        ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.85, 0.79, 0.94, 0.35), linewidths=0.4))
        ax.add_collection3d(Line3DCollection([(rt(a), rt(b)) for a, b in DEDGES], colors='#d9c9f0', linewidths=0.5, alpha=0.6))
        ax.plot(*zip(rt(-1.5 * e3), rt(1.5 * e3)), color=FG, lw=1.0, zorder=5)
        ax.text(*rt(1.62 * e3), 'axis (A)', color=FG, fontsize=9, ha='center')
        hd = []
        for X, lab, col in ((Xj, f't = {t}, type-2 cone', NEU[1]), (Xi, f"At = {u}, type-8 cone", NEU[2])):
            ax.plot(*zip(rt(np.zeros(3)), rt(X * 1.0)), color=col, lw=1.6, zorder=6); ax.scatter(*rt(X), color=col, s=22, depthshade=False, zorder=7)
            hd.append(plt.Line2D([], [], color=col, lw=1.6, marker="o", label=lab))
        if k == 0: ax.legend(handles=hd, loc="lower left", frameon=False, labelcolor=FG, fontsize=9)
        ax.set_title(['side view: the half-plane through the axis (grey) holds both rays', 'view from above the corner A: one direction round the axis'][k], color=FG, fontsize=10)
    plt.subplots_adjust(left=0.0, right=1.0, top=0.93, bottom=0.0, wspace=0.0)
    save(fig, 'FIG-dod-golden-coincidence.png')
    return ns[:6]
# ---------------- Figure 8: X(n) ----------------
def fig8():
    ns = np.arange(1, 321); X = np.array(TX[1:]); XL = np.array(TXL[1:])
    assert all(x % 12 == 0 and 0 < x <= 66 * n and x * x <= 1296 * n ** 3 for n, x in zip(ns, X))
    fig, axs = plt.subplots(1, 2, figsize=(12, 4.4), facecolor=BG)
    for k, ax in enumerate(axs):
        ax.plot(ns, X, 'o', ms=2.0, color=VIO, label='X(n) = F(n) − a(n)')
        ax.plot(ns, XL, 'o', ms=1.6, color=NEU[1], label="its golden part X_lin(n) = 12(1 + A + B + C + D + E)(n)")
        ax.plot(ns, 66 * ns, '--', color=FG, lw=0.8, label='66n')
        if k == 1: ax.plot(ns, 36 * ns ** 1.5, ':', color=FG, lw=0.9, label='36n^(3/2)'); ax.set_xscale('log'); ax.set_yscale('log')
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=8); [s.set_color('#55555f') for s in ax.spines.values()]
        ax.grid(color='#2a2a33', lw=0.5); ax.set_xlabel('whole shell n', color=DIM, fontsize=9)
        ax.legend(frameon=False, labelcolor=FG, fontsize=8, loc='upper left')
        if k == 0: ax.set_ylim(0, 1.05 * max(X)); ax.set_ylabel('coincidences', color=DIM, fontsize=9)
    axs[0].set_title('linear scale', color=FG, fontsize=10); axs[1].set_title('logarithmic scales', color=FG, fontsize=10)
    plt.subplots_adjust(left=0.07, right=0.99, top=0.92, bottom=0.12, wspace=0.18)
    save(fig, 'FIG-dod-coincidences.png')
# ---------------- Figure 9: the limit and where it comes from ----------------
def fig9():
    pi2 = math.pi ** 2; ns = np.arange(1, 321)
    r = np.array([TA[n] / n / n for n in ns]); ax_ = np.array([(12 * Psi(n) + 6) / n / n for n in ns]); mid = r - ax_
    fig, axs = plt.subplots(1, 3, figsize=(12, 4.0), facecolor=BG)
    for ax, y, lim, lab, col in [(axs[0], r, 216 + 108 / pi2, '216 + 108/π² = 226.94...', VIO),
                                 (axs[1], mid, 216, '216 = 48·9/2', VIO), (axs[2], ax_, 108 / pi2, '108/π² = 10.94...', VIO)]:
        ax.plot(ns, y, 'o', ms=1.8, color=col); ax.axhline(lim, color=FG, lw=0.9, ls='--')
        lo = min(lim, y[9:].min()); hi = y[9:].max(); pad = (hi - lo) * 0.3; ax.set_ylim(lo - pad, hi + pad)
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=7.5); [s.set_color('#55555f') for s in ax.spines.values()]
        ax.grid(color='#2a2a33', lw=0.5); ax.set_xlabel('whole shell n', color=DIM, fontsize=8.5)
        ax.text(0.97, 0.93, '-- ' + lab, transform=ax.transAxes, ha='right', va='top', color=FG, fontsize=8.5)
    axs[0].set_title('a(n)/n²', color=FG, fontsize=10)
    axs[1].set_title('(a(n) − 12Ψ(n) − 6)/n²: the 48 middle cones', color=FG, fontsize=10)
    axs[2].set_title('(12Ψ(n) + 6)/n²: the 12 axis cones', color=FG, fontsize=10)
    plt.subplots_adjust(left=0.05, right=0.99, top=0.9, bottom=0.13, wspace=0.25)
    save(fig, 'FIG-dod-limit.png')
    return r[79], r[319]
# ---------------- Figure 10: the non-empty windows by types ----------------
def fig10():
    quad = [(1, 4), (1, 7), (1, 8), (1, 10), (3, 4), (3, 10), (4, 10), (7, 8), (7, 10)]
    lin = [(2, 8), (9, 3), (5, 3), (6, 8)]
    Q = set(quad) | {(b, a) for a, b in quad}; L = set(lin) | {(b, a) for a, b in lin}
    assert 6 * len(Q) == 108 and 6 * len(L) == 48
    fig, ax = plt.subplots(figsize=(7.5, 6.4), facecolor=BG); ax.set_facecolor(BG)
    for j in range(1, 11):
        for i in range(1, 11):
            if (j, i) in Q: fc, tx = NEU[1], '6'
            elif (j, i) in L: fc, tx = NEU[2], '6'
            else: fc, tx = '#24242e', ''
            ax.add_patch(Rectangle((i - 0.5, j - 0.5), 0.94, 0.94, fc=fc, ec=BG))
            if tx: ax.text(i - 0.03, j - 0.03, tx, color=BG, fontsize=9, ha='center', va='center', weight='bold')
    ax.set_xlim(0.4, 10.6); ax.set_ylim(10.6, 0.4); ax.set_aspect('equal')
    ax.set_xticks(range(1, 11)); ax.set_yticks(range(1, 11)); ax.tick_params(colors=DIM, labelsize=9, length=0)
    [s.set_visible(False) for s in ax.spines.values()]
    ax.set_xlabel('type of cone i', color=DIM, fontsize=9.5); ax.set_ylabel('type of cone j (the window lies in cone j)', color=DIM, fontsize=9.5)
    ax.legend(handles=[Patch(color=NEU[1], label='quadratic pairs: 18 type pairs × 6 = 108'), Patch(color=NEU[2], label='linear pairs: 8 type pairs × 6 = 48'),
                       Patch(color='#24242e', label='empty window')], loc="upper center", bbox_to_anchor=(0.5, -0.09), ncol=2, frameon=False, labelcolor=FG, fontsize=8.5)
    ax.set_title('the 156 ordered pairs of middle cones with a non-empty window W(j, i)', color=FG, fontsize=10.5)
    plt.subplots_adjust(left=0.1, right=0.98, top=0.93, bottom=0.17)
    save(fig, 'FIG-dod-windows.png')
# ---------------- Figure 11: the map A and the construction of Section 7 ----------------
def construction(S, S2):
    R = S2 - 3 * S; found = []
    for c in range(1, R // 5 + 1):
        if (c - 2 * R) % 3 or 5 * c >= R or (R - 2 * c) % 3: continue
        bb = (R - 2 * c) // 3; aa = S - bb - c
        if aa < 1 or not bb > c: continue
        t = (aa, bb, c); u = (3 * aa + 10 * c, 3 * bb - 3 * c, 3 * bb - 2 * c)
        assert math.gcd(math.gcd(aa, bb), c) == 1 and math.gcd(math.gcd(u[0], u[1]), u[2]) == 1 and sum(u) == S2
        found.append((t, u))
    return found
def fig11(S=101, S2=403):
    pr = construction(S, S2); assert len(pr) == 6 and len(pr) >= Fr(S, 40) - 2
    # exact class check of every pair in the actual cones of types 2 and 8
    j = next(c for c in range(60) if TYPE[c] == 2)
    for t, u in pr:
        hit = [i for i in range(60) if TYPE[i] == 8 and dkey(*zof(i, u)) == dkey(*zof(j, t))]; assert len(hit) == 1
    h = math.sqrt(3) / 2
    def bxy(t): s = sum(t); return (t[1] + t[2] / 2) / s, t[2] * h / s
    fig, axs = plt.subplots(1, 2, figsize=(12, 5.4), facecolor=BG)
    win = [(1, 0, 0), (0, 1, 0), (0, 1, 1)]           # closure of b > c (a, b, c >= 0)
    img = [(1, 0, 0), (0, 1, 1), (10, 0, 1)]          # A of those corners, up to scale
    for k, (ax, poly, pts, ttl) in enumerate([(axs[0], win, [t for t, _ in pr], f'cone of type 2: the window b > c,\nthe {len(pr)} triples t of level S = {S}'),
                                              (axs[1], img, [u for _, u in pr], f'cone of type 8: the image of the window,\nthe {len(pr)} partners At of level S′ = {S2}')]):
        ax.set_facecolor(BG)
        ax.add_patch(MPoly([(0, 0), (1, 0), (0.5, h)], closed=True, fc=(*shade(VIO, 0.5), 0.30), ec=VIO, lw=1.2))
        ax.add_patch(MPoly([bxy(p) for p in poly], closed=True, fc=(*shade(NEU[0], 1.0), 0.16), ec=NEU[0], lw=0.8, ls='--'))
        for q in pts:
            x, y = bxy(q); ax.plot(x, y, 'o', color=NEU[1 + k], ms=5)
        ax.text(-0.03, -0.05, 'C', color=FG, fontsize=11, ha='right'); ax.text(1.03, -0.05, 'P', color=FG, fontsize=11); ax.text(0.5, h + 0.03, 'Q', color=FG, fontsize=11, ha='center')
        ax.set_xlim(-0.1, 1.1); ax.set_ylim(-0.1, h + 0.1); ax.set_aspect('equal'); ax.axis('off'); ax.set_title(ttl, color=FG, fontsize=10.5)
    ex_t, ex_u = pr[0]
    fig.text(0.5, 0.04, f'A(a, b, c) = (3a + 10c, 3b − 3c, 3b − 2c);  for example t = {ex_t} ↦ At = {ex_u}:  S = {S} divides n and S′ = {S2} divides n + 1 together',
             color=FG, fontsize=9.5, ha='center')
    plt.subplots_adjust(left=0.01, right=0.99, top=0.88, bottom=0.1, wspace=0.05)
    save(fig, 'FIG-dod-map-A.png')
    return pr
# ---------------- Figure 12: the proof of Theorem 1 on residues ----------------
def fig12(p=13, pp=17, P=1):
    forms = [('n', 1, 0), ('n + 1', 1, 1), ('n + 2', 1, 2), ('2n + 1', 2, 1), ('2n + 3', 2, 3)]
    def van(q): return {r: [nm for nm, a, b in forms if (a * r + b) % q == 0] for r in range(q)}
    vp, vq = van(p), van(pp)
    c = next(r for r in range(2, p) if not vp[r] and not vp[(r + P) % p])
    c2 = next(r for r in range(2, pp) if not vq[r] and not vq[(r + P) % pp])
    assert vp[0] == ['n'] and vq[pp - 1] == ['n + 1'] and p > 2 * P + 5 and p > 12 and not vp[P % p] and not vp[(c + P) % p]
    Q0 = [(0, 0, +1), (0, c2, -1), (c, pp - 1, -1), (c, c2, +1)]      # (r, r', alpha*beta) with r1 = 0, r2 = c, r1' = -1, r2' = c'
    Q0 = [(0, pp - 1, +1), (0, c2, -1), (c, pp - 1, -1), (c, c2, +1)]
    Q1 = [((r + P) % p, (s + P) % pp, e) for r, s, e in Q0]
    fig = plt.figure(figsize=(12, 6.2), facecolor=BG)
    ax = fig.add_axes([0.04, 0.08, 0.5, 0.84]); ax.set_facecolor(BG)
    for r in range(p):
        for s in range(pp):
            fc = '#24242e'
            if vp[r] and vq[s]: fc = '#4a4a58'
            elif vp[r] or vq[s]: fc = '#33333f'
            ax.add_patch(Rectangle((s, r), 0.92, 0.92, fc=fc, ec=BG))
    for r in range(p):
        if vp[r]: ax.text(-0.3, r + 0.46, ', '.join(vp[r]), color=DIM, fontsize=7, ha='right', va='center')
    for s in range(pp):
        if vq[s]: ax.text(s + 0.46, p + 0.3, ', '.join(vq[s]), color=DIM, fontsize=7, ha='center', va='top', rotation=90)
    for Qs, col, nm in ((Q0, NEU[1], '$\mathcal{Q}_0$'), (Q1, NEU[2], '$\mathcal{Q}_1$')):
        for r, s, e in Qs:
            ax.add_patch(Rectangle((s, r), 0.92, 0.92, fc=col, ec=FG if (r, s) == (0, pp - 1) and Qs is Q0 else BG, lw=1.6))
            ax.text(s + 0.46, r + 0.46, '+' if e > 0 else '−', color=BG, fontsize=11, ha='center', va='center', weight='bold')
    ax.set_xlim(-0.2, pp + 0.1); ax.set_ylim(p + 0.1, -0.2); ax.set_aspect('equal'); ax.axis('off')
    for r in range(0, p, 2): ax.text(pp + 0.3, r + 0.46, str(r), color=DIM, fontsize=7, va='center')
    for s in range(0, pp, 2): ax.text(s + 0.46, -0.35, str(s), color=DIM, fontsize=7, ha='center')
    ax.text(pp + 1.3, p / 2, f'n mod p = {p}', color=FG, fontsize=9, rotation=-90, va='center')
    ax.text(pp / 2, -1.1, f'n mod p′ = {pp}', color=FG, fontsize=9, ha='center')
    txt = [f'Illustration: P = {P}, p = {p}, p′ = {pp}, c = {c}, c′ = {c2}.',
           f'Lighter rows and columns: one of the forms',
           f'n, n + 1, n + 2, 2n + 1, 2n + 3 vanishes there.', '',
           f'$\mathcal{{Q}}_0$ = {{0, c}} × {{−1, c′}} (teal), signs αβ = ±1.',
           f'$\mathcal{{Q}}_1$ = $\mathcal{{Q}}_0$ + P (tan): no form vanishes mod p at {P % p} or {(c + P) % p}.', '',
           'Formula side: on $\mathcal{Q}_0$ each totient term has',
           '$u_p$ or $u_{p\prime}$ constant, so its mixed difference',
           'cancels: ΔG(N; $\mathcal{Q}_0$) = O(N log N).', '',
           'Coincidence side: only n vanishes mod p (row 0),',
           'only n + 1 mod p′ (column −1); the golden',
           'survivors of the pair (n, n + 1) all sit in the',
           'outlined cell, sign +: ΔX(N; $\mathcal{Q}_0$) ≥ c₀N².',
           'On $\mathcal{Q}_1$ no survivor: ΔX(N; $\mathcal{Q}_1$) = o(N²).', '',
           'Transfer: ΔX($\mathcal{Q}_1$) − ΔX($\mathcal{Q}_0$) = o(N²). Contradiction.']
    fig.text(0.605, 0.5, '\n'.join(txt), color=FG, fontsize=10.5, va='center', linespacing=1.35)
    save(fig, 'FIG-dod-proof-thm1.png')
    return c, c2
res = {}
for k, f in [(1, fig1), (2, fig2), (3, fig3), (4, fig4), (5, fig5), (6, fig6), (7, fig7), (8, fig8), (9, fig9), (10, fig10), (11, fig11), (12, fig12)]:
    if k in WHICH: res[k] = f(); print('fig', k, res[k])
print('FINAL ok')
