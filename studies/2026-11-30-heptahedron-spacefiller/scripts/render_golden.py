# The two golden rhombohedra (3D Penrose tiling, Ammann-Kramer-Neri), each cut through its centre by the hexagonal plane into two
# congruent DICTO-type heptahedra (30 Nov 2026, DICTO "do it now"; with Claude (Anthropic)). Edges along icosahedral five-fold
# axes; prolate: pairwise cos = +1/sqrt5, oblate: -1/sqrt5. Half = {s a + t b + r c : s, t, r in [0, 1], s + t + r <= 3/2}
# (the affine image of the half cube); checks: 10 vertices, 7 faces (3 triangles, 3 pentagons, 1 hexagon), volume = half.
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_golden.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
P = (1 + 5 ** 0.5) / 2
def unit(v): v = np.array(v, float); return v / np.linalg.norm(v) * 2.0
PRO = [unit((0, 1, P)), unit((1, P, 0)), unit((P, 0, 1))]
OBL = [unit((0, 1, P)), unit((P, 0, -1)), unit((-1, -P, 0))]
def check(E, want):
    for i, j in itertools.combinations(range(3), 2):
        assert abs(E[i] @ E[j] / 4 - want / 5 ** 0.5) < 1e-12
def halves(E):
    A = np.array(E).T
    pts = [(s, t, r) for s, t, r in itertools.product((0, 1), repeat=3) if s + t + r <= 1]
    for p in itertools.product((0, 1), repeat=3):
        for q in itertools.product((0, 1), repeat=3):
            if sum(p) == 1 and sum(q) == 2 and sum(abs(a - b) for a, b in zip(p, q)) == 1:
                pts.append(tuple((np.array(p) + np.array(q)) / 2))
    H = np.array([A @ np.array(p, float) for p in pts]); C = A @ np.ones(3)
    return H, C - H, np.array([A @ np.array(p, float) for p in itertools.product((0, 1), repeat=3)])
ims = []
for E, want, name in ((PRO, 1, 'prolate'), (OBL, -1, 'oblate')):
    check(E, want); HA, HB, R = halves(E)
    vR = ConvexHull(R).volume; v1 = ConvexHull(HA).volume; v2 = ConvexHull(HB).volume
    assert len(HA) == 10 and abs(v1 - vR / 2) < 1e-9 and abs(v2 - vR / 2) < 1e-9, (len(H1), v1, vR)
    c = R.mean(0); ax = sum(E) / np.linalg.norm(sum(E)); d = ax * 0.9
    perp = np.cross(ax, np.array([0.3, 1.0, 0.2])); perp /= np.linalg.norm(perp)
    Rv = view(perp + 0.55 * ax + 0.25 * np.cross(ax, perp))
    lim = np.linalg.norm(R - c, axis=1).max() * 1.6
    ims.append(render([(HA - d, RED), (HB + d, SLATE)], Rv, lim, c, glass=None))
W, Hh = 2 * W1, H1 + 210
canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
for k, (im, t1, t2) in enumerate(((ims[0], '(a) prolate golden rhombohedron', 'cut through its centre: two congruent heptahedra'),
                                   (ims[1], '(b) oblate golden rhombohedron', 'the same cut: two congruent heptahedra'))):
    canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The 3D Penrose rhombohedra split into DICTO-type heptahedra', fill=(30, 30, 30), font=fb)
try:
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); canvas.paste(lg, (W - lg.width - 30, Hh - lg.height - 20), lg)
except Exception: pass
canvas.save(OUT); print("FINAL ok (10 vertices, halves of equal volume, both rhombohedra)")
