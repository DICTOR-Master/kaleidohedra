# Compose the yangma paper figures on the dark ground of the house figures (tp_compose.py of the tetrapak study),
# from the shots of ym.html.  usage: ycompose.py SHOTS LABELS OUTDIR
import os, sys, json
from PIL import Image, ImageDraw, ImageFont
S, LBL, OUT = sys.argv[1:4]; J = json.load(open(LBL)); L = J['labels']; FG = J['figs']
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
    im = im.resize((im.size[0] // 2, im.size[1] // 2), Image.LANCZOS)
    im.save(os.path.join(OUT, path), quality=90); print(path, im.size)
os.makedirs(OUT, exist_ok=True)
r = lambda a: list(range(a[0], a[1]))
sheet(r(FG[0]), 3, 'FIG-ym-liuhui.jpg', "Liu Hui's pieces", 'cube = 3 yangmas · yangma = 2 bienao · and the tetrapak is 4 bienao')
sheet(r(FG[1]), 5, 'FIG-ym-solids.jpg', 'The 19 convex solids of up to seven yangmas', 'DICTO\'s names (yangmas - index) · each yangma in its own colour', cell=340)
sheet(r(FG[2]), 3, 'FIG-ym-corner.jpg', 'Two solids that cannot fill space', 'red: a corner that copies cannot surround (exact case analysis)')
sheet(r(FG[3]), 4, 'FIG-ym-pair.jpg', 'Two solids that fill space together', '2 x 4-1 + 1 x 4-4 per period · 4-4 cannot fill space alone')
sheet(r(FG[4]), 3, 'FIG-ym-overlap.jpg', 'One stretch family, two pieces', "Goldberg's 8-V: two yangmas at 60° · eight yangmas or four tetrapaks at 90°")
sheet(r(FG[5]), 4, 'FIG-ym-new.jpg', 'New convex unions of seven and eight yangmas', 'beyond the kit: 7-2 and 7-3 are not complexes; 8-4 cannot fill space', cell=380)
