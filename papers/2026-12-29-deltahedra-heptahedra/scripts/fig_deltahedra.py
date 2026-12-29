"""Figures for "The DICTO Heptahedra of the Deltahedra" (29 Dec 2026; with Claude (Anthropic)).
Figure scripts only draw: coordinates are the study's exact ones (solids.py) evaluated in floating point; no statement of the
paper rests on this file. Renderer: the z-buffer rasteriser of render_cleo.py (study 2026-11-30-heptahedron-spacefiller).
  FIG-pieces.png        the 11 piece shapes at one scale (edge of every solid = 1)
  FIG-bodies.png        the eight bodies (whole shell 0: F pieces), pieces coloured by shape
  FIG-whole-shell-1.png the eight whole shells 1 (3F moved pieces + F turned window pieces)
  FIG-whole-shell-2.png the eight whole shells 2 (6F moved + 3F turned)
Colours: tetrahedron, octahedron, icosahedron in the T, O, I colours of DICTO's film (0xb30a2c, 0xe39c0c, 0x0d3fc4); the five
other solids in jewel tones chosen to sit beside them. Second shape of a two-shape solid: a companion tone. Turned
(window) pieces: a pale tint of the solid's colour.
Usage: fig_deltahedra.py <study scripts dir> <logo.png> <out dir>"""
import sys, itertools
import numpy as np
SCR, LOGO, OUTD = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, SCR)
import solids as SOL
_src = open(SCR + '/render_cleo.py').read(); _src = _src[:_src.index('fcc = ')]
_a = sys.argv; sys.argv = [_a[0], '/dev/null', LOGO]; exec(_src); sys.argv = _a
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull

hexc = lambda h: np.array([(h >> 16) & 255, (h >> 8) & 255, h & 255]) / 255
SPEC = [  # name, short label, base colour, companion colour (second shape)
    ('tetrahedron', 'tetrahedron', 0xb30a2c, None),
    ('triangular bipyramid (J12)', 'triangular bipyramid J12', 0xa4126a, None),
    ('octahedron', 'octahedron', 0xe39c0c, None),
    ('pentagonal bipyramid (J13)', 'pentagonal bipyramid J13', 0x0b7a8a, None),
    ('snub disphenoid (J84)', 'snub disphenoid J84', 0x5f8a14, 0xb3a51c),
    ('triaugmented triangular prism (J51)', 'triaugmented triangular prism J51', 0xc4541a, 0x8a3210),
    ('gyroelongated square bipyramid (J17)', 'gyroelongated square bipyramid J17', 0xa8702a, 0x5e3a12),
    ('icosahedron', 'icosahedron', 0x0d3fc4, None)]
EXPECT = {'tetrahedron': [4], 'triangular bipyramid (J12)': [6], 'octahedron': [8], 'pentagonal bipyramid (J13)': [10],
          'snub disphenoid (J84)': [8, 4], 'triaugmented triangular prism (J51)': [12, 2],
          'gyroelongated square bipyramid (J17)': [8, 8], 'icosahedron': [20]}
pale = lambda c: 0.38 * c + 0.62 * np.ones(3)
OFF = [(0, 0, 0)] + [tuple(int(k == i) for k in range(3)) for i in range(3)] + \
      [tuple((1.0 if k == i else 0.5 if k == j else 0.0) for k in range(3)) for i in range(3) for j in range(3) if i != j]
OFF = np.array(OFF, float)                      # the ten corners of the half cell sum s <= 3/2
assert len(OFF) == 10


def load(make):
    S = make(); V = np.array([[float(x.num()) for x in v] for v in S['V']]); V = V / float(S['elen'].num())
    O = V.mean(0); V = V - O
    H = ConvexHull(V); tris = []
    for eq, s in zip(H.equations, H.simplices):
        i, j, k = s
        if np.dot(np.cross(V[j] - V[i], V[k] - V[i]), eq[:3]) < 0: j, k = k, j
        tris.append((i, j, k))
    for i, j, k in tris:
        for a, b in ((i, j), (j, k), (k, i)): assert abs(np.linalg.norm(V[a] - V[b]) - 1) < 1e-9
    shp = {}
    for t in tris:
        key = tuple(np.round(sorted((V[list(t)] ** 2).sum(1)), 7)); shp.setdefault(key, []).append(t)
    return S['name'], V, tris, shp


def pieces(V, tri, n):
    """moved pieces at n1 + n2 + n3 = n and turned pieces at m1 + m2 + m3 = n - 1 in the cone of one face"""
    A = (2 / 3) * V[list(tri)]                  # steps a_i (O = 0)
    mv = [(OFF + np.array(p)) @ A for p in itertools.product(range(n + 1), repeat=3) if sum(p) == n]
    tn = [((1 - OFF) + np.array(p)) @ A for p in itertools.product(range(n + 1), repeat=3) if sum(p) == n - 1]
    return mv, tn


FB = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 30)
FR = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 28)


def sheet(cells, cols, out, cell=520):
    """panels in a grid; under each its name (wrapped onto two lines when too wide) and one line of counts"""
    rows = -(-len(cells) // cols); cap = 118; ch = round(cell * cells[0][0].height / cells[0][0].width)
    cv = Image.new('RGB', (cols * cell, rows * (ch + cap) + 10), 'white'); d = ImageDraw.Draw(cv)
    for k, (im, l1, l2) in enumerate(cells):
        x, y = (k % cols) * cell, (k // cols) * (ch + cap)
        cv.paste(im.resize((cell, ch), Image.LANCZOS), (x, y))
        lines = [l1]
        if d.textlength(l1, font=FB) > cell - 16:
            w_ = l1.split(' '); best = min(range(1, len(w_)), key=lambda i: abs(len(' '.join(w_[:i])) - len(' '.join(w_[i:]))))
            lines = [' '.join(w_[:best]), ' '.join(w_[best:])]
        yy = y + ch + 2
        for line in lines:
            w = d.textlength(line, font=FB); d.text((x + (cell - w) / 2, yy), line, fill=(25, 25, 25), font=FB); yy += 36
        w = d.textlength(l2, font=FR); d.text((x + (cell - w) / 2, yy + 2), l2, fill=(70, 70, 70), font=FR)
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 8, 6), lg)
    cv.save(out); print('wrote', out, cv.size, flush=True)


ok = True; data = [load(m) for m in SOL.DELTAHEDRA]
VIEW = view(np.array([0.50, -0.78, 0.38]))
# --- pieces
cells = []
for (nm, V, tris, shp), (nm2, lab, base, comp) in zip(data, SPEC):
    assert nm == nm2
    counts = [len(v) for v in shp.values()]; good = sorted(counts) == sorted(EXPECT[nm]); ok &= good
    print(nm, 'faces', len(tris), 'shapes', counts, 'ok' if good else 'FAIL', flush=True)
    order = sorted(shp.items(), key=lambda kv: EXPECT[nm].index(len(kv[1])) if EXPECT[nm][0] != EXPECT[nm][-1] else sum(kv[0]))
    cols_ = [hexc(base)] + ([hexc(comp)] if comp else [])
    for (key, fl), c in zip(order, cols_):
        tri = fl[0]; X = V[list(tri)]; A = (2 / 3) * X; P = OFF @ A
        fs = sorted(len(i) for _, i in faces(P)); ok &= fs == [3, 3, 3, 5, 5, 5, 6]
        n = np.cross(X[1] - X[0], X[2] - X[0]); n /= np.linalg.norm(n)
        # frame: n up; u toward the corner whose distance differs (mirror plane left-right in the drawing), else corner 0
        d2 = (X ** 2).sum(1); odd = [i for i in range(3) if sum(abs(d2[i] - d2[j]) < 1e-7 for j in range(3)) == 1]
        i0 = odd[0] if odd else 0
        u = X[i0] - X.mean(0); u -= (u @ n) * n; u /= np.linalg.norm(u); w = np.cross(n, u)
        Q = np.c_[P @ w, -(P @ u), P @ n]; Q = Q - (Q.max(0) + Q.min(0)) / 2
        im = render([(Q, c)], view(np.array([0.30, -0.80, 0.52])), 0.86, np.zeros(3))
        im = im.crop((0, int(0.20 * im.height), im.width, int(0.80 * im.height)))
        dd = ', '.join(f'{x:.3f}' for x in key)
        cells.append((im, lab, f'{len(fl)} faces · {dd}'))
sheet(cells, 4, OUTD + '/FIG-pieces.png')
assert len(cells) == 11
# --- bodies and whole shells
for n, out in ((0, 'FIG-bodies.png'), (1, 'FIG-whole-shell-1.png'), (2, 'FIG-whole-shell-2.png')):
    cells = []
    for (nm, V, tris, shp), (_, lab, base, comp) in zip(data, SPEC):
        order = sorted(shp.items(), key=lambda kv: EXPECT[nm].index(len(kv[1])) if EXPECT[nm][0] != EXPECT[nm][-1] else sum(kv[0]))
        cols_ = [hexc(base)] + ([hexc(comp)] if comp else [])
        items = []; nmv = ntn = 0
        for (key, fl), c in zip(order, cols_):
            for tri in fl:
                mv, tn = pieces(V, tri, n); nmv += len(mv); ntn += len(tn)
                items += [(p, c) for p in mv] + [(p, pale(c)) for p in tn]
        F = len(tris); good = nmv + ntn == F * (n + 1) ** 2 and nmv == F * (n + 1) * (n + 2) // 2; ok &= good
        print(n, nm, nmv, ntn, 'ok' if good else 'FAIL', flush=True)
        allv = np.vstack([p for p, _ in items]); lim = 1.06 * np.abs(allv @ VIEW.T)[:, :2].max()
        im = render(items, VIEW, lim, np.zeros(3))
        l2 = f'{F} pieces' if n == 0 else f'{nmv} + {ntn} = {nmv + ntn} pieces'
        cells.append((im, lab, l2))
    sheet(cells, 4, OUTD + '/' + out)
print('FINAL ok' if ok else 'FINAL FAIL')
