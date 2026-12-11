# The icosidodecahedron-star figure, version 2 (Vajrayana v5, Figure 6), 12 Dec 2026: the three render panels of the
# first figure unchanged; the wording updated: the working letter X replaced by the symbol PT and the name DICTO
# Palintriacontahedron (DICTO, 10 Dec); 'bridge' replaced by the plain statement (it lies across the seam).
# usage: python3 scripts/idstar_figure_v2.py <old id-star.jpg> <out.jpg>
import sys
from PIL import Image, ImageDraw, ImageFont
OLD, OUT = sys.argv[1:3]
F = '/usr/share/fonts/truetype/dejavu/DejaVuSans'
f = lambda s, b=False: ImageFont.truetype(F + ('-Bold' if b else '') + '.ttf', s)
BG, INK, MUTE = (244, 241, 234), (43, 38, 32), (109, 101, 86)
old = Image.open(OLD).convert('RGB'); W, Hh = old.size
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
im.paste(old.crop((0, 140, W, 905)), (0, 140))
d.text((40, 25), 'The icosidodecahedron star and its hull, the DICTO Palintriacontahedron PT', font=f(40, True), fill=INK)
d.text((40, 88), "Spikes at full height (the ID's own central pyramids, flipped out): no tuning. Exact in ℚ(√5).", font=f(25), fill=MUTE)
cols = [(430, 'The ID star', ['20 triangular spikes (cyan) and 12 pentagonal spikes', '(gold) on the icosidodecahedron']),
        (1240, 'Inside its hull PT', ['32 tips, 60 faces: every face is half a rhombic-', 'dodecahedron rhombus (cos = 1/3 and 1/√3, exact)']),
        (2050, 'PT and the next turn', ['PT (gold) interlocks with I·φ³ (cyan): each pokes out of', 'the other; PT lies across the seam between two turns'])]
for cx, t, sub in cols:
    tw = d.textlength(t, font=f(30, True)); d.text((cx - tw / 2, 938), t, font=f(30, True), fill=INK)
    for j, s in enumerate(sub):
        sw = d.textlength(s, font=f(21)); d.text((cx - sw / 2, 982 + 30 * j), s, font=f(21), fill=MUTE)
d.text((W - 330, Hh - 45), 'DICTO · dictospheres.com', font=f(22), fill=MUTE)
im.save(OUT, quality=88); print(OUT, im.size)
