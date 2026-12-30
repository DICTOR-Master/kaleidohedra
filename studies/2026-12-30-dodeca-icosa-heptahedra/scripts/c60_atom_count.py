# C60 Heptahedron: atoms and bonds per piece (DICTO 30 Dec: "does the C60 Heptahedra have equivalence with atomic count for C60").
# Exact (sympy, Q(sqrt5)). Piece f = truncated icosahedron cut by the cone from the centre over icosahedron face f.
import itertools, sympy as sp
p = (1 + sp.sqrt(5)) / 2
def cyc(v):
    return [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]
def signs(v):
    out = set()
    for s in itertools.product([1, -1], repeat=3):
        out.add(tuple(sp.nsimplify(s[i] * v[i]) for i in range(3)))
    return out
TI = set()
for base in [(0, 1, 3*p), (1, 2 + p, 2*p), (p, 2, p**3)]:
    for b in cyc(base):
        for w in signs(b):
            TI.add(tuple(sp.simplify(x) for x in w))
TI = sorted(TI, key=str)
assert len(TI) == 60, len(TI)
IC = set()
for b in cyc((0, 1, p)):
    for w in signs(b):
        IC.add(w)
IC = list(IC); assert len(IC) == 12
d2 = lambda a, b: sp.simplify(sum((a[i]-b[i])**2 for i in range(3)))
faces = [f for f in itertools.combinations(range(12), 3) if all(d2(IC[i], IC[j]) == 4 for i, j in itertools.combinations(f, 2))]
assert len(faces) == 20
def incone(v, f):
    M = sp.Matrix([list(IC[i]) for i in f]).T
    c = M.solve(sp.Matrix(v))
    return all(sp.simplify(x) >= 0 for x in c)
cones = [[k for k in range(60) if incone(TI[k], f)] for f in faces]
# edges of TI: shortest distance (edge length 2)
E = [(a, b) for a, b in itertools.combinations(range(60), 2) if d2(TI[a], TI[b]) == 4]
assert len(E) == 90, len(E)
per_atom = [sum(1 for c in cones if k in c) for k in range(60)]
print("atoms per piece:", sorted(set(len(c) for c in cones)))
print("pieces per atom:", sorted(set(per_atom)))
assert set(len(c) for c in cones) == {6} and set(per_atom) == {2}
# bonds: an edge is in a piece if both ends in its cone
per_edge = [sum(1 for c in cones if a in c and b in c) for a, b in E]
# hexagon-hexagon bonds = edges not on any pentagon; pentagon edges: both ends near the same icosahedron vertex
def pent_edge(a, b):
    return any(d2(TI[a], [3*x for x in IC[i]]) == d2(TI[b], [3*x for x in IC[i]]) and sp.simplify(d2(TI[a], [3*x for x in IC[i]])) == min(sp.simplify(d2(TI[a], [3*x for x in IC[j]])) for j in range(12)) for i in range(12))
kinds = {}
for (a, b), n in zip(E, per_edge):
    k = 'pent-hex' if pent_edge(a, b) else 'hex-hex'
    kinds.setdefault((k, n), 0); kinds[(k, n)] += 1
print("bonds (kind, pieces containing it): count", kinds)
assert kinds == {('pent-hex', 1): 60, ('hex-hex', 2): 30}, kinds
print("per piece: atoms 6/2 = 3, bonds 3 + 3/2 = 9/2; totals 20*3 = 60 atoms, 20*9/2 = 90 bonds")
ok = set(len(c) for c in cones) == {6} and set(per_atom) == {2} and kinds == {("pent-hex", 1): 60, ("hex-hex", 2): 30}
print("FINAL ok" if ok else "FINAL FAIL: counts differ")
