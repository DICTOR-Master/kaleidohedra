"""DICTO 16 Dec 2026 (decision 1 yes: renders of the 13- and 14-faced cells; built as cells_from_corners.py). Earlier: (decision 2 yes, after "render the four heptahedra forming the 16 sided solid"): the h atom cell as three heptahedra. The atom cell of cubic diamond (Goldberg's 16-I) as four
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
T4 = [(Fr(1), Fr(1), Fr(1)), (Fr(1), Fr(-1), Fr(-1)), (Fr(-1), Fr(1), Fr(-1)), (Fr(-1), Fr(-1), Fr(1))]
N, A3 = T4[0], T4[1:]
C = tuple(sum(p[k] for p in T4) / 4 for k in range(3)); O = tuple(sum(p[k] for p in A3) / 3 for k in range(3))
def lerp(X, Y, t): return tuple(X[k] + t * (Y[k] - X[k]) for k in range(3))
TN = {('C', 'c'): Fr(1, 3), ('C', 'h'): Fr(4, 9), ('O', 'c'): Fr(1, 4), ('O', 'h'): Fr(1, 3)}
def build(cone, top):                     # as cells_from_corners.py
    X = C if cone == 'C' else O
    faces = [tuple(p for p in T4 if p != q) for q in T4] if cone == 'C' else [(A3[i], A3[(i + 1) % 3], N) for i in range(3)]
    out = []
    for Fc in faces:
        pts = {X}
        for Y in Fc:
            for Z in Fc:
                if Z != Y: pts.add(lerp(Y, Z, Fr(1, 3)))
            pts.add(lerp(Y, X, TN[(cone, top)] if Y == N else Fr(1, 3)))
        out.append((sorted(pts), tuple(sum(p[k] for p in Fc) / 3 - X[k] for k in range(3))))
    return out
PYR = sorted({lerp(N, A, Fr(1, 3)) for A in A3} | {lerp(N, C, Fr(1, 3))})      # the small pyramid on the N corner
def kinds(P): return sorted(len(Q) for Q in facets(sorted({p for p in P if any(p in Q for Q in facets(P).values())})).values())
c14 = sorted({p for P, _ in build('C', 'h') for p in P}); c13 = sorted({p for P, _ in build('O', 'c') for p in P})
c16 = sorted({p for P, _ in build('C', 'c') for p in P}); c11 = sorted({p for P, _ in build('O', 'h') for p in P})
vpyr = vol(PYR)
ok = (kinds(c14) == [3] * 10 + [6] * 4 and kinds(c13) == [3] * 9 + [6] * 3 + [9] and vol(c16) - vol(c14) == vpyr and vol(c13) - vol(c11) == vpyr
      and all(len(facets(P)) == 7 for P, _ in build('C', 'h') + build('O', 'c')))
print('14 faces', kinds(c14), '; 13 faces', kinds(c13), '; pyramid volume', vpyr, '; 16-I - 14 =', vol(c16) - vol(c14), '; 13 - 11 =', vol(c13) - vol(c11))
exec(open('render_sf_rings.py').read().split("# ---- render (z-buffer of hexoct-ring-build/build.py) ----")[1].split('GOLD, SIDE, YC')[0])
CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')
exec(open('render_tet_star.py').read().split("CORE, ARM = hex2rgb('#7fa6cf'), hex2rgb('#d9a521')")[1].split('fig, axs')[0])
COLS = [hex2rgb(c) for c in ('#cd3e28', '#e8c852', '#3a70cd', '#488e48')]; GREY = hex2rgb('#9a9a9a')
UP = (Fr(1), Fr(1), Fr(1))
_z = np.ones(3) / 3**.5; _x = np.array([1, -1, 0]) / 2**.5; _y = np.cross(_z, _x); ROT = np.array([_x, _y, _z])   # the axis C->N vertical
def upright(T): return [([ROT @ v for v in tri], a, b, col, ROT @ nn) for tri, a, b, col, nn in T]
def scene(pcs, t, pyr_lift=None):
    T = []
    for i, (P, d) in enumerate(pcs):
        Q = [tuple(p[k] + Fr(t) * d[k] for k in range(3)) for p in P]; T += tris_of(Q, COLS[i], 100 * (i + 1))
    if pyr_lift is not None:
        T += tris_of([tuple(p[k] + pyr_lift * UP[k] for k in range(3)) for p in PYR], GREY, 900)
    return upright(T)
fig, axs = plt.subplots(2, 3, figsize=(16, 11), dpi=150)
rows = [(build('C', 'h'), '14 faces (10 triangles, 4 hexagons): cut from the centre into four heptahedra, the top corner cut flat',
         'the 16-faced cell minus the small pyramid (grey) on the top corner'),
        (build('O', 'c'), '13 faces (9 triangles, 3 hexagons, a nine-gon): cut from the centre of the bottom face into three heptahedra, the top corner cut as in c',
         'the 11-faced cell (top cut flat) plus the small pyramid (grey)')]
for r, (pcs, t1, t3) in enumerate(rows):
    base = pcs if r == 0 else build('O', 'h')
    panels = [(scene(pcs, 0), (20, 18), 'assembled (top corner up)'), (scene(pcs, Fr(3, 2)), (20, 18), 'pulled apart'),
              (scene(base, 0, pyr_lift=Fr(1, 2)), (20, 18), t3)]
    for c_, (T, (az, el), ttl) in enumerate(panels):
        ax = axs[r, c_]; ax.imshow(np.clip(render3d(T, View(az, el), 900, 900, ring_px=0.01), 0, 1), interpolation='lanczos'); ax.axis('off')
        ax.set_title(ttl, fontsize=9.5, loc='left')
    axs[r, 0].text(0, 1.12, t1, transform=axs[r, 0].transAxes, fontsize=10.5, weight='bold')
fig.suptitle('The two mixed atom cells of tetrahedral stackings, each a union of heptahedra (exact)', fontsize=12)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.92, 0.02, 0.06, 0.06]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUTDIR, 'atom-cells-13-14-heptahedra.png'), dpi=150, bbox_inches='tight')
print('FINAL ok (exact checks passed; render written)' if ok else 'FINAL FAIL')
