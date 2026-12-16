"""DICTO 16 Dec 2026 ("similar to the three heptahedra solid we used in stackings"): is the 11-faced atom cell of an h atom
(atomcell_exact.py, word h: 7 triangles, 3 hexagons, a nine-gon, 15 corners) congruent to the three-heptahedra solid of #127 Theorem 5
(studies/2026-12-03-three-piece-solid: the three heptahedra round one apex of the triangular bipyramid, 15 corners, 11 faces)?
Exact, frame (u, v sqrt3, w sqrt6) with rational squared distances. Test: a bijection of the corners preserving every pairwise squared
distance (backtracking), after scaling the cell by the factor fixed by the volumes; such a bijection is an isometry of R^3. Corner
selection of the solid uses a float hull (selection only; the exact distance match decides). With Claude (Anthropic)."""
import sys, os, itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); sys.argv = [sys.argv[0], '1']
src = open(os.path.join(HERE, 'atomcell_exact.py')).read().split('words = words_upto')[0]
exec(src)
lt, c, nb = atoms_near('h', 0, False); V, F, H = cell(c, nb)
V = [sub(x, (0, 0, 0)) for x in V]
sides = sorted(len(on) for on in F.values())
def d2(a, b): t = sub(a, b); return dot(t, t)
# three-heptahedra solid, edge 1, same frame: base (0,0,0), (1,0,0), (1/2,1/2,0) [y = v sqrt3], apex (1/2,1/6,1/3) [z = w sqrt6]
A = [(Fr(0), Fr(0), Fr(0)), (Fr(1), Fr(0), Fr(0)), (Fr(1, 2), Fr(1, 2), Fr(0))]; N = (Fr(1, 2), Fr(1, 6), Fr(1, 3))
O = tuple(sum(a[k] for a in A) / 3 for k in range(3))
def lerp(X, Y, t): return tuple(X[k] + t * (Y[k] - X[k]) for k in range(3))
pts = set()
for i in range(3):
    Fc = [A[i], A[(i + 1) % 3], N]; pts.add(O)
    for X in Fc:
        pts.add(lerp(X, O, Fr(1, 3)))
        for Y in Fc:
            if Y != X: pts.add(lerp(X, Y, Fr(1, 3)))
P = sorted(pts); E = np.array([[float(p[0]), float(p[1]) * 3**.5, float(p[2]) * 6**.5] for p in P])
S = [P[i] for i in ConvexHull(E).vertices]
Ec = np.array([[float(p[0]), float(p[1]) * 3**.5, float(p[2]) * 6**.5] for p in V])
vc, vs = ConvexHull(Ec).volume, ConvexHull(np.array([[float(p[0]), float(p[1]) * 3**.5, float(p[2]) * 6**.5] for p in S])).volume
ratio = vs / vc; k2 = Fr(round(ratio ** (2 / 3) * 3600), 3600).limit_denominator(100)   # squared linear scale, exact guess
print(f'h cell: {len(V)} corners, faces {sides}; three-heptahedra solid: {len(S)} corners; volume ratio {ratio:.9f}; squared scale {k2}')
DV = {(i, j): d2(V[i], V[j]) * k2 for i in range(len(V)) for j in range(len(V))}
DS = {(i, j): d2(S[i], S[j]) for i in range(len(S)) for j in range(len(S))}
ok = sorted(DV.values()) == sorted(DS.values()) and len(V) == len(S)
match = None
if ok:
    n = len(V)
    def rec(m):
        global match
        if len(m) == n: match = list(m); return True
        i = len(m)
        for j in range(n):
            if j in m: continue
            if all(DV[(i, a)] == DS[(j, m[a])] for a in range(i)):
                m.append(j)
                if rec(m): return True
                m.pop()
        return False
    rec([])
print('distance multisets equal:', ok, '; distance-preserving bijection:', match)
print('FINAL ok: CONGRUENT (h atom cell = three-heptahedra solid, scaled)' if match else 'FINAL ok: NOT congruent (read by hand)')
