# Golden angle built into the construction of the RD, dodecahedron and icosahedron (DICTO 5 Dec 2026: "build a golden angle into
# their construction"; with Claude (Anthropic)). Double precision; a picture to judge by eye, not a claim.
# Row 1: zonohedra. The RD is the zonohedron of the 4 body diagonals of the cube. The golden-angle zonohedron of n directions takes
#   v_k = (sqrt(1 - z_k^2) cos(k g), sqrt(1 - z_k^2) sin(k g), z_k), z_k = 1 - (2k + 1)/(2n) (upper half of a Fibonacci sphere),
#   g = 2 pi (2 - phi) = the golden angle (Vogel's rule); faces (rhombi) coloured by the lower index of their pair of directions.
# Row 2: the icosahedron and dodecahedron (their app colours), and solids from N golden-angle points on the sphere
#   (Fibonacci sphere): the convex hull (triangles) for N = 12, and its polar for N = 89, whose faces surround the points like
#   pineapple fruitlets (5-, 6-, 7-sided faces in three neutral tones).
# Usage: render_golden.py OUT.png LOGO.png RENDER_CLEO.py
import sys, os, itertools, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI)
NEU = [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150), (170, 150, 112), (176, 186, 200), (150, 160, 176), (222, 206, 170))]
def zono(dirs):
    pts = np.array([sum(s * d for s, d in zip(signs, dirs)) for signs in itertools.product((-0.5, 0.5), repeat=len(dirs))])
    h = ConvexHull(pts); return pts[h.vertices]
def golden_dirs(n):
    out = []
    for k in range(n):
        z = 1 - (2 * k + 1) / (2 * n); r = (1 - z * z) ** 0.5; out.append(np.array([r * np.cos(k * GA), r * np.sin(k * GA), z]))
    return out
def fib_sphere(N):
    return np.array([[((1 - z * z) ** 0.5) * np.cos(k * GA), ((1 - z * z) ** 0.5) * np.sin(k * GA), z] for k, z in ((k, 1 - (2 * k + 1) / N) for k in range(N))])
def polar(P):
    h = ConvexHull(P); return np.array([-eq[:3] / eq[3] for eq in h.equations])
def render_coloured(V, colour_of_face, R, lim, c):
    """render with per-face colours: draw each merged face as its own thin piece (the face polygon pushed in slightly)"""
    pieces = []
    for n, idx in faces(V):
        F = V[idx]; m = F.mean(0)
        pieces.append((np.vstack([F, m - 0.02 * n * lim]), colour_of_face(n, len(idx))))
    return render(pieces, R, lim, c)
panels = []
vd = view(np.array([0.86, 0.33, 0.39]))   # generic view (not along a three-fold axis)
# row 1
RD = zono([np.array(v, float) for v in ((1, 1, 1), (1, 1, -1), (1, -1, 1), (-1, 1, 1))])
for name, dirs in (('RD (4 body diagonals)', [np.array(v, float) / 3 ** 0.5 for v in ((1, 1, 1), (1, 1, -1), (1, -1, 1), (-1, 1, 1))]),
                   ('golden-angle zonohedron, 4', golden_dirs(4)), ('golden-angle zonohedron, 6', golden_dirs(6)), ('golden-angle zonohedron, 13', golden_dirs(13))):
    V = zono(dirs); D = [d / np.linalg.norm(d) for d in dirs]
    def col(n, k, D=D):
        best = min(((abs(abs(n @ (np.cross(a, b) / np.linalg.norm(np.cross(a, b)))) - 1), i) for (i, a), (j, b) in itertools.combinations(enumerate(D), 2)))
        return NEU[best[1] % len(NEU)]
    lim = np.linalg.norm(V, axis=1).max() * 1.1
    panels.append((render_coloured(V, col, vd, lim, np.zeros(3)), name))
# row 2
ICO = np.array([p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1, s2 * PHI), (s1, s2 * PHI, 0), (s2 * PHI, 0, s1))], float)
DOD = polar(ICO / np.linalg.norm(ICO[0]))
for name, V, col in (('icosahedron', ICO, lambda n, k: np.array([58, 112, 205]) / 255), ('dodecahedron', DOD, lambda n, k: np.array([140, 90, 200]) / 255),
                     ('12 golden-angle points: hull', fib_sphere(12), lambda n, k: NEU[0]),
                     ('89 golden-angle points: fruitlets', polar(fib_sphere(89)), lambda n, k: {5: NEU[1], 6: NEU[0], 7: NEU[5]}.get(k, NEU[3]))):
    lim = np.linalg.norm(V, axis=1).max() * 1.1
    panels.append((render_coloured(V, col, vd, lim, np.zeros(3)), name))
s = W1 // 2
cv = Image.new('RGB', (4 * s + 40, 2 * s + 190), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
d.text((20, 10), 'The golden angle built into the RD, dodecahedron and icosahedron (picture, double precision)', fill=(30, 30, 30), font=fb)
for i, (im, name) in enumerate(panels):
    r, c = divmod(i, 4); x = 20 + c * s; y = 50 + r * (s + 60)
    cv.paste(im.resize((s, s), Image.LANCZOS), (x, y)); d.text((x + 8, y + s + 6), f"({'abcdefgh'[i]}) {name}", fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 12, 8), lg)
cv.save(OUT); print('FINAL ok' if os.path.getsize(OUT) > 10000 else 'FINAL FAIL (empty image)')
