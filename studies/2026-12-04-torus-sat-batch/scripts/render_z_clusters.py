# Render of plan A's three solids from copies of the TRD trapezoid pyramid (5 Dec 2026, with Claude (Anthropic)): each solid
# assembled, its pieces in two neutral tones (the pyramid and its mirror image), and pulled apart below. House renderer
# (render_cleo.py: solid faces, crisp edges, no haze). Pieces rebuilt exactly as in z_clusters.py (same box of periods, same order).
# Usage: render_z_clusters.py MODEL.json CLUSTERS.json OUT.png LOGO.png RENDER_CLEO.py
import sys, os, json, itertools, numpy as np
MJ, CJ, OUT, LOGO, RC = sys.argv[1:6]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
from PIL import Image, ImageDraw, ImageFont
r = json.load(open(MJ)); spec = kinds.trdp(); L = np.array(r['lattice'], np.int64)
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
base = [np.array(spec['templates'][p['template']], np.int64) + np.array([int(a) for a, b in p['apex_exact']]) for p in r['tiling']]
R = 2; pieces = []
for k in itertools.product(range(-R, R + 1), repeat=3):
    for V in base: pieces.append((V + np.array(k) @ L).astype(float) @ A.T)
ref = pieces[0]
def handed(V):                       # sign of the frame apex -> base corners 1, 2, 3 (Z and its mirror image differ)
    return np.sign(np.linalg.det(np.array([V[1] - V[0], V[2] - V[0], V[3] - V[0]])))
h0 = handed(ref)
TONE = {1: np.array([201, 180, 138]) / 255, -1: np.array([120, 132, 150]) / 255}
cls = json.load(open(CJ))['classes']
vd = view(np.array([0.55, 0.78, 0.30]))
panels = []
for cl in cls:
    P = [pieces[i] for i in cl['ids']]; allv = np.vstack(P); c = allv.mean(0)
    order = np.argsort([V.mean(0)[2] for V in P]); rank = {int(j): k for k, j in enumerate(order)}
    asm = [(V, TONE[1 if rank[i] % 2 == 0 else -1]) for i, V in enumerate(P)]   # neighbours along the column in two tones
    lim = np.linalg.norm(allv - c, axis=1).max() * 1.15
    top = render(asm, vd, lim, c)
    apart = [(V + 0.6 * (V.mean(0) - c), col) for V, col in asm]; av = np.vstack([v for v, _ in apart]); ca = av.mean(0)
    bot = render(apart, vd, np.linalg.norm(av - ca, axis=1).max() * 1.12, ca)
    panels.append((top, bot, cl))
s = W1 // 2
cv = Image.new('RGB', (3 * s + 40, 2 * s + 170), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 19)
d.text((20, 10), 'TRD trapezoid pyramid: copies joined along whole faces in its tiling (neighbours in two tones)', fill=(30, 30, 30), font=fb)
NAMES = {2: 'oblique triangular prism', 3: 'truncated prism, side edges 2:3:4', 4: 'prism (a), twice as long'}
for k, (top, bot, cl) in enumerate(panels):
    x = 20 + k * s
    cv.paste(top.resize((s, s), Image.LANCZOS), (x, 50)); cv.paste(bot.resize((s, s), Image.LANCZOS), (x, 50 + s))
    d.text((x + 10, 58 + 2 * s), f"({'abc'[k]}) {cl['pieces']} copies: {NAMES[cl['pieces']]}", fill=(30, 30, 30), font=fr)
    d.text((x + 10, 84 + 2 * s), 'assembled (top), pulled apart (below)', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 12, 8), lg)
cv.save(OUT); print('FINAL ok' if os.path.getsize(OUT) > 10000 else 'FINAL FAIL (empty image)')
