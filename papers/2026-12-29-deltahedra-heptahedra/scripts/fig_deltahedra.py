"""Figures of "The DICTO Heptahedra of the Deltahedra". DICTO · dictospheres.com. With Claude (Anthropic).
Geometry: the study's own exact solids (scripts/solids.py, number fields of field.py) and its stored results (geometry.json,
counts.json). Every number drawn or captioned is asserted here against the paper, in exact arithmetic where it is not an integer
(squared distances in the number field of the solid, the half-turn of Section 5, the volumes in the frame of one cone, the
decompositions of J12 and J51). Floats only to draw. Renderer: a z-buffer rasteriser after render_cleo.py (study
2026-11-30-heptahedron-spacefiller), here with a dark ground, see-through shells and hidden lines dimmed.
House style as fig_dod.py (paper of 31 Dec 2026): dark ground, the colours of the solids (tetrahedron red, octahedron yellow,
icosahedron blue as in the app); the five Johnson deltahedra in neutral tones that are labels only; DICTO mark.
  1 FIG-construction.png    one centre tetrahedron, its three corners cut at a third, the piece (3 triangles, 3 pentagons, 1 hexagon)
  2 FIG-cone-shells.png     one cone of the triangular bipyramid: whole shells 0 to 3, moved pieces and turned window pieces
  3 FIG-solids.png          the eight solids, see-through, cut from O; faces by shape, vertices by distance from O
  4 FIG-pieces.png          the eleven pieces at one scale in their centre tetrahedra, with the exact squared distances
  5 FIG-bodies.png          the eight bodies (whole shell 0) inside their see-through solids, one scale
  6 FIG-dehn-relations.png  J12 = two regular tetrahedra; J51 = a prism and three half octahedra (Proposition 5, Section 7)
  7 FIG-dehn-corners.png    the 3F corners cut away carry the whole Dehn invariant (Proposition 6 (b)): J12 and icosahedron
  8 FIG-half-turn.png       the window piece H'(T) is H(T) turned by a half-turn; together the parallelepiped (Section 5)
  9 FIG-whole-shell-1.png   whole shell 1 of the eight solids
 10 FIG-whole-shell-2.png   whole shell 2 of the eight solids
 11 FIG-cone-corners.png    the corners of one closed cone by place (inside, wall, ray), whole shell 2 and filled build 2
 12 FIG-distances.png       distinct distances from O, whole shells 0 to 24, five Johnson deltahedra (Table 4, Observation 7)
Usage: fig_deltahedra.py STUDY_DIR OUTDIR [figure numbers, e.g. 1,2,3]"""
import sys, os, math, json, itertools
from fractions import Fraction as Fr
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Patch
from matplotlib.lines import Line2D
from PIL import Image, ImageDraw
from scipy.spatial import ConvexHull

STUDY, OUT = sys.argv[1], os.path.abspath(sys.argv[2])
WHICH = set(int(x) for x in sys.argv[3].split(',')) if len(sys.argv) > 3 else set(range(1, 13))
sys.path.insert(0, STUDY + '/scripts')
import solids as SOL
GEO = json.load(open(STUDY + '/results/geometry.json'))
CNT = json.load(open(STUDY + '/results/counts.json'))

# ---------------- house style ----------------
BG = '#15151c'; FG = '#e8e6df'; DIM = '#9a9aa5'; GOLD = '#c9a24a'
NEU = ['#e8e6df', '#6fa8a0', '#c08a5a', '#8a8f99', '#d8c27a']      # neutral label palette (labels only, no solid)
def hx(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
def cv(c): return hx(c) if isinstance(c, str) else np.asarray(c, float)
def shade(c, f): c = cv(c); return np.clip(c * f, 0, 1) if f <= 1 else c + (1 - c) * (f - 1)
def pale(c): return 0.45 * np.asarray(c) + 0.55
BGc = hx(BG)
SPEC = [  # study name, label, base colour (Platonic: app colour; Johnson: neutral label tone)
    ('tetrahedron', 'tetrahedron', '#cd3e28'),
    ('triangular bipyramid (J12)', 'triangular bipyramid J12', '#b8478f'),
    ('octahedron', 'octahedron', '#e8c852'),
    ('pentagonal bipyramid (J13)', 'pentagonal bipyramid J13', '#2e9c9c'),
    ('snub disphenoid (J84)', 'snub disphenoid J84', '#8a8f99'),
    ('triaugmented triangular prism (J51)', 'triaugmented triangular prism J51', '#c0703a'),
    ('gyroelongated square bipyramid (J17)', 'gyroelongated square bipyramid J17', '#b8a27a'),
    ('icosahedron', 'icosahedron', '#3a70cd')]
COMP = 0.58                                                       # second shape: the base tone darkened
def mark(fig): fig.text(0.995, 0.008, 'DICTO · dictospheres.com', ha='right', va='bottom', color=GOLD, fontsize=7)
def save(fig, name): mark(fig); fig.savefig(f'{OUT}/{name}', dpi=170, facecolor=BG); plt.close(fig); print('wrote', name, flush=True)

# ---------------- renderer ----------------
LIGHT = np.array([-0.45, 0.55, 0.70]); LIGHT /= np.linalg.norm(LIGHT)
def view(d):
    d = np.asarray(d, float); d /= np.linalg.norm(d)
    x = np.cross([0, 0, 1.0], d); x /= np.linalg.norm(x); return np.array([x, np.cross(d, x), d])
_HF = {}
def hull_faces(V):
    V = np.ascontiguousarray(V, float); key = V.tobytes()
    if key in _HF: return _HF[key]
    H = ConvexHull(V); fl_ = []
    for eq, s in zip(H.equations, H.simplices):
        for f in fl_:
            if np.allclose(f[0], eq, atol=1e-7): f[1].update(s.tolist()); break
        else: fl_.append((eq.copy(), set(s.tolist())))
    out = []
    for eq, idx in fl_:
        n = eq[:3] / np.linalg.norm(eq[:3]); idx = sorted(idx); P = V[idx]; c = P.mean(0)
        u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        out.append((n, [idx[i] for i in np.argsort(np.arctan2((P - c) @ w, (P - c) @ u))]))
    _HF[key] = out; return out
def hull_edges(V):
    V = np.asarray(V, float); E = set()
    for _, idx in hull_faces(V):
        for a, b in zip(idx, idx[1:] + idx[:1]): E.add((min(a, b), max(a, b)))
    return [(V[a], V[b]) for a, b in sorted(E)]
def tri_raster(P, Nw, Nh):
    x0 = max(int(np.floor(P[:, 0].min())), 0); x1 = min(int(np.ceil(P[:, 0].max())), Nw - 1)
    y0 = max(int(np.floor(P[:, 1].min())), 0); y1 = min(int(np.ceil(P[:, 1].max())), Nh - 1)
    if x1 < x0 or y1 < y0: return None
    X, Y = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
    (ax, ay, az), (bx, by, bz), (cx, cy, cz) = P
    den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
    if abs(den) < 1e-12: return None
    l1 = ((by - cy) * (X - cx) + (cx - bx) * (Y - cy)) / den; l2 = ((cy - ay) * (X - cx) + (ax - cx) * (Y - cy)) / den
    l3 = 1 - l1 - l2; m = (l1 >= -1e-9) & (l2 >= -1e-9) & (l3 >= -1e-9)
    return (slice(y0, y1 + 1), slice(x0, x1 + 1)), m, l1 * az + l2 * bz + l3 * cz
def render(opaque=(), glass=(), lines=(), points=(), R=None, lim=1.0, center=(0, 0, 0), W=760, aspect=1.0, SS=2):
    """opaque: (V, rgb); glass: (V, rgb, alpha); lines: (p, q, rgb, width px); points: (p, rgb, radius px).
    Lines and points behind an opaque face are drawn dimmed (see-through). Returns (image, projection to pixels)."""
    center = np.asarray(center, float); Nw = W * SS; Nh = int(round(W * aspect)) * SS; limy = lim * aspect
    def proj(V):
        Vv = (np.asarray(V, float) - center) @ R.T
        return np.c_[(Vv[:, 0] / lim + 1) * Nw / 2, (1 - Vv[:, 1] / limy) * Nh / 2, Vv[:, 2]]
    z = np.full((Nh, Nw), -np.inf); col = np.tile(BGc, (Nh, Nw, 1)); ids = np.full((Nh, Nw), -1, np.int64); fid = 0
    for V, c in opaque:
        c = np.asarray(c, float); P = proj(V)
        for n, idx in hull_faces(V):
            nv = R @ n
            if nv[2] <= 1e-9: fid += 1; continue
            sh = np.clip(c * (0.58 + 0.44 * max(0.0, nv @ LIGHT)) + 0.07 * max(0.0, nv @ LIGHT) ** 12, 0, 1)
            for k in range(1, len(idx) - 1):
                r = tri_raster(P[[idx[0], idx[k], idx[k + 1]]], Nw, Nh)
                if r is None: continue
                sl, m, Z = r; zb = z[sl]; m &= Z > zb; zb[m] = Z[m]; col[sl][m] = sh; ids[sl][m] = fid
            fid += 1
    edge = np.zeros((Nh, Nw), bool)
    for dy, dx in ((0, 1), (1, 0)):
        a = ids[dy:, dx:]; b = ids[:Nh - dy, :Nw - dx]; d = (a != b) & ((a >= 0) | (b >= 0)); edge[dy:, dx:] |= d
    for s in range(1, SS):
        edge[s:, :] |= edge[:-s, :]; edge[:, s:] |= edge[:, :-s]
    col[edge] = col[edge] * 0.35
    for V, c, a in glass:
        c = np.asarray(c, float); P = proj(V)
        for n, idx in hull_faces(V):
            nv = R @ n; aa = a if nv[2] > 0 else 0.55 * a
            sh = np.clip(c * (0.80 + 0.30 * abs(nv @ LIGHT)), 0, 1)
            for k in range(1, len(idx) - 1):
                r = tri_raster(P[[idx[0], idx[k], idx[k + 1]]], Nw, Nh)
                if r is None: continue
                sl, m, Z = r; m &= Z > z[sl]; cs = col[sl]; cs[m] = cs[m] * (1 - aa) + sh * aa
    img = Image.fromarray((np.clip(col, 0, 1) * 255).astype(np.uint8)); dr = ImageDraw.Draw(img, 'RGBA')
    eps = 2e-3 * lim
    def hidden(p):
        xi, yi = int(p[0]), int(p[1])
        return 0 <= xi < Nw and 0 <= yi < Nh and z[yi, xi] > p[2] + eps
    for p, q, c, wd in lines:
        P = proj([p, q]); K = max(2, int(np.hypot(*(P[1, :2] - P[0, :2])) / (3 * SS)))
        cc = tuple(int(255 * x) for x in cv(c)[:3])
        for k in range(K):
            a0, a1 = P[0] + (P[1] - P[0]) * k / K, P[0] + (P[1] - P[0]) * (k + 1) / K
            al = 70 if hidden((a0 + a1) / 2) else 235
            dr.line([tuple(a0[:2]), tuple(a1[:2])], fill=cc + (al,), width=max(1, int(round(wd * SS))))
    pts = sorted(points, key=lambda t: proj([t[0]])[0, 2])
    for p, c, rad in pts:
        P = proj([p])[0]; cc = tuple(int(255 * x) for x in cv(c)[:3]); r = rad * SS
        if hidden(P): dr.ellipse([P[0] - r, P[1] - r, P[0] + r, P[1] + r], outline=cc + (150,), width=SS)
        else: dr.ellipse([P[0] - r, P[1] - r, P[0] + r, P[1] + r], fill=cc + (255,), outline=(20, 20, 26, 255), width=1)
    img = img.resize((W, int(round(W * aspect))), Image.LANCZOS)
    return img, (lambda p: proj([p])[0, :2] / SS)
def glass_lines(V, c, wd=1.0): return [(p, q, c, wd) for p, q in hull_edges(V)]
def fit_lim(Vs, R, center=(0, 0, 0), pad=1.06, aspect=1.0):
    A = (np.vstack(Vs) - np.asarray(center)) @ R.T
    return pad * max(np.abs(A[:, 0]).max(), np.abs(A[:, 1]).max() / aspect)
def show(fig, rect, img, title=None, below=None, fs=9.5):
    ax = fig.add_axes(rect); ax.imshow(np.asarray(img)); ax.set_axis_off()
    if title: ax.set_title(title, color=FG, fontsize=fs)
    if below: ax.text(0.5, -0.01, below, transform=ax.transAxes, ha='center', va='top', color=FG, fontsize=fs - 0.5, linespacing=1.35)
    return ax

# ---------------- the eight solids, exact ----------------
OFF = np.array([(0, 0, 0)] + [tuple(int(k == i) for k in range(3)) for i in range(3)] +
               [tuple((1.0 if k == i else 0.5 if k == j else 0.0) for k in range(3)) for i in range(3) for j in range(3) if i != j], float)
OFFR = [tuple(Fr(x).limit_denominator(2) for x in o) for o in OFF]   # the ten corners of the half cell s1 + s2 + s3 <= 3/2
assert len(OFF) == 10 and all(sum(o) <= Fr(3, 2) for o in OFFR)
def table1(name, Fd):
    """Table 1 of the paper, in the field of the solid: [(faces, sorted squared distances / edge^2)]"""
    c, g = Fd.const, Fd.gen
    if name == 'tetrahedron': return [(4, [c(Fr(3, 8))] * 3)]
    if name.startswith('triangular bipyramid'): return [(6, [c(Fr(1, 3)), c(Fr(1, 3)), c(Fr(2, 3))])]
    if name == 'octahedron': return [(8, [c(Fr(1, 2))] * 3)]
    if name.startswith('pentagonal'):
        r5 = g(0); hi = (r5 + 5) * Fr(1, 10); lo = (c(5) - r5) * Fr(1, 10); return [(10, [lo, hi, hi])]
    if name.startswith('snub'):
        q = g(0); a = (c(2) - q) * Fr(1, 4); s2 = (c(1) - q) / (q * 2); b = (c(1) + s2) * Fr(1, 4)
        assert f'{float(a.num()):.9f}'[:8] == '0.457744' and f'{float(b.num()):.9f}'[:8] == '0.864547', (fl(a), fl(b))
        return [(8, [a, a, b]), (4, [a, b, b])]
    if name.startswith('triaugmented'):
        k = c(Fr(7, 12)); return [(2, [k, k, k]), (12, [k, k, k + g(0) * g(1) * Fr(1, 6)])]
    if name.startswith('gyroelongated'):
        gg = g(0); cc = c(Fr(1, 2)) + gg * gg * Fr(1, 8); return [(8, [cc] * 3), (8, [cc, cc, cc + gg * Fr(1, 2)])]
    if name == 'icosahedron':
        v = (g(0) + 5) * Fr(1, 8); return [(20, [v] * 3)]
LABEL1 = {  # the squared distances as written in Table 1 (labels of Figure 4), shape by shape in the order of table1
    'tetrahedron': ['3/8, 3/8, 3/8'], 'triangular bipyramid (J12)': ['1/3, 1/3, 2/3'], 'octahedron': ['1/2, 1/2, 1/2'],
    'pentagonal bipyramid (J13)': ['(5 + √5)/10 twice, (5 − √5)/10'], 'snub disphenoid (J84)': ['a, a, b', 'a, b, b'],
    'triaugmented triangular prism (J51)': ['7/12, 7/12, 7/12', '7/12, 7/12, 7/12 + √6/6'],
    'gyroelongated square bipyramid (J17)': ['c, c, c', r'c, c, c + $2^{1/4}$/2'], 'icosahedron': ['(5 + √5)/8 three times']}
TAB1 = {'tetrahedron': ((4, 6, 4), 24), 'triangular bipyramid (J12)': ((5, 9, 6), 12), 'octahedron': ((6, 12, 8), 48),
        'pentagonal bipyramid (J13)': ((7, 15, 10), 20), 'snub disphenoid (J84)': ((8, 18, 12), 8),
        'triaugmented triangular prism (J51)': ((9, 21, 14), 12), 'gyroelongated square bipyramid (J17)': ((10, 24, 16), 16),
        'icosahedron': ((12, 30, 20), 120)}
fl = lambda e: float(e.num())
def sq(v): return v[0] * v[0] + v[1] * v[1] + v[2] * v[2]
class Solid:
    pass
def load(make, spec):
    S = make(); Fd = S['F']; c0 = Fd.const(0); nv = len(S['V']); name = S['name']; assert name == spec[0]
    O = [sum((v[k] for v in S['V']), c0) * Fr(1, nv) for k in range(3)]
    X = [[v[k] - O[k] for k in range(3)] for v in S['V']]; e2 = S['elen'] * S['elen']
    vd2 = [sq(x) / e2 for x in X]
    g = GEO[name]; faces = [tuple(f) for f in g['faces']]; fshape = g['face_shape']
    E = set()
    for f in faces:
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            assert sq([X[a][k] - X[b][k] for k in range(3)]) == e2; E.add((min(a, b), max(a, b)))
    (Vt, Et, Ft), order = TAB1[name]
    assert (nv, len(E), len(faces)) == (Vt, Et, Ft) == (g['V'], g['E'], g['F']) and g['symmetry_order'] == order
    o = Solid(); o.name, o.label, o.base = spec[0], spec[1], hx(spec[2]); o.Fd, o.X, o.elen, o.vd2 = Fd, X, S['elen'], vd2
    o.V = np.array([[fl(x) for x in v] for v in X]) / fl(S['elen']); o.faces = faces; o.F, o.E, o.Vn = Ft, Et, Vt
    # shapes, exact: faces grouped by the sorted triple of squared distances; compared with Table 1
    trip = lambda f: sorted((vd2[i] for i in f), key=fl)
    groups = []
    for fi, f in enumerate(faces):
        t = trip(f)
        for G in groups:
            if all(a == b for a, b in zip(G[0], t)): G[1].append(fi); break
        else: groups.append((t, [fi]))
    exp = table1(name, Fd); assert len(groups) == len(exp) == g['n_shapes']
    o.shapes = []
    for cnt, t in exp:
        G = [G for G in groups if all(a == b for a, b in zip(G[0], t))]; assert len(G) == 1 and len(G[0][1]) == cnt
        o.shapes.append(G[0][1])
    for fis in o.shapes:                          # the study's face_shape agrees with the exact grouping
        assert len(set(fshape[i] for i in fis)) == 1
    o.colour = {}
    for k, fis in enumerate(o.shapes):
        for i in fis: o.colour[i] = o.base if k == 0 else shade(o.base, COMP)
    cls = []                                      # vertex classes by exact squared distance from O
    for i in range(nv):
        for C in cls:
            if vd2[C[0]] == vd2[i]: C.append(i); break
        else: cls.append([i])
    o.vcls = sorted(cls, key=lambda C: fl(vd2[C[0]]))
    assert (len(o.vcls) == 1) == g['circumscribed_sphere']
    return o
SOLS = [load(m, s) for m, s in zip(SOL.DELTAHEDRA, SPEC)]
BYN = {s.name: s for s in SOLS}
assert [len(s.shapes) for s in SOLS] == [1, 1, 1, 1, 2, 2, 2, 1]
assert [[len(x) for x in s.shapes] for s in SOLS][4:7] == [[8, 4], [2, 12], [8, 8]]
assert all(len(BYN[n].vcls) == 2 for n in ('snub disphenoid (J84)', 'triaugmented triangular prism (J51)', 'gyroelongated square bipyramid (J17)'))
def frame(s, fi):
    """the face fi of solid s: rows X1, X2, X3 (floats, O = 0), ordered so that a corner of odd distance is X3"""
    f = list(s.faces[fi]); d = [s.vd2[i] for i in f]
    odd = [k for k in range(3) if sum(d[k] == d[j] for j in range(3)) == 1]
    if odd: f = [f[j] for j in range(3) if j != odd[0]] + [f[odd[0]]]
    X = s.V[f]
    if np.dot(np.cross(X[1] - X[0], X[2] - X[0]), X.mean(0)) < 0: f[0], f[1] = f[1], f[0]; X = s.V[f]
    return X, f
def piece(X, p=(0, 0, 0), turned=False):
    A = (2 / 3) * X
    return (((1 - OFF) if turned else OFF) + np.asarray(p, float)) @ A
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)] if d >= 0 else []
def shell_items(s, n, pal=True):
    items = []; nm = nt = 0
    for fi in range(s.F):
        X, _ = frame(s, fi); c = s.colour[fi]
        for p in comps(n): items.append((piece(X, p), c)); nm += 1
        for p in comps(n - 1): items.append((piece(X, p, True), pale(c) if pal else c)); nt += 1
    assert nm == s.F * (n + 1) * (n + 2) // 2 and nt == s.F * n * (n + 1) // 2 and nm + nt == s.F * (n + 1) ** 2
    assert nm + nt == CNT[s.name]['pieces_per_whole_shell'][n]
    return items, nm, nt
VIEW = view([0.50, -0.78, 0.38])

# ---------------- Figure 1: the construction ----------------
def fig1():
    s = BYN['tetrahedron']; X, _ = frame(s, 0); O = np.zeros(3); T = np.vstack([O, X]); red = s.base
    n_ = np.cross(X[1] - X[0], X[2] - X[0]); n_ /= np.linalg.norm(n_); u_ = X[2] - X.mean(0); u_ -= (u_ @ n_) * n_; u_ /= np.linalg.norm(u_)
    X = X @ np.array([np.cross(n_, u_), -u_, n_]).T; T = np.vstack([O, X])          # face up, kept corner O down (as Figure 4)
    H = piece(X); fs = sorted(len(i) for _, i in hull_faces(H))
    assert fs == [3, 3, 3, 5, 5, 5, 6] and len(H) == 10 and sum(fs) // 2 == 15
    # exact, in the frame of the cone (t = 3 s): T has volume 9/2 there, each cut corner 1/6, the piece 4 = 8/9 of T
    def vol(P):
        M = [[Fr(P[i][k]) - Fr(P[0][k]) for k in range(3)] for i in (1, 2, 3)]
        return abs(M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
                   + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0])) / 6
    Tt = [(0, 0, 0), (3, 0, 0), (0, 3, 0), (0, 0, 3)]
    cor = [[tuple(Fr(Tt[i][k]) + Fr(Y[k] - Tt[i][k], 3) for k in range(3)) for Y in Tt] for i in (1, 2, 3)]
    assert vol(Tt) == Fr(9, 2) and all(vol(c) == Fr(1, 6) for c in cor) and vol(Tt) - 3 * Fr(1, 6) == Fr(8, 9) * vol(Tt)
    corners = [np.array([Xi + (Y - Xi) / 3 for Y in T]) for Xi in X]
    nrm = np.cross(X[1] - X[0], X[2] - X[0]); nrm /= np.linalg.norm(nrm)
    R = view([0.40, -1.0, 0.80]); ctr = T.mean(0)
    Tgl = (T, shade(red, 1.4), 0.12); gry = pale(red)            # the cut corners: pieces of the tetrahedron, in a pale tone of its colour
    lim = fit_lim([T] + [c + 0.55 * (c.mean(0) - ctr) for c in corners], R, ctr, 1.10)
    fig = plt.figure(figsize=(12, 4.6), facecolor=BG)
    def lab(pr, ax):
        for P, t in zip(T, ['O', 'X₁', 'X₂', 'X₃']):
            ax.text(*pr(P + 0.12 * (P - ctr) / np.linalg.norm(P - ctr)), t, color=FG, fontsize=11, ha='center', va='center')
    im, pr = render(glass=[Tgl], lines=glass_lines(T, shade(red, 1.6), 1.2), points=[(P, FG, 3) for P in T], R=R, lim=lim, center=ctr)
    ax = show(fig, [0.0, 0.02, 0.333, 0.84], im, 'the centre tetrahedron T = (O, X₁, X₂, X₃)\nof one face X₁X₂X₃, see-through'); lab(pr, ax)
    im, pr = render(opaque=[(H, red)], glass=[(c, gry, 0.30) for c in corners] + [Tgl],
                    lines=glass_lines(T, shade(red, 1.6), 1.0) + sum((glass_lines(c, FG, 0.8) for c in corners), []), R=R, lim=lim, center=ctr)
    ax = show(fig, [0.333, 0.02, 0.333, 0.84], im, 'the three outer corners cut off at a third\n(see-through): the piece H(T) remains'); lab(pr, ax)
    ex = [(c + 0.55 * (c.mean(0) - ctr), gry) for c in corners]
    im, pr = render(opaque=[(H, red)] + ex, R=R, lim=lim, center=ctr)
    show(fig, [0.666, 0.02, 0.333, 0.84], im, 'pulled apart: H(T), a heptahedron with 3 triangles,\n3 pentagons and 1 hexagon, and the three corners')
    save(fig, 'FIG-construction.png')

# ---------------- Figure 2: one cone, whole shells 0 to 3 ----------------
def fig2():
    s = BYN['triangular bipyramid (J12)']; X, _ = frame(s, 0); c = s.base
    nrm = X.mean(0) / np.linalg.norm(X.mean(0)); R = view(nrm + np.array([0.35, -0.9, 0.25]))
    rays = [(np.zeros(3), 2.75 * Xi, hx(DIM), 0.9) for Xi in X]
    allv = [piece(X, p) for p in comps(3)] + [np.zeros((1, 3))]
    ctr = np.vstack(allv).mean(0) * 0.7; lim = fit_lim(allv + [2.75 * X], R, ctr, 1.04)
    fig = plt.figure(figsize=(12, 4.0), facecolor=BG)
    for n in range(4):
        items = [(piece(X, p), c) for p in comps(n)] + [(piece(X, p, True), pale(c)) for p in comps(n - 1)]
        nm, nt = len(comps(n)), len(comps(n - 1))
        assert nm == (n + 1) * (n + 2) // 2 and nt == n * (n + 1) // 2 and nm + nt == (n + 1) ** 2
        im, pr = render(opaque=items, lines=rays, points=[(np.zeros(3), FG, 3)], R=R, lim=lim, center=ctr, W=640)
        ax = show(fig, [0.25 * n, 0.17, 0.25, 0.72], im, f'whole shell {n}' + (': the body' if n == 0 else ''),
                  f'{nm} moved + {nt} turned = {nm + nt}')
        if n == 0: ax.text(*(pr(np.zeros(3)) + np.array([-22, 6])), 'O', color=FG, fontsize=10, ha='center')
    fig.legend(handles=[Patch(color=c, label='pieces H(T) moved by n₁a₁ + n₂a₂ + n₃a₃, n₁ + n₂ + n₃ = n'),
                        Patch(color=pale(c), label='turned window pieces H′(T), m₁ + m₂ + m₃ = n − 1'),
                        Line2D([], [], color=DIM, lw=1, label='rays of the cone')],
               loc='lower center', ncol=3, frameon=False, labelcolor=FG, fontsize=8.5)
    save(fig, 'FIG-cone-shells.png')

# ---------------- Figure 3: the eight solids cut from O ----------------
def fig3():
    fig = plt.figure(figsize=(12, 7.4), facecolor=BG); lim = 1.12 * max(np.abs(s.V @ VIEW.T)[:, :2].max() for s in SOLS)
    vcol = [hx(NEU[0]), hx(NEU[1])]
    for k, s in enumerate(SOLS):
        gl = [(np.vstack([s.V[list(f)], 0.985 * s.V[list(f)]]), s.colour[fi], 0.16) for fi, f in enumerate(s.faces)]
        lines = [(s.V[a], s.V[b], shade(s.base, 1.5), 1.0) for a, b in sorted({(min(p, q), max(p, q)) for f in s.faces for p, q in zip(f, f[1:] + f[:1])})]
        lines += [(np.zeros(3), v, hx(DIM), 0.6) for v in s.V]
        pts = [(s.V[i], vcol[j], 4) for j, C in enumerate(s.vcls) for i in C] + [(np.zeros(3), hx(GOLD), 3)]
        im, _ = render(glass=gl, lines=lines, points=pts, R=VIEW, lim=lim, W=560)
        vc = ' + '.join(str(len(C)) for C in s.vcls)
        sh = ' and '.join(str(len(x)) for x in s.shapes)
        txt = f'{s.label}\nV, E, F = {s.Vn}, {s.E}, {s.F} · vertices {vc}\n' + (f'faces of the two shapes: {sh}' if len(s.shapes) == 2 else 'one shape of piece')
        show(fig, [0.25 * (k % 4), 0.555 - 0.465 * (k // 4) + 0.06, 0.25, 0.33], im, None, txt, fs=8.6)
    fig.legend(handles=[Line2D([], [], marker='o', ls='', color=NEU[0], label='vertices nearest O'),
                        Line2D([], [], marker='o', ls='', color=NEU[1], label='vertices at the second distance'),
                        Line2D([], [], marker='o', ls='', color=GOLD, label='the centre O'),
                        Line2D([], [], color=DIM, lw=1, label='edges OX of the centre tetrahedra')],
               loc='lower center', ncol=4, frameon=False, labelcolor=FG, fontsize=8.5)
    save(fig, 'FIG-solids.png')

# ---------------- Figure 4: the eleven pieces ----------------
def fig4():
    cells = []
    for s in SOLS:
        for k, fis in enumerate(s.shapes):
            X, f = frame(s, fis[0]); c = s.colour[fis[0]]
            n = np.cross(X[1] - X[0], X[2] - X[0]); n /= np.linalg.norm(n)
            u = X[2] - X.mean(0); u -= (u @ n) * n; u /= np.linalg.norm(u); w = np.cross(n, u)
            M = np.array([w, -u, n])          # hexagon up (n to +z), mirror plane left-right
            T = np.vstack([np.zeros(3), X]) @ M.T; H = piece(X) @ M.T; ctr = T.mean(0)
            cells.append((s, k, T - ctr, H - ctr, c, len(fis)))
    assert len(cells) == 11
    R = view([0.30, -0.80, 0.52]); lim = 1.04 * max(fit_lim([T], R, pad=1.0, aspect=0.62) for _, _, T, _, _, _ in cells)
    fig = plt.figure(figsize=(12, 7.4), facecolor=BG)
    for j, (s, k, T, H, c, nf) in enumerate(cells):
        im, pr = render(opaque=[(H, c)], glass=[(T, shade(c, 1.4), 0.10)], lines=glass_lines(T, shade(c, 1.5), 0.9), R=R, lim=lim, W=520, aspect=0.62)
        show(fig, [0.25 * (j % 4), 0.712 - 0.325 * (j // 4), 0.25, 0.258], im, None, f'{s.label}\n{nf} faces · {LABEL1[s.name][k]}', fs=8.8)
    fig.text(0.875, 0.20, 'squared distances from O to the three\ncorners of the face, edge 1\n\n'
             'snub disphenoid: a = (2 − q)/4 = 0.457744…,\nb = (1 + s²)/4 = 0.864547… (q, s as in Table 1)\n\n'
             'gyroelongated square bipyramid:\nc = 1/2 + √2/8',
             color=DIM, fontsize=8.6, va='center', ha='center', linespacing=1.4)
    save(fig, 'FIG-pieces.png')

# ---------------- Figure 5: the bodies ----------------
def fig5():
    fig = plt.figure(figsize=(12, 6.9), facecolor=BG); lim = 1.10 * max(np.abs(s.V @ VIEW.T)[:, :2].max() for s in SOLS)
    for k, s in enumerate(SOLS):
        items, nm, nt = shell_items(s, 0); assert nm == s.F and nt == 0
        im, _ = render(opaque=items, glass=[(s.V, shade(s.base, 1.4), 0.13)], lines=glass_lines(s.V, shade(s.base, 1.6), 0.9), R=VIEW, lim=lim, W=560)
        sh = '' if len(s.shapes) == 1 else ' (' + ' and '.join(str(len(x)) for x in s.shapes) + ')'
        show(fig, [0.25 * (k % 4), 0.52 - 0.46 * (k // 4) + 0.04, 0.25, 0.40], im, None, f'{s.label}\n{s.F} pieces{sh}', fs=8.8)
    save(fig, 'FIG-bodies.png')

# ---------------- Figure 6: the two relations of Proposition 5 ----------------
def fig6():
    b = BYN['triangular bipyramid (J12)']; X = b.X; e2 = b.elen * b.elen
    tetA, tetB = [0, 1, 2, 3], [4, 1, 2, 3]       # J12 = the regular tetrahedron and its mirror image in the face 1 2 3
    for t in (tetA, tetB):
        assert all(sq([X[i][k] - X[j][k] for k in range(3)]) == e2 for i, j in itertools.combinations(t, 2))
    j = BYN['triaugmented triangular prism (J51)']; Y = j.X; f2 = j.elen * j.elen
    prism = list(range(6))
    assert all(sq([Y[i][k] - Y[jj][k] for k in range(3)]) == f2 for i, jj in [(0, 1), (1, 2), (2, 0), (3, 4), (4, 5), (5, 3), (0, 3), (1, 4), (2, 5)])
    pyr = []
    for a in (6, 7, 8):
        base = [i for i in prism if sq([Y[a][k] - Y[i][k] for k in range(3)]) == f2]; assert len(base) == 4; pyr.append(base + [a])
        assert sorted(i // 3 for i in base) == [0, 0, 1, 1]          # two corners of each end triangle: a square face
    assert sorted(tuple(sorted(p[:4])) for p in pyr) == [(0, 1, 3, 4), (0, 2, 3, 5), (1, 2, 4, 5)]
    red, yel, gry = hx('#cd3e28'), hx('#e8c852'), hx(NEU[3])
    fig = plt.figure(figsize=(12, 4.5), facecolor=BG)
    V = b.V; e1 = V[4] - V[0]; e1 /= np.linalg.norm(e1); e2 = V[1] - V[[1, 2, 3]].mean(0); e2 /= np.linalg.norm(e2)
    V = V @ np.array([e1, e2, np.cross(e1, e2)]).T; ax_ = np.array([1.0, 0, 0]); A, B = V[tetA], V[tetB]   # axis along x
    R = view([0.30, -1.0, 0.45]); lim = fit_lim([V + 0.3 * ax_, V - 0.3 * ax_], R, V.mean(0), 1.15)
    im, _ = render(opaque=[(A, red), (B, red)], glass=[(V, shade(b.base, 1.3), 0.15)], lines=glass_lines(V, shade(b.base, 1.6), 1.0), R=R, lim=lim, center=V.mean(0), W=520)
    show(fig, [0.0, 0.12, 0.25, 0.72], im, 'triangular bipyramid J12 (see-through)\nas two regular tetrahedra', fs=9)
    im, _ = render(opaque=[(A - 0.28 * ax_, red), (B + 0.28 * ax_, red)], R=R, lim=lim, center=V.mean(0), W=520)
    show(fig, [0.25, 0.12, 0.25, 0.72], im, 'pulled apart:\nD(J12) = 2 D(tetrahedron)', fs=9)
    W_ = j.V; P = W_[prism]; ctr = P.mean(0)
    def out(p): d = W_[p[4]] - ctr; d[2] = 0; return 0.45 * d / np.linalg.norm(d)
    ex = [(P, gry)] + [(W_[p] + out(p), yel) for p in pyr]
    R2 = view([0.25, -0.55, 1.0]); lim2 = fit_lim([v for v, _ in ex], R2, ctr, 1.08)
    im, _ = render(opaque=ex, R=R2, lim=lim2, center=ctr, W=520)
    show(fig, [0.5, 0.12, 0.25, 0.72], im, 'a right prism with equal edges (D = 0)\nand three half octahedra, pulled apart', fs=9)
    im, _ = render(opaque=[(P, gry)] + [(W_[p], yel) for p in pyr], glass=[(W_, shade(j.base, 1.3), 0.15)], lines=glass_lines(W_, shade(j.base, 1.6), 1.0),
                   R=R2, lim=lim2, center=ctr, W=520)
    show(fig, [0.75, 0.12, 0.25, 0.72], im, 'together the triaugmented triangular prism\nJ51 (see-through): D(J51) = −3 D(tetrahedron)', fs=9)
    fig.legend(handles=[Patch(color=red, label='regular tetrahedra'), Patch(color=yel, label='half octahedra'),
                        Patch(color=gry, label='the prism (not a Platonic solid)')], loc='lower center', ncol=3, frameon=False, labelcolor=FG, fontsize=8.5)
    save(fig, 'FIG-dehn-relations.png')

# ---------------- Figure 7: where the Dehn invariant goes ----------------
def fig7():
    fig = plt.figure(figsize=(12, 3.9), facecolor=BG)
    for k, nm in enumerate(['triangular bipyramid (J12)', 'icosahedron']):
        s = BYN[nm]; items, _, _ = shell_items(s, 0); cor = []
        for fi in range(s.F):
            X, _ = frame(s, fi); T = np.vstack([np.zeros(3), X])
            cor += [np.array([Xi + (Y - Xi) / 3 for Y in T]) for Xi in X]
        assert len(cor) == 3 * s.F
        lim = 1.55 * np.abs(s.V @ VIEW.T)[:, :2].max()
        im, _ = render(opaque=items, glass=[(c, pale(s.base), 0.35) for c in cor], lines=glass_lines(s.V, shade(s.base, 1.6), 0.8), R=VIEW, lim=lim, W=520)
        show(fig, [0.5 * k, 0.03, 0.25, 0.78], im, f'{s.label}: the body ({s.F} pieces)\nand the {3 * s.F} corners cut away, in place', fs=9)
        ex = [(c + 0.50 * c.mean(0), pale(s.base)) for c in cor]
        im, _ = render(opaque=items + ex, R=VIEW, lim=lim, W=520)
        show(fig, [0.5 * k + 0.25, 0.03, 0.25, 0.78], im, f'pulled apart: the {3 * s.F} corners carry\nthe whole Dehn invariant of the solid', fs=9)
    save(fig, 'FIG-dehn-corners.png')

# ---------------- Figure 8: the half-turn ----------------
def halfturn_exact():
    """for each of the eleven shapes: H'(T), the point reflection of H(T) in the centre C of its parallelepiped, equals H(T)
    turned by a half-turn about the line through C parallel to the side X1 X2 of the face (|O X1| = |O X2|); exact"""
    done = 0
    for s in SOLS:
        for fis in s.shapes:
            _, f = frame(s, fis[0]); Fd = s.Fd; c0 = Fd.const(0); Xe = [s.X[i] for i in f]
            assert s.vd2[f[0]] == s.vd2[f[1]]
            A = [[x * Fr(2, 3) for x in Xi] for Xi in Xe]
            pt = lambda sv: [sum((A[i][m] * sv[i] for i in range(3)), c0) for m in range(3)]
            H = [pt(o) for o in OFFR]; C = pt((Fr(1, 2),) * 3); Hp = [[C[m] * 2 - p[m] for m in range(3)] for p in H]
            u = [(Xe[0][m] - Xe[1][m]) / s.elen for m in range(3)]; assert sq(u) == Fd.const(1)
            def turn(p):
                w = [p[m] - C[m] for m in range(3)]; d = u[0] * w[0] + u[1] * w[1] + u[2] * w[2]
                return [C[m] + u[m] * d * 2 - w[m] for m in range(3)]
            for p in H: assert sum(all(a == b for a, b in zip(turn(p), q)) for q in Hp) == 1
            done += 1
    assert done == 11
def fig8():
    halfturn_exact()
    s = BYN['triangular bipyramid (J12)']; X, _ = frame(s, 0); c = s.base
    H = piece(X); Hp = piece(X, turned=True); A = (2 / 3) * X; C = A.sum(0) / 2
    u = (X[0] - X[1]) / np.linalg.norm(X[0] - X[1])
    Pp = np.array([np.array(o) @ A for o in itertools.product((0, 1), repeat=3)])
    axis = (C - 0.95 * u, C + 0.95 * u, hx(GOLD), 1.6)
    R = view([0.25, -0.9, 0.45]); lim = fit_lim([Pp, C + 0.95 * u, C - 0.95 * u], R, C, 1.12)
    fig = plt.figure(figsize=(12, 4.3), facecolor=BG)
    im, _ = render(opaque=[(H, c)], lines=[axis] + glass_lines(Pp, hx(DIM), 0.7), R=R, lim=lim, center=C, W=560)
    show(fig, [0.0, 0.03, 0.333, 0.80], im, 'the piece H(T) of the triangular bipyramid,\nthe half s₁ + s₂ + s₃ ≤ 3/2 of its parallelepiped')
    im, _ = render(opaque=[(Hp, pale(c))], lines=[axis] + glass_lines(Pp, hx(DIM), 0.7), R=R, lim=lim, center=C, W=560)
    show(fig, [0.333, 0.03, 0.333, 0.80], im, 'turned by a half-turn about the axis (gold)\nit is H′(T), the other half')
    gap = 0.10 * (H.mean(0) - Hp.mean(0))
    im, _ = render(opaque=[(H + gap, c), (Hp - gap, pale(c))], lines=[axis], R=R, lim=lim, center=C, W=560)
    show(fig, [0.666, 0.03, 0.333, 0.80], im, 'together, slightly apart:\nthe parallelepiped O + Σ sᵢaᵢ, 0 ≤ sᵢ ≤ 1')
    save(fig, 'FIG-half-turn.png')

# ---------------- Figures 9 and 10: whole shells 1 and 2 ----------------
def fig_shell(n, name):
    fig = plt.figure(figsize=(12, 6.9), facecolor=BG)
    data = [shell_items(s, n) for s in SOLS]
    lim = 1.04 * max(np.abs(np.vstack([v for v, _ in it]) @ VIEW.T)[:, :2].max() for it, _, _ in data)
    for k, (s, (items, nm, nt)) in enumerate(zip(SOLS, data)):
        im, _ = render(opaque=items, R=VIEW, lim=lim, W=600)
        show(fig, [0.25 * (k % 4), 0.52 - 0.46 * (k // 4) + 0.04, 0.25, 0.40], im, None, f'{s.label}\n{nm} moved + {nt} turned = {nm + nt}', fs=8.8)
    save(fig, name)

# ---------------- Figure 11: the corners of one closed cone ----------------
def cone_sets(n, filled):
    offs = [(0, 0, 0)] + [tuple(2 * (k == x) for k in range(3)) for x in range(3)] + \
           [tuple(2 * (k == x) + (k == y) for k in range(3)) for x in range(3) for y in range(3) if x != y]
    assert len(offs) == 10
    P = set()
    for m in (range(n + 1) if filled else [n]):
        for p in comps(m): P |= {tuple(2 * p[i] + o[i] for i in range(3)) for o in offs}
        for p in comps(m - 1): P |= {tuple(2 * p[i] + 2 - o[i] for i in range(3)) for o in offs}
    return P
def fig11():
    for n in range(7):            # the six counts of the proof of Theorem 2, and the totals of all eight solids
        for filled in (False, True):
            P = cone_sets(n, filled); c = len(P); w = sum(1 for t in P if t[2] == 0); r = sum(1 for t in P if t[1] == t[2] == 0)
            if filled: assert (6 * c, 2 * w, r) == (4 * n ** 3 + 39 * n ** 2 + 89 * n + 60, (n + 2) * (3 * n + 5), n + 2)
            else: assert (2 * c, w, r) == (9 * n * n + 33 * n + 20, 6 * n + 5, 2) and ((0, 0, 0) in P) == (n == 0)
            for s in SOLS:
                tot = s.F * c - s.E * w + s.Vn * r - (1 if (0, 0, 0) in P else 0)
                assert tot == CNT[s.name]['corners_filled_build' if filled else 'corners_per_whole_shell'][n]
    s = BYN['triangular bipyramid (J12)']; X, _ = frame(s, 0); n = 2
    nrm = X.mean(0) / np.linalg.norm(X.mean(0)); R = view(nrm + np.array([0.35, -0.9, 0.25]))
    place = lambda t: (np.array(t, float) / 3) @ X
    kinds = [hx(NEU[0]), hx(NEU[1]), hx(NEU[2]), hx(GOLD)]
    fig = plt.figure(figsize=(12, 5.4), facecolor=BG)
    allp = np.array([place(t) for t in cone_sets(n, True)])
    ctr = allp.mean(0) * 0.8; lim = fit_lim([allp, 2.75 * X], R, ctr, 1.06)
    for k, filled in enumerate((False, True)):
        P = sorted(cone_sets(n, filled)); cnt = [0, 0, 0, 0]; pts = []
        for t in P:
            zc = sum(x == 0 for x in t); cnt[zc] += 1; pts.append((place(t), kinds[zc], 4.2))
        ms = range(n + 1) if filled else [n]
        items = [(piece(X, p), s.base) for m in ms for p in comps(m)] + [(piece(X, p, True), pale(s.base)) for m in ms for p in comps(m - 1)]
        im, _ = render(glass=[(v, col, 0.13) for v, col in items], lines=[(np.zeros(3), 2.75 * Xi, hx(DIM), 0.9) for Xi in X],
                       points=pts, R=R, lim=lim, center=ctr, W=640)
        c = len(P); w = sum(1 for t in P if t[2] == 0); r = sum(1 for t in P if t[1] == t[2] == 0)
        o_ = cnt[3]; assert (c, w, r, o_) == ((61, 17, 2, 0) if not filled else (71, 22, 4, 1))
        assert cnt[2] == 3 * (r - o_) and cnt[1] == 3 * (w - 2 * r + o_) and sum(cnt) == c
        print('cone corners', 'filled' if filled else 'shell', n, 'c w r', c, w, r, 'inside/walls/rays/O', cnt, flush=True)
        ttl = ('whole shell 2' if not filled else 'filled build of depth 2') + ' in one closed cone (pieces see-through)'
        sub = f'c = {c} corners in the closed cone, w = {w} on one closed wall, r = {r} on one ray\n' + \
              f'inside the cone {cnt[0]}, inside the three walls {cnt[1]}, on the three rays {cnt[2]}' + (', and O' if cnt[3] else '')
        show(fig, [0.5 * k, 0.17, 0.5, 0.72], im, ttl, sub, fs=9.5)
    fig.legend(handles=[Line2D([], [], marker='o', ls='', color=NEU[0], label='inside the cone: in one cone'),
                        Line2D([], [], marker='o', ls='', color=NEU[1], label='inside a wall: in two cones and one wall'),
                        Line2D([], [], marker='o', ls='', color=NEU[2], label='on a ray: in as many cones as walls, one ray'),
                        Line2D([], [], marker='o', ls='', color=GOLD, label='O')],
               loc='lower center', ncol=4, frameon=False, labelcolor=FG, fontsize=8.5)
    save(fig, 'FIG-cone-corners.png')

# ---------------- Figure 12: distinct distances ----------------
def fig12():
    T4 = {'triangular bipyramid (J12)': [6, 15, 27, 37, 57, 84, 100, 131, 166, 182, 229, 282],
          'pentagonal bipyramid (J13)': [6, 18, 34, 55, 80, 110, 144, 183, 226, 274, 326, 383],
          'snub disphenoid (J84)': [7, 25, 50, 84, 127, 184, 240, 311, 393, 479, 574, 684],
          'triaugmented triangular prism (J51)': [6, 20, 39, 63, 94, 127, 170, 219, 264, 329, 395, 448],
          'gyroelongated square bipyramid (J17)': [6, 20, 39, 63, 94, 132, 170, 219, 276, 329, 395, 473]}
    D = {nm: GEO[nm]['distinct_distances_per_whole_shell'] for nm in T4}
    assert all(len(D[nm]) == 25 and D[nm][:12] == T4[nm] for nm in T4)
    a, b = D['triaugmented triangular prism (J51)'], D['gyroelongated square bipyramid (J17)']
    diff = [n for n in range(25) if a[n] != b[n]]; assert diff == [5, 8, 11, 14, 17, 20, 23] and 25 - len(diff) == 18
    fig, axs = plt.subplots(1, 2, figsize=(12, 4.4), facecolor=BG, gridspec_kw=dict(width_ratios=[1.25, 1]))
    ns = np.arange(25)
    for nm in T4:
        s = BYN[nm]; axs[0].plot(ns[1:], np.array(D[nm][1:]) / ns[1:] ** 2, 'o-', color=s.base, ms=3.2, lw=1.2, label=s.label)
    axs[0].set_xlabel('whole shell n', color=DIM); axs[0].set_ylabel('distinct distances / n²', color=DIM, fontsize=9)
    axs[0].legend(frameon=False, labelcolor=FG, fontsize=8)
    axs[0].set_title('distinct distances from O among the corners of whole shell n,\ndivided by n², n = 1 to 24', color=FG, fontsize=9.5)
    sa, sb = BYN['triaugmented triangular prism (J51)'], BYN['gyroelongated square bipyramid (J17)']
    axs[1].bar(ns - 0.2, a, 0.4, color=sa.base, label='triaugmented triangular prism J51')
    axs[1].bar(ns + 0.2, b, 0.4, color=sb.base, label='gyroelongated square bipyramid J17')
    for n in diff: axs[1].text(n, max(a[n], b[n]) + 40, f'{b[n] - a[n]:+d}', color=FG, fontsize=7, ha='center')
    axs[1].set_xlabel('whole shell n', color=DIM)
    axs[1].set_title('J51 and J17: equal at 18 of the shells 0 to 24; the differences\nJ17 − J51 at n = 5, 8, 11, 14, 17, 20, 23', color=FG, fontsize=9.5)
    axs[1].legend(frameon=False, labelcolor=FG, fontsize=8, loc='upper left')
    for ax in axs:
        ax.set_facecolor(BG); ax.tick_params(colors=DIM, labelsize=8)
        for sp in ax.spines.values(): sp.set_color('#55555f')
        ax.grid(color='#2a2a33', lw=0.5)
    plt.subplots_adjust(left=0.06, right=0.99, top=0.85, bottom=0.12, wspace=0.16)
    save(fig, 'FIG-distances.png')

FIGS = {1: fig1, 2: fig2, 3: fig3, 4: fig4, 5: fig5, 6: fig6, 7: fig7, 8: fig8,
        9: lambda: fig_shell(1, 'FIG-whole-shell-1.png'), 10: lambda: fig_shell(2, 'FIG-whole-shell-2.png'), 11: fig11, 12: fig12}
for k in sorted(WHICH): FIGS[k]()
print('FINAL ok', sorted(WHICH))
