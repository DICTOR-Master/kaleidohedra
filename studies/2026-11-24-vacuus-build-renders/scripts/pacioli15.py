# The complete Vacuus of the icosahedron from Pacioli rectangles (DICTO 7 Dec 2026): its 15 mirror planes each hold one golden
# rectangle (two opposite edges as short sides, 2 x 2 phi), in 5 mutually perpendicular triples (Pacioli drew one triple).
# With Claude (Anthropic). Usage: pacioli15.py OUT.png LOGO.png RENDER_CLEO.py
import sys, itertools, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]; sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
phi = (1 + 5 ** .5) / 2
I = np.array([p for a in (1, -1) for b in (1, -1) for p in ((0, a, b * phi), (a, b * phi, 0), (b * phi, 0, a))], float)
E = [(i, j) for i, j in itertools.combinations(range(12), 2) if abs(np.linalg.norm(I[i] - I[j]) - 2) < 1e-9]
rects = []
for i, j in E:                                   # an edge and its opposite edge span a golden rectangle through the centre
    k, l = [min(range(12), key=lambda m: np.linalg.norm(I[m] + I[x])) for x in (i, j)]
    key = frozenset((i, j, k, l))
    if key not in [r[0] for r in rects]: rects.append((key, np.array([I[i], I[j], I[k], I[l]])))
assert len(rects) == 15, len(rects)
nrm = [np.cross(R[1] - R[0], R[2] - R[0]) for _, R in rects]; nrm = [n / np.linalg.norm(n) for n in nrm]
trip = []; used = set()
for a in range(15):
    if a in used: continue
    t = [a] + [b for b in range(15) if b != a and abs(nrm[a] @ nrm[b]) < 1e-9]
    assert len(t) == 3, t
    trip.append(t); used |= set(t)
assert len(trip) == 5
PAL = [np.array(c) / 255 for c in ((201, 160, 110), (120, 150, 175), (170, 140, 175), (150, 170, 130), (200, 175, 120))]
pieces = []
for ti, t in enumerate(trip):
    for a in t:
        R = rects[a][1]; n = nrm[a] * 0.012
        P = np.vstack([R + n, R - n]); pieces.append((P, PAL[ti]))
d = view(np.array([0.30, 0.45, 0.84])); lim = 2.15
a = render(pieces, d, lim, np.zeros(3), glass=I)
b = render([(rects[x][1][:, :] * 1.0 + 0 * 0, PAL[0]) for x in []] + [(np.vstack([rects[a][1] + nrm[a] * 0.012, rects[a][1] - nrm[a] * 0.012]), PAL[0]) for a in trip[0]], d, lim, np.zeros(3), glass=I)
S = W1 // 2
cv = Image.new('RGB', (2 * S + 40, S + 100), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 14)
dr.text((20, 8), "The icosahedron's complete Vacuus from Pacioli's golden rectangles: 15 in 5 perpendicular triples", fill=(30, 30, 30), font=fb)
cv.paste(b.resize((S, S), Image.LANCZOS), (20, 40)); cv.paste(a.resize((S, S), Image.LANCZOS), (20 + S, 40))
dr.text((26, 46 + S), "(a) Pacioli's three: one perpendicular triple", fill=(30, 30, 30), font=fr)
dr.text((26 + S, 46 + S), "(b) all fifteen, coloured by triple: every edge a fin", fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(OUT); print('rectangles', len(rects), 'triples', len(trip)); print('FINAL ok')
