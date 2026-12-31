# Figures of the octahedron paper. DICTO · dictospheres.com. With Claude (Anthropic).
# Geometry exact (sympy, rational coordinates; checks asserted before drawing); floats only to draw.
# House style of the counts paper (fig_counts.py): dark ground, element colours (octahedron yellow, tetrahedron red),
# DICTO mark; tetrahedra drawn with one FACE on top (its corner down), seen from 40 degrees above (tet_view, generalised).
# Usage: python3 fig_oct.py OUTDIR [figure keys 1,2,3,4; default all]
import sys, os, math, itertools
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Wedge, Patch
from mpl_toolkits.mplot3d.art3d import Poly3DCollection, Line3DCollection
from sympy import Matrix, Rational as R, sqrt as ssqrt, simplify, acos, pi as sPI, cos as scos, nsimplify

OUT = os.path.abspath(sys.argv[1]); WHICH = sys.argv[2].split(',') if len(sys.argv) > 2 else ['1', '2', '3', '4']
BG, FG, DIM = '#15151c', '#e8e6df', '#9a9aa5'
COL = dict(tetrahedron='#cd3e28', octahedron='#e8c852')
GOLD = '#c9a24a'
EDGE6 = ['#4fd1e8', '#6ad46a', '#e060d0', '#f4f4f4', '#5577ff', '#ff8c1a']
LIGHT = np.array([0.45, 0.25, 0.86]) / np.linalg.norm([0.45, 0.25, 0.86])
def mark(fig): fig.text(0.995, 0.01, 'DICTO · dictospheres.com', ha='right', va='bottom', color=GOLD, fontsize=7)
def save(fig, name): mark(fig); fig.savefig(f'{OUT}/{name}', dpi=170, facecolor=BG); plt.close(fig); print('wrote', name)
def hexrgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
def lit(F, base, alpha):
    nv = np.cross(F[1] - F[0], F[2] - F[0]); nv /= np.linalg.norm(nv)
    return tuple(np.clip(hexrgb(base) * (0.62 + 0.38 * abs(np.dot(nv, LIGHT))), 0, 1)) + (alpha,)
def fl(v): return np.array([float(x) for x in v], float)
def ax3(fig, rect, lim, el, az):
    ax = fig.add_axes(rect, projection='3d'); ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(el, az); ax.set_axis_off(); ax.set_facecolor(BG); return ax
def deg(c):
    """exact interior angle in degrees from an exact cosine; returns (sympy angle/pi, float degrees)"""
    a = simplify(acos(c) / sPI); return a, float(a) * 180

# ------------------------------------------------------------------ exact octahedron core (as the study's octcore.py)
SIGNS = list(itertools.product((1, -1), repeat=3))
def oct_data(u, v, w):
    Q = Matrix.vstack(u.T, v.T, w.T); Qi = Q.inv(); a, b, c = Qi[:, 0], Qi[:, 1], Qi[:, 2]
    assert simplify(Q * Qi - Matrix.eye(3)) == Matrix.zeros(3, 3)
    N = {s: s[0] * a + s[1] * b + s[2] * c for s in SIGNS}
    E = [u, v, w]; C = {(i, s): s * E[i] for i in range(3) for s in (1, -1)}
    faces = [(s, [s[0] * u, s[1] * v, s[2] * w]) for s in SIGNS]
    edges = []
    for i, j in itertools.combinations(range(3), 2):
        k = 3 - i - j
        for si in (1, -1):
            for sj in (1, -1):
                f = [0, 0, 0]; f[i] = si; f[j] = sj; g = list(f); f[k] = 1; g[k] = -1
                n, m = N[tuple(f)], N[tuple(g)]
                cs = simplify(-(n.dot(m)) / ssqrt(n.dot(n) * m.dot(m)))
                edges.append(dict(X=C[(i, si)], Y=C[(j, sj)], Xn=(i, si), Yn=(j, sj), f=tuple(f), g=tuple(g), cos=cs))
    return dict(a=a, b=b, c=c, N=N, C=C, faces=faces, edges=edges)
def cls(t):
    """normal sign class -> tetrahedron face 1..4 (m1 = -a+b+c, m2 = a-b+c, m3 = a+b-c, m4 = -(a+b+c))"""
    return {(-1, 1, 1): 1, (1, -1, 1): 2, (1, 1, -1): 3, (1, 1, 1): 4,
            (1, -1, -1): 1, (-1, 1, -1): 2, (-1, -1, 1): 3, (-1, -1, -1): 4}[t]
def tet_of(D):
    a, b, c = D['a'], D['b'], D['c']
    m = [-a + b + c, a - b + c, a + b - c, -(a + b + c)]
    P = [m[1].cross(m[2]), m[2].cross(m[0]), m[0].cross(m[1]), Matrix([0, 0, 0])]   # vertex k opposite face k
    cen = (P[0] + P[1] + P[2] + P[3]) / 4
    Nout = []
    for k in range(4):
        q = [P[j] for j in range(4) if j != k]; n = (q[1] - q[0]).cross(q[2] - q[0])
        if n.dot(q[0] - cen) < 0: n = -n
        assert simplify(n.cross(m[k])) == Matrix([0, 0, 0])            # face k is normal to m_k (Minkowski)
        Nout.append(n)
    return P, Nout, m

# ------------------------------------------------------------------ generalised tet_view
def tet_pose(Pf):
    """Rotate an irregular tetrahedron so that one FACE is on top (its corner down): that face's outward normal -> +z.
    View from 40 degrees above (fig_counts.py tet_view, generalised): the top face and exactly two side faces visible, the
    two side faces unequal (projected area ratio 0.3 to 0.7). Over the four choices of top face and every azimuth, take the
    view in which the two side faces show most (share of the projected area), so the solid does not read as a flat triangle."""
    c = Pf.mean(0); best = None
    for ktop in range(4):
        q = [Pf[j] for j in range(4) if j != ktop]; up = np.cross(q[1] - q[0], q[2] - q[0])
        if up @ (q[0] - c) < 0: up = -up
        z = up / np.linalg.norm(up); x = np.cross(z, [1.0, 0, 0] if abs(z[0]) < 0.9 else [0, 1.0, 0]); x /= np.linalg.norm(x); y = np.cross(z, x)
        Rm = np.vstack([x, y, z]); V = (Pf - c) @ Rm.T
        F = [np.array([V[j] for j in range(4) if j != i]) for i in range(4)]
        for t in np.arange(0, 360, 1.0):
            h = math.radians(40); d = np.array([math.cos(h) * math.cos(math.radians(t)), math.cos(h) * math.sin(math.radians(t)), math.sin(h)])
            front = {}
            for i, Qf in enumerate(F):
                n = np.cross(Qf[1] - Qf[0], Qf[2] - Qf[0]); n = n if n @ Qf.mean(0) > 0 else -n
                if n @ d > 1e-9: front[i] = 0.5 * abs(n @ d)
            if len(front) != 3 or ktop not in front: continue
            sides = sorted(v for i, v in front.items() if i != ktop)
            if not 0.3 <= sides[0] / sides[1] <= 0.7: continue
            score = sum(sides) / sum(front.values())
            if best is None or score > best[0] + 1e-12: best = (score, V, Rm, t, ktop)
    _, V, Rm, t, ktop = best
    return V, Rm, c, 40.0, t, ktop

def oct_polys(D, M, alpha, col=COL['octahedron']):
    P, cs = [], []
    for s, F in D['faces']:
        Fp = np.array([M(fl(p)) for p in F]); P.append(Fp); cs.append(lit(Fp, col, alpha))
    return P, cs

# ================================================================== Figure 1: 8-V beside T(Oct)
def fig1():
    lam = R(3, 2)
    S = Matrix.eye(3) + (lam - 1) / 3 * Matrix.ones(3, 3)
    u, v, w = S * Matrix([0, 0, 1]), S * Matrix([1, 1, 0]), S * Matrix([1, -1, 0])     # setup.py's 8-V(lam)
    D = oct_data(u, v, w); P, Nout, m = tet_of(D)
    # exact checks: angles pi - alpha at matched edges, each T edge twice, edge lengths proportional (Dehn correspondence)
    used, ratios, cls_col, angs = {}, set(), {}, {}
    for e in D['edges']:
        i, j = sorted((cls(e['f']), cls(e['g'])))
        k, l = [x for x in range(4) if x not in (i - 1, j - 1)]
        Ni, Nj = Nout[i - 1], Nout[j - 1]
        cT = simplify(-(Ni.dot(Nj)) / ssqrt(Ni.dot(Ni) * Nj.dot(Nj)))
        assert simplify(e['cos'] + cT) == 0
        used[(i, j)] = used.get((i, j), 0) + 1
        dX = e['X'] - e['Y']; dT = P[k] - P[l]
        ratios.add(simplify(dX.dot(dX) / dT.dot(dT)))
        angs[(i, j)] = (deg(cT)[1], deg(e['cos'])[1]); e['T'] = (k, l); e['key'] = (i, j)
    assert sorted(used.values()) == [2] * 6 and len(ratios) == 1
    # Hill's family: T angles (90, 90, 180-2x, 60, x, x), cos x = sqrt3 lam / (2 sqrt(lam^2+2))
    x = math.degrees(math.acos(math.sqrt(3) * float(lam) / (2 * math.sqrt(float(lam) ** 2 + 2))))
    want = sorted([90, 90, 180 - 2 * x, 60, x, x]); got = sorted(a for a, _ in angs.values())
    assert np.allclose(want, got, atol=1e-9), (want, got)
    print('fig1: 8-V(3/2); T angles', [round(a, 3) for a in got], '| squared length ratio Oct/T', ratios)
    keys = sorted(angs, key=lambda k: angs[k][0]); colof = {k: EDGE6[i] for i, k in enumerate(keys)}
    fig = plt.figure(figsize=(12, 6.0), facecolor=BG)
    # octahedron: centred, general view
    Vo = np.array([fl(p) for p in D['C'].values()]); lo = np.abs(Vo).max() * 0.78
    ax = ax3(fig, [0.0, 0.17, 0.5, 0.78], lo, 18, 32)
    polys, cols = oct_polys(D, lambda p: p, 0.42)
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='none'))
    ax.add_collection3d(Line3DCollection([[fl(e['X']), fl(e['Y'])] for e in D['edges']],
                                         colors=[colof[e['key']] for e in D['edges']], linewidths=2.4))
    ax.text2D(0.5, 0.98, 'octahedron Oct: 8-V at λ = 3/2', transform=ax.transAxes, ha='center', va='top', color=FG, fontsize=11)
    # tetrahedron: one face on top, from 40 degrees above
    Pf = np.array([fl(p) for p in P]); V, Rm, c0, el, az, ktop = tet_pose(Pf)
    s = np.abs(Vo).max() / np.abs(V).max(); V = V * s; lt = np.abs(V).max() * 0.80
    ax2 = ax3(fig, [0.5, 0.17, 0.5, 0.78], lt, el, az)
    TF = [np.array([V[j] for j in range(4) if j != k]) for k in range(4)]
    ax2.add_collection3d(Poly3DCollection(TF, facecolors=[lit(Fq, COL['tetrahedron'], 0.88) for Fq in TF], edgecolors='none'))
    segs, scol = [], []
    for k_ in keys:
        i, j = k_; k, l = [x_ for x_ in range(4) if x_ not in (i - 1, j - 1)]
        segs.append([V[k], V[l]]); scol.append(colof[k_])
    ax2.add_collection3d(Line3DCollection(segs, colors=scol, linewidths=2.4))
    ax2.text2D(0.5, 0.98, 'tetrahedron T(Oct): Hill’s family', transform=ax2.transAxes, ha='center', va='top', color=FG, fontsize=11)
    # legend: colour = one T edge = two parallel Oct edges
    for n_, k_ in enumerate(keys):
        a, b = angs[k_]; xx = 0.06 + n_ * 0.155
        fig.patches.append(plt.Rectangle((xx, 0.075), 0.022, 0.03, transform=fig.transFigure, color=colof[k_]))
        fig.text(xx + 0.028, 0.09, 'T %.1f°\nOct %.1f°' % (a, b), color=FG, fontsize=9, va='center')
    fig.text(0.5, 0.025, 'Each colour: one edge of T and the two parallel edges of Oct that go to it. Octahedron angle = 180° − tetrahedron angle.',
             ha='center', color=DIM, fontsize=9)
    save(fig, 'FIG-oct-correspondence.png')

# ================================================================== Figure 2: X and T0
def corner_angles(D, ci, cs):
    out = []
    for e in D['edges']:
        if (e['Xn'] == (ci, cs)) or (e['Yn'] == (ci, cs)):
            out.append((e, deg(e['cos'])))
    return out
XVIEW = [18, 85]
def fig2():
    shapes = [('X', [[1, -3, 1], [1, 1, -3], [1, 1, 1]], (2, 1), 150, 'corner w+: 150°\n2 surrounds, each refuted at a\nneighbouring corner'),
              ('T0', [[0, 2, 4], [4, -2, 0], [4, 2, 0]], (1, 1), 75, 'corner v+: 75°\nno surround, no FLEX state')]
    fig = plt.figure(figsize=(12, 6.2), facecolor=BG)
    views = {'X': (16, 60), 'T0': (20, 28)}
    for n_, (nm, U, (ci, cs), omega, label) in enumerate(shapes):
        u, v, w = [Matrix([R(x, 2) for x in p]) for p in U]           # corners.py: cubic grid, u = U/2
        D = oct_data(u, v, w)
        CA = corner_angles(D, ci, cs); assert len(CA) == 4
        tot = sum(a for _, (a, _) in CA) - 2
        assert simplify(tot * 180 - omega) == 0, (nm, tot)
        allang = sorted({round(deg(e['cos'])[1], 6) for e in D['edges']})
        print('fig2:', nm, 'dihedral angles', allang, '| refuting corner solid angle', tot * 180, 'deg; edges there', sorted(round(d, 3) for _, (_, d) in CA))
        Vo = np.array([fl(p) for p in D['C'].values()]); lo = np.abs(Vo).max() * 0.92
        pc = fl(D["C"][(ci, cs)]); best = None
        for az_ in range(0, 360, 2):          # the refuting corner on the outline: largest projected distance from the centre
            e_, a_ = math.radians(18), math.radians(az_); d_ = np.array([math.cos(e_) * math.cos(a_), math.cos(e_) * math.sin(a_), math.sin(e_)])
            off = np.linalg.norm(pc - (pc @ d_) * d_)
            if best is None or off > best[0] + 1e-9: best = (off, az_)
        views[nm] = (18, best[1] + 25)
        if nm == "X": XVIEW[:] = views[nm]
        ax = ax3(fig, [n_ * 0.5, 0.14, 0.5, 0.80], lo, *views[nm])
        polys, cols = oct_polys(D, lambda p: p, 0.32)
        ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='none'))
        hot = [id(e) for e, _ in CA]
        ax.add_collection3d(Line3DCollection([[fl(e['X']), fl(e['Y'])] for e in D['edges'] if id(e) not in hot], colors='#202020', linewidths=1.0))
        ax.add_collection3d(Line3DCollection([[fl(e['X']), fl(e['Y'])] for e, _ in CA], colors='#f4f4f4', linewidths=2.2))
        p = fl(D['C'][(ci, cs)])
        ax.scatter([p[0]], [p[1]], [p[2]], s=110, color='#ffffff', edgecolors=GOLD, linewidths=2, depthshade=False, zorder=10)
        for e, (_, dg) in CA:
            q = fl(e['Y']) if e['Xn'] == (ci, cs) else fl(e['X'])
            mpt = p + 0.42 * (q - p)
            ax.text(*mpt, ' %g°' % round(dg, 6), color='#f4f4f4', fontsize=9.5, zorder=11)
        names = {(0, 1): 'u+', (0, -1): 'u−', (1, 1): 'v+', (1, -1): 'v−', (2, 1): 'w+', (2, -1): 'w−'}
        for key, cpt in D['C'].items():
            if key == (ci, cs): continue
            q = fl(cpt) * 1.10; ax.text(*q, names[key], color=DIM, fontsize=8.5, ha='center')
        ax.text(*(p * 1.22), 'w+' if nm == 'X' else 'v+', color=GOLD, fontsize=10, ha='center', weight='bold')
        title = 'X (DICTO’s last shape): angles 60°, 90°, 120°, 135°' if nm == 'X' else 'T0: angles 90°, 120°, 135°'
        ax.text2D(0.5, 0.99, title, transform=ax.transAxes, ha='center', va='top', color=FG, fontsize=11)
        ax.text2D(0.5, 0.03, label, transform=ax.transAxes, ha='center', va='bottom', color=GOLD, fontsize=9.5)
    save(fig, 'FIG-oct-X-T0.png')

# ================================================================== Figure 3: family 3, the 150-degree edge
def fig3():
    # exact checks of the closed forms quoted in the caption
    a2 = lambda c2: c2 / (3 - 4 * c2)                         # cos^2 theta = 3a^2/(4a^2+1)
    assert simplify(a2(R(1, 4)) - R(1, 8)) == 0                # theta = 120 deg <-> a^2 = 1/8
    c105 = scos(7 * sPI / 12) ** 2
    assert simplify(a2(c105) - (3 * ssqrt(3) - 5) / 8) == 0    # theta = 105 deg
    assert simplify(a2(3 * c105) - (ssqrt(3) - 1) / 8) == 0     # chi = 105 deg (cos theta = sqrt3 cos chi)
    th = 90 + 60 * (np.arange(2400) + 0.5) / 2400     # grid avoids the exact crossing points
    ch = np.degrees(np.arccos(np.cos(np.radians(th)) / math.sqrt(3)))
    A = {'θ': th, '2π−2θ': 360 - 2 * th, 'χ': ch, 'π−χ': 180 - ch, 'π/2': 90 + 0 * th}
    SUMS = [('θ', 'θ'), ('θ', 'χ'), ('θ', 'π/2'), ('2π−2θ', '2π−2θ'), ('2π−2θ', 'χ'), ('2π−2θ', 'π−χ'), ('2π−2θ', 'π/2'), ('χ', 'χ'),
            ('2π−2θ', '2π−2θ', '2π−2θ'), ('2π−2θ', '2π−2θ', 'π−χ'), ('2π−2θ', 'π−χ', 'π−χ'), ('π−χ', 'π−χ', 'π−χ')]
    fig, ax = plt.subplots(figsize=(12, 6.4), facecolor=BG); fig.subplots_adjust(left=0.07, right=0.80, top=0.90, bottom=0.11)
    ax.set_facecolor(BG); roots = []
    cm = plt.get_cmap('tab20')
    for n_, S in enumerate(SUMS):
        y = sum(A[s] for s in S)
        col = cm(n_ % 20)
        ax.plot(th, y, color=col, lw=1.5, label=' + '.join(S))
        sg = np.sign(y - 210); idx = np.where(sg[:-1] * sg[1:] < 0)[0]
        assert len(idx) == 1, (S, idx)
        i = idx[0]; t0 = th[i] + (210 - y[i]) * (th[i + 1] - th[i]) / (y[i + 1] - y[i])
        roots.append(t0); ax.plot([t0], [210], 'o', color=col, ms=6, mec='#ffffff', mew=0.6, zorder=5)
    assert len(roots) == 12 and len({round(r, 6) for r in roots}) == 11
    print('fig3: crossings at theta (deg, float, drawing only):', sorted(round(r, 3) for r in roots))
    ax.axhline(210, color=GOLD, lw=1.3, ls='--'); ax.text(90.6, 213, '210° = 360° − 150°', color=GOLD, fontsize=10)
    ax.set_xlim(90, 150); ax.set_ylim(150, 330)
    ax.set_xlabel('θ (degrees); a = 0 at θ = 90°, a → ∞ as θ → 150°', color=DIM, fontsize=10)
    ax.set_ylabel('sum of dihedral angles (degrees)', color=DIM, fontsize=10)
    ax.tick_params(colors=DIM, labelsize=9)
    for s_ in ax.spines.values(): s_.set_color('#55555f')
    ax.grid(color='#2a2a33', lw=0.5)
    ax.annotate('two sums meet at θ = 120°\n(a² = 1/8, Baumgartner’s T2)', xy=(120, 210), xytext=(92, 157), color=FG, fontsize=9,
                arrowprops=dict(arrowstyle='->', color=DIM, lw=0.8))
    leg = ax.legend(loc='center left', bbox_to_anchor=(1.01, 0.5), fontsize=9, frameon=False, labelcolor=FG, title='the 12 sums', title_fontsize=9.5)
    leg.get_title().set_color(FG)
    ax.set_title('Family 3: the sums that reach 210° at the 150° edge (12 crossings, 11 values of a)', color=FG, fontsize=11.5)
    save(fig, 'FIG-oct-family3.png')

# ================================================================== Figure 4: the corner search, a germ and its gaps
def decomps(gap, angs):
    """all multisets of angles (each > 0) and 180 summing to gap, exact integers (degrees)"""
    out = []; A = sorted(angs) + [180]
    def rec(rem, start, cur):
        if rem == 0: out.append(tuple(cur)); return
        for i in range(start, len(A)):
            if A[i] <= rem: rec(rem - A[i], i, cur + [A[i]])
    rec(gap, 0, []); return out
def fig4():
    U = [[1, -3, 1], [1, 1, -3], [1, 1, 1]]
    u, v, w = [Matrix([R(x, 2) for x in p]) for p in U]; D = oct_data(u, v, w)
    CA = corner_angles(D, 2, 1)
    angset = sorted({int(round(deg(e['cos'])[1])) for e in D['edges']})
    for e in D['edges']: assert deg(e['cos'])[0].is_rational
    assert angset == [60, 90, 120, 135]
    fig = plt.figure(figsize=(12, 5.2), facecolor=BG)
    # (a) the germ at w+: the cone of X at the corner, cut by a small sphere
    Vo = np.array([fl(p) for p in D['C'].values()]); lo = np.abs(Vo).max() * 0.85
    ax = ax3(fig, [0.0, 0.06, 0.36, 0.86], lo, *XVIEW)
    polys, cols = oct_polys(D, lambda p: p, 0.22)
    ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors='none'))
    hot = [id(e) for e, _ in CA]
    ax.add_collection3d(Line3DCollection([[fl(e['X']), fl(e['Y'])] for e in D['edges'] if id(e) not in hot], colors='#202020', linewidths=0.9))
    p = fl(D['C'][(2, 1)]); nb = [fl(D['C'][k]) for k in [(0, 1), (1, 1), (0, -1), (1, -1)]]
    r = 0.55; dirs = [(q - p) / np.linalg.norm(q - p) for q in nb]
    arc = []
    for i in range(4):
        d0, d1 = dirs[i], dirs[(i + 1) % 4]; om = math.acos(np.clip(d0 @ d1, -1, 1))
        for t in np.linspace(0, 1, 30):
            dd = (math.sin((1 - t) * om) * d0 + math.sin(t * om) * d1) / math.sin(om); arc.append(p + r * dd)
    arc = np.array(arc)
    ax.add_collection3d(Poly3DCollection([arc], facecolors=[(0.31, 0.82, 0.91, 0.45)], edgecolors='#4fd1e8', linewidths=1.6))
    for e, (_, dg) in CA:
        q = fl(e['Y']) if e['Xn'] == (2, 1) else fl(e['X'])
        ax.add_collection3d(Line3DCollection([[p, q]], colors='#f4f4f4', linewidths=2.4))
        ax.text(*(p + 0.55 * (q - p)), ' %g°' % round(dg, 6), color='#f4f4f4', fontsize=9)
    ax.scatter([p[0]], [p[1]], [p[2]], s=60, color='#ffffff', edgecolors=GOLD, linewidths=1.5, depthshade=False)
    ax.text(*(p * 1.2), 'w+', color=GOLD, fontsize=10, ha='center', weight='bold')
    ax.text2D(0.5, 0.99, '(a) the germ of X at w+ (150°)', transform=ax.transAxes, ha='center', va='top', color=FG, fontsize=10.5)
    ax.text2D(0.5, 0.02, 'cyan: the cone at the corner cut by a small sphere;\nwhite: its four edges (rays), with dihedral angles',
              transform=ax.transAxes, ha='center', va='bottom', color=DIM, fontsize=8.5)
    # (b), (c): cross-sections perpendicular to one ray; dihedral angles are true angles here
    for n_, (th, title) in enumerate([(135, '(b) a 135° ray: gap 225°'), (120, '(c) a 120° ray: gap 240°')]):
        gap = 360 - th; dec = decomps(gap, angset); with_pi = [d for d in dec if 180 in d]; no_pi = [d for d in dec if 180 not in d]
        print('fig4: ray', th, 'gap', gap, 'decompositions', dec)
        a2 = fig.add_axes([0.37 + n_ * 0.315, 0.06, 0.30, 0.86]); a2.set_xlim(-1.45, 1.45); a2.set_ylim(-1.75, 1.3)
        a2.set_aspect('equal'); a2.axis('off'); a2.set_facecolor(BG)
        a2.add_patch(Wedge((0, 0), 1.0, 0, th, fc=COL['octahedron'], ec='#202020', alpha=0.85))
        a2.text(0.55 * math.cos(math.radians(th / 2)), 0.55 * math.sin(math.radians(th / 2)), 'the copy\n%d°' % th, ha='center', va='center', fontsize=9, color='#202020')
        show = no_pi[0] if th == 135 else (60, 180)
        if th == 135: show = (90, 135)
        start = th; greys = ['#8a8f99', '#6fa8a0', '#c08a5a']
        for k_, piece in enumerate(show):
            a2.add_patch(Wedge((0, 0), 0.95, start, start + piece, fc=greys[k_ % 3], ec='#e8e6df', lw=1.0, ls='--', alpha=0.55))
            mid = math.radians(start + piece / 2)
            lab = ('%d°' % piece) if piece != 180 else '180°\n(a face\nof a copy)'
            a2.text(0.6 * math.cos(mid), 0.6 * math.sin(mid), lab, ha='center', va='center', fontsize=9, color=FG)
            start += piece
        a2.plot([0], [0], 'o', color='#ffffff', ms=5)
        a2.text(0, 1.22, title, ha='center', va='top', color=FG, fontsize=10.5)
        if th == 135: assert dec == [(90, 135)]
        if th == 135:
            txt = ("the only decomposition of 225° is\n" + " + ".join("%d°" % x for x in dec[0]) + " (either order); none uses 180°:\nthe next copy starts flush with the\nsector end, and the search branches")
        else:
            txt = ("%d decompositions of 240°, among them\n60° + 180°: the gap may be closed by a copy\nwith the ray inside a face, which can slide;\na state whose open gaps all admit 180°\nis FLEX (not refuted)" % len(dec))
            assert with_pi == [(60, 180)]
        a2.text(0, -1.12, txt, ha='center', va='top', color=DIM, fontsize=8.5)
    save(fig, 'FIG-oct-corner-search.png')

for k in WHICH: {'1': fig1, '2': fig2, '3': fig3, '4': fig4}[k]()
