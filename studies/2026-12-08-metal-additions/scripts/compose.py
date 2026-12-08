# DICTO · dictospheres.com — compose the metal-key cards from renders/shots/m<N>/p<i>.png in the house style (the lattice-cell-figures
# compose.py, after ekp_compose_v4.py: dark warm ground, bold title, grey subtitle, two lines under each panel, swatches, the DICTO mark).
# Colours label face classes, cell letters or kinds (a neutral label palette, not the app's solid colours). With Claude (Anthropic).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from PIL import Image, ImageDraw
from common import KIND
src = open(os.path.join(HERE, '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(HERE, '..', 'renders', 'shots'); OUT = os.path.join(HERE, '..', 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); from common import KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
def card(name, fig, title, sub, idx, top, low, legend, cell, note=None):
    gap = 60 * K; n = len(idx)
    W = n * cell + (n - 1) * gap + 160 * K; Hh = 200 * K + cell + 150 * K + 52 * K + 120 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for k, i in enumerate(idx):
        x = 80 * K + k * (cell + gap); paste(im, os.path.join(R, fig, f'p{i}.png'), x, y, cell)
        ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell + gap - 8 * K)
    y += cell + 150 * K; x = 80 * K; fo = f(27 * K)
    for col, t in legend: x = swatch(d, x, y, hexrgb(col), t, fo)
    if note: d.text((x, y), note, font=fit(d, note, fo, W - 80 * K - x), fill=MUTE); x += d.textlength(note, font=fo)
    assert x - 44 * K <= W - 80 * K, (name, x, W)
    d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 1600; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size)
    return os.path.exists(os.path.join(OUT, name))
MK, DT = '#7a2e22', '#1d1a16'
ok = card('metal-keyed-cells.png', 'm1', 'The keyed cells',
          'stacking axis vertical · ideal ratio: marked edge pairs on the RD’s in-plane rhombi and a dot at every pole corner · stretched (s = 5/4): the dot alone',
          [0, 1, 2, 3], ['RD, ideal ratio', 'TRD, ideal ratio', 'RD, stretched', 'TRD, stretched'],
          ['key: edge pairs + dots', 'key: dots (trapezoids meet only trapezoids)', 'in-plane faces now parallelograms', 'key: the dot alone'],
          [(KIND[0], 'RD in-plane rhombus'), (KIND[1], 'between-layer face'), (KIND[2], 'TRD trapezoid'), (MK, 'marked edge'), (DT, 'dot')], 440 * K)
ok &= card('metal-placements.png', 'm2', 'Placements on one face: real and tilted',
           'cell A see-through with its axis; cell B placed on one face of A by an isometry, its axis in red · exact (exact_key.py)',
           [0, 1, 2, 3], ['between face, real', 'its half-turn', 'in-plane face, real', 'a diagonal mirror'],
           ['dot on the corner opposite the dot', 'B tilted; the dot lands on the dot', 'marked edges on marked edges', 'B tilted; marked edges miss'],
           [(KIND[0], 'RD in-plane rhombus'), (KIND[1], 'between-layer face')], 440 * K, 'the key keeps exactly the two real placements on each face')
ok &= card('metal-words.png', 'm3', 'Words become stackings',
           'one cell per layer along the axis, pulled apart; each cell is the exact cell of its layer’s positions (cpx.py)',
           [0, 1, 2, 3], ['twin boundary', 'intrinsic fault', 'extrinsic fault', '9R (Sm type; Li, Na)'],
           ['ABCABACBA: c c c h c c c', 'ABCABABCAB: c c c h h c c c', 'ABCABACABC: c c c h c h c c', 'ABCBCACABAB: c h h c h h c h h'],
           [(KIND[1], 'c: rhombic dodecahedron'), (KIND[3], 'h: trapezo-rhombic dodecahedron')], 360 * K)
ok &= card('metal-heptahedra.png', 'm4', 'DICTO heptahedra in the keyed cells',
           'each cell coned from its site, faces split at their corner means, each cone cut as in #126; pieces pushed out along their face centres · exact (exact_hepta.py)',
           [0, 1, 2, 3], ['RD, ideal ratio', 'TRD, ideal ratio', 'RD, stretched', 'TRD, stretched'],
           ['48 pieces: 1 shape, 4 keyed kinds', '48 pieces: 3 shapes, 5 keyed kinds', '48 pieces: 4 shapes (key: dot)', '48 pieces: 5 shapes (key: dot)'],
           [], 440 * K, 'colours label keyed kinds within each panel')
ok &= card('metal-bain.png', 'm5', 'The keyed fcc cell along the Bain path',
           'the linear map shrinking one cube axis (metric diag(1, 1, λ)); the image of the stacking axis [111] vertical · exact checks in exact_bain.py',
           [0, 1, 2, 3], ['λ = 1: fcc', 'λ = 3/4', 'λ = 1/2: the lattice is bcc', 'bcc Voronoi cell, λ = 1/2'],
           ['the keyed RD', 'the carried keyed cell', 'faces reach 8 + 4 of the 8 + 6 neighbours', 'truncated octahedron: 8 + 6 faces'],
           [(KIND[0], 'in-plane faces'), (KIND[1], 'between-layer faces'), (KIND[2], 'hexagon'), (KIND[3], 'square')], 440 * K)
print('FINAL ok' if ok else 'FINAL FAIL')
