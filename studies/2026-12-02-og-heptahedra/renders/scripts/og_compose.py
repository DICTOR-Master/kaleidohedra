# DICTO · dictospheres.com — compose the Ogdoecontahedron figure of #126 Version 3 in the house card style (#118 v2 gold standard):
# fit, ctext, paste, swatch and the card layout of the scutoid stand-in compose.py (studies/2026-11-21-scutoid-stand-in), executed
# from that file as in goldberg_compose.py (#126 v2 Figures 7-10); one row of three panels, a colour legend, saved at the paper's
# print width as a 256-colour PNG. Numbers on the card read from ../html/info.json (og_scenes.py).
import os, json
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(H, '..')
src = open(os.path.join(H, '..', '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(BASE, 'shots'); OUT = BASE"))
I = json.load(open(os.path.join(BASE, 'html', 'info.json'))); assert I == {'pieces': 360, 'hex': 120, 'kite': 240}
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
SLATE, TAUPE = hexrgb('#7f93a8'), hexrgb('#8f7f6e')                 # as og_scenes.py
s = lambda i: os.path.join(R, 'og', f'p{i}.png')
cell, gap, width = 560 * K, 70 * K, 1100
W = 3 * cell + 2 * gap + 160 * K; Hh = 200 * K + cell + 110 * K + 52 * K + 140 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = 'The Ogdoecontahedron cut into heptahedra'
d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
sub = 'centre, face centre and two ends of an edge; three outer corners cut at a third'
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
y = 200 * K; x0 = 80 * K
labels = ['the Ogdoecontahedron', f"its body: {I['pieces']} heptahedra", 'pulled apart, face by face']
for k, t in enumerate(labels):
    x = x0 + k * (cell + gap); paste(im, s(k), x, y, cell); ctext(d, x + cell / 2, y + cell + 4 * K, t, f(32 * K, True), INK, cell + gap - 8 * K)
y += cell + 110 * K; x = 80 * K; fo = f(27 * K)
x = swatch(d, x, y, SLATE, f"{I['hex']} from the 20 hexagons", fo); x = swatch(d, x, y, TAUPE, f"{I['kite']} from the 60 kites", fo)
assert x - 44 * K <= W - 80 * K
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
im.quantize(256, method=2).save(os.path.join(OUT, 'og-heptahedra.png'), optimize=True); print('og-heptahedra.png', im.size)
ok = os.path.exists(os.path.join(OUT, 'og-heptahedra.png')) and im.size[0] == width
print('FINAL ok' if ok else 'FINAL FAIL (card not written)')
