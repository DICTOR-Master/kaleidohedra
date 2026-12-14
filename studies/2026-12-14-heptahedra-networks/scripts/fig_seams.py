"""Figure: the seams. Each parent drawn with its cone walls on the surface (a wall meets the surface in an edge or a line
from a face centre to a corner): grey where the lattice of points continues across the wall, dark red where it is a seam.
Parents: tetrahedron, octahedron, cube (face centre cones), icosahedron, dodecahedron (face centre cones), and the jitterbug
at t = 1 and t = 1.3. Classification by the whole-number test Z' = iX + jY + kZ (as seams_exact.py; the Lean module
DictoHeptahedra.Seams proves one wall of each kind). Checks: wall counts T 6, O 12, C 36, I 30, D 90, jitterbug 30; seam
counts T 0, O 0, C 12, I 30, D 90, t = 1: 0, t = 1.3: 30. Writes FIG-net-seams.png; FINAL ok only if every count matches."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
from PIL import ImageDraw
def hullfaces(V):
    return [idx for n, idx in faces(V)]
def cones(V, split):
    """triangular cones as corner triples: faces that are triangles as they are; other faces split from their centre (split='centre')
    or, for the jitterbug, the given triples"""
    out = []
    for idx in hullfaces(V):
        if len(idx) == 3: out.append([V[i] for i in idx])
        else:
            c = V[idx].mean(0)
            for a in range(len(idx)): out.append([c, V[idx[a]], V[idx[(a + 1) % len(idx)]]])
    return out
def classify(C):
    """walls between cones sharing two corners; returns list of (p, q, seam?)"""
    key = lambda p: tuple(np.round(p, 7)); walls = []
    for A, B in itertools.combinations(C, 2):
        ka = {key(p): p for p in A}; kb = {key(p): p for p in B}; sh = set(ka) & set(kb)
        if len(sh) != 2: continue
        X, Y = [ka[k] for k in sh]; Z = [p for k, p in ka.items() if k not in sh][0]; Z2 = [p for k, p in kb.items() if k not in sh][0]
        c = np.linalg.solve(np.array([X, Y, Z]).T, Z2)
        walls.append((X, Y, not np.allclose(c, np.round(c), atol=1e-9)))
    return walls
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
ok = True; cells = []
for name, V, C, nw, ns in cases:
    W = classify(C); seams = sum(s for *_, s in W)
    good = len(W) == nw and seams == ns; ok &= good
    print(name, 'walls', len(W), 'seams', seams, 'ok' if good else 'FAIL')
    R = view((0.62, 0.38, 0.69)); size = 900
    lim = 1.12 * np.abs((V @ R.T)[:, :2]).max()
    im = render([(V, np.array([236, 232, 222]) / 255)], R, lim, np.zeros(3), size=size)
    dr = ImageDraw.Draw(im); FV = faces(V)
    for X, Y, sm in sorted(W, key=lambda w: w[2]):
        vis = any((R @ n)[2] > 1e-6 for n, idx in FV if abs(n @ X - n @ V[idx[0]]) < 1e-4 and abs(n @ Y - n @ V[idx[0]]) < 1e-4)
        if not vis: continue                                    # only lines on faces turned to the viewer
        a = proj(R, lim, np.zeros(3), size, X); b = proj(R, lim, np.zeros(3), size, Y)
        dr.line([a[:2], b[:2]], fill=SEAM if sm else CONT, width=9 if sm else 5)
    cells.append((im, name, '%d walls, %d seams' % (len(W), seams)))
sheet(cells, 4, 'Seams: where the lattice of points breaks across a wall', out=OUT, cell=340,
      note='grey: the lattice continues (whole-number test); dark red: seam; cube and dodecahedron faces are coned from their centres')
print('FINAL ok' if ok else 'FAIL')
