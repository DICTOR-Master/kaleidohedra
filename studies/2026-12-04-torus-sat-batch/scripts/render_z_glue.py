# Render of plan B's convex shapes from 2 and 3 copies of the TRD trapezoid pyramid (5 Dec 2026, with Claude (Anthropic)),
# from the double-precision screen z_glue.py (exact check to follow). Each shape assembled (top) and pulled apart (below);
# neighbouring copies in two neutral tones. House renderer render_cleo.py.
# Usage: render_z_glue.py GLUE.json OUT.png LOGO.png RENDER_CLEO.py
import sys, os, json, numpy as np
GJ, OUT, LOGO, RC = sys.argv[1:5]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
TONES = [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150), (170, 150, 112))]
cls = json.load(open(GJ))['classes']
panels = []
for k, cl in enumerate(cls):
    P = [np.array(V) for V in cl['pieces']]; allv = np.vstack(P); c = allv.mean(0)
    asm = [(V, TONES[i % 3]) for i, V in enumerate(P)]
    vd = view(np.array([0.62, 0.70, 0.36]))
    top = render(asm, vd, np.linalg.norm(allv - c, axis=1).max() * 1.15, c)
    apart = [(V + 0.7 * (V.mean(0) - c), col) for V, col in asm]; av = np.vstack([v for v, _ in apart]); ca = av.mean(0)
    bot = render(apart, vd, np.linalg.norm(av - ca, axis=1).max() * 1.12, ca)
    panels.append((top, bot, k, cl))
s = W1 // 2; n = len(panels)
cv = Image.new('RGB', (n * s + 40, 2 * s + 170), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
d.text((20, 10), 'TRD trapezoid pyramid: every convex solid from 2 or 3 copies joined along whole faces (screen)', fill=(30, 30, 30), font=fb)
for j, (top, bot, k, cl) in enumerate(panels):
    x = 20 + j * s
    cv.paste(top.resize((s, s), Image.LANCZOS), (x, 50)); cv.paste(bot.resize((s, s), Image.LANCZOS), (x, 50 + s))
    d.text((x + 10, 58 + 2 * s), f"({chr(97 + j)}) {cl['n']} copies: {len(cl['faces'])} faces,", fill=(30, 30, 30), font=fr)
    d.text((x + 10, 82 + 2 * s), f"{len(cl['U'])} corners", fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 12, 8), lg)
cv.save(OUT); print('FINAL ok' if os.path.getsize(OUT) > 10000 else 'FINAL FAIL (empty image)')
