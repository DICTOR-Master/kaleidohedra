"""Figure: the seams, v2 (DICTO 14 Dec: the Platonic solids in their colours; the first draft fig_seams.py is kept). Faces in the
agreed colours (dodecahedron violet, icosahedron blue, cube green, tetrahedron red, octahedron yellow); the jitterbug shapes, not
Platonic, neutral. Walls: thin white where the lattice continues, thick near-black at seams (red would clash with the tetrahedron).
Figure: the seams. Each parent drawn with its cone walls on the surface (a wall meets the surface in an edge or a line
from a face centre to a corner): grey where the lattice of points continues across the wall, dark red where it is a seam.
Parents: tetrahedron, octahedron, cube (face centre cones), icosahedron, dodecahedron (face centre cones), and the jitterbug
at t = 1 and t = 1.3. Classification by the whole-number test Z' = iX + jY + kZ (as seams_exact.py; the Lean module
DictoHeptahedra.Seams proves one wall of each kind). Checks: wall counts T 6, O 12, C 36, I 30, D 90, jitterbug 30; seam
counts T 0, O 0, C 12, I 30, D 90, t = 1: 0, t = 1.3: 30. Writes FIG-net-seams.png; FINAL ok only if every count matches."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
from PIL import ImageDraw
s3 = 3 ** 0.5; P = PHI
T = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float)
O = np.array([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], float)
Cb = np.array(list(itertools.product((-1, 1), repeat=3)), float)
I = jitter(P)
Dd = np.array(list(itertools.product((-1, 1), repeat=3)) + [q for a in (1, -1) for b in (1, -1) for q in ((0, a / P, b * P), (a / P, b * P, 0), (b * P, 0, a / P))], float)
F20 = ico_faces()
def jcones(t): V = jitter(t); return V, [[V[i] for i in f] for f in F20]
cases = [('tetrahedron', T, cones(T, 1), 6, 0), ('octahedron', O, cones(O, 1), 12, 0), ('cube', Cb, cones(Cb, 1), 36, 12),
         ('icosahedron', I, cones(I, 1), 30, 30), ('dodecahedron', Dd, cones(Dd, 1), 90, 90)]
for t, lab in ((1.0, 'jitterbug t = 1 (cuboctahedron)'), (1.3, 'jitterbug t = 1.3')):
    V, C = jcones(t); cases.append((lab, V, C, 30, 0 if t == 1 else 30))
COLOURS = {'dodecahedron': (138, 92, 196), 'icosahedron': (58, 112, 205), 'cube': (72, 142, 72), 'tetrahedron': (205, 62, 40), 'octahedron': (232, 200, 82)}
ok = True; cells = []
for name, V, C, nw, ns in cases:
    W = classify(C); seams = sum(s for *_, s in W)
    good = len(W) == nw and seams == ns; ok &= good
    print(name, 'walls', len(W), 'seams', seams, 'ok' if good else 'FAIL')
    R = view((0.62, 0.38, 0.69)); size = 900
    lim = 1.12 * np.abs((V @ R.T)[:, :2]).max()
    im = render([(V, np.array(COLOURS.get(name, (214, 210, 200))) / 255)], R, lim, np.zeros(3), size=size)
    dr = ImageDraw.Draw(im); FV = faces(V)
    for X, Y, sm in sorted(W, key=lambda w: w[2]):
        vis = any((R @ n)[2] > 1e-6 for n, idx in FV if abs(n @ X - n @ V[idx[0]]) < 1e-4 and abs(n @ Y - n @ V[idx[0]]) < 1e-4)
        if not vis: continue                                    # only lines on faces turned to the viewer
        a = proj(R, lim, np.zeros(3), size, X); b = proj(R, lim, np.zeros(3), size, Y)
        dr.line([a[:2], b[:2]], fill=(28, 28, 28) if sm else (255, 255, 255), width=9 if sm else 5)
    cells.append((im, name, '%d walls, %d seams' % (len(W), seams)))
sheet(cells, 4, 'Seams: where the lattice of points breaks across a wall', out=OUT, cell=340,
      note='white: the lattice continues (whole-number test); black: seam; cube and dodecahedron faces are coned from their centres')
print('FINAL ok' if ok else 'FAIL')
