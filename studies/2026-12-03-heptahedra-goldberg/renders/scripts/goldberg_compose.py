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


# DICTO 3 Dec (final spec, "yes make it exactly this"): titles and one-line labels only; no subtitle, no legend
A = {d: (n, nu, nw, nb, nh) for d, n, nu, nw, nb, nh in I['A']}
assert [A[d][0] for d in (0, 1, 2)] == [60, 240, 540]
card('goldberg-skins.png', 'Each skin is a carbon cage built from heptahedra', '',
     [[(s('skinsD', d), f'{A[d][0]} heptahedra', ''), (s('skinsD', 3 + d), f'C{A[d][0]} · {A[d][0]} corners', '')] for d in (0, 1, 2)],
     [], cell=400, width=1100, gap=90)                                # three rows: smaller cells so that the card and its caption fit one page
B = I['B']
rows = {key: B[key][0] for key in ('C20', 'C', 'C31', 'C32')}
assert rows == {'C20': 80, 'C': 140, 'C31': 260, 'C32': 380}
pair = lambda i0, n: [(s('every', i0), f'{n} heptahedra', ''), (s('every', i0 + 1), f'C{n} · {n} corners', '')]
card('goldberg-every-cage.png', 'Each body is a carbon cage built from heptahedra', '',
     [pair(0, 80), pair(2, 140)], [], cell=560, width=1100, gap=90)
card('goldberg-every-cage-2.png', 'Each body is a carbon cage built from heptahedra, continued', '',
     [pair(4, 260), pair(6, 380)], [], cell=560, width=1100, gap=90)
card('goldberg-swap.png', 'The octahedron and the cube', '',
     [[(s('swap', 0), '8 heptahedra: the truncated octahedron', ''),
       (s('swap', 1), 'the same 8, joined: a cube', ''),
       (s('swap', 2), "the cube's 24, joined: a truncated octahedron", '')]],
     [], cell=560, width=1100, gap=90)
