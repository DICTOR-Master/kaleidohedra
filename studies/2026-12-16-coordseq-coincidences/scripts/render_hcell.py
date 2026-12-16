"""DICTO 16 Dec 2026 (decision 2 yes, after "render the four heptahedra forming the 16 sided solid"): the h atom cell as three heptahedra. The atom cell of cubic diamond (Goldberg's 16-I) as four
DICTO T-heptahedra (cell_from_T.py, exact): the regular tetrahedron round the atom, split from the centre into four pyramids, each with its
three outer corners cut at a third (apex at the atom kept). Panels: the assembled cell (two sides), pulled apart along the four bonds,
one heptahedron alone. Checks (Fractions): the four pieces' volumes 2 each, sum 8 = the cell; the union's hull has 16 faces
(12 triangles, 4 hexagons). Renderer of the heptahedron-rings study. With Claude (Anthropic).
Usage: LOGO=<logo.png> python3 render_atom_cell.py OUTDIR"""
import itertools, os, sys
from fractions import Fraction as Fr
OUTDIR = os.path.abspath(sys.argv[1]); HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(os.path.join(HERE, '../../2026-12-11-heptahedron-rings/scripts'))
sys.argv = [sys.argv[0], OUTDIR]
exec(open('render_tet_star.py').read().split('TO = sorted')[0])
T4 = [(Fr(1), Fr(1), Fr(1)), (Fr(1), Fr(-1), Fr(-1)), (Fr(-1), Fr(1), Fr(-1)), (Fr(-1), Fr(-1), Fr(1))]   # regular tetrahedron
N = T4[0]; A3 = T4[1:]; O = tuple(sum(a[k] for a in A3) / 3 for k in range(3))     # apex N; O = centre of the opposite face
def lerp(X, Y, t): return tuple(X[k] + t * (Y[k] - X[k]) for k in range(3))
pieces, B = [], []
for i in range(3):
    Fc = [A3[i], A3[(i + 1) % 3], N]; pts = {O}
    for X in Fc:
        pts.add(lerp(X, O, Fr(1, 3)))
        for Y in Fc:
            if Y != X: pts.add(lerp(X, Y, Fr(1, 3)))
    pieces.append(sorted(pts)); g = tuple(sum(p[k] for p in Fc) / 3 - O[k] for k in range(3)); B.append(g)
vp = [vol(P) for P in pieces]; cell = sorted({p for P in pieces for p in P})
cell = [p for p in cell if any(p in Q for Q in facets(cell).values())]
fc = facets(cell); kinds = sorted(len(Q) for Q in fc.values())
ok = len(set(vp)) == 1 and vol(cell) == sum(vp) and kinds == [3] * 7 + [6] * 3 + [9] and all(len(facets(P)) == 7 for P in pieces) and len(cell) == 15
print('pieces volumes', vp, '; solid volume', vol(cell), '; faces', kinds, '; corners', len(cell), '; each piece 7 faces:', all(len(facets(P)) == 7 for P in pieces))
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
COLS = [hex2rgb(c) for c in ('#cd3e28', '#e8c852', '#3a70cd')]
def scene(t):
    T = []
    for i, P in enumerate(pieces):
        Q = [tuple(p[k] + Fr(t) * B[i][k] for k in range(3)) for p in P]; T += tris_of(Q, COLS[i], 100 * (i + 1))
    return T
fig, axs = plt.subplots(1, 4, figsize=(20, 5.8), dpi=150)
panels = [(scene(0), (200, -12), 'assembled: the 11-faced atom cell of an h atom,\n3 hexagons + 7 triangles + 1 nine-gon'),
          (scene(0), (225, -42), 'from below: the nine-gon, one third\nfrom each piece'),
          (scene(Fr(3, 2)), (200, -12), 'pulled apart: the three pieces meet\nat the centre of the nine-gon'),
          (tris_of(pieces[0], COLS[0], 100), (100, 10), 'one heptahedron of the bipyramid:\nhexagon, 3 cut triangles, 3 inner walls')]
for ax, (T, (az, el), ttl) in zip(axs, panels):
    ax.imshow(np.clip(render3d(T, View(az, el), 900, 900, ring_px=0.01), 0, 1), interpolation='lanczos'); ax.axis('off'); ax.set_title(ttl, fontsize=9.5, loc='left')
fig.suptitle("The atom cell of an h atom (lonsdaleite) = the three-heptahedra solid (#131 Theorem 2; scale 3/2): a regular tetrahedron cut from the centre of one face into three heptahedra (exact)", fontsize=11.5)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.93, 0.02, 0.05, 0.12]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUTDIR, 'atom-cell-h-three-heptahedra.png'), dpi=150, bbox_inches='tight')
print('FINAL ok (exact checks passed; render written)' if ok else 'FINAL FAIL')
