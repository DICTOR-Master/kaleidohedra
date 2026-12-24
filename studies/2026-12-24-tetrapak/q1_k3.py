"""Question 1: the tetrapak enlarged three times, cut at three corners by a third
(the cut of DICTO's #126), decided exactly."""
import sys, time
sys.path.insert(0, sys.argv[1])
from itertools import combinations
from tp_core import *
from tp_complex import *
from tp_complex import _corners
from crosscheck import Corona2, cells_touching, neighbours, faces_of

big = [tuple(3*x for x in v) for v in S1]
B = Poly(big)
print("Enlarged tetrapak 3T, corners", B.V, " volume", Fr(B.volume6(), 6))
# (a) the 27 cells: grow from the base cell by reflections in faces, staying inside 3T
base = tuple(sorted(S1)); inside = lambda c: all(dot(n, v) <= h for n, h in B.planes for v in c)
cells = {base}; todo = [base]
while todo:
    c = todo.pop()
    for d in neighbours(c):
        if d not in cells and inside(d): cells.add(d); todo.append(d)
cells = sorted(cells)
shape = lambda c: sorted(d2(a, b) for a, b in combinations(c, 2))
assert all(shape(c) == [3, 3, 3, 3, 4, 4] for c in cells)
vol = sum(vol6(*c) for c in cells)
print("(a) cells inside 3T:", len(cells), "| all with squared edges 3,3,3,3,4,4 | volume sum", Fr(vol, 6), "=", Fr(B.volume6(), 6), vol == B.volume6())
polys = [Poly(c) for c in cells]; fcs = [faces_of(p) for p in polys]
cnt = {0: 0, 1: 0, 2: 0, 3: 0}
for i, j in combinations(range(len(cells)), 2):
    X = _corners(list(polys[i].planes) + list(polys[j].planes))
    X = frozenset(tuple(int(x) for x in p) for p in X); 
    assert X == frozenset(cells[i]) & frozenset(cells[j])
    assert not X or (X in fcs[i] and X in fcs[j])
    cnt[len(X)] += 1
print("    pairs of cells meeting in (nothing, corner, edge, whole face):", tuple(cnt[i] for i in range(4)), "of", 27*26//2, "-> face to face")
# face count: every triangle of a cell is shared by exactly two cells or lies on the boundary
from collections import Counter
tri = Counter(frozenset(f) for c in cells for f in combinations(c, 3))
onb = lambda f: any(all(dot(n, v) == h for v in f) for n, h in B.planes)
assert all((m == 2 and not onb(f)) or (m == 1 and onb(f)) for f, m in tri.items())
print("    triangles: %d shared by exactly two cells, %d on the boundary, none otherwise" % (sum(1 for m in tri.values() if m == 2), sum(1 for m in tri.values() if m == 1)))
# (b) the cut: corners at the three outer corners X1, X2, X3 (O = origin kept)
Hpts = corner_cut(S1, 3, (0, 1, 1, 1)); H = Poly(Hpts)
inH = lambda c: all(dot(n, v) <= h for n, h in H.planes for v in c)
hc = [c for c in cells if inH(c)]; cut = [c for c in cells if not inH(c)]
print("(b) heptahedron H:", H.describe(), "volume", Fr(H.volume6(), 6), "| cells in H:", len(hc), "| cut corners:", len(cut))
for c in cut:
    X = [v for v in c if v in B.V][0]
    # the cut corner is the one-third homothetic copy of 3T at X
    hom = sorted(tuple((2*X[i] + V[i]) // 3 for i in range(3)) for V in B.V)
    assert hom == sorted(c), (hom, c)
print("    each cut corner is one cell, the one-third copy of 3T at its corner; 24 + 3 = 27; volumes 16 + 3*(2/3) = 18")
assert sum(vol6(*c) for c in hc) == H.volume6()
# (c) does H tile space face to face?
T = Tile(Hpts)
print("(c) every facet congruence of H is a symmetry of the tetrapak tiling (so all copies in a face-to-face tiling are aligned):", T.aligned())
print("    edge-cycle test (edge, squared length, dihedral angle, closes?):")
names = {3: "triangle", 5: "pentagon", 6: "hexagon"}
for (i, j, f, g), (e, a, ok, cyc) in zip(H.E, H.edge_cycles(True)):
    print("     ", H.V[i], H.V[j], d2(H.V[i], H.V[j]), a, names[len(H.F[f])] + "|" + names[len(H.F[g])], "closes with %d copies" % len(cyc) if ok else "CANNOT CLOSE")
ok, s = corona_exists(T)
print("    first corona, engine B (atoms):", ok, "nodes", s.nodes)
C = Corona2(hc)
full = cells_touching(sorted(set(v for c in hc for v in c)), set(C.cells))
print("    first corona, second implementation (cells, half-spaces):", C.run(full), "nodes", C.nodes, flush=True)
# (d) H does tile space NOT face to face: #126 Corollary 2 (H and its point reflection, lattice 2(X_i - O))
X = S1[1:]; L = tuple(tuple(2*x for x in v) for v in X)
c2 = tuple(2*sum(v[i] for v in X) for i in range(3))            # twice the centre of the parallelepiped
red = Reducer(L, 4)
k1 = [red(k) for k in T.keys]
k2 = [red(tuple(4*c2[i] - k[i] for i in range(3))) for k in T.keys]   # atom keys of the point reflection
allk = set(k1) | set(k2)
print("(d) #126 Corollary 2 at this scale: H and its point reflection, lattice", L, ": atoms", len(k1), "+", len(k2), "distinct mod lattice", len(allk), "= atoms per period", 6*abs(det3(*L)), "-> tiles space, not face to face")
assert len(allk) == len(k1) + len(k2) == 6*abs(det3(*L))
