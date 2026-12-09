# DICTO · dictospheres.com — the new figures of the paper "Which Golden Zonohedra Fill Space" (draft 5, 9 Dec 2026), in the house card
# style (helpers of 2026-11-21-scutoid-stand-in compose.py, as paper_compose.py). With Claude (Anthropic).
#   fig-belts.png    one belt of each golden member: 4, 6, 8, 10 faces (shots paper2: belt-3..6)
#   fig-patches.png  translation patches of the prolate and oblate rhombohedra and Bilinski's dodecahedron, t1, t2, t3 labelled at their
#                    tips (render3d.project, exact camera)
#   fig-edges.png    the edges that cannot close: two RTs (gap 72) and three RIs (144 + 108 + 108), each in 3D and as the exact section
#                    by the plane perpendicular to the edge (sections from paper2_figs.py; the angles at the edge point are measured here
#                    from the section polygons and asserted)
#   fig-balance.png  the edge-balance count as a picture (schematic, numbers exact): per tile 1 : 3, per edge point 2 : 1, the ball count,
#                    and 6^m against (m + 2)^3
#   fig-mirror.png   each heptahedron kind of the RI (4) and of the RT (1) beside its mirror image
#   fig-rtcut.png    the RT cut into 120 heptahedra by hand, and one cone with its three cut corners (1/27 each, so 1/9)
#   fig-mixed.png    the 38 solids of Theorem 3, coloured by verdict, with the reason
# Colours are labels (a neutral palette), not app colours.
import os, json, math, importlib.util
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts', 'common.py'))
lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
spec = importlib.util.spec_from_file_location('r3', os.path.join(STUDIES, '2026-12-04-ekp-vacuus', 'renders', 'scripts', 'render3d.py'))
r3 = importlib.util.module_from_spec(spec); spec.loader.exec_module(r3)
src = open(os.path.join(STUDIES, '2026-11-21-scutoid-stand-in', 'renders', 'scripts', 'compose.py')).read()
exec(src[:src.index("def figure(")].replace("H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, 'renders'); OUT = os.path.join(H, 'figures')",
                                             f"R = os.path.join({STUDY!r}, 'renders', 'shots'); OUT = os.path.join({STUDY!r}, 'renders', 'cards')"))
os.makedirs(OUT, exist_ok=True); KIND = lcf.KIND
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
meta = json.load(open(os.path.join(STUDY, 'data', 'paper2_figs.json')))
mix = json.load(open(os.path.join(STUDY, 'data', 'mixed_zonohedra.json')))
ok = True
def check(c, m):
    global ok
    print(('  ok   ' if c else '  FAIL ') + m, flush=True); ok &= bool(c)
def shot(name): return os.path.join(R, 'paper2', f"p{meta[name]['index']}.png")
def proj(name, P, x, y, cell):
    m = meta[name]; q = r3.project(np.array(P, float), m['dir'], m['E'])
    return [(x + px * cell / r3.PX, y + py * cell / r3.PX) for px, py in q]
def save(im, name, Hh, W):
    d = ImageDraw.Draw(im); d.text((W - 80 * K - d.textlength(MARK, font=f(24 * K)), Hh - 56 * K), MARK, font=f(24 * K), fill=MUTE)
    width = 2000; im = im.resize((width, round(Hh * width / W)), Image.LANCZOS)
    im.quantize(256, method=2).save(os.path.join(OUT, name), optimize=True); print(name, im.size)
TONE = [hexrgb('#d6b46a'), hexrgb('#7f93a8')]; GAP = hexrgb('#b8604f'); ARROW = hexrgb('#e3d3b8'); C108, C144 = hexrgb('#6f9a8d'), hexrgb('#d6b46a')

def panels(names, caps, pw, gap, extra_h=150 * K, top=60 * K):
    W = len(names) * pw + (len(names) - 1) * gap + 160 * K; Hh = top + pw + extra_h + 110 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im); xs = []
    for i, (n, cp) in enumerate(zip(names, caps)):
        x = 80 * K + i * (pw + gap); xs.append(x)
        if n: paste(im, shot(n), x, top, pw)
        for li, t in enumerate(cp):
            ctext(d, x + pw / 2, top + pw + 12 * K + li * 36 * K, t, f(25 * K, True) if li == 0 else f(21 * K), INK if li == 0 else MUTE, pw + gap - 8 * K)
    return im, d, W, Hh, xs, top

# ---------- belts
info = [(3, 'prolate golden rhombohedron (3 axes)', 'tiles by translations'), (4, "Bilinski's dodecahedron (4 axes)", 'tiles by translations'),
        (5, 'rhombic icosahedron (5 axes)', 'no translation tiling (belt of 8)'), (6, 'rhombic triacontahedron (6 axes)', 'no translation tiling (belt of 10)')]
for k, _, _ in info: check(meta[f'belt-{k}']['belt'] == 2 * (k - 1), f'belt of the member on {k} axes: {2 * (k - 1)} faces')
im, d, W, Hh, xs, top = panels([f'belt-{k}' for k, _, _ in info], [(f'{2 * (k - 1)} faces', a, b) for k, a, b in info], 470 * K, 50 * K)
x = 80 * K; yl = top + 470 * K + 130 * K
for col, t in [(hexrgb('#d6b46a'), 'the belt of axis a (faces containing its direction)'), (hexrgb('#8f8a80'), 'other faces (see-through)'), (ARROW, 'axis a')]:
    x = swatch(d, x, yl, col, t, f(22 * K))
check(x <= W, 'belts: legend fits'); save(im, 'fig-belts.png', Hh, W)

# ---------- translation patches
pw = 560 * K
im, d, W, Hh, xs, top = panels(['tile-prolate', 'tile-oblate', 'tile-bilinski'],
                               [('prolate golden rhombohedron', 't1, t2, t3: the edge vectors (lattice of the faces)'),
                                ('oblate golden rhombohedron', 't1, t2, t3: the edge vectors (lattice of the faces)'),
                                ("Bilinski's dodecahedron", 't1, t2, t3: translations across three faces')], pw, 60 * K)
for x, n in zip(xs, ['tile-prolate', 'tile-oblate', 'tile-bilinski']):
    tips = proj(n, meta[n]['tips'], x, top, pw); o = proj(n, [meta[n]['origin']], x, top, pw)[0]
    for i, (tx, ty) in enumerate(tips):
        ux, uy = tx - o[0], ty - o[1]; L = math.hypot(ux, uy); nx, ny = -uy / L, ux / L
        if nx < 0: nx, ny = -nx, -ny                                  # label beside the arrow, on its right, at 70 % of its length
        lx, ly = o[0] + 0.7 * ux + 26 * K * nx, o[1] + 0.7 * uy + 26 * K * ny
        t = f't{i + 1}'; fo = f(26 * K, True); d.text((lx - d.textlength(t, font=fo) / 2, ly - 15 * K), t, font=fo, fill=ARROW)
    check(meta[n]['det_equals_volume'], f'{n}: |det(t1, t2, t3)| = volume (checked exactly in paper2_figs.py)')
ctext(d, W / 2, top + pw + 90 * K, 'eight copies at a t1 + b t2 + c t3 (a, b, c = 0 or 1), pulled apart by 12 %; the two tones only separate neighbours',
      f(21 * K), MUTE, W - 160 * K)
save(im, 'fig-patches.png', Hh, W)

# ---------- the edges that cannot close
def section_panel(d, x, y, pw, secs, cols, expect, gapdirs=None):
    allp = np.vstack([np.array(s) for s in secs]); s = 0.42 * pw / np.abs(allp).max(); cx, cy = x + pw / 2, y + pw / 2
    found = []; labels = []
    for sec, col in zip(secs, cols):
        pts = [(cx + s * p[0], cy - s * p[1]) for p in sec]
        check(all(x + 4 * K <= px <= x + pw - 4 * K and y + 4 * K <= py <= y + pw - 4 * K for px, py in pts), 'section polygon inside its panel')
        d.polygon(pts, fill=col, outline=BG); d.line(pts + [pts[0]], fill=(40, 34, 28), width=2 * K)
        S = np.array(sec); i0 = int(np.argmin(np.linalg.norm(S, axis=1))); assert np.linalg.norm(S[i0]) < 1e-9
        a1 = math.degrees(math.atan2(*S[i0 - 1][::-1])); a2 = math.degrees(math.atan2(*S[(i0 + 1) % len(S)][::-1]))
        lo, hi = sorted((a1 % 360, a2 % 360)); span = hi - lo
        cen = S.mean(0); ca = math.degrees(math.atan2(cen[1], cen[0])) % 360
        if not (lo <= ca <= hi): lo, hi, span = hi, lo + 360, 360 - span
        found.append(round(span, 6)); labels.append((math.radians((lo + hi) / 2), f'{span:.0f}°'))
    if gapdirs:
        a1, a2 = [math.degrees(math.atan2(g[1], g[0])) % 360 for g in gapdirs]; lo, hi = sorted((a1, a2))
        if hi - lo > 180: lo, hi = hi, lo + 360
        R_ = 0.40 * pw; d.pieslice((cx - R_, cy - R_, cx + R_, cy + R_), -hi, -lo, fill=GAP)
        mid = math.radians((lo + hi) / 2); t = f'{hi - lo:.0f}° left'; fo = f(26 * K, True)
        d.text((cx + 0.6 * R_ * math.cos(mid) - d.textlength(t, font=fo) / 2, cy - 0.6 * R_ * math.sin(mid) - 15 * K), t, font=fo, fill=INK)
        found.append(round(hi - lo, 6))
    for mid, t in labels:                              # labels after every polygon, so none is covered
        rr = 0.17 * pw; fo = f(30 * K, True); d.text((cx + rr * math.cos(mid) - d.textlength(t, font=fo) / 2, cy - rr * math.sin(mid) - 18 * K), t, font=fo, fill=BG)
    d.ellipse((cx - 7 * K, cy - 7 * K, cx + 7 * K, cy + 7 * K), fill=INK)
    check(sorted(found) == sorted(expect), f'section angles measured {found} = {expect}')
pw = 470 * K
im, d, W, Hh, xs, top = panels(['edge-rt', None, 'edge-ri', None],
                               [('(a) two rhombic triacontahedra', 'sharing a face: 144 + 144 = 288'),
                                ('(b) the section across the edge', '72° left: no angle of the RT (144)', 'and no face (180) fits'),
                                ('(c) three rhombic icosahedra', 'the forced filling round one edge'),
                                ('(d) the section across the edge', '144 + 108 + 108 = 360: two 108° edges', 'for each 144° edge')], pw, 50 * K)
er, ei = meta['edge-rt'], meta['edge-ri']
section_panel(d, xs[1], top, pw, er['sections'], [TONE[0], TONE[1]], [144.0, 144.0, 72.0], gapdirs=er['gap_dirs'])   # colours as in the 3D panel
section_panel(d, xs[3], top, pw, ei['sections'], [TONE[0], TONE[1], hexrgb(KIND[5])], [144.0, 108.0, 108.0])
save(im, 'fig-edges.png', Hh, W)

# ---------- the edge-balance count (schematic; numbers exact)
pw = 520 * K; gap = 60 * K; W = 3 * pw + 2 * gap + 160 * K; Hh = 60 * K + pw + 260 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im); y0 = 60 * K
x = 80 * K; base = y0 + pw - 40 * K; unit = 52 * K
def bar(x, h, col, lab, top_lab):
    d.rectangle((x, base - h, x + 90 * K, base), fill=col)
    ctext(d, x + 45 * K, base + 10 * K, lab, f(21 * K), INK, 140 * K); ctext(d, x + 45 * K, base - h - 34 * K, top_lab, f(24 * K, True), INK, 160 * K)
bar(x + 20 * K, 2 * unit, C108, '108°', '2a'); bar(x + 140 * K, 6 * unit, C144, '144°', '6a')
bar(x + 300 * K, 2 * 2.6 * unit, C108, '108°', '2'); bar(x + 410 * K, 2.6 * unit, C144, '144°', '1')
ctext(d, x + 125 * K, y0 + 10 * K, 'one tile: 1 : 3', f(25 * K, True), INK, 260 * K)
ctext(d, x + 410 * K, y0 + 10 * K, 'each edge point: 2 : 1', f(25 * K, True), INK, 260 * K)
d.line((x + 262 * K, y0 + 60 * K, x + 262 * K, base), fill=MUTE, width=2 * K)
# (b) ball count sketch: tiles as cells of a hexagonal grid, coloured by where they lie (schematic)
xb = 80 * K + pw + gap; cx, cy = xb + pw / 2, y0 + pw / 2; Rr = 0.30 * pw; dd = 0.10 * pw
cell = dd / 1.9
for i in range(-12, 13):
    for j in range(-12, 13):
        px = cx + cell * 1.75 * (i + 0.5 * (j % 2)); py = cy + cell * 1.52 * j; r = math.hypot(px - cx, py - cy)
        if r > Rr + dd + cell: continue
        col = TONE[0] if r - cell < Rr - dd else (TONE[1] if r - cell < Rr else (70, 62, 52))   # meets B(R - d) / meets B(R) / neither
        hx = [(px + 0.85 * cell * math.cos(math.radians(30 + 60 * k)), py + 0.85 * cell * math.sin(math.radians(30 + 60 * k))) for k in range(6)]
        d.polygon(hx, fill=col)
for rad, lab in [(Rr - dd, 'R − d'), (Rr, 'R'), (Rr + dd, 'R + d')]:
    d.ellipse((cx - rad, cy - rad, cx + rad, cy + rad), outline=INK, width=2 * K)
    lx, ly = cx + rad * 0.71 + 4 * K, cy - rad * 0.71 - 30 * K; fo = f(21 * K, True)
    d.rectangle((lx - 4 * K, ly, lx + d.textlength(lab, font=fo) + 4 * K, ly + 28 * K), fill=BG); d.text((lx, ly), lab, font=fo, fill=INK)
# (c) growth against volume
xc = xb + pw + gap; ms = [1, 2, 3, 4]; lg = lambda v: math.log10(v)
top_v = lg(1296); bw = 34 * K
for i, m_ in enumerate(ms):
    bx = xc + 40 * K + i * 115 * K
    for k_, (v, col) in enumerate([(6 ** m_, GAP), ((m_ + 2) ** 3, TONE[1])]):
        hgt = (pw - 140 * K) * lg(v) / top_v; xx = bx + k_ * (bw + 6 * K)
        d.rectangle((xx, base - hgt, xx + bw, base), fill=col); ctext(d, xx + bw / 2, base - hgt - 28 * K, str(v), f(19 * K, True), INK, bw + 40 * K)
    ctext(d, bx + bw + 3 * K, base + 10 * K, f'm = {m_}', f(21 * K), INK, 110 * K)
check(6 ** 3 > 5 ** 3 and 6 ** 2 <= 4 ** 3 and 6 <= 27, 'growth: 6^m <= (m + 2)^3 for m = 1, 2; 216 > 125 at m = 3')
caps = [('(a) edge length at each angle', 'a = √(φ + 2) × (sum of the lengths): per tile 1 : 3,', 'but every edge point of a tiling needs 2 : 1'),
        ('(b) the ball count (schematic)', 'tiles meeting B(R − d) lie in B(R), those meeting B(R)', 'lie in B(R + d): 2a N(R) ≥ 2 × 6a N(R − d)'),
        ('(c) growth against volume (log scale)', 'so N(R) ≥ 6 N(R − d): 6^m tiles against room', 'for (m + 2)³; 216 > 125 already at m = 3')]
for i, (t1, t2, t3) in enumerate(caps):
    x_ = 80 * K + i * (pw + gap)
    ctext(d, x_ + pw / 2, y0 + pw + 14 * K, t1, f(25 * K, True), INK, pw); ctext(d, x_ + pw / 2, y0 + pw + 52 * K, t2, f(21 * K), MUTE, pw)
    ctext(d, x_ + pw / 2, y0 + pw + 84 * K, t3, f(21 * K), MUTE, pw)
x = 80 * K; yl = y0 + pw + 140 * K
for col, t in [(TONE[0], 'tiles meeting B(R − d)'), (TONE[1], 'other tiles meeting B(R)'), (GAP, '6^m'), (TONE[1], '(m + 2)³')]:
    x = swatch(d, x, yl, col, t, f(22 * K))
check(x <= W, 'balance: legend fits'); save(im, 'fig-balance.png', Hh, W)

# ---------- mirror pairs
names = [f'pair-ri-{k}' for k in range(4)] + ['pair-rt-0']
caps = [(f'RI kind {k + 1}', f"{meta[f'pair-ri-{k}']['pieces']} pieces: {meta[f'pair-ri-{k}']['hands'][0]} + {meta[f'pair-ri-{k}']['hands'][1]}") for k in range(4)]
caps.append(('RT, its one kind', f"{meta['pair-rt-0']['pieces']} pieces: {meta['pair-rt-0']['hands'][0]} + {meta['pair-rt-0']['hands'][1]}"))
check([meta[n]['pieces'] for n in names] == [20, 20, 20, 20, 120] and all(meta[n]['hands'][0] == meta[n]['hands'][1] for n in names), 'mirror pairs: 4 × 20 (RI) and 120 (RT), equal hands')
pw = 400 * K
im, d, W, Hh, xs, top = panels(names, caps, pw, 40 * K, extra_h=120 * K)
for x in xs:
    for yy in range(int(top + 30 * K), int(top + pw - 30 * K), 18 * K): d.line((x + pw / 2, yy, x + pw / 2, yy + 9 * K), fill=MUTE, width=2 * K)
ctext(d, W / 2, top + pw + 86 * K, 'each piece (left) beside its mirror image (right) in the dashed plane; both hands occur in each solid, in equal numbers',
      f(21 * K), MUTE, W - 160 * K)
save(im, 'fig-mirror.png', Hh, W)

# ---------- the RT cut and the cut corners
pw = 700 * K
im, d, W, Hh, xs, top = panels(['rt-cut', 'corners'], [('(a) the RT cut into 120 heptahedra', 'pulled apart from the centre; 60 of each hand'),
                                                      ('(b) one cone and its three cut corners', 'each corner 1/27 of the cone (a third of each edge),',)], pw, 70 * K, extra_h=160 * K)
ctext(d, xs[1] + pw / 2, top + pw + 84 * K, 'together 1/9; the heptahedron keeps 8/9 and the centre', f(21 * K), MUTE, pw)
x = 80 * K; yl = top + pw + 130 * K
for col, t in [(hexrgb(KIND[1]), 'one hand'), (hexrgb(KIND[3]), 'the other hand (mirror image)'), (GAP, 'cut corner')]:
    x = swatch(d, x, yl, col, t, f(22 * K))
check(x <= W, 'RT cut: legend fits'); save(im, 'fig-rtcut.png', Hh, W)

# ---------- the 38 solids of Theorem 3
fam = [r for r in mix['family'] if r['status'] != 'flat']
check(len(fam) == 38 and sum(r['status'] == 'T' for r in fam) == 23, 'Theorem 3: 38 solids, 23 tile')
cell = 230 * K; gap = 22 * K; ncol = 8; lab_h = 80 * K; head_h = 50 * K
W = ncol * cell + (ncol - 1) * gap + 160 * K
groups = [([2], 'two five-fold axes + one more: parallelepipeds · tile'), ([3], 'three five-fold axes + one more (4 zones) · tile'),
          ([4], 'four five-fold axes + one more: tile only when the extra axis is the meet of the plane of two of the four axes with the plane of the other two'),
          ([5, 6], 'five or six five-fold axes + one more: no tiling')]
rows_needed = sum(math.ceil(sum(r['five_fold'] in js for r in fam) / ncol) for js, _ in groups)
Hh = 100 * K + len(groups) * head_h + rows_needed * (cell + lab_h) + 140 * K
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im); y = 50 * K
mixnames = {tuple(m['axes']): n for n, m in meta.items() if n.startswith('mix-')}
for js, head in groups:
    d.text((80 * K, y), head, font=fit(d, head, f(26 * K, True), W - 160 * K), fill=INK); y += head_h
    mem = [r for r in fam if r['five_fold'] in js]
    for c, r in enumerate(mem):
        if c and c % ncol == 0: y += cell + lab_h
        x = 80 * K + (c % ncol) * (cell + gap); n = mixnames[tuple(r['axes'])]
        paste(im, shot(n), x, y, cell)
        why = 'tiles (translations)' if r['status'] == 'T' else (("local test at " + (f"{min(r['local_fails_at']):.0f}°" if abs(min(r['local_fails_at']) - round(min(r['local_fails_at']))) < 1e-6 else f"≈ {min(r['local_fails_at']):.2f}°")) if r['status'] == 'L' else 'edge balance')
        ctext(d, x + cell / 2, y + cell + 2 * K, f"{r['five_fold']} five-fold + {r['extra']} · {r['faces']} faces", f(20 * K, True), INK, cell + gap - 6 * K)
        ctext(d, x + cell / 2, y + cell + 32 * K, why, f(20 * K), MUTE, cell + gap - 6 * K)
    y += cell + lab_h
x = 80 * K
for col, t in [(hexrgb(KIND[1]), 'tiles space (by translations)'), (hexrgb(KIND[9]), 'does not tile (local test or edge balance)')]:
    x = swatch(d, x, y + 6 * K, col, t, f(22 * K))
check(x <= W and y + 40 * K < Hh, 'mixed: layout fits'); save(im, 'fig-mixed.png', Hh, W)
print('FINAL ok' if ok else 'FINAL FAIL')
