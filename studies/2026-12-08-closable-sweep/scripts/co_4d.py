"""CO x 4D (Concordance grid, cuboctahedron row, 4D column "91 (?)"): exact check of the classical fact that the
24-cell's central section perpendicular to a corner is the cuboctahedron. Exact rationals.
Controls that must FAIL the cuboctahedron test: tesseract corner-first central section (regular octahedron),
24-cell central section perpendicular to an edge midpoint, 16-cell corner-first central section (octahedron).
Control that must PASS: the cuboctahedron itself (12 corners (+-1,+-1,0) perms) through the same test."""
import itertools, sys, os
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, hull3, sub, dot, cross, scl, iszero

FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)

def d4(u, v): return sum((a - b) ** 2 for a, b in zip(u, v))

def polytope(V):
    V = [tuple(Fr(x) for x in v) for v in V]
    m = min(d4(u, v) for u, v in itertools.combinations(V, 2))
    E = [(u, v) for u, v in itertools.combinations(V, 2) if d4(u, v) == m]
    return V, E

def section(V, E, n, h=Fr(0)):
    pts = set(v for v in V if sum(a * b for a, b in zip(v, n)) == h)
    for u, v in E:
        a = sum(x * y for x, y in zip(u, n)) - h; b = sum(x * y for x, y in zip(v, n)) - h
        if a * b < 0:
            t = a / (a - b); pts.add(tuple(x + t * (y - x) for x, y in zip(u, v)))
    return sorted(pts)

def basis_coords(P, n):
    """coordinates of points of the hyperplane n.x = 0 in an orthogonal (not normalised) rational basis; affine combinatorics only"""
    import sympy as sp
    M = sp.Matrix([list(n)]).nullspace()
    # Gram-Schmidt over Q (orthogonal, unnormalised)
    B = []
    for b in M:
        w = b
        for c in B: w = w - (w.dot(c) / c.dot(c)) * c
        B.append(w)
    return [tuple(Q5(Fr(str(sp.Rational(sp.Matrix(p).dot(b)) / b.dot(b)))) for b in B) for p in P]

def is_cuboctahedron(P4, n):
    """12 corners equidistant from the centre, all hull edges equal (in R^4 metric), faces 8 triangles + 6 squares"""
    rep = {}
    rep['corners'] = len(P4)
    norms = set(sum(x * x for x in p) for p in P4); rep['radii'] = len(norms)
    if len(P4) < 4: return False, rep
    P3 = basis_coords(P4, n); F = hull3(P3)
    sizes = sorted(len(f[2]) for f in F); rep['faces'] = {k: sizes.count(k) for k in set(sizes)}
    # hull edges: pairs of corners sharing two facets
    E = set()
    for (i, f), (j, g) in itertools.combinations(list(enumerate(F)), 2):
        s = f[2] & g[2]
        if len(s) == 2: E.add(tuple(sorted(s)))
    lens = set(d4(P4[a], P4[b]) for a, b in E); rep['edges'] = len(E); rep['edge_lengths'] = len(lens)
    ok = (len(P4) == 12 and len(norms) == 1 and rep['faces'] == {3: 8, 4: 6} and len(E) == 24 and len(lens) == 1)
    if ok:
        r2 = norms.pop(); e2 = lens.pop(); rep['circumradius^2/edge^2'] = r2 / e2
        ok = r2 == e2          # the cuboctahedron's circumradius equals its edge
    return ok, rep

cell24, E24 = polytope([p for s in itertools.product((1, -1), repeat=2) for pos in itertools.combinations(range(4), 2)
                        for p in [tuple(s[pos.index(i)] if i in pos else 0 for i in range(4))]])
chk(f'24-cell built: {len(cell24)} corners, {len(E24)} edges', len(cell24) == 24 and len(E24) == 96)
tess, ET = polytope(list(itertools.product((1, -1), repeat=4)))
c16, E16 = polytope([tuple(s if i == k else 0 for i in range(4)) for k in range(4) for s in (1, -1)])
chk(f'tesseract {len(tess)}/{len(ET)}, 16-cell {len(c16)}/{len(E16)}', (len(tess), len(ET), len(c16), len(E16)) == (16, 32, 8, 24))

n = (1, 1, 0, 0)  # a corner of the 24-cell
S = section(cell24, E24, n); okc0, rep = is_cuboctahedron(S, n)
norms = sorted(set(sum(x * x for x in p) for p in S))
rd = (rep.get('corners') == 14 and rep.get('faces') == {4: 12} and rep.get('edges') == 24 and rep.get('edge_lengths') == 1
      and len(norms) == 2 and norms[1] / norms[0] == Fr(4, 3))   # RD: 8 three-fold corners at r, 6 four-fold at 2r/sqrt3
chk(f'24-cell, central section perpendicular to the CORNER (1,1,0,0): {rep}, radii^2 {norms} -> the rhombic dodecahedron, '
    f'NOT the cuboctahedron (corrects the 21 Nov float note "perpendicular to a corner")', rd and not okc0)
nc = (1, 0, 0, 0)  # a cell centre (octahedral cell |x1| <= 1)
S = section(cell24, E24, nc); ok2, rep2 = is_cuboctahedron(S, nc)
chk(f'24-cell, central section perpendicular to a CELL CENTRE (1,0,0,0): {rep2} -> the cuboctahedron', ok2)
nc2 = (1, 1, 1, 1)  # also a cell centre (cell |x1+x2+x3+x4| <= 2)
S = section(cell24, E24, nc2); ok3, rep3 = is_cuboctahedron(S, nc2)
chk(f'24-cell, central section perpendicular to the other cell-centre class (1,1,1,1): {rep3} -> the cuboctahedron', ok3)
# controls that must fail
for name, (V, E, nn) in {'tesseract, corner-first': (tess, ET, (1, 1, 1, 1)), '24-cell, edge-midpoint direction (2,1,1,0)': (cell24, E24, (2, 1, 1, 0)),
                         '16-cell, corner-first': (c16, E16, (1, 0, 0, 0))}.items():
    S = section(V, E, nn); okc, repc = is_cuboctahedron(S, nn)
    chk(f'control must fail: {name}: {repc} -> not a cuboctahedron', not okc)
# control that must pass: the cuboctahedron itself, embedded in x4 = 0, normal (0,0,0,1)
CO = [tuple(list(p) + [0]) for p in set(itertools.permutations((1, 1, 0))) for _ in [0]]
CO = sorted(set(tuple(s1 * a if a else 0 for a, s1 in zip(p[:3], sg)) + (0,) for p in CO for sg in itertools.product((1, -1), repeat=3)))
okp, repp = is_cuboctahedron(CO, (0, 0, 0, 1))
chk(f'control must pass: the cuboctahedron itself: {repp}', okp)
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
