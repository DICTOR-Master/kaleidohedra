# DICTO · dictospheres.com — compose the scaling cards from renders/shots/<name>/p<i>.png in the house style of the heptahedral sphere
# cards (2026-12-09-heptahedral-sphere/scripts/compose.py, after 2026-11-21-scutoid-stand-in: dark warm ground, bold title, grey subtitle,
# two lines under each panel, swatches, the DICTO mark). Colours label shells and window pieces (neutral palette, not app colours).
# Numbers on the cards are read from logs/scaling_results.json (scaling.py, FINAL ok). Writes renders/cards/scaling-rock.png and
# scaling-affine.png. With Claude (Anthropic).
import os, json, importlib.util
from fractions import Fraction as Fr
from PIL import Image, ImageDraw
from common import STUDY, LCF
spec = importlib.util.spec_from_file_location('lcf', os.path.join(LCF, 'common.py')); lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); KIND = lcf.KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
res = json.load(open(os.path.join(STUDY, 'logs', 'scaling_results.json')))['rock']; o = res['outline']

def card(name, fig, title, sub, idx, top, low, legend, cell):
    gap = 60 * K; n = len(idx); W = n * cell + (n - 1) * gap + 160 * K
    dd = ImageDraw.Draw(Image.new('RGB', (10, 10))); fo = f(27 * K); rows = [[]]; x = 80 * K
    for col, t in legend:
        w = 66 * K + dd.textlength(t, font=fo) + 44 * K
        if x + w - 44 * K > W - 80 * K and rows[-1]: rows.append([]); x = 80 * K
        rows[-1].append((col, t)); x += w
    Hh = 200 * K + cell + 150 * K + len(rows) * 52 * K + 120 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for k, i in enumerate(idx):
        x = 80 * K + k * (cell + gap); paste(im, os.path.join(R, fig, f'p{i}.png'), x, y, cell)
        ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell + gap - 8 * K)
    y += cell + 150 * K
    for r in rows:
        x = 80 * K
        for col, t in r: x = swatch(d, x, y, hexrgb(col), t, fo)
        assert x - 44 * K <= W - 80 * K, (name, x, W)
        y += 52 * K
    d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 1600; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size)
    return os.path.exists(os.path.join(OUT, name))

leg = [(KIND[0], 'shell 0 (the body)'), (KIND[1], 'shell 1'), (KIND[2], 'shell 2'), (KIND[3], 'shell 3'), (KIND[4], 'window pieces (flips)'),
       ('#efe6d2', 'the rock scaled by 1 + 2d/3 about O')]
ok = True
top = ['the rock', 'its 72 heptahedra'] + [f'depth {k}: {72 * (k + 1) * (k + 2) * (k + 3) // 6} pieces' for k in (1, 2, 3)]
low = [f'14 corners, 24 triangles, each split at its centre', '72 kinds, all handed (the body)'] + \
      [f'inside the rock × {Fr(o[str(k)]["lambda"])}; hull {100 * o[str(k)]["hull_share_build"]:.1f}% filled' for k in (1, 2, 3)]
ok &= card('scaling-rock.png', 'rock', 'Heptahedra as a scaling medium: an irregular rock grown by shells',
           'random rock (seed 20261209) coned from its centroid O, cut as in #126; each shell = the 72 pieces moved by (2/3)(X − O); '
           'outline = the rock × (1 + 2d/3) less vertex tips of fixed size · see-through, windows open · depths 1-3 at one scale',
           [0, 1, 2, 3, 4], top, low, leg[:4] + leg[5:], 330 * K)
sh = json.load(open(os.path.join(STUDY, 'logs', 'scaling_results.json')))
top = ['the rock, depth 3', 'sheared, depth 3', 'stretched, depth 3', 'one vertex sector, depth 3']
low = ['72 kinds (144 with the windows)', 'x + y/2 + z/3: the same build, mapped', 'x × 5/2, z × 3/5: the same build, mapped',
       f'{res["sectors"]["vertex"]["pieces"]} pieces, windows filled: no gap, no overlap']
ok &= card('scaling-affine.png', 'affine', 'Heptahedra as a scaling medium: the build follows any linear map',
           'the build of L(rock) is L(build of the rock), piece for piece (exact, 2160 pieces); kinds are kept for the rock, while the cube\'s one kind becomes '
           f'{sh["cube"]["shear"]["kinds"]} under the shear and {sh["cube"]["stretch"]["kinds"]} under the stretch · same scale (left three)',
           [0, 1, 2, 3], top, low, leg[:5], 380 * K)
print('FINAL ok' if ok else 'FINAL FAIL')
