# DICTO · dictospheres.com — the three figures of the paper "Which Golden Zonohedra Fill Space" (draft of 9 Dec 2026), in the house card
# style (helpers of 2026-11-21-scutoid-stand-in compose.py, as compose.py here). With Claude (Anthropic).
#   fig-family.png  the 28 listed members (shots renders/shots/family/p0..p27 of figs.py), four rows by number of axes;
#   fig-angles.png  (a) the rhombic icosahedron, edges coloured by dihedral angle (shot paper/p0 of paper_figs.py); (b) one belt octagon,
#                   the projection along a five-fold axis, drawn from exact coordinates, with its angles; (c) the only filling round a
#                   generic edge point, 108 + 108 + 144;
#   fig-cut.png     the rhombic icosahedron cut into its 80 heptahedra (paper/p1) and one heptahedron of each of the 4 kinds (paper/p2-p5).
# Numbers are read from data/golden_zonohedra.json and data/paper_figs.json; the octagon angles are computed here and asserted.
# Colours are labels (tiles / does not tile; 108 / 144; kinds), a neutral palette, not app colours.
import os, json, math, importlib.util
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts', 'common.py'))
lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
src = open(os.path.join(STUDIES, '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); KIND = lcf.KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
C108, C144 = hexrgb('#6f9a8d'), hexrgb('#d6b46a')
KCOL = [KIND[0], KIND[2], KIND[5], KIND[6]]
rows = json.load(open(os.path.join(STUDY, 'data', 'golden_zonohedra.json')))
pf = json.load(open(os.path.join(STUDY, 'data', 'paper_figs.json')))
ok = True


def save(im, name, Hh, W):
    d = ImageDraw.Draw(im); d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 2000; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size)


# ---------- Figure 1: the family
cell = 250 * K; gap = 26 * K; ncol = 8; lab_h = 88 * K; head_h = 54 * K
W = ncol * cell + (ncol - 1) * gap + 160 * K
groups = [(3, 'three axes: golden parallelepipeds (prolate and oblate rhombohedron types) · tile by translations'),
          (4, "four axes: Bilinski's dodecahedron type · tiles by translations (belts of 6 faces)"),
          (5, "five axes: Fedorov's rhombic icosahedron type · does not tile (edge balance, Theorem 1)"),
          (6, "six axes: Kepler's rhombic triacontahedron type · does not tile (144° at every edge)")]
Hh = 120 * K + len(groups) * (head_h + cell + lab_h) + 150 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
y = 50 * K
for k, head in groups:
    d.text((80 * K, y), head, font=fit(d, head, f(28 * K, True), W - 160 * K), fill=INK); y += head_h
    members = [(j, r) for j, r in enumerate(rows) if r['k'] == k]
    for c, (j, r) in enumerate(members):
        x = 80 * K + c * (cell + gap); paste(im, os.path.join(R, 'family', f'p{j}.png'), x, y, cell)
        ctext(d, x + cell / 2, y + cell + 4 * K, (r['member'].split()[0] + ' · ' if k == 3 else '') + 'lengths ' + ' '.join('1' if l == '1' else 'φ' for l in r['lengths']), f(22 * K, True), INK, cell + gap - 6 * K)
        ctext(d, x + cell / 2, y + cell + 36 * K, f"{r['faces']} faces · {r['hepta']['kinds']} heptahedron kind{'s' if r['hepta']['kinds'] > 1 else ''}",
              f(19 * K), MUTE, cell + gap - 6 * K)
    y += cell + lab_h
x = 80 * K
for col, t in [(KIND[1], 'tiles space'), (KIND[9], 'Dehn invariant zero, does not tile')]:
    x = swatch(d, x, y + 10 * K, hexrgb(col), t, f(22 * K))
ok &= x <= W
save(im, 'fig-family.png', Hh, W)

# ---------- Figure 2: the angles
PHI = (1 + 5 ** .5) / 2
AX = [np.array(v, float) for v in [(0, 1, PHI), (0, 1, -PHI), (1, PHI, 0), (1, -PHI, 0), (PHI, 0, 1), (-PHI, 0, 1)]]
g = AX[0] / np.linalg.norm(AX[0]); gens = [AX[i] for i in (1, 2, 3, 4)]      # the belt of axis a in the member on axes a-e
e1 = np.cross(g, [1, 0, 0]); e1 /= np.linalg.norm(e1); e2 = np.cross(g, e1)
G2 = [np.array([v @ e1, v @ e2]) for v in gens]
G2 = [v if (math.atan2(v[1], v[0]) % (2 * math.pi)) < math.pi else -v for v in G2]
G2.sort(key=lambda v: math.atan2(v[1], v[0]))
Vt = [-sum(G2) / 2]
for v in G2 + [-v for v in G2][:-1]: Vt.append(Vt[-1] + v)
Vt = np.array(Vt); n = len(Vt)
angs = []
for i in range(n):
    a, b = Vt[i - 1] - Vt[i], Vt[(i + 1) % n] - Vt[i]
    angs.append(round(math.degrees(math.acos(a @ b / np.linalg.norm(a) / np.linalg.norm(b))), 6))
print('belt octagon angles', angs); ok &= sorted(angs) == [108] * 2 + [144] * 6

pw = 560 * K; gap2 = 70 * K; W = 3 * pw + 2 * gap2 + 160 * K; cap_h = 150 * K
Hh = 60 * K + pw + cap_h + 120 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im); y0 = 60 * K
xa = 80 * K; paste(im, os.path.join(R, 'paper', 'p0.png'), xa, y0, pw)
xb = xa + pw + gap2; s = 0.40 * pw / np.abs(Vt).max(); cx, cy = xb + pw / 2, y0 + pw / 2
pts = [(cx + s * p[0], cy - s * p[1]) for p in Vt]
d.polygon(pts, fill=(68, 62, 54)); d.line(pts + [pts[0]], fill=(200, 190, 170), width=3 * K)
for (px, py), a in zip(pts, angs):
    col = C108 if a == 108 else C144
    d.ellipse((px - 11 * K, py - 11 * K, px + 11 * K, py + 11 * K), fill=col)
    ux, uy = px - cx, py - cy; L = math.hypot(ux, uy); tx, ty = px + 52 * K * ux / L, py + 52 * K * uy / L
    t = f'{a:.0f}°'; fo = f(28 * K, True); d.text((tx - d.textlength(t, font=fo) / 2, ty - 16 * K), t, font=fo, fill=col)
xc = xb + pw + gap2; cx, cy, rr = xc + pw / 2, y0 + pw / 2, 0.33 * pw
start = -90
for a, col, lab in [(144, C144, '144° edge'), (108, C108, '108° edge'), (108, C108, '108° edge')]:
    d.pieslice((cx - rr, cy - rr, cx + rr, cy + rr), start, start + a, fill=col, outline=BG, width=5 * K)
    mid = math.radians(start + a / 2); t = f'{a}°'; fo = f(34 * K, True)
    d.text((cx + 0.55 * rr * math.cos(mid) - d.textlength(t, font=fo) / 2, cy + 0.55 * rr * math.sin(mid) - 20 * K), t, font=fo, fill=BG)
    t = lab; fo = f(22 * K)
    lx, ly = cx + 1.08 * rr * math.cos(mid), cy + 1.08 * rr * math.sin(mid)
    d.text((lx if math.cos(mid) >= 0 else lx - d.textlength(t, font=fo), ly - 12 * K), t, font=fo, fill=INK)
    start += a
d.ellipse((cx - 8 * K, cy - 8 * K, cx + 8 * K, cy + 8 * K), fill=INK)
caps = [('(a) the rhombic icosahedron', '10 edges at 108° (the outline in this view),', '30 at 144°; in every zone 2 at 108° and 6 at 144°'),
        ('(b) a belt seen along its axis', 'four of the five lines at 36° steps: gaps 36, 36, 36, 72', 'give the angles 144, 144, 144, 108, twice round'),
        ('(c) round a generic edge point', 'the only fillings of 360°: 144 + 108 + 108;', 'no point of a face (180°) can enter')]
for i, (t1, t2, t3) in enumerate(caps):
    x = 80 * K + i * (pw + gap2)
    ctext(d, x + pw / 2, y0 + pw + 14 * K, t1, f(26 * K, True), INK, pw)
    ctext(d, x + pw / 2, y0 + pw + 54 * K, t2, f(21 * K), MUTE, pw)
    ctext(d, x + pw / 2, y0 + pw + 86 * K, t3, f(21 * K), MUTE, pw)
x = 80 * K; yl = y0 + pw + cap_h
for col, t in [(C108, 'dihedral angle 108°'), (C144, 'dihedral angle 144°')]:
    x = swatch(d, x, yl, col, t, f(22 * K))
save(im, 'fig-angles.png', Hh, W)

# ---------- Figure 3: the heptahedral cut
big = 760 * K; sm = 300 * K; gap3 = 40 * K; W = 80 * K + big + 60 * K + 2 * sm + gap3 + 80 * K
Hh = 60 * K + big + 170 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im); y0 = 60 * K
paste(im, os.path.join(R, 'paper', 'p1.png'), 80 * K, y0, big)
ctext(d, 80 * K + big / 2, y0 + big + 10 * K, '(a) 80 heptahedra, pulled apart from the centre', f(26 * K, True), INK, big)
ri = [r for r in rows if r['member'] == 'rhombic icosahedron'][0]
ok &= ri['hepta']['pieces'] == 80 and ri['hepta']['kinds'] == 4 == pf['kinds']
xs = 80 * K + big + 60 * K
for q in range(4):
    x = xs + (q % 2) * (sm + gap3); y = y0 + 20 * K + (q // 2) * (sm + 80 * K)
    paste(im, os.path.join(R, 'paper', f'p{2 + q}.png'), x, y, sm)
    n_, h_ = ri['hepta']['list'][q]
    ctext(d, x + sm / 2, y + sm + 6 * K, f'kind {q + 1}: {n_} pieces, {h_.split()[1]}', f(22 * K, True), INK, sm + gap3)
ctext(d, xs + sm + gap3 / 2, y0 + big + 10 * K, '(b) one piece of each kind, each at its own scale', f(26 * K, True), INK, 2 * sm + gap3)
x = 80 * K; yl = y0 + big + 70 * K
for q in range(4): x = swatch(d, x, yl, hexrgb(KCOL[q]), f'kind {q + 1}', f(22 * K))
ok &= x <= W
save(im, 'fig-cut.png', Hh, W)
print('FINAL ok' if ok else 'FINAL FAIL')
