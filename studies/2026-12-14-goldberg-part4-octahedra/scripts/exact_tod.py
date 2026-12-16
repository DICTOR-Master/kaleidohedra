"""Part IV, 8-X and 8-XI (17 Dec 2026): Goldberg 1981 (octahedra): "The ten-of-diamonds, described in [5], yields eight-faced
space-fillers in two different ways. One is one-fourth of the ten-of-diamonds (8-X, F133, 16 edges, 1052-109); the other is
one-half (8-XI, 143-117)." [5] = Goldberg 1976, Several new space-filling polyhedra, Section 4: a Sommerville No. 4 fused to each
of the four faces of a Sommerville No. 1; ten faces, eight congruent isosceles triangles and two congruent rhombs; a diamond
antiprism; fills space in six orientations, pairs joined at the diamonds with axes along the three cube axes.

Reading (exact): No. 1 = the tetrahedron of the body-centred cubic Delaunay tiling, T = (+-1, 0, 0), (0, +-1, 1) (edges 2, 2 and
four sqrt3). The bcc Delaunay tetrahedra are the dual cells of the bitruncated cubic honeycomb, whose edge graph is bipartite (all
faces squares and hexagons): colour the tetrahedra in two classes; cut every tetrahedron of the second class from its centre into
four cones over its faces (each a quarter, the No. 4 piece) and give each cone to the first-class neighbour across that face. Each
first-class T gets four cones, from the centres (0, -+1/2, 0), (-+1/2, 0, 1) of its neighbours; the union is the convex hull of the
two rhombs (+-1, 0, 0), (0, +-1/2, 0) and (0, +-1, 1), (+-1/2, 0, 1): the ten-of-diamonds D, a tiling by congruent copies.

Checks: (1) the hull of the 8 points has 10 faces, 8 triangles (congruent: equal edge multisets) and 2 rhombs; (2) its volume is
2 vol(T) and T and the four cones lie in it (so the union is the hull); (3) the two-colouring: the neighbours across T's faces have
the other colour under the parity rule below, on a 5x5x5 block of the bcc tiling. Then the fragments: every plane through the centre
(0, 0, 1/2) and two of {corners, edge midpoints, face centres} (halves) and every pair of such planes (quarters); parts congruent by
a symmetry of D (the 8 maps (+-x, +-y, z), (+-y, +-x, 1 - z)). FINAL ok only if Goldberg's 1052-109 and 143-117 appear among the
quarters (his table prints 1/4 for both 8-X and 8-XI; his Section 5 text calls 8-XI one-half; the halves are listed too). With Claude (Anthropic)."""
import itertools
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature, dot, det3

h = R(1, 2)
P = [(R(1), R(0), R(0)), (R(-1), R(0), R(0)), (R(0), h, R(0)), (R(0), -h, R(0)),
     (R(0), R(1), R(1)), (R(0), R(-1), R(1)), (h, R(0), R(1)), (-h, R(0), R(1))]

def hull_H(pts):
    H = []
    for a, b, c in itertools.combinations(pts, 3):
        u = [b[i] - a[i] for i in range(3)]; v = [c[i] - a[i] for i in range(3)]
        n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): H.append((n, d))
        elif all(x >= 0 for x in s): H.append((tuple(-x for x in n), -d))
    out = []
    for n, d in H:   # one representative per plane
        g = next(x for x in n if x != 0); key = (tuple(x / abs(g) for x in n), d / abs(g))
        if key not in out: out.append(key)
    return out

HD = hull_H(P); VD = polytope(HD); FD = faces(VD, HD); sD = signature(VD, FD); volD = volume(VD, FD)
def sq(p, q): return sum((p[i] - q[i]) ** 2 for i in range(3))
tri = [f for f in FD if len(f) == 3]; quad = [f for f in FD if len(f) == 4]
edgesets = {tuple(sorted(sq(p, q) for p, q in itertools.combinations(f, 2))) for f in tri}
T = [(R(1), R(0), R(0)), (R(-1), R(0), R(0)), (R(0), R(1), R(1)), (R(0), R(-1), R(1))]
HT = hull_H(T); VT = polytope(HT); volT = volume(VT, faces(VT, HT))
inside = all(all(dot(n, p) <= d for n, d in HD) for p in T + [(R(0), -h, R(0)), (R(0), h, R(0)), (-h, R(0), R(1)), (h, R(0), R(1))])
ok1 = len(FD) == 10 and len(tri) == 8 and len(quad) == 2 and len(edgesets) == 1
ok2 = volD == 2 * volT and inside
print(f'ten-of-diamonds: {sD}; 8 triangles congruent {len(edgesets) == 1} (squared edges {sorted(edgesets)[0]}), 2 rhombs; '
      f'volume {volD} = 2 x vol(T) {volT}: {volD == 2 * volT}; T and the four cones inside: {inside}')

# (3) the bcc Delaunay tetrahedra in a block: images of T under the cubic point group and the bcc translations (vertex sets
# deduplicated); two tetrahedra adjacent when they share a face (three corners); a breadth-first two-colouring must meet no conflict.
def sym_cubic():
    for p in itertools.permutations(range(3)):
        for s in itertools.product((1, -1), repeat=3): yield p, s
T0 = [tuple(v[i] - (1, 0, 0)[i] for i in range(3)) for v in T]   # a corner at the origin: the cubic point group keeps the bcc lattice
tets = set()
for p, s in sym_cubic():
    f = lambda v: tuple(s[i] * v[p[i]] for i in range(3))
    for t in itertools.product(range(-2, 3), repeat=3):
        for off in ((0, 0, 0), (1, 1, 1)):
            sh = tuple(2 * t[i] + off[i] for i in range(3))
            tets.add(frozenset(tuple(f(v)[i] + sh[i] for i in range(3)) for v in T0))
tets = list(tets); byface = {}
for k, tt in enumerate(tets):
    for fc in itertools.combinations(sorted(tt), 3): byface.setdefault(frozenset(fc), []).append(k)
adj = {k: [] for k in range(len(tets))}
for fc, L in byface.items():
    if len(L) == 2: adj[L[0]].append(L[1]); adj[L[1]].append(L[0])
col = {}; ok3 = True
for s0 in range(len(tets)):
    if s0 in col: continue
    col[s0] = 0; Q = [s0]
    while Q:
        x = Q.pop()
        for y in adj[x]:
            if y not in col: col[y] = 1 - col[x]; Q.append(y)
            elif col[y] == col[x]: ok3 = False
full = sum(1 for k in adj if len(adj[k]) == 4)
print(f'two-colouring of the bcc Delaunay tetrahedra: {len(tets)} tetrahedra, {full} with all four neighbours in the block, '
      f'face adjacency bipartite: {ok3}')

# fragments
c0 = (R(0), R(0), h)
SYMD = [lambda v, a=a, b=b: (a * v[0], b * v[1], v[2]) for a in (1, -1) for b in (1, -1)] + \
       [lambda v, a=a, b=b: (a * v[1], b * v[0], 1 - v[2]) for a in (1, -1) for b in (1, -1)]
E = {frozenset((p, q)) for f in FD for p, q in itertools.combinations(f, 2) if sum(1 for g in FD if {p, q} <= g) == 2}
pts = list(VD) + [tuple((p[i] + q[i]) / 2 for i in range(3)) for p, q in (tuple(e) for e in E)] + \
      [tuple(sum(v[i] for v in f) / len(f) for i in range(3)) for f in FD]
planes = set()
for a, b in itertools.combinations(pts, 2):
    u = [a[i] - c0[i] for i in range(3)]; v = [b[i] - c0[i] for i in range(3)]
    n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
    if not any(n): continue
    g = next(x for x in n if x != 0); n = tuple(x / g for x in n); planes.add((n, dot(n, c0)))
planes = sorted(planes)
print(len(planes), 'central planes')
def part(signs, pls):
    H = HD + [(tuple(sg * x for x in n), sg * d) for sg, (n, d) in zip(signs, pls)]
    V = polytope(H); F = faces(V, H); return V, F
def congruent(V1, V2): return any({g(v) for v in V2} == set(V1) for g in SYMD)
halves = {}; quarters = {}
for pl in planes:
    V1, F1 = part((1,), [pl]); V2, F2 = part((-1,), [pl])
    if len(F1) == 8 and volume(V1, F1) * 2 == volD and congruent(V1, V2): halves.setdefault(signature(V1, F1), []).append(pl)
for p1, p2 in itertools.combinations(planes, 2):
    parts = [part(sg, [p1, p2]) for sg in ((1, 1), (1, -1), (-1, 1), (-1, -1))]
    if len(parts[0][1]) != 8 or any(len(V) < 4 for V, F in parts): continue
    if volume(*parts[0]) * 4 != volD: continue
    if all(congruent(parts[0][0], V) for V, F in parts[1:]): quarters.setdefault(signature(*parts[0]), []).append((p1, p2))
# the octagon-ten (Goldberg 1976: D cut by the plane midway between the diamonds) halved by a plane through the axis: normals
# (1, t, 0) at every breakpoint t (plane through a corner of the octagon-ten) and between, and (0, 1, 0); the two parts are
# exchanged by the half-turn (-x, -y, z), a symmetry of the octagon-ten; all four parts of D are congruent (the upper octagon-ten is
# the image of the lower under (y, -x, 1 - z), and each octagon-ten is halved on its own).
HO = HD + [((R(0), R(0), R(1)), h)]; VO = polytope(HO)
bk = sorted({-v[0] / v[1] for v in VO if v[1] != 0})
ts = []
for i, b in enumerate(bk): ts += [(bk[i - 1] + b) / 2 if i else b - 1, b]
ts.append(bk[-1] + 1)
octa = {}
for t in ts:
    for n in ((R(1), t, R(0)),) + (((R(0), R(1), R(0)),) if t == ts[0] else ()):
        H1 = HO + [(n, R(0))]; H2 = HO + [(tuple(-x for x in n), R(0))]
        V1, V2 = polytope(H1), polytope(H2); F1 = faces(V1, H1)
        ok = volume(V1, F1) * 4 == volD and {(-v[0], -v[1], v[2]) for v in V2} == set(V1)
        if ok: octa.setdefault(signature(V1, F1), []).append(tuple(str(x) for x in n))
for s_, L in sorted(octa.items()): print(f'octagon-ten halves (quarters of D) {s_}: {len(L)} normals, e.g. {L[:3]}')
for s, L in sorted(halves.items()): print(f'congruent 8-faced halves {s}: {len(L)} planes, e.g. {[tuple(str(x) for x in n) + (str(d),) for n, d in L[:2]]}')
for s, L in sorted(quarters.items()): print(f'congruent 8-faced quarters {s}: {len(L)} plane pairs, e.g. {[(tuple(str(x) for x in a[0]), tuple(str(x) for x in b[0])) for a, b in L[:2]]}')
allq = set(quarters) | set(octa)
g10 = any(s.endswith('1052-109') for s in allq); g11 = any(s.endswith('143-117') for s in allq)
print(f'8-X (1052-109) among the quarters: {g10}; 8-XI (143-117) among the quarters (his table: 1/4; his Section 5 text: one-half): {g11}')
print('FINAL ok (ten-of-diamonds exact; 8-X and 8-XI found)' if ok1 and ok2 and ok3 and g10 and g11 else 'FINAL FAIL')
