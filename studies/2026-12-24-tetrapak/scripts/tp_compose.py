# Compose the tetrapak paper figures on the dark ground of the gold standard (#43; new_solids_compose.py of
# studies 2026-10-21-og-turned-out), from the shots of tp.html.  usage: tp_compose.py SHOTS LABELS OUTDIR
import os, sys, json
from PIL import Image, ImageDraw, ImageFont
S, LBL, OUT = sys.argv[1:4]; L = json.load(open(LBL))
F = '/usr/share/fonts/truetype/dejavu/DejaVuSans'; f = lambda s, b=False: ImageFont.truetype(F + ('-Bold' if b else '') + '.ttf', s)
INK, MUTE, BG = (238, 230, 214), (176, 165, 148), (20, 15, 11)
K = 2
def sheet(idx, cols, path, title=None, sub=None, cell=420, gap=36):
    cell, gap = cell * K, gap * K
    rows = (len(idx) + cols - 1) // cols; top = (190 if title else 40) * K; W = cols * cell + (cols - 1) * gap + 160 * K; Hh = top + rows * (cell + 130 * K) + 80 * K
    im = Image.new('RGB', (W, Hh), BG); d = ImageDraw.Draw(im)
    if title: d.text((80 * K, 46 * K), title, font=f(60 * K, True), fill=INK); d.text((80 * K, 122 * K), sub, font=f(30 * K), fill=MUTE)
    for k, i in enumerate(idx):
        x = 80 * K + (k % cols) * (cell + gap); y = top + (k // cols) * (cell + 130 * K)
        p = Image.open(f'{S}/p{i}.png').convert('RGBA').resize((cell, cell), Image.LANCZOS); im.paste(p, (x, y), p)
        for txt, yy, fo, col in [(L[i]['title'], y + cell + 10 * K, f(32 * K, True), INK), (L[i]['sub'], y + cell + 54 * K, f(24 * K), MUTE)]:
            while d.textlength(txt, font=fo) > cell + gap - 6 * K and fo.size > 14 * K: fo = ImageFont.truetype(fo.path, fo.size - 2)
            d.text((x + cell / 2 - d.textlength(txt, font=fo) / 2, yy), txt, font=fo, fill=col)
    m = 'DICTO · dictospheres.com'; d.text((W - 80 * K - d.textlength(m, font=f(24 * K)), Hh - 56 * K), m, font=f(24 * K), fill=MUTE)
    im.save(os.path.join(OUT, path), quality=92); print(path, im.size)
os.makedirs(OUT, exist_ok=True)
sheet([0, 1, 2, 3], 4, 'FIG-tp-history.jpg', 'From the tetrapak to the five', 'Eight tetrapaks make the tetrapak enlarged twice · Seamons removes one corner piece, this paper three')
sheet([4, 5, 6, 7], 4, 'FIG-tp-five.jpg', 'The convex complexes of five tetrapaks', 'five has no face-to-face tiling (Lean) · the other one tiles face to face')
sheet([8, 10, 12, 14, 16, 9, 11, 13, 15, 17], 5, 'FIG-tp-small.jpg', 'The convex complexes of at most four tetrapaks', 'each tiles space face to face (Lean) · below: one copy and the copies that share a face with it', cell=380)
sheet([18, 19], 2, 'FIG-tp-five-tiling.jpg', 'five tiles space, not face to face', 'periodic, 6 copies per period (Lean) · not face to face (Theorem 1)', cell=520)
