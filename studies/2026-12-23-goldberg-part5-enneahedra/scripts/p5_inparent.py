"""Part V drawing recheck (27 Dec 2026): pieces Goldberg draws inside their parent (1982, p. 301: 9-III, 9-IV, 9-V, 9-VI,
9-VII, 9-VIII), drawn the same way: the parent's edges dashed grey, the piece's edges solid black (hidden piece edges thin
dashed black), in 8 directions, for comparison with his drawings. Pieces and parents from enneahedra_cat.py (exact);
check before drawing: the piece's 9 faces, Goldberg's edges and formula. Usage: p5_inparent.py OUT.png. With Claude (Anthropic)."""
import sys, os, io, contextlib
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts'))
STORE = {}
src = open(os.path.join(HERE, 'enneahedra_cat.py')).read()
src = src.replace("    s = sig(V, H); E, form = TABLE[sym]", "    STORE[sym] = (list(V), list(H)); s = sig(V, H); E, form = TABLE[sym]")
G = {'__name__': 'cat', '__file__': os.path.join(HERE, 'enneahedra_cat.py'), 'STORE': STORE}
with contextlib.redirect_stdout(io.StringIO()): exec(compile(src, 'enneahedra_cat.py', 'exec'), G)
polyF, hullH, sig, TABLE = G['polyF'], G['hullH'], G['sig'], G['TABLE']
from fractions import Fraction as Fr
PAR = {'9-III': 'Hh', '9-IV': 'Ht', '9-V': 'Ht', '9-VI': 'H16', '9-VII': 'Htod'}
_E = G['M']([[1, -1, 0], [2, 2, 0], [0, 0, 1]])
for _sym, _L in (('9-XII', 1), ('9-XII-0', 0)):     # the rhombic cell 12-III (12-III-0), as in enneahedra_cat.py
    G['Hr_' + _sym] = hullH([G['app'](_E, G['T0'], v) for v in polyF(G['cell12H'](1, 1, Fr(1, 2), Fr(1, 2), _L))]); PAR[_sym] = 'Hr_' + _sym
ONLY = os.environ.get('ONLY'); PAR = {k: v for k, v in PAR.items() if not ONLY or k in ONLY.split(',')}
DIRS = [tuple(int(x) for x in d.split(':')) for d in os.environ['DIRS'].split(',')] if os.environ.get('DIRS') else None
import numpy as np
from PIL import Image, ImageDraw
from figs_part2_common import font
def edges(V, H):
    E = []
    for i in range(len(V)):
        for j in range(i + 1, len(V)):
            fs = [k for k, (n, d) in enumerate(H) if sum(a * b for a, b in zip(n, V[i])) == d and sum(a * b for a, b in zip(n, V[j])) == d]
            if len(fs) >= 2: E.append((i, j, fs[:2]))
    return E
def axisR(d):
    d = np.array(d, float); d /= np.linalg.norm(d); up = np.array([0, 0, 1.0]) if abs(d[2]) < 0.9 else np.array([0, 1.0, 0])
    x = np.cross(up, d); x /= np.linalg.norm(x); y = np.cross(d, x); return np.array([x, y, d])
DIRS = DIRS or [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 1), (3, 1, 1), (1, 3, 1), (2, 1, 3), (-1, 2, 2)]
def dash(dr, a, b, col, w, step=8):
    L = np.linalg.norm(b - a); n = max(int(L / step), 1)
    for k in range(0, n, 2): dr.line([tuple(a + (b - a) * k / n), tuple(a + (b - a) * min(k + 1, n) / n)], fill=col, width=w)
def draw(Vp, Hp, Vq, Hq, R, size=220):
    P = np.array([[float(x) for x in v] for v in Vp]); Q = np.array([[float(x) for x in v] for v in Vq])
    c = P.mean(0); Pp = (P - c) @ R.T; Qp = (Q - c) @ R.T; lim = np.abs(Pp[:, :2]).max() * 1.08
    tp = lambda q: np.array((size / 2 + q[0] / lim * size / 2, size / 2 - q[1] / lim * size / 2))
    im = Image.new('RGB', (size, size), 'white'); dr = ImageDraw.Draw(im)
    for i, j, f in edges(Vp, Hp): dash(dr, tp(Pp[i]), tp(Pp[j]), (150, 150, 150), 1)
    for i, j, (f1, f2) in edges(Vq, Hq):
        vis = any(np.array([float(x) for x in Hq[f][0]]) @ R[2] > 1e-9 for f in (f1, f2))
        if vis: dr.line([tuple(tp(Qp[i])), tuple(tp(Qp[j]))], fill=(0, 0, 0), width=2)
        else: dash(dr, tp(Qp[i]), tp(Qp[j]), (0, 0, 0), 1, 6)
    return im
allok = True; rows = []
for sym, pn in PAR.items():
    Vq, Hq = STORE[sym]; s = sig(Vq, Hq); E0, f0 = TABLE[sym]; ok = s == f'F9 E{E0} {f0}'; allok &= ok
    Hp = G[pn]; Vp = polyF(Hp); Hp = hullH(Vp)
    inside = all(all(sum(a * b for a, b in zip(n, v)) <= d for n, d in Hp) for v in Vq); allok &= inside
    print(sym, s, 'Goldberg', E0, f0, 'ok' if ok else 'FAIL', 'inside parent' if inside else 'NOT INSIDE')
    rows.append((sym, [draw(Vp, Hp, Vq, Hq, axisR(d)) for d in DIRS]))
W = 100 + 220 * len(DIRS); cv = Image.new('RGB', (W, 230 * len(rows) + 30), 'white'); dr = ImageDraw.Draw(cv)
for c, d in enumerate(DIRS): dr.text((100 + c * 220 + 60, 4), 'along ' + str(d), fill=(120, 0, 0), font=font(13))
for r, (sym, ims) in enumerate(rows):
    dr.text((6, 30 + r * 230 + 100), sym, fill=(0, 0, 0), font=font(20, True))
    for c, im in enumerate(ims): cv.paste(im, (100 + c * 220, 30 + r * 230))
cv.save(OUT); print('FINAL ok' if allok else 'FINAL FAIL')
