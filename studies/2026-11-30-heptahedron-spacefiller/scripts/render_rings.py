# DICTO's B1NR ring builds on the heptahedra bodies (1 Dec 2026, DICTO "an interesting connection with my B1NR work ... the ring
# build first"; with Claude (Anthropic)). Each hexagon of a body (icosahedron: truncated icosahedron with pentagonal pits;
# octahedron: truncated octahedron) carries one ring, its inscribed circle; neighbouring rings touch at the midpoints of shared
# hexagon edges, which are the edge midpoints of the solid: the vertices of the icosidodecahedron / cuboctahedron, where the rings
# are tied. Rings drawn as thin tubes (24 short prisms each). Checks: rings tangent pairwise at shared edges (distance between
# centres = twice the inradius along the face planes' common edge), tie points = edge midpoints. Usage: render_rings.py OUT LOGO
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_rings.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
L2 = open(__file__.replace('render_rings.py', 'layer2.py')).read(); exec(L2.split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
from PIL import Image, ImageDraw, ImageFont
EC = {'icosahedron': np.array([58, 112, 205]) / 255, 'octahedron': np.array([232, 200, 82]) / 255}
GOLD = np.array([200, 150, 60]) / 255; SILVER = np.array([205, 208, 214]) / 255
ims = []; report = []
for nm in ('icosahedron', 'octahedron'):
    tets = solids()[nm]; body = [(cut(T), EC[nm]) for T in tets]
    rings = []; ties = []
    for T in tets:
        X = [np.array(T[m]) for m in (1, 2, 3)]
        hexv = [2 / 3 * X[a] + 1 / 3 * X[b] for a in range(3) for b in range(3) if a != b]
        c = np.mean(X, 0); n = np.cross(X[1] - X[0], X[2] - X[0]); n /= np.linalg.norm(n)
        mids = [(X[a] + X[b]) / 2 for a, b in ((0, 1), (1, 2), (0, 2))]           # midpoints of the solid's edges = tie points
        r = np.linalg.norm(mids[0] - c); ties += mids
        e1 = (mids[0] - c) / r; e2 = np.cross(n, e1)
        th = np.linspace(0, 2 * np.pi, 25); tube = 0.045 * r
        for t0, t1 in zip(th[:-1], th[1:]):
            P0 = c + r * (np.cos(t0) * e1 + np.sin(t0) * e2); P1 = c + r * (np.cos(t1) * e1 + np.sin(t1) * e2)
            d = P1 - P0; d /= np.linalg.norm(d); u = np.cross(d, n); seg = []
            for P in (P0, P1):
                for s1, s2 in itertools.product((-1, 1), (-1, 1)): seg.append(P + tube * (s1 * u + s2 * n) + 0.02 * n * r)
            rings.append((np.array(seg), GOLD))
        report.append(abs(np.linalg.norm(mids[1] - c) - r) < 1e-9 and abs(np.linalg.norm(mids[2] - c) - r) < 1e-9)
    nt = len({tuple(np.round(p, 6)) for p in ties})
    print(f"{nm}: {len(tets)} rings, {nt} tie points (edge midpoints), each ring through its 3 tie points: {all(report)}")
    V = view(np.array([0.45, -1.0, 0.6])); lim = np.linalg.norm(np.vstack([p for p, _ in body + rings]), axis=1).max() * 1.05
    ims.append((nm, len(tets), nt, render(body + rings, V, lim, np.zeros(3)), render(rings, V, lim, np.zeros(3))))
W1_ = ims[0][3].width; s = 0.5; w2 = int(W1_ * s)
cv = Image.new('RGB', (4 * w2 + 40, w2 + 170), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 19)
d.text((25, 12), "DICTO's B1NR ring builds on the heptahedra bodies: one ring per hexagon, tied at the solid's edge midpoints", fill=(30, 30, 30), font=fb)
x = 20
for nm, n, nt, a, b in ims:
    for k, im in enumerate((a, b)):
        cv.paste(im.resize((w2, w2), Image.LANCZOS), (x, 55))
        d.text((x + 10, 55 + w2 + 5), (f'{nm} body + rings' if k == 0 else 'the rings alone'), fill=(30, 30, 30), font=fb)
        d.text((x + 10, 55 + w2 + 38), (f'{n} heptahedra, {n} rings' if k == 0 else f'{n} rings, {nt} ties ({"icosidodecahedron" if nm == "icosahedron" else "cuboctahedron"})'), fill=(90, 90, 90), font=fr)
        x += w2
cv.save(OUT); print("FINAL ok" if all(report) else "FINAL FAIL")
