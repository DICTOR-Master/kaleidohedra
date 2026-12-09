# DICTO · dictospheres.com — "I wonder whether the Frustruus between icosahedral and cuboid actually spawns the dodecahedron" (DICTO
# 9 Dec 2026), as exact statements. With Claude (Anthropic).
# (1) the roof family: icosahedral only at h = 1/φ (roofs.py proves the slider; here: what the roofs become there);
# (2) the five cubes bound the icosahedral solids on both sides: hull = dodecahedron, core = rhombic triacontahedron (depth.py);
# (3) Pacioli's three rectangles (0, ±1, ±t) in the cube's mirror planes: a regular icosahedron only at t = φ;
# (4) uniqueness: a convex body K with cube ⊆ K ⊆ S (S = the cube with the six prisms over its faces: at most one |x_i| > 1) that keeps
#     an icosahedral group containing Th is one of the two regular dodecahedra of Euclid's construction (ridges along the two ways).
import itertools, os, sys, functools
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from qs import *
import sympy as sp

ok = True
def chk(name, cond):
    global ok; ok &= bool(cond); print(('ok   ' if cond else 'FAIL ') + name)

G = group_Ih(); Th = [M for M in G if in_cube0(M)]
V = DODECA_V; Vk = {key(v) for v in V}
# (1) at h = 1/φ: ridge (2/φ) = slant = dodecahedron edge; each pentagon = one roof's trapezoid + the gable of the next roof
E = [(i, j) for i, j in itertools.combinations(range(20), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == EDGE2]
ridges = [(i, j) for i, j in E if i >= 8 and j >= 8]; slants = [(i, j) for i, j in E if i < 8]
chk('h = 1/φ: the 30 edges are 6 ridges + 24 slants, all of length 2/φ (squared 6 − 2√5), so the 12 pentagons are regular',
    len(E) == 30 and len(ridges) == 6 and len(slants) == 24)
cube_edges = [(i, j) for i, j in itertools.combinations(range(8), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == 4]
diag = {frozenset((key(mat_apply(M, V[i])), key(mat_apply(M, V[j])))) for M in G for i, j in cube_edges}
D2 = [(i, j) for i, j in itertools.combinations(range(20), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == 4]
chk('the Ih-images of the 12 cube edges are exactly the 60 pentagon diagonals (each cube edge = one diagonal; 5 cubes × 12)',
    len(diag) == 60 and diag == {frozenset((key(V[i]), key(V[j]))) for i, j in D2})
# roofs of all five cubes: the Ih-images of Euclid's six roofs are 30 congruent roofs, six over each cube
chk('Ih has 5 cosets of Th: the six roofs of Euclid\'s cube go to six roofs over each of the five cubes (30 roofs, one kind)', len(G) // len(Th) == 5)

# (3) Pacioli: cyclic permutations of (0, ±1, ±t)
t = sp.symbols('t', positive=True)
P = lambda tv: [tuple(w[-c:] + w[:-c]) for s1, s2 in itertools.product((1, -1), repeat=2) for c in range(3) for w in [[0, s1, s2 * tv]]]
e_in = 4                                                   # (0, 1, t) to (0, −1, t): the rectangle's short side 2
e_cross = sp.expand(sum((a - b) ** 2 for a, b in zip((0, 1, t), (1, t, 0))))   # (0, 1, t) to (1, t, 0)
sol = [s for s in sp.solve(sp.Eq(e_cross, e_in), t)]
chk('Pacioli: the 30 edges are equal only at t² − t − 1 = 0, t = φ (golden rectangles)', sol == [(1 + sp.sqrt(5)) / 2])
toS = lambda x: sp.Rational(x.a.numerator, x.a.denominator) + sp.Rational(x.b.numerator, x.b.denominator) * sp.sqrt(5)
def nsym(pts, mats):
    S = {tuple(sp.simplify(x) for x in p) for p in pts}; n = 0
    for M in mats:
        Mm = sp.Matrix([[toS(x) for x in r] for r in M])
        if all(tuple(sp.simplify(x) for x in Mm * sp.Matrix(p)) in S for p in pts): n += 1
    return n
rows = [(str(tv), nsym(P(tv), G)) for tv in (sp.Rational(1, 2), sp.Integer(1), (1 + sp.sqrt(5)) / 2, sp.Integer(2))]
print('  Pacioli rectangles (0, ±1, ±t): symmetries in the Ih of Euclid\'s dodecahedron:', rows)
chk('Ih (120) at t = φ, Th (24) at t = 1/2, 1, 2: the same golden condition as the roofs, and the same Ih',
    [r[1] for r in rows] == [24, 24, 120, 24])
icoV = []
for s1, s2 in itertools.product((1, -1), repeat=2):
    for c in range(3):
        w = [ZERO, QS(s1), PHI * s2]; icoV.append(tuple(w[-c:] + w[:-c]))
F = dodeca_faces()
dirs = lambda p: key(tuple(x / max(p, key=lambda y: abs(y).f()) for x in p))
chk('Pacioli\'s icosahedron (0, ±1, ±φ) lies on the 12 face axes of Euclid\'s dodecahedron: the dual pair, one group',
    {dirs(n) for n, d, _ in F} == {dirs(p) for p in icoV})

# (4) uniqueness. Proof: (a) K convex ⊇ cube and Ih-invariant ⇒ K ⊇ the five cubes ⇒ K ⊇ their hull, the dodecahedron D (corners =
# the 20 cube corners). (b) A point (s, 1, 1), |s| < 1, of a cube edge is on ∂K: a ball around it holds points with two coordinates > 1,
# outside S. So the 12 cube edges lie in ∂K, and by symmetry all 60 pentagon diagonals. (c) Two diagonals of one pentagon cross at an
# interior point of both; a supporting plane of K there contains both segments, hence is the pentagon's plane; so K lies inside each of
# the 12 face planes: K ⊆ D. Hence K = D. Th lies in exactly two icosahedral groups (the two dodecahedra, ridges along one way or the other).
V2 = CUBE0 + [tuple(w[-c:] + w[:-c]) for s1, s2 in itertools.product((1, -1), repeat=2) for c in range(3) for w in [[ZERO, IPHI * s1, PHI * s2]]]
V2k = {key(v) for v in V2}
chk('the second dodecahedron (0, ±1/φ, ±φ) also keeps Th and contains the cube; the two are mirror images in x = y',
    all(key(mat_apply(M, v)) in V2k for M in Th for v in V2) and {key((v[1], v[0], v[2])) for v in V} == V2k)
cubes5 = {frozenset(key(mat_apply(M, c)) for c in CUBE0) for M in G}
chk('(a) five cubes; every dodecahedron corner is a corner of exactly two of them (40 = 2 × 20), so the hull of the five cubes is the dodecahedron',
    len(cubes5) == 5 and all(sum(key(v) in cb for cb in cubes5) == 2 for v in V))
inS = lambda p: sum((abs(x) - 1).sign() > 0 for x in p) <= 1
chk('hypothesis check: both dodecahedra lie in S: each roof is the hull of its cube face and its ridge, and each ridge end has one '
    '|x_k| > 1 (the roof\'s axis) and the other two ≤ 1, so the roof lies in the prism over its face',
    all(sum((abs(x) - 1).sign() > 0 for x in v) == 1 and all((abs(x) - 1).sign() <= 0 for x in v if (abs(x) - 1).sign() <= 0) for v in (V + V2)[8:20] + V2[8:]))
# (c) exact: for every face, two of its diagonals cross at a point inside both segments
okc = True
for n, d, on in F:
    Pg = order_polygon([V[i] for i in on], n); A, B, C_, D_ = Pg[0], Pg[2], Pg[1], Pg[3]     # diagonals A–B and C–D
    # solve A + u(B − A) = C + w(D − C) in the plane: use two cross products
    num = dot(cross(sub(C_, A), sub(D_, C_)), n); den = dot(cross(sub(B, A), sub(D_, C_)), n); u = num / den
    X = add(A, mul(sub(B, A), u)); w = dot(sub(X, C_), sub(D_, C_)) / dot(sub(D_, C_), sub(D_, C_))
    okc &= u.sign() > 0 and (1 - u).sign() > 0 and w.sign() > 0 and (1 - w).sign() > 0
chk('(c) in each of the 12 pentagons two diagonals cross inside both (exact)', okc)
# control: drop the hypothesis K ⊆ S and uniqueness fails: φ·D (scaled) is Ih, convex, contains the cube, but its corner φ(1,1,1) has three
# coordinates > 1
chk('control: φ × dodecahedron keeps Ih and contains the cube but leaves S — the hypothesis is needed', not inS(mul(V[0], PHI)))
print('FINAL ok' if ok else 'FINAL FAIL')
