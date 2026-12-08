# DICTO · dictospheres.com — compose the figure of the icosahedron's fifteen golden rectangles in the house card style (helpers
# of the scutoid stand-in compose.py, executed from that file as in ekp_compose.py of study 2026-12-04-ekp-vacuus).
# Top: (a) the coordinate triple in the see-through icosahedron, (b) all fifteen; below: the five triples one by one.
# Output: figures/pacioli15.png.  With Claude (Anthropic).
import os
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(H, '..')
src = open(os.path.join(H, '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(BASE, 'renders', 'pacioli15'); OUT = os.path.join(BASE, 'figures')"))
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
BLU = hexrgb('#3a70cd')
s = lambda i: os.path.join(R, f'p{i}.png')
big, small, gap = 640 * K, 300 * K, 40 * K
W = 5 * small + 4 * gap + 160 * K
Hh = 200 * K + big + 110 * K + small + 110 * K + 52 * K + 120 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = "The icosahedron's fifteen golden rectangles"
d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
sub = 'one in each mirror plane, two opposite edges as its short sides (2 × 2φ at edge 2); together all 30 edges; 5 perpendicular triples · exact'
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
y = 200 * K; xs = [(W - 2 * big - 3 * gap) // 2, (W - 2 * big - 3 * gap) // 2 + big + 3 * gap]
top = ['(a) one perpendicular triple', '(b) all fifteen']
low = ['the three-rectangle figure, in the coordinate planes', 'every edge is the short side of one rectangle']
for k in range(2):
    paste(im, s(k), xs[k], y, big)
    ctext(d, xs[k] + big / 2, y + big + 2 * K, top[k], f(28 * K, True), INK, big + gap)
    ctext(d, xs[k] + big / 2, y + big + 44 * K, low[k], f(24 * K), MUTE, big + gap)
y += big + 110 * K
for k in range(5):
    x = 80 * K + k * (small + gap); paste(im, s(2 + k), x, y, small)
    ctext(d, x + small / 2, y + small + 4 * K, f'triple {k + 1}', f(24 * K, True), INK, small + gap)
y += small + 110 * K
x = 80 * K; fo = f(25 * K)
for col, t in zip(KIND, ['triple 1', 'triple 2', 'triple 3', 'triple 4', 'triple 5']): x = swatch(d, x, y, col, t, fo)
x = swatch(d, x, y, BLU, 'icosahedron', fo)
assert x - 44 * K <= W - 80 * K, x
d.text((80 * K, Hh - 56 * K), 'colours of the triples are labels only', font=f(22 * K), fill=MUTE)
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
width = 1100
im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
os.makedirs(OUT, exist_ok=True)
im.quantize(256, method=2).save(os.path.join(OUT, 'pacioli15.png'), optimize=True); print('pacioli15.png', im.size)
print('FINAL ok' if os.path.exists(os.path.join(OUT, 'pacioli15.png')) and im.size[0] == width else 'FINAL FAIL')
