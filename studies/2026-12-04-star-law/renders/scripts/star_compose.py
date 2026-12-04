# DICTO · dictospheres.com — compose the star figure of #126 Version 3 (Section 8) in the house card style (#118 v2 gold standard):
# fit, ctext, paste, swatch and the card layout of the scutoid stand-in compose.py (studies/2026-11-21-scutoid-stand-in), executed
# from that file as in og_compose.py (#126 v3 Figure 14); two rows of three panels (whole; pulled apart), a colour legend, saved at
# the paper's print width as a 256-colour PNG. Numbers on the card read from ../html/info.json (star_scenes.py).
import os, json
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(H, '..')
src = open(os.path.join(H, '..', '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(BASE, 'shots'); OUT = BASE"))
I = json.load(open(os.path.join(BASE, 'html', 'info.json'))); assert I == {'corners': [48, 48, 24], 'tet': 24, 'oct': 24}
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
RED, YEL, GRN, SLATE = (hexrgb(c) for c in ('#cd3e28', '#e8c852', '#488e48', '#7f93a8'))     # as star_scenes.py
s = lambda i: os.path.join(R, 'stars', f'p{i}.png')
cell, gap, width = 560 * K, 70 * K, 1100
W = 3 * cell + 2 * gap + 160 * K; Hh = 200 * K + 2 * (cell + 110 * K) + 52 * K + 140 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = 'Where the cut corners go: one solid star at each vertex'
d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
sub = 'the corners cut at a vertex form a one-third copy of the tetrahedra round it · same scale, cells of equal edge'
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
N = I['corners']
top = [f'tetrahedra and octahedra: {N[0]} corners', f'cubes: {N[1]} corners', f'truncated octahedra: {N[2]} corners']
bot = ['pulled apart'] * 3
y = 200 * K; x0 = 80 * K
for row, labels in ((0, top), (1, bot)):
    for k, t in enumerate(labels):
        x = x0 + k * (cell + gap); paste(im, s(3 * row + k), x, y, cell); ctext(d, x + cell / 2, y + cell + 4 * K, t, f(30 * K, True), INK, cell + gap - 8 * K)
    y += cell + 110 * K
x = 80 * K; fo = f(27 * K)
for col, t in ((RED, f"{I['tet']} from tetrahedra"), (YEL, f"{I['oct']} from octahedra"), (GRN, 'from cubes'), (SLATE, 'from truncated octahedra')):
    x = swatch(d, x, y, col, t, fo)
assert x - 44 * K <= W - 80 * K
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
im.quantize(256, method=2).save(os.path.join(OUT, 'stars.png'), optimize=True); print('stars.png', im.size)
ok = os.path.exists(os.path.join(OUT, 'stars.png')) and im.size[0] == width
print('FINAL ok' if ok else 'FINAL FAIL (card not written)')
