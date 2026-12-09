# Part II: crops of three captions of Goldberg's 1977 table from our copy (the publisher's scan, bilevel, 240 pixels per inch),
# rendered at 600 dpi, as Part I kept one crop of the 1972 table: the captions of 6-VI and 6-X (p. 101) and of 6-XIV (p. 102).
# Only the caption text is cropped (no drawing). Check: the pages render at the expected size and every crop holds ink.
# Usage: figs_part2_scancrops.py GOLDBERG1977.pdf OUTDIR [probe]
import sys, os, subprocess, tempfile
from PIL import Image
PDF, OUTD = sys.argv[1], sys.argv[2]
CROPS = {'scan-1977-p101-6VI.png': (3, (520, 1150, 1500, 1360)), 'scan-1977-p101-6X.png': (3, (520, 3200, 1500, 3480)),
         'scan-1977-p102-6XIV.png': (4, (520, 1220, 1500, 1520))}
tmp = tempfile.mkdtemp(); ok = True; pages = {}
for pg in (3, 4):
    subprocess.run(['pdftoppm', '-r', '600', '-f', str(pg), '-l', str(pg), '-gray', '-png', PDF, os.path.join(tmp, 'p')], check=True)
    pages[pg] = Image.open(os.path.join(tmp, 'p-%02d.png' % pg)); ok &= pages[pg].size == (3784, 5642)
if len(sys.argv) > 3:
    pages[4].crop((400, 300, 1700, 1200)).save(os.path.join(OUTD, 'probe.png')); sys.exit()
for name, (pg, box) in CROPS.items():
    im = pages[pg].crop(box).convert('L'); ink = sum(1 for v in im.tobytes() if v < 128); ok &= ink > 2000
    im.save(os.path.join(OUTD, name)); print(name, im.size, 'ink pixels', ink)
# the 6-VI and 6-X captions side by side (one card, labelled with page and entry; no other change to the crops)
from PIL import ImageDraw, ImageFont
a = Image.open(os.path.join(OUTD, 'scan-1977-p101-6VI.png')).convert('RGB'); b = Image.open(os.path.join(OUTD, 'scan-1977-p101-6X.png')).convert('RGB')
cv = Image.new('RGB', (a.width + b.width + 120, max(a.height, b.height) + 90), 'white'); d = ImageDraw.Draw(cv)
f = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 30)
cv.paste(a, (30, 20)); cv.paste(b, (a.width + 90, 20))
d.text((30, cv.height - 50), '1977, p. 101: 6-VI ("1/4 of cube")', fill=(90, 90, 90), font=f)
d.text((a.width + 90, cv.height - 50), '1977, p. 101: 6-X ("1/3 of cube")', fill=(90, 90, 90), font=f)
d.line((a.width + 60, 20, a.width + 60, cv.height - 70), fill=(190, 190, 190), width=2)
if os.environ.get('LOGO'):
    lg = Image.open(os.environ['LOGO']).convert('RGBA'); lg.thumbnail((56, 56)); cv.paste(lg, (cv.width - lg.width - 10, cv.height - lg.height - 6), lg)
cv.save(os.path.join(OUTD, 'scan-1977-p101-6VI-6X.png'))
print('FINAL ok' if ok else 'FINAL FAIL')
