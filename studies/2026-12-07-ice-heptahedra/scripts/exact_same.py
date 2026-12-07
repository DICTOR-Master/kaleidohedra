# EXACT: DICTO's three-heptahedra solid (study 2026-12-03-three-piece-solid, canonical construction) is similar to the oxygen Voronoi
# cell of ideal hexagonal ice / lonsdaleite. With Claude (Anthropic). sympy; floats only to find the corner correspondence.
import itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull, HalfspaceIntersection
r2, r3 = sp.sqrt(2), sp.sqrt(3)
# (1) the three-piece solid: bipyramid of edge 1, centre O, apex N; the three #126 pieces on the faces round N
A = [sp.Matrix([sp.cos(t) / r3, sp.sin(t) / r3, 0]).applyfunc(sp.nsimplify) for t in (0, 2 * sp.pi / 3, 4 * sp.pi / 3)]
N = sp.Matrix([0, 0, sp.sqrt(sp.Rational(2, 3))]); O = sp.zeros(3, 1)
def piece(O, F):
    pts = [O]
    for i, X in enumerate(F):
        for Y in [O] + [F[j] for j in range(3) if j != i]: pts.append(X + (Y - X) / 3)
    return pts
U = []
for i in range(3):
    for p in piece(O, [A[i], A[(i + 1) % 3], N]):
        if not any(sp.simplify((p - q).norm()) == 0 for q in U): U.append(sp.simplify(p))
Uf = np.array([[float(c) for c in p] for p in U]); H = ConvexHull(Uf)
SOL = [U[i] for i in sorted(set(H.vertices))]
# (2) lonsdaleite oxygen cell: a = 1, c = sqrt(8/3), u = 3/8; faces from float Voronoi, corners solved exactly from three face planes
c = sp.sqrt(sp.Rational(8, 3)); A1, A2, A3 = sp.Matrix([1, 0, 0]), sp.Matrix([sp.Rational(1, 2), r3 / 2, 0]), sp.Matrix([0, 0, c])
base = [sp.zeros(3, 1), (A1 + A2) / 3 + A3 / 2]; base += [b + sp.Matrix([0, 0, sp.Rational(3, 8) * c]) for b in base]
pts = [i * A1 + j * A2 + k * A3 + b for i in range(-3, 4) for j in range(-3, 4) for k in range(-2, 3) for b in base]
pts = [p for p in pts if 0 < float(p.norm()) < 2.2]
Nn = np.array([[float(x) for x in p] for p in pts]); dd = (Nn * Nn).sum(1) / 2
V = HalfspaceIntersection(np.c_[Nn, -dd], np.zeros(3)).intersections
act = sorted({i for v in V for i in range(len(pts)) if abs(Nn[i] @ v - dd[i]) < 1e-7})   # neighbours that give faces
print('faces of the ice cell:', len(act))
CELL = []
for v in V:
    on_all = [i for i in act if abs(Nn[i] @ v - dd[i]) < 1e-7]
    on = next(list(t) for t in itertools.combinations(on_all, 3) if abs(np.linalg.det(Nn[list(t)])) > 1e-6)
    M = sp.Matrix.vstack(*[pts[i].T for i in on]); rhs = sp.Matrix([pts[i].dot(pts[i]) / 2 for i in on])
    x = sp.simplify(M.LUsolve(rhs))
    if not any(sp.simplify((x - q).norm()) == 0 for q in CELL): CELL.append(x)
for x in CELL:                                                                            # every corner inside every bisector, exactly
    assert all(sp.simplify(p.dot(x) - p.dot(p) / 2) <= 0 for p in pts)
print('corners: solid', len(SOL), '| ice cell', len(CELL))
# (3) correspondence (float), then exact similarity check
Sf = np.array([[float(t) for t in p] for p in SOL]); Cf = np.array([[float(t) for t in p] for p in CELL])
D = lambda P: np.linalg.norm(P[:, None] - P[None], axis=2)
s = D(Sf).max() / D(Cf).max()
idx = None
for a in itertools.combinations(range(15), 4):
    if abs(np.linalg.det(np.c_[Sf[list(a[1:])] - Sf[a[0]]])) > 1e-3: break
for b in itertools.permutations(range(15), 4):
    if not np.allclose(D(Cf[list(b)]) * s, D(Sf[list(a)]), atol=1e-7): continue
    Mf = np.linalg.solve(np.c_[Cf[list(b[1:])] - Cf[b[0]]].T, np.c_[Sf[list(a[1:])] - Sf[a[0]]].T).T if False else (np.c_[Sf[list(a[1:])] - Sf[a[0]]].T @ np.linalg.inv(np.c_[Cf[list(b[1:])] - Cf[b[0]]].T))
    img = (Cf - Cf[b[0]]) @ Mf.T + Sf[a[0]]
    match = [int(np.argmin(np.linalg.norm(Sf - q, axis=1))) for q in img]
    if np.allclose(img, Sf[match], atol=1e-7) and len(set(match)) == 15: idx = (b, a, match); break
assert idx is not None, 'no float correspondence'
b, a, match = idx
Ms = sp.Matrix.hstack(*[SOL[a[k]] - SOL[a[0]] for k in (1, 2, 3)]) * sp.Matrix.hstack(*[CELL[b[k]] - CELL[b[0]] for k in (1, 2, 3)]).inv()
Ms = sp.simplify(Ms); G = sp.simplify(Ms.T * Ms)
sc2 = sp.simplify(G[0, 0]); orth = sp.simplify(G - sc2 * sp.eye(3)) == sp.zeros(3)
allmap = all(sp.simplify((Ms * (CELL[i] - CELL[b[0]]) + SOL[a[0]] - SOL[match[i]]).norm()) == 0 for i in range(15))
print('similarity: scale^2 =', sc2, '| scale =', sp.sqrt(sc2), '| orthogonal x scale:', orth, '| all 15 corners mapped exactly:', allmap, '| det sign', sp.sign(sp.simplify(Ms.det())))
print('FINAL ok' if orth and allmap and len(SOL) == 15 and len(CELL) == 15 else 'FINAL FAIL')
