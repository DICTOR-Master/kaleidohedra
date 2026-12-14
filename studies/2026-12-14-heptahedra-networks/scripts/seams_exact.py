"""Exact seams (14 Dec 2026; with Claude (Anthropic)). One wall of each kind per parent (every wall of a kind is carried to every other by
the parent's symmetry group, which is transitive on edges and on face-centre-vertex pairs). Wall between cones (O,X,Y,Z), (O,X,Y,Z'):
solve Z + Z' = pX + qY exactly (sympy, Q(sqrt5)); the grid continues iff p, q are whole numbers. Bend: cos of the angle between the two
outer planes (X,Y,Z) and (X,Y,Z'). Expected: T continues, bend arccos(-1/3) = 109.47 deg; O continues, bend arccos(1/3); C in-face continue flat, edge
breaks 90 deg; I breaks arccos(sqrt5/3); D in-face breaks flat, edge breaks arccos(1/sqrt5). FINAL ok iff all match."""
import sympy as sp
s5 = sp.sqrt(5); f = (1 + s5) / 2; V = sp.Matrix
def wall(X, Y, Z, Z2):
    p, q = sp.symbols('p q'); sol = sp.solve(list(Z + Z2 - p * X - q * Y), [p, q], dict=True)
    pq = (sp.nsimplify(sp.simplify(sol[0][p])), sp.nsimplify(sp.simplify(sol[0][q]))) if sol else None
    n1 = (Y - X).cross(Z - X); n2 = (Y - X).cross(Z2 - X)
    if sp.simplify(n1.dot(X)) < 0: n1 = -n1                     # outward normals (the centre O = 0 is inside); fix 14 Dec:
    if sp.simplify(n2.dot(X)) < 0: n2 = -n2                     # abs() had turned the tetrahedron's obtuse bend acute
    c = sp.simplify(n1.dot(n2) / sp.sqrt(n1.dot(n1) * n2.dot(n2)))
    return pq, sp.radsimp(c)
cases = {
 'tetrahedron edge': (V([1, 1, 1]), V([1, -1, -1]), V([-1, 1, -1]), V([-1, -1, 1])),
 'octahedron edge': (V([1, 0, 0]), V([0, 1, 0]), V([0, 0, 1]), V([0, 0, -1])),
 'cube in-face': (V([1, 0, 0]), V([1, 1, 1]), V([1, -1, 1]), V([1, 1, -1])),          # X = face centre, Y = corner; Z, Z' its two neighbours
 'cube edge': (V([1, 1, 1]), V([1, 1, -1]), V([1, 0, 0]), V([0, 1, 0])),               # X, Y = edge ends; Z, Z' = the two face centres
 'icosahedron edge': (V([0, 1, f]), V([0, -1, f]), V([f, 0, 1]), V([-f, 0, 1])),
}
# dodecahedron: face with centre direction (0, 1, f) (normalised later), its five corners
import itertools
Dv = [V(list(t)) for t in itertools.product((1, -1), repeat=3)]
for x, y in itertools.product((1, -1), repeat=2): Dv += [V([0, x / f, y * f]), V([x / f, y * f, 0]), V([y * f, 0, x / f])]
for u in (V([0, 1, f]), V([1, f, 0]), V([f, 0, 1]), V([1, 0, f]), V([0, f, 1]), V([f, 1, 0])):
    m = max(sp.nsimplify(sp.radsimp(x.dot(u))) for x in Dv)
    top = [w for w in Dv if sp.simplify(w.dot(u) - m) == 0]
    if len(top) == 5: break
assert len(top) == 5, len(top)
F1 = sum(top, V([0, 0, 0])) / 5
ang = lambda w: sp.atan2(*(lambda d: (d.dot(V([1, 0, 0]).cross(u)), d.dot(V([1, 0, 0]))))(w - F1))
top = sorted(top, key=lambda w: float(ang(w)))
cases['dodecahedron in-face'] = (F1, top[1], top[0], top[2])                          # X = face centre, Y = a corner; Z, Z' its neighbours
# across the edge top[0]-top[1]: the other face's centre = reflection of F1 in the plane through O and that edge
a, b = top[0], top[1]; n = a.cross(b); F2 = F1 - 2 * F1.dot(n) / n.dot(n) * n
cases['dodecahedron edge'] = (a, b, F1, sp.simplify(F2))
expect = {'tetrahedron edge': (True, sp.Rational(-1, 3)), 'octahedron edge': (True, sp.Rational(1, 3)), 'cube in-face': (True, 1),
          'cube edge': (False, 0), 'icosahedron edge': (False, s5 / 3), 'dodecahedron in-face': (False, 1), 'dodecahedron edge': (False, 1 / s5)}
ok = True
for k, (X, Y, Z, Z2) in cases.items():
    pq, c = wall(X, Y, Z, Z2)
    cont = pq is not None and all(sp.simplify(x).is_integer for x in pq)
    good = cont == expect[k][0] and sp.simplify(c - expect[k][1]) == 0; ok &= good
    print(f"{k}: Z + Z' = p X + q Y with (p, q) = {pq}; grid {'continues' if cont else 'breaks'}; cos(bend) = {c} "
          f"({float(sp.deg(sp.acos(c))):.4f} deg) {'ok' if good else 'MISMATCH'}")
print('FINAL ok' if ok else 'FINAL FAIL')
