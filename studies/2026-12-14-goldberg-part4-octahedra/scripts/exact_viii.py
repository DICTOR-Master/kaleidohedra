"""Part IV, 8-VIII (17 Dec 2026): Goldberg 1981, Sec. 3: "The 12-faced double bee-cell can be divided into two congruent parts by a
plane through a pair of opposite edges. Each part is designated by 8-VIII" (table: gabled quadrilateral prism, F137, 16 edges, 1052-28).
Double bee-cell = trapezo-rhombic dodecahedron (TRD) = Voronoi cell of the ideal hcp packing, here with RATIONAL corners: neighbours
(±1, ∓1, 0) and permutations (the six in the layer x + y + z = 0), (−1, −1, 0) and permutations (three below), and their mirror images
in that layer, (1/3, 1/3, 4/3) and permutations (three above); cell n·x <= 1 (|n|^2 = 2). EXACT, Fractions: every plane through two
disjoint edges of the TRD not on a common face; both parts; (1) volumes, (2) a symmetry of the TRD (orthogonal map permuting the
twelve neighbours) carrying one part onto the other, (3) face/vertex formula. FINAL ok only if some such plane gives two congruent
parts with Goldberg's formula 1052-28. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as Fr
from exact_parts import polytope, faces, volume, signature, dot, det3
N = [p for p in set(itertools.permutations((1, -1, 0)))] + [p for p in set(itertools.permutations((-1, -1, 0)))]
N += [tuple(Fr(x) - Fr(2 * sum(p), 3) for x in p) for p in set(itertools.permutations((-1, -1, 0)))]
N = [tuple(Fr(x) for x in n) for n in N]; assert len(N) == 12 and all(dot(n, n) == 2 for n in N)
H = [(n, 1) for n in N]
V0 = polytope(H); F0 = faces(V0, H); vol0 = volume(V0, F0)
print('TRD', len(V0), 'corners,', signature(V0, F0), 'volume', vol0)
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
# symmetries: linear maps sending three independent neighbours to neighbours, orthogonal, permuting all twelve
a, b, c = next((x, y, z) for x, y, z in itertools.combinations(N, 3) if det3(x, y, z) != 0)
def inv3(M):
    D = det3(*M); return [[ (M[(j+1)%3][(i+1)%3]*M[(j+2)%3][(i+2)%3] - M[(j+1)%3][(i+2)%3]*M[(j+2)%3][(i+1)%3]) / D for j in range(3)] for i in range(3)]
A = [list(a), list(b), list(c)]; Ai = inv3([[A[j][i] for j in range(3)] for i in range(3)])   # columns a, b, c
SYM = []
NS = set(N)
for x, y, z in itertools.product(N, repeat=3):
    if dot(x, y) != dot(a, b) or dot(x, z) != dot(a, c) or dot(y, z) != dot(b, c): continue
    B = [[x[i], y[i], z[i]] for i in range(3)]
    M = [[sum(B[i][k] * Ai[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
    if all(tuple(sum(M[i][j] * n[j] for j in range(3)) for i in range(3)) in NS for n in N): SYM.append(M)
print('symmetries of the TRD:', len(SYM))
app = lambda M, v: tuple(sum(M[i][j] * v[j] for j in range(3)) for i in range(3))
E0 = sorted({frozenset(e) for f in F0 for e in itertools.combinations(f, 2) if sum(1 for g in F0 if set(e) <= g) == 2}, key=sorted)
found = []
for e1, e2 in itertools.combinations(E0, 2):
    if e1 & e2 or any(e1 | e2 <= f for f in F0): continue
    p, q = sorted(e1); r, s = sorted(e2)
    n = cross(tuple(x - y for x, y in zip(q, p)), tuple(x - y for x, y in zip(r, p)))
    if not any(n) or dot(n, tuple(x - y for x, y in zip(s, p))) != 0: continue      # the two edges must be coplanar
    d = dot(n, p)
    P1 = H + [(n, d)]; P2 = H + [(tuple(-x for x in n), -d)]
    V1, V2 = polytope(P1), polytope(P2)
    if len(V1) < 4 or len(V2) < 4: continue
    F1, F2 = faces(V1, P1), faces(V2, P2)
    v1, v2 = volume(V1, F1), volume(V2, F2)
    if v1 == 0 or v2 == 0: continue
    S1 = set(V1); gs = [M for M in SYM if {app(M, v) for v in V2} == S1]; g = gs[0] if gs else None
    det = None if not gs else sorted({det3(*M) for M in gs})
    found.append((signature(V1, F1), signature(V2, F2), v1 + v2 == vol0, g is not None, det, sorted(e1), sorted(e2), n, d))
for sg1, sg2, tot, cong, det, e1, e2, n, d in found:
    print(f'plane n = {tuple(str(x) for x in n)}, d = {d}: parts {sg1} | {sg2}; volumes sum: {tot}; congruent by a TRD symmetry: {cong}' + ('' if det is None else f' (det {det})'))
import math
prim = lambda n, d: (lambda L: tuple(x * L for x in n) + (d * L,))(math.lcm(*[Fr(x).denominator for x in n + (d,)]) / math.gcd(*[int(Fr(x) * math.lcm(*[Fr(y).denominator for y in n + (d,)])) for x in n + (d,)]))
ok = [f for f in found if f[2] and f[3] and f[0].endswith('1052-28') and f[1].endswith('1052-28')]
dist = {tuple(abs(x) for x in prim(f[7], f[8])) if prim(f[7], f[8])[0] >= 0 else None for f in ok}
print('distinct planes:', len({min(prim(f[7], f[8]), tuple(-x for x in prim(f[7], f[8]))) for f in ok}))
print(f'{len(ok)} edge pair(s) through two opposite edges give two congruent parts 1052-28')
if ok: print('FINAL ok (8-VIII = 1/2 TRD, Goldberg 1052-28, exact)')
