# The five heptahedra of the Platonic solids in their element colours (30 Nov 2026; card re-titled 4 Dec 2026 for #126 Version 3,
# DICTO 4 Dec "1-6 ok", decision 2; geometry and colours unchanged; DICTO "depict the different heptahedra in their element
# colours"; with Claude (Anthropic)). Colours: DICTO square (studies/2026-10-22-dicto-square): D violet, I blue, C green, T red,
# O yellow. All five solids at edge 3; each piece drawn at the same scale, in D I C T O order.
import sys, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_five.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
COL = {'dodecahedron': (138, 92, 196), 'icosahedron': (58, 112, 205), 'cube': (72, 142, 72), 'tetrahedron': (205, 62, 40), 'octahedron': (232, 200, 82)}
LET = {'dodecahedron': 'D', 'icosahedron': 'I', 'cube': 'C', 'tetrahedron': 'T', 'octahedron': 'O'}
S = solids(); order = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
pieces = {nm: cut(S[nm][0]) for nm in order}
lim = max(np.linalg.norm(H - H.mean(0), axis=1).max() for H in pieces.values()) * 1.05
ims = []
for nm in order:
    H = pieces[nm]; c = H.mean(0); out_dir = c / np.linalg.norm(c)
    p1 = np.cross(out_dir, [0.2, 0.3, 1.0]); p1 /= np.linalg.norm(p1); p2 = np.cross(out_dir, p1)
    Rv = view(0.75 * out_dir + 0.85 * p1 + 0.55 * p2)
    ims.append(render([(H, np.array(COL[nm]) / 255)], Rv, lim, c))
s = 0.5; w2, h2 = int(W1 * s), int(H1 * s)
W, Hh = 5 * w2 + 40, h2 + 190
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 26); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
d.text((25, 12), 'The five heptahedra of the Platonic solids, in element colours (same scale; each a tetrahedron with three corners cut at 1/3)', fill=(30, 30, 30), font=fb)
for k, nm in enumerate(order):
    x = 20 + k * w2; cv.paste(ims[k].resize((w2, h2), Image.LANCZOS), (x, 55))
    d.text((x + 15, 60 + h2), f'{LET[nm]}  {nm}', fill=tuple(int(v * 0.75) for v in COL[nm]), font=fb)
d.text((25, Hh - 35), 'D violet · I blue · C green · T red · O yellow (DICTO square)', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((120, 48)); cv.paste(lg, (W - lg.width - 20, Hh - lg.height - 10), lg)
cv.save(OUT); print("FINAL ok")
