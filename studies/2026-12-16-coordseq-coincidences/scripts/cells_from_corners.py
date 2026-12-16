"""DICTO 16 Dec 2026: "get on with finding a suitable heptahedra construction for the other two ... can you reverse engineer them ...
find how and where to attach". Reasoning: every atom's cell lies in its BOND TETRAHEDRON (the four planes bisecting its bonds; the
same for every atom); the second- and third-neighbour planes trim its four corners. The corner on the axis (opposite the vertical
bond, call it N) is trimmed by the stacking on one side, the three other corners by the stacking on the other side. c (16-I): the
tetrahedron coned from its centre C into four T-heptahedra, every corner cut at 1/3. h (11 faces): coned from O, the centre of the
face opposite N, into three heptahedra (#127 Theorem 5); there the N corner is cut flat (one triangle). Prediction for the mixed cells:
 - 14 faces (10 triangles, 4 hexagons) = coned from C (four heptahedra), the N corner cut flat as in h;
 - 13 faces (9 triangles, 3 hexagons, a nine-gon) = coned from O (three heptahedra), the N corner cut as in c.
The cut at N in each piece goes through the points at 1/3 of its face edges and the point at t of the wall edge N-X:
 X = C: t = 1/3 (c) or 4/9 (flat); X = O: t = 1/4 (c) or 1/3 (flat). Every piece keeps 7 faces (hexagon, 3 cut triangles,
3 walls): a heptahedron. Exact test (Fractions): each built solid is convex (hull volume = sum of pieces), and congruent to the
exact Voronoi cell (atomcell_exact.py) by a corner bijection preserving every squared distance; controls: the c-c and h-h builds give
the 16-I and the 11-faced cell. With Claude (Anthropic)."""
import sys, os, itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); sys.argv = [sys.argv[0], '1']
exec(open(os.path.join(HERE, 'atomcell_exact.py')).read().split('words = words_upto')[0])
def d2f(a, b): t = sub(a, b); return dot(t, t)                    # frame (u, v sqrt3, w sqrt6)
def d2c(a, b): return sum((x - y) ** 2 for x, y in zip(a, b))       # cubic frame
SIG = {}
for w in ('c', 'h', 'ch', 'cch', 'chh'):
    for k0 in range(len(w)):
        for up in (False, True):
            lt, c, nb = atoms_near(w, k0, up); V, F, H = cell(c, nb)
            key = tuple(sorted(len(on) for on in F.values()))
            SIG.setdefault(key, (w, k0, up, sorted(V)))
print('Voronoi cell shapes reached:', {k: v[:3] for k, v in SIG.items()})
T4 = [(Fr(1), Fr(1), Fr(1)), (Fr(1), Fr(-1), Fr(-1)), (Fr(-1), Fr(1), Fr(-1)), (Fr(-1), Fr(-1), Fr(1))]
N, A3 = T4[0], T4[1:]
C = tuple(sum(p[k] for p in T4) / 4 for k in range(3)); O = tuple(sum(p[k] for p in A3) / 3 for k in range(3))
def lerp(X, Y, t): return tuple(X[k] + t * (Y[k] - X[k]) for k in range(3))
TN = {('C', 'c'): Fr(1, 3), ('C', 'h'): Fr(4, 9), ('O', 'c'): Fr(1, 4), ('O', 'h'): Fr(1, 3)}
def build(cone, top):
    X = C if cone == 'C' else O
    faces = [tuple(p for p in T4 if p != q) for q in T4] if cone == 'C' else [(A3[i], A3[(i + 1) % 3], N) for i in range(3)]
    pieces = []
    for Fc in faces:
        pts = {X}
        for Y in Fc:
            for Z in Fc:
                if Z != Y: pts.add(lerp(Y, Z, Fr(1, 3)))
            pts.add(lerp(Y, X, TN[(cone, top)] if Y == N else Fr(1, 3)))
        pieces.append(sorted(pts))
    return pieces
def hullpts(P):
    E = np.array([[float(x) for x in p] for p in P]); h = ConvexHull(E); return [P[i] for i in h.vertices], h.volume
def match(A, dA, B, dB, k2):
    n = len(A)
    if n != len(B): return None
    DA = [[dA(A[i], A[j]) * k2 for j in range(n)] for i in range(n)]; DB = [[dB(B[i], B[j]) for j in range(n)] for i in range(n)]
    if sorted(x for r in DA for x in r) != sorted(x for r in DB for x in r): return None
    m = []
    def rec():
        i = len(m)
        if i == n: return True
        for j in range(n):
            if j not in m and all(DA[i][a] == DB[j][m[a]] for a in range(i)):
                m.append(j)
                if rec(): return True
                m.pop()
        return False
    return list(m) if rec() else None
want = {('C', 'c'): (3,) * 12 + (6,) * 4, ('O', 'h'): (3,) * 7 + (6,) * 3 + (9,), ('C', 'h'): (3,) * 10 + (6,) * 4, ('O', 'c'): (3,) * 9 + (6,) * 3 + (9,)}
allok = True
for (cone, top), key in want.items():
    pcs = build(cone, top); S, vs = hullpts(sorted({p for P in pcs for p in P}))
    E = lambda P: np.array([[float(x) for x in p] for p in P])
    vsum = sum(ConvexHull(E(P)).volume for P in pcs); nf = [len(set(tuple(np.round(eq, 9)) for eq in ConvexHull(E(P)).equations)) for P in pcs]
    convex = abs(vs - vsum) < 1e-12
    w, k0, up, V = SIG[key]
    Ev = np.array([[float(p[0]), float(p[1]) * 3**.5, float(p[2]) * 6**.5] for p in V])
    k2 = Fr(9, 32)          # cubic tetrahedron edge 2 sqrt2 -> bond tetrahedron edge 3/2 (layer units): Voronoi distances x (32/9)... see below
    m = match(V, d2f, S, d2c, Fr(32, 9))
    ok = convex and m is not None and all(f == 7 for f in nf)
    allok &= ok
    print(f'cone {cone}, N corner {"c" if top == "c" else "flat (h)"}: {len(pcs)} pieces, faces per piece {nf}, convex union {convex}, corners {len(S)}; '
          f'Voronoi cell {key.count(3)} tri {key.count(6)} hex {key.count(9)} nine-gon (word {w}, layer {k0}): congruent {m is not None}')
print('FINAL ok: all four atom cells are unions of heptahedra as predicted' if allok else 'FINAL FAIL (read by hand)')
