"""Part VII (30 Dec 2026): the six OLDEST drawing verdicts (12-I, 12-II, 12-II-0, 12-IV of Fig. 6, p. 84; 12-VI, 12-VI-0 of Fig. 7,
p. 85) rescored under the same standard as the ten rows of p7_remaining.py: pose read from the page as the plain three views, the
same Panel6 score, the same strip step on the panel, the same starts (main axis upright, spins about it, both side-view senses, also
turned upside down; scale and offsets from the drawn views' boxes), Powell twice on the best KEEP starts, the same named-misfit
listing and overlay. Nothing of p7_remaining.py is changed: this file runs it with no rows, adds the six panels, models and
controls below, then runs its row loop (outputs named rescore_PANEL_MODEL.png / res_ / st_ as there).
Models, only the parameters each model already has; no compression, stretch or other quantity added:
  pencilx  12-I, Goldberg's pencil cube (cube + square pyramids of height half the side, p. 79), NO parameter; pencil axis laid
           along model x so that a cube-face normal stands upright as drawn (top view: square body with the two pyramids left/right).
  pencilxc DIAGNOSTIC: the same with his family's compression lam along x = y = z (p. 79: "A compression or an expansion along the
           direction of the line x = y = z will deform all the cells in the same way. Hence, the pencil cube is a member of an
           infinite family of such space-fillers. See Figures 1 and 6."); reported beside the plain cube, verdict stated for both.
  rect     12-II rectangle honeycomb cell (B, H, rt, rb; p7_fig6_fit.rect), rect0 12-II-0 (H = 0).
  RDhex    12-IV: the rhombic dodecahedron with one zone lengthened (swept along its 3-fold axis, sweep s; p7_remaining.py's RDhex,
           axis upright). Goldberg p. 83: "the regular rhombic dodecahedron is a special case of 12-IV"; s is the one quantity of
           the member (s = 0 the regular RD, also run as RD0 for reference).
  vi       12-VI double bee-cell (p7_vi_fit.solid: regular hexagon radius 1, corners at L and L - d, apex L + d, bottom the mirror
           image; L, d), vi0 12-VI-0 (d = L).
Controls (never congruent to the own model; named per row): 12-I rect (12-II cell: 28 edges, the pencil cube 20); 12-II trap
(12-V cell), 12-II-0 trap0 (12-V-0), as 12-III / 12-III-0; 12-IV vi (12-VI: lateral trapezoids, RDhex parallelograms); 12-VI and
12-VI-0 RDhex (bottom cap half-turned against the bee cell's mirror image), as 12-VIII / 12-X.
Use: p7_rescore_old6.py PANEL:MODEL [...]; env as p7_remaining.py (DEADLINE, KEEP, SPINS). Verdict rule (fixed, 30 Dec): matched
<= 1.5 px and >= 1.5 px better than the control; close <= 2.5 px and >= 0.5 px better; else not matched. With Claude (Anthropic)."""
import sys, numpy as np
ROWS = sys.argv[1:]; sys.argv = [sys.argv[0]]
SRC = open('p7_remaining.py').read(); rows = []; exec(SRC[:SRC.index('for row in rows:')])   # definitions only
K6, K7 = 2.036, 2.083
PANELS.update({'12-I': ('pg-06.png', tuple(int(v * K6) for v in (130, 255, 375, 435))),
               '12-II': ('pg-06.png', tuple(int(v * K6) for v in (510, 235, 745, 440))),
               '12-II-0': ('pg-06.png', tuple(int(v * K6) for v in (145, 590, 375, 775))),
               '12-IV': ('pg-06.png', tuple(int(v * K6) for v in (530, 860, 790, 1150))),
               '12-VI': ('pg-07.png', (340, 1090, 775, 1580)),       # read from page 85 at 300 dpi, labels excluded
               '12-VI-0': ('pg-07.png', (1095, 1135, 1525, 1590))})
NSPIN.update({'12-I': 8, '12-II': 4, '12-II-0': 4, '12-IV': 12, '12-VI': 12, '12-VI-0': 12})
def vi_solid(L, d):
    P = []
    for k in range(6):
        a = np.radians(90 + 60 * k); x, y = np.cos(a), np.sin(a); zt = L if k % 2 == 0 else L - d; P += [(x, y, zt), (x, y, -zt)]
    P += [(0, 0, L + d), (0, 0, -(L + d))]
    return np.unique(np.round(np.array(P, float), 12), axis=0)
def vi(p):
    L, d = p
    if not (L > d > 0.005): raise ValueError('outside the family')
    return vi_solid(L, d)
def pencilx(p): return pencil((1.0,))[:, [2, 0, 1]]
FAM.update({'pencilx': (pencilx, [()], []),
            'pencilxc': (lambda p: pencil((p[0],))[:, [2, 0, 1]], [(0.93,), (1.0,), (1.07,)], [(0.2, 3)]),
            'rect': MODELS['12-II'], 'rect0': MODELS['12-II-0'],
            'RD0': (lambda p: upright(RDV, (1, 1, 1)), [()], []),
            'vi': (vi, [(0.673, 0.506), (0.8, 0.4), (1.2, 0.9)], [(0.02, 5), (0.005, 5)]),
            'vi0': (lambda p: vi_solid(p[0], p[0]), [(0.517,), (0.8,), (1.2,)], [(0.02, 5)])})
# DIAGNOSTIC ONLY, no verdict from it: Fig. 7's third views of 12-VI and 12-VI-0 are pictorial (seen from another direction than the
# side elevation), which the plain-three-view score cannot place. Models named *ns score the top and front views only: everything
# right of the front view (x >= side box x0 - 10) is blanked in the drawing AND in the model's raster; boxes read from the full panel.
for m in ('vi', 'vi0', 'RDhex'): FAM[m + 'ns'] = FAM[m]
_panel = panel
def panel(name):
    D, D0 = _panel(name)
    if not any(r.split(':')[0] == name and r.split(':')[1].endswith('ns') for r in rows): return D, D0
    vb = view_boxes(D); VBH[name] = vb; cut = int(vb[2][0]) - 10; PanelP.cut = cut
    D = D.copy(); D[:, cut:] = False; D0 = D0.copy(); D0[:, cut:] = False
    print(f'NOSIDE {name}: drawing and model blanked at x >= {cut} (third view dropped; diagnostic)', flush=True); return D, D0
_raster = PanelP.raster
def _raster_ns(self, P, x, half=False):
    im = _raster(self, P, x, half); c = getattr(self, 'cut', None)
    if c is not None: im = im.copy(); im[:, (c // 2 if half else c):] = False
    return im
PanelP.raster = _raster_ns
rows = ROWS
exec(SRC[SRC.index('for row in rows:'):].replace("f'rem_{pname}_{mname}.png'", "f'rescore_{pname}_{mname}.png'"))
