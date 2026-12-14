"""Figure 6 of #136 v3 (DICTO 15 Dec 2026: "build figure 6"): the golden rhombohedra of the icosahedral network (Theorem 5).
(a) the first cube of one cone, a prolate golden rhombohedron: the heptahedron (tan) solid, the window as glass;
(b) one wall: the first cubes of the two cones (tan, slate) and, as glass, the oblate golden rhombohedron spanned by a shared corner
and the two far corners; (c) the twenty first cubes round the centre, one in slate. Checks (as the Lean theorems golden_rhombohedron,
wall_rhombohedron, first_cubes_meet, central_face_nbr): every first cube has |det| = (8/27)(3 + sqrt5), every wall rhombohedron
(8/27)(1 + sqrt5); 30 walls; the 60 central rhombi pair off in 30 shared pairs, leaving 60 outer rhombi. This script only draws;
the facts are proved in Lean. Writes the PNG given; FINAL ok only if every check passes."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
V = jitter(PHI); F = ico_faces(); ok = True
VP, VO = (8 / 27) * (3 + 5 ** .5), (8 / 27) * (1 + 5 ** .5)
E3 = np.array(list(itertools.product((0, 1), repeat=3)), float)
def box(rows): return E3 @ np.array(rows)                        # parallelepiped on three edge vectors (rows) at the centre
def A(f): return (2 / 3) * np.array([V[i] for i in f]).T
cubes = [box(A(f).T) for f in F]
for f, P in zip(F, cubes): ok &= all(any(np.allclose(P[k], (2 / 3) * V[i]) for k in range(8)) for i in f)
for f in F: ok &= abs(abs(np.linalg.det(A(f))) - VP) < 1e-9
walls = [(f, g) for f, g in itertools.combinations(F, 2) if len(set(f) & set(g)) == 2]; ok &= len(walls) == 30
for f, g in walls:
    a = sorted(set(f) & set(g))[0]; (c,) = set(f) - set(g); (d,) = set(g) - set(f)
    ok &= abs(abs(np.linalg.det((2 / 3) * np.array([V[a], V[c], V[d]]))) - VO) < 1e-9
key = lambda P: frozenset(tuple(np.round(p, 7)) for p in P)
central = {}
for k, f in enumerate(F):
    for i, j in itertools.combinations(range(3), 2):
        M = A(f); rh = [np.zeros(3), M[:, i], M[:, j], M[:, i] + M[:, j]]; central.setdefault(key(rh), []).append(k)
pairs = sum(1 for v in central.values() if len(v) == 2); ok &= pairs == 30 and all(len(v) == 2 for v in central.values())
print('first cubes', len(cubes), 'walls', len(walls), 'central rhombi', 2 * pairs, 'in', pairs, 'pairs; outer', 20 * 3)
cells = []
# (a) one cell and one of its pieces
f0 = F[0]; M0 = A(f0); _c = cubes[0].mean(0); R = view(tuple(-_c / np.linalg.norm(_c) + np.array([0.3, 0.25, 0.1])))   # from the heptahedron's side (the centre)
H = H0 @ M0.T; lim = 1.15 * np.abs((cubes[0] - cubes[0].mean(0)) @ R.T)[:, :2].max()
cells.append((render([(H, TAN)], R, lim, cubes[0].mean(0), glass=W0 @ M0.T, size=900), '(a) a cell: prolate rhombohedron',
              'two pieces cut through its centre: the heptahedron\n(tan) and the window (glass)'))
# (b) one wall
f, g = walls[0]; a = sorted(set(f) & set(g))[0]; (c,) = set(f) - set(g); (d,) = set(g) - set(f)
cf, cg = box(A(f).T), box(A(g).T); ob = box((2 / 3) * np.array([V[a], V[c], V[d]]))
allp = np.vstack([cf, cg, ob]); ctr = allp.mean(0); Rb = view(tuple(ctr / np.linalg.norm(ctr) + np.array([0.25, -0.2, 0.1])))
limb = 1.1 * np.abs((allp - ctr) @ Rb.T)[:, :2].max()
cells.append((render([(cf, TAN), (cg, SLATE)], Rb, limb, ctr, glass=ob, size=900), '(b) a wall: the oblate rhombohedron',
              'first cubes of two cones (tan, slate); glass: on a\nshared corner and the two far corners'))
# (c) the twenty first cubes
Rc = view((0.62, 0.38, 0.69)); allc = np.vstack(cubes); limc = 1.05 * np.abs(allc @ Rc.T)[:, :2].max()
items = [(P, SLATE if k == 0 else TAN) for k, P in enumerate(cubes)]
cells.append((render(items, Rc, limc, np.zeros(3), size=900), '(c) the twenty first cubes',
              'central rhombi shared in pairs, sixty outer:\nas in the rhombic hexecontahedron'))
sheet(cells, 3, 'The golden rhombohedra of the icosahedral network', out=OUT, cell=440,
      note='prolate in the cones, oblate across the walls: the two rhombohedra of Ammann\'s three-dimensional Penrose tiling')
print('FINAL ok' if ok else 'FAIL')
