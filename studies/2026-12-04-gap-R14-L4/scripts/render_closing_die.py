# Render of the first certified closing die of the loose step O in rTI (DICTO 5 Dec 2026: render so he can name it). With Claude (Anthropic).
# The die: the 12 face directions of the dodecahedron orbit (depth 1) and a 60-face orbit whose direction sits on the mirror arc from a
# five-fold axis D = (0, phi, 1) to a three-fold axis I = (1, phi^2, 0) at s = 0.65770 (inside the certified bracket [411/625, 3289/5000]),
# depth 1.0018140 (certified depth box). 72 faces, 110 corners (as certified). Double precision for the picture.
# Usage (from the study folder): scripts/render_closing_die.py OUT.png LOGO.png RENDER_CLEO.py
import sys, os, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
import importlib.util
spec = importlib.util.spec_from_file_location('screen', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'screen.py')); scr = importlib.util.module_from_spec(spec)
sys.argv = ['screen.py', 'NONE']
try: spec.loader.exec_module(scr)
except SystemExit: pass
s = (411 / 625 + 3289 / 5000) / 2; dep = 1.001814023056679
U12 = np.array(scr.orbit(scr.IH, scr.AX['D12'])); v = scr.un((1 - s) * scr.Dax + s * scr.Iax); U60 = np.array(scr.orbit(scr.IH, v))
U = np.vstack([U12, U60]); D = np.r_[np.ones(len(U12)), dep * np.ones(len(U60))]
V, F = scr.die(U, D)
nf = sum(1 for f in F if len(f) >= 3); nv = len(np.unique(np.round(V, 9), axis=0))
print('faces', nf, 'corners', nv)
TONE12, TONE60 = np.array([150, 160, 176]) / 255, np.array([201, 180, 138]) / 255
pieces = []
for i, f in enumerate(F):
    if len(f) < 3: continue
    P = V[f]; m = P.mean(0); pieces.append((np.vstack([P, m - 0.02 * U[i]]), TONE12 if i < len(U12) else TONE60))
lim = np.linalg.norm(V, axis=1).max() * 1.12
a = render(pieces, view(np.array([0.0, 0.85, 0.53])), lim, np.zeros(3))          # looking down a five-fold axis (0, phi, 1)
b = render(pieces, view(np.array([0.62, 0.70, 0.36])), lim, np.zeros(3))
S = W1 // 2
cv = Image.new('RGB', (2 * S + 40, S + 110), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
dr.text((20, 8), f'The closing die of O in rTI: a fair die of {nf} faces, {nv} corners (12 + 60 faces), certified', fill=(30, 30, 30), font=fb)
cv.paste(a.resize((S, S), Image.LANCZOS), (20, 40)); cv.paste(b.resize((S, S), Image.LANCZOS), (20 + S, 40))
dr.text((26, 46 + S), '(a) down a five-fold axis: the 12 faces of the dodecahedron directions (slate) ringed by the 60 (tan)', fill=(30, 30, 30), font=fr)
dr.text((26 + S, 66 + S), '(b) a general view', fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(OUT); print('FINAL ok' if nf == 72 and nv == 110 else f'FINAL FAIL (faces {nf}, corners {nv}; certified 72 and 110)')
