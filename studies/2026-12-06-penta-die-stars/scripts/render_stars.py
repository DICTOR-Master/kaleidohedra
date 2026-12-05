#!/usr/bin/env python3
"""Renders: the Penta-die beside the nearest real relative of the asked star solid, at the same scale (6 Dec 2026).
With Claude (Anthropic). Left: the Penta-die (data of the study 2026-12-05-penta-die-heptahedra). Right: the Minkowski sum of
the icosidodecahedron and the rhombic triacontahedron, all edges equal, scaled so its 12 pentagons lie at distance 1 like the
Penta-die's (data/minkowski.json). Same scale in both panels. Renderer of the study 2026-12-04-torus-sat-batch
(render_cleo.py: solid faces, crisp edges, own z-buffer), loaded up to its scene code; each face drawn as the pyramid from
the centre so that it carries its own colour. Neutral tones: slate for the 12 regular pentagons; sands for the Penta-die's
60 irregular pentagons and the right solid's 60 squares; a deeper sand for the 30 golden rhombi; light grey for the 20
triangles. Usage (from the study folder): scripts/render_stars.py PENTA_DIE.json LOGO.png RENDER_CLEO.py OUTDIR
"""
import sys, json, numpy as np
PD, LOGO, RC, OUTDIR = sys.argv[1:5]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], 'x.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)
phi = (1 + 5 ** .5) / 2
SLATE, SAND1, SAND2, GREY = [np.array(c) / 255 for c in ((140, 152, 170), (222, 204, 166), (196, 168, 118), (214, 214, 208))]
d = json.load(open(PD))['die']; V1 = np.array(d['vertices']); F1 = d['faces']
m = json.load(open('data/minkowski.json')); V2 = np.array(m['vertices'])
col2 = {'regular pentagon': SLATE, 'square': SAND1, 'golden rhombus': SAND2, 'triangle': GREY}
P1 = [(np.vstack([np.zeros(3), V1[f]]), SLATE if i < 12 else SAND1) for i, f in enumerate(F1)]
P2 = [(np.vstack([np.zeros(3), V2[f]]), col2[k]) for k, fs in m['faces'].items() for f in fs]
assert len(P1) == 72 and len(P2) == 122
lim = max(np.linalg.norm(V1, axis=1).max(), np.linalg.norm(V2, axis=1).max()) * 1.06
views = {'fivefold': ('down a five-fold axis', un((0, phi, 1)), (0.0, 0.0, 1.0)),
         'threefold': ('down a three-fold axis', un((1, phi ** 2, 0)), (0.0, 0.0, 1.0)),
         'general': ('general view', un((0.62, 0.70, 0.36)), (0, 0, 1.0))}
def viewup(dv, up):
    up = np.asarray(up, float); up = up - (up @ dv) * dv
    if np.linalg.norm(up) < 1e-6: up = np.array([1.0, 0, 0]) - dv[0] * dv
    u = un(up); r = np.cross(u, dv); return np.array([r, u, dv])
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 30); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 22)
outs = []
for key, (title, dv, up) in views.items():
    R = viewup(dv, (0, 0, 1) if abs(dv[2]) < 0.9 else (0, 1, 0))
    a = render(P1, R, lim, np.zeros(3)); b = render(P2, R, lim, np.zeros(3))
    Wc, Hc = 2 * W1, H1 + 230
    cv = Image.new('RGB', (Wc, Hc), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((30, 16), f'Same scale, {title}: the Penta-die (a) and its nearest real relative with rhombi (b)', fill=(30, 30, 30), font=fb)
    cv.paste(a, (0, 70)); cv.paste(b, (W1, 70))
    dr.text((30, H1 + 80), '(a) Penta-die: 12 regular pentagons (slate), 60 irregular pentagons (sand)', fill=(30, 30, 30), font=fr)
    dr.text((30, H1 + 110), '     pentagon edge 0.32548, distance 1', fill=(90, 90, 90), font=fr)
    dr.text((W1 + 30, H1 + 80), '(b) icosidodecahedron + rhombic triacontahedron, pentagons at distance 1:', fill=(30, 30, 30), font=fr)
    dr.text((W1 + 30, H1 + 110), '     12 regular pentagons, 60 squares, 30 golden rhombi, 20 triangles; edge 0.33395', fill=(90, 90, 90), font=fr)
    dr.text((30, H1 + 160), 'No solid has the Penta-die\'s pentagons and rhombi alone (README). In (b) mirror symmetry makes the faces on the pentagon', fill=(60, 60, 60), font=fr)
    dr.text((30, H1 + 190), 'edges squares; the golden rhombi sit on the two-fold axes, and triangles on the three-fold axes.', fill=(60, 60, 60), font=fr)
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (Wc - lg.width - 14, 8), lg)
    out = f'{OUTDIR}/penta-die-stars-{key}.png'; cv.save(out); outs.append(out)
print(outs); print('FINAL ok')
