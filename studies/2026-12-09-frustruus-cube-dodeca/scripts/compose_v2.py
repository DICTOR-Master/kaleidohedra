# DICTO · dictospheres.com — compose the PARALLEL version (v2) of the Frustruus (cube, dodecahedron) card (DICTO 9 Dec 2026). The original
# card (compose.py) stays unchanged. Kept as they were: the roofs/rooms panel and the layers k = 2 … 5 (renders/shots/frustruus/p0, p5–p8).
# New (renders/shots/frustruus-v2, from figs_v2.py): the roof slider as a full-width row (h = 0, 1/4, 1/φ, 4/5, 1, one common scale, each
# labelled with its symmetry group); the tension map as two clean views (shared with the cube / icosahedral only); the layers k = 0 and
# k = 1 as one representative part of each kind, large, with the whole layer as a thumbnail. House look of compose.py (dark ground,
# DICTO mark); violet = dodecahedron, green = cube (their app colours); every other colour is a label. With Claude (Anthropic).
import os, sys, json
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(H, '..')
src = open(os.path.join(STUDY, '..', '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True)
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
O = lambda i: os.path.join(R, 'frustruus', f'p{i}.png'); N = lambda i: os.path.join(R, 'frustruus-v2', f'p{i}.png')
info = json.load(open(os.path.join(STUDY, 'logs', 'figs-v2.json')))
VIOLET = hexrgb('#8a5cc4'); ok = True
FT, FS, FL = 34 * K, 28 * K, 27 * K                          # panel titles, sublines, labels (all ≥ 24 px on the 1600 px card)

def paste_box(im, path, x, y, w, h, crop=None):
    """paste a shot cropped to crop (or its own bbox + margin), scaled to fit (w, h), centred; returns the mapping shot px -> card px"""
    p = Image.open(path).convert('RGBA'); bb = crop or p.getbbox(); m = 24
    assert bb and bb[0] > 2 and bb[1] > 2 and bb[2] < PX - 2 and bb[3] < PX - 2, f'{path}: solid touches the shot edge {bb}'
    bb = (max(bb[0] - m, 0), max(bb[1] - m, 0), min(bb[2] + m, PX), min(bb[3] + m, PX)); q = p.crop(bb)
    s = min(w / q.width, h / q.height); q = q.resize((round(q.width * s), round(q.height * s)), Image.LANCZOS)
    ox, oy = x + (w - q.width) // 2, y + (h - q.height) // 2; im.paste(q, (ox, oy), q)
    return lambda px, py: (ox + (px - bb[0]) * s, oy + (py - bb[1]) * s), (ox, oy, ox + q.width, oy + q.height)

title = 'Frustruus (cube, dodecahedron) and the five cubes'
sub = 'cube edge 2, exact in ℚ(√5) · each cube alone: pyritohedral Th; the five depth layers together: every layer Ih · parts pulled apart'
cell = 520 * K; gap = 40 * K; W = 3 * cell + 2 * gap + 160 * K; L0 = 80 * K; CW = W - 160 * K
Hh = 5200 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
d.text((L0, 46 * K), title, font=fit(d, title, f(56 * K, True), CW), fill=INK)
d.text((L0, 122 * K), sub, font=fit(d, sub, f(28 * K), CW), fill=MUTE)
SMALL = [10 ** 9]
def caps(x, y, w, lines):
    for i, (t, fo, col) in enumerate(lines):
        SMALL[0] = min(SMALL[0], fit(d, t, fo, w).size); ctext(d, x + w / 2, y + i * (fo.size + 12 * K), t, fo, col, w)
    return y + sum(fo.size + 12 * K for _, fo, _ in lines)

# ---- row 1: the roofs (unchanged) · shared with the cube · icosahedral only
y = 190 * K
r1 = [(O(0), 'Frustruus (cube, dodecahedron)', 'Euclid’s 6 roofs, 2 + 2√5', '24 rooms, (1 + √5)/12 each'),
      (N(0), 'Shared with the cube', '4 three-fold axes, 3 mirror planes', 'and the cube'),
      (N(1), 'Icosahedral only', '6 five-fold axes', '12 mirror planes')]
for i, (shot, t1, t2, t3) in enumerate(r1):
    x = L0 + i * (cell + gap); paste(im, shot, x, y, cell)
    caps(x - gap / 2 + 4 * K, y + cell + 2 * K, cell + gap - 8 * K, [(t1, f(FT, True), INK), (t2, f(FS), MUTE), (t3, f(FS), MUTE)])
y += cell + 2 * K + FT + 2 * FS + 36 * K + 40 * K
ctext(d, W / 2, y, 'the tension: the dodecahedron keeps 120 symmetries, the cube 48; they share 24 (Th)', f(FS), MUTE, CW); y += FS + 70 * K

# ---- row 2: the roof slider, full width, one common scale (common crop of the five shots)
h1 = 'Does it spawn the dodecahedron?'; d.text((L0, y), h1, font=f(40 * K, True), fill=INK)
d.text((L0, y + 54 * K), 'the roof slider: roof height h over each face of the cube; each roof cut into its 4 rooms (two tones); cube edges green',
       font=fit(d, 'the roof slider: roof height h over each face of the cube; each roof cut into its 4 rooms (two tones); cube edges green', f(FS), CW), fill=MUTE)
y += 54 * K + FS + 30 * K
shots = [N(i) for i in range(2, 7)]
bbs = [Image.open(s).convert('RGBA').getbbox() for s in shots]
ub = (min(b[0] for b in bbs), min(b[1] for b in bbs), max(b[2] for b in bbs), max(b[3] for b in bbs))
g5 = 24 * K; c5 = (CW - 4 * g5) // 5
lab5 = [('h = 0', 'cube', 'Oh'), ('h = 1/4', '', 'Th'), ('h = 1/φ', 'regular dodecahedron', 'Ih'), ('h = 4/5', '', 'Th'),
        ('h = 1', 'rhombic dodecahedron', 'Oh')]
for i, (s, (a, b, c)) in enumerate(zip(shots, lab5)):
    x = L0 + i * (c5 + g5)
    if i == 2: d.rounded_rectangle((x - 8 * K, y - 10 * K, x + c5 + 8 * K, y + c5 + 3 * (FL + 12 * K) + 14 * K), radius=14 * K, outline=VIOLET, width=4 * K)
    paste_box(im, s, x, y, c5, c5, crop=ub)
    caps(x, y + c5 + 4 * K, c5, [(a, f(FL + 3 * K, True), INK), (b, f(FL), MUTE), (c, f(FL + 3 * K, True), VIOLET if i == 2 else INK)])
y += c5 + 3 * (FL + 12 * K) + 34 * K
ctext(d, W / 2, y, 'icosahedral only at h = 1/φ', f(38 * K, True), INK, CW); y += 38 * K + 14 * K
ctext(d, W / 2, y, 'Oh = full cube group (48), Th = pyritohedral (24), Ih = full icosahedral (120)', f(FS), MUTE, CW); y += FS + 80 * K

# ---- rows 3a, 3b: k = 0 and k = 1, each a full-width row: one part of each kind, large (one scale within a row), whole layer beside it
rw, th = CW - 360 * K, 340 * K
r3 = [('k0', 7, 8, 'k = 0: in no cube', '490 − 218√5 ≈ 2.537 · 102 parts'), ('k1', 9, 10, 'k = 1: in one cube', '600√5 − 1340 ≈ 1.641 · 180 parts')]
for key_, pr, pt, t1, t2 in r3:
    x = L0; inf = info[key_]
    mp, box = paste_box(im, N(pr), x, y, rw, 360 * K)
    _, tb = paste_box(im, N(pt), x + rw + 20 * K, y, th, th)
    caps(x + rw, tb[3] + 6 * K, th + 40 * K, [('whole layer', f(FL), MUTE)])
    E = inf['E']; ly = box[3] + 12 * K; prev = -1
    for i, kd in enumerate(inf['kinds']):
        px = (inf['x'][i] / E + 1) / 2 * PX; cx, _ = mp(px, 0)
        txt = f"{kd['count']} × {kd['stab']}"; fo = f(FL + 3 * K, True); tw = d.textlength(txt, font=fo) + 42 * K
        x1 = cx - tw / 2; d.rounded_rectangle((x1, ly + 7 * K, x1 + 30 * K, ly + 29 * K), radius=5 * K, fill=hexrgb(inf['shade'][i]))
        d.text((x1 + 42 * K, ly), txt, font=fo, fill=INK)
        ok &= x1 >= x - 10 * K and x1 + tw <= x + rw + 10 * K and x1 > prev + 10 * K; prev = x1 + tw
    kinds = ' + '.join(f"{kd['count']} {kd['stab']}" for kd in inf['kinds'])
    y = caps(x, max(ly + FL + 40 * K, tb[3] + FL + 30 * K), CW, [(t1, f(FT, True), INK), (t2 + ' = ' + kinds, f(FS), MUTE),
                                          ('one part of each kind, large, turned to show its depth (all others are its images under Ih)', f(FL), MUTE)])
    y += 60 * K
# ---- rows 4–5: the layers k = 2 … 5 as they were; the legend beside k = 5
r4 = [(O(5), 'k = 2: in two cubes', '1300 − 580√5 ≈ 3.081 · 80 parts'), (O(6), 'k = 3: in three cubes', '260√5 − 580 ≈ 1.378 · 60 parts'),
      (O(7), 'k = 4: in four cubes', '180 − 80√5 ≈ 1.115 · 30 parts')]
for i, (shot, t1, t2) in enumerate(r4):
    x = L0 + i * (cell + gap); paste(im, shot, x, y, cell)
    caps(x - gap / 2 + 4 * K, y + cell + 2 * K, cell + gap - 8 * K, [(t1, f(FT, True), INK), (t2, f(FS), MUTE)])
y += cell + 2 * (FT + 12 * K) + 50 * K
paste(im, O(8), L0, y, cell)
caps(L0 - gap / 2 + 4 * K, y + cell + 2 * K, cell + gap - 8 * K, [('k = 5: in all five', f(FT, True), INK), ('rhombic triacontahedron', f(FS), MUTE), ('20√5 − 40 ≈ 4.721', f(FS), MUTE)])
legend = [[('#8a5cc4', 'dodecahedron'), ('#488e48', 'Euclid’s cube')],
          [('#d6b46a', 'rooms (two tones alternate)'), ('#b49ae0', 'rooms at h = 1/φ')],
          [('#d08a5c', 'shared with the cube: 3-fold axes, mirror planes')],
          [('#7f93a8', 'icosahedral only: 5-fold axes, mirror planes')],
          [('#efe5d3', ''), ('#c2ab84', ''), ('#8c7a5d', 'k = 0 part kinds'), ('#dcbab2', ''), ('#a8736b', 'k = 1 part kinds')],
          [('#d6b46a', 'k = 2'), ('#9c7448', 'k = 3'), ('#7f93a8', 'k = 4'), ('#5f6f86', 'k = 5')],
          [(None, 'every layer keeps the full icosahedral group Ih')]]
lx0 = L0 + cell + gap + 20 * K; ly = y + 30 * K; fo = f(FL)
for lr in legend:
    x = lx0
    for col, txt in lr:
        if col is None: d.text((x, ly), txt, font=fo, fill=MUTE); x += d.textlength(txt, font=fo) + 20 * K
        elif txt == '': d.rounded_rectangle((x, ly + 6 * K, x + 54 * K, ly + 26 * K), radius=5 * K, fill=hexrgb(col)); x += 66 * K
        else: x = swatch(d, x, ly, hexrgb(col), txt, fo)
    ok &= x - 44 * K <= W - 40 * K
    ly += 56 * K
y = max(y + cell + FT + 2 * FS + 36 * K, ly) + 60 * K
d.text((W - 80 * K - d.textlength(MARK, font=f(26 * K)), y), MARK, font=f(26 * K), fill=MUTE)
Hh = y + 80 * K; im = im.crop((0, 0, W, Hh))
width = 1600; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
name = os.path.join(OUT, 'frustruus-cube-dodeca-v2.png'); im.save(name, optimize=True); print('renders/cards/frustruus-cube-dodeca-v2.png', im.size)
print('smallest caption text on the card:', round(min(SMALL[0], FL) * width / W), 'px (legend', round(FL * width / W), 'px)')
print('FINAL ok' if ok and os.path.exists(name) else 'FINAL FAIL (a label or the legend overflows, or no card)')
