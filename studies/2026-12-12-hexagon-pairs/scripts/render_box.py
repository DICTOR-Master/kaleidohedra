# Render (12 Dec 2026, DICTO "render the parallelepiped with the pair inside it"; with Claude (Anthropic)).
# Icosahedron pieces (Cleo-Icos), as in DICTO's build. (a) The parallelepiped (see-through) holding the trimmed pair (two
# tetrahedra cut at all four corners, sharing a hexagon) and the two points moved to the far ends (grey). (b) The same, pulled
# apart along the long diagonal. (c) The six-ball pair in the same see-through box: its two points stick out at the near ends,
# and the two far ends are empty. Renderer of render_cleo.py. Usage: render_box.py OUT.png LOGO.png RENDER_CLEO.py
import sys, numpy as np
OUT, LOGO, RC = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
O0, X, Y, Z = F[0], F[1], F[2], F[3]; Tt = [O0, X, Y, Z]
m = (X + Y) / 3
def cut(T, which):
    pts = []
    for i in range(4):
        if i in which: pts += [2 / 3 * T[i] + 1 / 3 * T[j] for j in range(4) if j != i]
        else: pts.append(T[i])
    return np.array(pts)
A6 = cut(Tt, (1, 2, 3)); B6 = 2 * m - A6                    # the six-ball pair (DICTO's heptahedra)
At = cut(Tt, (0, 1, 2, 3)); Bt = 2 * m - At                 # trimmed pair
pZ = np.array([Z + (t - Z) / 3 for t in Tt]); qZ = 2 * m - pZ  # the two points, at the far ends
E = [2 / 3 * (O0 - Z), 2 / 3 * (X - Z), 2 / 3 * (Y - Z)]
BOX = np.array([Z + a * E[0] + b * E[1] + c * E[2] for a in (0, 1) for b in (0, 1) for c in (0, 1)])
assert abs(ConvexHull(BOX).volume - sum(ConvexHull(V).volume for V in (At, Bt, pZ, qZ))) < 1e-9
n = np.cross(X, Y); n /= np.linalg.norm(n); t = (X - Y) / np.linalg.norm(X - Y); s = np.cross(n, t)
if (O0 - m) @ s < 0: s = -s
Rw = np.array([t, n, s]); W = lambda V: (V - m) @ Rw.T
A6, B6, At, Bt, pZ, qZ, BOX = map(W, (A6, B6, At, Bt, pZ, qZ, BOX))
BLUE, LBLUE, GREY = np.array([58, 112, 205]) / 255, np.array([150, 182, 232]) / 255, np.array([150, 150, 150]) / 255
c = BOX.mean(0); lim = np.linalg.norm(np.vstack([BOX, A6, B6]) - c, axis=1).max() * 1.08
Ew = [e @ Rw.T for e in E]                                  # box edges in the world frame
nf = [np.cross(Ew[(i + 1) % 3], Ew[(i + 2) % 3]) for i in range(3)]; nf = [v / np.linalg.norm(v) * np.sign(v @ Ew[i]) for i, v in enumerate(nf)]
dv = nf[0] + 0.8 * nf[1] + 0.6 * nf[2]; dv = dv / np.linalg.norm(dv); v0 = np.array([0.62, 0.45, 0.64]); v0 = v0 / np.linalg.norm(v0)
if dv @ np.array([0, 0, 1.0]) < 0: dv = -dv
dv = v0 + 0.45 * dv               # the side view that shows the ends, tilted so no face is edge-on
if dv @ np.array([0, 0, 1.0]) < 0: dv = -dv
R = view(dv)
p1 = render([(At, BLUE), (Bt, LBLUE), (pZ, GREY), (qZ, GREY)], R, lim, c, glass=BOX)
out = lambda V, k: V + k * (V.mean(0) - c) / np.linalg.norm(V.mean(0) - c)
k = 0.22 * lim
p2 = render([(out(At, 0.25 * k), BLUE), (out(Bt, 0.25 * k), LBLUE), (out(pZ, k), GREY), (out(qZ, k), GREY)], R, lim * 1.3, c)
p3 = render([(A6, BLUE), (B6, LBLUE)], R, lim, c, glass=BOX)
w = W1 // 2
cv = Image.new('RGB', (3 * w + 40, w + 140), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
d.text((20, 12), 'The parallelepiped and the pair inside it', fill=(30, 30, 30), font=fb)
for kk, (im, tt) in enumerate(zip((p1, p2, p3), ('trimmed pair + the two points (grey)', 'pulled apart', 'the six-ball pair in the same box'))):
    cv.paste(im.resize((w, w), Image.LANCZOS), (20 + kk * w, 50)); d.text((30 + kk * w, 55 + w), tt, fill=(30, 30, 30), font=fb)
d.text((20, w + 92), 'Cut the two points off the six-ball pair (right) and move each straight to the far end (grey, left): the pair fills the parallelepiped,', fill=(90, 90, 90), font=fr)
d.text((20, w + 114), "the brick of #126 with the far corner kept. Icosahedron pieces (Cleo-Icos), as in DICTO's build. Exact reason: points_moved.py.", fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((80, 80)); cv.paste(lg, (cv.width - lg.width - 16, 6), lg)
cv.save(OUT); print('FINAL ok')
