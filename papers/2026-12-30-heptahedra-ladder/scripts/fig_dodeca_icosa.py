# Figure 3 of the draft paper 2026-12-30-heptahedra-ladder (30 Dec 2026; with Claude (Anthropic)): copy of the study's render_dodeca_icosa.py, panel titles only changed.
# Geometry from dodeca_icosa.py (exact), drawn in floating point only. Element colours: D violet (138,92,196), I blue (58,112,205).
# usage: python3 render_dodeca_icosa.py OUT.png LOGO.png
import sys, io, contextlib, functools
OUT, LOGO = sys.argv[1], sys.argv[2]
with contextlib.redirect_stdout(io.StringIO()):
    sys.argv = [sys.argv[0]]
    exec(open('dodeca_icosa.py').read())
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from PIL import Image

VIOLET = np.array((138, 92, 196)) / 255; BLUE = np.array((58, 112, 205)) / 255; GREY = np.array((150, 150, 150)) / 255

def ordered_faces(H, Vs):
    out = []
    for (n, h), S in facets(H, Vs):
        fc = mean(S); e1 = sub(S[0], fc); e2 = cross(n, e1)
        def key(p):
            d = sub(p, fc); return (dot(d, e1), dot(d, e2))
        def half(p):
            x, y = key(p); return 0 if (y.sign() > 0 or (y == 0 and x.sign() > 0)) else 1
        def cmp(p, q):
            hp, hq = half(p), half(q)
            if hp != hq: return hp - hq
            (xp, yp), (xq, yq) = key(p), key(q)
            return -(xp * yq - yp * xq).sign()
        out.append(np.array([[float(c) for c in p] for p in sorted(S, key=functools.cmp_to_key(cmp))]))
    return out

def piece_faces(H, Vt): return ordered_faces(H, set(Vt))

def setup(ax, lim, elev=18, azim=32):
    ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim)
    ax.set_box_aspect((1, 1, 1)); ax.set_axis_off(); ax.view_init(elev=elev, azim=azim)

def draw(ax, faces, col, alpha, ec=(0.15, 0.15, 0.15), lw=0.4):
    pc = Poly3DCollection(faces, facecolors=[(*col, alpha)], edgecolors=[ec], linewidths=lw)
    ax.add_collection3d(pc)

fig = plt.figure(figsize=(16, 9.6), dpi=110)
titles = []
# (a) D body + its hull
ax = fig.add_subplot(2, 3, 1, projection="3d"); lim = 1.45
for H, Vt in PIECES['D']: draw(ax, piece_faces(H, Vt), VIOLET, 0.28, lw=0.25)
for f in ordered_faces(HULL['D'][0], HULL['D'][1]): ax.plot(*np.vstack([f, f[:1]]).T, color='k', lw=0.6)
setup(ax, lim); ax.set_title('60 D pieces (violet) in their hull:\ndodecahedron cut at 1/3: 12 decagons + 20 triangles;\nbody: 12 face-centre pits + 20 vertex pits', fontsize=10)
# (b) I body + its hull
ax = fig.add_subplot(2, 3, 2, projection="3d"); lim2 = 1.45
for H, Vt in PIECES['I']: draw(ax, piece_faces(H, Vt), BLUE, 0.28, lw=0.25)
for f in ordered_faces(HULL['I'][0], HULL['I'][1]): ax.plot(*np.vstack([f, f[:1]]).T, color='k', lw=0.6)
setup(ax, lim2); ax.set_title('20 I pieces (blue) in their hull:\nthe Archimedean truncated icosahedron (canonical C60);\nbody: 12 pentagonal pits where 5 pieces meet', fontsize=10)
# (c) the C60 Heptahedron (face-cone piece): one solid, the other 19 faint
ax = fig.add_subplot(2, 3, 3, projection='3d')
for t in TETS['I']:
    Hc, PVc, Fc_ = cone_piece(HTI, list(t))
    f = ordered_faces(Hc, PVc)
    if t == TETS['I'][0]: draw(ax, f, BLUE, 0.85, lw=0.6)
    else: draw(ax, f, GREY, 0.07, ec=(0.5, 0.5, 0.5), lw=0.2)
setup(ax, lim2); ax.set_title('C60 Heptahedron: 20 congruent copies fill the truncated\nicosahedron (one shown): centre + 1 hexagon + 3 fifths of pentagons', fontsize=10)
# (d) one D parallelepiped = D piece + point reflection; (e) prolate rhombohedron = I piece + reflection
def pair(ax, k, col, lim):
    H, Vt = PIECES[k][0]; t = TETS[k][0]
    c = mul(Fr(1, 3), add(add(t[0], t[1]), t[2]))
    Vr = [sub(mul(2, c), x) for x in Vt]
    Hr = [(mul(-1, n), -dot(n, mul(2, c)) + h) for n, h in H]
    draw(ax, piece_faces(H, Vt), col, 0.75, lw=0.6); draw(ax, piece_faces(Hr, Vr), GREY, 0.18, lw=0.4)
    cen = np.array([float(x) for x in c])
    ax.set_xlim(cen[0] - lim, cen[0] + lim); ax.set_ylim(cen[1] - lim, cen[1] + lim); ax.set_zlim(cen[2] - lim, cen[2] + lim)
    ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()
ax = fig.add_subplot(2, 3, 4, projection='3d'); pair(ax, 'D', VIOLET, 0.62); ax.view_init(elev=12, azim=150)
ax.set_title('D piece + its point reflection = the D parallelepiped\nedges: one five-fold (2/3)C, two three-fold (2/3)v, (2/3)v\'\n37.38, 37.38, 41.81 deg', fontsize=10)
ax = fig.add_subplot(2, 3, 5, projection='3d'); pair(ax, 'I', BLUE, 0.75); ax.view_init(elev=20, azim=60)
ax.set_title('I piece + its point reflection = prolate golden rhombohedron\nedges: three five-fold axes, 63.43 deg', fontsize=10)
# (f) the C60 Heptahedron over the I piece
ax = fig.add_subplot(2, 3, 6, projection='3d')
Hc, PVc, Fc_ = cone_piece(HTI, list(TETS['I'][0]))
draw(ax, ordered_faces(Hc, PVc), GREY, 0.15, lw=0.5)
H, Vt = PIECES['I'][0]; draw(ax, piece_faces(H, Vt), BLUE, 0.7, lw=0.5)
cen = np.array([float(x) for x in mean(list(PVc))]); l3 = 0.75
ax.set_xlim(cen[0] - l3, cen[0] + l3); ax.set_ylim(cen[1] - l3, cen[1] + l3); ax.set_zlim(cen[2] - l3, cen[2] + l3)
ax.set_box_aspect((1, 1, 1)); ax.set_axis_off(); ax.view_init(elev=25, azim=40)
ax.set_title('I piece (blue) inside the C60 Heptahedron (grey glass):\ncorners cut perpendicular to the axis at t = (2+1/sqrt5)/3\ninstead of parallel at 2/3; each grey wedge with 4 others\nfills one pentagonal pit of the 20-piece body', fontsize=10)
fig.suptitle('Dodecahedron and icosahedron heptahedra (see-through)', fontsize=14)
buf = io.BytesIO(); fig.savefig(buf, format='png', bbox_inches='tight'); buf.seek(0)
im = Image.open(buf).convert('RGB'); lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((130, 52))
im.paste(lg, (im.width - lg.width - 15, im.height - lg.height - 10), lg); im.save(OUT)
print('FINAL ok', OUT)
