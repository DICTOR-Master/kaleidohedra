# Figures of the counts paper (heptahedra whole shells). DICTO · dictospheres.com. With Claude (Anthropic).
# Geometry exact (the study's own code: studies/2026-12-21-heptahedra-whole-shells/scripts, angle_seq_20dec.py + layer2.py);
# floats only to draw. Every count drawn or captioned is asserted here against the paper's formulas and the studies' exact results
# (paper results/gnomon_whole.json, data/b-files; studies/2026-12-30-heptahedra-whole-shell-deficits/results).
# Usage: python3 fig_counts.py STUDY_SCRIPTS_DIR TERMS.json OUTDIR [figure keys, comma separated; default all]
import sys, os, json, math
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
SD, TERMS, OUT = sys.argv[1], sys.argv[2], os.path.abspath(sys.argv[3])
os.chdir(SD)
src = open('angle_seq_20dec.py').read().split('NMAX = dict(')[0]
exec(src)
BG = '#15151c'; FG = '#e8e6df'
COL = dict(dodecahedron='#8a5cc4', icosahedron='#3a70cd', cube='#488e48', tetrahedron='#cd3e28', octahedron='#e8c852')
def shade(h, f):
    c = np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
    return tuple(np.clip(c * f, 0, 1)) if f <= 1 else tuple(c + (1 - c) * (f - 1))
def mark(fig):
    fig.text(0.995, 0.01, 'DICTO · dictospheres.com', ha='right', va='bottom', color='#c9a24a', fontsize=7)
W0 = (2, 2, 2)
FUN = [((1, 0, 0), 0), ((0, 1, 0), 0), ((0, 0, 1), 0), ((-1, 0, 0), -2), ((0, -1, 0), -2), ((0, 0, -1), -2), ((-1, -1, -1), -3)]
FACES = [[j for j, o in enumerate(OFFS) if sum(l * x for l, x in zip(L, o)) == c] for L, c in FUN]
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def piece_triples(kind, c):
    if kind == 'H': return [tuple(c[i] + o[i] for i in range(3)) for o in OFFS]
    return [tuple(c[i] + W0[i] - o[i] for i in range(3)) for o in OFFS]
def shell_pieces(n):  # (kind, offset) of whole shell n in one cone
    P = [('H', tuple(2 * x for x in k)) for k in comps(n)]
    if n >= 1: P += [('W', tuple(2 * x for x in k)) for k in comps(n - 1)]
    return P
def faces_world(Tf, kind, c):
    tr = piece_triples(kind, c)
    P = [sum(t[i] * Tf[i] for i in range(3)) / 3.0 for t in tr]
    out = []
    for F in FACES:
        pts = np.array([P[j] for j in F]); cen = pts.mean(0)
        nvec = np.cross(pts[1] - pts[0], pts[2] - pts[0]); nvec /= np.linalg.norm(nvec)
        u = pts[0] - cen; u /= np.linalg.norm(u); v = np.cross(nvec, u)
        ang = [math.atan2(np.dot(p - cen, v), np.dot(p - cen, u)) for p in pts]
        out.append(pts[np.argsort(ang)])
    return out
def draw3d(ax, polys, cols, elev, azim, lim):
    pc = Poly3DCollection(polys, facecolors=cols, edgecolors='#202020', linewidths=0.5)
    ax.add_collection3d(pc)
    ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(elev, azim); ax.set_axis_off(); ax.set_facecolor(BG)
# ---------------- Figure 1: whole shells of the octahedron build ----------------
LIGHT = np.array([0.45, 0.25, 0.86]) / np.linalg.norm([0.45, 0.25, 0.86])
def fig1():
    yl, yd = shade(COL['octahedron'], 1.0), shade(COL['octahedron'], 0.55)
    fig = plt.figure(figsize=(12, 8.2), facecolor=BG)
    cone = [np.array(v, float) for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
    octa = [[np.array(v, float) for v in (sx * np.eye(3)[0], sy * np.eye(3)[1], sz * np.eye(3)[2])] for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)]
    titles = ['whole shell 0: the body', 'whole shell 1', 'whole shell 2']
    for row, (bodyT, lim, el, az) in enumerate([([cone], 1.55, 22, 35), (octa, 2.0, 20, 30)]):
        for n in range(3):
            ax = fig.add_subplot(2, 3, 3 * row + n + 1, projection='3d')
            polys, cols = [], []
            for Tf in bodyT:
                for kind, c in shell_pieces(n):
                    for F in faces_world(Tf, kind, c):
                        nv = np.cross(F[1] - F[0], F[2] - F[0]); nv /= np.linalg.norm(nv)
                        lam = 0.62 + 0.38 * abs(np.dot(nv, LIGHT))
                        base = np.array(yl if kind == 'H' else yd); polys.append(F); cols.append(tuple(np.clip(base * lam, 0, 1)))
            draw3d(ax, polys, cols, el, az, lim * (1 if row == 0 else 1))
            npc = len(shell_pieces(n)) * len(bodyT); nh = (n + 1) * (n + 2) // 2 * len(bodyT); nw = npc - nh
            pl = 'pieces' if npc > 1 else 'piece'
            ax.set_title(f"{titles[n]}\n{nh} outward + {nw} inward = {npc} {pl}", color=FG, fontsize=10)
    fig.text(0.01, 0.73, 'one body\ntetrahedron\n(one cone)', color=FG, fontsize=10, va='center')
    fig.text(0.01, 0.27, 'the whole\noctahedron\n(8 cones)', color=FG, fontsize=10, va='center')
    from matplotlib.patches import Patch
    fig.legend(handles=[Patch(color=yl, label='pieces moved outward (the shell)'), Patch(color=yd, label='pieces turned, filling the windows')],
               loc='lower center', ncol=2, frameon=False, labelcolor=FG, fontsize=10)
    plt.subplots_adjust(left=0.06, right=0.99, top=0.94, bottom=0.07, wspace=0.0, hspace=0.12)
    mark(fig); fig.savefig(f'{OUT}/FIG-whole-shells-octahedron.png', dpi=170, facecolor=BG); plt.close(fig)
# ---------------- Figure 2: the dial (exact angle classes, drawn in 0..60 degrees) ----------------
def setup(nm):
    Sf = solids(); body, scale, V, k = exact_body(nm, Sf)
    Tf = [np.array(T, float) for T in Sf[nm]]
    corners_ = np.unique(np.round(np.vstack([T[1:] for T in Tf]), 9), axis=0); R = max(np.linalg.norm(corners_, axis=1))
    vtx = [c for c in corners_ if abs(np.linalg.norm(c) - R) < 1e-9]; Af = np.array(sorted(vtx, key=lambda v: tuple(-v))[0])
    A = next(X for T in body for X in T if np.linalg.norm(vf(X) * scale - Af) < 1e-7)
    return body, A
def angle_classes(nm, nmax):
    body, A = setup(nm); AA = vdot(A, A)
    best = None
    for T in body:
        for o in OFFS:
            X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
            if qsign(dd) == 0: continue
            if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
    N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
    UV = [[(vdot(X, w), vdot(X, mv)) for X in T] for T in body]
    res = []
    for n in range(nmax + 1):
        K = {}
        for uv in UV:
            (u1, v1), (u2, v2), (u3, v3) = uv
            def add(al, be, ga, kind):
                u = (al * u1[0] + be * u2[0] + ga * u3[0], al * u1[1] + be * u2[1] + ga * u3[1])
                v = (al * v1[0] + be * v2[0] + ga * v3[0], al * v1[1] + be * v2[1] + ga * v3[1])
                if u == (0, 0) and v == (0, 0): return
                kk = key(u, v)
                if kk not in K: K[kk] = [az_deg(u, v, AA), set()]
                K[kk][1].add(kind)
            for a, b, c in comps(n):
                for o in OFFS: add(2 * a + o[0], 2 * b + o[1], 2 * c + o[2], 'H')
            if n >= 1:
                for a, b, c in comps(n - 1):
                    for o in OFFS: add(2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2], 'W')
        res.append(K)
    return res
def fig2(terms):
    fig, axs = plt.subplots(1, 2, figsize=(12, 6.4), facecolor=BG, subplot_kw=dict(projection='polar'))
    info = {}
    for ax, nm in zip(axs, ['cube', 'icosahedron']):
        res = angle_classes(nm, 2); lines = []
        for n, K in enumerate(res):
            assert len(K) == terms[nm][n], (nm, n, len(K), terms[nm][n])
            angs = sorted(v[0] for v in K.values()); ins = [a for a in angs if a < 60 - 1e-9]
            info[(nm, n)] = (len(K), len(ins))
            r0, r1 = 1 + n, 1.82 + n
            ax.plot(np.radians(np.linspace(0, 60, 200)), [r0] * 200, color='#55555f', lw=0.6)
            for a in [x for x in angs if x < 60 + 1e-9]:
                ax.plot([math.radians(a)] * 2, [r0, r1], color=COL[nm], lw=1.1)
            ins = [a for a in angs if a < 60 + 1e-9]
            ax.text(math.radians(-1), r0 + 0.41, f'{n}', color=FG, fontsize=9, ha='center', va='top')
            lines.append(f'shell {n}: {len(ins)} marks in 0°–60° (ends included), {len(K)} all round')
        ax.set_thetamin(-3); ax.set_thetamax(63); ax.set_rlim(0, 3.9)
        for b in (0, 60): ax.plot([math.radians(b)] * 2, [0.15, 3.9], color='#44444e', lw=0.5, ls=':')
        ax.text(0.5, -0.04, '\n'.join(lines), transform=ax.transAxes, ha='center', va='top', color=FG, fontsize=9); ax.set_facecolor(BG)
        ax.set_rticks([]); ax.set_thetagrids([0, 15, 30, 45, 60], color='#9a9aa5', fontsize=8)
        ax.grid(color='#33333d', lw=0.5); ax.spines['polar'].set_color('#55555f'); ax.spines['start'].set_color('#55555f'); ax.spines['end'].set_color('#55555f')
        ax.set_title(nm, color=COL[nm], fontsize=13, pad=4)
    plt.subplots_adjust(left=0.03, right=0.97, top=0.93, bottom=0.17, wspace=0.12)
    mark(fig); fig.savefig(f'{OUT}/FIG-dial-cube-icosahedron.png', dpi=170, facecolor=BG); plt.close(fig)
    return info
# ---------------- Figure 3: the half-shell law ----------------
def fig3():
    gl, gd = '#d9b45a', '#7a5f24'
    fig, axs = plt.subplots(1, 4, figsize=(12, 3.6), facecolor=BG)
    h = math.sqrt(3) / 2
    for n, ax in enumerate(axs):
        m = n + 1
        for i in range(m):
            for j in range(m - i):
                x0 = j + i / 2; y0 = i * h
                ax.add_patch(plt.Polygon([(x0, y0), (x0 + 1, y0), (x0 + 0.5, y0 + h)], fc=gl, ec=BG, lw=1.5))
                if j < m - i - 1:
                    ax.add_patch(plt.Polygon([(x0 + 1, y0), (x0 + 0.5, y0 + h), (x0 + 1.5, y0 + h)], fc=gd, ec=BG, lw=1.5))
        ax.set_xlim(-0.2, 4.2); ax.set_ylim(-1.2, 4 * h + 0.1); ax.set_aspect('equal'); ax.axis('off')
        to, ti = m * (m + 1) // 2, n * (n + 1) // 2
        ax.text(2, -0.6, f'n = {n}:  {to} + {ti} = {m * m}', color=FG, ha='center', fontsize=11)
    fig.text(0.5, 0.94, 'per body piece, whole shell n:  (n+1)(n+2)/2 pieces outward (light) + n(n+1)/2 turned inward (dark) = (n+1)²',
             color=FG, ha='center', fontsize=10)
    plt.subplots_adjust(left=0.01, right=0.99, top=0.88, bottom=0.02)
    mark(fig); fig.savefig(f'{OUT}/FIG-half-shell-law.png', dpi=170, facecolor=BG); plt.close(fig)
# ---------------- Figure 4: a(n)/n^2 against the limits ----------------
def fig4(terms):
    pi2 = math.pi ** 2
    spec = [('octahedron', [(36 / pi2, '36/π²', None)]), ('tetrahedron', [(261 / (8 * pi2), '261/(8π²), n ≡ 0, 1 (mod 3)', (0, 1)), (135 / (4 * pi2), '135/(4π²), n ≡ 2 (mod 3)', (2,))]),
            ('cube', [(144 / pi2, '144/π²', None)]), ('icosahedron', [(45 + 90 / pi2, '45 + 90/π²', None)]),
            ('dodecahedron', [(216 + 108 / pi2, '216 + 108/π² (proved in the companion paper)', None)])]
    spec = [spec[4], spec[3], spec[2], spec[1], spec[0]]   # D, I, C, T, O order
    fig, axs = plt.subplots(1, 5, figsize=(14, 3.9), facecolor=BG)
    for ax, (nm, lims) in zip(axs, spec):
        t = terms[nm]; ns = np.arange(1, len(t)); r = np.array([t[n] / n / n for n in ns])
        if nm == 'tetrahedron':
            for res, mk in [((0, 1), 'o'), ((2,), '^')]:
                sel = np.array([n % 3 in res for n in ns])
                ax.plot(ns[sel], r[sel], mk, ms=2.2, color=COL[nm] if res == (0, 1) else shade(COL[nm], 1.45), lw=0)
        else:
            ax.plot(ns, r, 'o', ms=2.2, color=COL[nm], lw=0)
        for val, lab, res in lims:
            c = '#e8e6df' if res != (2,) else '#b9b9c2'
            ax.axhline(val, color=c, lw=0.9, ls='--')
        lo = min(min(v for v, _, _ in lims), r[3:].min()); hi = r[3:].max()
        pad = (hi - lo) * 0.25; ax.set_ylim(lo - pad, hi + pad)
        ax.set_facecolor(BG); ax.tick_params(colors='#9a9aa5', labelsize=7.5)
        for s in ax.spines.values(): s.set_color('#55555f')
        ax.grid(color='#2a2a33', lw=0.5); ax.set_xlabel('whole shell n', color='#9a9aa5', fontsize=8)
        ax.set_title(nm, color=COL[nm], fontsize=11)
        ax.text(0.97, 0.95, '\n'.join('-- ' + lab for _, lab, _ in lims), transform=ax.transAxes, ha='right', va='top', color=FG, fontsize=6.6)
    axs[0].set_ylabel('a(n) / n²', color='#9a9aa5', fontsize=9)
    plt.subplots_adjust(left=0.04, right=0.995, top=0.9, bottom=0.14, wspace=0.28)
    mark(fig); fig.savefig(f'{OUT}/FIG-growth-limits.png', dpi=170, facecolor=BG); plt.close(fig)
# ======================================================================================================================
# Figures added 31 Dec 2026 (DICTO: such papers "need much more figs"): house style of the companion paper (fig_dod.py).
# ======================================================================================================================
from fractions import Fraction as Fr
from matplotlib.patches import Patch, Polygon as MPoly
from matplotlib.collections import PolyCollection
from matplotlib.path import Path as MPath
ROOT = os.path.abspath(os.path.join(SD, '..', '..', '..'))          # SD = studies/<study>/scripts
PAPER = os.path.join(ROOT, 'papers', '2026-12-24-heptahedra-counts')
DEFR = os.path.join(ROOT, 'studies', '2026-12-30-heptahedra-whole-shell-deficits', 'results')
DIM = '#9a9aa5'
NEU = ['#e8e6df', '#6fa8a0', '#c08a5a', '#8a8f99', '#d8c27a']     # neutral label palette (labels only, never a solid)
GL, GD = '#d9b45a', '#7a5f24'                                    # DICTO gold: pieces in general (no solid)
ORD = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
NB = dict(dodecahedron=60, icosahedron=20, cube=24, tetrahedron=4, octahedron=8)
SF = solids()
assert all(len(SF[nm]) == NB[nm] for nm in ORD) and all(np.allclose(T[0], 0) for nm in ORD for T in SF[nm])
def frames(nm): return [np.array(T[1:], float) for T in SF[nm]]
def save(fig, name): mark(fig); fig.savefig(f'{OUT}/{name}', dpi=170, facecolor=BG); plt.close(fig); print('wrote', name)
def ax3(fig, rect, lim, el, az, roll=0):
    ax = fig.add_axes(rect, projection='3d'); ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(el, az, roll); ax.set_axis_off(); ax.set_facecolor(BG); return ax
def lit(F, base):
    nv = np.cross(F[1] - F[0], F[2] - F[0]); nv /= np.linalg.norm(nv)
    return tuple(np.clip(np.array(base[:3]) * (0.62 + 0.38 * abs(np.dot(nv, LIGHT))), 0, 1))
def outline(nm):
    """Vertices, edges and outer cone triangles of the solid (floats, drawing only)."""
    P = np.unique(np.round(np.vstack(frames(nm)), 9), axis=0); R = np.linalg.norm(P, axis=1).max()
    V = [p for p in P if abs(np.linalg.norm(p) - R) < 1e-7]
    e = min(np.linalg.norm(a - b) for i, a in enumerate(V) for b in V[i + 1:])
    E = [(a, b) for i, a in enumerate(V) for b in V[i + 1:] if abs(np.linalg.norm(a - b) - e) < 1e-7]
    return V, E, [np.array(Tf) for Tf in frames(nm)], R
import functools
@functools.lru_cache(maxsize=None)
def tet_view():
    """A view that shows the tetrahedron as a triangle AND as a solid: one FACE on top (its corner down), seen from 40 degrees
    above, so the top face reads as a large triangle and two side faces (unequal, ratio 0.3 to 0.7) run down to the bottom
    corner. The view used before, (30, -20), looked straight down a corner axis: three equal faces, outline a triangle, and
    the build read as a flat triangle."""
    from mpl_toolkits.mplot3d import proj3d
    V, E, tri, R = outline('tetrahedron'); V = np.array(V); c = V.mean(0)
    up = c - V[int(np.argmin(V[:, 2]))]; up /= np.linalg.norm(up)   # a FACE on top (corner down)
    F = [np.array([V[j] for j in range(4) if j != i]) for i in range(4)]
    a1 = np.cross(up, [1.0, 0, 0] if abs(up[0]) < 0.9 else [0, 1.0, 0]); a1 /= np.linalg.norm(a1); a2 = np.cross(up, a1)
    best = None
    for t in np.radians(np.arange(0, 360, 1.0)):
        h = np.radians(40); d = np.sin(h) * up + np.cos(h) * (np.cos(t) * a1 + np.sin(t) * a2)
        front = []
        for Q in F:
            n = np.cross(Q[1] - Q[0], Q[2] - Q[0]); n = n if n @ (Q.mean(0) - c) > 0 else -n
            if n @ d > 1e-9: front.append(0.5 * abs(n @ d))
        if len(front) != 3: continue
        fs = sorted(front)
        if not 0.3 <= fs[0] / fs[1] <= 0.7: continue
        if best is None or sum(front) > best[0] + 1e-12: best = (sum(front), d)
    d = best[1]; el = math.degrees(math.asin(d[2])); az = math.degrees(math.atan2(d[1], d[0]))
    fig = plt.figure(); ax = fig.add_subplot(projection='3d'); ax.set_box_aspect((1, 1, 1)); res = None
    for roll in np.arange(-180, 180, 0.5):
        ax.view_init(el, az, roll); fig.canvas.draw(); M = ax.get_proj()
        x0, y0, _ = proj3d.proj_transform(*c, M); x1, y1, _ = proj3d.proj_transform(*(c + up), M)
        ang = abs(math.atan2(x1 - x0, y1 - y0))
        if res is None or ang < res[0]: res = (ang, roll)
    plt.close(fig)
    return el, az, res[1]
NE = dict(dodecahedron=30, icosahedron=30, cube=12, tetrahedron=6, octahedron=12)
for nm in ORD: assert len(outline(nm)[1]) == NE[nm]
def shell_polys(nm, n, out_col, in_col, cones=None, alpha=1.0):
    polys, cols = [], []
    for ci, Tf in enumerate(frames(nm)):
        if cones is not None and ci not in cones: continue
        for kind, c in shell_pieces(n):
            for F in faces_world(Tf, kind, c):
                polys.append(F); cols.append(lit(F, out_col if kind == 'H' else in_col) + (alpha,))
    return polys, cols
def view_dir(el, az):
    e, a = math.radians(el), math.radians(az); return np.array([math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)])
# ---------------- exact integer helpers (totients and the formulas of Theorem 1, as counts_check_exact.py) ----------------
LP = 4 * 210 + 10
PHI = list(range(LP + 1))
for p_ in range(2, LP + 1):
    if PHI[p_] == p_:
        for k_ in range(p_, LP + 1, p_): PHI[k_] -= PHI[k_] // p_
def Sphi(lo, hi, cond=lambda m: True): return sum(PHI[m] for m in range(max(lo, 1), hi + 1) if cond(m))
def qm(m): return sum(1 for r in range(1, m // 4 + 1) if math.gcd(r, m) == 1)
def Psi(n): return Sphi(2, n + 1) + Sphi(n + 2, 2 * n + 3, lambda m: m % 2)
def fO(n): return 4 * (1 + Psi(n))
def fT(n): return 3 * (1 + Psi(n) + Sphi(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 in (0, 4)))
def fC(n): return 6 * (1 + Sphi(2, 2 * n + 3) + 2 * sum(qm(m) for m in range(2 * n + 5, 4 * n + 6) if m % 2))
def fI(n):
    if n == 0: return 50
    return 10 * (9 * n * n // 2 + 2 * n + 4 - 2 * (n % 3 == 0) + Sphi(3, n + 1) + Sphi(n + 2, 2 * n + 3, lambda m: m % 2))
def FD(n):
    if n == 0: return 162
    return 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
assert [Psi(n) for n in range(10)] == [2, 7, 13, 21, 31, 45, 53, 73, 91, 107]
# ---------------- bodies: the piece and the five bodies ----------------
def fig_bodies():
    fig = plt.figure(figsize=(12, 6.9), facecolor=BG)
    red = COL['tetrahedron']
    Tf = frames('tetrahedron')[0]; O = np.zeros(3); Pts = [O, *Tf]
    ctr = np.mean(Pts, 0)
    cf = Tf.mean(0); vd = 0.55 * cf / np.linalg.norm(cf) + np.cross(cf, Tf[0] - Tf[1]) / np.linalg.norm(np.cross(cf, Tf[0] - Tf[1])); vd /= np.linalg.norm(vd)
    ax = ax3(fig, [0.0, 0.04, 0.40, 0.86], 1.0, math.degrees(math.asin(vd[2])), math.degrees(math.atan2(vd[1], vd[0])))
    cut_ = [Pts[0]] + [2 / 3 * Pts[x] + 1 / 3 * Pts[y] for x in (1, 2, 3) for y in range(4) if y != x]
    assert len(np.unique(np.round(cut_, 9), axis=0)) == 10
    pp = faces_world(Tf, 'H', (0, 0, 0)); assert len(pp) == 7
    polys, cols = [], []
    for x in (1, 2, 3):   # the three corners cut off, see-through
        cc = [Pts[x]] + [2 / 3 * Pts[x] + 1 / 3 * Pts[y] for y in range(4) if y != x]
        for tri in ([0, 1, 2], [0, 1, 3], [0, 2, 3], [1, 2, 3]): polys.append(np.array([cc[i] for i in tri])); cols.append((*shade(red, 1.55), 0.20))
    polys += pp; cols += [lit(F, shade(red, 1.0)) + (1.0,) for F in pp]
    s = 1.0 / max(np.linalg.norm(p - ctr) for p in Pts)
    ax.add_collection3d(Poly3DCollection([(p - ctr) * s for p in polys], facecolors=cols, edgecolors=(0.95, 0.85, 0.82, 0.8), linewidths=0.6))
    cc = (np.array(cut_) - ctr) * s
    ax.scatter(cc[:, 0], cc[:, 1], cc[:, 2], color=FG, s=14, depthshade=False)
    for lab, X in zip(['O', 'T₁', 'T₂', 'T₃'], Pts):
        Y = (X - ctr) * s * 1.16; ax.text(*Y, lab, color=FG, fontsize=13, ha='center', va='center')
    ax.set_title('the piece H(T): the centre tetrahedron (O, T₁, T₂, T₃)\nwith T₁, T₂, T₃ cut off at a third of each edge (glass);\nits ten corners (dots); here a piece of the tetrahedron build', color=FG, fontsize=10.5)
    pos = [[0.40, 0.47, 0.20, 0.45], [0.60, 0.47, 0.20, 0.45], [0.80, 0.47, 0.20, 0.45], [0.50, 0.02, 0.20, 0.45], [0.70, 0.02, 0.20, 0.45]]
    for nm, rect in zip(ORD, pos):
        V, E, tri, R = outline(nm)
        ax = ax3(fig, rect, R * 0.80, *(tet_view() if nm == 'tetrahedron' else (18, 28)))
        polys = [t for t in tri]; cols = [(*shade(COL[nm], 1.5), 0.10)] * len(tri)
        for Tf in frames(nm):
            for F in faces_world(Tf, 'H', (0, 0, 0)): polys.append(F); cols.append(lit(F, shade(COL[nm], 1.0)) + (1.0,))
        ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.1, 0.1, 0.12, 0.6), linewidths=0.3))
        ax.add_collection3d(Line3DCollection(E, colors=[shade(COL[nm], 1.6)], linewidths=0.8, alpha=0.85))
        ax.set_title(f'{nm}: {NB[nm]} pieces', color=COL[nm], fontsize=10.5, y=0.97)
    fig.text(0.70, 0.955, 'whole shell 0, the body of each build (solid see-through)', color=FG, fontsize=10.5, ha='center')
    save(fig, 'FIG-piece-and-bodies.png')
# ---------------- whole shells 1..3 of four builds ----------------
def fig_shells():
    rows = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron']
    fig = plt.figure(figsize=(12, 14.6), facecolor=BG)
    h = 0.92 / 4
    for r, nm in enumerate(rows):
        N = NB[nm]
        ext = max(np.linalg.norm(p) for Tf in frames(nm) for kind, c in shell_pieces(3) for F in faces_world(Tf, kind, c) for p in F)
        for n in (1, 2, 3):
            ax = ax3(fig, [0.09 + (n - 1) * 0.305, 0.04 + (3 - r) * h, 0.30, h * 0.94], ext * 0.74, *(tet_view() if nm == 'tetrahedron' else (18, 28)))
            polys, cols = shell_polys(nm, n, shade(COL[nm], 1.0), shade(COL[nm], 0.52))
            ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.08, 0.08, 0.1, 0.9), linewidths=0.22))
            nh, nw = N * (n + 1) * (n + 2) // 2, N * n * (n + 1) // 2
            assert nh + nw == N * (n + 1) ** 2 == N * len(shell_pieces(n)) and len(polys) == 7 * N * (n + 1) ** 2
            ax.set_title(f'whole shell {n}: {nh} outward + {nw} turned = {nh + nw}', color=FG, fontsize=9.5, y=1.03)
        fig.text(0.01, 0.04 + (3 - r) * h + h / 2, f'{nm}\n{N} cones', color=COL[nm], fontsize=11, va='center')
    fig.legend(handles=[Patch(color=shade(NEU[3], 1.25), label='light shade of the solid: pieces moved outward (shell n)'),
                        Patch(color=shade(NEU[3], 0.55), label='dark shade: pieces turned, filling the windows')],
               loc='lower center', ncol=2, frameon=False, labelcolor=FG, fontsize=10)
    save(fig, 'FIG-whole-shells-DICT.png')
# ---------------- Proposition 1: the corner triples of whole shell n in one cone ----------------
def shell_triples(n):
    return {t for kind, c in shell_pieces(n) for t in piece_triples(kind, c)}
def families(n):
    def trip(L): return [(a, b, L - a - b) for a in range(L + 1) for b in range(L + 1 - a)]
    ev = lambda t: all(x % 2 == 0 for x in t); odd1 = lambda t: sum(x % 2 for x in t) == 1
    evs = lambda t: [x for x in t if x % 2 == 0]
    return {'E0': [t for t in trip(2 * n) if ev(t)], 'O1': [t for t in trip(2 * n + 1) if odd1(t) and max(evs(t)) >= 2],
            'E1': [t for t in trip(2 * n + 2) if ev(t)], 'O3': [t for t in trip(2 * n + 3) if odd1(t) and max(evs(t)) > 0],
            'E2': [t for t in trip(2 * n + 4) if ev(t) and min(t) >= 2]}
def fig_triples(n=2):
    for m in range(1, 9):   # Proposition 1 for whole shells 1..8: the corner set is exactly the five families
        fam = families(m); S = shell_triples(m); U = set().union(*map(set, fam.values()))
        assert S == U and sum(len(v) for v in fam.values()) == len(S) == (9 * m * m + 33 * m + 20) // 2
        C2 = lambda k: k * (k - 1) // 2
        assert [len(fam[k]) for k in ('E0', 'E1', 'O3', 'O1', 'E2')] == [C2(m + 2), C2(m + 3), 3 * (C2(m + 3) - 1), 3 * (C2(m + 2) - 1), C2(m + 1)]
    fam = families(n)
    win = {t for kind, c in shell_pieces(n) if kind == 'W' for t in piece_triples(kind, c)}
    mov = {t for kind, c in shell_pieces(n) if kind == 'H' for t in piece_triples(kind, c)}
    assert set(fam['E2']) <= win - mov and set(fam['O1']) <= win - mov and not (set(fam['E2']) | set(fam['O1'])) & mov
    order = ['E0', 'O1', 'E1', 'O3', 'E2']
    FC = dict(E0=NEU[0], O1=NEU[2], E1=NEU[3], O3=NEU[1], E2=NEU[4])
    names = dict(E0='(E0) all even', O1='(O1) one odd, an even ≥ 2', E1='(E1) all even', O3='(O3) one odd, evens not both 0', E2='(E2) all even, all ≥ 2')
    fig = plt.figure(figsize=(12, 6.0), facecolor=BG)
    Tf = np.eye(3) * 1.0
    ax = ax3(fig, [0.0, 0.0, 0.40, 0.92], 1.25, 22, 35)
    polys, cols = [], []
    for kind, c in shell_pieces(n):
        for F in faces_world(Tf, kind, c): polys.append(F - np.array([1, 1, 1]) * 0.7); cols.append(lit(F, shade(GL, 1.0) if kind == 'H' else shade(GD, 1.0)) + (0.30,))
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.85, 0.78, 0.6, 0.35), linewidths=0.4))
    for k in order:
        P = np.array([np.array(t, float) / 3 - 0.7 for t in fam[k]])
        ax.scatter(P[:, 0], P[:, 1], P[:, 2], color=FC[k], s=16, depthshade=False, edgecolors=BG, linewidths=0.3)
    ax.set_title(f'whole shell {n} in one cone (pieces as glass:\nlight moved, dark turned) and its {len(shell_triples(n))} corners', color=FG, fontsize=10.5)
    h = math.sqrt(3) / 2
    def bxy(t): L = sum(t); return (t[1] + t[2] / 2) / L, t[2] * h / L
    for k, f in enumerate(order):
        L = {'E0': 2 * n, 'O1': 2 * n + 1, 'E1': 2 * n + 2, 'O3': 2 * n + 3, 'E2': 2 * n + 4}[f]
        a2 = fig.add_axes([0.40 + (k % 3) * 0.20, 0.50 - (k // 3) * 0.46, 0.19, 0.40]); a2.set_facecolor(BG)
        a2.add_patch(MPoly([(0, 0), (1, 0), (0.5, h)], closed=True, fc=(*shade(GL, 0.45), 0.35), ec=GL, lw=0.9))
        for a in range(L + 1):
            for b in range(L + 1 - a):
                x, y = bxy((a, b, L - a - b)); a2.plot(x, y, '.', color='#3a3a46', ms=2.2)
        for t in fam[f]:
            x, y = bxy(t); a2.plot(x, y, 'o', color=FC[f], ms=5.2)
        a2.text(-0.04, -0.06, 'T₁', color=FG, fontsize=8.5, ha='right'); a2.text(1.04, -0.06, 'T₂', color=FG, fontsize=8.5); a2.text(0.5, h + 0.03, 'T₃', color=FG, fontsize=8.5, ha='center')
        a2.set_xlim(-0.12, 1.12); a2.set_ylim(-0.12, h + 0.12); a2.set_aspect('equal'); a2.axis('off')
        src = 'from turned pieces only' if f in ('E2', 'O1') else 'all from moved pieces'
        a2.set_title(f'level {L}: {names[f]}\n{len(fam[f])} triples ({src})', color=FG, fontsize=8.8)
    tot = (9 * n * n + 33 * n + 20) // 2
    fig.text(0.81, 0.27, f'3X = αT₁ + βT₂ + γT₃,\nlevel α + β + γ;\none triangle per level,\ndot = triple of whole shell {n}\n(small dark dots:\nthe other triples of that level).\n\n' +
             ' + '.join(str(len(fam[f])) for f in order) + f' = {tot}\n= (9n² + 33n + 20)/2', color=FG, fontsize=10, va='center')
    save(fig, 'FIG-corner-triples.png')
    return {f: len(fam[f]) for f in order}
# ---------------- Theorem 1: computed terms against the formulas, with the controls ----------------
def fig_formulas(terms):
    spec = [('icosahedron', fI, ('constant 4 changed to 5', lambda n: fI(n) + 10 * (n > 0)), 100),
            ('cube', fC, ('q(m) + 1 in place of q(m)', lambda n: 6 * (1 + Sphi(2, 2 * n + 3) + 2 * sum(qm(m) + 1 for m in range(2 * n + 5, 4 * n + 6) if m % 2))), 121),
            ('tetrahedron', fT, ('without the class 2n + 4 (mod 6)', lambda n: 3 * (1 + Psi(n) + Sphi(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 == 0))), 197),
            ('octahedron', fO, ('even sum to n + 2', lambda n: 4 * (1 + Sphi(2, n + 2, lambda m: m % 2 == 0) + Sphi(3, 2 * n + 3, lambda m: m % 2))), 101)]
    fig, axs = plt.subplots(2, 4, figsize=(12, 6.0), facecolor=BG, gridspec_kw=dict(height_ratios=[1.5, 1]))
    out = {}
    for k, (nm, f, (clab, cf), cbad) in enumerate(spec):
        t = terms[nm]; ns = np.arange(len(t)); fv = [f(n) for n in ns]; cv = [cf(n) for n in ns]
        eq = sum(1 for a_, b_ in zip(t, fv) if a_ == b_); bad = sum(1 for a_, b_ in zip(t, cv) if a_ != b_)
        assert eq == len(t) and bad == cbad, (nm, eq, len(t), bad)
        ax = axs[0, k]
        ax.plot(ns, fv, '-', color=FG, lw=0.8, label='formula of Theorem 1')
        ax.plot(ns, t, 'o', color=COL[nm], ms=2.0, label='computed terms')
        ax.set_title(f'{nm}: {eq} of {len(t)} equal', color=COL[nm], fontsize=10.5)
        ax.legend(frameon=False, labelcolor=FG, fontsize=7.5, loc='upper left')
        ax2 = axs[1, k]
        ax2.plot(ns, np.array(cv) - np.array(t), 'o', color=NEU[3], ms=1.6, label=f'control: {clab}\n({bad} of {len(t)} differ)')
        ax2.plot(ns, np.array(fv) - np.array(t), 'o', color=COL[nm], ms=1.6, label='formula − term = 0 at every n')
        lim = max(abs(np.array(cv) - np.array(t)).max(), 1) * 1.35; ax2.set_ylim(-lim, lim)
        ax2.legend(frameon=False, labelcolor=FG, fontsize=6.6, loc='lower left')
        for a_ in (ax, ax2):
            a_.set_facecolor(BG); a_.tick_params(colors=DIM, labelsize=7.5); [s_.set_color('#55555f') for s_ in a_.spines.values()]; a_.grid(color='#2a2a33', lw=0.5)
        ax2.set_xlabel('whole shell n', color=DIM, fontsize=8.5)
        out[nm] = (eq, bad)
    axs[0, 0].set_ylabel('a(n)', color=DIM, fontsize=9); axs[1, 0].set_ylabel('difference', color=DIM, fontsize=9)
    plt.subplots_adjust(left=0.06, right=0.99, top=0.94, bottom=0.08, wspace=0.28, hspace=0.18)
    save(fig, 'FIG-terms-and-formulas.png')
    return out
# ---------------- Lemma 3 and the octahedron, exact integers ----------------
def oct_dirs(n):
    D = set()
    for sx in (1, -1):
        for sy in (1, -1):
            for sz in (1, -1):
                for t in shell_triples(n) if n >= 1 else {tuple(o) for o in OFFS}:
                    y, z = sy * t[1], sz * t[2]
                    if (y, z) == (0, 0): continue
                    g = math.gcd(abs(y), abs(z)); D.add((y // g, z // g))
    return D
def fig_lemma3(terms, n=3):
    for m in range(0, 13): assert len(oct_dirs(m)) == terms['octahedron'][m] == fO(m)
    D = oct_dirs(n)
    quad = [{d for d in D if d[0] * sy > 0 and d[1] * sz > 0} for sy in (1, -1) for sz in (1, -1)]
    bnd = [d for d in D if d[0] == 0 or d[1] == 0]
    assert all(len(q) == Psi(n) for q in quad) and len(bnd) == 4 and len(D) == 4 * (1 + Psi(n))
    def present(p, q): m = p + q; return m <= n + 1 or (m % 2 == 1 and m <= 2 * n + 3)
    Q1 = {(p, q) for p, q in quad[0]}
    allp = {(p, q) for p in range(1, 2 * n + 3) for q in range(1, 2 * n + 3) if math.gcd(p, q) == 1 and present(p, q)}
    assert Q1 == allp
    fig, axs = plt.subplots(1, 2, figsize=(12, 5.7), facecolor=BG, gridspec_kw=dict(width_ratios=[1, 1.05]))
    ax = axs[0]; M = 2 * n + 4
    for p in range(1, M):
        for q in range(1, M):
            if p + q > M: continue
            if math.gcd(p, q) > 1: ax.plot(p, q, '.', color='#3a3a46', ms=4); continue
            m = p + q
            if m <= n + 1: ax.plot(p, q, 'o', color=NEU[1], ms=8)
            elif m % 2 and m <= 2 * n + 3: ax.plot(p, q, 'o', color=NEU[2], ms=8)
            else: ax.plot(p, q, 'o', mfc='none', mec=DIM, ms=7)
    for m, lab in [(n + 1, f'p + q = n + 1 = {n + 1}'), (2 * n + 3, f'p + q = 2n + 3 = {2 * n + 3}')]:
        ax.plot([0.5, m - 0.5], [m - 0.5, 0.5], color=DIM, lw=0.7, ls='--')
        ax.text(0.6, m - 0.25, lab, color=DIM, fontsize=8.5, rotation=-45, ha='left', va='bottom', rotation_mode='anchor')
    ax.set_xlim(0, M + 0.5); ax.set_ylim(0, M + 0.5); ax.set_aspect('equal'); ax.set_facecolor(BG)
    ax.tick_params(colors=DIM, labelsize=8); [s_.set_color('#55555f') for s_ in ax.spines.values()]
    ax.set_xlabel('p (β in lowest terms)', color=DIM, fontsize=9); ax.set_ylabel('q (γ in lowest terms)', color=DIM, fontsize=9)
    n1 = sum(1 for p, q in Q1 if p + q <= n + 1); n2 = len(Q1) - n1
    ax.set_title(f'Lemma 3, whole shell {n}: reduced pairs (p, q)\n{n1} + {n2} = Ψ({n}) = {Psi(n)} present', color=FG, fontsize=10.5)
    ax.legend(handles=[plt.Line2D([], [], marker='o', ls='', color=NEU[1], label='present: p + q ≤ n + 1'),
                       plt.Line2D([], [], marker='o', ls='', color=NEU[2], label='present: p + q odd, ≤ 2n + 3'),
                       plt.Line2D([], [], marker='o', ls='', mfc='none', mec=DIM, label='reduced, not present'),
                       plt.Line2D([], [], marker='.', ls='', color='#3a3a46', label='not reduced')], loc='upper right', frameon=False, labelcolor=FG, fontsize=8.5)
    ax = axs[1]; ax.set_facecolor(BG)
    ax.add_patch(MPoly([(1, 0), (0, 1), (-1, 0), (0, -1)], closed=True, fc=(*shade(COL['octahedron'], 1.0), 0.13), ec=COL['octahedron'], lw=1.2))
    for (y, z) in D:
        L = math.hypot(y, z); u = (y / L, z / L)
        if y == 0 or z == 0: col, lw = FG, 1.6
        else: col, lw = (NEU[1] if abs(y) + abs(z) <= n + 1 else NEU[2]), 0.9
        ax.plot([0, 1.08 * u[0]], [0, 1.08 * u[1]], color=col, lw=lw)
    ax.plot(0, 0, 'o', color=FG, ms=4)
    ax.set_xlim(-1.2, 1.2); ax.set_ylim(-1.2, 1.2); ax.set_aspect('equal'); ax.axis('off')
    ax.set_title(f'octahedron (yellow, see-through), whole shell {n}, seen along the axis:\n4 quadrants × Ψ({n}) + 4 boundary rays (white) = 4(1 + {Psi(n)}) = {len(D)} directions', color=FG, fontsize=10.5)
    plt.subplots_adjust(left=0.06, right=0.99, top=0.88, bottom=0.09, wspace=0.08)
    save(fig, 'FIG-lemma3-octahedron.png')
    return len(D)
# ---------------- how the formulas of the tetrahedron and the icosahedron are made up ----------------
def fig_parts(terms, nmax=30):
    fig, axs = plt.subplots(1, 2, figsize=(12, 4.6), facecolor=BG)
    ns = np.arange(0, nmax + 1)
    base = np.array([3 * (1 + Psi(n)) for n in ns])
    mov = np.array([3 * Sphi(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 == 0) for n in ns])
    win = np.array([3 * Sphi(n + 2, 2 * n, lambda m: m % 2 == 0 and (m - 2 * n) % 6 == 4) for n in ns])
    assert all(base + mov + win == np.array(terms['tetrahedron'][:nmax + 1]))
    first_win = next(n for n in ns if win[n] > 0); assert first_win == 4 and terms['tetrahedron'][4] == 114
    ax = axs[0]
    ax.bar(ns, base, color=NEU[3], width=0.8, label='3(1 + Ψ(n)): the three cones at A')
    ax.bar(ns, mov, bottom=base, color=NEU[1], width=0.8, label='3Σφ, m ≡ 2n (mod 6): moved pieces, fourth cone')
    ax.bar(ns, win, bottom=base + mov, color=NEU[2], width=0.8, label='3Σφ, m ≡ 2n + 4 (mod 6): turned window pieces')
    ax.plot(ns, terms['tetrahedron'][:nmax + 1], 'o', color=COL['tetrahedron'], ms=3, label='a(n), computed')
    ax.set_title('tetrahedron, Theorem 1(b)', color=COL['tetrahedron'], fontsize=10.5)
    ns1 = np.arange(1, nmax + 1)
    z0 = np.array([10 for n in ns1]); wall = np.array([10 * (6 * n + 1 - 2 * (n % 3 == 0)) for n in ns1])
    tot = np.array([10 * (Sphi(3, n + 1) + Sphi(n + 2, 2 * n + 3, lambda m: m % 2)) for n in ns1])
    pos = np.array([10 * ((9 * n * n - 3 * n + 2) // 2 - (5 * n - 1) // 2) for n in ns1])
    assert all((9 * n * n - 3 * n + 2) % 2 == 0 for n in ns1)
    assert all(z0 + wall + tot + pos == np.array(terms['icosahedron'][1:nmax + 1])) and all(z0 + wall + tot + pos == np.array([fI(n) for n in ns1]))
    ax = axs[1]; b = np.zeros(len(ns1))
    for v, c, lab in [(z0 + wall, NEU[3], '10(1 + 6n + 1 − 2[3 | n]): slope 0 and the wall pairs'), (tot, NEU[1], '10(Σφ[3..n+1] + Σφ[n+2..2n+3 | m odd]): the totient part'),
                      (pos, NEU[2], '10((9n² − 3n + 2)/2 − ⌊(5n − 1)/2⌋): positive triples')]:
        ax.bar(ns1, v, bottom=b, color=c, width=0.8, label=lab); b = b + v
    ax.plot(ns1, terms['icosahedron'][1:nmax + 1], 'o', color=COL['icosahedron'], ms=3, label='a(n), computed')
    ax.set_title('icosahedron, Theorem 1(d), n ≥ 1', color=COL['icosahedron'], fontsize=10.5)
    for ax in axs:
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=8); [s_.set_color('#55555f') for s_ in ax.spines.values()]
        ax.grid(color='#2a2a33', lw=0.5, axis='y'); ax.set_xlabel('whole shell n', color=DIM, fontsize=9)
        ax.legend(frameon=False, labelcolor=FG, fontsize=7.6, loc='upper left')
    plt.subplots_adjust(left=0.06, right=0.99, top=0.92, bottom=0.12, wspace=0.16)
    save(fig, 'FIG-formula-parts.png')
    return int(win.sum())
# ---------------- Theorem 3: the dodecahedron and its bound ----------------
def fig_dod_bound(terms):
    t = terms['dodecahedron']; ns = np.arange(len(t)); F = [FD(n) for n in ns]; X = [F[n] - t[n] for n in ns]
    assert len(t) == 81 and X[:7] == [0, 36, 72, 132, 204, 180, 348] and all(x > 0 for x in X[1:]) and X[0] == 0
    fig, axs = plt.subplots(1, 2, figsize=(12, 4.3), facecolor=BG)
    ax = axs[0]
    ax.plot(ns[1:], [F[n] / n / n for n in ns[1:]], '-', color=FG, lw=0.9, label='F(n)/n², the bound of Theorem 3')
    ax.plot(ns[1:], [t[n] / n / n for n in ns[1:]], 'o', color=COL['dodecahedron'], ms=2.4, label='a(n)/n², computed')
    ax.axhline(216 + 108 / math.pi ** 2, color=DIM, lw=0.8, ls='--', label='216 + 108/π², the limit [3]')
    ax.set_ylim(215, 300); ax.set_title('a(n) ≤ F(n), whole shells 1 to 80', color=COL['dodecahedron'], fontsize=10.5)
    ax = axs[1]
    ax.plot(ns, X, 'o', color=COL['dodecahedron'], ms=2.4, label='X(n) = F(n) − a(n)')
    ax.set_title('X(n): directions of different cones that fall together', color=COL['dodecahedron'], fontsize=10.5)
    for ax in axs:
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=8); [s_.set_color('#55555f') for s_ in ax.spines.values()]
        ax.grid(color='#2a2a33', lw=0.5); ax.set_xlabel('whole shell n', color=DIM, fontsize=9)
        ax.legend(frameon=False, labelcolor=FG, fontsize=8, loc='upper right' if ax is axs[0] else 'upper left')
    plt.subplots_adjust(left=0.06, right=0.99, top=0.91, bottom=0.13, wspace=0.18)
    save(fig, 'FIG-dodecahedron-bound.png')
    return X[:7], max(X)
# ---------------- Theorem 4: the gnomon, cut open (tetrahedron) ----------------
G = json.load(open(os.path.join(PAPER, 'results', 'gnomon_whole.json')))
def grow(nm, n): return next(r for r in G[nm]['rows'] if r['n'] == n)
def thm4(N, n): return (N * (9 * n * n + 15 * n + 7) // 2 + 4 if n >= 1 else 3 * N + N // 2 + 2 + 1, 2 * N * (6 * n * n + 9 * n + 4) + 2, N * (14 * n * n + 22 * n + 11) // 2)
def thm5(N, n): return (N * (8 * n ** 3 + 51 * n * n + 85 * n + 42) // 12 + 2 * n + 3, N * (10 * n ** 3 + 51 * n * n + 73 * n + 32) // 4 + 2 * n + 2, N * (13 * n ** 3 + 51 * n * n + 71 * n + 33) // 6)
for nm in ORD:
    N = NB[nm]; assert G[nm]['c'] == N and G[nm]['r'] == N // 2 + 2
    for r in G[nm]['rows']:
        n, s, f = r['n'], r['shell'], r['figure']
        assert (s['V'], s['E'], s['F']) == thm4(N, n) and s['pieces'] == N * (n + 1) ** 2 and s['chi'] == (2 if n else 1)
        assert s['cV'] - s['cE'] + s['cF'] - s['pieces'] == s['chi'] and s['V'] - s['E'] + s['F'] - s['pieces'] == (2 - 3 * N * n * (n + 1) // 2 if n else 1)
        assert (f['V'], f['E'], f['F']) == thm5(N, n) and f['pieces'] == N * (n + 1) * (n + 2) * (2 * n + 3) // 6 and f['chi'] == 1
        assert f['cV'] - f['cE'] + f['cF'] - f['pieces'] == 1
def fig_gnomon(nm='tetrahedron'):
    N = NB[nm]; el, az = 20, 40; d = view_dir(el, az)
    cones = frames(nm); far = int(np.argmax([np.dot(Tf.sum(0), d) for Tf in cones])); keep = set(range(N)) - {far}
    fig = plt.figure(figsize=(12, 5.6), facecolor=BG)
    ext = max(np.linalg.norm(p) for Tf in cones for kind, c in shell_pieces(3) for F in faces_world(Tf, kind, c) for p in F)
    info = []
    for k, n in enumerate((1, 2, 3)):
        ax = ax3(fig, [k * 0.333, 0.23, 0.333, 0.66], ext * 0.56, el, az)
        polys, cols = shell_polys(nm, n, shade(COL[nm], 1.0), shade(COL[nm], 0.52), cones=keep)
        for j in range(n):
            p2, c2 = shell_polys(nm, j, shade(COL[nm], 1.5), shade(COL[nm], 1.5), cones=keep, alpha=0.16); polys += p2; cols += c2
        ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.1, 0.08, 0.08, 0.55), linewidths=0.25))
        s, f0 = grow(nm, n)['shell'], grow(nm, n - 1)['figure']
        ax.set_title(f'filled build of depth {n} = depth {n - 1} (glass)\n+ whole shell {n} (solid)', color=FG, fontsize=11.5)
        txt = (f"whole shell {n}: {s['pieces']} pieces,\n{s['V']} corners, {s['E']} edges, {s['F']} faces;\nrefined: "
               f"{s['cV']} − {s['cE']} + {s['cF']} − {s['pieces']} = 2\n(build of depth {n - 1}: Euler characteristic {f0['chi']})")
        fig.text(k * 0.333 + 0.1665, 0.205, txt, color=FG, fontsize=11, ha='center', va='top', linespacing=1.4)
        info.append((s['V'], s['E'], s['F'], s['cV'], s['cE'], s['cF']))
    save(fig, 'FIG-gnomon-tetrahedron.png')
    return info
# ---------------- Theorems 4 and 5 as one picture: every solid on one curve ----------------
def fig_collapse():
    MS = dict(dodecahedron=8.5, icosahedron=6.6, cube=4.9, tetrahedron=3.3, octahedron=1.8)
    fig, axs = plt.subplots(2, 4, figsize=(12, 6.4), facecolor=BG)
    rowspec = [('shell', [('corners', lambda N, n, r: Fr(r['V'] - 4, N), lambda n: Fr(9 * n * n + 15 * n + 7, 2), '(corners − 4)/N', '(9n² + 15n + 7)/2', 1),
                          ('edges', lambda N, n, r: Fr(r['E'] - 2, 2 * N), lambda n: Fr(6 * n * n + 9 * n + 4), '(edges − 2)/(2N)', '6n² + 9n + 4', 0),
                          ('faces', lambda N, n, r: Fr(r['F'], N), lambda n: Fr(14 * n * n + 22 * n + 11, 2), 'faces/N', '(14n² + 22n + 11)/2', 0)]),
               ('figure', [('corners', lambda N, n, r: Fr(r['V'] - 2 * n - 3, N), lambda n: Fr(8 * n ** 3 + 51 * n * n + 85 * n + 42, 12), '(corners − 2n − 3)/N', '(8n³ + 51n² + 85n + 42)/12', 0),
                           ('edges', lambda N, n, r: Fr(r['E'] - 2 * n - 2, N), lambda n: Fr(10 * n ** 3 + 51 * n * n + 73 * n + 32, 4), '(edges − 2n − 2)/N', '(10n³ + 51n² + 73n + 32)/4', 0),
                           ('faces', lambda N, n, r: Fr(r['F'], N), lambda n: Fr(13 * n ** 3 + 51 * n * n + 71 * n + 33, 6), 'faces/N', '(13n³ + 51n² + 71n + 33)/6', 0)])]
    npts = 0
    for row, (key, cols_) in enumerate(rowspec):
        for c, (nm_c, yv, curve, ylab, clab, n0) in enumerate(cols_):
            ax = axs[row, c]; nmax = max(r['n'] for nm in ORD for r in G[nm]['rows'])
            xs = np.linspace(n0, nmax, 200)
            ax.plot(xs, [eval_curve(curve, x) for x in xs], '-', color=FG, lw=0.8, label=clab)
            for nm in ORD:
                N = NB[nm]; P = [(r['n'], yv(N, r['n'], r[key])) for r in G[nm]['rows'] if r['n'] >= n0]
                assert all(y == curve(n) for n, y in P); npts += len(P)
                ax.plot([n for n, _ in P], [float(y) for _, y in P], 'o', ms=MS[nm], mfc='none' if nm != 'octahedron' else COL[nm], mec=COL[nm], mew=0.9, ls='')
            ax.set_title(('whole shell n: ' if row == 0 else 'filled build of depth n: ') + nm_c, color=FG, fontsize=9.5)
            ax.set_ylabel(ylab, color=DIM, fontsize=8); ax.legend(frameon=False, labelcolor=FG, fontsize=7.4, loc='upper left')
        ax = axs[row, 3]
        for nm in ORD:
            P = [(r['n'], r[key]['cV'] - r[key]['cE'] + r[key]['cF'] - r[key]['pieces']) for r in G[nm]['rows']]
            ax.plot([n for n, _ in P], [x for _, x in P], 'o', ms=MS[nm], mfc='none' if nm != 'octahedron' else COL[nm], mec=COL[nm], mew=0.9, ls='')
        ax.set_ylim(-0.2, 3.2); ax.set_yticks([0, 1, 2, 3])
        ax.set_title(('whole shell n' if row == 0 else 'filled build') + ': Euler characteristic', color=FG, fontsize=9.5)
    for ax in axs.ravel():
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=7.5); [s_.set_color('#55555f') for s_ in ax.spines.values()]
        ax.grid(color='#2a2a33', lw=0.5); ax.set_xlabel('n', color=DIM, fontsize=8)
    fig.legend(handles=[plt.Line2D([], [], marker='o', ls='', ms=MS[nm] * 0.9, mfc='none' if nm != 'octahedron' else COL[nm], mec=COL[nm], label=nm) for nm in ORD],
               loc='lower center', ncol=5, frameon=False, labelcolor=FG, fontsize=9)
    plt.subplots_adjust(left=0.06, right=0.99, top=0.95, bottom=0.13, wspace=0.32, hspace=0.36)
    save(fig, 'FIG-shell-counts-one-curve.png')
    return npts
def eval_curve(curve, x):
    # the curves are polynomials; evaluate at float x through Fraction coefficients: interpolate on 0..3
    n0 = [Fr(k) for k in range(4)]; y0 = [curve(int(k)) for k in n0]
    tot = 0.0
    for i in range(4):
        li = 1.0
        for j in range(4):
            if j != i: li *= (x - float(n0[j])) / float(n0[i] - n0[j])
        tot += float(y0[i]) * li
    return tot
# ---------------- Proposition 3: distances ----------------
def bfile(nm):
    out = []
    for l in open(os.path.join(PAPER, 'data', f'b-whole-shell-distances-{nm}.txt')):
        if l.strip() and not l.startswith('#'): a_, b_ = l.split(); assert int(a_) == len(out); out.append(int(b_))
    return out
def fig_distances():
    Dd = {nm: bfile(nm) for nm in ORD}
    assert [len(Dd[nm]) for nm in ORD] == [81, 101, 121, 201, 201]
    assert Dd['tetrahedron'][:16] == [3, 6, 14, 16, 29, 29, 47, 48, 77, 69, 102, 95, 131, 125, 184, 158]
    T, I = Dd['tetrahedron'], Dd['icosahedron']
    assert all(T[n] == I[n] for n in range(0, 101, 2)) and all(T[n] < I[n] for n in range(1, 100, 2))
    dd = Dd['dodecahedron']; delta = []
    for n in range(81):
        num = 9 * n * n + 38 * n + 24 + (n % 2); assert num % 4 == 0; delta.append(num // 4 - dd[n])
    assert all(x == 0 for x in delta[:7]) and min(delta) >= 0 and max(delta) <= 22 and max(delta) == 22
    assert delta[7:24] == [1, 0, 1, 0, 1, 0, 0, 0, 2, 0, 0, 0, 2, 2, 0, 0, 5] and [delta[n] for n in range(11, 72, 12)] == [1, 5, 8, 15, 22, 22]
    fig, axs = plt.subplots(1, 3, figsize=(12, 4.2), facecolor=BG)
    ax = axs[0]
    for nm in ORD:
        y = Dd[nm]; ax.plot(range(1, len(y)), [y[n] / n / n for n in range(1, len(y))], 'o', ms=1.6, color=COL[nm], label=nm)
    ax.axhline(9 / 4, color=DIM, lw=0.8, ls='--', label='9/4 (dodecahedron, Prop. 3(c))')
    ax.set_ylim(0, 3.2); ax.set_title('distinct distances / n²', color=FG, fontsize=10)
    ax.legend(frameon=False, labelcolor=FG, fontsize=7.2, loc='upper right')
    ax = axs[1]; ns = np.arange(0, 101)
    ax.plot(ns[::2], [I[n] - T[n] for n in ns[::2]], 'o', ms=2.4, color=NEU[0], label='even n: 0 at every even n to 100')
    ax.plot(ns[1::2], [I[n] - T[n] for n in ns[1::2]], 'o', ms=2.4, color=NEU[1], label='odd n: positive at every odd n to 99')
    ax.set_title('icosahedron − tetrahedron (Prop. 3(a))', color=FG, fontsize=10)
    ax.legend(frameon=False, labelcolor=FG, fontsize=7.4, loc='upper left')
    ax = axs[2]
    ax.bar(range(81), delta, color=COL['dodecahedron'], width=0.8)
    for n in range(11, 81, 12): ax.axvline(n, color=DIM, lw=0.5, ls=':')
    ax.set_title('dodecahedron: δ(n) (Prop. 3(c))', color=COL['dodecahedron'], fontsize=10)
    for ax in axs:
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=7.5); [s_.set_color('#55555f') for s_ in ax.spines.values()]
        ax.grid(color='#2a2a33', lw=0.5); ax.set_xlabel('whole shell n', color=DIM, fontsize=8.5)
    plt.subplots_adjust(left=0.05, right=0.99, top=0.9, bottom=0.13, wspace=0.2)
    save(fig, 'FIG-distances.png')
    return max(delta)
# ---------------- Theorem 6: the surface of the filled build, spikes and pits ----------------
SURF = dict(dodecahedron=(lambda n: 150 * n * n + 360 * n + 212, lambda n: 60 * n * n + 150 * n + 92, lambda n: 30 * (n + 1) * (3 * n + 4), (5, 10)),
            icosahedron=(lambda n: 50 * n * n + 120 * n + 72, lambda n: 20 * n * n + 90 * n + 72, lambda n: 30 * n * (n + 1), (2, 5)),
            cube=(lambda n: 60 * n * n + 120 * n + 62, lambda n: 24 * n * n + 60 * n + 38, lambda n: 12 * (n + 1) * (3 * n + 2), (4, 9)),
            tetrahedron=(lambda n: 10 * n * n + 24 * n + 16, lambda n: 4 * n * n + 12 * n + 16, lambda n: 6 * n * (n + 2), (2, 4)),
            octahedron=(lambda n: 20 * n * n + 36 * n + 24, lambda n: 8 * n * n + 24 * n + 24, lambda n: 12 * n * (n + 1), (1, 3)))
def surface_view(ax, nm, n, el=22, azd=28):
    M = json.load(open(os.path.join(DEFR, f'mesh_whole_{nm}_{n}.json'))); X = np.array(M['XF']); F = M['F']
    C = json.load(open(os.path.join(DEFR, f'ring_whole_{nm}_{n}.json')))['closed']['corner_list']
    az, el = math.radians(azd), math.radians(el)
    d = np.array([math.cos(el) * math.cos(az), math.cos(el) * math.sin(az), math.sin(el)])
    u = np.cross([0, 0, 1], d); u /= np.linalg.norm(u); w = np.cross(d, u)
    P2 = np.c_[X @ u, X @ w]; Z = X @ d
    base = np.array(shade(COL[nm], 1.0))
    polys, cols, depth, keep = [], [], [], []
    for f in F:
        P = X[f]; nv = sum(np.cross(P[i], P[(i + 1) % len(P)]) for i in range(len(P))); nv /= np.linalg.norm(nv)
        if nv @ d <= 1e-9: continue
        sh = 0.55 + 0.45 * abs(nv @ LIGHT)
        polys.append(P2[f]); cols.append(np.clip(base * sh, 0, 1)); depth.append(Z[f].mean()); keep.append(f)
    o = np.argsort(depth)
    ax.add_collection(PolyCollection([polys[i] for i in o], facecolors=[cols[i] for i in o], edgecolors=[tuple(np.array(cols[i]) * 0.5) for i in o], linewidths=0.2))
    paths = [(MPath(polys[i]), polys[i].min(0), polys[i].max(0), keep[i]) for i in range(len(polys))]
    def visible(p3):
        p2 = np.array([p3 @ u, p3 @ w]); z = p3 @ d
        for pa, lo, hi, f in paths:
            if (p2 < lo - 1e-9).any() or (p2 > hi + 1e-9).any(): continue
            if not pa.contains_point(p2, radius=-1e-6): continue
            P = X[f]; nv = np.cross(P[1] - P[0], P[2] - P[0])
            if abs(nv @ d) < 1e-12: continue
            if z + ((P[0] - p3) @ nv) / (nv @ d) > z + 1e-6: return False
        return True
    for c in C:
        p = np.array(c['xyz'])
        if c['sign'] == 'flat' or not visible(p): continue
        q = (p @ u, p @ w)
        if c['sign'] == 'spike': ax.plot(*q, marker='^', ms=3.4, mfc='white', mec=BG, mew=0.4, zorder=5)
        else: ax.plot(*q, marker='o', ms=3.0, mfc=BG, mec='white', mew=0.5, zorder=5)
    ax.set_xlim(P2[:, 0].min() - .2, P2[:, 0].max() + .2); ax.set_ylim(P2[:, 1].min() - .2, P2[:, 1].max() + .2)
    ax.set_aspect('equal'); ax.axis('off')
def fig_surface():
    import glob
    checked = 0
    for nm in ORD:
        fc, fs, fp, (nd0, nd1) = SURF[nm]
        files = glob.glob(os.path.join(DEFR, f'ring_whole_{nm}_*.json')); assert len(files) >= 8
        for fn in files:
            R = json.load(open(fn)); n = R['n']; c = R['closed']
            assert (c['corners'], c['spikes'], c['pits'], c['flat']) == (fc(n), fs(n), fp(n), 0), (nm, n)
            assert len({round(x['deg'], 9) for x in c['distinct']}) == (nd0 if n == 0 else nd1) and c['chi'] == 2 and len(c['components']) == 1
            checked += 1
    fig = plt.figure(figsize=(12, 6.2), facecolor=BG)
    for r, n in enumerate((1, 2)):
        for k, nm in enumerate(ORD):
            ax = fig.add_axes([k * 0.2 + 0.005, 0.53 - r * 0.46, 0.19, 0.36]); ax.set_facecolor(BG)
            surface_view(ax, nm, n)
            fc, fs, fp, _ = SURF[nm]
            ax.set_title(f'{nm}, depth {n}\n{fc(n)} corners: {fs(n)} spikes, {fp(n)} pits', color=COL[nm], fontsize=8.6)
    fig.legend(handles=[plt.Line2D([], [], marker='^', ls='', mfc='white', mec=BG, ms=6, label='spike (deficit > 0)'),
                        plt.Line2D([], [], marker='o', ls='', mfc=BG, mec='white', ms=5.5, label='pit (deficit < 0)')],
               loc='lower center', ncol=2, frameon=False, labelcolor=FG, fontsize=9.5)
    save(fig, 'FIG-surface-spikes-pits.png')
    return checked
# ---------------- Remark 1: the icosahedron build and the Mackay icosahedron (exact) ----------------
def fig_mackay():
    body, scale, V, k = exact_body('icosahedron', solids())
    def pt(T, t): return comb(T, t)
    def comps_le(d): return [(a, b, c) for a in range(d + 1) for b in range(d + 1 - a) for c in range(d + 1 - a - b)]
    TIPC = [o for o in OFFS if all(x % 2 == 0 for x in o)]; assert len(TIPC) == 4      # tip and the three corners 2e_x
    def tips_cut(d):
        S = set()
        for T in body:
            for a in comps_le(d):
                for o in TIPC: S.add(pt(T, tuple(2 * a[i] + o[i] for i in range(3))))
            if d >= 1:
                for m in comps_le(d - 1):
                    for o in TIPC: S.add(pt(T, tuple(2 * m[i] + 2 - o[i] for i in range(3))))
        return S
    def mshell(j): return {pt(T, (2 * a, 2 * b, 2 * (j - a - b))) for T in body for a in range(j + 1) for b in range(j + 1 - a)}
    def mack(kk): return set().union(*[mshell(j) for j in range(kk + 1)])
    for j in range(1, 5): assert len(mshell(j)) == 10 * j * j + 2
    assert [len(mack(kk)) for kk in range(4)] == [1, 13, 55, 147]
    for d in range(3):
        X = tips_cut(d); Mk = mack(d + 1); ex = X - Mk
        assert Mk <= X and len(ex) == 20 * d * (d + 1) // 2 and ex <= mshell(d + 2)
    tris = {}
    for n in range(4):
        tri = set()
        for T in body:
            for kind, c in shell_pieces(n):
                cs = [tuple(c[i] + 2 * (x == i) for i in range(3)) for x in range(3)] if kind == 'H' else [tuple(c[i] + 2 - 2 * (x == i) for i in range(3)) for x in range(3)]
                tri.add(frozenset(pt(T, t) for t in cs))
        assert len(tri) == 20 * (n + 1) ** 2 and set().union(*tri) == mshell(n + 1); tris[n] = tri
    fl = lambda X: vf(X) * scale / 3
    Tf = frames('icosahedron'); blue = COL['icosahedron']
    fig = plt.figure(figsize=(12, 6.0), facecolor=BG)
    ext = max(np.linalg.norm(p) for Tf_ in Tf for kind, c in shell_pieces(1) for F in faces_world(Tf_, kind, c) for p in F)
    ax = ax3(fig, [0.0, 0.08, 0.5, 0.84], ext * 0.62, 18, 28); ax.computed_zorder = False
    polys, cols = shell_polys("icosahedron", 1, shade(blue, 1.0), shade(blue, 0.6), alpha=0.10)
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.6, 0.7, 0.95, 0.22), linewidths=0.3, zorder=1))
    segs = []
    for t in tris[1]:
        P = [fl(X) for X in t]; segs += [(P[0], P[1]), (P[1], P[2]), (P[2], P[0])]
    ax.add_collection3d(Line3DCollection(segs, colors=NEU[0], linewidths=0.8, alpha=0.95, zorder=3))
    S2 = np.array([fl(X) for X in mshell(2)]); ax.scatter(S2[:, 0], S2[:, 1], S2[:, 2], color=NEU[1], s=16, depthshade=False, zorder=4)
    ax.set_title(f'whole shell 1 ({20 * 4} pieces, glass) stands on Mackay shell 2:\n{len(tris[1])} triangles (white), {len(mshell(2))} sites (dots), one piece on each triangle', color=FG, fontsize=10)
    ax = ax3(fig, [0.5, 0.08, 0.5, 0.84], ext * 0.62, 18, 28); ax.computed_zorder = False
    polys = []; cols = []
    for j in (0, 1):
        p2, c2 = shell_polys('icosahedron', j, shade(blue, 1.0), shade(blue, 0.6), alpha=0.07); polys += p2; cols += c2
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=(0.6, 0.7, 0.95, 0.16), linewidths=0.25, zorder=1))
    X = tips_cut(1); groups = [([X_ for X_ in X if X_ in mshell(0)], NEU[0], 'centre: 1'), ([X_ for X_ in X if X_ in mshell(1)], NEU[4], 'Mackay shell 1: 12'),
                                ([X_ for X_ in X if X_ in mshell(2)], NEU[1], 'Mackay shell 2: 42'), ([X_ for X_ in X if X_ in mshell(3)], NEU[2], 'face points of Mackay shell 3: 20')]
    assert [len(g) for g, _, _ in groups] == [1, 12, 42, 20] and sum(len(g) for g, _, _ in groups) == len(X) == 75
    for g, c, lab in groups:
        P = np.array([fl(X_) for X_ in g]); ax.scatter(P[:, 0], P[:, 1], P[:, 2], color=c, s=24, depthshade=False, label=lab, zorder=4)
    ax.legend(loc='lower left', bbox_to_anchor=(-0.06, -0.10), frameon=False, labelcolor=FG, fontsize=8.8)
    ax.set_title('filled build of depth 1 (glass): its tips and cut corners,\n75 points = the Mackay icosahedron of 2 shells (55) + 20 face points', color=FG, fontsize=10)
    save(fig, 'FIG-icosahedron-mackay.png')
    return len(X)
# ======================================================================================================================
terms = {k: v['whole_R1'] for k, v in json.load(open(TERMS)).items()}
FIGS = {'1': fig1, '2': lambda: print('dial', fig2(terms)), '3': fig3, '4': lambda: fig4(terms),
        'bodies': fig_bodies, 'shells': fig_shells, 'triples': fig_triples, 'formulas': lambda: fig_formulas(terms),
        'lemma3': lambda: fig_lemma3(terms), 'parts': lambda: fig_parts(terms), 'dodbound': lambda: fig_dod_bound(terms),
        'gnomon': fig_gnomon, 'collapse': fig_collapse, 'distances': fig_distances, 'surface': fig_surface, 'mackay': fig_mackay}
which = sys.argv[4].split(',') if len(sys.argv) > 4 else list(FIGS)
for w in which: r_ = FIGS[w](); print('fig', w, r_ if r_ is not None else '')
print('FINAL ok')
