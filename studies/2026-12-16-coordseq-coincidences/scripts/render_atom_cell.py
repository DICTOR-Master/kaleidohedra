"""DICTO 16 Dec 2026: "render the four heptahedra forming the 16 sided solid". The atom cell of cubic diamond (Goldberg's 16-I) as four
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
B = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
O = (Fr(0),) * 3; W = [tuple(Fr(-3, 2) * x for x in b) for b in B]
pieces = []
for i in range(4):
    A3 = [W[j] for j in range(4) if j != i]; pts = set()
    for X in A3: pts.add(tuple(X[k] + (O[k] - X[k]) / 3 for k in range(3)))
    for X, Y in itertools.combinations(A3, 2):
        for t in (Fr(1, 3), Fr(2, 3)): pts.add(tuple(X[k] + t * (Y[k] - X[k]) for k in range(3)))
    pts.add(O); pieces.append(sorted(pts))
vp = [vol(P) for P in pieces]; cell = sorted({p for P in pieces for p in P if p != O})
fc = facets(cell); kinds = sorted(len(Q) for Q in fc.values())
ok = vp == [2, 2, 2, 2] and vol(cell) == 8 and kinds == [3] * 12 + [6] * 4 and all(len(facets(P)) == 7 for P in pieces)
print('pieces volumes', vp, '; cell volume', vol(cell), '; cell faces', kinds, '; each piece 7 faces:', all(len(facets(P)) == 7 for P in pieces))
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
COLS = [hex2rgb(c) for c in ('#cd3e28', '#e8c852', '#3a70cd', '#488e48')]
def scene(t):
    T = []
    for i, P in enumerate(pieces):
        Q = [tuple(p[k] + Fr(t) * B[i][k] for k in range(3)) for p in P]; T += tris_of(Q, COLS[i], 100 * (i + 1))
    return T
fig, axs = plt.subplots(1, 4, figsize=(20, 5.8), dpi=150)
panels = [(scene(0), (62, 18), 'assembled: the 16-faced atom cell,\n4 hexagons + 12 triangles'),
          (scene(0), (242, -18), 'the other side'),
          (scene(Fr(5, 4)), (62, 18), 'pulled apart along the four bonds\n(they meet at the atom)'),
          (tris_of(pieces[0], COLS[0], 100), (100, -8), 'one T-heptahedron, seen from the side:\nhexagon base, 3 cut triangles, 3 inner walls')]
for ax, (T, (az, el), ttl) in zip(axs, panels):
    ax.imshow(np.clip(render3d(T, View(az, el), 900, 900, ring_px=0.01), 0, 1), interpolation='lanczos'); ax.axis('off'); ax.set_title(ttl, fontsize=9.5, loc='left')
fig.suptitle("Goldberg's 16-faced space-filler (16-I), the atom cell of diamond, built from four DICTO T-heptahedra (volume 2 each, 8 in all; exact)", fontsize=11.5)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.93, 0.02, 0.05, 0.12]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUTDIR, 'atom-cell-four-heptahedra.png'), dpi=150, bbox_inches='tight')
print('FINAL ok (exact checks passed; render written)' if ok else 'FINAL FAIL')
