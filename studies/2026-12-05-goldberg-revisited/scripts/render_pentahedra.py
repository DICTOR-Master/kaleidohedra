# Render of Goldberg's 19 space-filling pentahedra (Table II, 1972 and 1974), each at the representative member of its certificate
# (study 2026-12-05-goldberg-revisited, data/pentahedra.json), coordinates mapped to true space by the metric G (M^T M = G).
# House renderer (render_cleo.py: solid faces, crisp edges). Neutral tone; the TRD trapezoid pyramid (5-II-0 at rhombus angle 120 deg)
# is the 5-II-0 family's member, and the cube's centre pyramid belongs to 5-III. With Claude (Anthropic).
# Usage: render_pentahedra.py PENTAHEDRA.json OUT.png LOGO.png RENDER_CLEO.py
import sys, os, json, numpy as np, sympy as sp
PJ, OUT, LOGO, RC = sys.argv[1:5]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
d = json.load(open(PJ)); PREFIX = os.environ.get('PREFIX', '5-'); keys = [k for k in d if k.startswith(PREFIX) and isinstance(d[k], dict) and 'certificate_data' in d[k]]
panels = []
TONE = np.array([201, 180, 138]) / 255
for k in keys:
    e = d[k]; G = np.array([[float(sp.sympify(x)) for x in row] for row in e['metric_G']])
    M = np.linalg.cholesky(G).T
    P = np.array([[float(sp.sympify(x)) for x in v] for v in e['certificate_data']['pieces'][0]]) @ M.T
    c = P.mean(0)
    # per piece: the view showing the most face area (5 Dec: one fixed view left some pieces edge-on), scaled to fill the panel
    best = None
    for dvec in [np.array(v, float) for v in ((0.72, 0.48, 0.5), (0.5, -0.7, 0.5), (-0.6, 0.6, 0.5), (0.3, 0.8, -0.5), (0.9, 0.1, 0.4), (-0.2, -0.6, 0.77), (0.6, 0.6, -0.5), (-0.8, -0.3, 0.5))]:
        dvec /= np.linalg.norm(dvec); score = 0.0
        for n, idx in faces(P):
            if n @ dvec > 0.12:
                Q = P[idx]; ar = 0.5 * np.linalg.norm(sum(np.cross(Q[i], Q[(i + 1) % len(Q)]) for i in range(len(Q))))
                score += ar * (n @ dvec) * (1 + 0.3 * (len(Q) > 3))
        cnt = sum(1 for n, _ in faces(P) if n @ dvec > 0.12)
        key = (cnt, score)
        if best is None or key > best[0]: best = (key, dvec)
    Rv = view(best[1]); proj = (P - c) @ Rv.T; lim = np.abs(proj[:, :2]).max() * 1.18
    im = render([(P, TONE)], Rv, lim, c)
    panels.append((im, k, e.get('goldberg_name') or e.get('caption') or e.get('goldberg_caption') or e.get('name') or ''))
cols = int(os.environ.get("COLS", 5)); rows = (len(panels) + cols - 1) // cols; s = W1 // 3
cv = Image.new('RGB', (cols * s + 40, rows * (s + 62) + 70), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 14)
dr.text((20, 10), os.environ.get('TITLE', "Goldberg's 19 space-filling pentahedra (1972, 1974), rebuilt exactly from his constructions"), fill=(30, 30, 30), font=fb)
for i, (im, k, name) in enumerate(panels):
    r, c = divmod(i, cols); x = 20 + c * s; y = 45 + r * (s + 62)
    cv.paste(im.resize((s, s), Image.LANCZOS), (x, y)); dr.text((x + 6, y + s + 2), k, fill=(30, 30, 30), font=fb)
    words = name.split(); lines = ['']
    for w in words:
        if len(lines[-1]) + len(w) > 36: lines.append('')
        lines[-1] += (' ' if lines[-1] else '') + w
    for li, t in enumerate(lines[:2]): dr.text((x + 6, y + s + 24 + 15 * li), t, fill=(80, 80, 80), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
cv.save(OUT); print(len(panels), 'pentahedra'); print('FINAL ok' if len(panels) == int(os.environ.get('EXPECT', 19)) and os.path.getsize(OUT) > 10000 else 'FINAL FAIL')
