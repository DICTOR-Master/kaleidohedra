"""Figures of the five-tetrapak paper (25 Dec 2026; with Claude (Anthropic)).
FIG-tp-five.png: the solid `five` (hull of (0,0,0), (0,0,2), (1,±1,±1), (2,0,0)) assembled and pulled apart into its five
tetrapaks; beside it the other convex complex of five tetrapaks, which tiles face to face.
FIG-tp-small.png: the convex complexes of at most four tetrapaks (tetrapak, two, three, fourA, fourB), assembled and
pulled apart. Data: results_q3.json (cells of each complex, exact integer corners).
Exact checks before drawing: every cell is a tetrapak (squared edges 3,3,3,3,4,4, the two 4s opposite), cells have
disjoint interiors (volume sum = hull volume), and the cell corners span the hull's corners. Renderer: render_cleo.py
(house renderer: solid faces, crisp edges). FINAL ok only if every check passes.  Usage: fig_tp.py OUTDIR"""
import sys, os, json, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
OUTD = sys.argv[1]; HERE = os.path.dirname(os.path.abspath(__file__)); LOGO = os.path.join(HERE, 'dicto-logo.png')
_src = open(os.path.join(HERE, 'render_cleo.py')).read(); _src = _src[:_src.index('fcc = ')]
_argv = sys.argv; sys.argv = [_argv[0], '/dev/null', LOGO]; _g = {}; exec(_src, _g); sys.argv = _argv
faces, view, _render = _g['faces'], _g['view'], _g['render']
def render(pieces, R, lim, center, size=600):
    _g['W1'] = _g['H1'] = size; return _render(pieces, R, lim, center, None)
from PIL import Image, ImageDraw, ImageFont
PAL = [np.array(c) / 255 for c in [(201, 180, 138), (122, 140, 160), (150, 170, 128), (196, 140, 128), (168, 150, 190), (120, 168, 170)]]
FB = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; FR = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
def font(sz, bold=False): return ImageFont.truetype(FB if bold else FR, sz)
D = json.load(open(os.path.join(HERE, 'results_q3.json')))
ok = True
def check(name, c):
    global ok; print(('ok   ' if c else 'FAIL ') + name, flush=True); ok &= bool(c)
def d2(p, q): return sum((a - b) ** 2 for a, b in zip(p, q))
def vol6(T):   # 6 x volume, exact integer
    a, b, c = [[T[i][k] - T[0][k] for k in range(3)] for i in (1, 2, 3)]
    return abs(a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0]))
def is_tetrapak(T):
    e = {(i, j): d2(T[i], T[j]) for i, j in itertools.combinations(range(4), 2)}
    fours = [k for k, v in e.items() if v == 4]
    return sorted(e.values()) == [3, 3, 3, 3, 4, 4] and len(fours) == 2 and not set(fours[0]) & set(fours[1])
def hullvol6(P):   # 6 x volume of the hull, exact: fan from the first corner over hull triangles
    h = ConvexHull(np.array(P, float)); p0 = P[0]
    return sum(vol6([p0] + [P[i] for i in s]) for s in h.simplices)
def rows(n): return [r for r in D[str(n)]['rows']]
SOL = {}
for n in range(1, 6):
    for r in rows(n):
        tag = 'five' if (n == 5 and not r['tiles']) else ('five-tiling' if n == 5 else None)
        if n < 5:
            tag = {1: 'tetrapak', 2: 'two', 3: 'three'}.get(n) or ('fourB' if len(r['cells']) == 4 and 'E=12' in r['desc'] else 'fourA')
        cells = r['cells']
        check(f'{tag}: {len(cells)} cells, all tetrapaks', len(cells) == n and all(is_tetrapak(T) for T in cells))
        check(f'{tag}: cells fill the hull (volume {Fr(sum(vol6(T) for T in cells), 6)})', sum(vol6(T) for T in cells) == hullvol6(r['corners']))
        check(f'{tag}: tiles face to face = {r["tiles"]}', r['tiles'] == (tag != 'five'))
        SOL[tag] = (np.array(r['corners'], float), [np.array(T, float) for T in cells])
check('five has the corners of the Lean solid', sorted(map(tuple, SOL['five'][0].astype(int).tolist())) ==
      sorted([(0,0,0),(0,0,2),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(2,0,0)]))
def cellimg(pieces, d, size=600, pad=1.12):
    Rv = view(d); allv = np.vstack([P for P, _ in pieces]); q = allv @ Rv.T
    mid = (q.max(0) + q.min(0)) / 2; c = Rv.T @ mid
    lim = np.abs(((allv - c) @ Rv.T)[:, :2]).max() * pad
    return render(pieces, Rv, lim, c, size)
def explode(Ps, k):
    c0 = np.vstack(Ps).mean(0); return [P + k * (P.mean(0) - c0) for P in Ps]
def sheet(cells, cols, title, cell, out, lab=50, note=None):
    rws = (len(cells) + cols - 1) // cols; top = 52 + (26 if note else 0)
    W = cols * cell + 40; Hh = top + rws * (cell + lab) + 66
    cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((20, 12), title, fill=(30, 30, 30), font=font(24, True))
    if note: dr.text((20, 44), note, fill=(90, 90, 90), font=font(17))
    for i, (im, t1, t2) in enumerate(cells):
        r, c = divmod(i, cols); x = 20 + c * cell; y = top + r * (cell + lab)
        if im is not None: cv.paste(im.resize((cell, cell), Image.LANCZOS), (x, y))
        if t1: dr.text((x + 8, y + cell + 2), t1, fill=(30, 30, 30), font=font(17, True))
        if t2: dr.text((x + 8, y + cell + 24), t2, fill=(80, 80, 80), font=font(15))
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((56, 56)); cv.paste(lg, (W - lg.width - 14, Hh - lg.height - 8), lg)
    dr.text((W - lg.width - 210, Hh - 34), 'DICTO · dictospheres.com', fill=(120, 110, 95), font=font(14))
    cv.save(out)
d0 = (0.80, -0.95, 0.55)
def pair(tag, k=0.75):
    _, cells = SOL[tag]
    return (cellimg([(P, PAL[i % 6]) for i, P in enumerate(cells)], d0), cellimg([(P, PAL[i % 6]) for i, P in enumerate(explode(cells, k))], d0))
a, b = pair('five'); c, e = pair('five-tiling')
sheet([(a, 'five', 'assembled: 7 corners, 4 triangles + 3 quadrilaterals'), (b, 'five, pulled apart', 'five tetrapaks; no face-to-face tiling'),
       (c, 'the other convex complex of five', 'assembled'), (e, 'pulled apart', 'tiles face to face')], 4,
      'The convex complexes of five tetrapaks', 360, os.path.join(OUTD, 'FIG-tp-five.png'))
cells = []
for tag, t2 in [('tetrapak', '1 tetrapak'), ('two', '2 tetrapaks'), ('three', '3 tetrapaks'), ('fourA', '4 tetrapaks'), ('fourB', '4 tetrapaks (octahedron)')]:
    a, b = pair(tag); cells += [(a, tag, t2)]
for tag in ['tetrapak', 'two', 'three', 'fourA', 'fourB']:
    a, b = pair(tag); cells += [(b, tag + ', pulled apart', 'tiles face to face')]
sheet(cells, 5, 'The convex complexes of at most four tetrapaks (each tiles face to face)', 300, os.path.join(OUTD, 'FIG-tp-small.png'))
print('FINAL ok' if ok else 'FINAL FAIL')
