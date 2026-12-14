"""Figure: the twin lattice. Fuller's jitterbug at t = 1 (cuboctahedron, squares split by Fuller's diagonals), t = 1.3 and
t = phi (icosahedron), each with its 20 cones filled to the first layer (n = 0) (heptahedra tan, windows slate). Top row assembled; bottom row
the 20 sectors pulled apart along their axes. Checks (netfig_common): every piece has volume det/2 of its frame; the same 20
triples are the faces at every t (convex position checked). Writes FIG-net-twin.png; FINAL ok only if all checks pass."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
F = ico_faces(); ok = True
cells = []
for row in ('assembled', 'apart'):
    for t, lab in ((1.0, 't = 1: cuboctahedron'), (1.3, 't = 1.3'), (PHI, 't = φ: icosahedron')):
        V = jitter(t); O = np.zeros(3); items = []
        for f in F:
            n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]); n /= np.linalg.norm(n)
            ok &= all(n @ (V[j] - V[f[0]]) <= 1e-9 for j in range(12))     # every triple is a supporting face (convex)
            ax = V[list(f)].mean(0); sh = 0.45 * ax / np.linalg.norm(ax) if row == 'apart' else 0
            for P, kind in cone_pieces(O, *V[list(f)], 0):
                items.append((P + sh, TAN if kind == 'H' else SLATE))
        R = view((0.62, 0.38, 0.69))
        allv = np.vstack([P for P, _ in items]); lim = 1.06 * np.abs((allv @ R.T)[:, :2]).max()
        im = render(items, R, lim, np.zeros(3), size=900)
        cells.append((im, lab if row == 'assembled' else '', 'first layer: one heptahedron and one window per sector' if row == 'assembled' else 'sectors pulled apart'))
sheet(cells, 3, 'One network, two lattices: the jitterbug carries the cuboctahedral network to the icosahedral', out=OUT,
      note='heptahedra tan, windows slate; the same 40 pieces at every stage, carried piece to piece by the movement')
print('FINAL ok' if ok else 'FAIL')
