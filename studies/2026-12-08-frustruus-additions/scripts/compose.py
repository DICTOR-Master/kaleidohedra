# DICTO · dictospheres.com — compose the Frustruus-addition cards from renders/shots/<fig>/p<i>.png in the house style (as study
# 2026-12-08-lattice-cell-figures compose.py: dark warm ground, bold title, grey subtitle, two lines under each panel, swatches, the
# DICTO mark). App colours only for the Platonic solids they stand for (dodecahedron violet, icosahedron blue); labels neutral.
# Writes renders/cards/*.png. With Claude (Anthropic).
import os
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, '..', '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             "R = os.path.join(HERE, '..', 'renders', 'shots'); OUT = os.path.join(HERE, '..', 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True)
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
ok = card('frustruus-golden-parts.png', 'figA', 'Cellular-Frustruus along the golden cycle: where the stations touch, the space falls apart',
          'exact stations of #35 · Frustruus parts pulled apart from the centre · one connected shell where the stations touch only at points',
          [0, 1, 2, 3], ['I ⊂ Cleo star', 'ID ⊂ O', 'rTI ⊂ TI', 'M ⊂ I·φ³'],
          ['contact along the edges of I: 20 parts', 'contact on 20 triangles: 12 parts', 'contact on 32 faces: 60 parts',
           '20 corners touch: one shell; 1 of 120 rooms'],
          [('#3a70cd', 'icosahedron'), ('#e3d3b8', 'inner station'), ('#d6b46a', 'Frustruus parts')], 520 * K)
ok &= card('frustruus-stellation-parts.png', 'figB', 'Cellular-Frustruus along the stellation cycle: one layer of cells, one part per cell',
           'cells of the face planes of D0 (and of I1 = φ·I0) · exact · parts pulled apart from the centre',
           [0, 1, 2, 3, 4], ['D0 ⊂ sSD', 'sSD ⊂ GD', 'GD ⊂ I1', 'I1 ⊂ gSD', 'gSD ⊂ D3'],
           ['12 pyramids, 2√5/3 each', '30 wedges, 2/3 each', '20 dents, 2φ/3 each', '20 spikes, 2φ⁵/3 each', '20 tips touch: one shell; 1 of 120 rooms'],
           [('#8a5cc4', 'dodecahedron D0'), ('#3a70cd', 'icosahedron I1'), ('#e3d3b8', 'inner stellation'), ('#d6b46a', 'Frustruus parts')], 440 * K)
ok &= card('frustruus-network-rooms.png', 'figC', 'Network-Frustruus at approximants: finitely many room kinds per period',
           'colours label room kinds (orbits of the interface atoms under the symmetries both crystals keep) · exact for the commensurate or strained model',
           [0, 1], ['twisted bilayer, (m, r) = (2, 1), θ = 13.17°', 'meteorite iron, NW, 9 : 8 by 11 : 12'],
           ['76 atoms per cell, 14 room kinds = (N + 8)/6', '99 fcc + 96 bcc per period: 55 + 54 kinds'],
           [('#d6b46a', 'discs: layer A / fcc, by kind'), ('#968f87', 'rings: layer B / bcc')], 760 * K,
           'circle: turn centre; dashed: mirrors')
print('FINAL ok' if ok else 'FINAL FAIL')
