# DICTO · dictospheres.com — compose one card per hexagon kind from renders/shots/kind<k>/p<i>.png, in the house style of
# 2026-12-09-roof-paths/scripts/compose.py (after ekp_compose_v4.py: dark warm ground, bold title, grey subtitle, two lines under each
# panel, swatches, the DICTO mark). Copy colours label the planes of the copies (neutral palette). With Claude (Anthropic).
import os, json
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(H, '..')
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True)
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
SEL = json.load(open(os.path.join(STUDY, 'logs', 'figsel.json')))
NAMES = {'1': 'the truncated triangle (sides 2 and 2/φ, all angles 120°)', '2': 'the regular hexagon (side φ)',
         '3': 'the mirror-plane hexagon (4 long + 2 short sides)', '4': 'the diagonal hexagon (2 long + 4 short sides)',
         '6': 'the three-corner hexagon (one mirror only)'}
FN = {3: 'tri', 4: 'quad', 5: 'pent', 6: 'hex', 8: 'oct', 9: '9-gon', 10: 'dec'}
ok = True
for kd, meta in SEL.items():
    n = len(meta); cell = 440 * K; gap = 40 * K; W = n * cell + (n - 1) * gap + 160 * K
    Hh = 200 * K + cell + 170 * K + 2 * 52 * K + 120 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    title = f'Pacioli-style solids from copies of {NAMES[kd]}'
    sub = 'copies through one centre, repeated by a rotation group, turned in their planes by θ; hull of all corners (see-through) · exact angles, certified hulls · DICTO’s idea'
    d.text((80 * K, 46 * K), title, font=fit(d, title, f(52 * K, True), W - 160 * K), fill=INK)
    d.text((80 * K, 122 * K), sub, font=fit(d, sub, f(26 * K), W - 160 * K), fill=MUTE)
    y = 200 * K
    for i, m in enumerate(meta):
        x = 80 * K + i * (cell + gap); paste(im, os.path.join(R, f'kind{kd}', f'p{i}.png'), x, y, cell)
        nm = (m['identified'][0] + ' pattern') if m['identified'] else ('generic angle' if m['generic'] else 'unnamed')
        if m['regular_faced']: nm = (m['identified'][0] if m['identified'] else 'regular-faced') + ' (exactly, all edges equal)'
        top = f"{m['group']} · θ = {m['theta_deg']:.4f}°"
        fc = ' + '.join(f"{c} {FN.get(int(k), k)}" for k, c in sorted(m['faces'].items(), key=lambda kv: int(kv[0])))
        mid = nm if (m['identified'] or m['generic']) else f"unnamed ({m['sym_group']} symmetry)"
        low = f"{m['copies']} copies · {m['corners']} corners · {fc} · {m['chirality']}"
        ctext(d, x + cell / 2, y + cell + 4 * K, top, f(26 * K, True), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 44 * K, mid, f(24 * K), INK, cell + gap - 8 * K)
        ctext(d, x + cell / 2, y + cell + 82 * K, low, f(21 * K), MUTE, cell + gap - 8 * K)
    y += cell + 170 * K; fo = f(25 * K); x = 80 * K
    for col, t in [('#e9dfc8', 'hull of all corners (see-through)'), ('#d6b46a', 'the hexagon copies: one colour per plane (neutral label colours)')]:
        x = swatch(d, x, y, hexrgb(col), t, fo)
    y += 52 * K
    note = 'last panel: a generic angle (one member of a one-parameter family of irregular solids); θ measured from the placement in the README'
    d.text((80 * K, y), note, font=fit(d, note, fo, W - 160 * K), fill=MUTE)
    d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 1800; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    name = f'pacioli-hexagons-kind{kd}.png'
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size); ok &= os.path.exists(os.path.join(OUT, name))
import sys; sys.path.insert(0, H)
from pacioli import controls
print('FINAL ok' if controls() and ok else 'FINAL FAIL')
