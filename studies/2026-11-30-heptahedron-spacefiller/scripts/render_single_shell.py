# One hollow shell, as DICTO builds in bottle caps (30 Nov 2026, DICTO "a render would be good to site as an example"; with
# Claude (Anthropic)). The icosahedron's shell 3 (200 DICTO Heptahedra, element blue) alone: (a) whole, (b) cut open (pieces with
# centre in front of the middle plane removed) to show the empty inside.
import sys, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_single_shell.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
L = open(__file__.replace('render_single_shell.py', 'layer2.py')).read(); exec(L[:L.index('names = sys.argv')].replace('DEPTH = int(sys.argv[1]); ', ''))
tets = solids()['icosahedron']; layers = [[(T, O) for T in tets]]; have = {key(*p) for p in layers[0]}
for _ in range(3):
    nxt = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]; have |= {key(*p) for p in nxt}; layers.append(nxt)
shell = [cut(p[0]) + p[1] for p in layers[3]]; assert len(shell) == 200
BL = np.array([58, 112, 205]) / 255; Rv = view(np.array([0.4, -1.0, 0.5]))
lim = np.linalg.norm(np.vstack(shell), axis=1).max() * 1.03
vd = Rv[2]                                                        # towards the viewer
pa = render([(H, BL) for H in shell], Rv, lim, O)
pb = render([(H, BL) for H in shell if H.mean(0) @ vd < 0], Rv, lim, O)
W, Hh = 2 * W1, H1 + 210
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
for k, (im, t1, t2) in enumerate(((pa, '(a) one shell: 200 heptahedra', 'the icosahedron family, third shell'), (pb, '(b) cut open', 'hollow inside, as built in bottle caps'))):
    cv.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'A single shell of DICTO Heptahedra', fill=(30, 30, 30), font=fb)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); cv.paste(lg, (W - lg.width - 30, Hh - lg.height - 20), lg)
cv.save(OUT); print("FINAL ok")
