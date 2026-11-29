# The prolate and oblate golden heptahedra (30 Nov 2026, DICTO "start building and rendering the prolate and oblate
# heptahedra"; with Claude (Anthropic)). Each = half of a golden rhombohedron (edges a, b, c from one corner along icosahedral
# five-fold axes), cut by s+t+r <= 3/2; equivalently the tetrahedron 0, 1.5a, 1.5b, 1.5c with its three far corners cut at 1/3.
# Checks: the two descriptions give the same 10 vertices; 7 faces (3 triangles, 3 pentagons, 1 hexagon); volume = half the
# rhombohedron. Panels: each piece in its rhombohedron (glass) and in its tetrahedron (glass).
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_golden_pieces.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
P = (1 + 5 ** 0.5) / 2
def unit(v): v = np.array(v, float); return v / np.linalg.norm(v) * 2.0
PRO = [unit((0, 1, P)), unit((1, P, 0)), unit((P, 0, 1))]
OBL = [unit((0, 1, P)), unit((P, 0, -1)), unit((-1, -P, 0))]
def build(E):
    A = np.array(E).T
    half = [A @ np.array(p, float) for p in itertools.product((0, 1), repeat=3) if sum(p) <= 1]
    for p in itertools.product((0, 1), repeat=3):
        for q in itertools.product((0, 1), repeat=3):
            if sum(p) == 1 and sum(q) == 2 and sum(abs(x - y) for x, y in zip(p, q)) == 1: half.append(A @ ((np.array(p) + np.array(q)) / 2))
    half = np.array(half)
    T = [np.zeros(3)] + [1.5 * e for e in E]
    tet = np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
    same = all(min(np.linalg.norm(h - t) for t in tet) < 1e-9 for h in half) and len(half) == len(tet) == 10
    rh = np.array([A @ np.array(p, float) for p in itertools.product((0, 1), repeat=3)])
    h = ConvexHull(half); g = {}
    for s, e in zip(h.simplices, h.equations): g.setdefault(tuple(np.round(e, 8)), set()).update(s)
    kinds = sorted(len(v) for v in g.values())
    assert same and kinds == [3, 3, 3, 5, 5, 5, 6] and abs(h.volume - ConvexHull(rh).volume / 2) < 1e-9, (same, kinds)
    return half, rh, np.array(T)
ims = []
for E in (PRO, OBL):
    half, rh, T = build(E)
    c = T.mean(0); ax = sum(E) / np.linalg.norm(sum(E))
    perp = np.cross(ax, np.array([0.3, 1.0, 0.2])); perp /= np.linalg.norm(perp)
    Rv = view(perp + 0.9 * ax + 0.3 * np.cross(ax, perp))
    lim = np.linalg.norm(np.vstack([T, rh]) - c, axis=1).max() * 1.08
    ims.append(render([(half, RED)], Rv, lim, c, glass=rh))
    ims.append(render([(half, RED)], Rv, lim, c, glass=T))
W, Hh = 2 * W1, 2 * (H1 + 140) + 70
canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
caps = [('(a) prolate golden heptahedron', 'half of the prolate rhombohedron (glass)'), ('(b) the same piece', 'its tetrahedron (glass), three corners cut at 1/3'),
        ('(c) oblate golden heptahedron', 'half of the oblate rhombohedron (glass)'), ('(d) the same piece', 'its tetrahedron (glass), three corners cut at 1/3')]
for k, (im, (t1, t2)) in enumerate(zip(ims, caps)):
    x, y = (k % 2) * W1, 60 + (k // 2) * (H1 + 140)
    canvas.paste(im, (x, y)); d.text((x + 40, y + H1 + 5), t1, fill=(30, 30, 30), font=fb); d.text((x + 40, y + H1 + 50), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The prolate and oblate golden heptahedra: 3 triangles, 3 pentagons, 1 hexagon', fill=(30, 30, 30), font=fb)
try:
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); canvas.paste(lg, (W - lg.width - 30, Hh - lg.height - 20), lg)
except Exception: pass
canvas.save(OUT); print("FINAL ok (both descriptions agree; faces 3+3+1; half volume)")
