# Figures of the heptahedra sonar paper. DICTO · dictospheres.com. With Claude Code (Anthropic).
# Purpose: draw (1) the limit angle density of the dodecahedron build against the exact direction set of whole shell 320,
# with S_12(n)/a(n) against c_12; (2) k^2 c_k against k for the five Platonic builds.
# Data: class keys exact in Z[phi] (functions copied unchanged from the dodecahedron sonar study, limit12/finite_check.py,
# geometry from its scripts/dgeo.py); the density of mu in closed form on each segment piece (f = |p(theta)|^2 / |Im(conj a b)|,
# weights of the study); c_k balls read from the sonar spectrum study (results/spec_TOCI.json, spec_D.json).
# Floats only to draw; every count drawn is asserted against the study tables.
# Usage: fig_sonar.py SONAR_STUDY_DIR SPECTRUM_STUDY_DIR OUTDIR [1,2]
import sys, os, json, math, re
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
SON, SPEC, OUT = sys.argv[1], sys.argv[2], os.path.abspath(sys.argv[3])
WHICH = set(int(x) for x in sys.argv[4].split(',')) if len(sys.argv) > 4 else {1, 2}
sys.path.insert(0, SON + '/scripts')
from dgeo import ZC, AXIS
BG = '#15151c'; FG = '#e8e6df'; DIM = '#9a9aa5'; GOLD = '#c9a24a'
COL = dict(D='#8a5cc4', I='#3a70cd', C='#488e48', T='#cd3e28', O='#e8c852')   # element colours (DICTO square)
NAME = dict(D='dodecahedron', I='icosahedron', C='cube', T='tetrahedron', O='octahedron')
plt.rcParams.update({'text.color': FG, 'axes.labelcolor': FG, 'xtick.color': DIM, 'ytick.color': DIM, 'axes.edgecolor': DIM,
                     'font.size': 9, 'axes.facecolor': BG, 'figure.facecolor': BG, 'mathtext.fontset': 'dejavuserif'})
def mark(fig): fig.text(0.995, 0.01, 'DICTO · dictospheres.com', ha='right', va='bottom', color=GOLD, fontsize=7)
def save(fig, name): mark(fig); fig.savefig(f'{OUT}/{name}', dpi=170, facecolor=BG); plt.close(fig); print('wrote', name, flush=True)
def ball(s): return float(re.match(r'\[?([-0-9.e+]+)', s).group(1))

# ---------------- exact class keys (copied unchanged from limit12/finite_check.py) ----------------
def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
def levels(n): return sorted(set(divs(n + 1) + divs(2 * n + 3) + (divs(n) + divs(n + 2) + divs(2 * n + 1) if n >= 1 else [])))
def present(a, b, c, n):
    s = a + b + c; nodd = (a % 2) + (b % 2) + (c % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0)
    one = (nodd == 1) & (ev > 0); pos = (a > 0) & (b > 0) & (c > 0); s = np.where(s == 0, 1, s)
    p = ((n + 1) % s == 0) | (one & ((2 * n + 3) % s == 0))
    if n >= 1: p |= (n % s == 0) | (pos & ((n + 2) % s == 0)) | (one & ((2 * n + 1) % s == 0))
    return p
def level_triples(d):
    g = np.arange(d + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); k = A_ + B_ <= d; A_, B_ = A_[k], B_[k]; C_ = d - A_ - B_
    k = np.gcd(np.gcd(A_, B_), C_) == 1; return A_[k], B_[k], C_[k]
def shell_triples(n):
    P = [[], [], []]
    for d in levels(n):
        a, b, c = level_triples(d); m = present(a, b, c, n)
        for q, x in zip(P, (a, b, c)): q.append(x[m])
    return [np.concatenate(q) for q in P]
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
def class_keys(ta, tb, tc):
    K = []
    for ci in range(60):
        g1, g2, g3 = FZ[ci]
        x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
        K.append(k[~onax])
    return np.unique(np.concatenate(K), axis=0)
phf = (1 + 5 ** 0.5) / 2; omf = complex(-0.5, 3 ** 0.5 / 2)
def zc(g): return (g[0][0] + g[0][1] * phf) + (g[1][0] + g[1][1] * phf) * omf

# ---------------- the limit measure mu of the dodecahedron build, density in closed form ----------------
TT = 216 + 108 / math.pi ** 2
PIECES = []
for ci in range(60):
    z = [zc(g) for g in ZC[ci]]
    if AXIS[ci]:
        nz = [v for v in z if abs(v) > 0]; PIECES.append((9 / math.pi ** 2 / TT, nz[0], nz[1]))
    else:
        w = [(z[i].conjugate() * z[(i + 1) % 3]).imag for i in range(3)]
        for i in range(3): PIECES.append((4.5 * w[i] / sum(w) / TT, z[i], z[(i + 1) % 3]))
assert len(PIECES) == 156 and abs(sum(p[0] for p in PIECES) - 1) < 1e-12
def mu_density(th):          # per radian, th an array of angles
    f = np.zeros_like(th); e = np.exp(1j * th)
    for wt, a, b in PIECES:
        d = b - a; den = (d.conjugate() * e).imag
        with np.errstate(divide='ignore', invalid='ignore'):
            t = (d.conjugate() * a).imag / den
        p = t * e; u = ((p - a) * d.conjugate()).real / abs(d) ** 2
        ok = (t > 0) & (u >= 0) & (u <= 1) & np.isfinite(t)
        f += np.where(ok, wt * np.where(ok, t, 0) ** 2 / abs((a.conjugate() * b).imag), 0)
    return f

if 1 in WHICH:
    G = 360000; th = (np.arange(G) + 0.5) / G * 2 * math.pi; f = mu_density(th); dth = 2 * math.pi / G
    mass = f.sum() * dth; c6 = (f * np.cos(6 * th)).sum() * dth; c12 = (f * np.cos(12 * th)).sum() * dth
    print('mu: mass %.9f c6 %.9f c12 %.9f' % (mass, c6, c12), flush=True)
    assert abs(mass - 1) < 1e-6 and abs(c6 + 0.0516932716) < 1e-6 and abs(c12 - 0.0064785833) < 1e-6
    # fold to one 60 degree sector, per degree
    GS = G // 6; ff = f.reshape(6, GS).sum(0) * math.pi / 180; thd = th[:GS] * 180 / math.pi
    Kk = class_keys(*shell_triples(320)); a = len(Kk); assert a == 23330652, a
    yz = Kk[:, 0] == 0; r = (Kk[:, 1] + Kk[:, 2] * phf) / np.where(yz, 1, Kk[:, 3])
    zz = np.where(yz, Kk[:, 1].astype(float) + 0j, np.sign(Kk[:, 0]) * (r + omf)); ang = np.angle(zz)
    s12 = np.cos(12 * ang).sum() / a; assert abs(s12 - 0.005491824550057652) < 1e-9, s12
    fo = np.mod(ang, math.pi / 3) * 180 / math.pi; fo = np.where(fo > 60 - 1e-10, 0, fo)
    NB = 240; h, edges = np.histogram(fo, bins=NB, range=(0, 60)); hd = h / a / (60 / NB)
    fig, ax = plt.subplots(1, 2, figsize=(10, 3.6), gridspec_kw=dict(width_ratios=[1.35, 1]))
    ax[0].bar(edges[:-1], hd, width=60 / NB, align='edge', color=COL['D'], alpha=0.55, lw=0, label='whole shell 320: %s directions' % format(a, ','))
    ax[0].plot(thd, ff, color=FG, lw=1.0, label=r'limit density of $\mu$ (exact)')
    ax[0].set_xlim(0, 60); ax[0].set_xticks(range(0, 61, 10)); ax[0].set_xlabel('angle round the axis (degrees, folded to one 60° sector)')
    ax[0].set_ylabel('share per degree'); lo = min(ff.min(), hd.min()); hi = max(ff.max(), hd.max())
    ax[0].set_ylim(lo - 0.08 * (hi - lo), hi + 0.25 * (hi - lo)); ax[0].legend(loc='upper center', frameon=False, fontsize=8, ncol=1)
    # S_12(n)/a(n) against c_12 and the observed 1/n law
    R = json.load(open(SON + '/limit12/finite_check_10_160.json'))['rows'] + json.load(open(SON + '/limit12/finite_check_240_320.json'))['rows']
    ns = np.array([x['n'] for x in R]); sv = np.array([x['S_over_a']['12'][0] for x in R])
    assert list(ns) == [10, 20, 30, 40, 60, 80, 120, 160, 240, 320]
    C12 = 0.006478583254412978
    nn = np.linspace(8, 330, 400)
    ax[1].axhline(C12, color=FG, ls='--', lw=0.8); ax[1].axhline(0, color=DIM, lw=0.5)
    ax[1].plot(nn, C12 - 0.30 / nn, color=DIM, lw=0.8, ls=':')
    ax[1].plot(ns, sv, 'o', color=COL['D'], ms=4.5)
    ax[1].text(330, C12 + 0.0009, r'$c_{12}$ = 0.0064786', ha='right', color=FG, fontsize=8)
    ax[1].text(330, -0.004, r'$c_{12}-0.30/n$ (observed fit)', ha='right', color=DIM, fontsize=8)
    ax[1].axvline(46.3, color=DIM, lw=0.5, ls='--'); ax[1].text(50, -0.019, 'n ≈ 46', color=DIM, fontsize=8)
    ax[1].set_xlim(0, 335); ax[1].set_ylim(-0.026, 0.0105); ax[1].set_xlabel('whole shell n'); ax[1].set_ylabel(r'$S_{12}(n)/a(n)$')
    fig.tight_layout(); save(fig, 'FIG-sonar-limit-density.png')

if 2 in WHICH:
    S = json.load(open(SPEC + '/results/spec_TOCI.json')); S.update(json.load(open(SPEC + '/results/spec_D.json')))
    LEAD = dict(T=8.0, O=4.0, C=8 / 3, I=-0.6214176320353616, D=-0.3635859404271807)
    fig, ax = plt.subplots(1, 2, figsize=(10, 3.8), gridspec_kw=dict(width_ratios=[1, 1.25]))
    for b in 'DICTO':
        rows = S[b]['rows']; k = np.array([r['k'] for r in rows]); v = np.array([ball(r['k2_c_k']) for r in rows])
        assert all(r['excludes_0'] for r in rows)
        sel = k <= 120
        ax[0].plot(k[sel], v[sel], 'o-', color=COL[b], ms=2.6, lw=0.8, label='%s (N = %d)' % (NAME[b], S[b]['axis_order']))
        ax[0].axhline(LEAD[b], color=COL[b], ls=':', lw=0.7)
    pos = [r['k'] for r in S['D']['rows'] if r['sign'] > 0]; assert pos == [12, 30], pos
    ax[0].axhline(0, color=DIM, lw=0.5); ax[0].set_xlim(0, 123); ax[0].set_xlabel('degree k'); ax[0].set_ylabel(r'$k^2 c_k$')
    ax[0].legend(frameon=False, fontsize=7.5, loc='upper right', bbox_to_anchor=(1.0, 0.885), ncol=1); ax[0].set_ylim(-2.5, 8.6)
    rows = S['D']['rows']; k = np.array([r['k'] for r in rows]); v = np.array([ball(r['k2_c_k']) for r in rows])
    th1 = math.atan(3 ** 0.5 / phf ** 3); kk = np.arange(6, 469, 6)
    ax[1].axhline(0, color=DIM, lw=0.5); ax[1].axhline(LEAD['D'], color=FG, ls=':', lw=0.7)
    ax[1].plot(kk, LEAD['D'] - 18.5643 * np.sin(kk * th1) / kk, color=DIM, lw=0.7, ls='-', label=r'$-0.3636 - 18.5643\,\sin(k\theta_1)/k$')
    ax[1].plot(k, v, 'o', color=COL['D'], ms=3, label=r'dodecahedron $k^2 c_k$ (balls)')
    for kp in pos:
        vp = v[list(k).index(kp)]; ax[1].plot([kp], [vp], 'o', mfc='none', mec=FG, ms=8)
        ax[1].annotate('k = %d' % kp, (kp, vp), xytext=(kp + 22, vp + 0.25), color=FG, fontsize=8, arrowprops=dict(arrowstyle='-', color=DIM, lw=0.6))
    ax[1].axvline(465.35, color=DIM, lw=0.5, ls='--'); ax[1].text(460, 1.25, 'sign fixed\nbeyond 465.4', ha='right', color=DIM, fontsize=7.5)
    ax[1].set_xlim(0, 475); ax[1].set_ylim(-2.6, 1.6); ax[1].set_xlabel('degree k (multiples of 6)'); ax[1].set_ylabel(r'$k^2 c_k$')
    ax[1].legend(frameon=False, fontsize=7.5, loc='lower center')
    fig.tight_layout(); save(fig, 'FIG-sonar-harmonics.png')
print('FINAL done')
