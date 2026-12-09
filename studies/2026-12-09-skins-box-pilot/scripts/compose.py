# DICTO · dictospheres.com — compose the skins pilot card from renders/shots/skins/p0-p2.png (render.py + the house shots.mjs) in the
# house card style (dark warm ground, bold title, grey subtitle, two lines under each panel, swatches, the DICTO mark; scutoid stand-in
# compose.py helpers). Numbers on the card are read from logs/report.json (report.py, FINAL ok). With Claude (Anthropic).
import os, json, sys
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..')
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders')"))
rep = json.load(open(os.path.join(STUDY, 'logs', 'report.json'))); v = rep['vessels']['TO-t5']; b = rep['vessels']['box-node-n8']
sys.path.insert(0, os.path.join(STUDY, '..', '2026-12-08-lattice-cell-figures', 'scripts'))
import importlib.util
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDY, '..', '2026-12-08-lattice-cell-figures', 'scripts', 'common.py')); lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
cell = 700; gap = 100 * K; n = 4; W = n * cell + (n - 1) * gap + 160 * K; Hh = 200 * K + cell + 150 * K + 3 * 52 * K + 120 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
title = 'One octet course round an empty core: every strut one length, every node a subset of the same 12 holes'
sub = (f"truncated-octahedron vessel, face edge 5 struts of 0.31 m: {v['bottle units']} bottle units, {v['hubs']} twelve-cap nodes; "
       f"empty core {v['empty fraction, built (inner clear / built outer)']*100:.0f}% of the built envelope; exact closure")
d.text((80 * K, 46 * K), title, font=fit(d, title, f(52 * K, True), W - 160 * K), fill=INK)
d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(26 * K), W - 160 * K), fill=MUTE)
top = ['the vessel, one eighth cut away', 'one corner sector, pulled apart', 'the cube box, inner side 8 periods', 'a vessel corner at true size']
low = [f"{v['outer across squares (m)']:.2f} m across · inner clear {v['built inner clear across squares (m)']:.2f} m",
       'heptahedra (#126 cut) and whole node pieces',
       f"{b['outer across squares (m)']:.2f} m across · {b['bottle units']} bottle units · {b['hubs']} nodes",
       'rhombic-dodecahedron nodes, caps on the faces']
y = 200 * K
for k in range(4):
    x = 80 * K + k * (cell + gap); paste(im, os.path.join(R, 'skins', f'p{k}.png'), x, y, cell)
    ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell - 8 * K)
    ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell - 8 * K)
y += cell + 150 * K; x = 80 * K
for row in ([(lcf.KIND[0], 'heptahedron of a tetrahedron'), (lcf.KIND[2], 'heptahedron of an octahedron')],
            [(lcf.KIND[1], 'node piece (the cut corners round a node)'), ('#cfc6b4', 'outer panel (see-through)')],
            [(lcf.KIND[3], 'twelve-cap node (rhombic dodecahedron)'), ('#b9c9c4', '500 ml bottle'), ('#6f8a9c', 'neck and cap')]):
    x = 80 * K
    for col, t in row: x = swatch(d, x, y, hexrgb(col), t, f(26 * K))
    assert x - 44 * K <= W - 80 * K
    y += 52 * K
d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
width = 2000; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
out = os.path.join(OUT, 'skins-pilot.png'); im.save(out, optimize=True); print(out, im.size)
print('FINAL ok' if os.path.exists(out) else 'FINAL FAIL')
