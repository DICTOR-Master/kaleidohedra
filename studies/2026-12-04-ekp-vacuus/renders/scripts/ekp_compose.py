# DICTO · dictospheres.com — compose the EKP-Vacuus figure in the house card style (#118 v2 gold standard): helpers fit, ctext,
# paste, swatch and the card look of the scutoid stand-in compose.py (studies/2026-11-21-scutoid-stand-in), executed from that
# file as in star_compose.py (study 2026-12-04-star-law). One row of three panels, a colour legend, the DICTO mark.
import os
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(H, '..')
src = open(os.path.join(H, '..', '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(BASE, 'shots'); OUT = BASE"))
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
VIO, BLU, GRN = (hexrgb(c) for c in ('#8a5cc4', '#3a70cd', '#488e48'))     # as ekp_scenes.py
s = lambda i: os.path.join(R, 'ekp', f'p{i}.png')
cell, gap, width = 560 * K, 70 * K, 1100
W = 3 * cell + 2 * gap + 160 * K; Hh = 200 * K + cell + 150 * K + 52 * K + 140 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = 'The Vacuus in the Euclid–Kepler–Pacioli cell'
d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
sub = "the cell's dodecahedron pitted to its 12 icosahedron nodes, and its polar twin, the great stellated dodecahedron, on the same 32 nodes · exact"
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
top = ['Vacuus-Solid (dodecahedron, 5 − 2√5)', 'Vacuus-Polaris (dodecahedron, 5 − 2√5)', 'both, on the same 32 nodes']
low = ['pits end at the icosahedron nodes', "= Kepler's great stellated dodecahedron", 'the twin seen through the solid']
y = 200 * K; x0 = 80 * K
for k in range(3):
    x = x0 + k * (cell + gap); paste(im, s(k), x, y, cell)
    ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
    ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell + gap - 8 * K)
y += cell + 150 * K
x = 80 * K; fo = f(27 * K)
for col, t in ((VIO, 'dodecahedron (Vacuus-Solid)'), (BLU, 'icosahedron with spikes (Vacuus-Polaris)'), (GRN, 'cube of the cell (edges)')):
    x = swatch(d, x, y, col, t, fo)
assert x - 44 * K <= W - 80 * K
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
im.quantize(256, method=2).save(os.path.join(OUT, 'ekp-vacuus.png'), optimize=True); print('ekp-vacuus.png', im.size)
ok = os.path.exists(os.path.join(OUT, 'ekp-vacuus.png')) and im.size[0] == width
print('FINAL ok' if ok else 'FINAL FAIL (card not written)')
