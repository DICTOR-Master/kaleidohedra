# DICTO · dictospheres.com — compose the Frustruus (cube, dodecahedron) card from renders/shots/frustruus/p<i>.png in the house look
# (helpers of 2026-11-21-scutoid-stand-in/renders/scripts/compose.py: dark warm ground, bold title, grey subtitle, two lines under each
# panel, swatches, the DICTO mark). Violet = dodecahedron, green = cube (their app colours); every other colour is a label. With Claude (Anthropic).
import os, sys
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(H, '..')
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots', 'frustruus'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True)
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
P = lambda i: os.path.join(R, f'p{i}.png')
rows = [[(P(0), 'Frustruus (cube, dodecahedron)', 'Euclid’s 6 roofs, 2 + 2√5; 24 rooms (1 + √5)/12'),
         (P(1), 'Does it spawn the dodecahedron?', 'roof height 1/4 · 1/φ · 1: icosahedral only at 1/φ'),
         (P(2), 'The tension map', 'shared with the cube vs icosahedral-only')],
        [(P(3), 'k = 0: in no cube', '490 − 218√5 ≈ 2.537 · 102 parts'),
         (P(4), 'k = 1: in one cube', '600√5 − 1340 ≈ 1.641 · 180 parts'),
         (P(5), 'k = 2: in two cubes', '1300 − 580√5 ≈ 3.081 · 80 parts')],
        [(P(6), 'k = 3: in three cubes', '260√5 − 580 ≈ 1.378 · 60 parts'),
         (P(7), 'k = 4: in four cubes', '180 − 80√5 ≈ 1.115 · 30 parts'),
         (P(8), 'k = 5: in all five', 'rhombic triacontahedron, 20√5 − 40 ≈ 4.721')]]
legend = [[('#8a5cc4', 'dodecahedron'), ('#488e48', 'Euclid’s cube'), ('#d6b46a', 'rooms (two tones alternate)')],
          [('#d08a5c', 'shared planes and 3-fold axes'), ('#7f93a8', 'icosahedral-only planes, 5-fold axes')],
          [('#e3d3b8', 'k = 0'), ('#c99e95', 'k = 1'), ('#d6b46a', 'k = 2'), ('#9c7448', 'k = 3'), ('#7f93a8', 'k = 4'), ('#5f6f86', 'k = 5'),
           (None, 'every layer keeps the full icosahedral group Ih')]]
title = 'Frustruus (cube, dodecahedron) and the five cubes'
sub = 'cube edge 2, exact in ℚ(√5) · each cube alone: pyritohedral Th; the five depth layers together: every layer Ih · parts pulled apart'
cell = 520 * K; gap = 40 * K; cols = 3
W = cols * cell + (cols - 1) * gap + 160 * K
Hh = 200 * K + len(rows) * (cell + 110 * K) + len(legend) * 52 * K + 40 * K + 80 * K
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
y += 20 * K; fo = f(25 * K); ok = True
for lr in legend:
    x = 80 * K
    for col, txt in lr:
        if col is None: d.text((x, y), txt, font=fo, fill=MUTE); x += d.textlength(txt, font=fo)
        else: x = swatch(d, x, y, hexrgb(col), txt, fo)
    ok &= x - 44 * K <= W - 40 * K
    y += 52 * K
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
width = 1600; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
name = os.path.join(OUT, 'frustruus-cube-dodeca.png'); im.save(name, optimize=True); print('renders/cards/frustruus-cube-dodeca.png', im.size)
print('FINAL ok' if ok and os.path.exists(name) else 'FINAL FAIL (legend overflows or no card)')
