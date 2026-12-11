# 7-XXX / 7-XXXI pilot: exact corners of Goldberg's screw tetrahedron (0,0,0), (1,0,a), (0,1,2a), (0,0,3a) (hexagonal
# frame, e1, e2 at 60 degrees) trimmed to the regular hexagon (corners of the triangle (0,0), (1,0), (0,1) cut at 1/3);
# printed in the frame and in Euclidean coordinates (x + y/2, sqrt3 y/2, z).
import itertools, sympy as sp
a = sp.symbols('a', positive=True)
T = [sp.Matrix(p) for p in [(0, 0, 0), (1, 0, a), (0, 1, 2 * a), (0, 0, 3 * a)]]
planes = []
for i, j, k in itertools.combinations(range(4), 3):
    l = ({0, 1, 2, 3} - {i, j, k}).pop()
    n = (T[j] - T[i]).cross(T[k] - T[i]); c = n.dot(T[i])
    if n.dot(T[l]) > c if False else sp.simplify(n.dot(T[l]) - c).subs(a, 1) > 0: n, c = -n, -c
    planes.append((n, c))
hexc = [((0, -1, 0), 0), ((-1, 0, 0), 0), ((1, 1, 0), 1), ((-1, -1, 0), sp.Rational(-1, 3)), ((1, 0, 0), sp.Rational(2, 3)), ((0, 1, 0), sp.Rational(2, 3))]
planes += [(sp.Matrix(n), sp.sympify(c)) for n, c in hexc]
X = sp.Matrix(sp.symbols('x y z'))
V = []
for tr in itertools.combinations(planes, 3):
    A = sp.Matrix([list(n.T) for n, _ in tr]); b = sp.Matrix([c for _, c in tr])
    if sp.simplify(A.det()) == 0: continue
    p = sp.simplify(A.LUsolve(b))
    ok = all(all(float((n.dot(p) - c).subs(a, av)) <= 1e-12 for n, c in planes) for av in (1, sp.Rational(1, 2), 3))
    if ok and not any(sp.simplify(p - q) == sp.zeros(3, 1) for q in V): V.append(p)
print(len(V), 'corners')
for p in V:
    e = (sp.nsimplify(p[0] + p[1] / 2), sp.sqrt(3) * p[1] / 2, p[2])
    print('frame', tuple(p), ' euclid', tuple(sp.simplify(x) for x in e))
