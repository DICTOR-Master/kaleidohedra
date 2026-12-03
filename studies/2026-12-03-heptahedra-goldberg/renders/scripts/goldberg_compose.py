# DICTO · dictospheres.com — compose the four Theorem 8 figures of #126 Version 2 in the house card style (#118 v2 gold standard):
# fit, ctext, paste, swatch and the card layout are those of the scutoid stand-in compose.py (studies/2026-11-21-scutoid-stand-in),
# executed from that file as in the Amber-Ammann compose scripts; here the legend may run over several lines, and each card is
# scaled down at the end to the paper's print width (the Figure 8-10 cards at 1100 px, about the 150 ppi print width, so the printer keeps them) and saved as a 256-colour PNG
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


def card(name, title, sub, rows, legend_rows, cell, width, gap=40, t2size=25):
    """t2size: second-line label size; a second line may hold a line break (two lines)"""
    cols = max(len(r) for r in rows); cell *= K; gap *= K
    W = max(cols * cell + (cols - 1) * gap + 160 * K, 1400 * K)
    extra = (t2size + 8) * K if any('\n' in t2 for r in rows for _, _, t2 in r) else 0
    Hh = 200 * K + len(rows) * (cell + 110 * K + extra) + len(legend_rows) * 52 * K + 40 * K + 80 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for r in rows:
        x0 = (W - (len(r) * cell + (len(r) - 1) * gap)) // 2
        for k, (shot, t1, t2) in enumerate(r):
            x = x0 + k * (cell + gap); paste(im, shot, x, y, cell); w = cell + gap - 8 * K
            ctext(d, x + cell / 2, y + cell + 4 * K, t1, f(32 * K, True), INK, w)
            for li, line in enumerate(t2.split('\n')): ctext(d, x + cell / 2, y + cell + 48 * K + li * (t2size + 8) * K, line, f(t2size * K), MUTE, w)
        y += cell + 110 * K + extra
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
    sk.append((s('skinsD', d), f'skin {d} — corresponds to C{A[d][0]}', f'{n} heptahedra' + (f' ({nu} + {nw} window)' if nw else '') + f' · {nb} bonds'))
cl = [(s('skinsD', 3 + d), gp[d], f'{A[d][0]} corners · {A[d][3]} edges · 12 pentagons · {A[d][4]} hexagons') for d in (0, 1, 2)]
card('goldberg-skins.png', 'Skins of the dodecahedron build have the networks of Goldberg cages',
     'Top: each skin, pieces shrunk about their centres, a bond through every pentagon contact · bottom: its Goldberg polyhedron, same orientation and scale',
     [sk, cl],
     [[(VIOLET, 'piece (dodecahedron build)'), (PALE(VIOLET), 'window piece'), (BOND, 'bond'), (VIOLET, 'pentagon (12)'), (HEXGREY, 'hexagon')]],
     cell=560, width=2000)

B = I['B']; n0, b0 = B['I0']; n1, b1 = B['I1']; no, bo = B['O']
(nc, bc, sh, hc, ac, hd), (n31, b31, sh31, h31, a31, hd31), (n32, b32, sh32, h32, a32, hd32) = B['C'], B['C31'], B['C32']
assert (n0, b0, n1, b1, nc, bc, no, bo, n31, b31, n32, b32, hc, h31, h32) == (20, 30, 80, 120, 140, 210, 8, 12, 260, 390, 380, 570, 60, 120, 180)
TAUPE, SAGE, ROSEG = hexrgb('#8f7f6e'), hexrgb('#6f8c82'), hexrgb('#a38c8c')
(n20, b20, sh20, h20, a20, hd20) = B['C20']; assert (n20, b20, h20) == (80, 120, 30)
assert (hd20, hd, hd31, hd32) == ([2, 0, 0], [2, 1, 0], [3, 2, 0], [3, 4, 0])   # [mirror plane, handed, mirror images in the set]
def chiral(i0, h, k, n, nb, shp, nh, hd):
    assert all(x == shp[1] for x in shp[1:])                               # 20 + m x 60 written short
    return [(s('every', i0), f'the ({h},{k}) set: {n} heptahedra', f'{n} heptahedra · {len(shp)} shapes: ' + (' + '.join(map(str, shp)) if len(shp) <= 3 else f'{shp[0]} + {len(shp) - 1} × {shp[1]}') + f'\n{hd[0]} with a mirror plane, {hd[1]} handed'),
            (s('every', i0 + 1), f'body — corresponds to C{n}', f'{n} heptahedra · {nb} bonds'),
            (s('every', i0 + 2), f'C{n} = GP({h},{k})', f'{n} corners · {nb} edges\n12 pentagons · {nh} hexagons')]
card('goldberg-every-cage.png', 'Sets of heptahedra with the networks of Goldberg cages: classes (2, 0) and (2, 1)',
     'One colour per set · each Goldberg polyhedron in the orientation and scale of the pieces beside it',
     [[(s('every', 0), f'the (2,0) set: {n20} heptahedra', f'{n20} heptahedra · {len(sh20)} shapes: ' + ' + '.join(map(str, sh20))),
       (s('every', 1), f'body — corresponds to C{n20}', f'{n20} heptahedra · {b20} bonds'),
       (s('every', 2), 'C80 = GP(2,0)', f'{n20} corners · {b20} edges\n12 pentagons · {h20} hexagons')],
      chiral(3, 2, 1, nc, bc, sh, hc, hd)],
     [[(ROSEG, 'piece, (2,0) set'), (SLATE, 'piece, (2,1) set'), (BOND, 'bond')],
      [(HEXGREY, 'hexagon; the 12 pentagons in the colour of their row')]],
     cell=560, width=1100, gap=90, t2size=30)
card('goldberg-every-cage-2.png', 'Sets of heptahedra with the networks of Goldberg cages: classes (3, 1) and (3, 2)',
     'One colour per set · each Goldberg polyhedron in the orientation and scale of the pieces beside it',
     [chiral(6, 3, 1, n31, b31, sh31, h31, hd31), chiral(9, 3, 2, n32, b32, sh32, h32, hd32)],
     [[(TAUPE, 'piece, (3,1) set'), (SAGE, 'piece, (3,2) set'), (BOND, 'bond')],
      [(HEXGREY, 'hexagon; the 12 pentagons in the colour of their row')]],
     cell=560, width=1100, gap=90, t2size=30)
card('goldberg-swap.png', "The cube build's body network corresponds to the octahedron build's body, and the octahedron build's body network to the cube",
     f"Each build in its solid's colour · left: down a four-fold axis, tilted 6° · middle and right: one camera, {I['OB'][0]:g}° off the four-fold axis · bonds through the pentagon contacts",
     [[(s('swap', 0), 'octahedron build: the body', '8 half-cubes = the truncated octahedron'),
       (s('swap', 1), 'octahedron build: its bond network', f'{no} pieces · {bo} bonds\ngraph of the cube'),
       (s('swap', 2), 'cube build: its bond network', '24 pieces · 36 bonds\ngraph of the truncated octahedron')]],
     [[(YELLOW, 'piece (octahedron build)'), (GREEN, 'piece (cube build)'), (BOND, 'bond')]],
     cell=560, width=1100, gap=90, t2size=30)
