# Half-cube, two groupings (30 Dec 2026, DICTO's question of 30 Dec; with Claude (Anthropic)). Exact: Fractions only.
# Q = [0,1]^3 cut by x+y+z <= 3/2 (the half of the unit cube containing the origin corner; section a regular hexagon).
# (1) Q against the octahedron's DICTO Heptahedron as built in octa_pits.py / layer2.py (octahedron edge 3, a = 3/sqrt2;
#     coordinates kept as rational multiples of a, so the check stays exact).
# (2) The 8 mirror images of Q make the truncated octahedron TO = [-1,1]^3 cap {|x|+|y|+|z| <= 3/2}; the study's 8-piece body.
# (3) TO = Voronoi cell of the bcc lattice L = 2Z^3 u (2Z^3+(1,1,1)); the TO tiling = the unit-cube tiling with each cube cut
#     by the hexagonal plane between its corner in 2Z^3 and its corner in 2Z^3+(1,1,1) (exact, on a box of cubes).
# (4) Q's symmetry group and chirality; each of the 8 halves of a cube is a DIRECT image of Q; face-to-face test of the
#     free-diagonal tilings (exhaustive on a 2x2x1 box, the bcc pattern on a 3x3x3 box, a one-cube change as control);
#     a second grouping into congruent 8-clusters (2x2x1 boxes) in the TO tiling.
import itertools, sys
from fractions import Fraction as F

def det3(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
            + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))

def solve3(A, b):
    d = det3(A)
    if d == 0: return None
    out = []
    for k in range(3):
        M = [list(r) for r in A]
        for i in range(3): M[i][k] = b[i]
        out.append(F(det3(M)) / d)
    return tuple(out)

def dot(a, b): return sum(x * y for x, y in zip(a, b))

def verts(H):
    """vertices of {x : a.x <= b for (a, b) in H}, exact"""
    V = set()
    for (a1, b1), (a2, b2), (a3, b3) in itertools.combinations(H, 3):
        x = solve3([a1, a2, a3], [b1, b2, b3])
        if x is not None and all(dot(a, x) <= b for a, b in H): V.add(x)
    return V

def facets(H, V):
    """facets as frozensets of vertices (planes with >= 3 non-collinear vertices), deduplicated"""
    out = set()
    for a, b in H:
        S = frozenset(v for v in V if dot(a, v) == b)
        if len(S) >= 3 and affdim(S) == 2: out.add(S)
    return out

def affdim(S):
    S = list(S)
    if not S: return -1
    D = [[x - y for x, y in zip(s, S[0])] for s in S[1:]]
    r = 0; D = [list(map(F, d)) for d in D]
    for c in range(3):
        p = next((i for i in range(r, len(D)) if D[i][c] != 0), None)
        if p is None: continue
        D[r], D[p] = D[p], D[r]
        for i in range(len(D)):
            if i != r and D[i][c] != 0:
                f = D[i][c] / D[r][c]; D[i] = [x - f * y for x, y in zip(D[i], D[r])]
        r += 1
    return r

def box_H(lo, hi):
    H = []
    for i in range(3):
        e = [0, 0, 0]; e[i] = 1; H.append((tuple(e), F(hi[i])))
        e = [0, 0, 0]; e[i] = -1; H.append((tuple(e), F(-lo[i])))
    return H

def shift_H(H, t): return [(a, b + dot(a, t)) for a, b in H]

ok = True
def check(name, cond):
    global ok
    ok &= bool(cond); print(f"  {'ok  ' if cond else 'FAIL'} {name}")

half = F(1, 2); h3 = F(3, 2)
QH = box_H((0, 0, 0), (1, 1, 1)) + [((1, 1, 1), h3)]
QV = verts(QH)
print("Q: [0,1]^3 cap {x+y+z <= 3/2}")
check(f"10 vertices: {len(QV) == 10}", len(QV) == 10)
QF = facets(QH, QV)
sizes = sorted(len(f) for f in QF)
check(f"faces {sizes} = 3 triangles, 3 pentagons, 1 hexagon", sizes == [3, 3, 3, 5, 5, 5, 6])

# (1) the study's octahedron piece, coordinates in units of a = 3/sqrt2 (octa_pits.py: tets O + 3 octahedron vertices,
#     piece = O and 2/3 T[x] + 1/3 T[y], x in 1..3, y != x)
print("(1) Q and the octahedron's DICTO Heptahedron (study coordinates, octahedron edge 3, a = 3/sqrt2)")
Oc = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
tris = [t for t in itertools.combinations(range(6), 3) if all(dot(Oc[i], Oc[j]) == 0 for i, j in itertools.combinations(t, 2))]
check(f"8 faces of the octahedron: {len(tris)}", len(tris) == 8)
pieces_a = []
for t in tris:
    T = [(0, 0, 0)] + [Oc[k] for k in t]
    P = {(0, 0, 0)} | {tuple(F(2, 3) * T[x][i] + F(1, 3) * T[y][i] for i in range(3)) for x in (1, 2, 3) for y in range(4) if y != x}
    pieces_a.append((t, P))
signs = list(itertools.product((1, -1), repeat=3))
def sQ(s): return {tuple(s[i] * v[i] for i in range(3)) for v in QV}
allmatch = True
for t, P in pieces_a:
    s = tuple(sum(Oc[k][i] for k in t) for i in range(3))
    scaled = {tuple(h3 * c for c in v) for v in P}       # x -> (3/2) x in units of a, i.e. x -> x / sqrt2 in true units
    allmatch &= scaled == sQ(s)
check("each study piece, scaled by 1/sqrt2 (true units), is s.Q for its octant sign vector s (piece + = Q itself)", allmatch)
print("  => the study piece (edge 3) = sqrt2 * Q exactly: SIMILAR, ratio sqrt2; congruent to Q only for the octahedron of"
      " edge 3/sqrt2 (circumradius 3/2), where the piece in the positive octant IS Q (map: identity)")

# (2) truncated octahedron
print("(2) the 8 mirror images of Q and the truncated octahedron")
TOH = box_H((-1, -1, -1), (1, 1, 1)) + [(s, h3) for s in signs]
TOV = verts(TOH)
perms = {p for v in [(1, half, 0)] for p in itertools.permutations(v)}
expect = {tuple(s[i] * p[i] for i in range(3)) for p in perms for s in signs}
check(f"24 vertices, the permutations of (+-1, +-1/2, 0): {len(TOV)}", TOV == expect and len(TOV) == 24)
TOF = facets(TOH, TOV)
check(f"faces: {sorted(len(f) for f in TOF)} = 6 squares + 8 hexagons", sorted(len(f) for f in TOF) == [4] * 6 + [6] * 8)
edges = set()
for f1, f2 in itertools.combinations(TOF, 2):
    c = f1 & f2
    if len(c) == 2: edges.add(c)
lens = {sum((x - y) ** 2 for x, y in zip(*tuple(e))) for e in edges}
check(f"36 edges, all of squared length {lens}", len(edges) == 36 and lens == {half})
octok = True
for s in signs:
    H = TOH + [(tuple(-s[i] if i == j else 0 for i in range(3)), F(0)) for j in range(3)]
    octok &= verts(H) == sQ(s)
check("TO cap each closed octant = the mirror image s.Q (so TO = union of the 8, interiors disjoint by octants)", octok)
body = [{tuple(h3 * c for c in v) for v in P} for t, P in pieces_a]
check("the study's 8-piece octahedron body, scaled by 1/sqrt2, = these 8 pieces = TO (vertex sets piece by piece)",
      sorted(map(sorted, body)) == sorted(sorted(sQ(s)) for s in signs))

# (3) bcc Voronoi cell and the cube tiling
print("(3) TO tiling at the bcc lattice = the cut cube tiling")
L = lambda p: all(c % 2 == 0 for c in p) or all(c % 2 == 1 for c in p)
R2 = max(dot(v, v) for v in TOV)
near = [q for q in itertools.product(range(-3, 4), repeat=3) if L(q) and q != (0, 0, 0) and dot(q, q) <= 4 * R2]
vor = all(dot(v, v) <= dot([x - y for x, y in zip(v, q)], [x - y for x, y in zip(v, q)]) for v in TOV for q in near)
facetq = [(2, 0, 0), (-2, 0, 0), (0, 2, 0), (0, -2, 0), (0, 0, 2), (0, 0, -2)] + [tuple(s) for s in signs]
check(f"every TO vertex is at least as near 0 as to every lattice point within |q|^2 <= {4 * R2} ({len(near)} points): TO in Vor(0)", vor)
bis = all(any(all(F(2) * q[i] * b == a[i] * dot(q, q) for i in range(3)) for q in facetq) for a, b in TOH)
check("each of the 14 TO planes is the bisector of 0 and a lattice point ((+-2,0,0) or (+-1,+-1,+-1)): Vor(0) in TO", bis)
print("  => TO = Voronoi cell of the bcc lattice L, so its L-translates tile space (Voronoi cells of a lattice)")
N = 4  # cubes k + [0,1]^3, k in {-2..1}^3 (64 cubes)
rng = range(-N // 2, N // 2)
corner_ok = True; halves = {}
for k in itertools.product(rng, repeat=3):
    cs = [tuple(k[i] + d[i] for i in range(3)) for d in itertools.product((0, 1), repeat=3)]
    ev = [c for c in cs if all(x % 2 == 0 for x in c)]; od = [c for c in cs if all(x % 2 == 1 for x in c)]
    corner_ok &= len(ev) == 1 and len(od) == 1 and all(ev[0][i] + od[0][i] == 2 * k[i] + 1 for i in range(3))
    e, o = ev[0], od[0]; n = tuple(o[i] - e[i] for i in range(3)); c = tuple(k[i] + half for i in range(3))
    CH = box_H(k, tuple(x + 1 for x in k))
    halves[k] = {e: CH + [(n, dot(n, c))], o: CH + [(tuple(-x for x in n), -dot(n, c))]}
check(f"each of the {N ** 3} cubes has exactly one corner in 2Z^3, one in 2Z^3+(1,1,1), and they are opposite", corner_ok)
same = True; empty = True; cnt = 0
for k in halves:
    CH = box_H(k, tuple(x + 1 for x in k))
    for p in itertools.product(range(k[0] - 2, k[0] + 4), range(k[1] - 2, k[1] + 4), range(k[2] - 2, k[2] + 4)):
        if not L(p): continue
        V = verts(CH + shift_H(TOH, p))
        if affdim(V) == 3:
            cnt += 1
            same &= p in halves[k] and V == verts(halves[k][p])
        else:
            empty &= p not in halves[k]
check(f"piece sets coincide: {cnt} full-dimensional cube-cap-TO pieces = the {2 * N ** 3} cut halves, half by half", same and empty and cnt == 2 * N ** 3)

# (4) symmetry, chirality, direct congruence
print("(4) Q's symmetries; free diagonals; face-to-face; groupings")
vt = {v: tuple(sorted(len(f) for f in QF if v in f)) for v in QV}
uniq = [v for v in QV if vt[v] == (5, 5, 5)]
check(f"one vertex with faces (5,5,5): {uniq} -> fixed by every symmetry; its 3 neighbours (5,5,3) permuted",
      uniq == [(0, 0, 0)] and sorted(v for v in QV if vt[v] == (3, 5, 5)) == [(0, 0, 1), (0, 1, 0), (1, 0, 0)])
# hence every symmetry is a linear map permuting e1, e2, e3: a permutation matrix
sym = []
for p in itertools.permutations(range(3)):
    img = {tuple(v[p[i]] for i in range(3)) for v in QV}
    if img == QV:
        M = [[1 if p[i] == j else 0 for j in range(3)] for i in range(3)]; sym.append((p, det3(M)))
check(f"symmetry group: all 6 coordinate permutations preserve Q (C3v: 3-fold axis (1,1,1), 3 mirrors x=y, y=z, z=x); "
      f"dets {sorted(d for _, d in sym)}", len(sym) == 6 and sorted(d for _, d in sym) == [-1, -1, -1, 1, 1, 1])
print("  => Q is ACHIRAL (it has mirror planes): its mirror image is a rotated copy")
cube_grp = [(p, s) for p in itertools.permutations(range(3)) for s in signs]
def act(g, v):
    p, s = g; w = tuple(s[i] * v[p[i]] for i in range(3))
    return tuple(w[i] + (1 if s[i] == -1 else 0) for i in range(3))     # the symmetry of [0,1]^3 (centre fixed)
def gdet(g):
    p, s = g; M = [[s[i] if p[i] == j else 0 for j in range(3)] for i in range(3)]; return det3(M)
direct = True
for d in [(1, 1, 1), (-1, 1, 1), (1, -1, 1), (1, 1, -1)]:
    for sg in (1, -1):
        n = tuple(sg * x for x in d); c = (half,) * 3
        V = verts(box_H((0, 0, 0), (1, 1, 1)) + [(n, dot(n, c))])
        direct &= any(gdet(g) == 1 and {act(g, v) for v in QV} == V for g in cube_grp)
check("each of the 8 halves of the unit cube (4 diagonals x 2 sides) = R(Q) + t with det R = +1 (direct congruence)", direct)

def piece_H(k, d, side):
    n = tuple(side * x for x in d); c = tuple(k[i] + half for i in range(3))
    return box_H(k, tuple(x + 1 for x in k)) + [(n, dot(n, c))]
def is_face(S, V, Fs):
    if not S: return True
    cont = [f for f in Fs if S <= f]
    clos = frozenset(V) if not cont else frozenset.intersection(*cont)
    return clos == S
def f2f(assign):
    tiles = []
    for k, d in assign.items():
        for side in (1, -1):
            H = piece_H(k, d, side); V = verts(H); tiles.append((H, V, facets(H, V)))
    for (H1, V1, F1), (H2, V2, F2) in itertools.combinations(tiles, 2):
        S = frozenset(verts(H1 + H2))
        if not (is_face(S, V1, F1) and is_face(S, V2, F2)): return False
    return True
DIAG = [(1, 1, 1), (-1, 1, 1), (1, -1, 1), (1, 1, -1)]
def bcc_assign(cubes, a):   # pattern (2Z^3 + a) u (2Z^3 + a + (1,1,1)); the diagonal of each cube between those corners
    out = {}
    for k in cubes:
        cs = [tuple(k[i] + dd[i] for i in range(3)) for dd in itertools.product((0, 1), repeat=3)]
        e = next(c for c in cs if all((c[i] - a[i]) % 2 == 0 for i in range(3)))
        n = tuple(1 if e[i] == k[i] else -1 for i in range(3))
        out[k] = next(d for d in DIAG if d == n or d == tuple(-x for x in n))
    return out
cubes221 = [(i, j, 0) for i in (0, 1) for j in (0, 1)]
good = []
for choice in itertools.product(range(4), repeat=4):
    A = {k: DIAG[c] for k, c in zip(cubes221, choice)}
    if f2f(A): good.append(A)
bccs = [bcc_assign(cubes221, a) for a in [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)]]
check(f"2x2x1 box, all 256 diagonal choices, exact pairwise test: {len(good)} face-to-face, = the 4 bcc patterns "
      f"(the TO tiling and its translates by e1, e2, e3)", len(good) == 4 and all(b in good for b in bccs))
cubes333 = list(itertools.product(range(3), repeat=3))
B = bcc_assign(cubes333, (0, 0, 0))
check("3x3x3 box (54 pieces), the TO tiling's cuts: face-to-face", f2f(B))
B2 = dict(B); B2[(1, 1, 1)] = next(d for d in DIAG if d != B[(1, 1, 1)])
check("CONTROL: the same with the centre cube's diagonal changed: NOT face-to-face", not f2f(B2))

# second grouping: 2x2x1 boxes, layer z in [k, k+1] offset by (k, k) -- all congruent as dissected clusters by translations
# that are symmetries of the TO tiling (2Z^3 and (1,1,1))
def cluster(i, j, k):
    base = (2 * i + k, 2 * j + k, k)
    out = set()
    for dx, dy in itertools.product((0, 1), repeat=2):
        c = (base[0] + dx, base[1] + dy, k); d = bcc_assign([c], (0, 0, 0))[c]
        for side in (1, -1):
            out.add(frozenset(tuple(v[m] - base[m] for m in range(3)) for v in verts(piece_H(c, d, side))))
    return out
ref = cluster(0, 0, 0)
gr = all(cluster(i, j, k) == ref for i in (-1, 0, 1) for j in (-1, 0, 1) for k in (-2, -1, 0, 1, 2))
check("second grouping: the 2x2x1 boxes [2i+k,2i+k+2]x[2j+k,2j+k+2]x[k,k+1] (8 pieces each) are translates of one dissected box", gr)
print("FINAL ok" if ok else "FINAL FAIL")
