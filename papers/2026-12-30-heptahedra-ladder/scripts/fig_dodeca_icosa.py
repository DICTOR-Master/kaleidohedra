# Figures 3 and 4 of "From Cube to C60" (30 Dec 2026; with Claude (Anthropic)): the dodecahedron and icosahedron heptahedra (Section 4)
# and the C60 Heptahedron (Section 5). Successor of the study renders render_dodeca_icosa.py and render_flat_c60.py.
# Geometry exact from the study script dodeca_icosa.py (arithmetic in Q(sqrt5), faces ordered exactly); drawn in floating point only.
# Element colours: D violet (138,92,196), I blue (58,112,205); see-through crystal for hulls, partners and the Cleo-Icos.
# usage: python fig_dodeca_icosa.py STUDY_SCRIPTS_DIR OUTDIR MARK.png
import sys, os, io, contextlib, functools
STUDY, OUT, MARK = (os.path.abspath(a) for a in sys.argv[1:4])
here = os.getcwd(); os.chdir(STUDY); sys.path.insert(0, STUDY)
with contextlib.redirect_stdout(io.StringIO()):
    sys.argv = [sys.argv[0]]
    exec(open('dodeca_icosa.py').read())
os.chdir(here)
import numpy as np
from figkit import *

VIO, BLUE = rgb(COL['D']), rgb(COL['I'])
VIO_D, BLUE_D = VIO * 0.55, BLUE * 0.50          # the cut triangles (pit walls), darker
BLUE_L = BLUE * 0.45 + 0.55                       # pale blue
VIOLET_MARK, BLUE_MARK = COL['D'], COL['I']

def ordered(H, Vs):
    """faces of the polytope as float arrays, each ordered exactly round its centre"""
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
        out.append(np.array([[float(c) for c in p] for p in sorted(S, key=functools.cmp_to_key(cmp))]))
    return out
def fv(p): return np.array([float(c) for c in p])
def outer(F): return [P for P in F if np.min(np.linalg.norm(P, axis=1)) > 1e-9]     # faces not through the kept corner O
tri_dark = lambda col: (lambda P: col if len(P) == 3 else None)

pieces = {k: [ordered(H, set(Vt)) for H, Vt in PIECES[k]] for k in ('D', 'I')}
flat = [ordered(*cone_piece(HTI, list(t))[:2]) for t in TETS['I']]
hullF = {k: ordered(HULL[k][0], HULL[k][1]) for k in ('D', 'I')}
axes = {k: [fv(add(add(t[0], t[1]), t[2])) / np.linalg.norm(fv(add(add(t[0], t[1]), t[2]))) for t in TETS[k]] for k in ('D', 'I')}

def img(scene, R, scale=None):
    return lambda w, h: render(scene, R, w, h, scale=scale)
def pair_imgs(sa, sb, R, w, h):
    """two scenes at one common scale"""
    sc = fit_scale([sa, sb], R, w, h)
    return img(sa, R, sc), img(sb, R, sc)

# ======================= Figure 3: D and I (Section 4) =======================
cv = Canvas(2330, 'The dodecahedron and icosahedron heptahedra',
            'Round their kept corner the pieces make pitted bodies; each piece and its point reflection make a parallelepiped (its pair hull)',
            MARK, VIOLET_MARK)
Y0 = cv.top; CW = (W - 120) / 2; RH = 1060
for j, (k, col, dk, lab, sub_) in enumerate([
        ('D', VIO, VIO_D, 'The D body: 60 D pieces', 'hull (glass): the dodecahedron cut at a third of its edges; 12 face-centre pits and 20 corner pits, their walls dark'),
        ('I', BLUE, BLUE_D, 'The I body: 20 I pieces', 'hull (glass): the truncated icosahedron; 12 shallow pentagonal pits at the icosahedron’s corners, their walls dark')]):
    s = Scene()
    for F in pieces[k]: s.solid(outer(F), col, centre=np.vstack(F).mean(0), tone=tri_dark(dk))
    s.glass(hullF[k], alpha=0.16, enclosing=True, lw=1.4)
    R = view(18, 32) if k == 'D' else view(22, 28)
    cv.panel(60 + j * CW, Y0, CW, RH, img(s, R), lab, sub_, lh=200)

def pair_scene(k, col, pull):
    """the piece and its point reflection (glass) through the parallelepiped centre c = (X1 + X2 + X3)/3, pulled apart by `pull`"""
    F = pieces[k][0]; t = TETS[k][0]; c = fv(mul(Fr(1, 3), add(add(t[0], t[1]), t[2])))
    hexf = [P for P in F if len(P) == 6][0]; n = newell(hexf); n = n if n @ (hexf.mean(0) - np.vstack(F).mean(0)) > 0 else -n
    s = Scene(); s.solid(F, col, shift=-pull * n)
    s.glass([2 * c - P for P in F], alpha=0.3, shift=pull * n, lw=1.4, enclosing=(pull == 0))
    return s
Y1 = Y0 + RH + 30; CW4 = (W - 120) / 4; RH2 = cv.bottom - Y1
for j, (k, col, R, labA, labB, subB) in enumerate([
        ('D', VIO, view(12, 150), 'D piece and its point reflection', 'make the D parallelepiped', 'edge angles 37.38°, 37.38°, 41.81°'),
        ('I', BLUE, view(20, 60), 'I piece and its point reflection', 'make the prolate golden rhombohedron', 'edge angles 63.43° (cosine 1/√5)')]):
    sa, sb = pair_scene(k, col, 0.35 if k == 'D' else 0.45), pair_scene(k, col, 0.0)
    fa, fb = pair_imgs(sa, sb, R, CW4, RH2 - 280)
    cv.panel(60 + 2 * j * CW4, Y1, CW4, RH2, fa, labA, 'pulled apart at the hexagon', lh=280)
    cv.panel(60 + (2 * j + 1) * CW4, Y1, CW4, RH2, fb, labB, subB, lh=280)
e = cv.save(f'{OUT}/fig3-dodeca-icosa.png'); print('figure 3 panels touching their edge:', e); assert not any(e)

# ======================= Figure 4: the C60 Heptahedron (Section 5) =======================
t0 = TETS['I'][0]
ROT = axis_frame(fv(add(add(t0[0], t0[1]), t0[2])), fv(t0[0]))
X1 = fv(t0[0]); TF = (2 + 1 / np.sqrt(5)) / 3
NAMES = {6: 'hexagon', 5: 'pentagon', 3: 'triangle'}
cv = Canvas(2520, 'The C60 Heptahedron',
            'The Cleo-Icos (the icosahedron’s centre tetrahedron) with its three outer corners cut square to their axes: '
            '3 triangles, 3 pentagons, 1 hexagon; twenty fill the truncated icosahedron (C60) flush', MARK, BLUE_MARK)
Y0 = cv.top; CW = (W - 120) / 4; RH = 760
for j, (el, az, kinds, lab, sub_) in enumerate([(36, 25, (6, 3), 'C60 Heptahedron, outside', 'the hexagon and the three triangles (fifths of pentagons)'),
                                                (-88, 25, (5,), 'From the centre side', 'the three pentagons meet at the centre')]):
    R = view(el, az, pre=ROT); s = Scene(); s.solid(flat[0], BLUE, tone=tri_dark(BLUE * 0.78))
    label_once(s, flat[0], R, kinds, NAMES, dist=110)
    s.point((0, 0, 0), top=(el < 0), size=16); s.text((0, 0, 0), 'centre', size=38, offset=(0, -50), box=True)
    cv.panel(60 + j * CW, Y0, CW, RH, img(s, R), lab, sub_, lh=280)
R = view(34, 30, pre=ROT)
s = Scene()
for i, F in enumerate(flat):
    if i == 0: s.solid(F, BLUE, tone=tri_dark(BLUE * 0.78))
    else: s.glass(F, alpha=0.08, lw=0.9)
cv.panel(60 + 2 * CW, Y0, CW, RH, img(s, R), 'One among twenty', 'the other 19 in glass; together they fill the truncated icosahedron', lh=280)
s = Scene()
for F, a in zip(flat, axes['I']): s.solid(F, BLUE, shift=1.1 * a, tone=tri_dark(BLUE * 0.78))
cv.panel(60 + 3 * CW, Y0, CW, RH, img(s, R), 'Twenty, pulled apart', 'each moved out along its face axis', lh=280)

# row 2: the corner cuts, both from the Cleo-Icos, seen along X2 - X3 so that both cut planes are seen edge-on; the two bodies
Y1 = Y0 + RH + 30; RH2 = 780
Xs = [fv(p) for p in t0]
cleo = [np.array(f) for f in ([np.zeros(3), Xs[1], Xs[2]], [np.zeros(3), Xs[2], Xs[0]], [np.zeros(3), Xs[0], Xs[1]], Xs)]
zc = Xs[1] - Xs[2]; zc /= np.linalg.norm(zc); yc = (Xs[0] + Xs[1] + Xs[2]) / 3; yc /= np.linalg.norm(yc)
Rc = np.vstack([np.cross(yc, zc), yc, zc])
E13 = Xs[0] + (Xs[1] - Xs[0]) / 3                 # the third-point of the edge X1 X2, on both cut planes
def corner_scene(F, own):
    s = Scene(); s.glass(cleo, alpha=0.3, enclosing=True, lw=1.4); s.solid(F, BLUE, tone=tri_dark(BLUE * 0.6))
    s.line([np.zeros(3), X1], col=(0.2, 0.2, 0.25), lw=2.4, ls='--', top=True)
    for t, txt in [(2 / 3, 't = 2/3'), (TF, 't = 0.816')]:
        mine = abs(t - own) < 1e-9
        s.line([t * X1, E13], col=INK if mine else (0.45, 0.45, 0.5), lw=4.5 if mine else 2.2, ls='-' if mine else ':', top=True)
        s.point(t * X1, size=16 if mine else 11, top=True)
        s.text(t * X1, txt, size=40 if mine else 36, offset=(-30, 0), ha='right', box=True, col=INK if mine else (0.4, 0.4, 0.45), bold=mine)
    s.point(X1, size=12, top=True); s.text(X1, 'corner X', size=38, offset=(0, 45), box=False)
    s.point((0, 0, 0), size=14, top=True); s.text((0, 0, 0), 'centre', size=38, offset=(0, -45), box=False)
    return s
fa, fb = pair_imgs(corner_scene(pieces['I'][0], 2 / 3), corner_scene(flat[0], TF), Rc, CW, RH2 - 300)
cv.panel(60, Y1, CW, RH2, fa, 'I piece: cut parallel', 'Cleo-Icos in glass, seen edge-on to both cuts; corner cut parallel to the opposite face, t = 2/3', lh=300)
cv.panel(60 + CW, Y1, CW, RH2, fb, 'C60 Heptahedron: cut square', 'corner cut square to the axis, t = (2 + 1/√5)/3; dotted: the other cut', lh=300)
def body_scene(Fs, tri):
    s = Scene()
    for F in Fs: s.solid(outer(F), BLUE, centre=np.vstack(F).mean(0), tone=tri_dark(tri))
    return s
Rb = view(24, 30, pre=ROT)
fa, fb = pair_imgs(body_scene(pieces['I'], BLUE_D), body_scene(flat, BLUE * 0.78), Rb, CW, RH2 - 300)
cv.panel(60 + 2 * CW, Y1, CW, RH2, fa, 'Twenty I pieces: pitted', '12 pentagonal pits at the icosahedron’s corners (cut triangles dark)', lh=300)
cv.panel(60 + 3 * CW, Y1, CW, RH2, fb, 'Twenty C60 Heptahedra: flush', 'the truncated icosahedron itself; each pentagon made of five triangles', lh=300)

# row 3: the inset, atoms and rings, seen down the axis of one piece
Y2 = Y1 + RH2 + 30
Ri = view(90, 0, pre=ROT)
s = Scene()
for i, F in enumerate(flat):
    o = outer(F); c = np.vstack(F).mean(0)
    if i == 0: s.solid(o, BLUE, centre=c, tone=tri_dark(BLUE * 0.78))
    else: s.solid(o, BLUE_L, centre=c, tone=tri_dark(np.array((0.93, 0.94, 0.96))), lw=1.0)
hexa0 = [P for P in flat[0] if len(P) == 6][0]
for p in PVTI:
    q = fv(p); big = np.min(np.linalg.norm(hexa0 - q, axis=1)) < 1e-9
    s.point(q, size=16 if big else 10, col=INK, ec='white', lw=2.0 if big else 1.2, top=False)
cv.panel(60, Y2, 1100, cv.bottom - Y2 + 120, img(s, Ri), 'Inset: one ring per piece',
         'one piece (blue): one hexagon of six atoms, three fifths of pentagons; 60 atoms, each in two pieces: 20 × 6 / 2 = 60', lh=200)
e = cv.save(f'{OUT}/fig4-c60-heptahedron.png'); print('figure 4 panels touching their edge:', e); assert not any(e)
print('FINAL ok (figures 3 and 4 written)')
