"""Figure: tied networks, v2 (DICTO 14 Dec: the Platonic solids in their colours; the first draft fig_tied.py is kept).
Tetrahedron red, octahedron yellow, icosahedron blue; the other deltahedra, not Platonic, neutral. Walls as in fig_seams_v2.py (wallstyle.py): seam thick black
with a white edge, lattice continues thin dashed white; drawn key.
Figure: tied networks. Top two rows: the eight convex deltahedra (centre = symmetry centre; coordinates as delta.py), walls grey
where the lattice of points continues, dark red at seams; expected seam counts 0, 0, 0, 10, 18, 21, 24, 30 (delta.py). Then the
pentagonal bipyramid reshaped to whole-number corners (Lean DictoHeptahedra.Lift: all 15 walls continue) and the icosahedron with
its corners coloured by their 6D axis: +-v_k share a colour (k < 6), every face shows three different colours (Lean
faces_distinct). Writes FIG-net-tied.png; FINAL ok only if every count and the colour test pass."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
from PIL import ImageDraw
import netfig_common
from wallstyle import seg, keyed
def draw_walls(V, C, R, lim, size, im):
    W = classify(C); dr = ImageDraw.Draw(im); FV = faces(V)
    for X, Y, sm in sorted(W, key=lambda w: w[2]):
        vis = any((R @ n)[2] > 1e-6 for n, idx in FV if abs(n @ X - n @ V[idx[0]]) < 1e-4 and abs(n @ Y - n @ V[idx[0]]) < 1e-4)
        if not vis: continue
        a = proj(R, lim, np.zeros(3), size, X); b = proj(R, lim, np.zeros(3), size, Y); seg(dr, a[:2], b[:2], sm)
    return W
COLOURS = {'tetrahedron': (205, 62, 40), 'octahedron': (232, 200, 82), 'icosahedron': (58, 112, 205)}
exec(open('delta.py').read().split("for name,P in S.items():")[0])      # the eight deltahedra S (name -> corners)
expect = {'tetrahedron': 0, 'triangular bipyramid': 0, 'octahedron': 0, 'pentagonal bipyramid': 10, 'snub disphenoid': 18,
          'triaugmented triangular prism': 21, 'gyroelongated square bipyramid': 24, 'icosahedron': 30}
ok = True; cells = []
def panel(V, C, lab, sub, d=(0.80, 0.35, 0.45), col=(236, 232, 222)):
    R = view(d); size = 900; lim = 1.12 * np.abs((V @ R.T)[:, :2]).max()
    im = render([(V, np.array(col) / 255)], R, lim, np.zeros(3), size=size)
    W = draw_walls(V, C, R, lim, size, im); return im, W, R, lim
for name, P in S.items():
    V = np.array(P, float); V -= V.mean(0); C = [[V[i] for i in f] for f in ConvexHull(V).simplices]
    im, W, _, _ = panel(V, C, name, '', (0.45, 0.30, 0.84) if 'pentagonal' in name else (0.80, 0.35, 0.45), COLOURS.get(name, (214, 210, 200)))
    ns = sum(s for *_, s in W); good = ns == expect[name]; ok &= good; print(name, len(W), ns, 'ok' if good else 'FAIL')
    short = {'triaugmented triangular prism': 'triaugm. triangular prism', 'gyroelongated square bipyramid': 'gyroelong. sq. bipyramid'}
    cells.append((im, short.get(name, name), '%d walls, %d seams' % (len(W), ns)))
E5 = np.array([(1, 0, 0), (1, 1, 0), (0, 1, 0), (-1, 0, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], float)
C = [[E5[i] for i in f] for f in ConvexHull(E5).simplices]
im, W, _, _ = panel(E5, C, '', '', (0.22, 0.18, 0.96)); ns = sum(s for *_, s in W); ok &= (len(W) == 15 and ns == 0)
print('reshaped pentagonal bipyramid', len(W), ns)
cells.append((im, 'pent. bipyramid, reshaped', 'whole-number corners:\n15 walls, 0 seams'))
# the icosahedron, corners coloured by 6D axis
AX = [(214, 96, 70), (245, 245, 245), (90, 160, 90), (240, 190, 60), (150, 90, 170), (90, 210, 220)]   # no blue: the body is blue
V = jitter(PHI); vk = np.array([(0, 1, PHI), (0, -1, PHI), (1, PHI, 0), (-1, PHI, 0), (PHI, 0, 1), (PHI, 0, -1)])
axis = [int(np.argmin([min(np.linalg.norm(p - q), np.linalg.norm(p + q)) for q in vk])) for p in V]
F = ico_faces(); ok &= all(len({axis[i] for i in f}) == 3 for f in F)
R = view((0.62, 0.38, 0.69)); size = 900; lim = 1.15 * np.abs((V @ R.T)[:, :2]).max()
im = render([(V, np.array(COLOURS['icosahedron']) / 255)], R, lim, np.zeros(3), size=size); dr = ImageDraw.Draw(im)
for p, a in zip(V, axis):
    if (R @ p)[2] < 0: continue
    x, y, _ = proj(R, lim, np.zeros(3), size, p); dr.ellipse([x - 26, y - 26, x + 26, y + 26], fill=AX[a], outline=(40, 40, 40), width=3)
cells.append((im, 'icosahedron, lifted to 6D', 'corner colour = 6D axis (±v_k)\nevery face: three axes'))
sheet(cells, 5, 'Tied networks: what makes the lattice continue', out=OUT, cell=320,
      note='Not the triangles but whole-number corner relations decide; the icosahedron ties only in 6D')
keyed(OUT, 320)
print('FINAL ok' if ok else 'FAIL')
