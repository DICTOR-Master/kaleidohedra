# Render of the heptahedra of a 3D Penrose patch (30 Nov 2026; with Claude (Anthropic)); pieces from penrose_hepta.py (checked:
# no overlaps, ball covered). Gold = halves of prolate rhombohedra, slate = halves of oblate; (a) a ball of radius 5,
# (b) the same ball with the pieces pulled apart from the centre. 4 Dec 2026 (#126 Version 3, DICTO 4 Dec "8-10 ok", decision 10):
# the title line is set in the largest size up to 34 that fits the card (it was cut at the right edge); pieces and colours unchanged.
import sys, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_penrose.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
BLUEI = np.array([58, 112, 205]) / 255   # icosahedron colour: the Cleo-Icos piece (1 Dec, colours made consistent)
Hs = np.load('/tmp/penrose_pieces.npy'); K = np.load('/tmp/penrose_kinds.npy')
sel = [(H, BLUEI if k else SLATE) for H, k in zip(Hs, K) if np.linalg.norm(H.mean(0)) < 5.0]
O = np.zeros(3); Rv = view(np.array([0.4, -1.0, 0.5]))
lim = max(np.linalg.norm(H, axis=1).max() for H, _ in sel) * 1.05
pa = render(sel, Rv, lim, O)
apart = [(H + 0.35 * H.mean(0), c) for H, c in sel]
pb = render(apart, Rv, lim * 1.35, O)
W, Hh = 2 * W1, H1 + 210
canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
for k, (im, t1, t2) in enumerate(((pa, f'(a) {len(sel)} heptahedra of a 3D Penrose tiling', 'blue: Cleo-Icos heptahedra (prolate halves) · slate: oblate halves'),
                                   (pb, '(b) pulled apart', 'each rhombohedron = two congruent heptahedra'))):
    canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
TITLE = 'Heptahedra in a non-periodic tiling (3D Penrose patch, each rhombohedron cut at its three-fold corner)'
ft = 34
while d.textlength(TITLE, font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', ft)) > W - 80: ft -= 1
d.text((40, 12), TITLE, fill=(30, 30, 30), font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', ft))
print('title size', ft, 'width', d.textlength(TITLE, font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', ft)), 'of', W - 80)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); canvas.paste(lg, (W - lg.width - 30, Hh - lg.height - 20), lg)
canvas.save(OUT); print(len(sel), "FINAL ok" if len(sel) > 50 else "FINAL FAIL")
