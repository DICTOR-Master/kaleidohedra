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
VIOLET, BLUE, YELLOW, GREEN, SLATE = (hexrgb(c) for c in ('#8a5cc4', '#3a70cd', '#e8c852', '#488e48', '#7f93a8'))   # as goldberg_scenes.py
PALE = lambda c: tuple(round(v * 0.65 + 255 * 0.35) for v in c)                 # window pieces (mix with white 0.35, as goldberg_scenes.py)
BOND, HEXGREY = hexrgb('#f2ece0'), hexrgb('#c4c7c9')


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
        assert x - 44 * K <= W - 80 * K, f'legend line too long: {leg} {x} {W}'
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
cl = [(s('skinsD', 3 + d), gp[d], f'Goldberg polyhedron · 12 pentagons · {A[d][4]} hexagons') for d in (0, 1, 2)]
card('goldberg-skins.png', 'Skins of the dodecahedron build are Goldberg cages',
     'Top: each skin, pieces shrunk about their centres (near half shown), a bond through every pentagon contact · bottom: its Goldberg polyhedron, same orientation and scale',
     [sk, cl],
     [[(VIOLET, 'piece (dodecahedron build)'), (PALE(VIOLET), 'window piece'), (BOND, 'bond'), (VIOLET, 'pentagon (12)'), (HEXGREY, 'hexagon')]],
     cell=560, width=2000)

B = I['B']; n0, b0 = B['I0']; n1, b1 = B['I1']; nc, bc, sh = B['C']; no, bo = B['O']
assert (n0, b0, n1, b1, nc, bc, no, bo) == (20, 30, 80, 120, 140, 210, 8, 12)
card('goldberg-every-cage.png', 'Every Goldberg cage from heptahedra',
     'One colour per build · each Goldberg polyhedron in the orientation and scale of the pieces beside it · the octahedron and cube builds swap',
     [[(s('every', 0), 'body — C20 = GP(1,0)', f'{n0} pieces · {b0} bonds'),
       (s('every', 1), 'skin 1 — C80 = GP(2,0)', f'{n1 - 20} pieces + 20 window pieces · {b1} bonds'),
       (s('every', 2), 'C80 = GP(2,0)', 'Goldberg polyhedron · 12 pentagons · 30 hexagons')],
      [(s('every', 3), f'the (2,1) set: {nc} heptahedra', f'3 shapes, one hand: {sh[0]} + {sh[1]} + {sh[2]}'),
       (s('every', 4), 'body — C140 = GP(2,1)', f'{nc} pieces · {bc} bonds · near half shown'),
       (s('every', 5), 'C140 = GP(2,1)', 'Goldberg polyhedron · 12 pentagons · 60 hexagons · chiral')],
      [(s('every', 6), 'octahedron build: the body', '8 half-cubes = the truncated octahedron'),
       (s('every', 7), 'octahedron build: its bond network', f'{no} pieces · {bo} bonds = the cube'),
       (s('every', 8 if B['roll'] == 90 else 9), 'cube build: its bond network', '24 pieces · 36 bonds = the truncated octahedron')]],
     [[(BLUE, 'piece (icosahedron build)'), (PALE(BLUE), 'window piece'), (BLUE, 'pentagon (12)'), (HEXGREY, 'hexagon'), (BOND, 'bond')],
      [(SLATE, 'piece (the (2,1) set)'), (SLATE, 'pentagon (12)'), (HEXGREY, 'hexagon')],
      [(YELLOW, 'piece (octahedron build)'), (GREEN, 'piece (cube build)')]],
     cell=560, width=1740, gap=90)
