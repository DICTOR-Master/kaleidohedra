# DICTO · dictospheres.com — compose the golden zonohedra card from renders/shots/family/p<i>.png in the house style of the scaling and
# heptahedral sphere cards (helpers of 2026-11-21-scutoid-stand-in compose.py: dark warm ground, bold title, grey subtitle, lines under
# each panel, swatches, the DICTO mark). Numbers read from data/golden_zonohedra.json (golden_zono.py, FINAL ok). Writes
# renders/cards/golden-zonohedra.png. Colours are labels (tiles / does not tile / heptahedron kinds), not app colours. With Claude (Anthropic).
import os, json, importlib.util
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts', 'common.py'))
lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
src = open(os.path.join(STUDIES, '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); KIND = lcf.KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
rows = json.load(open(os.path.join(STUDY, 'data', 'golden_zonohedra.json')))
cell = 250 * K; gap = 26 * K; ncol = 8; lab_h = 88 * K
W = ncol * cell + (ncol - 1) * gap + 160 * K
groups = [(3, 'three axes: the golden rhombohedra (parallelepipeds) — tile by translations'),
          (4, "four axes: Bilinski's dodecahedron — tiles by translations (belts of 6)"),
          (5, "five axes: Fedorov's rhombic icosahedron — Dehn zero, does NOT tile (edge balance)"),
          (6, "six axes: Kepler's rhombic triacontahedron — Dehn zero, does NOT tile (144 at every edge)")]
head_h = 54 * K
Hh = 200 * K + sum(head_h + cell + lab_h for _ in groups) + (cell + 2 * lab_h) + 210 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = 'The golden zonohedra, classified: all have Dehn invariant zero; exactly those on 3 or 4 five-fold axes tile space'
sub = ('zonotopes on k of the six five-fold axes, generator lengths 1 or φ (28 members up to symmetry and scale; the theorem holds for all lengths) · '
       'each panel its own scale · lengths read along the axes a-f of the panel label')
d.text((80 * K, 46 * K), title, font=fit(d, title, f(46 * K, True), W - 160 * K), fill=INK)
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(24 * K), W - 160 * K), fill=MUTE)
y = 200 * K; i = 0; ok = True
for k, head in groups:
    d.text((80 * K, y), head, font=fit(d, head, f(28 * K, True), W - 160 * K), fill=INK); y += head_h
    members = [(j, r) for j, r in enumerate(rows) if r['k'] == k]
    for c, (j, r) in enumerate(members):
        x = 80 * K + c * (cell + gap); paste(im, os.path.join(R, 'family', f'p{j}.png'), x, y, cell)
        nm = r['member'].split(' type')[0].replace(' golden rhombohedron', '').replace("Bilinski's dodecahedron", 'Bilinski').replace(
            'rhombic icosahedron', 'rh. icosahedron').replace('rhombic triacontahedron (Kepler)', 'triacontahedron')
        ctext(d, x + cell / 2, y + cell + 4 * K, nm, f(22 * K, True), INK, cell + gap - 6 * K)
        ctext(d, x + cell / 2, y + cell + 36 * K, 'lengths ' + ' '.join('1' if l == '1' else 'φ' for l in r['lengths']) +
              f" · {r['hepta']['kinds']} kind{'s' if r['hepta']['kinds'] > 1 else ''}", f(19 * K), MUTE, cell + gap - 6 * K)
    y += cell + lab_h
# the rescue panel
head = 'The heptahedral rescue: the rhombic icosahedron coned from its centre and cut as in #126'
d.text((80 * K, y), head, font=fit(d, head, f(28 * K, True), W - 160 * K), fill=INK); y += head_h
ri = [r for r in rows if r['member'] == 'rhombic icosahedron'][0]
big = cell + 2 * lab_h - 20 * K
paste(im, os.path.join(R, 'family', f'p{len(rows)}.png'), 80 * K, y, big)
lines = [f"{ri['hepta']['pieces']} heptahedra, {ri['hepta']['kinds']} kinds, every kind chiral, " + ', '.join(f'{n} ({h.split()[1]})' for n, h in ri['hepta']['list']),
         'each heptahedron fills space with its mirror image (#126), so the non-tiler is built from 4 shapes that do, in both hands',
         'dihedral angles 108° and 144°: every edge point carries exactly 108 + 108 + 144 (no edge inside a face);',
         'per piece the 108° edges are 1/3 of the 144° length, a tiling needs 2/1: no tiling, any lengths, mirror copies allowed',
         'triacontahedron type: 144 only, 360 − 144 = 216 is no sum of 144s and 180s · all 28: every dihedral a multiple of 36°, so Dehn = 0']
for t_, ln in enumerate(lines):
    d.text((80 * K + big + 50 * K, y + 20 * K + t_ * 46 * K), ln, font=fit(d, ln, f(24 * K, t_ == 0), W - 260 * K - big), fill=INK if t_ == 0 else MUTE)
yl = y + 20 * K + len(lines) * 46 * K + 20 * K; x = 80 * K + big + 50 * K
for col, t in [(KIND[1], 'tiles'), (KIND[9], 'does not tile')] + [(KIND[[0, 2, 5, 6][q]], f'heptahedron kind {q + 1}') for q in range(4)]:
    x = swatch(d, x, yl, hexrgb(col), t, f(22 * K))
ok &= x <= W
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
width = 2000; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
im.quantize(256, method=2).save(os.path.join(OUT, 'golden-zonohedra.png'), optimize=True); print('card', im.size)
print('FINAL ok' if ok and os.path.exists(os.path.join(OUT, 'golden-zonohedra.png')) else 'FINAL FAIL')
