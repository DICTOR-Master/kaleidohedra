# DICTO · dictospheres.com — compose the five lattice-cell cards from renders/shots/<fig>/p<i>.png in the house style of
# ekp_compose_v4.py (dark warm ground, bold title, grey subtitle, two lines under each panel, swatches, the DICTO mark). Colours label
# kinds (or pieces, or orbits): a neutral label palette, not the app's solid colours. Writes renders/cards/*.png. With Claude (Anthropic).
import os
from PIL import Image, ImageDraw
from common import KIND, HERE
src = open(os.path.join(HERE, '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(HERE, '..', 'renders', 'shots'); OUT = os.path.join(HERE, '..', 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); from common import KIND   # the label palette (the exec above set the house five)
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
ok = card('lattice-cut-shells.png', 'fig1', 'The #126 cut and the shell build',
          'one cone tetrahedron T = (O, T1, T2, T3) of the rhombic dodecahedron of fcc; in the basis (2/3)(Tk − O) its heptahedron is the unit box cut by x + y + z ≤ 3/2 · exact',
          [0, 1, 2, 3], ['T and its heptahedron', 'heptahedron and flip', 'together: the box', 'shells n = 0, 1, 2'],
          ['corners T1, T2, T3 cut at a third, O kept', 'flip = point reflection in the box centre', 'each piece is half of the box',
           '1 + 3 + 6 boxes at integer points fill the cone'],
          [(KIND[0], 'heptahedron'), (KIND[1], 'flip'), (KIND[2], 'cut-off corners (see-through)')], 520 * K, 'colours label pieces')
ok &= card('lattice-fedorov-cut.png', 'fig2', 'The five Fedorov cells cut into DICTO heptahedra',
           'centre cones, each face split at its centre, each cone cut as in #126 (centre corner kept) · float samples; the rhombic dodecahedron exact',
           [0, 1, 2, 3, 4], ['truncated octahedron', 'elongated dodecahedron', 'rhombic dodecahedron', 'hexagonal prism', 'box'],
           ['triclinic P: 72 pieces, 18 kinds', 'tetragonal I, c/a = 2: 56 pieces, 3 kinds', 'fcc: 48 pieces, 1 kind', 'monoclinic P: 36 pieces, 9 kinds',
            'orthorhombic P: 24 pieces, 6 kinds'],
           [], 440 * K, 'colours label kinds, one colour per kind within each cell')
ok &= card('lattice-face-pair.png', 'fig3', 'Theorem 2 on one pair of opposite faces',
           'triclinic truncated octahedron (float sample): the 12 pieces over the hexagons F_v and F_−v, coloured by orbit of {1, R_v, −1, −R_v}',
           [0, 1, 2], ['both cones and the axis of R_v', 'the cone over F_v, seen along v', 'the cone over F_−v, seen along −v'],
           ['the line through 0 and v/2; the cell in outline', 'R_v swaps opposite pieces of the face', '−1 carries F_v here: the mirror pattern'],
           [(KIND[0], 'orbit 1'), (KIND[1], 'orbit 2'), (KIND[2], 'orbit 3')], 600 * K, '4 pieces each; colours label orbits (here also the 3 kinds)')
ok &= card('lattice-dicto-fcc.png', 'fig4', 'DICTO FCC in twelve kinds; the skewed elongated dodecahedra tile',
           'fcc and DICTO FCC cut as in #126, faces split at their centres (exact in ℚ(√5)); blocks of 8 translates of DICTO’s #16 and #18 (float)',
           [0, 1, 2, 3], ['rhombic dodecahedron (fcc)', 'DICTO FCC', 'skewed elongated dodecahedron #16', 'skewed elongated dodecahedron #18'],
           ['48 pieces, 1 kind', '48 pieces, 12 kinds', '2 × 2 × 2 block of a lattice basis', '2 × 2 × 2 block of a lattice basis'],
           [(KIND[0], 'block: even translates'), (KIND[1], 'odd translates')], 500 * K, 'left two: colours label kinds')
ok &= card('lattice-frank-kasper.png', 'fig5', 'A Frank–Kasper cell cut into DICTO heptahedra',
           'Mg cell of ideal C15 MgCu₂ (dual of Z16): faces split at their corner means · exact',
           [0, 1], ['the cut cell', 'seen along a three-fold axis'], ['12 pentagons, 4 hexagons: 84 = 60 + 6 × 4 pieces, 4 kinds', 'onto a hexagon face'],
           [(KIND[i], f'kind {i + 1}') for i in range(4)], 640 * K, 'colours label kinds')
print('FINAL ok' if ok else 'FINAL FAIL')
