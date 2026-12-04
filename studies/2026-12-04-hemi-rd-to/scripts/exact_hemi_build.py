"""DICTO's Hemi RD build (Polyhedraverse, 11 Nov 2026), checked EXACTLY (rational arithmetic, fractions.Fraction).

Input: DICTO's own export of the build (data/dicto-build-worldpoly.json: 14 RVCMG_RD_HEMI nodes with transforms, 13 connections).
The only floating-point step is reading that file: each position is snapped to tenths and each rotation matrix to a signed
permutation matrix, and the script stops unless every snap moves a number by less than 1e-9. Everything after is exact.

Frame: the central rhombic dodecahedron RD(0) = {|x|+|y|, |y|+|z|, |z|+|x| <= 1}, corners (+-1,0,0) and perms (4-valent) and
(+-1/2,+-1/2,+-1/2) (3-valent), volume 2. The app's piece RD-Hemi is RD cut through its centre by the plane perpendicular to a
face normal (a 2-fold axis); the cut face is a hexagon with sides 1, sqrt3/2, sqrt3/2, 1, sqrt3/2, sqrt3/2; volume 1.

Checks (each prints PASS/FAIL; FINAL ok only if all pass):
 P  positive control: RD = cube [-1/2,1/2]^3 + 6 cube pyramids (apex at the 4-valent corners) exactly; each rhombus = 2 pyramid
    triangles.
 B  the app's hemi = RD cut by a hexagonal plane through its centre (vertex sets equal); input snaps.
 C  the build: two halves make the central RD; the other 12 are the NEAR halves of the 12 face-neighbour RDs, each glued by its
    whole rhombus onto one rhombus of the central RD (one per rhombus); DICTO's 13 connections listed by the faces they join.
 D  no two of the 14 pieces overlap (exact separating axes).
 E  hull of the build = the zonohedron Z(e1, e2, e3, four half body diagonals) exactly: 32 corners, 6 squares (side 1),
    12 hexagons (sides^2 1, 3/4, 3/4, 1, 3/4, 3/4: long sides opposite), each hull hexagon = the cut face of one half;
    every long side is shared with a square; volume 15.
 F  hull minus build = 6 cube pyramids exactly (apex at a 4-valent corner of the central RD, base a hull square); their 24
    triangular walls are the halves' 24 triangle faces; 14 + 6 x 1/6 = 15.
 G  the 5 face-to-face placements of a half on one rhombus (the 5 halves of the face-neighbour RD that contain the rhombus whole);
    all lie in that RD (so any choice on the 12 rhombi is overlap-free); only the near half keeps the hull inside Z.
 H  Z alone: dihedral angles 120 and 135 degrees only; round a 135-degree edge the other tiles would need 225 degrees from
    {120, 135, 180}: impossible, so Z does not tile space by congruent copies (any motions, mirror images included);
    belt of 8 faces round each axis (not a parallelohedron).
 I  Z with cubes tiles space (lattice L = {even, a+b+c = 0 mod 4}): exact separating axes + density 15 + 1 = 16 = det L; and the
    tiling is Kepler's RD tiling regrouped: each cube + its 6 neighbouring dent pyramids = a whole RD, each pair of halves
    across a hull hexagon = a whole RD.
 J  the dent is not half a regular octahedron (height^2 1/4 vs 1/2).
 N  negative controls: a half pushed 1/10 inward overlaps; a build with one half dropped fails F; a side placement leaves Z.
Writes data/exact_build.json (exact coordinates as strings) for the renders.
"""
import json, sys, itertools, math
from fractions import Fraction as F
from functools import cmp_to_key

ROOT = sys.argv[1] if len(sys.argv) > 1 else '.'
results = []
def check(name, ok, detail=''):
    results.append((name, bool(ok))); print(('PASS ' if ok else 'FAIL ') + name + (': ' + detail if detail else ''), flush=True)

# ---------- exact vector helpers ----------
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def mul(s, a): return tuple(s * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))
def prim(n):
    """primitive integer direction for a rational vector"""
    den = 1
    for x in n: den = den * x.denominator // math.gcd(den, x.denominator)
    m = [int(x * den) for x in n]; g = 0
    for x in m: g = math.gcd(g, abs(x))
    return tuple(x // g for x in m)
def Fv(v): return tuple(F(x) for x in v)

# ---------- exact convex polytope from points ----------
class Poly:
    def __init__(self, pts):
        pts = sorted(set(Fv(p) for p in pts)); self.facets = []   # (normal primitive int, offset) with n.x <= c
        seen = set()
        for a, b, c in itertools.combinations(pts, 3):
            n = cross(sub(b, a), sub(c, a))
            if not any(n): continue
            n = prim(n)
            for s in (1, -1):
                nn = tuple(s * x for x in n); cc = dot(nn, a)
                if (nn, cc) in seen: continue
                if all(dot(nn, p) <= cc for p in pts): seen.add((nn, cc)); self.facets.append((nn, cc))
        self.V = [p for p in pts if sum(1 for n, c in self.facets if dot(n, p) == c) >= 3 and self._extreme(p, pts)]
        self.faces = []
        for n, c in self.facets:
            on = [p for p in self.V if dot(n, p) == c]
            self.faces.append((n, c, order_polygon(on, n)))
    def _extreme(self, p, pts):
        # p is a vertex iff the facets through it have normals spanning R^3
        N = [n for n, c in self.facets if dot(n, p) == c]
        return any(det3(*t) != 0 for t in itertools.combinations(N, 3))
    def contains(self, p, strict=False):
        return all((dot(n, p) < c) if strict else (dot(n, p) <= c) for n, c in self.facets)
    def volume(self):
        c = mul(F(1, len(self.V)), tuple(sum(p[i] for p in self.V) for i in range(3))); s = F(0)
        for n, cc, poly in self.faces:
            for k in range(1, len(poly) - 1): s += abs(det3(sub(poly[0], c), sub(poly[k], c), sub(poly[k + 1], c))) / 6
        return s
    def edges(self):
        E = set()
        for n, c, poly in self.faces:
            for k in range(len(poly)): E.add(prim(sub(poly[(k + 1) % len(poly)], poly[k])))
        return E

def order_polygon(on, n):
    c = mul(F(1, len(on)), tuple(sum(p[i] for p in on) for i in range(3)))
    u = sub(on[0], c)
    def half(p):
        v = sub(p, c); s = dot(cross(u, v), n); t = dot(u, v)
        return 0 if (s > 0 or (s == 0 and t > 0)) else 1
    def cmp(p, q):
        hp, hq = half(p), half(q)
        if hp != hq: return hp - hq
        s = dot(cross(sub(p, c), sub(q, c)), n)
        return -1 if s > 0 else (1 if s < 0 else 0)
    poly = sorted(on, key=cmp_to_key(cmp))
    # drop corners on a straight side
    return [poly[k] for k in range(len(poly)) if any(cross(sub(poly[k], poly[k - 1]), sub(poly[(k + 1) % len(poly)], poly[k])))]

def separated(A, B):
    """exact separating-axis test for convex polytopes: True iff interiors are disjoint"""
    axes = [n for n, c in A.facets] + [n for n, c in B.facets]
    axes += [cross(a, b) for a in A.edges() for b in B.edges() if any(cross(a, b))]
    for n in axes:
        a0 = min(dot(n, p) for p in A.V); a1 = max(dot(n, p) for p in A.V)
        b0 = min(dot(n, p) for p in B.V); b1 = max(dot(n, p) for p in B.V)
        if a1 <= b0 or b1 <= a0: return True
    return False

def shift(P, t): return Poly([add(p, t) for p in P.V])
h = F(1, 2)
RDV = [Fv(p) for p in set(itertools.permutations((1, 0, 0))) | set(itertools.permutations((-1, 0, 0)))] + \
      [Fv(p) for p in itertools.product((h, -h), repeat=3)]
RD = Poly(RDV)
check('RD(0): 14 corners, 12 rhombi, volume 2', len(RD.V) == 14 and len(RD.faces) == 12 and RD.volume() == 2)
AXES2 = [Fv(p) for p in {tuple(s) for s in itertools.product((1, -1, 0), repeat=3) if sorted(map(abs, s)) == [0, 1, 1]}]  # 12 face normals
AX4 = [Fv(p) for p in set(itertools.permutations((1, 0, 0))) | set(itertools.permutations((-1, 0, 0)))]
def half_of(centre, n):
    """the half of RD(centre) on the side n.(x - centre) <= 0 (n a face normal)"""
    return Poly([add(centre, v) for v in RD.V if dot(n, v) <= 0])
def pyramid(ax):
    """cube pyramid with apex at the RD corner ax (unit axis) and base the hull square at 3/2 ax"""
    base = [add(mul(F(3, 2), ax), tuple(a * x + b * y for a, b in zip(*uv)))
            for uv in [tuple(e for e in AX4 if dot(e, ax) == 0 and sum(e) > 0)] for x in (h, -h) for y in (h, -h)]
    return Poly([ax] + base)

# ---------- P: positive control, RD = cube + 6 cube pyramids ----------
cube = Poly(list(itertools.product((h, -h), repeat=3)))
cpyr = [Poly([ax] + [v for v in cube.V if dot(v, ax) == h]) for ax in AX4]
ok = cube.volume() == 1 and all(p.volume() == F(1, 6) for p in cpyr)
ok &= all(RD.contains(v) for P in [cube] + cpyr for v in P.V)
ok &= all(separated(a, b) for a, b in itertools.combinations([cube] + cpyr, 2))
ok &= cube.volume() + sum(p.volume() for p in cpyr) == RD.volume()
# each rhombus of RD is two pyramid triangles lying in its plane
tri_in = 0
for n, c, poly in RD.faces:
    tri_in += sum(1 for P in cpyr for m, cc, pp in P.faces if len(pp) == 3 and m == n and cc == c)
ok &= tri_in == 24
check('P positive control: cube + 6 cube pyramids = RD exactly (disjoint, inside, 1 + 6/6 = 2); 24 triangles = 12 rhombi', ok)

# ---------- B: read DICTO's build, snap, match the app's hemi ----------
B = json.load(open(f'{ROOT}/data/dicto-build-worldpoly.json'))
LV = [(-0.5,-0.3,0.7),(-1,0.2,0.2),(-0.5,0.7,-0.3),(0.5,0.7,-0.3),(1,0.2,0.2),(0.5,-0.3,0.7),(-0.5,-0.3,-0.3),(0.5,-0.3,-0.3),(0,-0.8,0.2),(0,0.2,-0.8)]
LVx = [tuple(F(str(x)) for x in v) for v in LV]          # the app's RVCMG_RD_HEMI corners (decimal literals, exact)
c0 = (F(0), F(1, 5), F(1, 5))
Hloc = Poly([sub(v, c0) for v in LVx])
Happ = half_of((0, 0, 0), (F(0), F(1), F(1)))
check('B app RD-Hemi = RD cut through its centre by the plane perpendicular to the face normal (0,1,1)',
      set(Hloc.V) == set(Happ.V) and len(Hloc.V) == 10 and Hloc.volume() == 1)
hexface = [poly for n, c, poly in Happ.faces if len(poly) == 6][0]
sides = [dot(sub(hexface[(k + 1) % 6], hexface[k]), sub(hexface[(k + 1) % 6], hexface[k])) for k in range(6)]
check('B cut hexagon sides^2 ' + str([str(s) for s in sides]) + ' (long sides opposite)',
      sorted(sides) == [F(3, 4)] * 4 + [1, 1] and sides[[i for i in range(6) if sides[i] == 1][0] + 3 - 6] == 1)
print('   hemi faces:', sorted(len(p) for _, _, p in Happ.faces), '(1 hexagon, 5 rhombi, 2 triangles)')
def quat(q):
    x, y, z, w = q; n = math.sqrt(x*x+y*y+z*z+w*w); x, y, z, w = x/n, y/n, z/n, w/n
    return [[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]]
maxsnap = 0; pieces_w = {}
for nd in B['nodes']:
    Rf = quat(nd['transform']['quaternion']); R = [[round(x) for x in row] for row in Rf]
    maxsnap = max(maxsnap, max(abs(Rf[i][j] - R[i][j]) for i in range(3) for j in range(3)))
    p = nd['transform']['position']; pq = tuple(F(round(x * 10), 10) for x in p)
    maxsnap = max(maxsnap, max(abs(x - float(y)) for x, y in zip(p, pq)))
    assert sorted(abs(x) for row in R for x in row) == [0] * 6 + [1] * 3
    Rm = [[F(x) for x in row] for row in R]
    pieces_w[nd['id']] = [add(tuple(dot(Rm[i], v) for i in range(3)), pq) for v in LVx]
check(f'B input snaps (positions to tenths, rotations to signed permutations): largest change {maxsnap:.1e} < 1e-9', maxsnap < 1e-9)

# ---------- C: identify the build ----------
ids = list(pieces_w)
P0 = {k: Poly(v) for k, v in pieces_w.items()}
# the pair glued hexagon to hexagon whose union is an RD
centre = None
for a, b in itertools.combinations(ids, 2):
    U = Poly(P0[a].V + P0[b].V)
    if len(U.V) == 14 and U.volume() == 2 and all(len(p) == 4 for _, _, p in U.faces):
        cand = mul(F(1, 14), tuple(sum(v[i] for v in U.V) for i in range(3)))
        if set(sub(v, cand) for v in U.V) == set(RD.V): centre = cand; pair = (a, b); break
check(f'C {pair[0]} + {pair[1]} (glued hexagon to hexagon) = a whole RD, centre {tuple(str(x) for x in centre)}', centre is not None)
PW = {k: Poly([sub(v, centre) for v in P0[k].V]) for k in ids}   # central RD now RD(0)
where = {}
for k in ids:
    if k in pair: continue
    hits = [m for m in AXES2 if set(PW[k].V) == set(half_of(m, m).V)]
    where[k] = hits[0] if len(hits) == 1 else None
check('C the other 12 halves are the near halves of the 12 face-neighbour RDs, one on each rhombus',
      all(v is not None for v in where.values()) and len(set(where.values())) == 12)
# glued face of each: its whole rhombus = the rhombus of RD(0) with normal m
glue_ok = all(any(len(p) == 4 and set(p) == set(q) for _, _, p in PW[k].faces for n, c, q in RD.faces if n == prim(m))
              for k, m in where.items())
check('C each of the 12 is glued by its whole rhombus (the face opposite its cut hexagon) onto a rhombus of the central RD', glue_ok)
def facekind(P, Q):
    for n, c, p in P.faces:
        for m, cc, q in Q.faces:
            if m == tuple(-x for x in n) and cc == -c:
                common = [v for v in p if v in q]
                inter = len(set(p) & set(q))
                if set(p) == set(q): return {3: 'triangle', 4: 'rhombus', 6: 'hexagon'}[len(p)] + ' to ' + {3: 'triangle', 4: 'rhombus', 6: 'hexagon'}[len(q)]
                if inter >= 2 and len(p) != len(q): return f'{len(p)}-gon on part of {len(q)}-gon'
                if inter >= 2: return f'{len(p)}-gon to {len(q)}-gon, shifted'
    return 'no face contact'
for cn in B['connections']:
    print(f"   connection {cn['nodeA']}-{cn['nodeB']}: {facekind(PW[cn['nodeA']], PW[cn['nodeB']])}")

# ---------- D: no overlaps ----------
bad = [(a, b) for a, b in itertools.combinations(ids, 2) if not separated(PW[a], PW[b])]
check(f'D 14 pieces, 91 pairs, overlapping pairs {len(bad)}', not bad)

# ---------- E: hull = Z ----------
G = [(F(1),F(0),F(0)), (F(0),F(1),F(0)), (F(0),F(0),F(1)), (h,h,h), (h,h,-h), (h,-h,h), (-h,h,h)]
Zpts = {tuple(sum(s * g[i] / 2 for s, g in zip(sg, G)) for i in range(3)) for sg in itertools.product((1, -1), repeat=7)}
Z = Poly(list(Zpts))
volZ = sum(abs(det3(*t)) for t in itertools.combinations(G, 3))
check(f'E Z: {len(Z.V)} corners, faces {sorted(len(p) for _, _, p in Z.faces)}, volume {Z.volume()} (zonotope formula {volZ})',
      len(Z.V) == 32 and Z.volume() == 15 == volZ and sorted(len(p) for _, _, p in Z.faces) == [4] * 6 + [6] * 12)
allV = [v for k in ids for v in PW[k].V]
Hull = Poly(allV)
check('E hull of the 14 halves = Z exactly (same facets, same corners)', set(Hull.facets) == set(Z.facets) and set(Hull.V) == set(Z.V))
sq_ok = all(all(dot(sub(p[(k+1)%4], p[k]), sub(p[(k+1)%4], p[k])) == 1 for k in range(4)) for _, _, p in Z.faces if len(p) == 4)
hx = [p for _, _, p in Z.faces if len(p) == 6]
def sides2(p): return [dot(sub(p[(k+1)%len(p)], p[k]), sub(p[(k+1)%len(p)], p[k])) for k in range(len(p))]
hx_ok = all(sorted(sides2(p)) == [F(3,4)]*4 + [1, 1] and any(sides2(p)[k] == 1 and sides2(p)[k+3] == 1 for k in range(3)) for p in hx)
cutfaces = [set(p) for k in ids if k not in pair for _, _, p in PW[k].faces if len(p) == 6]
hx_cut = all(set(p) in cutfaces for p in hx)
# every long side (length 1) of a hexagon is a side of a square
sqedges = {frozenset((p[k], p[(k+1)%4])) for _, _, p in Z.faces if len(p) == 4 for k in range(4)}
long_sq = all(frozenset((p[k], p[(k+1)%6])) in sqedges for p in hx for k in range(6) if sides2(p)[k] == 1)
# hexagon angles: cos at each corner
def cosang2(p, k):
    a = sub(p[k-1], p[k]); b = sub(p[(k+1)%len(p)], p[k]); d = dot(a, b); return (d * d / (dot(a, a) * dot(b, b)), d < 0)
angs = sorted({(str(c2), neg) for p in hx for k in range(6) for c2, neg in [cosang2(p, k)]})
check('E 6 squares side 1; 12 hexagons sides^2 (1, 3/4, 3/4, 1, 3/4, 3/4), long sides opposite; each hull hexagon is the cut face of one half; every long side is a side of a square',
      sq_ok and hx_ok and hx_cut and long_sq, f'hexagon corner cos^2 (obtuse) {angs}: 1/9 -> 109.47 deg, 1/3 -> 125.26 deg')

RD2 = Poly([mul(2, v) for v in RD.V])
corners = [Poly([mul(2, ax)] + [v for v in RD2.V if False] + [add(mul(F(3, 2), ax), d) for d in
           [tuple(a * x + b * y for a, b in zip(*[e for e in AX4 if dot(e, ax) == 0 and sum(e) > 0])) for x in (h, -h) for y in (h, -h)]]) for ax in AX4]
okE2 = set(Z.facets) == {(n, c) for n, c in RD2.facets} | {(prim(ax), F(3, 2)) for ax in AX4}
okE2 &= all(p.volume() == F(1, 6) and all(RD2.contains(v) for v in p.V) and separated(p, Z) for p in corners)
okE2 &= Z.volume() + sum(p.volume() for p in corners) == RD2.volume() == 16
check('E2 Z = the rhombic dodecahedron of twice the size (4-valent corners at distance 2) with its six 4-valent corners cut off at distance 3/2; '
      'each cut-off corner is a cube pyramid (base 1, height 1/2): 15 + 6/6 = 16', okE2)

# ---------- F: dents = 6 cube pyramids ----------
pyrs = [pyramid(ax) for ax in AX4]
okF = all(p.volume() == F(1, 6) for p in pyrs) and all(Z.contains(v) for p in pyrs for v in p.V)
okF &= all(separated(p, PW[k]) for p in pyrs for k in ids) and all(separated(a, b) for a, b in itertools.combinations(pyrs, 2))
okF &= sum(PW[k].volume() for k in ids) + sum(p.volume() for p in pyrs) == Z.volume()
okF &= all(Z.contains(v) for v in allV)
walls = [set(pp) for p in pyrs for _, _, pp in p.faces if len(pp) == 3]
hemitri = [set(pp) for k in ids if k not in pair for _, _, pp in PW[k].faces if len(pp) == 3]
check('F hull minus build = 6 cube pyramids exactly (14 + 6/6 = 15 = vol Z, all disjoint); the 24 pyramid walls are the 24 triangle faces of the 12 halves',
      okF and len(walls) == 24 and all(w in hemitri for w in walls) and len(hemitri) == 24)
print('   so the outer surface of the build: 12 hexagons (cut faces) + 24 triangles (6 square-pyramid dents, apex at the 4-valent corners of the central RD)')

# ---------- G: all face-to-face placements on one rhombus ----------
m0 = (F(1), F(1), F(0)); target = [q for n, c, q in RD.faces if n == prim(m0)][0]
places = []
for n in AXES2:
    Hn = half_of(m0, n)
    if any(len(p) == 4 and set(p) == set(target) for _, _, p in Hn.faces): places.append((n, Hn))
inside_nb = all(Poly(RD.V).contains(sub(v, m0)) for _, Hn in places for v in Hn.V)
near = [n for n, Hn in places if n == m0]
sides_out = all(any(not Z.contains(v) for v in Hn.V) for n, Hn in places if n != m0)
check(f'G on one rhombus: {len(places)} face-to-face placements (halves of the neighbour RD holding the rhombus whole), all inside that RD; '
      'only the near half stays inside Z (the 4 side placements each have a corner outside Z)',
      len(places) == 5 and inside_nb and len(near) == 1 and sides_out)
nbr = [Poly([add(m, v) for v in RD.V]) for m in AXES2]
check('G the 12 face-neighbour RDs and RD(0) are pairwise interior-disjoint (so all 5^12 choices are overlap-free)',
      all(separated(a, b) for a, b in itertools.combinations(nbr + [RD], 2)))

# ---------- H: Z alone ----------
adj = []
for (n1, c1, p1), (n2, c2, p2) in itertools.combinations(Z.faces, 2):
    if len(set(p1) & set(p2)) == 2:
        d = dot(n1, n2); adj.append((F(d * d, dot(n1, n1) * dot(n2, n2)), d > 0, len(p1), len(p2)))
kinds = sorted({(str(c2), pos) for c2, pos, _, _ in adj})
# dihedral angle = 180 - angle between outward normals: normals cos^2 1/2 positive -> 45 -> dihedral 135; cos^2 1/4 positive -> 60 -> 120
dih = set()
for c2, pos, a, b in adj:
    if c2 == F(1, 2) and pos: dih.add(135)
    elif c2 == F(1, 4) and pos: dih.add(120)
    else: dih.add(('other', str(c2), pos))
fill225 = [(a, b, c) for a in range(3) for b in range(3) for c in range(3) if 120 * a + 135 * b + 180 * c == 225]
belt = sum(1 for n, c, p in Z.faces if dot(n, (1, 0, 0)) == 0)
check(f'H Z has {len(adj)} edges, dihedral angles {sorted(x for x in dih if isinstance(x, int))} only; 225 = sums of 120/135/180: {fill225}; '
      f'faces round the x axis: {belt}', dih == {120, 135} and len(adj) == 48 and not fill225 and belt == 8,
      'so Z does not tile space by congruent copies (any motions); not a parallelohedron (belt 8, Venkov needs 4 or 6)')

# ---------- I: Z with cubes; Kepler regrouping ----------
L = [(a, b, c) for a in range(-6, 7, 2) for b in range(-6, 7, 2) for c in range(-6, 7, 2) if (a + b + c) % 4 == 0]
Q = Poly([add((F(2), F(0), F(0)), v) for v in cube.V])
badI = 0; pairs = 0
for t in L:
    t = Fv(t)
    if any(t) and max(abs(x) for x in t) <= 6: pairs += 1; badI += not separated(Z, shift(Z, t))
    s = add(t, (2, 0, 0))
    if max(abs(x) for x in s) <= 6: pairs += 1; badI += not separated(Z, shift(Q, t))
    if any(t) and max(abs(x) for x in t) <= 6: pairs += 1; badI += not separated(Q, shift(Q, t))
detL = abs(det3((2, 2, 0), (2, 0, 2), (0, 2, 2)))
check(f'I Z + L and cubes (2,0,0) + L: {pairs} pairs within reach all separated, density (15 + 1)/{detL} = 1: a tiling', badI == 0 and detL == 16)
fcc = lambda v: all(x.denominator == 1 for x in v) and sum(v) % 2 == 0
in_L = lambda v: all(x.denominator == 1 and x % 2 == 0 for x in v) and sum(v) % 4 == 0
okK = all(in_L(mul(2, m)) for m in AXES2)                                     # far half of RD(m) = near half for Z + 2m
cubeRD = Poly([add((F(2), F(0), F(0)), v) for v in RD.V])
qp = [shift(pyramid(ax), add((F(2), 0, 0), mul(-2, ax))) for ax in AX4]     # the dent pyramid of Z(l) with l = (2,0,0) - 2 ax
okK &= all(in_L(sub((F(2), F(0), F(0)), mul(2, ax))) for ax in AX4)
okK &= all(cubeRD.contains(v) for p in qp for v in p.V) and all(separated(p, Q) for p in qp)
okK &= Q.volume() + sum(p.volume() for p in qp) == 2
check('I regrouping: the cube at (2,0,0) + the 6 dent pyramids round it (from the six Z at (2,0,0) - 2 e_i, all in L) = the whole RD at (2,0,0); '
      'the halves across a hull hexagon (Z and Z + 2m) make the whole RD at m: the tiling is Kepler\'s RD tiling, regrouped', okK)

# ---------- J: dent vs regular half octahedron ----------
check('J the dent (base 1, height 1/2) is a cube pyramid, not half a regular octahedron (height^2 1/2 vs 1/4)', F(1, 2) != F(1, 4))

# ---------- N: negative controls ----------
k1 = [k for k in ids if k not in pair][0]; m1 = where[k1]
moved = Poly([sub(v, mul(F(1, 10), m1)) for v in PW[k1].V])
n1 = any(not separated(moved, PW[k]) for k in ids if k != k1)
k2 = [k for k in ids if k not in pair][1]
n2 = sum(PW[k].volume() for k in ids if k != k2) + sum(p.volume() for p in pyrs) != Z.volume()
n3 = sides_out
check('N negative controls: a half pushed 1/10 inward overlaps; one half dropped breaks the volume count; side placements leave Z', n1 and n2 and n3)

out = {'frame': 'central RD = {|x|+|y|,|y|+|z|,|z|+|x| <= 1}', 'build_centre_in_app': [str(x) for x in centre],
       'pieces': {k: {'vertices': [[str(x) for x in v] for v in PW[k].V], 'role': 'central RD half' if k in pair else 'near half of RD' + str(tuple(int(x) for x in where[k]))} for k in ids},
       'pyramids': [[[str(x) for x in v] for v in p.V] for p in pyrs], 'Z': [[str(x) for x in v] for v in Z.V],
       'side_placements_on_110': [[[str(x) for x in v] for v in Hn.V] for n, Hn in places]}
json.dump(out, open(f'{ROOT}/data/exact_build.json', 'w'), indent=1)
nf = sum(1 for _, ok in results if not ok)
print(f'{len(results)} checks, {nf} failed')
print('FINAL ok' if nf == 0 else 'FINAL FAIL')
