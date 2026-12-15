"""EXACT check (DICTO 17 Dec: "cube isn't necessarily pitted, from octahedron version"): the cube |x|, |y|, |z| <= 2/3 lies inside the
pitted dodecahedron (60 D pieces; dodecahedron (+-1,+-1,+-1), (0, +-1/phi, +-phi) cyclic), with its 8 corners at the deepest points
(2/3)v of the vertex pits at Euclid's 8 vertices v = (+-1,+-1,+-1). Method: the pitted dodecahedron = dodecahedron minus the 180 small
cut tetrahedra (each piece's corners at Fc, a, b scaled by 1/3 about that corner). The cube is inside the dodecahedron (its corners
(2/3)v are), so it is inside the pitted body iff its interior misses every small tetrahedron: for each, a separating plane is found
among the cube's face planes, the tetrahedron's face planes and the edge-edge cross products, and checked in exact arithmetic over
Q(sqrt5) (sympy). Also prints which small tetrahedra the cube touches (a common point). With Claude (Anthropic)."""
import itertools, sympy as sp
phi = (1 + sp.sqrt(5)) / 2
DV = [sp.Matrix(v) for v in itertools.product((1, -1), repeat=3)]
for s1, s2 in itertools.product((1, -1), repeat=2):
    for k in range(3):
        w = [0, s1 / phi, s2 * phi]; DV.append(sp.Matrix([w[(i - k) % 3] for i in range(3)]))
NF = []
for s1, s2 in itertools.product((1, -1), repeat=2):
    for k in range(3):
        w = [0, s1 * phi, s2]; NF.append(sp.Matrix([w[(i - k) % 3] for i in range(3)]))
def simp(e): return sp.nsimplify(sp.radsimp(sp.expand(e)), [sp.sqrt(5)])
small = []
for n in NF:
    vals = [simp(n.dot(v)) for v in DV]; top = max(vals, key=float)
    F = [v for v, x in zip(DV, vals) if simp(x - top) == 0]; assert len(F) == 5
    Fc = sum(F, sp.zeros(3, 1)) / 5
    for a, b in itertools.combinations(F, 2):
        if simp((a - b).dot(a - b) - 4 / phi ** 2) != 0: continue
        T = [sp.zeros(3, 1), Fc, a, b]
        for i in (1, 2, 3):
            A = T[i]; small.append([A] + [A + (T[j] - A) / 3 for j in range(4) if j != i])
assert len(small) == 180, len(small)
c = sp.Rational(2, 3)
CUBE = [sp.Matrix(p) * c for p in itertools.product((1, -1), repeat=3)]
CE = [sp.Matrix(e) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
for v in CUBE:                                        # cube inside the dodecahedron
    assert all(float(simp(n.dot(v) - max(simp(n.dot(w)) for w in DV))) <= 1e-30 for n in NF)
def separated(S):
    edges = [S[j] - S[i] for i, j in itertools.combinations(range(4), 2)]
    normals = list(CE) + [ (S[(i + 1) % 4] - S[i]).cross(S[(i + 2) % 4] - S[i]) for i in range(4)] + [e.cross(f) for e in CE for f in edges]
    for nrm in normals:
        if all(simp(x) == 0 for x in nrm): continue
        p = [simp(nrm.dot(v)) for v in CUBE]; t = [simp(nrm.dot(v)) for v in S]
        if simp(max(p, key=float) - min(t, key=float)) <= 0 and float(max(p, key=float) - min(t, key=float)) <= 1e-40:
            return True, simp(max(p, key=float) - min(t, key=float)) == 0
        if simp(max(t, key=float) - min(p, key=float)) <= 0 and float(max(t, key=float) - min(p, key=float)) <= 1e-40:
            return True, simp(max(t, key=float) - min(p, key=float)) == 0
    return False, None
bad = 0; touch = 0
for S in small:
    ok, tight = separated(S)
    if not ok: bad += 1
    elif tight: touch += 1
print(f'180 small tetrahedra (pits); cube |x|,|y|,|z| <= 2/3 separated from all but {bad}; separating plane touching (tight) for {touch}')
print('FINAL ok' if bad == 0 else 'FINAL FAIL (cube meets a pit, or no separating plane among the candidates)')
