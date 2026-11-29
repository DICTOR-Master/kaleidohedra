# X-ray of the 80-piece cluster (30 Nov 2026, DICTO "maybe we could x ray or resonant, 3D wave scan to see the gaps"; with Claude
# (Anthropic)): slices along Resonus planes (parallel to one icosahedron face), at heights through the body's hexagon and the
# groups above it. Each convex piece cut by the plane gives a convex polygon: gold = the twenty (body), slate = the sixty (groups),
# white inside the outline = empty space.
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
from PIL import Image, ImageDraw, ImageFont
exec(open('sink5.py').read().split('# pit = pyramid')[0].replace('assert len(group) == 5', ''))
OUT, LOGO = sys.argv[1], sys.argv[2]
B = [(p, (214, 160, 60)) for p in body] + [(hep(t) + 2 / 3 * I[v], (100, 112, 130)) for v in range(12) for t in tri if v in t]
a, b, c = tri[0]; n = I[a] + I[b] + I[c]; n /= np.linalg.norm(n)
e1 = I[b] - I[a]; e1 -= np.dot(e1, n) * n; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
h0 = np.dot(I[a], n)                                   # height of the icosahedron face (the body's hexagon)
def section(P, h):
    pts = []
    for i, j in itertools.combinations(range(len(P)), 2):
        di, dj = np.dot(P[i], n) - h, np.dot(P[j], n) - h
        if di * dj < 0: t = di / (di - dj); x = P[i] + t * (P[j] - P[i]); pts.append((np.dot(x, e1), np.dot(x, e2)))
        elif abs(di) < 1e-12: pts.append((np.dot(P[i], e1), np.dot(P[i], e2)))
    if len(pts) < 3: return None
    pts = np.array(pts)
    try: hl = ConvexHull(pts)
    except Exception: return None
    return pts[hl.vertices]
hs = [h0 - 0.6, h0 - 0.05, h0 + 0.25, h0 + 0.55, h0 + 0.9, h0 + 1.3]
S, sc = 620, 620 / 9.0
tiles = []
for h in hs:
    im = Image.new('RGB', (S, S), 'white'); d = ImageDraw.Draw(im)
    for P, col in B:
        poly = section(P, h)
        if poly is None: continue
        q = [(S / 2 + sc * x, S / 2 - sc * y) for x, y in poly]
        d.polygon(q, fill=col, outline=(30, 30, 30))
    tiles.append(im)
W, H = 3 * S + 80, 2 * S + 220
cv = Image.new('RGB', (W, H), 'white'); d = ImageDraw.Draw(cv)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 32); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 24)
except OSError:
    fb = fr = ImageFont.load_default()
d.text((30, 12), 'X-ray of the 80 heptahedra: slices parallel to one face (Resonus planes)', fill=(30, 30, 30), font=fb)
for k, (im, h) in enumerate(zip(tiles, hs)):
    x, y = 20 + (k % 3) * (S + 20), 70 + (k // 3) * (S + 50)
    cv.paste(im, (x, y)); off = h - h0
    d.text((x + 10, y + S + 6), f'{"below" if off < 0 else "above"} the face by {abs(off):.2f}' if abs(off) > 1e-9 else 'at the face', fill=(70, 70, 70), font=fr)
d.text((30, H - 40), 'gold: the twenty round the centre · slate: the five in each pit · white: empty (icosahedron edge 3)', fill=(90, 90, 90), font=fr)
try:
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); cv.paste(lg, (W - lg.width - 25, H - lg.height - 12), lg)
except Exception: pass
cv.save(OUT)
print("FINAL ok" if len(tiles) == 6 else "FINAL FAIL")
