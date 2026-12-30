# Render of the five flat face-cone pieces, D I C T O (30 Dec 2026, DICTO: "so are there flat equivalent heptahedra for the
# Platonic solids too?"; with Claude (Anthropic)). Geometry exact from flat_five.py (exported as flat_five_geom.json); drawn in
# floating point only. Element colours: D violet, I blue, C green, T red, O yellow. See-through; the DICTO mark in D violet.
# Row 1: each flat piece alone (its face axis vertical, the centre corner at the bottom).
# Row 2: the same piece solid inside its body (the solid truncated at 1/3), drawn as faint glass.
# usage: python3 render_flat_five.py flat_five_geom.json OUT.png MARK.png
import sys, io, json, textwrap
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from PIL import Image, ImageDraw, ImageFont, ImageChops
G = json.load(open(sys.argv[1])); OUT, MARK = sys.argv[2], sys.argv[3]
COL = {'D': (138, 92, 196), 'I': (58, 112, 205), 'C': (72, 142, 72), 'T': (205, 62, 40), 'O': (232, 200, 82)}
LAB = {'D': ('D  dodecahedron', '11 faces: 5 triangles, 5 pentagons, 1 decagon', 'body: dodecahedron cut at 1/3 (not Archimedean)', 'Dehn invariant non-zero: no space filling'),
       'I': ('I  icosahedron (C60 Heptahedron)', '7 faces: 3 triangles, 3 pentagons, 1 hexagon', 'body: truncated icosahedron (Archimedean)', 'Dehn invariant non-zero: no space filling'),
       'C': ('C  cube', '9 faces: 4 triangles, 4 pentagons, 1 octagon', 'body: cube cut at 1/3 (not Archimedean)', 'Dehn invariant non-zero: no space filling'),
       'T': ('T  tetrahedron', '7 faces: 3 triangles, 3 pentagons, 1 hexagon', 'body: truncated tetrahedron (Archimedean)', 'Dehn invariant non-zero: no space filling'),
       'O': ('O  octahedron (= its DICTO Heptahedron)', '7 faces: 3 triangles, 3 pentagons, 1 hexagon', 'body: truncated octahedron (Archimedean)', 'Dehn invariant zero: the half cube, tiles space')}

def frame(g):
    P = np.array(g['pts']); F = g['faces']
    big = max(F, key=len); ax0 = P[big].mean(0); ax0 /= np.linalg.norm(ax0)
    X = P[big[0]]; u = X - ax0 * X.dot(ax0); u /= np.linalg.norm(u)
    return np.vstack([u, np.cross(ax0, u), ax0])

def draw(ax, P, F, col, alpha, ec, lw):
    polys = [P[f] for f in F]
    ax.add_collection3d(Poly3DCollection(polys, facecolors=[(*col, alpha)], edgecolors=[ec], linewidths=lw))

def panel(fn, elev, azim, px=900):
    fig = plt.figure(figsize=(px / 100, px / 100), dpi=100)
    ax = fig.add_subplot(111, projection='3d'); ax.set_axis_off(); ax.computed_zorder = False
    pts = fn(ax)
    c = (pts.max(0) + pts.min(0)) / 2; r = np.linalg.norm(pts - c, axis=1).max()
    ax.set_xlim(c[0] - r, c[0] + r); ax.set_ylim(c[1] - r, c[1] + r); ax.set_zlim(c[2] - r, c[2] + r)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(elev=elev, azim=azim); fig.subplots_adjust(0, 0, 1, 1)
    buf = io.BytesIO(); fig.savefig(buf, format='png', facecolor='white'); plt.close(fig); buf.seek(0)
    im = Image.open(buf).convert('RGB')
    bb = ImageChops.difference(im, Image.new('RGB', im.size, 'white')).getbbox()
    touch = bb[0] <= 1 or bb[1] <= 1 or bb[2] >= im.width - 1 or bb[3] >= im.height - 1
    return im.crop(bb), touch

cells = []; touched = []
for key in 'DICTO':
    g = G[f'{key}_third']; R = frame(g); col = np.array(COL[key]) / 255
    P = np.array(g['pts']) @ R.T; B = np.array(g['body_pts']) @ R.T
    def alone(ax, P=P, g=g, col=col):
        draw(ax, P, g['faces'], col, 0.40, (0.1, 0.1, 0.1), 1.2)
        ax.scatter([0], [0], [0], color='k', s=20, zorder=10); return P
    def inbody(ax, P=P, B=B, g=g, col=col):
        draw(ax, B, g['body_faces'], (0.6, 0.6, 0.6), 0.06, (0.45, 0.45, 0.45), 0.5)
        draw(ax, P, g['faces'], col, 0.85, (0.1, 0.1, 0.1), 0.9); return B
    a, t1 = panel(alone, 22, 35); b, t2 = panel(inbody, 22, 35)
    cells.append((key, a, b)); touched += [t1, t2]
print('panel touches its canvas edge (clipped?):', touched)

CW, CH, TH, LH = 560, 470, 60, 120
W, Ht = 5 * CW, 110 + TH + 2 * CH + LH + 70
canvas = Image.new('RGB', (W, Ht), 'white'); dr = ImageDraw.Draw(canvas)
try:
    fnt = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
    bold = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20)
    big = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fnt = bold = big = ImageFont.load_default()
dr.multiline_text((W // 2, 14), 'Flat face-cone pieces of the five Platonic solids (see-through): centre + one face, each outer corner cut square to its axis\n'
                  'through the 1/3 points of its two outer edges. Top: the piece alone (black dot: the centre). Bottom: the piece in its body (n copies fill it flush).',
                  fill='black', font=big, anchor='ma', align='center', spacing=6)
y0 = 110
for i, (key, a, b) in enumerate(cells):
    x0 = i * CW
    for j, im in enumerate((a, b)):
        s = min((CW - 40) / im.width, (CH - 30) / im.height); im2 = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
        canvas.paste(im2, (x0 + (CW - im2.width) // 2, y0 + TH + j * CH + (CH - im2.height) // 2))
    t, l1, l2, l3 = LAB[key]
    assert all(dr.textlength(l, font=fnt) < CW - 20 for l in (l1, l2, l3)) and dr.textlength(t, font=bold) < CW - 10, key
    dr.text((x0 + CW // 2, y0 + 10), t, fill=tuple(int(c * 0.75) for c in COL[key]), font=bold, anchor='ma')
    dr.multiline_text((x0 + CW // 2, y0 + TH + 2 * CH + 5), '\n'.join((l1, l2, l3)), fill='black', font=fnt, anchor='ma', align='center', spacing=5)
mk = Image.open(MARK).convert('RGBA'); arr = np.array(mk).astype(float)
dark = arr[..., :3].mean(-1) < 128
arr[dark, 0], arr[dark, 1], arr[dark, 2] = COL['D']
mk = Image.fromarray(arr.astype(np.uint8)); mk.thumbnail((230, 60))
canvas.paste(mk, (W - mk.width - 25, Ht - mk.height - 12), mk)
canvas.save(OUT)
assert not any(touched)
print('FINAL ok', OUT, canvas.size)
