# Render of DICTO's six-ball pair (12 Dec 2026; his Zome build, photos IMG_2812/2813; with Claude (Anthropic)).
# Two Cleo-Icos heptahedra (the icosahedron's piece, as in his build) touching pentagon to pentagon, offset: piece 2 = piece 1
# turned through the midpoint of the two long-edge tips (exact check: scripts/pent_pair.py). The six balls: the two tips
# (corners of both), and each piece's two hexagon corners, at the middle of the other piece's long edges.
# Panels: (a) assembled, from one side; (b) assembled, from the other side; (c) pulled apart across the contact plane, the
# hexagon of contact outlined on both. Renderer of render_cleo.py (solid faces, crisp edges). Colours: the icosahedron's blue
# for piece 1, a lighter tone of it for piece 2 (same solid). Usage: render_six_ball.py OUT.png LOGO.png RENDER_CLEO.py
import sys, numpy as np
OUT, LOGO, RC = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
A = H.copy(); O0, X, Y, Z = A[0], F[1], F[2], F[3]          # apex at the origin; cut corners X, Y, Z (icosahedron face)
G, N = 2 / 3 * X, 2 / 3 * Y; m = (G + N) / 2
B = 2 * m - A                                              # piece 2
Hh, K = 2 / 3 * X + 1 / 3 * Y, 1 / 3 * X + 2 / 3 * Y      # piece 1's hexagon corners (= midpoints of piece 2's long edges)
L, M = X / 3, Y / 3                                        # midpoints of piece 1's long edges (= piece 2's hexagon corners)
balls = np.array([G, Hh, K, N, M, L])
for p in (Hh, K): assert np.min(np.linalg.norm(A - p, axis=1)) < 1e-9
for p in (L, M, G, N): assert np.min(np.linalg.norm(B - p, axis=1)) < 1e-9
n = np.cross(X, Y); n /= np.linalg.norm(n); t = (G - N) / np.linalg.norm(G - N); s = np.cross(n, t)
if (O0 - m) @ s < 0: s = -s                                # s: towards piece 1's point ("up")
Rw = np.array([t, n, s])                                   # world frame: x along the tips, y across the plane, z up
A, B, balls, m = A @ Rw.T, B @ Rw.T, balls @ Rw.T, m @ Rw.T
BLUE, LBLUE = np.array([58, 112, 205]) / 255, np.array([150, 182, 232]) / 255
U = np.vstack([A, B]); c = U.mean(0); lim = np.linalg.norm(U - c, axis=1).max() * 1.15
def overlay(im, R, lim, c, pts_list):
    d = ImageDraw.Draw(im)
    for pts, outline in pts_list:
        P = [((q - c) @ R.T) for q in pts]; P = [((p[0] / lim + 1) * W1 / 2, (1 - p[1] / lim) * W1 / 2) for p in P]
        if outline: d.line(P + [P[0]], fill=(200, 40, 40), width=5)
        for x, y in P: d.ellipse((x - 14, y - 14, x + 14, y + 14), fill=(255, 255, 255), outline=(30, 30, 30), width=4)
    return im
y = np.array([0, 1, 0.0]); x = np.array([1, 0, 0.0]); zz = np.array([0, 0, 1.0])
def frame(R, lim, c, side):
    """Zome-style frame: struts as lines, a ball at every corner and at the middle of each long edge (as built)."""
    N2 = W1 * 2; im = Image.new('RGB', (N2, N2), 'white'); d = ImageDraw.Draw(im)
    def pr(q):
        w_ = (q - c) @ R.T; return ((w_[0] / lim + 1) * N2 / 2, (1 - w_[1] / lim) * N2 / 2, w_[2])
    items = []
    for V, col in ((A, (40, 80, 170)), (B, (120, 160, 225))):
        apex = V[0]
        E = set()
        for nn, idx in faces(V):
            for k in range(len(idx)): E.add(tuple(sorted((idx[k], idx[(k + 1) % len(idx)]))))
        pts = [V[i] for i in range(10)]
        for i, j in E:
            if 0 in (i, j):
                q = V[i if j == 0 else j]; mid = (apex + q) / 2; pts.append(mid)
                segs = [(apex, mid), (mid, q)]
            else: segs = [(V[i], V[j])]
            for u, v in segs: items.append(('e', (pr(u)[2] + pr(v)[2]) / 2, pr(u), pr(v), col))
        for q in pts: items.append(('b', pr(q)[2], pr(q), None, any(np.linalg.norm(q - bb) < 1e-9 for bb in balls)))
    zs = [it[1] for it in items]; z0, z1 = min(zs), max(zs)
    for it in sorted(items, key=lambda it: it[1]):
        f = (it[1] - z0) / (z1 - z0 + 1e-12)
        if it[0] == 'e':
            d.line([it[2][:2], it[3][:2]], fill=it[4], width=int(10 + 10 * f))
        else:
            (xx, yy, _), sh = it[2], it[4]; r = 30 if sh else 22
            d.ellipse((xx - r, yy - r, xx + r, yy + r), fill=(255, 255, 255), outline=(200, 40, 40) if sh else (60, 60, 60), width=9 if sh else 5)
    return im.resize((W1, W1), Image.LANCZOS)
v1 = view(x * 0.85 + y * 0.30 + zz * 0.35)
p1 = frame(v1, lim, c, 0)
p2 = render([(A, BLUE), (B, LBLUE)], v1, lim, c)
d1 = y if (m - A.mean(0)) @ y > 0 else -y                 # outward normal of piece 1's contact pentagon
def book(V, col, dv):
    R = view(dv + zz * 0.02); im = render([(V, col)], R, lim * 0.95, V.mean(0) * 0 + m)
    return overlay(im, R, lim * 0.95, m, [(balls, True)])
q1, q2 = book(A, BLUE, d1), book(B, LBLUE, -d1)
p3 = Image.new('RGB', (W1, W1), 'white'); p3.paste(q1.resize((W1 // 2, W1 // 2)), (0, W1 // 4)); p3.paste(q2.resize((W1 // 2, W1 // 2)), (W1 // 2, W1 // 4))
w = W1 // 2
cv = Image.new('RGB', (3 * w + 40, w + 140), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
d.text((20, 12), 'The six-ball pair: two heptahedra pentagon to pentagon, one point up, one point down', fill=(30, 30, 30), font=fb)
for k, (im, tt) in enumerate(zip((p1, p2, p3), ('as built: struts and balls', 'the same view, solid', 'opened like a book: the contact'))):
    cv.paste(im.resize((w, w), Image.LANCZOS), (20 + k * w, 50)); d.text((30 + k * w, 55 + w), tt, fill=(30, 30, 30), font=fb)
d.text((20, w + 92), "Red rims: the six shared balls (the two long-edge tips; each piece's hexagon corners at the middle balls of the other's long edges). Red line: the hexagon of contact.", fill=(90, 90, 90), font=fr)
d.text((20, w + 114), 'Icosahedron pieces (Cleo-Icos). Exact for all five heptahedra (pent_pair.py).', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((80, 80)); cv.paste(lg, (cv.width - lg.width - 16, 6), lg)
cv.save(OUT); print('FINAL ok')
