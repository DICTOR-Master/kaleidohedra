"""Part V: Dirichlet regions (9-XXIII..9-XXVII, 153-127, 13-I, 13-I-0), their halves, and the 8-XXVII naming."""
import sys, itertools; sys.path.insert(0, '.')
from polylib import *
from fractions import Fraction as F
R = []
def rep(item, ok, info=''):
    R.append((item, ok)); print(('RIGHT ' if ok else 'WRONG ') + item + ('  | ' + str(info) if info else ''))
def show(name, P): s = P.symbol(); print('   ', name, s['F'], 'faces', s['E'], 'edges', s['V'], 'corners', s['sym']); return s
T = lambda s: tuple(F(x) for x in s.split())
h = F(1, 2); q = F(1, 4)
# ---- space groups (x -> R x + t), coordinates in the cubic cell, edge 1 ----
def signed_perms(det_filter):
    out = []
    for p in itertools.permutations(range(3)):
        for s in itertools.product((1, -1), repeat=3):
            M = tuple(tuple(s[i] if j == p[i] else 0 for j in range(3)) for i in range(3))
            d = (M[0][0]*(M[1][1]*M[2][2]-M[1][2]*M[2][1]) - M[0][1]*(M[1][0]*M[2][2]-M[1][2]*M[2][0]) + M[0][2]*(M[1][0]*M[2][1]-M[1][1]*M[2][0]))
            nneg = sum(1 for x in s if x < 0)
            if det_filter(d, p, s): out.append(M)
    return out
O = signed_perms(lambda d, p, s: d == 1)
Td = signed_perms(lambda d, p, s: sum(1 for x in s if x < 0) % 2 == 0)
assert len(O) == 24 and len(Td) == 24
def ap(M, t, v): return tuple(sum(M[i][j]*v[j] for j in range(3)) + t[i] for i in range(3))
Icen = [(0,0,0), (h,h,h)]; Fcen = [(0,0,0), (0,h,h), (h,0,h), (h,h,0)]
Z = (0,0,0)
def ops_symmorphic(G, cen): return [(M, c) for M in G for c in cen]
# P2_13 ops (ITA no. 198), with I centring = I2_13 (no. 199)
def P213():
    base = [((1,0,0),(0,1,0),(0,0,1)), ((-1,0,0),(0,-1,0),(0,0,1)), ((-1,0,0),(0,1,0),(0,0,-1)), ((1,0,0),(0,-1,0),(0,0,-1))]
    tr = [Z, (h,0,h), (0,h,h), (h,h,0)]
    cyc = [((1,0,0),(0,1,0),(0,0,1)), ((0,0,1),(1,0,0),(0,1,0)), ((0,1,0),(0,0,1),(1,0,0))]
    ops = []
    for C in cyc:
        for M, t in zip(base, tr):
            # op = (M, t) after C: x -> M (C x) + t
            MC = tuple(tuple(sum(M[i][k]*C[k][j] for k in range(3)) for j in range(3)) for i in range(3))
            ops.append((MC, t))
    return ops
def compose(a, b):  # a after b
    (A, s), (B, t) = a, b
    AB = tuple(tuple(sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
    return (AB, tuple(sum(A[i][k]*t[k] for k in range(3)) + s[i] for i in range(3)))
def closure(gens, cen):
    def red(op):
        M, t = op
        t = tuple(F(x) % 1 for x in t)
        # reduce modulo centring: choose lexicographically smallest representative
        reps = [tuple((x + c[i]) % 1 for i, x in enumerate(t)) for c in cen]
        return (M, min(reps))
    G = {red(((1,0,0),(0,1,0),(0,0,1)), ) if False else red((((1,0,0),(0,1,0),(0,0,1)), Z))}
    fr_ = list(G)
    while fr_:
        a = fr_.pop()
        for g in gens:
            b = red(compose(g, a))
            if b not in G:
                G.add(b); fr_.append(b)
                if len(G) > 500: raise Exception('not a finite group mod lattice')
    return [(M, t) for M, t in G]
I213 = closure(P213(), Icen)
assert len(I213) == 12, len(I213)
# I4_132 (no. 214): I2_13 and y+3/4, x+1/4, -z+1/4
g214 = (((0,1,0),(1,0,0),(0,0,-1)), (F(3,4), F(1,4), F(1,4)))
I4132 = closure(P213() + [g214], Icen); assert len(I4132) == 24, len(I4132)
I432 = closure([(M, Z) for M in O], Icen); assert len(I432) == 24
I43m = closure([(M, Z) for M in Td], Icen); assert len(I43m) == 24
inv = (((-1,0,0),(0,-1,0),(0,0,-1)), (h,h,h))
Fm3c = closure([(M, Z) for M in O] + [inv], Fcen); assert len(Fm3c) == 48, len(Fm3c)
groups = {'I2_13 (199)': (I213, Icen), 'I4_132 (214)': (I4132, Icen), 'I432 (211)': (I432, Icen), 'I-43m (217)': (I43m, Icen), 'Fm-3c (226)': (Fm3c, Fcen)}
def orbit(p, ops, cen, rng=2):
    pts = set()
    for M, t in ops:
        for c in cen:
            b = ap(M, t, p); b = tuple(x + c[i] for i, x in enumerate(b))
            for n in itertools.product(range(-rng, rng + 1), repeat=3):
                pts.add(tuple(b[i] + n[i] for i in range(3)))
    return pts
def dirichlet_check(P, p, pts, G=(1, 1, 1)):
    """P equals the Dirichlet region of p among pts (metric diag G), exactly: p in P, every Lean facet plane is a bisector of p
    and an orbit point, and every bisector half-space contains every corner of P."""
    p = tuple(map(F, p)); G = tuple(map(F, G))
    bis = []
    for qq in pts:
        if qq == p: continue
        n = tuple(G[i]*(qq[i] - p[i]) for i in range(3))
        d = sum(G[i]*(qq[i]**2 - p[i]**2) for i in range(3)) / 2
        bis.append(canon(n, d))
    bset = set(bis)
    inside = all(dot(n, p) < d for n, d in P.planes)
    facets_are_bisectors = all(pl in bset for pl in P.planes)
    corners_ok = all(dot(n, v) <= d for n, d in bset for v in P.verts)
    return inside, facets_are_bisectors, corners_ok, len(P.planes)
def koch(name, pts, p, grp, sym, nC, nE, extra=''):
    P = hull([T(s) for s in pts])
    ops, cen = groups[grp]
    orb = orbit(tuple(map(F, p)), ops, cen)
    a, b, c, nf = dirichlet_check(P, p, orb)
    s = show(name, P)
    n_cell = len({tuple(x % 1 for x in ap(M, t, tuple(map(F, p)))) for M, t in ops for _ in [0]})
    rep('%s: the Dirichlet region of %s in its orbit under %s (cell edge 1)%s' % (name, p, grp, extra), a and b and c, (a, b, c))
    rep('%s: %d corners, %d edges, %s' % (name, nC, nE, sym), s['V'] == nC and s['E'] == nE and s['sym'] == sym, s['sym'])
    return P, n_cell
K23 = ['-3/8 -1/8 1/8','-3/8 1/8 3/8','-1/8 -1/8 -1/8','-1/8 -1/8 3/8','-1/8 1/8 1/8','-1/8 1/8 5/8','1/8 -1/8 1/8','1/8 -1/8 3/8','1/8 1/8 1/8','1/8 1/8 3/8']
K24 = ['-1/8 1/4 3/8','0 0 0','0 0 1/2','0 1/2 1/2','1/8 1/4 5/8','1/8 3/8 1/4','1/4 1/8 3/8','1/2 1/2 1/2']
K25 = ['-1/20 3/20 1/4','0 0 0','0 0 1/2','0 1/4 1/4','1/20 1/4 3/20','1/20 1/4 7/20','3/20 1/20 1/4','1/4 1/4 1/4']
K26 = ['-1/7 3/7 3/7','0 0 0','0 1/4 1/2','0 1/2 1/4','0 1/2 1/2','1/14 1/14 5/14','1/14 5/14 1/14','1/7 3/7 4/7','1/7 4/7 3/7','1/2 1/2 1/2']
K27 = ['-1/5 1/5 1/5','-3/22 3/22 5/11','0 0 0','0 0 1/2','0 1/4 1/2','1/22 4/11 4/11','3/22 -3/22 5/11','3/22 3/22 6/11','1/5 -1/5 1/5','1/4 0 1/2','3/10 3/10 3/10','4/11 1/22 4/11']
KA = ['-1/3 -1/6 1/6','-5/16 0 1/4','-1/4 -1/4 1/4','-1/4 -3/16 0','-1/4 0 0','-1/4 1/4 1/4','-1/6 -1/6 -1/6','0 -1/4 0','1/4 -1/4 1/4','1/4 1/4 1/4']
P23, _ = koch('9-XXIII (Koch 9/10-1)', K23, (0, 0, q), 'I4_132 (214)', '234-46', 10, 17)
P24, _ = koch('9-XXIV (Koch 9/8-1)', K24, (F(1,12), q, F(5,12)), 'I432 (211)', '36-224', 8, 15)
P25, _ = koch('9-XXV (Koch 9/8-2)', K25, (F(1,12), F(1,6), q), 'Fm-3c (226)', '36-305', 8, 15, ', origin at a point 432')
P26, _ = koch('9-XXVI (Koch 9/10-2)', K26, (F(1,12), F(1,3), F(1,3)), 'I-43m (217)', '72-127', 10, 17)
P27, _ = koch('9-XXVII (Koch 9/12-2)', K27, (F(1,12), F(1,12), q), 'I-43m (217)', '1080-2(10)', 12, 19)
PA, _ = koch('153-127', KA, (0, 0, F(1,8)), 'I2_13 (199)', '153-127', 10, 17)
# orbit counts per primitive cell (headers: 12, 12, 24, 12, 12, 12)
for name, p, grp, nexp in (('9-XXIII', (0,0,q), 'I4_132 (214)', 12), ('9-XXIV', (F(1,12),q,F(5,12)), 'I432 (211)', 12), ('9-XXV', (F(1,12),F(1,6),q), 'Fm-3c (226)', 24),
                           ('9-XXVI', (F(1,12),F(1,3),F(1,3)), 'I-43m (217)', 12), ('9-XXVII', (F(1,12),F(1,12),q), 'I-43m (217)', 12), ('153-127', (0,0,F(1,8)), 'I2_13 (199)', 12)):
    ops, cen = groups[grp]
    conv = {tuple((x + c[i]) % 1 for i, x in enumerate(ap(M, t, p))) for M, t in ops for c in cen}
    n = len(conv) // len(cen)
    rep('%s: %d points of the orbit in a primitive cell' % (name, nexp), n == nexp, n)
# volumes: Dirichlet region volume = primitive cell volume / points per primitive cell
for name, P, grp, n in (('9-XXIII', P23, 'I', 12), ('9-XXIV', P24, 'I', 12), ('9-XXV', P25, 'F', 24), ('9-XXVI', P26, 'I', 12), ('9-XXVII', P27, 'I', 12), ('153-127', PA, 'I', 12)):
    vc = F(1, 2) if grp == 'I' else F(1, 4)
    rep('%s volume = primitive cell / %d' % (name, n), P.volume() * n == vc, P.volume())
# halves
def half_check(name, P, n, d, nE, sym):
    c, ax = twofold_axes(P)
    on_axis_plane = any(dot(a, n) == 0 for a in ax) and dot(c, n) == d
    Q = cut(P, (n, d)); s = show(name, Q)
    rep('%s: the half by the plane %s.x = %s through its 2-fold axis (axes %s, centre %s)%s' % (name, n, d, ax, c, (', %d edges, %s' % (nE, sym)) if nE else ''),
        on_axis_plane and 2*Q.volume() == P.volume() and (nE is None or (s['E'] == nE and s['sym'] == sym)), s['sym'])
half_check('9-XXVIII = 9-XXIII by y = 0', P23, (0,1,0), 0, None, None)
half_check('9-XXIX = 9-XXIV by 2x + y + 2z = 5/4', P24, (2,1,2), F(5,4), None, None)
half_check('11124-2(10) = 9-XXIII by -2y + z = 1/4', P23, (0,-2,1), q, 19, '11124-2(10)')
half_check('10053-119 = 9-XXIV by x - y + z = 1/4', P24, (1,-1,1), q, 18, '10053-119')
# ---- 13-I, 13-I-0 ----
def p4g_layers(a, h2):
    a = F(a); base = [(a, h - a, 0), (a - h, a, 1), (-a, a - h, 0), (h - a, -a, 1)]  # third coordinate z/h
    pts = set()
    for b in base:
        for n in itertools.product(range(-2, 3), range(-2, 3), range(-2, 3)):
            pts.add((b[0] + n[0], b[1] + n[1], F(b[2]) + 2*n[2]))
    return pts
C13 = ['-13/80 27/80 0','-7/80 33/80 -1','-7/80 33/80 1','-3/50 3/100 0','0 0 -1/2','0 0 1/2','3/100 3/50 -1','3/100 3/50 1','3/50 -3/100 0','7/80 47/80 -1','7/80 47/80 1','13/80 53/80 0','27/80 13/80 -1','27/80 13/80 1','33/80 7/80 0','11/25 47/100 -1','11/25 47/100 1','47/100 14/25 0','1/2 1/2 -1/2','1/2 1/2 1/2','53/100 11/25 0']
C130 = ['-1/3 1/6 0','-3/10 1/10 0','0 0 -1/2','0 0 1/2','0 1/2 -1','0 1/2 1','1/10 3/10 -1','1/10 3/10 1','1/6 1/3 -1','1/6 1/3 1','1/5 2/5 -1','1/5 2/5 1','3/10 -1/10 0','1/3 5/6 0','2/5 4/5 0','1/2 0 0','1/2 1/2 -1/2','1/2 1/2 1/2','3/5 1/5 0']
for name, pts, a, h2, p, sym, nC, nE in (('13-I', C13, F(1,6), F(1,20), (F(1,6), F(1,3), 0), '1(10)20-1(20)', 21, 32), ('13-I-0', C130, F(1,8), F(1,4), (F(1,8), F(3,8), 0), '850-3(16)', 19, 30)):
    P = hull([T(s) for s in pts])
    a1, b1, c1, nf = dirichlet_check(P, p, p4g_layers(a, h2), (1, 1, h2))
    s = show(name, P)
    rep('%s: Dirichlet region of %s in the layered p4g orbit (a = %s, h^2 = %s), coordinates (x, y, z/h)' % (name, p, a, h2), a1 and b1 and c1, (a1, b1, c1))
    rep('%s: %d corners, %d edges, %s' % (name, nC, nE, sym), s['V'] == nC and s['E'] == nE and s['sym'] == sym, s['sym'])
    rep('%s: lattice (1,0,0),(0,1,0),(0,0,2) with 4 motions: covolume 2 = 4 x volume (z/h units)' % name, 4 * P.volume() == 2, P.volume())
    rep('%s: mirror z = 0' % name, keeps(P, lambda v: (v[0], v[1], -v[2])))
    rep('%s: mirror x + y = 1/2' % name, keeps(P, lambda v: (h - v[1], h - v[0], v[2])))
    Q1 = cut(P, ((0,0,1),0)); Q2 = cut(P, ((1,1,0),h))
    show(name + ' half z<=0', Q1); show(name + ' half x+y<=1/2', Q2)
    rep('%s halves are halves' % name, 2*Q1.volume() == P.volume() == 2*Q2.volume())
    if name == '13-I-0': rep('the point (1/8, 3/8, 0) is the first p4g point (a, 1/2 - a) at a = 1/8', p == (a, h - a, 0))
    else: rep('the point (1/6, 1/3, 0) is (a, 1/2 - a) at a = 1/6', p == (a, h - a, 0))
print('SUMMARY', sum(1 for _, o in R if o), 'RIGHT', sum(1 for _, o in R if not o), 'WRONG')
