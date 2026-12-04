# Render of the TRD trapezoid pyramid Z on its own (5 Dec 2026, with Claude (Anthropic)), at DICTO's request.
# House renderer of render_cleo.py (solid faces, crisp edges, no haze); exact piece from kinds.trdp() (the centre pyramid of
# the trapezo-rhombic dodecahedron on one trapezoid face), mapped to true space as in render_tiling.py.
# Panels: (a) the piece inside its see-through TRD; (b) the piece, apex up, trapezoid base below; (c) the piece from below, the
# trapezoid base facing the viewer.
# Usage: render_z_piece.py OUT.png LOGO.png RENDER_CLEO.py
import sys, os, numpy as np
OUT, LOGO, RC = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
from PIL import Image, ImageDraw, ImageFont
spec = kinds.trdp()
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
Z = next(np.array(T, float) for T, l in zip(spec['templates'], spec['labels']) if l == 'Z') @ A.T
idx = next(s for s in spec['trd_orients'] if any(np.allclose(np.array(spec['templates'][i], float) @ A.T, Z) for i in s))
TRD = np.unique(np.round(np.vstack([np.array(spec['templates'][i], float) @ A.T for i in idx]), 9), axis=0)
assert len(TRD) == 15                                   # 14 corners + the centre
TRD = TRD[np.linalg.norm(TRD, axis=1) > 1e-9]
# checks: apex at the TRD centre, base a planar trapezoid (one pair of parallel sides, not a parallelogram)
assert np.allclose(Z[0], 0)
B = Z[1:]; nb = np.cross(B[1] - B[0], B[2] - B[0]); assert abs(np.dot(nb, B[3] - B[0])) < 1e-9
sides = [B[(i + 1) % 4] - B[i] for i in range(4)]
par = [abs(np.linalg.norm(np.cross(sides[i], sides[i + 2]))) < 1e-9 for i in (0, 1)]
assert sum(par) == 1, par
GOLD = np.array([201, 180, 138]) / 255   # neutral tone of Z in the tiling renders (not a Platonic colour)
c = Z.mean(0); ax = B.mean(0) - Z[0]; ax /= np.linalg.norm(ax)   # apex -> base direction
u = np.cross(ax, [0.31, 0.17, 0.93]); u /= np.linalg.norm(u); w = np.cross(ax, u)
def turn_to(a, b):
    """rotation taking unit vector a to unit vector b (Rodrigues)"""
    v = np.cross(a, b); cth = float(np.dot(a, b)); K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + cth)
def sees(Vp, d):
    """number of faces of Vp whose outward normal points toward the viewer along d"""
    return sum(1 for n, _ in faces(Vp) if np.dot(n, d / np.linalg.norm(d)) > 0.08)
# (a) the TRD seen from the side of the piece: the trapezoid base faces the viewer, slightly from above
hz = np.array([ax[0], ax[1], 0.0]); hz = hz / np.linalg.norm(hz) if np.linalg.norm(hz) > 1e-9 else np.array([1.0, 0, 0])
da = 0.45 * hz + 0.9 * np.cross([0, 0, 1], hz) + np.array([0, 0, 0.55])   # looking in from beside the piece, from above
pa = render([(Z, GOLD)], view(da), np.linalg.norm(TRD, axis=1).max() * 1.12, np.zeros(3), glass=TRD)
# (b), (c): the piece turned apex up (apex -> base direction pointing down), views chosen to show the most faces
Q = turn_to(ax, np.array([0.0, 0.0, -1.0])); Zu = (Z - c) @ Q.T
def best(elev):
    e = np.radians(elev)
    ds = [np.array([np.cos(e) * np.cos(t), np.cos(e) * np.sin(t), np.sin(e)]) for t in np.radians(np.arange(0, 360, 5))]
    return max(ds, key=lambda d: (sees(Zu, d), -abs(np.dot(d, [0, 0, 1]))))
db, dc = best(22), best(-50)
print('faces seen: (b)', sees(Zu, db), '(c)', sees(Zu, dc), 'of', len(faces(Zu)))
lim = np.linalg.norm(Zu, axis=1).max() * 1.25
pb = render([(Zu, GOLD)], view(db), lim, np.zeros(3))
pc = render([(Zu, GOLD)], view(dc), lim, np.zeros(3))
s = pa.width // 2
cv = Image.new('RGB', (3 * s + 40, s + 120), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 20)
d.text((20, 10), 'TRD trapezoid pyramid: the centre pyramid on a trapezoid face (fills space by itself, 4 copies per period)', fill=(30, 30, 30), font=fb)
for k, (im, t) in enumerate(zip((pa, pb, pc), ('(a) in its see-through TRD (apex at the centre)', '(b) the piece, apex up', '(c) from below: the trapezoid base'))):
    cv.paste(im.resize((s, s), Image.LANCZOS), (20 + k * s, 50)); d.text((30 + k * s, 58 + s), t, fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 12, 8), lg)
cv.save(OUT); print('FINAL ok' if os.path.getsize(OUT) > 10000 else 'FINAL FAIL (empty image)')
