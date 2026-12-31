"""Step 1 (exact): the octahedron-tetrahedron correspondence, the 8-V family, the shape X.
Run: python3 setup.py   (sympy; every verdict is an exact identity)"""
import itertools, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sympy import Matrix, Rational as R, symbols, simplify, factor, eye, ones, sqrt, acos, pi, cos, nsimplify, S
from octcore import edges, tetra_area_vectors, tetra_dihedral_cos, normals, dual

def face_index(f, m):
    """which area vector (1..4) is +-normal f"""
    for i, x in enumerate(m):
        if simplify(f - x) == Matrix([0, 0, 0]) or simplify(f + x) == Matrix([0, 0, 0]): return i + 1
    raise ValueError

print('=== 1. Correspondence check on exact examples: cos(oct dihedral) = -cos(T dihedral) at the matching edge')
EX = [(Matrix([1, 0, 0]), Matrix([0, 1, 0]), Matrix([0, 0, 1])),
      (Matrix([3, 1, 0]), Matrix([R(1, 2), 2, 1]), Matrix([-1, R(2, 3), 5])),
      (Matrix([2, -1, 1]), Matrix([1, 3, -2]), Matrix([0, 1, 4]))]
for u, v, w in EX:
    m = tetra_area_vectors(u, v, w)
    assert simplify(m[0] + m[1] + m[2] + m[3]) == Matrix([0, 0, 0])
    Tc = tetra_dihedral_cos(m); N = normals(u, v, w); ok = True; used = {}
    for X, Y, f, g, cs, l2 in edges(u, v, w):
        i, j = sorted((face_index(N[f], m), face_index(N[g], m)))
        ok &= simplify(cs + Tc[(i, j)]) == 0
        used[(i, j)] = used.get((i, j), 0) + 1
    print('  u,v,w =', list(u), list(v), list(w), '| all 12 edges match:', ok, '| each T edge used twice:', sorted(used.values()) == [2] * 6)
    assert ok and sorted(used.values()) == [2] * 6

print('=== 2. Goldberg 8-V(lam): the bipyramid (0,0,+-1), (+-1,+-1,0) stretched by lam along (1,1,1)')
lam = symbols('lam', positive=True)
Sl = eye(3) + (lam - 1) / 3 * ones(3, 3)
u0, v0, w0 = Matrix([0, 0, 1]), Matrix([1, 1, 0]), Matrix([1, -1, 0])
u, v, w = Sl * u0, Sl * v0, Sl * w0
E = edges(u, v, w)
vals = {}
for X, Y, f, g, cs, l2 in E:
    key = (factor(cs), factor(l2))
    vals[key] = vals.get(key, 0) + 1
for (cs, l2), k in vals.items(): print('  edges:', k, ' cos(dihedral) =', cs, ' squared length =', l2)
crh = factor((lam**2 - 1) / (lam**2 + 2))
print('  rhombohedron angle gamma: cos gamma =', crh)
# identify with the Hill family: T angles (pi/2, pi/2, pi-2x, pi/3, x, x) <-> oct angles (pi/2, pi/2, 2x, 2pi/3, pi-x, pi-x)
# test: cos(pi - x) values present, cos 2x = 2 cos^2 x - 1 consistency
cs_set = sorted({factor(cs) for (cs, l2) in vals}, key=str)
print('  distinct dihedral cosines:', cs_set)

print('=== 3. Shape X (DICTO grid survivor, cubic grid)')
P = [(1, 0, 1), (1, 2, 1), (1, 2, 3), (0, 3, 2), (0, 1, 2), (0, 1, 0)]
c = Matrix([R(1, 2), R(3, 2), R(3, 2)])
uX, vX, wX = Matrix(P[0]) - c, Matrix(P[1]) - c, Matrix(P[2]) - c
for p in P[3:]: assert any(simplify(Matrix(p) - c + q) == Matrix([0, 0, 0]) for q in (uX, vX, wX))
for X, Y, f, g, cs, l2 in edges(uX, vX, wX):
    a = acos(cs); d = simplify(a / pi)
    print('  edge', X, Y, 'dihedral', (d * 180) if d.is_rational else a, 'deg  squared length', l2)
