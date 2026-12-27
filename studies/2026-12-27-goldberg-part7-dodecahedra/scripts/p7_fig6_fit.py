"""Part VII (28 Dec 2026): drawing-first check of Fig. 6 (12-I to 12-IV) with the shared three-view fitter (p7_views.py) and the
exact honeycomb cells of p7_honeycomb.py. Each panel of Fig. 6 (page 84, rendered at 300 dpi as p6-06.png) has a top view, a
pictorial front view below it and a side view beside it. Models: 12-I pencil cube (Fig. 1 of the paper: a cube with a square
pyramid of height h on two opposite faces), 12-II / 12-II-0 rectangle cells, 12-III / 12-III-0 rhomb cells, 12-IV the rhombic
dodecahedron (cell with rise = half-side, H = 0). Free shape parameters per model; view, tilt, turn, scale, offsets free.
Control: each panel is also fitted with the 12-IV model (a different shape must fit worse). FINAL ok when every panel's own
model fits under 4 px and beats the control. With Claude (Anthropic)."""
import sys, numpy as np
from PIL import Image
from fractions import Fraction as Fr
exec(open('p7_views.py').read())
src = open('p7_honeycomb.py').read(); g = {}; exec(src[:src.index('rows = {')], g); cell = g['cell']
PAGE = np.array(Image.open(sys.argv[1] if len(sys.argv) > 1 else 'p6-06.png').convert('L')) < 128
# panel boxes on the 300-dpi page (x0, y0, x1, y1), drawings only (labels excluded); read from the page at 1/2.036 scale
K = 2.036
BOX = {'12-I': (130, 255, 375, 435), '12-II': (510, 235, 745, 440), '12-II-0': (145, 590, 375, 775),
       '12-III': (535, 570, 765, 770), '12-III-0': (135, 940, 365, 1120), '12-IV': (530, 860, 790, 1150)}
def pencil(p):          # Goldberg's pencil cube: cube [-1,1]^3 + pyramids of height 1 (cube exploded from its centre), apexes (0,0,+-2);
    # his family: compressed or expanded by factor p[0] along x = y = z (Fig. 1 compressed; p[0] = 1 the plain pencil cube)
    V = np.array([(sx, sy, sz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)] + [(0, 0, 2), (0, 0, -2)], float)
    n = np.ones(3) / np.sqrt(3); return V + (p[0] - 1) * np.outer(V @ n, n)
def rect(p):            # rectangle cell: sides 2, 2B; half-height H; rises rt, rb; centred
    B, H, rt, rb = p; return np.array(cell((1, 0), (0, B), H, rt, rb), float)
def rhomb(p):           # rhomb cell, diagonals 2, 2B; ridge point offset (b, a) on top and bottom
    B, H, rt, rb, b, a = p; return np.array(cell((Fr(1, 2), Fr(B) / 2), (Fr(1, 2), -Fr(B) / 2), H, rt, rb, (b, a), (b, a)), float)
def rd(p):              # rhombic dodecahedron in Goldberg's family: stretched by p[0] along x = y = z (a 3-fold axis)
    V = np.array(cell((1, 0), (0, 1), 0, 1, 1), float); n = np.ones(3) / np.sqrt(3); return V + (p[0] - 1) * np.outer(V @ n, n)
# fit 2 (28 Dec): the front view may also turn about its vertical image axis by phi (x[10]); Goldberg turns the rhomb cells
class Panel6(Panel):
    def raster(self, P, x, half=False):
        ang, e, psi, s_, tx, ty, fy, sx = x[0:3], x[3], x[4], x[5], x[6], x[7], x[8], x[9]; phi = x[10] if len(x) > 10 else 0.0
        k = 0.5 if half else 1.0; D = self.Dh if half else self.D
        R = rotm(*ang); F, S = views(R, e, psi)
        F2 = np.array([np.cos(phi) * F[0] + np.sin(phi) * F[2], F[1], -np.sin(phi) * F[0] + np.cos(phi) * F[2]])
        S = np.array([np.cos(psi) * F2[0] + np.sin(psi) * F2[2], F2[1], -np.sin(psi) * F2[0] + np.cos(psi) * F2[2]])
        FL = facelist(P); im = Image.new('L', (D.shape[1], D.shape[0]), 0); dr = ImageDraw.Draw(im); w = 1 if half else 2
        draw(dr, P, FL, R, s_ * k, np.array([tx, ty]) * k, self.hidden, w)
        draw(dr, P, FL, F2, s_ * k, np.array([tx, fy]) * k, self.hidden, w)
        draw(dr, P, FL, S, s_ * k, np.array([sx, fy]) * k, self.hidden, w)
        return np.array(im) > 0
MODELS = {'12-I': (pencil, [(0.7,), (1.0,), (1.4,)], [(0.2, 3)]),
          '12-II': (rect, [(0.5, 0.3, 0.4, 0.4), (0.7, 0.5, 0.5, 0.5)], [(0.1, 2), (0.01, 2), (0.05, 2), (0.05, 2)]),
          '12-II-0': (lambda p: rect((p[0], 0, p[1], p[2])), [(0.5, 0.4, 0.4), (0.7, 0.5, 0.5)], [(0.1, 2), (0.05, 2), (0.05, 2)]),
          '12-III': (rhomb, [(0.6, 0.3, 0.4, 0.4, 0, 0), (0.6, 0.3, 0.4, 0.4, 0.2, 0.1)], [(0.1, 3), (0.01, 2), (0.05, 2), (0.05, 2), (-0.6, 0.6), (-0.6, 0.6)]),
          '12-III-0': (lambda p: rhomb((p[0], 0, p[1], p[2], p[3], p[4])), [(0.6, 0.4, 0.4, 0, 0), (0.6, 0.4, 0.4, 0.2, 0.1)], [(0.1, 3), (0.05, 2), (0.05, 2), (-0.6, 0.6), (-0.6, 0.6)]),
          '12-IV': (rd, [(1.0,), (0.7,)], [(0.2, 3)])}
def xstarts(W, H):
    s0 = W / 5.0; out = []
    for a in (0, np.pi / 4, np.pi / 2, 3 * np.pi / 4):
        for b in (0, np.pi):
            for e in (0.0, 0.5, 0.8, 1.1):
                for psi in (np.pi / 2, -np.pi / 2):
                    for phi in ((0.0, 0.5, -0.5) if PHI else (0.0,)): out.append((a, b, 0.0, e, psi, s0, W * 0.3, H * 0.2, H * 0.68, W * 0.78, phi))
    return out
res = {}; ok = True
which = sys.argv[2].split(',') if len(sys.argv) > 2 else list(BOX)
PHI = len(sys.argv) > 3 and sys.argv[3] == 'phi'
for name in which:
    x0, y0, x1, y1 = (int(v * K) for v in BOX[name]); D = PAGE[y0:y1, x0:x1]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]   # even size for the half-size raster
    pan = Panel6(D, hidden=False); H_, W_ = D.shape
    mk, ps, pb = MODELS[name]
    best, npar = fit(pan, mk, ps, xstarts(W_, H_), pb, keep=5, log=lambda m: print(f'  {name}: {m}', flush=True))
    mkc, psc, pbc = MODELS['12-IV'] if name != '12-IV' else MODELS['12-I']
    ctl, nc = fit(pan, mkc, psc, xstarts(W_, H_), pbc, keep=3, log=lambda m: None)
    good = best.fun < 4 and best.fun < ctl.fun; ok &= good
    print(f'{name}: own model {best.fun:.2f} px, params {np.round(best.x[:npar], 4)}; control {ctl.fun:.2f} px  {"MATCH" if good else "no match"}', flush=True)
    overlay(pan, mk(tuple(best.x[:npar])), best.x[npar:], f'ov_fig6_{name}.png')
print('FINAL ok' if ok else 'FINAL FAIL')
