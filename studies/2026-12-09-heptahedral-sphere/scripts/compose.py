# DICTO · dictospheres.com — compose the heptahedral sphere cards from renders/shots/<name>/p<i>.png in the house style of
# 2026-12-08-lattice-cell-figures/scripts/compose.py (after ekp_compose_v4.py: dark warm ground, bold title, grey subtitle, two lines under
# each panel, swatches, the DICTO mark). Colours label kinds (neutral palette, not the app's solid colours). Numbers on the cards are read
# from logs/sphere_results.json (sphere.py, FINAL ok). Writes renders/cards/sphere-f<f>.png and sphere-compare.png. With Claude (Anthropic).
import os, json, importlib.util
from PIL import Image, ImageDraw
from common import STUDY, LCF
spec = importlib.util.spec_from_file_location('lcf', os.path.join(LCF, 'common.py')); lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); KIND = lcf.KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
res = json.load(open(os.path.join(STUDY, 'logs', 'sphere_results.json')))

def card(name, fig, title, sub, idx, top, low, legend, cell, note=None):
    gap = 60 * K; n = len(idx); W = n * cell + (n - 1) * gap + 160 * K
    dd = ImageDraw.Draw(Image.new('RGB', (10, 10))); fo = f(27 * K); rows = [[]] if legend else []; x = 80 * K
    for col, t in legend:                                         # legend rows that fit the card
        w = 66 * K + dd.textlength(t, font=fo) + 44 * K
        if x + w - 44 * K > W - 80 * K and rows[-1]: rows.append([]); x = 80 * K
        rows[-1].append((col, t)); x += w
    if note: rows.append([])
    Hh = 200 * K + cell + 150 * K + len(rows) * 52 * K + 120 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(56 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(28 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for k, i in enumerate(idx):
        x = 80 * K + k * (cell + gap); paste(im, os.path.join(R, fig[k] if isinstance(fig, list) else fig, f'p{i}.png'), x, y, cell)
        ctext(d, x + cell / 2, y + cell + 4 * K, top[k], f(28 * K, True), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 48 * K, low[k], f(24 * K), MUTE, cell + gap - 8 * K)
    y += cell + 150 * K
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

def outside(r):
    fc = {int(s): n for s, n in r['H']['outside_faces'].items()}
    return 'outside: 20 hexagons, 12 pentagons' if r['f'] == 1 else f'outside: {sum(fc.values())} flat faces'

def hname(k, j):
    return f'heptahedron {j + 1} ×{k["count"]}' if k['achiral'] else f'heptahedron {j + 1} ×{k["right"]} + {k["left"]} mirror'

ok = True
for f_ in (1, 2, 3, 4):
    r = res[str(f_)]; hk = r['hepta_kinds']; pk = r['fill']['H']; nk = len(hk) + len(pk)
    legend = [(KIND[j], hname(k, j)) for j, k in enumerate(hk)]
    legend += [(KIND[len(hk) + j], f'pit piece, {p["degree"]}-ring ×{p["count"]}') for j, p in enumerate(pk)]
    chir = 'all pieces have a mirror plane' if all(k['achiral'] for k in hk) else 'one heptahedron kind handed, both hands present; all others have a mirror plane'
    ok &= card(f'sphere-f{f_}.png', f'f{f_}', f'The heptahedral sphere, frequency {f_}: {r["H"]["pieces"]} pieces, {nk} kinds',
               f'geodesic icosahedron of frequency {f_} (Buckminster Fuller; Goldberg; Caspar and Klug) coned from its centre, each cone cut as in #126; only the pits filled, up to the hull of the body · {chir}',
               [0, 1, 2, 3], ['whole', 'see-through', 'pulled apart by kind', 'one piece of each kind'],
               [outside(r), 'heptahedra see-through, pit pieces solid', 'each kind pushed out by its own step',
                f'{len(hk)} heptahedron kind{"s" if len(hk) > 1 else ""}, {len(pk)} pit piece kind{"s" if len(pk) > 1 else ""}'],
               legend, 380 * K, None)
low = []; top = []
for f_ in (1, 2, 3, 4):
    r = res[str(f_)]; top.append(f'f = {f_}: {r["H"]["pieces"]} pieces, {r["H"]["kinds"]} kinds')
    low.append(f'r/R = {r["H"]["in_circ"]:.3f}' + (' · truncated icosahedron' if f_ == 1 else ''))
r = res['1']; top.append(f'f = 1: {r["S"]["pieces"]} pieces, {r["S"]["kinds"]} kinds'); low.append(f'stars put back · r/R = {r["S"]["in_circ"]:.3f} · icosahedron')
ok &= card('sphere-compare.png', 'cmp', 'Heptahedral spheres: frequencies 1 to 4',
           'only the pits filled (left four): the outside is the hull of the heptahedron body; right: the vertex stars put back instead, the outside is the geodesic polyhedron itself · r/R = inradius/circumradius · same scale',
           [0, 1, 2, 3, 4], top, low, [], 330 * K,
           'colours label kinds within each sphere: heptahedron kinds first, then the pit pieces (or stars)')
print('FINAL ok' if ok else 'FINAL FAIL')
