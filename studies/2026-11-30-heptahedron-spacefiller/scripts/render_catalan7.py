# Render of the seven Catalan heptahedra bodies (30 Nov 2026; with Claude (Anthropic)); pieces as in catalan7.py (checked: one
# heptahedron shape per solid, pits filled exactly). Neutral gold (the Catalans have no element colour).
import sys, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_catalan7.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
argv0 = sys.argv[:]; sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from scipy.spatial import HalfspaceIntersection
C = open(__file__.replace('render_catalan7.py', 'catalan7.py')).read(); exec(C[:C.index('allok = True')])
ims = []; names = []
for name, V in ARCH.items():
    V = np.array(sorted(V)); Cat = HalfspaceIntersection(np.c_[V, -np.ones(len(V))], np.zeros(3)).intersections
    Cat = np.array([p for i, p in enumerate(Cat) if all(np.linalg.norm(p - q) > 1e-9 for q in Cat[:i])])
    hc = ConvexHull(Cat); fac = {}
    for s, e in zip(hc.simplices, hc.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    O = np.zeros(3); body = [cut([O] + [Cat[i] for i in sorted(t)]) for t in fac.values()]
    lim = np.linalg.norm(np.vstack(body), axis=1).max() * 1.05
    ims.append(render([(b, RED) for b in body], view(np.array([0.4, -1.0, 0.55])), lim, O)); names.append((name.split(' (')[0], len(body)))
s = 0.45; w2, h2 = int(W1 * s), int(H1 * s)
W, Hh = 4 * w2 + 40, 2 * (h2 + 80) + 110
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
d.text((25, 12), 'The seven triangle-faced Catalan solids, each built from ONE heptahedron (pits at the corners)', fill=(30, 30, 30), font=fb)
for k, (im, (nm, n)) in enumerate(zip(ims, names)):
    x = 20 + (k % 4) * w2 + (w2 // 2 if k >= 4 else 0); y = 55 + (k // 4) * (h2 + 80)
    cv.paste(im.resize((w2, h2), Image.LANCZOS), (x, y)); d.text((x + 10, y + h2 + 5), nm, fill=(30, 30, 30), font=fb); d.text((x + 10, y + h2 + 38), f'{n} heptahedra', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((120, 48)); cv.paste(lg, (W - lg.width - 20, Hh - lg.height - 10), lg)
cv.save(OUT); print("FINAL ok")
