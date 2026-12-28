"""Part VII (28 Dec 2026): drawing-first check of Fig. 6 (12-I to 12-IV) with the shared three-view fitter (p7_views.py) and the
exact honeycomb cells of p7_honeycomb.py. Each panel of Fig. 6 (page 84, rendered at 300 dpi as p6-06.png) has a top view, a
pictorial front view below it and a side view beside it. Models: 12-I pencil cube (Fig. 1 of the paper: a cube with a square
pyramid of height h on two opposite faces), 12-II / 12-II-0 rectangle cells, 12-III / 12-III-0 rhomb cells, 12-IV the rhombic
dodecahedron (cell with rise = half-side, H = 0). Free shape parameters per model; view, tilt, turn, scale, offsets free.
Control: each panel is also fitted with the 12-IV model (a different shape must fit worse). FINAL ok when every panel's own
model fits under 4 px and beats the control. With Claude (Anthropic)."""
import sys, os, numpy as np
from PIL import Image
from fractions import Fraction as Fr
exec(open('p7_views.py').read())
src = open('p7_honeycomb.py').read(); g = {}; exec(src[:src.index('rows = {')], g); cell = g['cell']
PAGE = np.array(Image.open(sys.argv[1] if len(sys.argv) > 1 else 'p6-06.png').convert('L')) < 128
# panel boxes on the 300-dpi page (x0, y0, x1, y1), drawings only (labels excluded); read from the page at 1/2.036 scale
K = 2.036
BOX = {'12-I': (130, 255, 375, 435), '12-II': (510, 235, 745, 440), '12-II-0': (145, 590, 375, 775),
       '12-III': (535, 570, 765, 770), '12-III-0': (135, 940, 365, 1120), '12-IV': (530, 860, 790, 1150)}
# Fig. 7 (page 85, p7-07.png; 28 Dec): 12-V, 12-V-0 (Part IV exact_xx.cell, trapezoid with c + g = 2, the cells that tile) and 12-VII
# (parallelogram honeycomb cell); 12-VI, 12-VI-0, 12-VII-0 were fitted on 27 Dec (steps 1 and 7)
if 'p7-07' in (sys.argv[1] if len(sys.argv) > 1 else ''):
    K = 2.083; BOX = {'12-V': (148, 262, 362, 447), '12-V-0': (528, 268, 742, 432), '12-VII': (178, 878, 372, 1032)}
if 'p8-08' in (sys.argv[1] if len(sys.argv) > 1 else ''):   # Fig. 8 (page 86 at 600 dpi): 12-VIII, half the truncated octahedron
    K = 5700 / 900; BOX = {'12-VIII': (205, 105, 375, 300)}
from scipy.spatial import HalfspaceIntersection
from scipy.optimize import linprog
sys.path.insert(0, 'p4')
def hpoly(H):                # float corners of {x : n.x <= d}
    A = np.array([[float(v) for v in n] for n, d in H]); b = np.array([float(d) for n, d in H])
    nr = np.linalg.norm(A, axis=1); lp = linprog(np.r_[0, 0, 0, -1], A_ub=np.c_[A, nr], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if not lp.success or lp.x[3] < 1e-6: raise ValueError('empty')
    return HalfspaceIntersection(np.c_[A, -b], lp.x[:3]).intersections
def trap(p):                 # 12-V: c (g = 2 - c), T, B, k, k'
    import exact_xx as X
    c, T, B, k, kk = p; H, A_, K_ = X.cell(Fr(c), 2 - Fr(c), Fr(T), Fr(B), Fr(k), Fr(kk)); return hpoly(H)
def para(p):                 # 12-VII: parallelogram u = (1,0), v = (a, B); half-height H; rises rt, rb; centred
    a, B, H, rt, rb = p; return np.array(cell((1, 0), (Fr(a), Fr(B)), Fr(H), Fr(rt), Fr(rb)), float)
# FIX 28 Dec: the true rhombic dodecahedron (corners (+-1, +-1, +-1) and the permutations of (+-2, 0, 0)); the earlier 'RD' was
# cell((1, 0), (0, 1), 0, 1, 1), the equal honeycomb cell = the RD squashed across its 4-fold axis by 1/sqrt 2, on which (1, 1, 1)
# is not a 3-fold axis
RDV = np.array([(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)] + [tuple(s * (i == j) * 2 for j in range(3)) for i in range(3) for s in (1, -1)], float)
def sweep(axis):         # DICTO's Polyhedral Stretching Theorem (#49): the solid swept along a segment (Minkowski sum), length p[0]
    a = np.array(axis, float) / np.linalg.norm(axis)
    def mk(p):
        V = RDV; W = np.r_[V, V + p[0] * a]
        from scipy.spatial import ConvexHull as CH
        return W[np.unique(CH(W).vertices)]
    return mk
def halfto(p):            # 12-VIII: truncated octahedron (perms of (0, +-1, +-2)) halved by a plane through the 4-fold z-axis at angle p[0]
    H = [((sx, 0, 0), 2) for sx in (1, -1)] + [((0, sy, 0), 2) for sy in (1, -1)] + [((0, 0, sz), 2) for sz in (1, -1)]
    H += [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
    # 28 Dec: VIII_UP=x stands a 4-fold axis NOT in the cut plane upright (plane through the x-axis), as Goldberg's full-octagon top view
    # of Fig. 8 needs; the fixed-pose starts only ever stand the cell's z-axis upright. Faces: Goldberg's row (1,0,4,1,5,1) either way.
    n = (0.0, np.cos(p[0]), np.sin(p[0])) if os.environ.get('VIII_UP') == 'x' else (np.cos(p[0]), np.sin(p[0]), 0.0)
    H += [(n, 0.0)]
    return hpoly(H)
def trd(p):             # 12-IV twisted: trapezo-rhombic dodecahedron = Voronoi cell of hcp (RD with one half turned 60 deg about the
    # 3-fold axis z), stretched by p[0] along z; neighbours: 6 in the plane, 3 above and 3 below at the SAME xy (hcp; fcc would turn them)
    h = np.sqrt(2 / 3) * p[0]; N = [(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), 0.0) for k in range(6)]
    for k in range(3):
        a = np.pi / 6 + 2 * np.pi * k / 3; r = 1 / np.sqrt(3); N += [(r * np.cos(a), r * np.sin(a), h), (r * np.cos(a), r * np.sin(a), -h)]
    return hpoly([(n, float(np.dot(n, n)) / 2) for n in N])
def pencil(p):          # Goldberg's pencil cube: cube [-1,1]^3 + pyramids of height 1 (cube exploded from its centre), apexes (0,0,+-2);
    # his family: compressed or expanded by factor p[0] along x = y = z (Fig. 1 compressed; p[0] = 1 the plain pencil cube)
    V = np.array([(sx, sy, sz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)] + [(0, 0, 2), (0, 0, -2)], float)
    n = np.ones(3) / np.sqrt(3); return V + (p[0] - 1) * np.outer(V @ n, n)
def rect(p):            # rectangle cell: sides 2, 2B; half-height H; rises rt, rb; centred
    B, H, rt, rb = p; return np.array(cell((1, 0), (0, B), H, rt, rb), float)
def rhomb(p):           # rhomb cell, diagonals 2, 2B; ridge point offset (b, a) on top and bottom
    B, H, rt, rb, b, a = p; return np.array(cell((Fr(1, 2), Fr(B) / 2), (Fr(1, 2), -Fr(B) / 2), H, rt, rb, (b, a), (b, a)), float)
def rd(p):              # rhombic dodecahedron in Goldberg's family: stretched by p[0] along x = y = z (a 3-fold axis)
    V = RDV; n = np.ones(3) / np.sqrt(3); return V + (p[0] - 1) * np.outer(V @ n, n)
# fit 2 (28 Dec): the front view may also turn about its vertical image axis by phi (x[10]); Goldberg turns the rhomb cells
class Panel6(Panel):
    def raster(self, P, x, half=False):
        ang, e, psi, s_, tx, ty, fy, sx = x[0:3], x[3], x[4], x[5], x[6], x[7], x[8], x[9]; phi = x[10] if len(x) > 10 else 0.0
        k = 0.5 if half else 1.0; D = self.Dh if half else self.D
        R = rotm(*ang); F, S = views(R, e, psi)
        F2 = np.array([np.cos(phi) * F[0] + np.sin(phi) * F[2], F[1], -np.sin(phi) * F[0] + np.cos(phi) * F[2]])
        S = np.array([np.cos(psi) * F2[0] + np.sin(psi) * F2[2], F2[1], -np.sin(psi) * F2[0] + np.cos(psi) * F2[2]])
        FL = facelist(P); im = Image.new('L', (D.shape[1], D.shape[0]), 0); dr = ImageDraw.Draw(im); w = 1 if half else 2
        # BELOW=1 (28 Dec): the upper view is the view from BELOW (first-angle layout: the view placed above the front is seen from
        # beneath), i.e. the top frame turned 180 deg about its horizontal image axis; symmetric solids cannot tell the two apart
        Rt = np.array([R[0], -R[1], -R[2]]) if os.environ.get('BELOW') else R
        draw(dr, P, FL, Rt, s_ * k, np.array([tx, ty]) * k, self.hidden, w)
        draw(dr, P, FL, F2, s_ * k, np.array([tx, fy]) * k, self.hidden, w)
        draw(dr, P, FL, S, s_ * k, np.array([sx, fy]) * k, self.hidden, w)
        return np.array(im) > 0
MODELS = {'12-I': (pencil, [(0.7,), (1.0,), (1.4,)], [(0.2, 3)]),
          '12-II': (rect, [(0.5, 0.3, 0.4, 0.4), (0.7, 0.5, 0.5, 0.5)], [(0.1, 2), (0.01, 2), (0.05, 2), (0.05, 2)]),
          '12-II-0': (lambda p: rect((p[0], 0, p[1], p[2])), [(0.5, 0.4, 0.4), (0.7, 0.5, 0.5)], [(0.1, 2), (0.05, 2), (0.05, 2)]),
          '12-III': (rhomb, [(0.6, 0.3, 0.4, 0.4, 0, 0), (0.6, 0.3, 0.4, 0.4, 0.2, 0.1)], [(0.1, 3), (0.01, 2), (0.05, 2), (0.05, 2), (-0.6, 0.6), (-0.6, 0.6)]),
          '12-III-0': (lambda p: rhomb((p[0], 0, p[1], p[2], p[3], p[4])), [(0.6, 0.4, 0.4, 0, 0), (0.6, 0.4, 0.4, 0.2, 0.1)], [(0.1, 3), (0.05, 2), (0.05, 2), (-0.6, 0.6), (-0.6, 0.6)]),
          '12-IV': (rd, [(1.0,), (0.7,)], [(0.2, 3)]),
          'RDhex': (sweep((1, 1, 1)), [(0.8,), (1.6,)], [(0.01, 4)]),
          'RDsweep4': (sweep((0, 0, 1)), [(0.8,), (1.6,)], [(0.01, 4)]),
          '12-VIII': (halfto, [(0.25,), (-0.25,), (0.4,), (-0.4,)], [(-np.pi / 4 + 0.01, np.pi / 4 - 0.01)]),
          'TRD': (trd, [(1.0,), (0.8,), (1.25,)], [(0.2, 3)]),
          '12-V': (trap, [(1.5, 1.0, 1.0, 0.33, 0.33), (1.3, 0.6, 0.6, 0.4, 0.4)], [(1.01, 1.99), (0.01, 3), (0.01, 3), (0.05, 2), (0.05, 2)]),
          '12-V-0': (lambda p: trap((p[0], 0, 0, p[1], p[2])), [(1.5, 0.33, 0.33), (1.3, 0.4, 0.4)], [(1.01, 1.99), (0.05, 2), (0.05, 2)]),
          '12-VII': (para, [(0.5, 0.6, 0.3, 0.4, 0.4), (0.3, 0.5, 0.2, 0.3, 0.3)], [(-1, 1), (0.1, 2), (0.01, 2), (0.05, 2), (0.05, 2)])}
def xstarts(W, H):
    s0 = W / 5.0; out = []
    for a in (0, np.pi / 4, np.pi / 2, 3 * np.pi / 4):
        for b in ((0, np.pi / 2, np.arccos(1 / np.sqrt(3)), np.pi - np.arccos(1 / np.sqrt(3)), np.pi) if AXIS else (0, np.pi)):   # fit 3: the main axis may lie down (12-I) or sit 54.7 deg off (12-IV, a 3-fold axis up)
            for e in (0.0, 0.5, 0.8, 1.1):
                for psi in (np.pi / 2, -np.pi / 2):
                    for phi in ((0.0, 0.5, -0.5) if PHI else (0.0,)): out.append((a, b, 0.0, e, psi, s0, W * 0.3, H * 0.2, H * 0.68, W * 0.78, phi))
    return out
from scipy.spatial.transform import Rotation as Rot
def hand_starts(name, W, H):   # fit 4: poses built from Goldberg's text and drawing, only the spin about the named axis searched
    out = []; s0 = W / 5.0
    for sp in np.arange(0, 2 * np.pi, np.pi / 12):
        if name == '12-I':      # pencil axis (model z) along the image x axis; spin about it
            c_, s_ = np.cos(sp), np.sin(sp); M = np.array([[0, 0, 1], [c_, s_, 0], [-s_, c_, 0]], float)
        else:                   # 12-IV: the stretched 3-fold axis (1,1,1) along the viewing direction R[2]; spin about it
            z = np.ones(3) / np.sqrt(3); x0 = np.array([1, -1, 0]) / np.sqrt(2); y0 = np.cross(z, x0)
            x = np.cos(sp) * x0 + np.sin(sp) * y0; M = np.array([x, np.cross(z, x), z])
        g_, b_, a_ = Rot.from_matrix(M).as_euler('ZYZ')
        assert np.allclose(rotm(a_, b_, g_), M, atol=1e-9)
        for e in (0.0, 0.2, 0.4, -0.2):
            for psi in (np.pi / 2, -np.pi / 2):
                for sc in (W / 5.0, W / 8.0):
                    out.append((a_, b_, g_, e, psi, sc, W * 0.3, H * 0.2, H * 0.68, W * 0.78, 0.0))
    return out
def sphere_starts(W, H, ndir=300, nspin=24):   # DICTO 28 Dec "spheres to rotate": every orientation on a coarse grid
    out = []; gold = np.pi * (3 - np.sqrt(5))
    for i in range(ndir):                    # Fibonacci sphere of top-view directions (both hemispheres)
        zc = 1 - 2 * (i + 0.5) / ndir; r = np.sqrt(1 - zc * zc); z = np.array([r * np.cos(gold * i), r * np.sin(gold * i), zc])
        x0 = np.cross(z, [0, 0, 1] if abs(z[2]) < 0.9 else [1, 0, 0]); x0 /= np.linalg.norm(x0); y0 = np.cross(z, x0)
        for j in range(nspin):
            sp = 2 * np.pi * j / nspin; x = np.cos(sp) * x0 + np.sin(sp) * y0; M = np.array([x, np.cross(z, x), z])
            g_, b_, a_ = Rot.from_matrix(M).as_euler('ZYZ')
            for e in (np.pi / 2, 1.25, 2.0, 2.9):     # tilts found so far: 1.544 (12-I), 2.905, 3.029, 3.066 (Fig. 7)
                for psi in (np.pi / 2, -np.pi / 2):
                    out.append((a_, b_, g_, e, psi, W / 6.0, W * 0.3, H * 0.2, H * 0.68, W * 0.78, 0.0))
    return out
def axis_starts(W, H, axis, nspin=24):     # top view locked down one axis (both senses); tilt and side turn on fine grids (28 Dec)
    out = []
    for sg in (1, -1):
        z = sg * np.array(axis, float) / np.linalg.norm(axis)
        x0 = np.cross(z, [0, 0, 1] if abs(z[2]) < 0.9 else [1, 0, 0]); x0 /= np.linalg.norm(x0); y0 = np.cross(z, x0)
        for j in range(nspin):
            sp = 2 * np.pi * j / nspin; x = np.cos(sp) * x0 + np.sin(sp) * y0; M = np.array([x, np.cross(z, x), z])
            g_, b_, a_ = Rot.from_matrix(M).as_euler('ZYZ')
            for e in np.linspace(0, np.pi, 13):
                for psi in np.linspace(-np.pi, np.pi, 16, endpoint=False):
                    out.append((a_, b_, g_, e, psi, W / 6.0, W * 0.3, H * 0.2, H * 0.68, W * 0.78, 0.0))
    return out
res = {}; ok = True
which = sys.argv[2].split(',') if len(sys.argv) > 2 else list(BOX)
PHI = len(sys.argv) > 3 and 'phi' in sys.argv[3]; AXIS = len(sys.argv) > 3 and 'axis' in sys.argv[3]; HAND = len(sys.argv) > 3 and 'hand' in sys.argv[3]; SPHERE = len(sys.argv) > 3 and 'sphere' in sys.argv[3]
for name in which:
    MODEL = MODELS[name.split(':')[1]] if ':' in name else None; name = name.split(':')[0]
    x0, y0, x1, y1 = (int(v * K) for v in BOX[name]); D = PAGE[y0:y1, x0:x1]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]   # even size for the half-size raster
    pan = Panel6(D, hidden=False); H_, W_ = D.shape
    mk, ps, pb = MODEL if MODEL else MODELS[name]
    AX3 = len(sys.argv) > 3 and 'ax111' in sys.argv[3]; AXZ = len(sys.argv) > 3 and 'ax001' in sys.argv[3]
    XS = axis_starts(W_, H_, (1, 1, 1)) if AX3 else axis_starts(W_, H_, (0, 0, 1)) if AXZ else sphere_starts(W_, H_) if SPHERE else (hand_starts(name, W_, H_) if (HAND and name in ('12-I', '12-IV')) else xstarts(W_, H_))
    best, npar = fit(pan, mk, ps, XS, pb, keep=(12 if SPHERE else 5), log=lambda m: print(f'  {name}: {m}', flush=True))
    mkc, psc, pbc = MODELS['12-IV'] if name != '12-IV' else MODELS['12-I']
    ctl, nc = fit(pan, mkc, psc, xstarts(W_, H_), pbc, keep=3, log=lambda m: None)
    good = best.fun < 4 and best.fun < ctl.fun; ok &= good
    print(f'{name}: own model {best.fun:.2f} px, params {np.round(best.x[:npar], 4)}; control {ctl.fun:.2f} px  {"MATCH" if good else "no match"}', flush=True)
    overlay(pan, mk(tuple(best.x[:npar])), best.x[npar:], f'ov_fig6_{name}.png')
print('FINAL ok' if ok else 'FINAL FAIL')
