# Composes the Cleo star figure, version 2 (fourteen stations; Vajrayana v5, Figure 1), 12 Dec 2026.
# usage: python3 scripts/cleo_figure14.py <old figure cleo-star.jpg> <shots folder with one-KS.png, one-DS.png>
#        <fourteen-inner.png> <out.jpg>
# The two build panels and the twelve old station tiles are taken from the first figure unchanged (same camera, same
# scale); the Keystone and the Dancing Sun tiles are shot with render_cleo14.html (shoot_cleo14.mjs) at the same camera
# and scale (control: the re-shot ID and O tiles differ from the old ones by about 1 grey level, JPEG noise). The third
# panel is the inner-stations render of the fourteen-station cycle (study 2026-12-10-loose-step-dprime-id).
import sys
from PIL import Image, ImageDraw, ImageFont
OLD, D, INNER, OUT = sys.argv[1:5]
F = '/usr/share/fonts/truetype/dejavu/DejaVuSans'
f = lambda s, b=False: ImageFont.truetype(F + ('-Bold' if b else '') + '.ttf', s)
BG, INK, MUTE = (244, 241, 234), (43, 38, 32), (109, 101, 86)
W, Hh = 2460, 1560
old = Image.open(OLD).convert('RGB')
im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
d.text((40, 30), 'The Cleo star build in the golden cycle', font=f(46, True), fill=INK)
d.text((40, 92), "I (20 Cleo-Icos) ⊂ Cleo star ⊂ D′ = (2/3)·D ⊂ Keystone ⊂ ID ⊂ O ⊂ Dancing Sun ⊂ rTI ⊂ TI ⊂ H ⊂ jtI ⊂ RT ⊂ M ⊂ I·φ³",
       font=f(25), fill=MUTE)
d.text((40, 124), "(exact in ℚ(√5); the Dancing Sun in ℚ(√2, √3, √5))", font=f(21), fill=MUTE)
# the two build panels with their captions, unchanged
im.paste(old.crop((0, 150, 1600, 990)), (0, 150))
# third panel: the centre of the fourteen-station cycle
x = 40 + 2 * 800
p = Image.open(INNER).convert('RGB').resize((720, 720)); im.paste(p, (x, 150))
t = 'In the cycle'; tw = d.textlength(t, font=f(30, True)); d.text((x + 360 - tw / 2, 885), t, font=f(30, True), fill=INK)
for j, s in enumerate(['a slice removed: the build at the centre,', 'inside the Keystone (blue) and the outer shells']):
    sw = d.textlength(s, font=f(21)); d.text((x + 360 - sw / 2, 928 + 28 * j), s, font=f(21), fill=MUTE)
d.text((40, 1020), 'The fourteen stations at true scale', font=f(30, True), fill=INK)
oldidx = {'I': 0, 'star': 1, 'Dp': 2, 'ID': 3, 'O': 4, 'rTI': 5, 'TI': 6, 'H': 7, 'jtI': 8, 'RT': 9, 'M': 10, 'Ip3': 11}
order = [('I', 'I'), ('star', 'Cleo star'), ('Dp', 'D′'), ('KS', 'Keystone'), ('ID', 'ID'), ('O', 'O'), ('DS', 'Dancing Sun'),
         ('rTI', 'rTI'), ('TI', 'TI'), ('H', 'H'), ('jtI', 'jtI'), ('RT', 'RT'), ('M', 'M'), ('Ip3', 'I·φ³')]
T, S = 168, 170                      # tile size and spacing: every tile scaled by the same factor 168/196, so true scale holds
for i, (k, l) in enumerate(order):
    if k in oldidx:
        j = oldidx[k]; tile = old.crop((40 + j * 200, 1080, 40 + j * 200 + 196, 1276))
    else:
        tile = Image.open(f'{D}/one-{k}.png').convert('RGB').resize((196, 196))
    tile = tile.resize((T, T)); xx = 40 + i * S
    im.paste(tile, (xx, 1090))
    fs = 21 if len(l) > 8 else 23
    lw = d.textlength(l, font=f(fs, True)); d.text((xx + T / 2 - lw / 2, 1270), l, font=f(fs, True), fill=INK)
d.text((40, 1370), "Exact: the 20 Cleo-Icos, 20 spikes, 12 inward pyramids and 30 valley tetrahedra (one shape) fill D′ with remainder 0; volumes: core and spikes", font=f(22), fill=MUTE)
d.text((40, 1402), "−5/12 + 5√5/12 each set, pyramids 5/9 − √5/27 in all, valleys 25/18 − 5√5/18 in all; D′ = 10/9 + 14√5/27.", font=f(22), fill=MUTE)
d.text((W - 300, Hh - 50), 'DICTO · dictospheres.com', font=f(22), fill=MUTE)
im.save(OUT, quality=88); print(OUT, im.size)
