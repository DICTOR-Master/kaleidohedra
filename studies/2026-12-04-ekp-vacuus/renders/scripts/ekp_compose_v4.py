# DICTO · dictospheres.com — compose the two new #8 cards (DICTO 7 Dec 2026) in the house style of ekp_compose.py:
# ekp-polar-pair.png (shots p0-p2 of ekp_scenes_v4.py) and ekp-network.png (shots p3-p4).  With Claude (Anthropic).
import os
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(H, '..')
src = open(os.path.join(H, '..', '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(BASE, 'shots'); OUT = BASE"))
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
VIO, BLU, GRN, CREAM = (hexrgb(c) for c in ('#8a5cc4', '#3a70cd', '#488e48', '#e9dfc8'))
s = lambda i: os.path.join(R, 'ekp4', f'p{i}.png')
def card(name, title, sub, idx, top, low, legend, cell):
    gap = 70 * K; n = len(idx)
    W = n * cell + (n - 1) * gap + 160 * K; Hh = 200 * K + cell + 150 * K + 52 * K + 120 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for k, i in enumerate(idx):
        x = 80 * K + k * (cell + gap); paste(im, s(i), x, y, cell)
        ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell + gap - 8 * K)
    y += cell + 150 * K; x = 80 * K; fo = f(27 * K)
    for col, t in legend: x = swatch(d, x, y, col, t, fo)
    assert x - 44 * K <= W - 80 * K, (name, x, W)
    d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 1100; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size)
    return os.path.exists(os.path.join(OUT, name))
a = card('ekp-polar-pair.png', 'The Vacuus-Solid of the cell and its polar twin',
         "the excavated dodecahedron, pits ending at the cell's icosahedron nodes, and the great stellated dodecahedron: polar reciprocals in the cube's insphere · exact",
         [0, 1, 2], ['Vacuus-Solid, see-through', 'Vacuus-Solid in the insphere', 'Vacuus-Polaris in the insphere'],
         ['the icosahedron is its core', 'radius 1, half the cube edge', '= the great stellated dodecahedron'],
         [(VIO, 'dodecahedron (Vacuus-Solid)'), (BLU, 'icosahedron and its spikes'), (CREAM, "cube's insphere"), (GRN, 'cube (edges)')], 560 * K)
b = card('ekp-network.png', 'The EKP network',
         'great stellated dodecahedra on the even cells, icosahedra on the odd cells: corners shared, no overlap',
         [3, 4], ['one star and its six face neighbours', 'a 2 × 2 × 2 block of cells'],
         ["each of the star's 12 roof tips is an icosahedron corner", 'four stars meet tip to tip at every shared cube corner'],
         [(BLU, 'stars (see-through on the right) and icosahedron cores'), (GRN, 'cube cells (edges)')], 760 * K)
print('FINAL ok' if a and b else 'FINAL FAIL')
