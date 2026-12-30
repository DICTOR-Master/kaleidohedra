# Figures 1 and 2 of "From Cube to C60" (30 Dec 2026; with Claude (Anthropic)): the half-cube, and the lattice ladder Z^3 > bcc > fcc.
# Exact coordinates (the half-cube Q: corners 0, e_k and the permutations of (1, 1/2, 0); the T pieces: Q under e_k -> d_k),
# the same as the study scripts halfcube_two_groupings.py and fcc_bcc_one_piece.py; drawn in floating point only.
# The grand cube of Figure 1 (Corollary 1) is checked exactly here, in Fractions, before drawing.
# Element colours: O yellow (232,200,82), T red (205,62,40); see-through crystal for partners and helpers.
# usage: python fig_ladder.py OUTDIR MARK.png
import sys, random, itertools
import numpy as np
from PIL import Image, ImageDraw
from figkit import *

OUT, MARK = sys.argv[1], sys.argv[2]
YEL, RED = rgb(COL['O']), rgb(COL['T'])
YEL2 = YEL * 0.80 + 0.20 * np.array([0.55, 0.40, 0.05]); RED2 = RED * 0.75 + 0.25 * np.array([0.45, 0.05, 0.05])
QV = np.array([(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), (1, .5, 0), (1, 0, .5), (.5, 1, 0), (0, 1, .5), (.5, 0, 1), (0, .5, 1)], float)
QF = hull_faces(QV)
BCC = dict(col=(0.08, 0.08, 0.10), size=17, ec='white', lw=2.5, top=False)                 # a point of the bcc lattice B
FCC = dict(col=(1, 1, 1, 0), size=34, ec=tuple(RED * 0.8), lw=4.5, top=False)              # a point of the fcc lattice F (red ring)
ZZZ = dict(col=(0.62, 0.62, 0.62), size=8, ec='none', lw=0, top=False)                    # a point of Z^3 only
GOLD = (176, 140, 30)

def img(scene, elev, azim, scale=None):
    R = view(elev, azim)
    return lambda w, h: render(scene, R, w, h, scale=scale)

def half(m, u, near):
    """half of the unit cube with min corner m, cut normal to the diagonal from corner m+u; near = the half holding corner m+u"""
    P = QV if near else 1 - QV
    return hull_faces(np.array([[m[k] + (p[k] if u[k] == 0 else 1 - p[k]) for k in range(3)] for p in P]))

def cube_faces(m, e=1.0):
    return hull_faces(np.array([(m[0] + a * e, m[1] + b * e, m[2] + c * e) for a in (0, 1) for b in (0, 1) for c in (0, 1)], float))

S8 = [np.array(t, float) for t in [(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]]

# ======================= exact check: the grand cube (Corollary 1), in Fractions =======================
# The cube [-1,1]^3 of the TO tiling: its 8 unit cubes, each cut by the hexagonal plane s.x = 3/2 between its two corners
# in B (the origin and the corner s in {±1}^3). Inner half (holds the origin) = s·Q; outer half (holds s) = s - s·Q.
from fractions import Fraction as Fr
QX = [tuple(Fr(c) for c in p) for p in [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)]] + \
     [tuple(p) for p in set(itertools.permutations((Fr(1), Fr(1, 2), Fr(0))))]
assert len(QX) == 10
SX = [(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
inner = {s: [tuple(s[k] * q[k] for k in range(3)) for q in QX] for s in SX}
outer = {s: [tuple(s[k] - s[k] * q[k] for k in range(3)) for q in QX] for s in SX}
t = Fr(3, 2); volQ = (t ** 3 - 3 * (t - 1) ** 3) / 6                     # vol {x in [0,1]^3 : x+y+z <= t}, 1 <= t <= 2
assert volQ == Fr(1, 2)
halves = [('in', s, inner[s]) for s in SX] + [('out', s, outer[s]) for s in SX]
assert len(halves) * volQ == 8 == 2 ** 3                                   # 16 isometric copies of Q fill the volume of [-1,1]^3
assert all(-1 <= x <= 1 for _, _, V in halves for p in V for x in p)        # all inside the cube
dot = lambda n, p: sum(a * b for a, b in zip(n, p))
planes = [((1, 0, 0), 0), ((0, 1, 0), 0), ((0, 0, 1), 0)] + [(s, t) for s in SX]   # coordinate planes; the cut planes s.x = 3/2
npair = 0
for i in range(16):
    for j in range(i + 1, 16):
        A, B_ = halves[i][2], halves[j][2]
        ok = any((max(dot(n, p) for p in A) <= c <= min(dot(n, p) for p in B_)) or
                 (max(dot(n, p) for p in B_) <= c <= min(dot(n, p) for p in A)) for n, c in planes)
        assert ok, (halves[i][:2], halves[j][:2]); npair += 1
assert npair == 120                                                          # interiors pairwise disjoint: the 16 tile the cube
l1 = lambda p: sum(abs(x) for x in p)
assert all(l1(p) <= t for s in SX for p in inner[s])                         # inner halves lie in TO (convex)
assert 8 - 8 * volQ == 4 == 8 * volQ                                         # vol TO = 8 - 8 corner pieces = vol of the 8 inner halves
for s in SX:                                                                 # outer half: in TO_s = s + TO, one eighth of it
    assert all(l1([p[k] - s[k] for k in range(3)]) <= t and all(abs(p[k] - s[k]) <= 1 for k in range(3)) for p in outer[s])
    assert all(dot(s, p) >= t for p in outer[s]) and all(dot(s, p) <= t for p in inner[s])   # the cut is the plane s.x = 3/2
    assert all(x % 2 == 1 for x in s)                                        # s is in 2Z^3 + (1,1,1), a point of B
assert volQ == Fr(4, 8)                                                      # vol TO_s / 8
# the two layers are boxes of Proposition 3: the TO tiling's halves in [0,2]x[0,2]x[0,1]
def tiling_halves(m):
    e = tuple(x + (x % 2) for x in m); o = tuple(x + 1 - (x % 2) for x in m)  # the all-even and the all-odd corner of the cube at m
    return [[tuple(e[k] + (o[k] - e[k]) * q[k] for k in range(3)) for q in QX], [tuple(o[k] + (e[k] - o[k]) * q[k] for k in range(3)) for q in QX]]
box = {frozenset(H) for m in [(a, b, 0) for a in (0, 1) for b in (0, 1)] for H in tiling_halves(m)}
assert len(box) == 8
for z, f in [(-1, lambda p: (p[0] + 1, p[1] + 1, p[2] + 1)), (1, lambda p: (p[0] + 1, p[1] + 1, 1 - p[2]))]:
    layer = {frozenset(f(p) for p in V) for _, s, V in halves if s[2] == z}
    assert layer == box, z
# and the inner/outer halves are the TO tiling's own halves (Proposition 1(c))
til = {frozenset(H) for m in [(a, b, c) for a in (-1, 0) for b in (-1, 0) for c in (-1, 0)] for H in tiling_halves(m)}
assert til == {frozenset(V) for _, _, V in halves}
print('grand cube (Corollary 1), exact: 16 halves, volume 16 x 1/2 = 8; 120 pairs separated; 8 inner = TO (volume 4); '
      '8 outer = eighths of TO_s, s in B; both layers = the box of Proposition 3; PASS')

# ======================= Figure 1: the half-cube =======================
cv = Canvas(2240, 'The half-cube', 'Goldberg’s 7-XVII in its cube case, the DICTO Octahedron Heptahedron: two make the cube, '
            'eight make the truncated octahedron; one tiling, grouped in twos or in eights', MARK, GOLD)
Y0 = cv.top; CW = (W - 120) / 4; RH = 860

# (a) Q alone, faces named, the kept corner
s = Scene(); s.solid(QF, YEL)
names = {3: 'triangle', 5: 'pentagon', 6: 'hexagon'}
R_a = view(14, -31)
label_once(s, QF, R_a, (6, 5, 3), names, dist=100)
s.point((0, 0, 0), **BCC); s.text((0, 0, 0), 'kept corner', size=38, offset=(-20, -45), box=False); s.bound((0, 0, -0.3))
cv.panel(60, Y0, CW, RH, img(s, 14, -31), 'The piece Q', '3 triangles, 3 pentagons, 1 hexagon; 10 corners', lh=270)

# (b) Q and its point reflection: the cube; its two bcc corners
s = Scene(); s.solid(QF, YEL); s.glass(hull_faces(1 - QV), alpha=0.3, enclosing=True)
for p in [(0, 0, 0), (1, 1, 1)]: s.point(p, **BCC)
for p in [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 0), (1, 0, 1), (0, 1, 1)]: s.point(p, **ZZZ)
s.text((0, 0, 0), 'bcc', size=38, offset=(-30, -40), box=False); s.text((1, 1, 1), 'bcc', size=38, offset=(30, 40), box=False)
s.bound((0, 0, -0.18)); s.bound((1, 1, 1.18))
cv.panel(60 + CW, Y0, CW, RH, img(s, 12, -38), 'Two make the cube', 'Q and its point reflection (glass); cut between the two bcc corners', lh=270)

# (c) the eight pulled apart from the centre, (d) assembled inside the eight cubes
s = Scene()
for sg in S8:
    s.solid([F * sg for F in QF], YEL if np.prod(sg) > 0 else YEL2, shift=0.42 * sg)
s.point((0, 0, 0), **BCC)
cv.panel(60 + 2 * CW, Y0, CW, RH, img(s, 20, 32), 'Eight, pulled apart', 'the mirror images sQ, s in {±1}³, two tones', lh=270)
s = Scene()
for sg in S8:
    s.solid([F * sg for F in QF], YEL if np.prod(sg) > 0 else YEL2)
for m in [(a, b, c) for a in (-1, 0) for b in (-1, 0) for c in (-1, 0)]:
    u = tuple(int(x) % 2 for x in m)
    s.glass(half(m, u, False), alpha=0.12, lw=0.8)
for sg in S8: s.point(sg, **BCC)
cv.panel(60 + 3 * CW, Y0, CW, RH, img(s, 20, 32), 'Eight make the truncated octahedron',
         'the Voronoi cell of bcc (black dots) in its 8 cubes; far halves glass', lh=270)

# (e) second grouping: a box of 4 cubes, its 8 halves pulled apart a little; (f) free diagonals, cubes pulled apart
Y1 = Y0 + RH + 40; CW2 = (W - 120) / 3; RH2 = cv.bottom - Y1
s = Scene(); bc = np.array([1, 1, 0.5])
for m in [(a, b, 0) for a in (0, 1) for b in (0, 1)]:
    u = tuple(int(x) % 2 for x in m)
    for near, col in [(True, YEL), (False, YEL2)]:
        F = half(m, u, near); c = np.vstack(F).mean(0)
        s.solid(F, col, shift=0.22 * (c - bc))
cv.panel(60, Y1, CW2, RH2, img(s, 26, 30), 'A second grouping of eight (Proposition 3)',
         'the box [0,2] × [0,2] × [0,1] of the same tiling: 4 cubes, 8 halves, pulled apart')
s = Scene(); random.seed(7)
for m in [(a, b, c) for a in (0, 1) for b in (0, 1) for c in (0, 1)]:
    u = (random.randint(0, 1), random.randint(0, 1), random.randint(0, 1))
    sh = 0.35 * (np.array(m) - 0.5)
    s.solid(half(m, u, True), YEL, shift=sh); s.glass(half(m, u, False), alpha=0.3, shift=sh)
cv.panel(60 + CW2, Y1, CW2, RH2, img(s, 22, 30), 'Free diagonals (Proposition 2)',
         'each cube cut on any one of its 4 body diagonals; one choice shown, cubes pulled apart')
# (g) the grand cube (Corollary 1): 16 halves fill the cube of edge 2; inner 8 = the truncated octahedron, outer 8 pulled out
YELL = YEL * 0.55 + 0.45
s = Scene(); s.glass(cube_faces((-1, -1, -1), 2), alpha=0.22, enclosing=True)
for sg in S8:
    s.solid([F * sg for F in QF], YEL if np.prod(sg) > 0 else YEL2)
    s.solid([sg - F * sg for F in QF], YELL, shift=0.62 * sg)
    s.point(1.62 * sg, **BCC)
s.point((0, 0, 0), **BCC)
cv.panel(60 + 2 * CW2, Y1, CW2, RH2, img(s, 17, 14), 'Sixteen make the cube of edge 2 (Corollary 1)',
         'inner 8: the truncated octahedron in the cube (glass); outer 8, light, pulled out: eighths of the next ones')
e = cv.save(f'{OUT}/fig1-halfcube.png'); print('figure 1 panels touching their edge:', e); assert not any(e)

# ======================= Figure 2: the lattice ladder =======================
d = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float)
def thalf(i, near):
    M = np.array([d[j] for j in range(4) if j != i]).T
    return [(M @ F.T).T for F in hull_faces(QV if near else 1 - QV)]
inB = lambda p: len({int(round(x)) % 2 for x in p}) == 1
inF = lambda p: all(int(round(x)) % 2 == 0 for x in p) and int(round(sum(p))) % 4 == 0
def lattice_pts(s, pts):
    for p in pts:
        if inF(p): s.point(p, **BCC); s.point(p, **FCC)
        elif inB(p): s.point(p, **BCC)
        else: s.point(p, **ZZZ)

cv = Canvas(2200, 'The lattice ladder Z³ ⊃ bcc ⊃ fcc',
            'One bcc lattice carries both pieces: the octahedron’s heptahedra (yellow) tile with the bcc points as cell centres, '
            'the tetrahedron’s (red) with the bcc points as corners', MARK, GOLD)
Y0 = cv.top; LW = 760; CW = (W - 120 - LW) / 3; RH = (cv.bottom - Y0 - 30) / 2

# left: the three lattices in one frame
s = Scene()
lattice_pts(s, [(a, b, c) for a in range(-2, 3) for b in range(-2, 3) for c in range(-2, 3)])
for F in cube_faces((-2, -2, -2), 4): s.line(np.vstack([F, F[:1]]), col=(0.7, 0.7, 0.7), lw=1.2)
import itertools
TOV = np.array(sorted({p for v in itertools.permutations((1, .5, 0)) for p in itertools.product(*[(x, -x) if x else (0,) for x in v])}), float)
RDV = np.array([tuple(r) for r in np.vstack([2 * np.eye(3), -2 * np.eye(3)])] + [tuple(sg) for sg in S8], float)
for F in hull_faces(TOV): s.line(np.vstack([F, F[:1]]), col=tuple(YEL * 0.85), lw=4.5)
for F in hull_faces(RDV): s.line(np.vstack([F, F[:1]]), col=tuple(RED * 0.9), lw=4.5)
def legend(w, h):
    im, e = render(s, view(16, 28), w, h - 330)
    out = Image.new('RGB', (w, h), 'white'); out.paste(im, (0, 0)); dr = ImageDraw.Draw(out); f = font(38)
    rows = ['Z³, the integer points', 'bcc B: all even or all odd', 'fcc F: even, sum ≡ 0 mod 4']
    y = h - 300
    for k, txt in enumerate(rows):
        cx, cy = 60, y + 24 + k * 90
        if k == 0: dr.ellipse((cx - 7, cy - 7, cx + 7, cy + 7), fill=(158, 158, 158))
        else: dr.ellipse((cx - 13, cy - 13, cx + 13, cy + 13), fill=(20, 20, 25), outline='white', width=3)
        if k == 2: dr.ellipse((cx - 28, cy - 28, cx + 28, cy + 28), outline=tuple(int(c * 204) for c in RED), width=7)
        dr.text((cx + 50, cy), txt, fill=(40, 40, 45), font=f, anchor='lm')
    return out, e
cv.panel(60, Y0, LW, 2 * RH + 30, legend, 'Three lattices in one frame', 'the box [−2, 2]³: Z³ ⊃ B ⊃ F, each of index 4. Yellow: the truncated octahedron, cell of bcc; red: the rhombic dodecahedron, cell of fcc, its corners on bcc points')

X1 = 60 + LW
# O row
s = Scene(); s.solid(QF, YEL); s.glass(hull_faces(1 - QV), alpha=0.3, enclosing=True)
for p in [(a, b, c) for a in (0, 1) for b in (0, 1) for c in (0, 1)]: s.point(p, **(BCC if inB(p) else ZZZ))
cv.panel(X1, Y0, CW, RH, img(s, 12, -38), 'O: two make the cube', 'a cell of Z³; two corners in bcc', lh=330)
s = Scene()
for sg in S8: s.solid([F * sg for F in QF], YEL if np.prod(sg) > 0 else YEL2, shift=0.42 * sg)
cv.panel(X1 + CW, Y0, CW, RH, img(s, 20, 32), 'O: eight, pulled apart', 'round their kept corner', lh=330)
s = Scene()
for sg in S8: s.solid([F * sg for F in QF], YEL if np.prod(sg) > 0 else YEL2)
s.point((0, 0, 0), **BCC)
for p in [tuple(sg) for sg in S8] + [tuple(2 * v) for v in np.vstack([np.eye(3), -np.eye(3)])]: s.point(p, **BCC)
cv.panel(X1 + 2 * CW, Y0, CW, RH, img(s, 20, 32), 'O: eight make the truncated octahedron', 'the Voronoi cell of bcc, with its 14 bcc neighbours', lh=330)
# T row
Y1 = Y0 + RH + 30
s = Scene(); s.solid(thalf(3, True), RED); s.glass(thalf(3, False), alpha=0.3, enclosing=True)
for a in (0, 1):
    for b in (0, 1):
        for c in (0, 1): s.point(a * d[0] + b * d[1] + c * d[2], **BCC)
s.point((0, 0, 0), **FCC)
cv.panel(X1, Y1, CW, RH, img(s, 10, -10), 'T: two make the rhombohedron', 'on d₁, d₂, d₃: a cell of bcc, all 8 corners in bcc', lh=330)
s = Scene()
for i in range(4):
    for near, col in [(True, RED), (False, RED2)]:
        F = thalf(i, near); c = np.vstack(F).mean(0); cR = -d[i] / 2; s.solid(F, col, shift=2.8 * cR + 0.9 * (c - cR))
cv.panel(X1 + CW, Y1, CW, RH, img(s, 72, 40), 'T: eight, pulled apart', 'the 4 rhombohedra R₁ … R₄, each halved', lh=330)
s = Scene()
for i in range(4):
    for near, col in [(True, RED), (False, RED2)]: s.solid(thalf(i, near), col)
for p in [tuple(v) for v in np.vstack([2 * np.eye(3), -2 * np.eye(3)])] + [tuple(sg) for sg in S8]: s.point(p, **BCC)
cv.panel(X1 + 2 * CW, Y1, CW, RH, img(s, 18, 20), 'T: eight make the rhombic dodecahedron', 'the Voronoi cell of fcc; its 14 corners are bcc points', lh=330)
e = cv.save(f'{OUT}/fig2-ladder.png'); print('figure 2 panels touching their edge:', e); assert not any(e)
print('FINAL ok (figures 1 and 2 written)')
