"""Fable area 2 (29 Dec 2026): the 1979 printing faults, settled by exact builds. Goldberg 1979, "two layers of hexagonal
prisms" with a corrugated interface (Fig. 1): 14-IV (double Fejes Toth cell, parallel ridges), 14-V (crossed ridges), 14-V-0,
13-II (bee-cell joined with a Fejes Toth cell), 13-II-0, 13-IV (half of 14-IV by a plane cutting ten faces).
Member built: layers of the hexagonal lattice L at distance d, each layer shifted against the one below; the interface is the
set of points equidistant from the two layers. Over a lower hexagon it is the minimum of the planes bisecting the centre and
the upper centres (concave), over an upper hexagon the maximum (convex), so the cell of a centre is
   { p in its hexagon,  bottom(p) <= z <= top(p) },   a convex polytope given by half-spaces,
and the cells of one slab fill the slab between two interfaces: they fill space for every d with bottom <= top (no Voronoi
argument needed, so the -0 members, where six or three prism edges have length 0, are covered).
Coordinates: lattice coordinates (u, v) of p = u a1 + v a2, form Q = u^2 + uv + v^2, and w = d z; the squared length is
Q(u, v) + w^2 / delta with delta = d^2. Everything is rational in delta (the true solid is the image under w -> w / d).
Half-space of a neighbour centre (c, +-d):  2 B(p, c) +- 2 w <= Q(c) + delta.
Shifts: Fejes Toth = half a lattice step (three directions a1/2, a2/2, (a1+a2)/2: the ridge directions); bee = a hexagon
corner (two kinds). Controls: bee/bee must give 12-VI's printed row (12 quadrilaterals, 24 edges, vertices 6 and 8);
Fejes Toth parallel must give 14-IV's printed row; a row test that must FAIL on a wrong row. With Claude (Anthropic)."""
import sys, itertools
from fractions import Fraction as Fr
from fa_lib import *
def B2(p, c): return 2*p[0]*c[0] + p[0]*c[1] + p[1]*c[0] + 2*p[1]*c[1]          # 2 B(p, c)
def Q(c): return c[0]*c[0] + c[0]*c[1] + c[1]*c[1]
NB = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, -1), (-1, 1)]
H2 = {'a1': (Fr(1, 2), Fr(0)), 'a2': (Fr(0), Fr(1, 2)), 'a3': (Fr(1, 2), Fr(1, 2))}
BEE = {'b+': (Fr(1, 3), Fr(1, 3)), 'b-': (Fr(2, 3), Fr(2, 3))}
SH = dict(H2); SH.update(BEE)
def cell(top, bot, delta, centre=(Fr(0), Fr(0)), w0=Fr(0)):
    """cell of the centre (centre, w0/d) : lateral walls, top cap by shift `top`, bottom cap by shift `bot`"""
    H = []
    for l in NB: H.append((B2((1, 0), l), B2((0, 1), l), Fr(0), Fr(1) + B2(centre, l)))
    R = range(-2, 3)
    for sgn, s in ((1, top), (-1, bot)):
        for i, j in itertools.product(R, R):
            c = (s[0] + i, s[1] + j)                                   # neighbour centre relative to this centre
            # 2B(p - centre, c) + 2 sgn (w - w0) <= Q(c) + delta
            H.append((B2((1, 0), c), B2((0, 1), c), Fr(2 * sgn), Q(c) + delta + B2(centre, c) + 2 * sgn * w0))
    return Poly(H)
def gram(delta): return [[Fr(1), Fr(1, 2), Fr(0)], [Fr(1, 2), Fr(1), Fr(0)], [Fr(0), Fr(0), 1 / Fr(delta)]]
def prism_edges(P):
    """lengths (in w) of the edges parallel to the prism axis"""
    return sorted(abs(p[2] - q[2]) for p, q in P.E if p[0] == q[0] and p[1] == q[1])
ok = True
def check(name, P, want=None, must_fail=False):
    global ok
    r = P.row(); res = ''
    if want is not None:
        hit = (P.key()[0], tuple(P.sizes()), len(P.E), tuple(sorted(P.deg.values()))) == want
        res = ('  = row tested' if hit else '  DIFFERS from the row tested') + (' (control that must fail: %s)' % ('fails, good' if not hit else 'PASSES, BAD') if must_fail else '')
        ok &= (hit != must_fail)
    print(f'{name}: {r}{res}'); return P
def want(sizes, degs, E): return (len(sizes), tuple(sorted(sizes, reverse=True)), E, tuple(sorted(degs)))
d1 = Fr(1)                                                               # delta = 1 (d = 1): all prism edges positive
print('== controls')
P12 = check('12-VI  bee / bee (delta 1)', cell(BEE['b+'], BEE['b+'], d1), want([4]*12, [4]*6 + [3]*8, 24))
P14 = check('14-IV  Fejes Toth, parallel ridges (a1 / a1)', cell(H2['a1'], H2['a1'], d1), want([6]*8 + [4]*6, [3]*24, 36))
check('14-IV against the row PRINTED for 14-V (6,4,4; 32 edges; 20 corners)', P14, want([6]*6 + [5]*4 + [4]*4, [3]*20, 32), must_fail=True)
print('== 14-V: crossed ridges')
V = {}
for t, b in (('a1', 'a2'), ('a1', 'a3'), ('a2', 'a3'), ('a2', 'a1')):
    V[t, b] = check(f'14-V  top {t} / bottom {b}', cell(H2[t], H2[b], d1), want([6]*6 + [5]*4 + [4]*4, [3]*24, 36))
P = V['a1', 'a2']
print('   printed row for 14-V: faces 0,0,6,4,4,0 (as built); vertices 0,0,0,20 and 32 edges: built 0,0,0,24 and 36')
print('   handshake of the printed faces: 6*6 + 4*5 + 4*4 =', 6*6 + 4*5 + 4*4, '= 2 * 36; printed 2E = 64; Euler with printed V, E: 20 - 32 + 14 =', 20 - 32 + 14)
G = gram(d1)
iso = isometries(P, P, G); print('   symmetries of 14-V (delta 1):', len(iso), 'proper', sum(1 for x in iso if x[2] > 0), 'improper', sum(1 for x in iso if x[2] < 0))
i2 = isometries(P, V['a1', 'a3'], G); print('   14-V(a1/a2) onto 14-V(a1/a3): proper', sum(1 for x in i2 if x[2] > 0), 'improper', sum(1 for x in i2 if x[2] < 0))
i3 = isometries(P, V['a2', 'a3'], G); print('   14-V(a1/a2) onto 14-V(a2/a3): proper', sum(1 for x in i3 if x[2] > 0), 'improper', sum(1 for x in i3 if x[2] < 0))
i4 = isometries(P, V['a2', 'a1'], G); print('   14-V(a1/a2) onto 14-V(a2/a1): proper', sum(1 for x in i4 if x[2] > 0), 'improper', sum(1 for x in i4 if x[2] < 0))
ok &= len(iso) == 4 and all(x[2] > 0 for x in iso) and all(x[2] < 0 for x in i2) and len(i2) > 0 and any(x[2] > 0 for x in i3) and all(x[2] < 0 for x in i4) and len(i4) > 0
i14 = isometries(P14, P14, G); print('   symmetries of 14-IV (delta 1):', len(i14), 'improper', sum(1 for x in i14 if x[2] < 0))
print('== 14-V-0: prism edges reduced to zero')
print('   prism edge lengths (w) at delta 1:', [str(x) for x in prism_edges(P)])
for dl in (Fr(1, 2), Fr(1, 3), Fr(1, 4)):
    Pz = cell(H2['a1'], H2['a2'], dl); print(f'   delta {dl}: prism edges {[str(x) for x in prism_edges(Pz)]}  {Pz.row()}')
P0 = cell(H2['a1'], H2['a2'], Fr(1, 4)); ok &= prism_edges(P0) == [] and P0.key() == want([6]*4 + [4]*6 + [3]*4, [4]*6 + [3]*12, 30)
print('   14-V-0 (delta 1/4, d = 1/2):', P0.row()); print('   symmetries:', [x[2] for x in isometries(P0, P0, gram(Fr(1, 4)))])
E0 = cell(H2['a1'], H2['a1'], Fr(1, 4)); print('   same delta, parallel ridges (14-IV-0):', E0.row(), ' (the elongated dodecahedron: 12 faces)')
ok &= E0.key() == want([6]*4 + [4]*8, [4]*2 + [3]*16, 28)
print('== 13-II: bee-cell joined with a Fejes Toth cell')
T = {}
for t in ('b+', 'b-'):
    for b in ('a1', 'a2', 'a3'):
        T[t, b] = check(f'13-II  top {t} / bottom {b}', cell(BEE[t], H2[b], d1), want([6]*2 + [5]*4 + [4]*7, [4]*3 + [3]*16, 30))
P13 = T['b+', 'a1']
check('13-II against the PRINTED row (2,6,5; 31 edges; as 20 corners 0,0,2,18)', P13, want([6]*2 + [5]*6 + [4]*5, [4]*2 + [3]*18, 31), must_fail=True)
i5 = isometries(P13, P13, G); print('   symmetries of 13-II:', [x[2] for x in i5])
for k in T:
    ii = isometries(P13, T[k], G); print('   13-II(b+/a1) onto', k, ': proper', sum(1 for x in ii if x[2] > 0), 'improper', sum(1 for x in ii if x[2] < 0)); ok &= len(ii) > 0
print('   prism edge lengths (w) at delta 1:', [str(x) for x in prism_edges(P13)])
dz = Fr(7, 24); Pz = cell(BEE['b+'], H2['a1'], dz)
print(f'== 13-II-0 (delta {dz}): prism edges {[str(x) for x in prism_edges(Pz)]}'); print('   13-II-0:', Pz.row())
ok &= len(prism_edges(Pz)) == 3 and Pz.key() == want([6]*2 + [4]*9 + [3]*2, [4]*6 + [3]*10, 27)
# which faces changed: lateral faces of 13-II and 13-II-0 by size
def lateral(Pm): return sorted(len(f) for f, h in zip(Pm.faces, Pm.planes) if h[2] == 0)
print('   lateral faces 13-II:', lateral(P13), '-> 13-II-0:', lateral(Pz), ' (text: two quadrilaterals become triangles, four pentagons quadrilaterals)')
print('   lateral faces 14-V:', lateral(P), '-> 14-V-0:', lateral(P0), ' (text: "the six pentagons become triangles")')
ok &= lateral(P13) == [4, 4, 5, 5, 5, 5] and lateral(Pz) == [3, 3, 4, 4, 4, 4] and lateral(P) == [5, 5, 5, 5, 6, 6] and lateral(P0) == [3, 3, 3, 3, 4, 4]
print('== stackings (cells of one period, all layers; each cell rebuilt at its own centre and compared)')
def stack(seq, delta, label):
    """seq = interface shifts layer i -> i+1 over one period; cell i has bottom -seq[i-1], top seq[i]"""
    global ok
    n = len(seq); s = (Fr(0), Fr(0)); cells = []
    tot = tuple(sum(SH[x][k] for x in seq) for k in (0, 1)); ok &= all(x.denominator == 1 for x in tot)
    for i in range(n):
        top = SH[seq[i]]; bt = SH[seq[i - 1]]; bot = (-bt[0], -bt[1])
        cells.append(cell(top, bot, delta, centre=s, w0=delta * i)); s = (s[0] + top[0], s[1] + top[1])
    Gm = gram(delta); res = []
    for i in range(1, n):
        ii = isometries(cells[0], cells[i], Gm); res.append((sum(1 for x in ii if x[2] > 0), sum(1 for x in ii if x[2] < 0)))
    # each cell has the volume of its hexagon times the layer distance (in these coordinates: area 1 times delta)
    vols = [c.volume() for c in cells]; ok &= all(v == delta for v in vols)
    print(f'   {label}: period {n} layers, shifts sum to a lattice vector {tuple(str(x) for x in tot)}; cell 0 {cells[0].row()}')
    print(f'      cell 0 onto cells 1..{n-1} (proper, improper isometries): {res}; volumes {[str(v) for v in vols]} (hexagon x layer distance = {delta})')
    ok &= all(a + b > 0 for a, b in res); return res
stack(['a1', 'a1'], d1, '14-IV, parallel')
r = stack(['a1', 'a2', 'a1', 'a2'], d1, '14-V, two ridge directions alternating (Goldberg: two layers)'); 
r3 = stack(['a1', 'a2', 'a3'], d1, '14-V, three ridge directions in turn (helix)'); ok &= all(a > 0 for a, b in r3)
stack(['a1', 'a2', 'a3'], Fr(1, 4), '14-V-0, helix')
stack(['a1', 'a2', 'a1', 'a2'], Fr(1, 4), '14-V-0, alternating')
r4 = stack(['b+', 'a1', 'b-', 'a1'], d1, '13-II: interfaces bee, Fejes Toth, bee, Fejes Toth')
stack(['b+', 'a1', 'b-', 'a1'], Fr(7, 24), '13-II-0')
print('== rows do not depend on the layer distance (delta 1/2, 1, 4)')
for nm, t, b in (('14-IV', 'a1', 'a1'), ('14-V', 'a1', 'a2'), ('13-II', 'b+', 'a1')):
    ks = [cell(SH[t], SH[b], dl).key() for dl in (Fr(1, 2), Fr(1), Fr(4))]; print('  ', nm, 'same row:', len(set(ks)) == 1); ok &= len(set(ks)) == 1
print('== 13-IV: 14-IV cut into two congruent parts by a plane which cuts ten of its faces')
C = P14; ok &= all(tuple(-x for x in p) in set(C.V) for p in C.V)
print('   14-IV is centrally symmetric about its centre:', all(tuple(-x for x in p) in set(C.V) for p in C.V))
vd = []
for p in C.V:
    if tuple(-x for x in p) not in vd: vd.append(p)
def half(n): return Poly(list(C.planes) + [(n[0], n[1], n[2], Fr(0))])
def ncut(n): return sum(1 for f in C.faces if any(dot(n, p) > 0 for p in f) and any(dot(n, p) < 0 for p in f))
def same_dir(a, b): return not any(cross(a, b)) and dot(a, b) > 0
def sectors(w):
    K = [k for k, v in enumerate(vd) if dot(v, w) == 0]; rays = []
    for k in K:
        r = cross(w, vd[k])
        for q in (r, tuple(-x for x in r)):
            if not any(same_dir(q, x) for x in rays): rays.append(q)
    e = rays[0]
    def ang(r):
        o = det3(w, e, r); h = 0 if (o > 0 or (o == 0 and same_dir(e, r))) else 1; return h
    import functools
    def cmp(a, b):
        ha, hb = ang(a), ang(b)
        if ha != hb: return ha - hb
        o = det3(w, a, b); return -1 if o > 0 else (1 if o < 0 else 0)
    rays.sort(key=functools.cmp_to_key(cmp)); out = []
    for i in range(len(rays)):
        dl = add(rays[i], rays[(i + 1) % len(rays)]); m = min(abs(dot(w, v)) for k, v in enumerate(vd) if k not in K)
        N = max(abs(dot(dl, v)) for v in vd) / m + 1; out.append(tuple(N * w[j] + dl[j] for j in range(3)))
    return out
cells_ = {}
for i, j in itertools.combinations(range(len(vd)), 2):
    w0 = cross(vd[i], vd[j])
    if not any(w0): continue
    for w in (w0, tuple(-x for x in w0)):
        for n in sectors(w):
            sg = tuple(1 if dot(n, v) > 0 else -1 for v in vd); assert all(dot(n, v) != 0 for v in vd)
            cells_.setdefault(sg, n)
print('   central planes through no corner: classes by the side of each of the 12 corner pairs:', len(cells_), '(with both sides of each plane)')
types = {}
for sg, n in cells_.items():
    Hf = half(n); k = (ncut(n), Hf.row()); types.setdefault(k, []).append(n)
for (nc, r), L in sorted(types.items()): print(f'   cuts {nc} faces: {len(L):3d} classes  {r}')
ten = [(r, L) for (nc, r), L in types.items() if nc == 10]
ok &= all('E 33 V 22' in r and 'F 13' in r for r, L in ten)
gold = (7, 5, 0); Hg = half(gold); Hm = half((-7, -5, 0))
print('   Goldberg Fig. 8 (plan view): plane through the prism axis, leaving the hexagon a quarter of a side from a rhomb corner: normal (7, 5, 0)')
print('   cuts', ncut(gold), 'faces;', Hg.row(), '; sizes', Hg.sizes())
ig = isometries(Hg, Hm, G); print('   the two parts: proper isometries', sum(1 for x in ig if x[2] > 0), 'improper', sum(1 for x in ig if x[2] < 0), '(half-turn about the prism axis)')
ok &= ncut(gold) == 10 and Hg.sizes() == [10, 7, 7, 6, 6, 5, 5, 4, 4, 3, 3, 3, 3] and len(Hg.E) == 33 and sorted(Hg.deg.values()) == [3] * 22 and any(x[2] > 0 for x in ig)
print('   printed row 13-IV: 1,0,0,2,2,2,2,4 read as decagons..triangles; vertices 0,0,0,22; 33 edges:', 'AGREES' if Hg.sizes() == [10, 7, 7, 6, 6, 5, 5, 4, 4, 3, 3, 3, 3] else 'differs')
# planes through the prism axis: all classes
crit = []
for v in vd:
    r = (v[1], -v[0], Fr(0))
    if any(r):
        for q in (r, tuple(-x for x in r)):
            if not any(same_dir(q, x) for x in crit): crit.append(q)
import functools, math
crit.sort(key=lambda r: math.atan2(float(r[1] + r[0] / 2), float(r[0])))     # float only to order the exact critical directions
ax = {}
for i in range(len(crit)):
    n = add(crit[i], crit[(i + 1) % len(crit)]); assert all(dot(n, v) != 0 for v in vd)
    ax.setdefault((ncut(n), half(n).row()), []).append(tuple(str(x) for x in n[:2]))
for (nc, r), L in sorted(ax.items()): print(f'   plane through the axis, cuts {nc} faces: {len(L)} intervals  {r}')
print('FINAL', 'ok' if ok else 'FAIL')
