# Part II figure: Goldberg's sixteen-faced space-filler (1977 §7, p. 105). A regular tetrahedron with its corners cut at one third
# of the edge, each corner replaced by a tetrahedron on the same triangle whose height is rho times the removed one's. (a) As printed,
# rho = 1/3: Dehn invariant not zero (Proposition 4), so it does not fill space. (b) Corrected, rho = 1/4: the Voronoi cell of the
# diamond structure (triakis truncated tetrahedron). (c) The corrected cell with its four neighbours across the hexagons (point
# reflections in the hexagon centres), pulled apart. Exact checks: rho = 1/4 gives exactly the cell CELL16 of hexahedra.py; both
# solids have 16 faces; volumes 8 and 73/9; at rho = 1/3 the dihedral angles include arccos(-5/17), arccos(-11 sqrt17/51) and
# arccos(1/3) (the angles T1, T2, T3 of Proposition 4); the five cells of (c) have disjoint interiors. With Claude (Anthropic).
# Usage: figs_part2_16faced.py OUT.png
import sys
from figs_part2_common import *
import sympy as sp
OUT = sys.argv[1]
NN = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
T = [tuple(Fr(-3, 2) * x for x in n) for n in NN]                 # the tetrahedron x.n <= 3/2 (n in NN)
def solid(rho):
    pts = [add(T[i], scl(Fr(1, 3), sub(T[j], T[i]))) for i in range(4) for j in range(4) if i != j]
    pts += [scl(1 - (1 - Fr(rho)) * Fr(4, 9), v) for v in T]      # the cap apexes on the axes
    return hullP(pts)
P3, P4 = solid(Fr(1, 3)), solid(Fr(1, 4))
cell = set(from_halfspaces([(Fv(n), F(c)) for n, c in H6.CELL16]))
ok = set(P4.pts) == cell and len(P3.faces) == 16 and len(P4.faces) == 16 and P4.vol == 8 and P3.vol == Fr(73, 9)
coss = set()
for f, g in itertools.combinations(P3.faces, 2):
    if len(set(f['verts']) & set(g['verts'])) >= 2:
        n1, n2 = [sp.Matrix([sp.Rational(x.numerator, x.denominator) for x in h['n']]) for h in (f, g)]
        coss.add(sp.nsimplify(sp.simplify(-n1.dot(n2) / (n1.norm() * n2.norm()))))
want = {sp.Rational(-5, 17), -11 * sp.sqrt(17) / 51, sp.Rational(1, 3)}
ok &= want <= coss
print('rho 1/4 = diamond cell:', set(P4.pts) == cell, '; faces', len(P3.faces), len(P4.faces), '; volumes', P3.vol, P4.vol, '; dihedral cosines at 1/3:', coss)
nbr = [mapP(Aff([[-1, 0, 0], [0, -1, 0], [0, 0, -1]], n), P4) for n in NN]     # point reflection in the hexagon centre n/2
ok &= pairwise_disjoint([P4] + nbr)
R = view((0.8, -0.5, 0.45)); V3, V4 = npts(P3), npts(P4)
lim = max(np.abs(V3 @ R.T)[:, :2].max(), np.abs(V4 @ R.T)[:, :2].max()) * 1.15
cells = [(render([(V3, PAL[3])], R, lim, np.zeros(3)), '(a) as printed: cap height 1/3',
          '16 faces, volume 73/9; Dehn invariant ≠ 0:\ndoes not fill space (Proposition 4)'),
         (render([(V4, PAL[1])], R, lim, np.zeros(3)), '(b) corrected: cap height 1/4',
          '16 faces, volume 8: the Voronoi cell of the\ndiamond structure (triakis truncated tetrahedron)')]
Vs = [V4] + [npts(q) for q in nbr]; ex = explode(Vs, 0.22, np.zeros(3))
cells.append((panel([(v, PAL[1] if i == 0 else PAL[8]) for i, v in enumerate(ex)], R, center=np.zeros(3), pad=1.04),
              '(c) the corrected cell and its four', 'neighbours across the hexagons, pulled apart'))
sheet(cells, 3, "Goldberg's sixteen-faced space-filler (1977, §7): cap height 1/3 as printed, 1/4 corrected", cell=420, out=OUT, titlesz=21)
print('FINAL ok' if ok else 'FINAL FAIL')
