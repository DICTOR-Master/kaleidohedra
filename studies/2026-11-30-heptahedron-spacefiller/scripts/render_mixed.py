# Render of the mixed solid (1 Dec 2026, DICTO "yes test the tiling and render it"; with Claude (Anthropic)): the triakis
# tetrahedron's heptahedron (gold, the Catalan palette) glued on a pentagon to the tetrahedron's heptahedron (mirror image; red, the
# tetrahedron's colour), a convex solid with 4 triangles and 4 hexagons. Panels: two views assembled, and pulled apart.
import sys, pickle, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_mixed.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
D = pickle.load(open('/tmp/mixed_M.pkl', 'rb')); A, B = D['A'], D['B']
GOLD = np.array([214, 160, 60]) / 255; RED = np.array([205, 62, 40]) / 255
c = np.vstack([A, B]).mean(0)
sep = (B.mean(0) - A.mean(0)); sep /= np.linalg.norm(sep)
side = np.cross(sep, [0.3, 0.2, 0.93]); side /= np.linalg.norm(side)
lim = np.linalg.norm(np.vstack([A, B]) - c, axis=1).max() * 0.95
pan = [render([(A, GOLD), (B, RED)], view(side + 0.35 * sep), lim, c),
       render([(A, GOLD), (B, RED)], view(-side + 0.5 * np.cross(side, sep)), lim, c),
       render([(A - 0.45 * lim * sep, GOLD), (B + 0.45 * lim * sep, RED)], view(side + 0.2 * np.cross(side, sep)), lim * 1.45, c)]
w = pan[0].width // 2
cv = Image.new('RGB', (3 * w + 40, w + 150), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
d.text((20, 12), 'A mixed solid: two heptahedra from different solids glued on a pentagon (4 triangles + 4 hexagons, convex)', fill=(30, 30, 30), font=fb)
for k, (im, t) in enumerate(zip(pan, ['assembled', 'assembled, from below', 'pulled apart'])):
    cv.paste(im.resize((w, w), Image.LANCZOS), (20 + k * w, 50)); d.text((30 + k * w, 55 + w), t, fill=(30, 30, 30), font=fb)
d.text((20, w + 100), 'gold: the triakis tetrahedron\'s heptahedron; red: the tetrahedron\'s heptahedron (mirror image), scaled to match', fill=(90, 90, 90), font=fr)
cv.save(OUT); print("FINAL ok")
