# Figures of the counts paper (heptahedra whole shells). DICTO · dictospheres.com. With Claude (Anthropic).
# Geometry exact (the study's own code: studies/2026-12-21-heptahedra-whole-shells/scripts, angle_seq_20dec.py + layer2.py);
# floats only to draw. Usage: python3 fig_counts.py STUDY_SCRIPTS_DIR TERMS.json OUTDIR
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
terms = {k: v['whole_R1'] for k, v in json.load(open(TERMS)).items()}
which = sys.argv[4] if len(sys.argv) > 4 else '1234'
if '1' in which: fig1()
if '2' in which: print('dial', fig2(terms))
if '3' in which: fig3()
if '4' in which: fig4(terms)
print('FINAL ok')
