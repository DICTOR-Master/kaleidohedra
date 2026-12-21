# One bottle length (DICTO 21 Dec 2026: "platonic should only ever have one bottle length"): a heptahedra set can be built from
# one bottle size iff every piece edge is a whole multiple of one unit. Piece edges are 1/3 and 2/3 of the cone edges, so every
# cone edge must be a rational multiple of the solid's edge e (a face edge always occurs). For each solid and apex type, a far
# face is buildable with a split if all its cones' edges are rational multiples of e (float screen: ratio within 1e-9 of p/q, q<=24).
import numpy as np, itertools
from fractions import Fraction
exec(open('shared_shapes.py').read().split("SOL = [")[0])
def rational(x):
    f = Fraction(x).limit_denominator(24); return abs(float(f) - x) < 1e-9
SOL = ['tetrahedron', 'cube', 'octahedron', 'dodecahedron', 'icosahedron']; rows = []
for nm in SOL:
    V = verts(nm); F = faces(V); E = sorted({tuple(sorted((a, b))) for f in F for a, b in zip(f[0], f[0][1:] + f[0][:1])})
    e = np.linalg.norm(V[E[0][0]] - V[E[0][1]])
    apexes = [('centre', np.zeros(3))] + [('corner', V[0]), ('edge midpoint', V[list(E[0])].mean(0)), ('face centre', V[F[0][0]].mean(0))]
    for an, A in apexes:
        far = [f for f in F if abs(np.dot(f[1], A - V[f[0][0]])) >= 1e-5]; okf = 0
        for f in far:
            good = [sn for sn, tris in splits(V, f) if all(rational(np.linalg.norm(x - y) / e) for t in tris for x, y in itertools.combinations([A] + list(t), 2))]
            okf += bool(good)
        rows.append((nm, an, okf, len(far))); print(f'{nm:13s} apex {an:14s} far faces buildable with one length: {okf}/{len(far)}', 'ALL' if okf == len(far) else '')
allone = [(r[0], r[1]) for r in rows if r[2] == r[3]]
print('ONE-LENGTH SETS:', allone)
print('FINAL ok' if ('tetrahedron', 'corner') in allone else 'FINAL FAIL: the known one-length set (tetrahedron, corner) not found')
