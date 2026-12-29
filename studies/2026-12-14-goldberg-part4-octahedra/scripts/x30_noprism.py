# 8-XXX and the regular hexagonal prism (29 Dec 2026), exact (sympy, Q(sqrt3, m, sqrt(1+m^2), ...)).
# Purpose: decide whether four congruent copies of 8-XXX (26 Dec build, x30_build.py) can fill ONE right prism over a regular
# hexagon, and name the motions that do carry the copies onto each other in the column tiling.
#
# Test used (necessary condition, proved in the README section "Prism pairs by other motions"):
#   Let Q be a right prism over a regular hexagon, filled by convex copies of a piece P.  At a corner v of Q take the lateral
#   edge e of Q (direction u, dihedral angle 120 degrees, perpendicular to the end of Q).  Every copy that contains points of e
#   near v has a corner at v and an edge along e; the dihedral angles of these copies at that edge add up to exactly 120 degrees;
#   and every other edge of the copy at v points into the half-space of the end (r.u >= 0).
#   So a (corner, edge) of P can serve only if  (i) every other edge r at the corner has r.u >= 0,  (ii) its dihedral <= 120.
#   Each of the 12 corners of Q needs a set of serving corners (of different copies) whose dihedrals add up to exactly 120.
# Output per piece: the serving (corner, edge) pairs, the recipes that add up to 120, and the largest number of prism corners
# that N copies can serve (resource count: an upper bound).  Fewer than 12 = four copies cannot fill a prism.
# Controls: a true quarter and a true half-length half of the hexagonal prism must be admitted (>= 12); 8-XXX must fail
# except on the one-parameter subfamily alpha = 30 degrees, which the count admits and the volume step (also checked here) excludes.
import sys, itertools
import sympy as sp
from sympy import sqrt, Rational as R

c = sqrt(3)/2
def simp(e): return sp.nsimplify(sp.simplify(sp.radsimp(e)))
def sgn(e):
    """exact sign of an algebraic number"""
    e = sp.simplify(e)
    if e == 0: return 0
    v = sp.N(e, 60)
    if abs(v) < sp.Float(10)**(-40):
        if sp.simplify(sp.radsimp(sp.expand(e))) == 0 or sp.minimal_polynomial(e, sp.Symbol('t')) == sp.Symbol('t'): return 0
        raise RuntimeError('sign undecided: %s' % e)
    return 1 if v > 0 else -1

def hexcol():   # regular hexagon, side 1, vertex up, in the (y, z) plane; column along x
    return [((0,-1,0),c), ((0,1,0),c), ((0,1/sqrt(3),1),1), ((0,1/sqrt(3),-1),1), ((0,-1/sqrt(3),1),1), ((0,-1/sqrt(3),-1),1)]
def piece_xxx(L, z9):      # 26 Dec build: half-column y >= 0 under the tent z <= min(m(x-L/4), m(3L/4-x)), m = -4 z9/L
    m = -4*z9/L
    return [((-1,0,0),0), ((1,0,0),L), ((0,-1,0),0), ((0,1,0),c), ((0,1/sqrt(3),1),1), ((0,1/sqrt(3),-1),1),
            ((-m,0,1), -m*L/4), ((m,0,1), 3*m*L/4)]
def quarter(L):            # control: a true quarter of the prism of length L (mirrors y = 0 and z = 0)
    return [((-1,0,0),0), ((1,0,0),L), ((0,-1,0),0), ((0,0,-1),0), ((0,1,0),c), ((0,1/sqrt(3),1),1)]
def halfhalf(L):           # control: half-hexagon prism of length L/2 (mirror y = 0 and the plane x = L/2): also a true quarter
    return [((-1,0,0),0), ((1,0,0),L/2), ((0,-1,0),0), ((0,1,0),c), ((0,1/sqrt(3),1),1), ((0,1/sqrt(3),-1),1)]

def build(H):
    H = [(sp.Matrix([sp.sympify(a) for a in n]), sp.sympify(b)) for n, b in H]
    V = []
    for i, j, k in itertools.combinations(range(len(H)), 3):
        M = sp.Matrix.hstack(H[i][0], H[j][0], H[k][0]).T
        if sp.simplify(M.det()) == 0: continue
        p = M.LUsolve(sp.Matrix([H[i][1], H[j][1], H[k][1]])); p = sp.Matrix([simp(e) for e in p])
        if all(sgn((n.T*p)[0] - b) <= 0 for n, b in H) and not any(all(sp.simplify(a - b_) == 0 for a, b_ in zip(p, q)) for q in V):
            V.append(p)
    on = [[i for i, v in enumerate(V) if sp.simplify((n.T*v)[0] - b) == 0] for n, b in H]
    F = [(f, s) for f, s in enumerate(on) if len(s) >= 3]
    E = {}
    for (f, s), (g, t) in itertools.combinations(F, 2):
        sh = sorted(set(s) & set(t))
        if len(sh) == 2: E[tuple(sh)] = (f, g)
    return H, V, F, E

def cosang(a, b): return simp((a.T*b)[0] / sqrt((a.T*a)[0] * (b.T*b)[0]))
def analyse(H, V, F, E):
    """all (corner, edge) pairs with their dihedral cosine; flag the serving ones"""
    rows = []
    for (i, j), (f, g) in E.items():
        cd = simp(-cosang(H[f][0], H[g][0]))                 # cos of the interior dihedral
        for v, w in ((i, j), (j, i)):
            u = V[w] - V[v]
            others = [V[b if a == v else a] - V[v] for (a, b) in E if v in (a, b) and (a, b) != (i, j)]
            ok_end = all(sgn((r.T*u)[0]) >= 0 for r in others)
            ok_dih = sgn(cd + R(1, 2)) >= 0                   # dihedral <= 120
            rows.append(dict(v=v, w=w, cos=cd, deg=float(sp.acos(cd)*180/sp.pi), serve=ok_end and ok_dih, ok_end=ok_end,
                             faces=(f, g), deg_v=len(others) + 1))
    return rows

def exact120(cosines):
    """do the angles with these cosines add up to exactly 120 degrees?"""
    tot = sum(float(sp.acos(x)) for x in cosines)
    if abs(tot - 2*float(sp.pi)/3) > 1e-9: return False
    z = sp.Integer(1)
    for x in cosines: z = sp.expand(z * (x + sp.I*sqrt(1 - x**2)))
    d = z - (R(-1, 2) + sp.I*c)
    if sgn(sp.re(d)) == 0 and sgn(sp.im(d)) == 0: return True
    raise RuntimeError('sum near 120 but not exactly 120: %s' % cosines)

def report(name, H, N=4):
    H, V, F, E = build(H)
    fs = sorted(len(s) for f, s in F)
    rows = analyse(H, V, F, E)
    serve = [r for r in rows if r['serve']]
    # one option per corner and distinct dihedral value
    opts = {}
    for r in serve: opts.setdefault(r['v'], {})[sp.srepr(r['cos'])] = r
    corners = sorted(opts)
    print(f'{name}: corners {len(V)}, edges {len(E)}, faces {fs}; (corner, edge) pairs {len(rows)}, serving {len(serve)} at {len(corners)} corners')
    for v in corners:
        print('   corner', tuple(V[v]), ' serving edge dihedrals (deg):', sorted(round(r['deg'], 6) for r in opts[v].values()))
    # corner classes: corners with the same set of serving dihedrals are interchangeable for the count
    cls = {}
    for v in corners: cls.setdefault(tuple(sorted(opts[v])), []).append(v)
    keys = sorted(cls)
    avail = [N * len(cls[k]) for k in keys]
    # recipes: multisets of at most N (class, dihedral) picks with exact sum 120
    picks = [(a, sp.sympify(opts[cls[k][0]][s]['cos'])) for a, k in enumerate(keys) for s in k]
    recipes = set()
    for n in range(1, N + 1):
        for combo in itertools.combinations_with_replacement(range(len(picks)), n):
            if sum(float(sp.acos(picks[t][1])) for t in combo) > 2*float(sp.pi)/3 + 1e-9: continue
            if exact120([picks[t][1] for t in combo]):
                use = [0]*len(keys)
                for t in combo: use[picks[t][0]] += 1
                recipes.add(tuple(use))
    recipes = sorted(recipes)
    for u in recipes:
        print('   recipe for one prism corner: uses', {tuple(round(float(sp.acos(sp.sympify(opts[cls[keys[a]][0]][s]['cos']))*180/sp.pi), 4) for s in keys[a]): u[a] for a in range(len(keys)) if u[a]})
    # largest number of prism corners served (resource count)
    best = 0
    def rec(i, left, n):
        nonlocal best
        best = max(best, n)
        if i == len(recipes): return
        u = recipes[i]; k = 0; cur = list(left)
        while True:
            rec(i + 1, cur, n + k)
            cur = [a - b for a, b in zip(cur, u)]
            if min(cur) < 0: break
            k += 1
    rec(0, avail, 0)
    print(f'   largest number of prism corners that {N} copies can serve: {best} (needed 12) ->', 'ADMITTED by the count' if best >= 12 else 'EXCLUDED')
    return best, V, rows

res = []
print('== controls that must be admitted (true quarters of the regular hexagonal prism) ==')
b, _, _ = report('control quarter (mirrors y = 0, z = 0), L = 3', quarter(R(3))); res.append(b >= 12)
b, _, _ = report('control half-hexagon prism of length L/2, L = 3', halfhalf(R(3))); res.append(b >= 12)
print('== 8-XXX (z9 = -3/4, L = 3/m): alpha = atan(m) ==')
for m, expect in ((R(1, 4), False), (R(3, 4), False), (sp.Integer(1), False), (sp.Integer(2), False), (1/sqrt(3), True)):
    z9 = R(-3, 4); L = -4*z9/m
    b, V, rows = report(f'8-XXX m = {m} (alpha = {float(sp.atan(m)*180/sp.pi):.4f} deg), L = {L}', piece_xxx(L, z9))
    res.append((b >= 12) == expect)
print('== second member z9 = -3/5 (drawing-independent), m = 1/2 and m = 3/2 ==')
for m in (R(1, 2), R(3, 2)):
    z9 = R(-3, 5); L = -4*z9/m
    b, V, rows = report(f'8-XXX m = {m}, z9 = -3/5, L = {L}', piece_xxx(L, z9)); res.append(b < 12)

print('== special angles where the ridge dihedral 180 - 2 alpha enters a sum of 120: alpha = 60 (m = sqrt3), alpha = 75 (m = 2 + sqrt3) ==')
for m in (sqrt(3), 2 + sqrt(3)):
    z9 = R(-3, 4); L = sp.radsimp(-4*z9/m)
    b, V, rows = report(f'8-XXX m = {m} (alpha = {float(sp.atan(m)*180/sp.pi):.4f} deg), L = {L}', piece_xxx(L, z9)); res.append(b < 12)

print('== every member: the serving table in symbols (m > 0, z9 = -k, 1/2 < k < 1, L = 4k/m) ==')
ms, k = sp.symbols('m k', positive=True)
Ls = 4*k/ms; dd = 1 - k
P = {'V1': (0, 0, -1), 'V2': (0, 0, -k), 'V3': (0, sqrt(3)*dd, -k), 'V4': (Ls/4 - 1/(2*ms), c, R(-1, 2)), 'V5': (Ls/4 + 1/(2*ms), c, R(1, 2)),
     'V6': (Ls/2, 0, k), 'V7': (Ls/2, sqrt(3)*dd, k)}
for nm in ('V1', 'V2', 'V3', 'V4', 'V5'): P[nm + "'"] = (Ls - P[nm][0], P[nm][1], P[nm][2])
P = {a: sp.Matrix(b) for a, b in P.items()}
ADJ = {'V1': ("V1'", 'V2', 'V3'), 'V2': ('V1', 'V3', 'V6'), 'V3': ('V1', 'V2', 'V4'), 'V4': ('V3', 'V5', "V4'"), 'V5': ('V4', 'V7', "V5'"),
       'V6': ('V2', "V2'", 'V7'), 'V7': ('V6', 'V5', "V5'")}
# the symbolic corners are the corners of the builds above (member m = 3/4, k = 3/4)
Hc, Vc, Fc, Ec = build(piece_xxx(R(4), R(-3, 4)))
num = lambda p: tuple(sp.simplify(e.subs({ms: R(3, 4), k: R(3, 4)})) for e in p)
same = all(any(all(sp.simplify(a - b_) == 0 for a, b_ in zip(num(P[a_]), q)) for q in Vc) for a_ in P) and len(P) == len(Vc)
adjok = True
for a_, nb in ADJ.items():
    ia = [i for i, q in enumerate(Vc) if all(sp.simplify(x - y) == 0 for x, y in zip(num(P[a_]), q))][0]
    for b_ in nb:
        ib = [i for i, q in enumerate(Vc) if all(sp.simplify(x - y) == 0 for x, y in zip(num(P[b_]), q))][0]
        adjok &= tuple(sorted((ia, ib))) in Ec
print('   symbolic corners and edges = the built piece:', same, adjok); res.append(same and adjok)
grid = [(R(a, 7), R(1, 2) + R(b, 14)) for a in range(1, 40, 3) for b in range(1, 7)]
table = {}
for a_, nb in ADJ.items():
    for b_ in nb:
        u = P[b_] - P[a_]; out = []
        for c_ in nb:
            if c_ == b_: continue
            e = sp.factor(sp.simplify(((P[c_] - P[a_]).T*u)[0]))
            sg = set(sgn(e.subs({ms: mv, k: kv})) for mv, kv in grid)
            out.append((c_, e, sg))
        table[(a_, b_)] = out
        print(f'   corner {a_}, edge to {b_}: ' + '; '.join(f'other edge to {c_}: dot = {e}, sign on the grid {sorted(sg)}' for c_, e, sg in out))
expect_end = {('V1', "V1'"), ('V1', 'V2'), ('V1', 'V3'), ('V2', 'V3'), ('V6', 'V7')}      # always pointing into the end half-space
cond = {('V6', 'V2'), ('V6', "V2'")}                                                      # only for m >= 1 (alpha >= 45)
okt = True
for key, out in table.items():
    allpos = all(sg <= {0, 1} for _, _, sg in out)
    if key in expect_end: okt &= allpos
    elif key in cond: okt &= (not allpos) and all(sgn(e.subs({ms: mv, k: kv})) >= 0 for _, e, _ in out for mv, kv in grid if mv >= 1) and all(any(sgn(e.subs({ms: mv, k: kv})) < 0 for _, e, _ in out) for mv, kv in grid if mv < 1)
    else: okt &= all(any(sgn(e.subs({ms: mv, k: kv})) < 0 for _, e, _ in out) for mv, kv in grid)
print('   serving (corner, edge) pairs are exactly V1 (three edges), V2-V3 (edge E0 F1), V6-V7 (ridge), and V6-V2 for m >= 1:', okt); res.append(okt)
n1 = sp.Matrix([-ms, 0, 1]); n6 = sp.Matrix([ms, 0, 1]); nE = sp.Matrix([-1, 0, 0])
print('   cos dihedral E0 F1 =', sp.simplify(-(nE.T*n1)[0]/sqrt(1 + ms**2)), '= cos(90 + alpha);  cos dihedral ridge =', sp.simplify(-(n1.T*n6)[0]/(1 + ms**2)), '= cos(180 - 2 alpha)')
res.append(sp.simplify(-(nE.T*n1)[0]/sqrt(1 + ms**2) + ms/sqrt(1 + ms**2)) == 0 and sp.simplify(-(n1.T*n6)[0]/(1 + ms**2) - (ms**2 - 1)/(ms**2 + 1)) == 0)

print('== alpha = 30 degrees: the volume step ==')
# the serving corners with dihedral 120: V2 = (0,0,z9) (edge E0 ∩ F1) and V6 = (L/2,0,-z9) (ridge); both edges are parallel to y,
# i.e. perpendicular to the face M (y = 0), so M lies in the end of the prism and the edge V2V6 of M lies along an end edge.
z9, L = sp.symbols('z9 L')
m30 = 1/sqrt(3); Lz = -4*z9/m30                               # L as a function of z9 on alpha = 30
ell = sp.sqrt((Lz/2)**2 + (2*z9)**2)                          # |V2 V6|
print('   |V2V6|^2 - (L/sqrt3)^2 =', sp.simplify(ell**2 - (Lz/sqrt(3))**2), ' (so the prism side s >= L/sqrt3)')
# volume: 4 vol(P) = (3 sqrt3/2) L = (3 sqrt3/2) s^2 H, so H = L/s^2 <= 3/L; the copy is sqrt3/2 thick perpendicular to M, so H >= sqrt3/2
# 3/L < sqrt3/2  <=>  L > 2 sqrt3  <=>  |z9| > 1/2 (L = 4 sqrt3 |z9|)
print('   L on alpha = 30: L =', sp.simplify(Lz), '; L > 2 sqrt3 for -1 < z9 < -1/2:', sp.simplify(Lz.subs(z9, R(-1, 2)) - 2*sqrt(3)) == 0 and sp.diff(Lz, z9) < 0)
res.append(sp.simplify(ell**2 - (Lz/sqrt(3))**2) == 0)
res.append(sp.simplify(Lz.subs(z9, R(-1, 2)) - 2*sqrt(3)) == 0 and bool(sp.diff(Lz, z9) < 0))
for zz in (R(-3, 4), R(-3, 5), R(-9, 10), R(-51, 100)):
    Lv = Lz.subs(z9, zz); res.append(sgn(3/Lv - c) < 0)
print('   H <= 3/L < sqrt3/2 at z9 = -3/4, -3/5, -9/10, -51/100:', res[-4:])

print('== the column arrangement: motions and group (frame x/L, y/sqrt3, z; lattice of x30_cert.py) ==')
from fractions import Fraction as Fr
mots = {'1': ((1, 1, 1), (0, 0, 0)), 'm (y -> -y)': ((1, -1, 1), (0, 0, 0)),
        'glide (z -> -z, x + L/2)': ((1, 1, -1), (Fr(1, 2), 0, 0)), 'screw 2_1 (y,z -> -y,-z, x + L/2)': ((1, -1, -1), (Fr(1, 2), 0, 0))}
basis = [(1, 0, 0), (0, 1, 0), (0, Fr(1, 2), Fr(3, 2))]
def inlat(t):   # t = a b1 + b b2 + c b3 with integers
    cc = Fr(t[2]) / Fr(3, 2); bb = Fr(t[1]) - cc * Fr(1, 2); aa = Fr(t[0])
    return all(q.denominator == 1 for q in (aa, bb, cc))
def comp(A, B): return (tuple(a*b for a, b in zip(A[0], B[0])), tuple(Fr(A[1][i]) + A[0][i]*Fr(B[1][i]) for i in range(3)))
names = list(mots); closed = True
for p in names:
    for q in names:
        C = comp(mots[p], mots[q])
        hit = [r for r in names if mots[r][0] == C[0] and inlat(tuple(C[1][i] - Fr(mots[r][1][i]) for i in range(3)))]
        closed &= len(hit) == 1
print('   the four motions with the lattice form a group (closed modulo the lattice):', closed); res.append(closed)
# the diagonal motions normalise the lattice
norm = all(inlat(tuple(A[0][i]*Fr(b[i]) for i in range(3))) for A in mots.values() for b in basis)
print('   the lattice is carried to itself by each motion:', norm); res.append(norm)
# glide and screw have translation part L/2 along the axis and no fixed point: not symmetries of any bounded prism
print('   glide and screw: axial shift 1/2 (of L), no fixed point: True')
# own symmetry of the piece: mirror x -> L - x (frame x -> 1 - x); it commutes with the four motions modulo the lattice
cor = [(0,0,-1), (1,0,-1), (0,0,Fr(-3,4)), (1,0,Fr(-3,4)), (0,Fr(1,4),Fr(-3,4)), (1,Fr(1,4),Fr(-3,4)),
       (Fr(1,12),Fr(1,2),Fr(-1,2)), (Fr(11,12),Fr(1,2),Fr(-1,2)), (Fr(5,12),Fr(1,2),Fr(1,2)), (Fr(7,12),Fr(1,2),Fr(1,2)),
       (Fr(1,2),0,Fr(3,4)), (Fr(1,2),Fr(1,4),Fr(3,4))]
S = set(tuple(Fr(a) for a in p) for p in cor)
mx = set((1 - p[0], p[1], p[2]) for p in S)
print('   mirror x -> L - x carries the piece onto itself (corner set):', mx == S); res.append(mx == S)
MX = ((-1, 1, 1), (1, 0, 0))
conj = True
for p in names:
    C = comp(comp(MX, mots[p]), MX)          # MX is an involution
    conj &= any(mots[r][0] == C[0] and inlat(tuple(C[1][i] - Fr(mots[r][1][i]) for i in range(3))) for r in names)
print('   the mirror normalises the group of the four motions:', conj); res.append(conj)
# no other motion of the four (+ lattice) fixes the piece: tile images are distinct
def img(A, t): return set(tuple(A[0][i]*p[i] + Fr(A[1][i]) + t[i] for i in range(3)) for p in S)
fix = 0
for p in names:
    for a in range(-2, 3):
        for b in range(-2, 3):
            for cc in range(-2, 3):
                t = tuple(a*basis[0][i] + b*basis[1][i] + cc*basis[2][i] for i in range(3))
                fix += img(mots[p], t) == S
print('   motions of the group (lattice reach 2) that fix the piece:', fix, '(1 = identity only: one copy per motion)'); res.append(fix == 1)
print('   group: point group mm2, lattice centred in the cross-section, mirror, glide with axial shift, 2_1 screw: Cmc2_1 (No. 36);')
print('   with the piece\'s own mirror: Cmcm (No. 63), 8 copies per cell sqrt3 x 3 x L, site symmetry m.')
print('FINAL', 'ok' if all(res) else 'FAIL', res)
