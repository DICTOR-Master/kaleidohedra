# DICTO · dictospheres.com — the keyed DNA kit card from renders/shots/kit/p<i>.png, in the house look of the lattice-cell cards
# (2026-12-08-lattice-cell-figures compose.py: dark warm ground, bold title, grey subtitle, two lines under each panel, swatches, the
# DICTO mark). Colours label the four letters (neutral palette), not the app's solid colours. With Claude (Anthropic).
import os, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
src = open(os.path.join(HERE, '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(HERE, '..', 'renders', 'shots'); OUT = os.path.join(HERE, '..', 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); from common import KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
cell = 470 * K; gap = 50 * K; n = 4; W = n * cell + (n - 1) * gap + 160 * K
wide = Image.open(os.path.join(R, 'kit', 'p1.png')).convert('RGBA'); bb = wide.getbbox()
assert bb[0] > 2 and bb[1] > 2 and bb[2] < PX - 2 and bb[3] < PX - 2
wide = wide.crop((bb[0] - 10, bb[1] - 10, bb[2] + 10, bb[3] + 10)); ww = W - 160 * K; wh = round(wide.size[1] * ww / wide.size[0]); wide = wide.resize((ww, wh), Image.LANCZOS)
Hh = 200 * K + cell + 120 * K + wh + 120 * K + 70 * K + 40 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = 'A keyed DNA kit from DICTO heptahedra'
sub = ('base pair = the cube cut by its hexagon into two #126 half-cubes (one shape); the key on the hexagon admits only A–T, T–A, G–C, C–G; '
       'two studs force the next pair 36° on, right-handed, strands antiparallel · exact')
d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
top = ['one base pair, A–T', 'the pairing key, opened', 'a pair’s top face', 'the next pair’s bottom face']
low = ['pulled apart across the hexagon; kept corners = backbone', 'bump of own letter meets socket of partner letter',
       'from above (G–C): studs on G’s triangle, sockets on C’s pentagon', 'from below, in place: turned 36° about the axis']
idx = [0, 2, 3, 4]; y = 200 * K
for k, i in enumerate(idx):
    x = 80 * K + k * (cell + gap); paste(im, os.path.join(R, 'kit', f'p{i}.png'), x, y, cell)
    ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
    ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(22 * K), MUTE, cell + gap - 8 * K)
y += cell + 120 * K; im.paste(wide, (80 * K, y), wide); y += wh + 8 * K
ctext(d, W / 2, y, 'one turn: 10 base pairs, 20 pieces (strand 1 ATGCGTACCA, strand 2 its partners), the strands through the kept corners',
      f(28 * K, True), INK, W - 160 * K)
y += 70 * K; x = 80 * K; fo = f(27 * K)
legend = [(KIND[0], 'A'), (KIND[1], 'T'), (KIND[2], 'G'), (KIND[5], 'C'), ('#efe6d2', 'stud / strand'), ('#1d1813', 'socket')]
for col, t in legend: x = swatch(d, x, y, hexrgb(col), t, fo)
note = 'colours label letters'; d.text((x, y), note, font=fit(d, note, fo, W - 80 * K - x), fill=MUTE)
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
im = im.resize((1600, round(Hh * 1600 / W)), Image.LANCZOS); name = os.path.join(OUT, 'dna-kit.png')
im.quantize(256, method=2).save(name, optimize=True); print(os.path.relpath(name, os.path.join(HERE, '..')), im.size)
print('FINAL ok' if os.path.exists(name) else 'FINAL FAIL')
