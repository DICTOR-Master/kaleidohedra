# Part II figure: the edge count of 6-XIV. Left: Goldberg's caption in our copy (1977, p. 102, crop made by
# figs_part2_scancrops.py), "12 edges". Middle: 6-XIV rebuilt exactly from his construction (the seven-faced part of the 16-faced
# cell over one hexagon, cut by three half-planes from d = (1, a, -1 - a) not cutting the small triangles) at a = -1/2. Right: its
# eleven edges, numbered (solid: in front; dashed: behind). Exact checks: 7 corners, 11 edges, 6 faces at a = -1/2 and at three
# more points of the range -1 < a < 0. With Claude (Anthropic).
# Usage: figs_part2_6XIV.py OUT.png CROP.png
import sys
from figs_part2_common import *
OUT, CROP = sys.argv[1], sys.argv[2]
ok = True
for a in (Fr(-3, 4), Fr(-1, 2), Fr(-1, 3), Fr(-1, 8)):
    t = H6.ftype(piece('6-XIV', (a,))); print('6-XIV a =', a, t); ok &= (t['V'], t['E'], t['F']) == (7, 11, 6)
P = piece('6-XIV', (Fr(-1, 2),)); V = npts(P); R = best_view(V); c = V.mean(0)
lim = np.abs(((V - c) @ R.T)[:, :2]).max() * 1.2; S = 700
shaded = render([(V, PAL[0])], R, lim, c, size=S)
# wireframe with numbered edges
im = Image.new('RGB', (S, S), 'white'); dr = ImageDraw.Draw(im)
def scr(p):
    q = (p - c) @ R.T; return ((q[0] / lim + 1) * S / 2, (1 - q[1] / lim) * S / 2)
front = [np.array([float(x) for x in f['n']]) @ R[2] > 0 for f in P.faces]
fe = {}
for k, f in enumerate(P.faces):
    vs = f['verts']
    for i in range(len(vs)): fe.setdefault(frozenset((vs[i], vs[(i + 1) % len(vs)])), []).append(k)
edges = sorted(P.edges, key=lambda e: (-(V[e[0]] + V[e[1]]) @ R[1], (V[e[0]] + V[e[1]]) @ R[0]))
ok &= len(edges) == 11
for n, (i, j) in enumerate(edges, 1):
    vis = any(front[k] for k in fe[frozenset((i, j))]); a, b = np.array(scr(V[i])), np.array(scr(V[j]))
    if vis: dr.line((*a, *b), fill=(30, 30, 30), width=4)
    else:
        L = np.linalg.norm(b - a); m = int(L // 18)
        for t in range(0, m, 2): p0 = a + (b - a) * t / m; p1 = a + (b - a) * min(t + 1, m) / m; dr.line((*p0, *p1), fill=(120, 120, 120), width=3)
for n, (i, j) in enumerate(edges, 1):
    vis = any(front[k] for k in fe[frozenset((i, j))]); m = (np.array(scr(V[i])) + np.array(scr(V[j]))) / 2
    r = 21; dr.ellipse((m[0] - r, m[1] - r, m[0] + r, m[1] + r), fill=(255, 255, 255), outline=(30, 30, 30) if vis else (140, 140, 140), width=3)
    f = font(24, True); t = str(n); dr.text((m[0] - dr.textlength(t, font=f) / 2, m[1] - 15), t, fill=(30, 30, 30) if vis else (110, 110, 110), font=f)
for p in V: x, y = scr(p); dr.ellipse((x - 6, y - 6, x + 6, y + 6), fill=(30, 30, 30))
cr = Image.open(CROP).convert('RGB'); cr = cr.resize((S, int(cr.height * S / cr.width)), Image.LANCZOS)
cimg = Image.new('RGB', (S, S), 'white'); cimg.paste(cr, (0, (S - cr.height) // 2))
cells = [(cimg, 'Goldberg 1977, p. 102', 'our copy (publisher\'s scan, 240 ppi),\nrendered at 600 dpi: "12 edges"'),
         (shaded, '6-XIV rebuilt exactly', 'a = −1/2; 7 corners, 6 faces'),
         (im, '11 edges, numbered', 'solid: in front; dashed: behind')]
sheet(cells, 3, '6-XIV has 11 edges, not 12', cell=420, out=OUT)
print('FINAL ok' if ok else 'FINAL FAIL')
