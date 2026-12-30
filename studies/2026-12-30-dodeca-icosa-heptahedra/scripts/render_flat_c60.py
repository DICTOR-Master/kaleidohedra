# Renders of the C60 Heptahedron (DICTO's name, 30 Dec, decision 1a; earlier Cleo-IcosF), the flat C60 piece (30 Dec 2026, DICTO: "I would like to see a render"; with Claude (Anthropic)).
# Geometry exact from dodeca_icosa.py (Q(sqrt5)); drawn in floating point only. Icosahedron element colour blue (58,112,205).
# Each panel is drawn alone, cropped to its object and scaled to fill its cell; then composed with titles and the DICTO mark.
# usage: python3 render_flat_c60.py OUT.png MARK.png
import sys, io, contextlib, functools
OUT, MARK = sys.argv[1], sys.argv[2]
with contextlib.redirect_stdout(io.StringIO()):
    sys.argv = [sys.argv[0]]
    exec(open('dodeca_icosa.py').read())
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from PIL import Image, ImageDraw, ImageFont, ImageChops

BLUE = np.array((58, 112, 205)) / 255; DARK = np.array((28, 60, 125)) / 255; GLASS = np.array((150, 150, 150)) / 255

def ordered(H, Vs):
    out = []
    for (n, h), S in facets(H, Vs):
        fc = mean(S); e1 = sub(S[0], fc); e2 = cross(n, e1)
        def key(p):
            d = sub(p, fc); return (dot(d, e1), dot(d, e2))
        def half(p):
            xx, yy = key(p); return 0 if (yy.sign() > 0 or (yy == 0 and xx.sign() > 0)) else 1
        def cmp(p, q):
            hp, hq = half(p), half(q)
            if hp != hq: return hp - hq
            (xp, yp), (xq, yq) = key(p), key(q)
            return -(xp * yq - yp * xq).sign()
        out.append((np.array([float(c) for c in n]), np.array([[float(c) for c in p] for p in sorted(S, key=functools.cmp_to_key(cmp))])))
    return out

# rotate so that the piece's axis (centre of its icosahedron face) is vertical
t0 = TETS['I'][0]
ax0 = np.array([float(c) for c in add(add(t0[0], t0[1]), t0[2])]); ax0 /= np.linalg.norm(ax0)
X0 = np.array([float(c) for c in t0[0]]); u = X0 - ax0 * X0.dot(ax0); u /= np.linalg.norm(u)
ROT = np.vstack([u, np.cross(ax0, u), ax0])
def rot(F): return [(ROT @ n, P @ ROT.T) for n, P in F]

flat = [rot(ordered(*cone_piece(HTI, list(t))[:2])) for t in TETS['I']]
cleo = [rot(ordered(H, set(Vt))) for H, Vt in PIECES['I']]
axes20 = [ROT @ (lambda v: v / np.linalg.norm(v))(np.array([float(c) for c in add(add(t[0], t[1]), t[2])])) for t in TETS['I']]

def viewvec(elev, azim):
    e, a = np.radians(elev), np.radians(azim); return np.array([np.cos(e) * np.cos(a), np.cos(e) * np.sin(a), np.sin(e)])
def panel(draw_fn, elev, azim, px=1000, fix=None):
    fig = plt.figure(figsize=(px / 100, px / 100), dpi=100)
    ax = fig.add_subplot(111, projection='3d'); ax.set_axis_off(); ax.computed_zorder = False
    pts = draw_fn(ax, viewvec(elev, azim))
    if fix is None:
        c = (pts.max(0) + pts.min(0)) / 2; r = np.linalg.norm(pts - c, axis=1).max()
    else: c, r = fix
    ax.set_xlim(c[0] - r, c[0] + r); ax.set_ylim(c[1] - r, c[1] + r); ax.set_zlim(c[2] - r, c[2] + r)
    ax.set_box_aspect((1, 1, 1)); ax.view_init(elev=elev, azim=azim)
    fig.subplots_adjust(0, 0, 1, 1)
    buf = io.BytesIO(); fig.savefig(buf, format='png', facecolor='white'); plt.close(fig); buf.seek(0)
    im = Image.open(buf).convert('RGB')
    bb = ImageChops.difference(im, Image.new('RGB', im.size, 'white')).getbbox()
    touch = bb[0] <= 1 or bb[1] <= 1 or bb[2] >= im.width - 1 or bb[3] >= im.height - 1
    return im.crop(bb), touch

def pair(fnL, fnR, elev, azim, gap=60):
    """two objects at one common scale, side by side"""
    fig = plt.figure(); ax = fig.add_subplot(111, projection='3d')
    pts = np.vstack([fnL(ax, viewvec(elev, azim)), fnR(ax, viewvec(elev, azim))]); plt.close(fig)
    c = (pts.max(0) + pts.min(0)) / 2; r = np.linalg.norm(pts - c, axis=1).max()
    (a, ta), (b, tb) = panel(fnL, elev, azim, fix=(c, r)), panel(fnR, elev, azim, fix=(c, r))
    im = Image.new('RGB', (a.width + gap + b.width, max(a.height, b.height)), 'white')
    im.paste(a, (0, (im.height - a.height) // 2)); im.paste(b, (a.width + gap, (im.height - b.height) // 2))
    return im, ta or tb

def faces(ax, F, col, alpha, ec=(0.12, 0.12, 0.12), lw=0.7, shift=np.zeros(3), dark_tri=False):
    cols = [((*DARK, min(1, alpha + 0.35)) if (dark_tri and len(P) == 3) else (*col, alpha)) for _, P in F]
    ax.add_collection3d(Poly3DCollection([P + shift for _, P in F], facecolors=cols, edgecolors=[ec], linewidths=lw))
    return np.vstack([P + shift for _, P in F])

NAMES = {6: 'hexagon', 5: 'pentagon', 3: 'triangle'}
def labelled(ax, vv):
    F = flat[0]; pts = faces(ax, F, BLUE, 0.38, lw=1.1)
    for n, P in F:
        if n.dot(vv) / np.linalg.norm(n) > 0.12:
            fc = P.mean(0); p = fc + 0.06 * n / np.linalg.norm(n)
            ax.text(*p, NAMES[len(P)], fontsize=15, ha='center', va='center', color='k', zorder=10,
                    bbox=dict(boxstyle='round,pad=0.15', fc='white', ec='none', alpha=0.8))
    ax.scatter([0], [0], [0], color='k', s=25, zorder=10); ax.text(0, 0, -0.07, 'centre', fontsize=13, ha='center', va='top', zorder=10)
    return np.vstack([pts, [[0, 0, -0.12]]])

def among(ax, vv):
    allp = []
    for i, F in enumerate(flat):
        if i == 0: allp.append(faces(ax, F, BLUE, 0.80, lw=1.0))
        else: allp.append(faces(ax, F, GLASS, 0.05, ec=(0.55, 0.55, 0.55), lw=0.35))
    return np.vstack(allp)

def exploded(ax, vv):
    allp = []
    for F, a in zip(flat, axes20):
        allp.append(faces(ax, F, BLUE, 0.30, lw=0.45, shift=0.55 * a))
    return np.vstack(allp)

Xr = ROT @ X0
TF = float((2 + 1 / S5) / 3)
def one_corner(F, tcut, lab):
    def fn(ax, vv):
        pts = faces(ax, F, BLUE, 0.30, lw=1.0, dark_tri=True)
        ax.plot(*np.vstack([np.zeros(3), Xr]).T, ls='--', color='0.25', lw=1.3, zorder=9)
        for t, txt in [(tcut, lab), (1.0, 'corner X')]:
            p = t * Xr; ax.scatter(*p, color='k', s=22, zorder=10)
            ax.text(*(p + np.array([0.04, 0, 0.07])), txt, fontsize=24, zorder=10, ha='left')
        ax.scatter([0], [0], [0], color='k', s=22, zorder=10); ax.text(0, 0, -0.08, 'centre', fontsize=24, ha='center', va='top', zorder=10)
        return np.vstack([pts, [Xr * 1.08, [0, 0, -0.15]]])
    return fn

five = Xr / np.linalg.norm(Xr)
EL5, AZ5 = float(np.degrees(np.arcsin(five[2]))), float(np.degrees(np.arctan2(five[1], five[0])))
hull_rot = rot(ordered(HTI, PVTI))
def body(Fs, dk):
    def fn(ax, vv):
        allp = [faces(ax, F, BLUE, 0.22, lw=0.3, dark_tri=dk) for F in Fs]
        for n, Pf in hull_rot: ax.plot(*np.vstack([Pf, Pf[:1]]).T, color='k', lw=0.9, zorder=9)
        return np.vstack(allp)
    return fn

P = [('(a) one C60 Heptahedron, from outside: the hexagon and the three triangles', lambda: panel(labelled, 38, 25)),
     ('(a) the same piece from the centre side: the three pentagons meet at the centre', lambda: panel(labelled, -42, 25)),
     ('(b) the piece among the 20 (faint glass): together they fill the canonical C60', lambda: panel(among, 20, 30)),
     ('(c) the 20 pieces pulled apart from the centre (exploded)', lambda: panel(exploded, 20, 30)),
     ('(d) both cut from the Cleo-Icos tetrahedron (centre + icosahedron face); cut triangles dark; side view along a corner axis. Left: the DICTO Icosahedron Heptahedron, corner cut parallel to the opposite face at t = 2/3. Right: the C60 Heptahedron, corner cut square to the axis at t = (2 + 1/\u221a5)/3 = 0.816',
      lambda: pair(one_corner(cleo[0], 2 / 3, 't = 2/3'), one_corner(flat[0], TF, 't = 0.816'), 6, -90)),
     ('(e) the two 20-piece bodies, seen at an angle (black: C60 outline; left, the corner-cut triangles dark, sunk below the outline). Left: 20 DICTO Icosahedron Heptahedra, pitted at the 12 five-fold vertices. Right: 20 C60 Heptahedra, no pits: the C60 itself',
      lambda: pair(body(cleo, True), body(flat, False), 24, 30))]

cells = []; touched = []
for title, mk_ in P:
    im, t = mk_(); cells.append((title, im)); touched.append(t)
print('panel touches its canvas edge (clipped?):', touched)

import textwrap
CW, CH, TH = 760, 640, 140
W, Ht = 3 * CW, 2 * (CH + TH) + 110
canvas = Image.new('RGB', (W, Ht), 'white'); dr = ImageDraw.Draw(canvas)
try:
    fnt = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18); big = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 28)
except OSError:
    fnt = big = ImageFont.load_default()
dr.multiline_text((W // 2, 14), 'C60 Heptahedron, the flat C60 piece: the truncated icosahedron cut by the cone from its centre over one icosahedron face\n3 triangles, 3 pentagons, 1 hexagon, 10 corners; 20 direct copies fill the truncated icosahedron (see-through)', fill='black', font=big, anchor='ma', align='center', spacing=6)
for k, (title, im) in enumerate(cells):
    r, c = divmod(k, 3); x0, y0 = c * CW, 100 + r * (CH + TH)
    lines = textwrap.wrap(title, 72)
    assert len(lines) <= 5 and all(dr.textlength(l, font=fnt) < CW - 30 for l in lines), title
    dr.multiline_text((x0 + 18, y0 + 6), '\n'.join(lines), fill='black', font=fnt, spacing=4)
    s = min((CW - 40) / im.width, (CH - 20) / im.height); im2 = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
    canvas.paste(im2, (x0 + (CW - im2.width) // 2, y0 + TH + (CH - im2.height) // 2))
# the DICTO mark, tinted in the piece's blue (rhymes with the figure)
mk = Image.open(MARK).convert('RGBA'); a = np.array(mk).astype(float)
dark = a[..., :3].mean(-1) < 128
a[dark, 0], a[dark, 1], a[dark, 2] = 58, 112, 205
mk = Image.fromarray(a.astype(np.uint8)); mk.thumbnail((230, 60))
canvas.paste(mk, (W - mk.width - 25, Ht - mk.height - 15), mk)
canvas.save(OUT)
print('FINAL ok', OUT, canvas.size)
