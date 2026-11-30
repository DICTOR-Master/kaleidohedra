# All 13 Catalan solids from DICTO Heptahedra, in colour (1 Dec 2026, DICTO "add the other 6 Catalans"; with Claude (Anthropic)).
# The 7 triangle-faced ones as in catalan7.py (face pyramids), the other 6 from catalan6.py (/tmp/catalan6_tets.pkl; faces split
# through the insphere contact point). Pieces coloured by the face they come from, palette of render_arch.py: triangle gold,
# four-sided slate, pentagon brown. Usage: render_catalan13.py OUT LOGO
import sys, pickle, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_catalan13.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
sys.argv = ['x', '0']; S = open('shells_any.py').read(); exec(S[:S.index('D = int(sys.argv[1])')])
from PIL import Image, ImageDraw, ImageFont
PAL = {3: np.array([214, 160, 60]) / 255, 4: np.array([120, 132, 150]) / 255, 5: np.array([170, 120, 90]) / 255}
cutp = lambda T: np.array([T[0]] + [2 / 3 * np.array(T[x]) + 1 / 3 * np.array(T[y]) for x in (1, 2, 3) for y in range(4) if y != x])
C7 = ['triakis tetrahedron', 'tetrakis hexahedron', 'triakis octahedron', 'disdyakis dodecahedron', 'pentakis dodecahedron', 'triakis icosahedron', 'disdyakis triacontahedron']
items = [(nm, [(cutp(T), PAL[3]) for T in cat_tets(nm)]) for nm in C7]
C6 = pickle.load(open('/tmp/catalan6_tets.pkl', 'rb'))
sides = {'rhombic dodecahedron': 4, 'rhombic triacontahedron': 4, 'deltoidal icositetrahedron': 4, 'deltoidal hexecontahedron': 4, 'pentagonal icositetrahedron': 5, 'pentagonal hexecontahedron': 5}
items += [(nm, [(cutp(T), PAL[sides[nm]]) for T in tets]) for nm, tets in C6.items()]
ims = []
for nm, pcs in items:
    O = np.zeros(3); lim = np.linalg.norm(np.vstack([p for p, _ in pcs]), axis=1).max() * 1.04
    ims.append((nm, len(pcs), render(pcs, view(np.array([0.4, -1.0, 0.55])), lim, O)))
cols = 4; s_ = 0.36; w2, h2 = int(ims[0][2].width * s_), int(ims[0][2].height * s_); rows = (len(ims) + cols - 1) // cols
W, Hh = cols * w2 + 40, rows * (h2 + 70) + 110
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
d.text((25, 12), 'The 13 Catalan solids from heptahedra (bodies)', fill=(30, 30, 30), font=fb)
for k, (nm, n, im) in enumerate(ims):
    x = 20 + (k % cols) * w2; y = 55 + (k // cols) * (h2 + 70)
    cv.paste(im.resize((w2, h2), Image.LANCZOS), (x, y)); d.text((x + 8, y + h2 + 4), nm, fill=(30, 30, 30), font=fb); d.text((x + 8, y + h2 + 34), f'{n} heptahedra', fill=(90, 90, 90), font=fr)
d.text((25, Hh - 36), 'pieces coloured by the face they come from: triangle gold, four-sided slate, pentagon brown', fill=(90, 90, 90), font=fr)
cv.save(OUT); print("FINAL ok" if len(ims) == 13 else "FINAL FAIL")
