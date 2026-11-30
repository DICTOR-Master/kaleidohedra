# Render of Archimedean heptahedra bodies (30 Nov 2026; with Claude (Anthropic)); pieces as in archimedean11.py (checked: pits
# filled exactly). Pieces coloured by the face they come from (neutral palette, by number of sides). Usage: render_arch.py OUT LOGO names...
import sys, itertools, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]; NAMES = sys.argv[3:]
src = open(__file__.replace('render_arch.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
A = open(__file__.replace('render_arch.py', 'archimedean11.py')).read(); exec(A[:A.index('allok = True; summary')])
PAL = {3: np.array([214, 214, 216]) / 255, 4: np.array([150, 154, 160]) / 255, 5: np.array([112, 112, 118]) / 255, 6: np.array([236, 236, 238]) / 255,
       8: np.array([180, 180, 184]) / 255, 10: np.array([88, 88, 94]) / 255}   # 1 Dec: neutral greys (no element colours for non-Platonic pieces)
ims = []
for name in NAMES:
    V = np.array(sorted(ARCH11[name])); h = ConvexHull(V); fac = {}
    for s, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s)
    L = min(np.linalg.norm(V[a] - V[b]) for a, b in itertools.combinations(range(len(V)), 2)); O = np.zeros(3); pcs = []
    for e, vs in fac.items():
        vs = list(vs); Cf = V[vs].mean(0)
        for a, b in itertools.combinations(vs, 2):
            if abs(np.linalg.norm(V[a] - V[b]) - L) < 1e-9: pcs.append((cut([O, Cf, V[a], V[b]]), PAL[len(vs)]))
    lim = np.linalg.norm(np.vstack([p for p, _ in pcs]), axis=1).max() * 1.05
    ims.append((name, len(pcs), render(pcs, view(np.array([0.4, -1.0, 0.55])), lim, O)))
s = 0.45; w2, h2 = int(W1 * s), int(H1 * s); cols = 3; rows = (len(ims) + cols - 1) // cols
W, Hh = cols * w2 + 40, rows * (h2 + 80) + 110
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
d.text((25, 12), 'Archimedean solids from heptahedra (pits at face centres and corners)', fill=(30, 30, 30), font=fb)
for k, (nm, n, im) in enumerate(ims):
    x = 20 + (k % cols) * w2; y = 55 + (k // cols) * (h2 + 80)
    cv.paste(im.resize((w2, h2), Image.LANCZOS), (x, y)); d.text((x + 10, y + h2 + 5), nm, fill=(30, 30, 30), font=fb); d.text((x + 10, y + h2 + 38), f'{n} heptahedra', fill=(90, 90, 90), font=fr)
d.text((25, Hh - 38), 'pieces coloured by the face they come from: greys by face: hexagon lightest, then triangle, octagon, square, pentagon, decagon darkest', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((120, 48)); cv.paste(lg, (W - lg.width - 20, Hh - lg.height - 10), lg)
cv.save(OUT); print("FINAL ok")
