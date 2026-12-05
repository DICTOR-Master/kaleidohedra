# Stepping the RD and the icosahedron/dodecahedron gradually off the fcc track to golden-angle versions (DICTO 5 Dec 2026: "so are we
# gradually stepping them off the fcc track while maintaining relative symmetries"; "1 ok 2 ok 3 ok"). With Claude (Anthropic).
# Double precision (event values located by scanning t in steps of 1/2000 and bisecting to 1e-12; to be made exact before any claim).
# Family Z (zonohedra): direction k (k = 0..3) has azimuth 45 deg + k * theta(t) and height z_k(t), with theta from 90 deg (the RD:
#   its 4 body diagonals, all at height 1/sqrt3 up to sign) to the golden angle 137.5077... deg, and z_k from 1/sqrt3 to the Fibonacci
#   heights 1 - (2k+1)/8; the solid is the zonohedron of the 4 directions. Its face pattern changes exactly when three directions
#   become coplanar (a rhombus pair merges into a hexagon): det(v_i, v_j, v_k) = 0.
# Family P (points): the 12 corners of the icosahedron (sorted by height, then azimuth) slide along great circles to the 12 Fibonacci
#   sphere points (sorted by height); the solid is their convex hull, and the dodecahedron's path is its polar. The face pattern changes
#   when the hull's triangulation flips (four corners on one circle).
# Output: renders at t = 0, 1/4, 1/2, 3/4, 1 for both families, the event lists and face counts (JSON).
# Usage: golden_slider.py OUT_PREFIX LOGO.png RENDER_CLEO.py
import sys, os, json, itertools, numpy as np
PRE, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], PRE + '.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI)
NEU = [np.array(t) / 255 for t in ((201, 180, 138), (120, 132, 150), (170, 150, 112), (176, 186, 200), (150, 160, 176), (222, 206, 170))]
def zdirs(t):
    th = np.pi / 2 + t * (GA - np.pi / 2); out = []
    for k in range(4):
        z = (1 - t) / 3 ** 0.5 + t * (1 - (2 * k + 1) / 8); a = np.pi / 4 + k * th; r = (1 - z * z) ** 0.5
        out.append(np.array([r * np.cos(a), r * np.sin(a), z]))
    return out
def zono(dirs):
    pts = np.array([sum(s * d for s, d in zip(sg, dirs)) for sg in itertools.product((-0.5, 0.5), repeat=len(dirs))])
    return pts[ConvexHull(pts).vertices]
def facepattern(V):
    return tuple(sorted(len(i) for _, i in faces(V)))
# RD check at t = 0: the four directions are the body diagonals up to sign
D0 = zdirs(0); bd = [np.array(v) / 3 ** 0.5 for v in ((1, 1, 1), (-1, 1, 1), (-1, -1, 1), (1, -1, 1))]
rd_ok = all(min(np.linalg.norm(d - b), np.linalg.norm(d + b)) < 1e-12 for d, b in zip(D0, bd))
def triple_events():
    ev = []
    for i, j, k in itertools.combinations(range(4), 3):
        f = lambda t: np.linalg.det(np.array([zdirs(t)[i], zdirs(t)[j], zdirs(t)[k]]))
        ts = np.linspace(0, 1, 2001); fs = [f(t) for t in ts]
        for a, b, fa, fb in zip(ts, ts[1:], fs, fs[1:]):
            if fa == 0: ev.append((float(a), (i, j, k))); continue
            if fa * fb < 0:
                lo, hi = a, b
                for _ in range(60):
                    m = (lo + hi) / 2
                    if f(lo) * f(m) <= 0: hi = m
                    else: lo = m
                ev.append((round((lo + hi) / 2, 12), (i, j, k)))
    return sorted(ev)
ICO = np.array([p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1, s2 * PHI), (s1, s2 * PHI, 0), (s2 * PHI, 0, s1))], float)
# orient a five-fold axis along z, then sort by height and azimuth
ax = ICO[0] / np.linalg.norm(ICO[0]); zc = np.array([0, 0, 1.0]); v = np.cross(ax, zc); c = ax @ zc
K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); Rz = np.eye(3) + K + K @ K / (1 + c)
I0 = (ICO / np.linalg.norm(ICO, axis=1)[:, None]) @ Rz.T
I0 = I0[np.lexsort((np.arctan2(I0[:, 1], I0[:, 0]), -np.round(I0[:, 2], 9)))]
F0 = np.array([[((1 - z * z) ** 0.5) * np.cos(k * GA), ((1 - z * z) ** 0.5) * np.sin(k * GA), z] for k, z in ((k, 1 - (2 * k + 1) / 12) for k in range(12))])
def slerp(a, b, t):
    w = np.arccos(np.clip(a @ b, -1, 1))
    return a if w < 1e-12 else (np.sin((1 - t) * w) * a + np.sin(t * w) * b) / np.sin(w)
def ppoints(t): return np.array([slerp(a, b, t) for a, b in zip(I0, F0)])
def tri_key(P):
    h = ConvexHull(P); return tuple(sorted(tuple(sorted(s)) for s in h.simplices))
def point_events():
    ts = np.linspace(0, 1, 2001); keys = [tri_key(ppoints(t)) for t in ts]; ev = []
    for a, b, ka, kb in zip(ts, ts[1:], keys, keys[1:]):
        if ka != kb:
            lo, hi = a, b
            for _ in range(50):
                m = (lo + hi) / 2
                if tri_key(ppoints(m)) == ka: lo = m
                else: hi = m
            ev.append(round((lo + hi) / 2, 10))
    return ev
def polar(P):
    h = ConvexHull(P); return np.array([-eq[:3] / eq[3] for eq in h.equations])
def render_coloured(V, colour_of_face, R, lim, c):
    pieces = []
    for n, idx in faces(V):
        F = V[idx]; m = F.mean(0); pieces.append((np.vstack([F, m - 0.02 * n * lim]), colour_of_face(n, len(idx))))
    return render(pieces, R, lim, c)
vd = view(np.array([0.86, 0.33, 0.39])); TS = [0, 0.25, 0.5, 0.75, 1]
zev = triple_events(); pev = point_events()
res = {'rd_at_t0': rd_ok, 'zonohedron_events': [{'t': t, 'coplanar_directions': list(tr)} for t, tr in zev], 'hull_flip_events': pev,
       'zonohedron_faces': {}, 'hull_faces': {}, 'dual_faces': {}}
rows = []
for fam in ('Z', 'P', 'D'):
    row = []
    for t in TS:
        if fam == 'Z':
            dirs = zdirs(t); V = zono(dirs); D = [d / np.linalg.norm(d) for d in dirs]
            def col(n, k, D=D):
                best = min(((abs(abs(n @ (np.cross(a, b) / np.linalg.norm(np.cross(a, b)))) - 1), i) for (i, a), (j, b) in itertools.combinations(enumerate(D), 2)))
                return NEU[best[1] % len(NEU)]
            res['zonohedron_faces'][str(t)] = facepattern(V)
        elif fam == 'P':
            V = ppoints(t); col = lambda n, k: np.array([58, 112, 205]) / 255 if t == 0 else NEU[0]; res['hull_faces'][str(t)] = facepattern(V)
        else:
            V = polar(ppoints(t)); col = lambda n, k: np.array([140, 90, 200]) / 255 if t == 0 else NEU[{5: 1, 6: 0, 4: 3}.get(k, 5)]; res['dual_faces'][str(t)] = facepattern(V)
        lim = np.linalg.norm(V, axis=1).max() * 1.1
        row.append(render_coloured(V, col, vd, lim, V.mean(0)))
    rows.append(row)
s = W1 // 3
cv = Image.new('RGB', (5 * s + 40, 3 * (s + 50) + 70), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
d.text((20, 10), 'Stepping off the fcc track to the golden angle: t = 0 (fcc solid) to t = 1 (golden-angle solid)', fill=(30, 30, 30), font=fb)
NAMES = ['RD to golden-angle zonohedron', 'icosahedron to 12 golden-angle points', 'dodecahedron to its golden-angle polar']
for r, row in enumerate(rows):
    y = 45 + r * (s + 50)
    for i, im in enumerate(row):
        x = 20 + i * s; cv.paste(im.resize((s, s), Image.LANCZOS), (x, y)); d.text((x + 6, y + s + 2), f't = {TS[i]}', fill=(30, 30, 30), font=fr)
    d.text((20, y + s + 22), NAMES[r], fill=(80, 80, 80), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
cv.save(PRE + '.png'); json.dump(res, open(PRE + '.json', 'w'), indent=1)
print(json.dumps({k: v for k, v in res.items()}, indent=0)[:3000])
ok = rd_ok and os.path.getsize(PRE + '.png') > 10000
print('FINAL ok' if ok else 'FINAL FAIL (RD check or empty image)')
