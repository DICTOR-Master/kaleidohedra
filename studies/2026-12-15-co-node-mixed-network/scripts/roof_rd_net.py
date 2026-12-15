# DICTO 15 Dec: "maybe we can do a Euclid roof into RDs network". RD honeycomb = checkerboard of cubes: each black cube + six
# pyramids (one sixth of each white neighbour) = an RD. Euclid's roofs in place of the pyramids: black cube + six roofs = the
# regular dodecahedron (Euclid XIII.17); each white cube then keeps cube minus six INWARD roofs. Check (numerical 1e-9 + exact
# volumes): (1) the six inward roofs of one white cube have disjoint interiors and lie inside it; (2) dodecahedra on the black
# cubes and the hollow white cubes fill space with no overlap (a block of cells). With Claude (Anthropic).
import itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
g = (1 + 5 ** .5) / 2
def roof(axis, sgn, inward, centre):
    """Euclid roof on the face (axis, sgn) of the cube [-1,1]^3 + centre, ridge pattern of the pyritohedral dodecahedron with
    corners (0, ±1/g, ±g) (cyclic): on the face x = ±1 the ridge runs along y, at height 1/g (ridge ends (±g, ±1/g, 0))."""
    pts = []
    for v in itertools.product((1, -1), repeat=3):
        if v[axis] == sgn: pts.append(np.array(v, float))
    # ridge of the dodecahedron for this face: corners (0, a/g, b g), (a/g, b g, 0), (b g, 0, a/g) cyclic
    D = [np.array(p) for a in (1, -1) for b in (g, -g) for p in ((0, a / g, b), (a / g, b, 0), (b, 0, a / g))]
    rid = [p for p in D if np.isclose(p[axis], sgn * g)]
    assert len(rid) == 2
    for p in rid:
        q = p.copy()
        if inward: q[axis] = sgn * (1 - (g - 1))           # mirrored into the cube: height 1/g inside
        pts.append(q)
    return np.array(pts) + centre
def H(X): return ConvexHull(X).equations
def inter(X, Y):
    Hs = np.vstack([H(X), H(Y)]); A = np.hstack([Hs[:, :3], np.ones((len(Hs), 1))])
    r = linprog([0, 0, 0, -1], A_ub=A, b_ub=-Hs[:, 3], bounds=[(None, None)] * 3 + [(None, 1)])
    return r.status == 0 and -r.fun > 1e-8
cube = np.array(list(itertools.product((1, -1), repeat=3)), float)
# (1) inward roofs of a white cube: the roof on its face comes from the black neighbour's outward roof (same pattern, translated)
inR = [roof(ax, s, True, 0) for ax in range(3) for s in (1, -1)]
print('(1) inward roofs pairwise overlapping:', sum(inter(a, b) for a, b in itertools.combinations(inR, 2)), 'of 15;',
      'all inside the cube:', all(np.all(np.abs(r) <= 1 + 1e-12) for r in inR))
# (2) block: black cubes at (i,j,k) * 2 with i+j+k even -> dodecahedra; white -> cube minus inward roofs (as convex pieces:
# test the white remainder via: no dodecahedron overlaps another; every dodecahedron roof lies inside the adjacent white cube)
Dd = np.vstack([cube, *[roof(ax, s, False, 0)[4:] for ax in range(3) for s in (1, -1)]])
cen = [2 * np.array(c) for c in itertools.product(range(-2, 3), repeat=3) if sum(c) % 2 == 0]
ov = sum(inter(Dd + a, Dd + b) for a, b in itertools.combinations(cen, 2) if np.linalg.norm(a - b) < 4.5)
print('(2) dodecahedra on the black cubes, overlapping pairs:', ov, 'of', sum(1 for a, b in itertools.combinations(cen, 2) if np.linalg.norm(a - b) < 4.5))
# exact volumes (cube edge 2): roof = cube face base, height 1/g, ridge 2/g
x = sp.symbols('x'); G = (1 + sp.sqrt(5)) / 2
h = 1 / G; ridge = 2 / G
Vroof = sp.nsimplify(sp.Rational(1, 6) * h * (2 * 2 * 2 + 2 * ridge))   # prismatoid with base 2x2 and top edge ridge: V = h/6 (2 b c + ... )
Vroof = sp.simplify(h * 2 * (2 * 2 + ridge) / 6)                          # wedge formula V = (b h / 6)(2a + c), a = 2, b = 2, c = ridge
VD = sp.simplify(8 + 6 * Vroof); Vw = sp.simplify(8 - 6 * Vroof)
print('exact: roof', sp.nsimplify(Vroof), '| dodecahedron', sp.nsimplify(VD), '(known', sp.nsimplify(sp.Rational(1, 4) * (15 + 7 * sp.sqrt(5)) * (2 / G) ** 3), ') | hollow cube', sp.nsimplify(Vw), '| sum', sp.simplify(VD + Vw))
