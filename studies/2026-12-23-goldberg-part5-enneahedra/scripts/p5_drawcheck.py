"""Part V drawing recheck (26 Dec 2026): every rebuilt enneahedron beside Goldberg's drawings (1982, pp. 300-305).
Corners: the 30 of fig_p5_gallery.py (exact, same checks) and, from the entry's Challenge.lean, 9-XIII to 9-XVI (halves of the
13-I cells, z scaled back by h: 13-I h^2 = 1/20, 13-I-0 h^2 = 1/4) and Koch's regions 9-XXIII to 9-XXIX.
For each piece: exact check (9 faces, Goldberg's edges and formula), then wireframes along x, y, z and the gallery's best view,
visible edges solid, hidden edges dashed (an edge is hidden when both of its faces turn away). One sheet per drawing page.
Usage: p5_drawcheck.py OUTDIR LEANDIR CHALLENGE.lean. With Claude (Anthropic)."""
import sys, os, re, io, contextlib
OUTD, LEAN, CHAL = sys.argv[1:4]
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'fig_p5_gallery.py')).read()
pre = src[:src.index('from figs_part2_common import *')]
sys.argv = [sys.argv[0], '/dev/null', LEAN]
G = {'__name__': 'gal', '__file__': os.path.join(HERE, 'fig_p5_gallery.py')}
with contextlib.redirect_stdout(io.StringIO()): exec(compile(pre, 'fig_p5_gallery.py', 'exec'), G)
from fractions import Fraction as Fr
X, STORE, TABLE, hullH, polyF, sig = G['X'], G['STORE'], G['TABLE'], G['hullH'], G['polyF'], G['sig']
PIECES = {}
for sym in G['ORDER']:
    if sym in X: V, H, frame = X[sym]
    else: V = STORE[sym]; H = hullH(V); frame = False
    PIECES[sym] = (V, H, frame, Fr(1))
ch = open(CHAL).read()
def hull_def(name):
    m = re.search(r'^def ' + re.escape(name) + r' : Set Space := convexHull ℝ \{(.*?)\}\s*$', ch, re.S | re.M); assert m, name
    return [tuple(Fr(x.replace('(', '').replace(')', '').replace(' ', '')) for x in t.split(',')) for t in re.findall(r'!₂\[([^\]]*)\]', m.group(1))]
def cut_def(name):
    m = re.search(r'^def ' + re.escape(name) + r' : Set Space := (\w+) ∩ \{z \| inner ℝ \(!₂\[([^\]]*)\] : Space\) z ≤ \(?([^)}]*)\)?\}', ch, re.M); assert m, name
    base, n, d = m.group(1), tuple(Fr(x.replace('(', '').replace(')', '').strip()) for x in m.group(2).split(',')), Fr(m.group(3).strip())
    return base, n, d
TABLE = dict(TABLE)
TABLE.update({'9-XIII': (20, '10413-1(12)'), '9-XIV': (19, '513-2(10)'), '9-XV': (21, '10512-(14)'), '9-XVI': (21, '630-(14)'),
              '9-XXIII': (17, '234-46'), '9-XXIV': (15, '36-224'), '9-XXV': (15, '36-305'), '9-XXVI': (17, '72-127'),
              '9-XXVII': (19, '1080-2(10)'), '9-XXVIII': (19, '10152-2(10)'), '9-XXIX': (18, '10134-119')})
for sym, nm in (('9-XXIII', 'goldberg9XXIII'), ('9-XXIV', 'goldberg9XXIV'), ('9-XXV', 'goldberg9XXV'), ('9-XXVI', 'goldberg9XXVI'), ('9-XXVII', 'goldberg9XXVII')):
    P = hull_def(nm); H = hullH(P); PIECES[sym] = (polyF(H), H, False, Fr(1))
HSQ = {'goldberg13I': Fr(1, 20), 'goldberg13I0': Fr(1, 4)}
for sym, nm in (('9-XIII', 'goldberg9XIII'), ('9-XIV', 'goldberg9XIV'), ('9-XV', 'goldberg9XV'), ('9-XVI', 'goldberg9XVI'), ('9-XXVIII', 'goldberg9XXVIII'), ('9-XXIX', 'goldberg9XXIX')):
    base, n, d = cut_def(nm)
    P = hull_def(base); H = hullH(P) + [(n, d)]; PIECES[sym] = (polyF(H), H, False, HSQ.get(base, Fr(1)))
import numpy as np
allok = True
for sym, (V, H, frame, hsq) in PIECES.items():
    s = sig(V, H); E0, f0 = TABLE[sym]; ok = s == f'F9 E{E0} {f0}'; allok &= ok
    print(sym, s, 'Goldberg', E0, f0, 'ok' if ok else 'FAIL')
# drawing
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts'))
from figs_part2_common import best_view, font
from PIL import Image, ImageDraw
def coords(sym):
    V, H, frame, hsq = PIECES[sym]; r3 = 3 ** 0.5; h = float(hsq) ** 0.5
    return np.array([[float(p[0]) + float(p[1]) / 2, r3 / 2 * float(p[1]), float(p[2])] if frame else [float(p[0]), float(p[1]), float(p[2]) * h] for p in V]), V, H
def edges(V, H):
    E = []
    for i in range(len(V)):
        for j in range(i + 1, len(V)):
            fs = [k for k, (n, d) in enumerate(H) if sum(a * b for a, b in zip(n, V[i])) == d and sum(a * b for a, b in zip(n, V[j])) == d]
            if len(fs) >= 2: E.append((i, j, fs[:2]))
    return E
def wire(sym, R, size=230):
    P, V, H = coords(sym); E = edges(V, H)
    frame = PIECES[sym][2]; r3 = 3 ** 0.5
    def nrm(n):   # face normal in the drawing frame
        n = np.array([float(x) for x in n])
        if frame: n = np.linalg.solve(np.array([[1, 0.5, 0], [0, r3 / 2, 0], [0, 0, 1]]).T, n)
        else: n = n / np.array([1, 1, float(PIECES[sym][3]) ** 0.5])
        return n
    Q = (P - P.mean(0)) @ R.T; lim = np.abs(Q[:, :2]).max() * 1.1 + 1e-9
    im = Image.new('RGB', (size, size), 'white'); dr = ImageDraw.Draw(im)
    tp = lambda q: (size / 2 + q[0] / lim * size / 2 * 0.95, size / 2 - q[1] / lim * size / 2 * 0.95)
    view = R[2]
    for i, j, (f1, f2) in E:
        vis = any(nrm(H[f][0]) @ view > 1e-9 for f in (f1, f2))
        a, b = np.array(tp(Q[i])), np.array(tp(Q[j]))
        if vis: dr.line([tuple(a), tuple(b)], fill=(0, 0, 0), width=2)
        else:
            L = np.linalg.norm(b - a); n = max(int(L / 9), 1)
            for k in range(0, n, 2): dr.line([tuple(a + (b - a) * k / n), tuple(a + (b - a) * min(k + 1, n) / n)], fill=(90, 90, 90), width=1)
    return im
def axisR(d):
    d = np.array(d, float); d /= np.linalg.norm(d); up = np.array([0, 0, 1.0]) if abs(d[2]) < 0.9 else np.array([0, 1.0, 0])
    x = np.cross(up, d); x /= np.linalg.norm(x); y = np.cross(d, x); return np.array([x, y, d])
if os.environ.get('ONLY'):      # extra views of chosen pieces: ONLY=9-XXI,9-XXI-1 DIRS=0:1:0,1:4:1 OUT name in OUTD
    syms = os.environ['ONLY'].split(','); D = [tuple(float(x) for x in d.split(':')) for d in os.environ['DIRS'].split(',')]
    cv = Image.new('RGB', (130 + 230 * len(D), 250 * len(syms) + 30), 'white'); dr = ImageDraw.Draw(cv)
    for c, d in enumerate(D): dr.text((130 + c * 230 + 40, 4), 'along ' + ':'.join(f'{x:g}' for x in d), fill=(120, 0, 0), font=font(13))
    for r, sym in enumerate(syms):
        dr.text((6, 30 + r * 250 + 110), sym, fill=(0, 0, 0), font=font(20, True))
        for c, d in enumerate(D): cv.paste(wire(sym, axisR(d)), (130 + c * 230, 30 + r * 250))
    os.makedirs(OUTD, exist_ok=True); cv.save(os.path.join(OUTD, 'views-' + '-'.join(syms) + '.png'))
    print('FINAL ok' if allok else 'FINAL FAIL'); sys.exit(0)
PAGES = {300: ['9-I-1', '9-I-2', '9-I-3'], 301: ['9-II', '9-II-0', '9-III', '9-IV', '9-V', '9-VI', '9-VII', '9-VIII'],
         302: ['9-IX', '9-IX-0', '9-X', '9-X-1', '9-X-2', '9-XI-0', '9-XI-1', '9-XI-2'], 303: ['9-XII', '9-XII-0', '9-XIII', '9-XIV', '9-XV', '9-XVI', '9-XVII', '9-XVIII'],
         304: ['9-XIX', '9-XX', '9-XXI', '9-XXI-1', '9-XXII', '9-XXII-1', '9-XXIII'], 305: ['9-XXIV', '9-XXV', '9-XXVI', '9-XXVII', '9-XXVIII', '9-XXIX', '9-XXX']}
assert sorted(sum(PAGES.values(), [])) == sorted(PIECES), set(PIECES) ^ set(sum(PAGES.values(), []))
os.makedirs(OUTD, exist_ok=True)
for pg, syms in PAGES.items():
    W, Hh, S = 4 * 230 + 140, len(syms) * 250 + 20, 230
    cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
    for r, sym in enumerate(syms):
        P, V, Hs = coords(sym)
        Rs = [axisR((1, 0, 0)), axisR((0, 1, 0)), axisR((0, 0, 1)), best_view(P)]
        dr.text((6, r * 250 + 110), sym, fill=(0, 0, 0), font=font(22, True))
        for c, (R, lab) in enumerate(zip(Rs, ('along x', 'along y', 'along z', 'best'))):
            cv.paste(wire(sym, R), (130 + c * 230, r * 250 + 10)); dr.text((130 + c * 230 + 4, r * 250 + 10), lab, fill=(120, 0, 0), font=font(14))
    cv.save(os.path.join(OUTD, f'p5-ours-p{pg}.png'))
print('pieces', len(PIECES)); print('FINAL ok' if allok and len(PIECES) == 41 else 'FINAL FAIL')
