# Render a verified torus-SAT tiling (4 Dec 2026, with Claude (Anthropic)) with the house renderer of
# studies/2026-11-30-heptahedron-spacefiller/scripts/render_cleo.py (solid faces, crisp edges, no haze), exact coordinates from the
# result JSON (integer vertices; TRDP affine coordinates mapped to true space by (u, v, z) -> u e1 + v e2 + z sqrt(2/3) e3).
# Panels: (a) the piece(s) used; (b) the copies nearest one point, (c) the same copies pulled apart from their centre.
# Neutral tones (the pieces are not Platonic solids): one tone per template orientation class of the label.
# Usage: render_tiling.py RESULT.json OUT.png LOGO.png RENDER_CLEO.py NCOPIES TITLE
import sys, os, json, itertools, numpy as np
RJ, OUT, LOGO, RC, NC, TITLE = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5]), sys.argv[6]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
from PIL import Image, ImageDraw, ImageFont
r = json.load(open(RJ))
if r['kind'] in ('R12', 'TRDP'): spec = {'R12': kinds.r12, 'TRDP': kinds.trdp}[r['kind']]()
else:   # 5 Dec: solids made of TRD trapezoid pyramids (run_shapes.py); templates as written by the search, TRDP coordinates
    T = json.load(open(os.path.join(os.path.dirname(os.path.abspath(RJ)), 'templates.json')))[r['kind']]
    spec = {'templates': T, 'labels': ['S'] * len(T)}; r['kind'] = 'TRDP'
if r['kind'] == 'TRDP':
    A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
else:
    A = np.eye(3) / 2                                           # R12 coordinates: cube edge 2 -> #93's unit cube
L = np.array(r['lattice'])
base = [(np.array(spec['templates'][p['template']]) + np.array([int(a) for a, b in p['apex_exact']]), p['label'], p['template']) for p in r['tiling']]
TONES = {'R': [np.array(t) / 255 for t in ((120, 132, 150), (176, 186, 200), (88, 98, 116), (150, 160, 176))],
         'Z': [np.array(t) / 255 for t in ((201, 180, 138), (170, 150, 112), (222, 206, 170), (186, 166, 128))],
         'S': [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150), (170, 150, 112), (176, 186, 200))]}
tmpl = sorted(set(t for _, _, t in base)); tone = {t: TONES[spec['labels'][t]][i % 4] for i, t in enumerate(tmpl)}
c0 = np.mean([V.mean(0) for V, _, _ in base], 0); cps = []
for k in itertools.product(range(-3, 4), repeat=3):
    for V, l, t in base:
        W = (V + np.array(k) @ L).astype(float) @ A.T; cps.append((np.linalg.norm(W.mean(0) - c0 @ A.T), W, tone[t]))
cps.sort(key=lambda x: x[0]); cl = [(W, c) for _, W, c in cps[:NC]]
allv = np.vstack([w for w, _ in cl]); cc = allv.mean(0); lim = np.linalg.norm(allv - cc, axis=1).max() * 1.02
vd = view(np.array([0.62, 0.38, 0.69]))
pieces = []; seen = set()
for V, l, t in base:
    if l in seen: continue
    seen.add(l); W = V.astype(float) @ A.T; pieces.append((W - W.mean(0), tone[t]))
off = [np.array([i * 1.6 * max(np.linalg.norm(p, axis=1).max() for p, _ in pieces), 0, 0]) for i in range(len(pieces))]
pv = [(p + o, c) for (p, c), o in zip(pieces, off)]; pc_all = np.vstack([p for p, _ in pv]); pcc = pc_all.mean(0)
W0 = base[0][0].astype(float) @ A.T; da = W0[1:].mean(0) - W0[0]; da = da / np.linalg.norm(da); pp = np.cross(da, [0.3, 0.2, 0.93]); pp /= np.linalg.norm(pp); da = 0.55 * da + pp + 0.35 * np.cross(pp, da)
pa = render(pv, view(da), np.linalg.norm(pc_all - pcc, axis=1).max() * 1.15, pcc)
pb = render(cl, vd, lim, cc)
pull = [(W + 0.55 * (W.mean(0) - cc), c) for W, c in cl]; allp = np.vstack([w for w, _ in pull]); ccp = allp.mean(0)
pcp = render(pull, vd, np.linalg.norm(allp - ccp, axis=1).max() * 1.02, ccp)
w = pa.width // 2
cv = Image.new('RGB', (3 * w + 40, w + 120), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 20)
d.text((20, 10), TITLE, fill=(30, 30, 30), font=fb)
for k, (im, t) in enumerate(zip((pa, pb, pcp), ('(a) the piece' + ('s' if len(pieces) > 1 else ''), f'(b) {NC} copies of the tiling', '(c) the same, pulled apart'))):
    cv.paste(im.resize((w, w), Image.LANCZOS), (20 + k * w, 50)); d.text((30 + k * w, 58 + w), t, fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 12, 8), lg)
cv.save(OUT); import os as _o; print('FINAL ok' if _o.path.getsize(OUT) > 10000 else 'FINAL FAIL (empty image)')
