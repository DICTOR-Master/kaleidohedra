# DICTO · dictospheres.com — compose the three cards of the centre-pyramids draft from renders/shots/<fig>/p<i>.png, in the house style
# of the lattice-cell figures' compose.py (dark warm ground, bold title, grey subtitle, two lines under each panel, swatches, the DICTO
# mark). Colours label pieces or hands: the neutral label palette, not the app's solid colours. With Claude (Anthropic).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from PIL import Image, ImageDraw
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
ok = card('centre-pyramids.png', 'fig1', 'The three Dehn-zero centre pyramids',
          'apex at the centre, base one face; base dihedral = half the solid’s dihedral, lateral dihedral = 360° / (faces at that corner)',
          [0, 1, 2], ['cube', 'rhombic dodecahedron', 'rhombic triacontahedron'],
          ['dihedrals 45° (base), 120°', 'dihedrals 60° (base), 90°, 120°', 'dihedrals 72° (base), 72°, 120°'],
          [(KIND[0], 'one centre pyramid'), ('#e9dfc8', 'the solid (see-through)')], 560 * K, 'cube and RD pyramids tile space; the RT pyramid does not')
ok &= card('rt-120-heptahedra.png', 'fig2', 'The rhombic triacontahedron in 120 heptahedra of one shape, in both hands',
           'centre cones over the 30 rhombi, each rhombus split at its centre; each cone cut as in #126 (centre corner kept, the other three cut by a third)',
           [0, 1, 2], ['all 120', 'pulled apart from the centre', 'the four pieces over one rhombus'],
           ['8/9 of the RT; the cut corners are the pits', '60 of each hand', 'hands alternate round the rhombus centre'],
           [(KIND[0], 'one hand'), (KIND[1], 'the other hand')], 560 * K, 'colours label hands')
ok &= card('single-pieces.png', 'fig3', 'One piece per Dehn-zero centre pyramid',
           'each piece at its own scale, seen across its flat side; the RT piece in both hands and with its flip',
           [0, 1, 2, 3, 4], ['cube piece', 'RD piece', 'RT piece', 'RT piece, other hand', 'RT piece and its flip'],
           ['achiral', 'chiral (twin not shown)', 'chiral', 'its mirror image', 'together: a parallelepiped (#126)'],
           [(KIND[4], 'cube'), (KIND[2], 'RD'), (KIND[0], 'RT, one hand'), (KIND[1], 'RT, other hand')], 440 * K, 'colours label pieces and hands')
print('FINAL ok' if ok else 'FINAL FAIL')
