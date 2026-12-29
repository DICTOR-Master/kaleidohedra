#!/usr/bin/env python3
"""Real-world parallels of the DICTO shapes: the exact checks (29 Dec 2026).
PURPOSE: decide exactly which of the proposed parallels are equalities of point sets or of solids.
 1. regular T heptahedra: sites = pyrochlore lattice (16d of Fd-3m); with the centres of the uncut tetrahedra = spinel cations
    (8a + 16d) = MgCu2; centres of the site tetrahedra (8b) = diamond net = oxygen of cubic ice, sites = its bond midpoints;
    the hexagon of every piece = one hexagon of a kagome plane.
 2. O heptahedra, tiling by bodies: body = truncated octahedron = Voronoi cell of the body-centred cubic lattice (Kelvin's cell
    with flat faces); hexagon corners = 12d of Im-3m (the corners of the sodalite cages); dihedral angles against Plateau's 120.
 3. Vacuus (fins centre-to-edge) of the five Platonic solids against Plateau's two laws.
 4. Cage arithmetic: Goldberg cages of the D and I skins against fullerene and capsid counts.
Exact: fractions; Q(sqrt5) through sympy. Run: python3 parallels_check.py (seconds)."""
import itertools, sys
from fractions import Fraction as Fr
import sympy as sp

OK = [0, 0]
def check(name, cond, info=''):
    OK[0] += 1; OK[1] += bool(cond)
    print(('ok   ' if cond else 'FAIL ') + name + ((' : ' + str(info)) if info != '' else ''), flush=True)
def head(t): print('\n=== ' + t + ' ===', flush=True)
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def sc(k, u): return tuple(k * a for a in u)
def dot(u, v): return sum(a * b for a, b in zip(u, v))
def n2(u): return dot(u, u)
H = Fr(1, 2)

# ---------------------------------------------------------------- 1. regular T heptahedra
head('1. Regular T heptahedra: pyrochlore, spinel, cubic ice, kagome')
A = [(0, 1, 1), (1, 0, 1), (1, 1, 0)]                      # steps a1, a2, a3 (cubic cell edge 2)
def cart(s): return tuple(sum(Fr(s[i]) * A[i][j] for i in range(3)) for j in range(3))
# the piece in step coordinates s: unit cell cut by s1+s2+s3 <= 3/2 (#126 Proposition 3)
tip = (0, 0, 0)
cutc = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
hexc = [p for p in itertools.permutations((1, H, 0))]
longm = [(H, 0, 0), (0, H, 0), (0, 0, H)]
piece_sites = [tip] + cutc + hexc + longm
check('piece has 10 corners and 3 long-edge sites', len(set(piece_sites)) == 13)
X = [cart(sc(Fr(3, 2), e)) for e in cutc]                  # corners of the uncut tetrahedron
ed = {n2(sub(p, q)) for p, q in itertools.combinations([(0, 0, 0)] + X, 2)}
check('uncut tetrahedron is regular', len(ed) == 1, 'edge^2 = %s' % ed)
def is_site_s(s):                                          # lattice point, or lattice point + a_i/2
    f = [Fr(x) % 1 for x in s]
    return sorted(f) in ([0, 0, 0], [0, 0, H])
check('all 13 sites of a piece are lattice points or mid-steps', all(is_site_s(s) for s in piece_sites))
check('all 4 classes occur in one piece', len({tuple(Fr(x) % 1 for x in s) for s in piece_sites}) == 4)
# the periodic site set in a box (cartesian), with a margin
R = 4
sites = set()
for i, j, k in itertools.product(range(-R, R + 1), repeat=3):
    for off in [(0, 0, 0), (H, 0, 0), (0, H, 0), (0, 0, H)]:
        sites.add(cart(add((i, j, k), off)))
core = [p for p in sites if all(abs(x) <= 2 for x in p)]
def nbrs(p, S, d2): return [q for q in S if q != p and n2(sub(p, q)) == d2]
dmin = min(n2(sub(p, q)) for p in core[:20] for q in sites if q != p)
check('nearest site distance^2 = 1/2 (cell edge 2)', dmin == H, dmin)
check('every site has 6 nearest sites', all(len(nbrs(p, sites, dmin)) == 6 for p in core), len(core))
# tetrahedra of nearest sites
tets = set()
for p in core:
    nb = nbrs(p, sites, dmin)
    for tri in itertools.combinations(nb, 3):
        if all(n2(sub(a, b)) == dmin for a, b in itertools.combinations(tri, 2)):
            tets.add(frozenset((p,) + tri))
per = {p: sum(1 for t in tets if p in t) for p in core if all(abs(x) <= 1 for x in p)}
check('every site lies in exactly 2 tetrahedra of nearest sites (corner sharing)', set(per.values()) == {2}, len(per))
cent = {tuple(sum(q[i] for q in t) / 4 for i in range(3)) for t in tets}
cc = [c for c in cent if all(abs(x) <= 1 for x in c)]
dc = min(n2(sub(p, q)) for p in cc for q in cent if q != p)
check('tetrahedron centres: 4 nearest centres each (diamond net)', all(len(nbrs(p, cent, dc)) == 4 for p in cc), 'd^2 = %s, %d centres' % (dc, len(cc)))
mids = {tuple((a + b) / 2 for a, b in zip(p, q)) for p in cc for q in nbrs(p, cent, dc)}
inner = {p for p in sites if all(abs(x) <= Fr(1, 2) for x in p)}
check('bond midpoints of the centre net are sites, and every inner site is one', mids <= sites and inner <= mids, '%d midpoints' % len(mids))
# AFLOW / International Tables positions, Fd-3m origin choice 2, in the cubic cell of edge 2
FCC = [(0, 0, 0), (0, 1, 1), (1, 0, 1), (1, 1, 0)]
def red(P): return min(tuple((P[a] + t[a]) % 2 for a in range(3)) for t in FCC)
def orbit(frs): return {red(tuple(2 * Fr(x) for x in f)) for f in frs}
W16d = orbit([(H, H, H), (Fr(1, 4), Fr(3, 4), 0), (Fr(3, 4), 0, Fr(1, 4)), (0, Fr(1, 4), Fr(3, 4))])
W16c = orbit([(0, 0, 0), (Fr(3, 4), Fr(1, 4), H), (Fr(1, 4), H, Fr(3, 4)), (H, Fr(3, 4), Fr(1, 4))])
W8a = orbit([(Fr(1, 8),) * 3, (Fr(7, 8),) * 3])
W8b = orbit([(Fr(3, 8),) * 3, (Fr(5, 8),) * 3])
check('Wyckoff sets have 4, 4, 2, 2 points per primitive cell', (len(W16d), len(W16c), len(W8a), len(W8b)) == (4, 4, 2, 2))
t0 = (1, 1, 1)
S0 = {red(add(p, t0)) for p in sites}
check('sites + (1,1,1) = 16d exactly (pyrochlore lattice; Cu of MgCu2; B of spinel)', S0 == W16d)
check('control: sites are not 16c in this frame', S0 != W16c)
unc = {red(add(cart((Fr(3, 8),) * 3), t0)), red(add(cart((Fr(5, 8),) * 3), t0))}
check('centres of the uncut tetrahedra = 8a (Mg of MgCu2; A of spinel)', unc == W8a, sorted(unc))
C0 = {red(add(c, t0)) for c in cent}
check('centres of the site tetrahedra = 8b (diamond net: oxygen of cubic ice, sites = bond midpoints)', C0 == W8b)
limb = [cart(tip)] + [cart(m) for m in longm]
check('the tip limb (tip + 3 long-edge sites) is one site tetrahedron', frozenset(limb) in tets)
# inside one closed piece: Mg and its 12 neighbours
mg = cart((Fr(3, 8),) * 3)
d12 = {n2(sub(mg, cart(s))) for s in piece_sites if s != tip}
check('the 12 sites other than the tip are equidistant from the 8a point inside (Friauf polyhedron = truncated tetrahedron)', len(d12) == 1, 'd^2 = %s = 11/64 of cell edge^2 4' % d12)
# kagome plane through the hexagon
plane = [p for p in sites if dot(p, (1, 1, 1)) == 3 and all(abs(x) <= 3 for x in p)]   # s1+s2+s3 = 3/2 <=> x+y+z = 3
pin = [p for p in plane if all(abs(x - 1) <= 1 for x in p)]
check('hexagon plane: every site has 4 in-plane nearest sites (kagome)', all(len(nbrs(p, plane, dmin)) == 4 for p in pin), len(pin))
hx = [cart(s) for s in hexc]
check('the 6 hexagon corners are sites of that plane, each with 2 nearest among them (one kagome hexagon)',
      all(p in plane for p in hx) and all(len(nbrs(p, hx, dmin)) == 2 for p in hx))
check('hexagon centre is not a site (16c)', cart((H, H, H)) not in sites and red(add(cart((H, H, H)), t0)) in W16c)
tri = [p for p in sites if dot(p, (1, 1, 1)) == 2 and all(abs(x) <= 3 for x in p)]
tin = [p for p in tri if all(abs(x - Fr(2, 3)) <= 1 for x in p)]
check('lattice planes between: triangular (6 in-plane neighbours at d^2 = 2, none nearer)',
      all(len(nbrs(p, tri, 2)) == 6 and not nbrs(p, tri, dmin) for p in tin), len(tin))

# ---------------------------------------------------------------- 2. O heptahedra: Kelvin, bcc Voronoi, sodalite
head("2. O heptahedra by bodies: truncated octahedron, bcc Voronoi cell, 12d")
signs = list(itertools.product((1, -1), repeat=3))
verts = {tuple(s[i] * p[i] for i in range(3)) for s in signs for p in hexc}
check('8 pieces round a point: 24 hexagon corners', len(verts) == 24)
planes = [((s[0], s[1], s[2]), Fr(3, 2)) for s in signs] + [(tuple(e * (i == a) for i in range(3)), Fr(1)) for a in range(3) for e in (1, -1)]
def inside(p, strict=False): return all((dot(n, p) < d) if strict else (dot(n, p) <= d) for n, d in planes)
# union of the 8 pieces = {|x_i| <= 1, |x|+|y|+|z| <= 3/2}: the piece is the part in the positive octant by definition
V = set()
for (n1, d1), (n2_, d2), (n3, d3) in itertools.combinations(planes, 3):
    M = sp.Matrix([n1, n2_, n3])
    if M.det() == 0: continue
    x = M.LUsolve(sp.Matrix([d1, d2, d3]))
    p = tuple(Fr(int(v.p), int(v.q)) for v in x)
    if inside(p): V.add(p)
check('corners of {|x_i| <= 1, |x|+|y|+|z| <= 3/2} = the 24 hexagon corners (truncated octahedron)', V == verts, len(V))
check('14 faces: 8 hexagons, 6 squares', sorted(sum(1 for v in verts if dot(n, v) == d) for n, d in planes) == [4] * 6 + [6] * 8)
edges = [(p, q) for p, q in itertools.combinations(verts, 2) if n2(sub(p, q)) == H]
check('36 edges, all of length^2 1/2', len(edges) == 36)
# Voronoi cell of the bcc lattice (cell edge 2): points with all coordinates even or all odd
G = [g for g in itertools.product(range(-6, 7), repeat=3) if len({x % 2 for x in g}) == 1 and g != (0, 0, 0)]
worst = max(dot(v, g) - Fr(n2(g), 2) for v in verts for g in G)
tight = [g for g in G if any(dot(v, g) == Fr(n2(g), 2) for v in verts)]
check('no bcc point cuts the body (|g| to 6; beyond, |v||g| < |g|^2/2 since |v|^2 = 5/4)', worst == 0)
check('the bisector planes that touch are exactly the 14 face planes', sorted(n2(g) for g in tight) == [3] * 8 + [4] * 6, len(tight))
# face plane n.x <= d is the bisector of 0 and g: g = n (hexagons, d = 3/2 = g.g/2), g = 2n (squares, 2d = 2 = g.g/2)
faceg = {(n if n2(n) == 3 else sc(2, n)) for n, d in planes}
check('each face plane is the bisector of the centre and one bcc point', all(Fr(n2(n if n2(n) == 3 else sc(2, n)), 2) == (d if n2(n) == 3 else 2 * d) for n, d in planes))
check('so the body = Voronoi cell of the bcc lattice (same 14 planes)', faceg == set(tight))
# corners of all bodies, as fractions of the cubic cell of edge 2
def redI(p): return min(tuple((p[a] / 2 + t[a]) % 1 for a in range(3)) for t in [(0, 0, 0), (H, H, H)])
allv = {redI(add(v, c)) for v in verts for c in [(0, 0, 0), (1, 1, 1), (2, 0, 0), (1, -1, 1)]}
W12d = {redI(sc(2, f)) for f in [(Fr(1, 4), 0, H), (Fr(3, 4), 0, H), (H, Fr(1, 4), 0), (H, Fr(3, 4), 0), (0, H, Fr(1, 4)), (0, H, Fr(3, 4))]}
check('corners of all bodies = 12d of Im-3m (1/4,0,1/2): 6 per primitive cell', allv == W12d and len(W12d) == 6, len(allv))
check('each corner is shared by 4 bodies', all(sum(1 for c in [g for g in G if n2(g) <= 12] + [(0, 0, 0)] if sub(v, c) in verts) == 4 for v in verts))
# dihedral angles (cos of the angle between outward normals -> interior dihedral cos = -n.n'/|n||n'|)
nh, nh2, nsq = (1, 1, 1), (1, 1, -1), (1, 0, 0)
check('hexagon-hexagon dihedral: cos = -1/3 (109.47 degrees, not 120)', Fr(-dot(nh, nh2), 3) == Fr(-1, 3))
check('hexagon-square dihedral: cos^2 = 1/3, cos < 0 (125.26 degrees, not 120)', Fr(dot(nh, nsq) ** 2, 3) == Fr(1, 3))

# ---------------------------------------------------------------- 3. Vacuus and Plateau's laws
head("3. Vacuus (fins from the centre to every edge) against Plateau's laws")
s5 = sp.sqrt(5); ph = (1 + s5) / 2
def cycs(v): return [v, (v[2], v[0], v[1]), (v[1], v[2], v[0])]
def sgn(v): return {tuple(sp.nsimplify(s[i] * v[i]) for i in range(3)) for s in signs}
SOL = {
 'tetrahedron': [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)],
 'cube': list(signs),
 'octahedron': [tuple(e * (i == a) for i in range(3)) for a in range(3) for e in (1, -1)],
 'dodecahedron': list(set().union(sgn((1, 1, 1)), *[sgn(c) for c in cycs((0, 1 / ph, ph))])),
 'icosahedron': list(set().union(*[sgn(c) for c in cycs((0, 1, ph))])),
}
def sdot(u, v): return sp.simplify(sum(a * b for a, b in zip(u, v)))
res = {}
for name, P in SOL.items():
    P = [tuple(sp.sympify(x) for x in p) for p in P]
    d2 = sorted({sp.simplify(sdot(sub(p, q), sub(p, q))) for p in P[:1] for q in P[1:]}, key=lambda z: float(z))[0]
    v = P[0]
    nb = [q for q in P if sp.simplify(sdot(sub(v, q), sub(v, q)) - d2) == 0]
    vv = sdot(v, v)
    perp = [tuple(sp.simplify(q[i] - sdot(q, v) / vv * v[i]) for i in range(3)) for q in nb]   # fin directions round the line O-v
    cosf = sorted({sp.nsimplify(sp.simplify(sdot(a, b) / sp.sqrt(sdot(a, a) * sdot(b, b)))) for a, b in itertools.combinations(perp, 2)}, key=lambda z: -float(z))[0]
    cosl = sp.nsimplify(sp.simplify(sdot(v, nb[0]) / vv))
    res[name] = (len(P), len(nb), cosf, cosl)
    print('   %-13s lines %2d, fins per line %d, cos(angle between neighbouring fins) = %s, cos(angle between neighbouring lines) = %s'
          % (name, len(P), len(nb), cosf, cosl))
law1 = {k: (r[1] == 3 and r[2] == sp.Rational(-1, 2)) for k, r in res.items()}
law2 = {k: (r[0] == 4 and r[3] == sp.Rational(-1, 3)) for k, r in res.items()}
check('law 1 (three sheets at 120 degrees on every line): tetrahedron, cube, dodecahedron only',
      [k for k in law1 if law1[k]] == ['tetrahedron', 'cube', 'dodecahedron'])
check('law 2 (four lines at arccos(-1/3) at the point): tetrahedron only', [k for k in law2 if law2[k]] == ['tetrahedron'])
check("so the tetrahedron's Vacuus is the tetrahedral cone (6 flat fins, both laws); no other Platonic Vacuus obeys both",
      [k for k in res if law1[k] and law2[k]] == ['tetrahedron'])
check('octahedron: 4 fins at 90; icosahedron: 5 fins at 72 (cos = (sqrt5-1)/4)', res['octahedron'][1:3] == (4, 0) and
      res['icosahedron'][1] == 5 and sp.simplify(res['icosahedron'][2] - (s5 - 1) / 4) == 0)

# ---------------------------------------------------------------- 4. cage arithmetic
head('4. Skins as Goldberg cages: counts against fullerenes and capsids')
def Tn(h, k): return h * h + h * k + k * k
I_T = [Tn(n + 1, 0) for n in range(4)]; D_T = [Tn(n + 1, n + 1) for n in range(4)]
check('I skins GP(n+1,0): T = 1, 4, 9, 16; pieces 20T = 20, 80, 180, 320', I_T == [1, 4, 9, 16] and [20 * t for t in I_T] == [20 * (n + 1) ** 2 for n in range(4)])
check('D skins GP(n+1,n+1): T = 3, 12, 27, 48; pieces 20T = 60, 240, 540, 960', D_T == [3, 12, 27, 48] and [20 * t for t in D_T] == [60 * (n + 1) ** 2 for n in range(4)])
check('faces 10T + 2 (12 pentagons + 10(T-1) hexagons): I 12, 42, 92, 162; D 32, 122, 272, 482',
      [10 * t + 2 for t in I_T] == [12, 42, 92, 162] and [10 * t + 2 for t in D_T] == [32, 122, 272, 482])
check('Poisson-Voronoi mean faces 48 pi^2/35 + 2 = 15.5355 (Meijering); Kelvin 14; Weaire-Phelan 27/2',
      abs(float(48 * sp.pi ** 2 / 35 + 2) - 15.5355) < 1e-4 and Fr(2 * 12 + 6 * 14, 8) == Fr(27, 2))

# ---------------------------------------------------------------- 5. Voronoi cells of the T sites + uncut centres
head('5. Voronoi cells of the T sites and uncut-tetrahedron centres (MgCu2 atoms): 12 and 16 faces')
atoms = set(sites)
for i, j, k in itertools.product(range(-R, R + 1), repeat=3):
    for f in (Fr(3, 8), Fr(5, 8)):
        atoms.add(cart((i + f, j + f, k + f)))
def solve3(rows):
    (a, b, c, d), (e, f, g, h), (i, j, k, l) = rows
    D = a * (f * k - g * j) - b * (e * k - g * i) + c * (e * j - f * i)
    if D == 0: return None
    return ((d * (f * k - g * j) - b * (h * k - g * l) + c * (h * j - f * l)) / D,
            (a * (h * k - g * l) - d * (e * k - g * i) + c * (e * l - h * i)) / D,
            (a * (f * l - h * j) - b * (e * l - h * i) + d * (e * j - f * i)) / D)
def vor(p):
    cand = sorted((q for q in atoms if q != p and n2(sub(q, p)) <= 3), key=lambda q: n2(sub(q, p)))
    pl = [(sub(q, p), Fr(n2(sub(q, p)), 2)) for q in cand]                 # (q-p).x <= |q-p|^2/2, x from p
    V = set()
    for t in itertools.combinations(pl, 3):
        x = solve3([n + (d,) for n, d in t])
        if x is not None and all(dot(n, x) <= d for n, d in pl): V.add(x)
    faces = sorted(k for k in (sum(1 for x in V if dot(n, x) == d) for n, d in pl) if k >= 3)
    rmax = max(n2(x) for x in V)
    return V, faces, rmax
cu = cart((0, 0, 0)); mgp = cart((Fr(3, 8),) * 3)
Vc, Fc, rc = vor(cu); Vm, Fm, rm = vor(mgp)
check('candidate radius is enough (4 r^2 < 3 for both cells)', 4 * rc < 3 and 4 * rm < 3, (rc, rm))
check('site (Cu) cell: 12 faces, all pentagons, 20 corners', Fc == [5] * 12 and len(Vc) == 20, Fc)
check('uncut-centre (Mg) cell: 16 faces = 12 pentagons + 4 hexagons, 28 corners', Fm == [5] * 12 + [6] * 4 and len(Vm) == 28, Fm)
def nearest_count(p, x):
    y = add(p, x); ds = sorted(n2(sub(q, y)) for q in atoms if n2(sub(q, y)) <= 1)
    return ds.count(ds[0])
check('every corner of both cells is equidistant from exactly 4 atoms', {nearest_count(cu, x) for x in Vc} == {4} and {nearest_count(mgp, x) for x in Vm} == {4})
check('per cubic cell: 16 + 8 cells, 136 corners (4 cells at each), mean faces 40/3', (16 * 20 + 8 * 28) % 4 == 0 and (16 * 20 + 8 * 28) // 4 == 136
      and Fr(16 * 12 + 8 * 16, 24) == Fr(40, 3))

print('\nFINAL %s, %d of %d checks' % ('ok' if OK[0] == OK[1] else 'FAILED', OK[1], OK[0]))
sys.exit(0 if OK[0] == OK[1] else 1)
