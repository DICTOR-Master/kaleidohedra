"""Figure: families inside a sector (Lean DictoHeptahedra.Families: a convex union of two or more pieces is a union of whole cells).
In the cut cube grid (frame taken as the unit cube; every sector is a linear image): convex unions (the piece, the cell, a 1x1x2
box) and non-convex ones (two heptahedra; a cell and one more heptahedron), the convex hull shown as glass. Check: a union is
convex iff its volume equals the volume of its hull. Writes FIG-net-families.png; FINAL ok only if every case is as labelled."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
def Hn(n): return H0 + np.array(n, float)
def Wn(n): return W0 + np.array(n, float)
cases = [('the heptahedron', [Hn((0, 0, 0))], True), ('heptahedron + window = cell', [Hn((0, 0, 0)), Wn((0, 0, 0))], True),
         ('two cells: a box', [Hn((0, 0, 0)), Wn((0, 0, 0)), Hn((1, 0, 0)), Wn((1, 0, 0))], True),
         ('two heptahedra', [Hn((0, 0, 0)), Hn((1, 0, 0))], False),
         ('a cell + a heptahedron', [Hn((0, 0, 0)), Wn((0, 0, 0)), Hn((0, 1, 0))], False),
         ('heptahedron + next window', [Hn((0, 0, 0)), Wn((1, 0, 0))], False)]
ok = True; cells = []
R = view((0.75, -0.45, 0.50))
for lab, ps, conv in cases:
    allv = np.vstack(ps); hull = ConvexHull(allv); vol = sum(ConvexHull(p).volume for p in ps)
    is_conv = abs(vol - hull.volume) < 1e-9; ok &= is_conv == conv
    print(lab, 'union', vol, 'hull', round(hull.volume, 6), 'convex' if is_conv else 'not convex', 'ok' if is_conv == conv else 'FAIL')
    items = [(p, TAN if any(np.allclose(np.sort(p - np.floor(p.min(0)), 0), np.sort(H0, 0)) for _ in [0]) else SLATE) for p in ps]
    c = allv.mean(0); lim = 1.25 * max(np.abs((allv - c) @ R.T)[:, :2].max(), 1.2)
    im = render(items, R, lim, c, glass=None if conv else allv[hull.vertices], size=800)
    cells.append((im, lab, 'convex' if conv else 'not convex: hull (glass) larger'))
sheet(cells, 3, 'Families inside a sector: the piece, or whole cells', out=OUT, cell=380,
      note='heptahedra tan, windows slate; top row convex, bottom row not (Lean: a convex union of two or more pieces is made of whole cells)')
print('FINAL ok' if ok else 'FAIL')
