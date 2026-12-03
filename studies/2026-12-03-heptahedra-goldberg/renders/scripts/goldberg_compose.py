# DICTO · dictospheres.com — compose the two Theorem 8 figures of #126 Version 2 in the house card style (#118 v2 gold standard):
# fit, ctext, paste, swatch and the card layout are those of the scutoid stand-in compose.py (studies/2026-11-21-scutoid-stand-in),
# executed from that file as in the Amber-Ammann compose scripts; here the legend may run over several lines, and each card is
# scaled down at the end to the paper's print width (about 300 ppi at full text width, under 4 Mpx) and saved as a 256-colour PNG
# (flat-shaded renders: no visible banding; a quarter of the size, to keep the PDF light).
# Shots from ../shots/<scene>/p<i>.png (shots.mjs); every number on the cards is read from ../html/info.json (goldberg_scenes.py).
import os, json
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(H, '..')
src = open(os.path.join(H, '..', '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(BASE, 'shots'); OUT = BASE"))
s = lambda sc, i: os.path.join(R, sc, f'p{i}.png')
I = json.load(open(os.path.join(BASE, 'html', 'info.json')))
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
VIOLET, BLUE, GREEN, YELLOW = hexrgb('#8a5cc4'), hexrgb('#3a70cd'), hexrgb('#488e48'), hexrgb('#e8c852')
WINDOW, BOND = hexrgb('#c4c7c9'), hexrgb('#f2ece0')
D_PENT, D_HEX, I_PENT, I_HEX = hexrgb('#b192e0'), hexrgb('#6c5a8a'), hexrgb('#86aee8'), hexrgb('#566f93')   # row tints, as in goldberg_scenes.py
C_PENT, C_HEX, Y_BOND, G_RING = hexrgb('#9fc2b4'), hexrgb('#6f8296'), hexrgb('#f7e9a6'), hexrgb('#a6dca6')
SHAPES = [hexrgb(c) for c in ('#c99e95', '#7f93a8', '#8aa39a')]


def card(name, title, sub, rows, legend_rows, cell, width, gap=40):
    cols = max(len(r) for r in rows); cell *= K; gap *= K
    W = max(cols * cell + (cols - 1) * gap + 160 * K, 1400 * K)
    Hh = 200 * K + len(rows) * (cell + 110 * K) + len(legend_rows) * 52 * K + 40 * K + 80 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for r in rows:
        x0 = (W - (len(r) * cell + (len(r) - 1) * gap)) // 2
        for k, (shot, t1, t2) in enumerate(r):
            x = x0 + k * (cell + gap); paste(im, shot, x, y, cell); w = cell + gap - 8 * K
            ctext(d, x + cell / 2, y + cell + 4 * K, t1, f(32 * K, True), INK, w)
            ctext(d, x + cell / 2, y + cell + 48 * K, t2, f(25 * K), MUTE, w)
        y += cell + 110 * K
    y += 20 * K
    for leg in legend_rows:
        x = 80 * K; fo = f(27 * K)
        for col, txt in leg: x = swatch(d, x, y, col, txt, fo)
        assert x < W, f'legend line too long: {leg}'
        y += 52 * K
    d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size, f'{im.size[0] * im.size[1] / 1e6:.2f} Mpx')


A = {d: (n, nu, nw, nb, nh) for d, n, nu, nw, nb, nh in I['A']}
gp = ['C60 = GP(1,1)', 'C240 = GP(2,2)', 'C540 = GP(3,3)']
sk = []
for d in (0, 1, 2):
    n, nu, nw, nb, nh = A[d]
    sk.append((s('skinsD', d), f'skin {d} — {gp[d]}', f'{nu} pieces' + (f' + {nw} window pieces' if nw else '') + f' · {nb} bonds'))
cl = [(s('skinsD', 3 + d), gp[d], f'12 pentagons · {A[d][4]} hexagons') for d in (0, 1, 2)]
card('goldberg-skins.png', 'Skins of the dodecahedron build are Goldberg cages',
     'Top: one skin each, pieces shrunk about their centres (near half shown), a bond through every pentagon contact · bottom: the Goldberg polyhedron, same view',
     [sk, cl],
     [[(VIOLET, 'piece (dodecahedron)'), (WINDOW, 'window piece'), (BOND, 'bond')],
      [(D_PENT, 'pentagon, and the bonds round it'), (D_HEX, 'hexagon')]], cell=560, width=2000)

B = I['B']; n0, b0 = B['I0']; n1, b1 = B['I1']; nc, bc, sh = B['C']; no, bo = B['O']
card('goldberg-every-cage.png', 'Every Goldberg cage from heptahedra',
     'Icosahedron build · the chiral set of class (2,1) · octahedron and cube builds swap: body truncated octahedron, network cube, and back',
     [[(s('every', 0), 'body — C20 = GP(1,0)', f'{n0} pieces · {b0} bonds'),
       (s('every', 1), 'skin 1 — C80 = GP(2,0)', f'{n1 - 20} pieces + 20 window pieces · {b1} bonds'),
       (s('every', 2), 'C80 = GP(2,0)', '12 pentagons · 30 hexagons')],
      [(s('every', 3), f'the (2,1) set: {nc} heptahedra', f'3 shapes, one hand: {sh[0]} + {sh[1]} + {sh[2]}'),
       (s('every', 4), 'body — C140 = GP(2,1)', f'{bc} bonds · near half shown'),
       (s('every', 5), 'C140 = GP(2,1)', '12 pentagons · 60 hexagons · chiral')],
      [(s('every', 6), 'octahedron build: the body', '8 half-cubes = the truncated octahedron'),
       (s('every', 7), 'octahedron build: its bond network', f'{no} pieces · {bo} bonds = the cube'),
       (s('every', 8), 'cube build: its bond network', '24 pieces · 36 bonds = the truncated octahedron')]],
     [[(BLUE, 'piece (icosahedron)'), (I_PENT, 'pentagon, its bonds'), (I_HEX, 'hexagon'), (WINDOW, 'window piece'), (BOND, 'bond')],
      [(SHAPES[0], 'shape A'), (SHAPES[1], 'shape B'), (SHAPES[2], 'shape C'), (C_PENT, 'pentagon, its bonds'), (C_HEX, 'hexagon')],
      [(YELLOW, 'piece (octahedron)'), (Y_BOND, 'its bonds'), (GREEN, 'piece (cube)'), (G_RING, 'bonds round a square')]],
     cell=560, width=1740, gap=90)
