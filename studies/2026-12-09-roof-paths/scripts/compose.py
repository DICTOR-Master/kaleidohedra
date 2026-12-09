# DICTO · dictospheres.com — compose the roof-path cards from renders/shots/<scene>/p<i>.png in the house style of
# 2026-12-09-heptahedral-sphere/scripts/compose.py (after ekp_compose_v4.py: dark warm ground, bold title, grey subtitle, two lines under
# each panel, swatches, the DICTO mark). Path colours label the ten three-fold axes (each parallel pair one colour). With Claude (Anthropic).
import os, json
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(H, '..')
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True)
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
def card(name, fig, title, sub, idx, top, low, legend, cell, note=None):
    gap = 60 * K; n = len(idx); W = n * cell + (n - 1) * gap + 160 * K
    rows = [legend] + ([[]] if note else [])
    Hh = 200 * K + cell + 150 * K + len(rows) * 52 * K + 120 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for k, i in enumerate(idx):
        x = 80 * K + k * (cell + gap); paste(im, os.path.join(R, fig[k], f'p{i}.png'), x, y, cell)
        ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell + gap - 8 * K)
    y += cell + 150 * K; fo = f(27 * K)
    for r in rows:
        x = 80 * K
        for col, t in r: x = swatch(d, x, y, hexrgb(col), t, fo)
        if not r and note: d.text((x, y), note, font=fit(d, note, fo, W - 160 * K), fill=MUTE)
        assert x - 44 * K <= W - 80 * K, (name, x, W)
        y += 52 * K
    d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 1600; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size)
    return os.path.exists(os.path.join(OUT, name))
ok = card('roof-paths.png', ['paths'] * 3, 'Twenty truncated triangles in Euclid’s roofed cube',
          'regular dodecahedron (roof height 1/φ, cube edge 2): the six-corner layers across each three-fold axis · exact in ℚ(√5) · DICTO’s observation',
          [0, 1, 2], ['one parallel pair', 'all 20, ten pairs', 'along the pair’s axis'],
          ['at ±√3/3 from the centre: a third of the radius √3', 'sides 2 and 2/φ alternate, every angle 120°', 'each corner lies on 6 of the 20 planes'],
          [('#8a5cc4', 'dodecahedron (see-through)'), ('#488e48', 'Euclid’s cube'), ('#d6b46a', 'the highlighted pair')], 560 * K,
          'path colours label the ten axes')
ok &= card('roof-paths-sphericus.png', ['sphere', 'sphere', 'paths', 'paths'], 'Their planes: small circles, a heart, the pits',
           '20 planes in 10 parallel pairs · small circles of angular radius arccos(1/3) ≈ 70.53° on the circumsphere · exact',
           [0, 1, 3, 4], ['20 small circles', 'along a three-fold axis', 'the heart between the planes', 'the planes as pit walls'],
           ['180 pairs meet twice; 10 parallel pairs never', '20 points where 6 meet (the corners), 60 where 2 meet',
            'a regular icosahedron, edge 2/φ²: (25 − 11√5)/6 of the solid', 'Vacuus-Solid (dodecahedron, 5 − 2√5): 3 walls per plane'],
           [('#3a70cd', 'icosahedron (the heart)'), ('#8a5cc4', 'dodecahedron')], 470 * K, 'circle and wall colours label the ten axes')
print('FINAL ok' if ok else 'FINAL FAIL')
