#!/usr/bin/env python3
# Cross-check of the week (4 Dec 2026): small exact checks of three links found by crosscheck.py.
# A. DICTO's Hemi RD tiling (chamfered cube Z + cubes) = the rock-salt power diagram of #53 at weight lambda = 1/2.
# B. The c and h vertex stars (#126 Prop. 10) = one third of the Vacuus-Solid (P, 1) of #123, P = cuboctahedron / J27;
#    and Vacuus-Solid (cuboctahedron, 1) is not the cuboctahedron (#123 says t = 1 is "the solid").
# C. Steinhardt Q3, Q4 of the c and h neighbour shells (#94 gives Q4 0.191 / 0.097) and of the dent directions (J27 normals).
# D. Dodecahedron centre tetrahedron vs Cleo-Icos volumes at the common midradius (study 2026-12-04-dodeca-cleo).
# With Claude (Anthropic). Exact: Fractions for A, sympy for B-D (C numerically at 30 digits, to compare with published decimals).
import itertools, math
from fractions import Fraction as Fr
import sympy as sp
ok = []
def check(name, cond, info=''):
    ok.append(bool(cond)); print(f"CHECK {name}: {'PASS' if cond else 'FAIL'} {info}", flush=True)

# ---------- A ----------
def solve3(A, b):
    M = [list(map(Fr, r)) + [Fr(v)] for r, v in zip(A, b)]
    for c in range(3):
        p = next((r for r in range(c, 3) if M[r][c] != 0), None)
        if p is None: return None
        M[c], M[p] = M[p], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [a - f * bb for a, bb in zip(M[r], M[c])]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def vertices(H):  # H: list of (a, b) meaning a.x <= b
    V = set()
    for (a1, b1), (a2, b2), (a3, b3) in itertools.combinations(H, 3):
        x = solve3([a1, a2, a3], [b1, b2, b3])
        if x is None: continue
        if all(sum(Fr(ai) * xi for ai, xi in zip(a, x)) <= b for a, b in H): V.add(x)
    return V
def volume(H, V):
    tot = Fr(0); nf = 0; fv = []
    for a, b in H:
        F = [v for v in V if sum(Fr(ai) * vi for ai, vi in zip(a, v)) == b]
        if len(F) < 3: continue
        key = (tuple(Fr(ai) for ai in a), Fr(b))
        fv.append((key, F))
    seen = set()
    for (a, b), F in fv:
        n2 = sum(x * x for x in a); k = (tuple(x / b for x in a) if b != 0 else a)
        if k in seen: continue
        seen.add(k); nf += 1
        c = [sum(v[i] for v in F) / len(F) for i in range(3)]
        u = [F[0][i] - c[i] for i in range(3)]; w = [a[1] * u[2] - a[2] * u[1], a[2] * u[0] - a[0] * u[2], a[0] * u[1] - a[1] * u[0]]
        F = sorted(F, key=lambda v: math.atan2(float(sum((v[i] - c[i]) * w[i] for i in range(3))), float(sum((v[i] - c[i]) * u[i] for i in range(3)))))
        for p, q in zip(F, F[1:] + F[:1]):   # cone from origin over triangle (c, p, q): det/6
            m = [c, p, q]
            det = (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
                   + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))
            tot += abs(det) / 6
    return tot, nf
def cell(site_kind, lam, R2=6):
    # rock salt, Na-Cl distance 1: Na at even coordinate sum, Cl at odd; weights w_Na = lam, w_Cl = 0; site at origin of kind site_kind
    w = {'Na': lam, 'Cl': Fr(0)}; w0 = w[site_kind]; H = []
    for p in itertools.product(range(-3, 4), repeat=3):
        n2 = sum(x * x for x in p)
        if n2 == 0 or n2 > R2: continue
        same = (sum(p) % 2 == 0); kind = site_kind if same else ('Cl' if site_kind == 'Na' else 'Na')
        H.append(((2 * p[0], 2 * p[1], 2 * p[2]), n2 + w0 - w[kind]))
    return H
lam = Fr(1, 2)
Hn = cell('Na', lam); Vn = vertices(Hn); voln, nfn = volume(Hn, Vn)
HZ = []
for i in range(3):
    e = [0, 0, 0]; e[i] = 1; HZ += [(tuple(e), Fr(3, 4)), (tuple(-x for x in e), Fr(3, 4))]
for i, j in itertools.combinations(range(3), 2):
    for si in (1, -1):
        for sj in (1, -1):
            a = [0, 0, 0]; a[i] = si; a[j] = sj; HZ.append((tuple(a), Fr(1)))
VZ = vertices(HZ); volZ, nfZ = volume(HZ, VZ)
check('A1 Na power cell at lambda=1/2 equals Z/2 (Hemi RD hull halved)', Vn == VZ, f'vertices {len(Vn)} vs {len(VZ)}; facets {nfn}; volume {voln}')
check('A2 Z/2: 32 corners, 18 faces, volume 15/8 (Z volume 15 at Na-Cl distance 2)', len(VZ) == 32 and nfZ == 18 and volZ == Fr(15, 8), f'{len(VZ)} {nfZ} {volZ}')
Hc = cell('Cl', lam); Vc = vertices(Hc); volc, nfc = volume(Hc, Vc)
cube = {tuple(Fr(s, 4) for s in t) for t in itertools.product((1, -1), repeat=3)}
check('A3 Cl power cell at lambda=1/2 is the cube of side 1/2', Vc == cube and volc == Fr(1, 8), f'{len(Vc)} corners, volume {volc}')
check('A4 densities: Na + Cl cells = 2 per Na-Cl pair', voln + volc == 2)
# positive control lambda = 0: both unit cubes; negative control lambda = 1: Cl cell a point, Na cell the RD (14 corners, volume 2)
H0 = cell('Na', Fr(0)); V0 = vertices(H0); v0, _ = volume(H0, V0)
check('A5 control lambda=0: Na cell is the unit cube', len(V0) == 8 and v0 == 1, f'{len(V0)} {v0}')
H1 = cell('Na', Fr(1)); V1 = vertices(H1); v1, _ = volume(H1, V1)
check('A6 control lambda=1: Na cell is the rhombic dodecahedron (14 corners, volume 2), not Z', len(V1) == 14 and v1 == 2 and V1 != VZ, f'{len(V1)} {v1}')
Hc1 = cell('Cl', Fr(1)); Vc1 = vertices(Hc1)
check('A7 control lambda=1: Cl cell shrinks to a point', len(Vc1) == 1, f'{len(Vc1)}')

# A8: the hull of DICTO's 2 Dec cube build (study 2026-12-02-hepta-axis-rule: |x|+|y| <= 3, |x_i| <= 5/2) is the Na cell at lambda = 2/3, x3
HP = []
for i in range(3):
    e = [0, 0, 0]; e[i] = 1; HP += [(tuple(e), Fr(5, 2)), (tuple(-x for x in e), Fr(5, 2))]
for i, j in itertools.combinations(range(3), 2):
    for si in (1, -1):
        for sj in (1, -1):
            a = [0, 0, 0]; a[i] = si; a[j] = sj; HP.append((tuple(a), Fr(3)))
VP = vertices(HP); volP_, nfP = volume(HP, VP)
H23 = cell('Na', Fr(2, 3)); V23 = {tuple(3 * x for x in v) for v in vertices(H23)}
check('A8 cube-build hull (2 Dec) = 3 x Na power cell at lambda = 2/3 (a second chamfered cube)', V23 == VP and len(VP) == 32 and nfP == 18 and volP_ == 53, f'{len(VP)} corners, {nfP} faces, volume {volP_}')
# ---------- B ----------
s3, s2 = sp.sqrt(3), sp.sqrt(2)
ring = [sp.Matrix([sp.cos(k * sp.pi / 3), sp.sin(k * sp.pi / 3), 0]) for k in range(6)]
h = sp.sqrt(sp.Rational(2, 3))
up = [sp.Matrix([sp.cos(sp.pi / 6 + k * 2 * sp.pi / 3) / s3, sp.sin(sp.pi / 6 + k * 2 * sp.pi / 3) / s3, h]) for k in range(3)]
down_h = [sp.Matrix([v[0], v[1], -h]) for v in up]                       # eclipsed: hcp
down_c = [sp.Matrix([-v[0], -v[1], -h]) for v in up]                     # staggered (turned 60 deg): fcc
def simp(M): return sp.Matrix([sp.nsimplify(sp.simplify(x), [s2, s3]) for x in M])
def facets(N):
    out = []
    for a, b, c in itertools.combinations(range(len(N)), 3):
        n = (N[b] - N[a]).cross(N[c] - N[a]); n = simp(n)
        if n.norm() == 0: continue
        d = sp.simplify(n.dot(N[a]))
        if d == 0: continue
        if d < 0: n, d = -n, -d
        vals = [sp.simplify(n.dot(p) - d) for p in N]
        if all(sp.N(v, 30) <= 1e-25 for v in vals):
            on = frozenset(i for i, v in enumerate(vals) if abs(sp.N(v, 30)) < 1e-25)
            if on not in [o for o, _, _ in out]: out.append((on, n / n.norm(), sp.simplify(d / n.norm())))
    return out
for name, N in (('c (cuboctahedron)', ring + up + down_c), ('h (triangular orthobicupola J27)', ring + up + down_h)):
    check(f'B0 {name}: 12 neighbours at distance 1', all(sp.simplify(v.norm() - 1) == 0 for v in N))
    F = facets(N)
    nt = sum(1 for o, _, _ in F if len(o) == 3); nq = sum(1 for o, _, _ in F if len(o) == 4)
    check(f'B1 {name}: hull has 8 triangles and 6 squares', nt == 8 and nq == 6, f'{nt} {nq}')
    lam_ok = True; tips = []
    for on, n, d in F:
        pts = [N[i] for i in on]
        cc = sp.Matrix(sp.symbols('x y z'))
        sol = sp.solve([cc.dot(p) - sp.Rational(1, 2) for p in pts[:3]], list(cc), dict=True)[0]
        ccv = sp.Matrix([sol[s] for s in cc])                        # circumcentre of the cell (atom + face): Voronoi vertex
        lam_f = sp.simplify(ccv.dot(n) * d)                         # #123: tip c_f = lambda n_f / d_f
        lam_ok &= sp.simplify(lam_f - sp.Rational(1, 2)) == 0 and sp.simplify((ccv - n * lam_f / d).norm()) == 0
        tips.append((len(on), sp.simplify(lam_f / d**2)))
    dmin2 = min(sp.simplify(d**2) for _, _, d in F)
    t = sp.simplify(sp.Rational(1, 2) / dmin2)
    check(f'B2 {name}: every cell centre is the #123 tip at one lambda = R^2/2, so the star = (1/3) Vacuus-Solid(P, t), t = {t}', lam_ok and t == 1)
    sq = sorted(set(s for k, s in tips if k == 4)); tr = sorted(set(s for k, s in tips if k == 3))
    check(f'B3 {name}: square pits flat (s = 1), triangle pits open (s = 3/4)', sq == [1] and tr == [sp.Rational(3, 4)], f'{sq} {tr}')
    # volumes at neighbour distance 1: P - pits; star = 1/27 of it; to-turn study: star volume sqrt2/18
    volP = sum(sp.Rational(1, 3) * d * (sp.sqrt(3) / 4 if len(o) == 3 else 1) for o, n, d in F)
    pits = sum(sp.Rational(1, 3) * (sp.sqrt(3) / 4) * (d - sp.Rational(1, 2) / d) for o, n, d in F if len(o) == 3)
    vs = sp.simplify(volP - pits)
    check(f'B4 {name}: vol Vacuus-Solid(P,1)/27 = sqrt2/18 (star volume, study 2026-12-03-to-turn)', sp.simplify(vs / 27 - s2 / 18) == 0, f'volP {sp.nsimplify(volP)}, VS {vs}')
    check(f'B5 {name}: Vacuus-Solid(P,1) is not P (volume ratio 9/10)', sp.simplify(vs / volP - sp.Rational(9, 10)) == 0, f'ratio {sp.simplify(vs/volP)}')
# negative control: a wrong lambda (1/3) does not give the cell centres
Nn = ring + up + down_c; on, n, d = facets(Nn)[0]; pts = [Nn[i] for i in on]
cc = sp.Matrix(sp.symbols('x y z')); sol = sp.solve([cc.dot(p) - sp.Rational(1, 2) for p in pts[:3]], list(cc), dict=True)[0]
ccv = sp.Matrix([sol[s] for s in cc])
check('B6 control: a tip at lambda = 1/3 is not the cell centre', sp.simplify((ccv - n * sp.Rational(1, 3) / d).norm()) != 0)

# ---------- C ----------
def Ql(dirs, l):   # addition theorem: (4 pi/(2l+1)) sum_m |q_lm|^2 = (1/N^2) sum_ij P_l(u_i . u_j); exact
    us = [v / v.norm() for v in dirs]
    s_ = sum(sp.legendre(l, sp.simplify(a.dot(b))) for a in us for b in us) / len(us)**2
    s_ = sp.nsimplify(sp.simplify(s_))
    return float(sp.sqrt(s_)), s_
Nc = ring + up + down_c; Nh = ring + up + down_h
qq = {k: [Ql(N, l) for l in (1, 2, 3, 4)] for k, N in (('c', Nc), ('h', Nh))}
q = {k: [x for x, _ in v] for k, v in qq.items()}
print('Q_l^2 exact tips c:', [str(e) for _, e in qq['c']], ' h:', [str(e) for _, e in qq['h']])
print('Q1..Q4 tips c:', ['%.5f' % x for x in q['c']], ' h:', ['%.5f' % x for x in q['h']])
check('C1 Q4 tips: c 0.19094, h 0.09722 (#94: 0.191 straight, 0.097 twisted)', abs(q['c'][3] - 0.19094) < 5e-5 and abs(q['h'][3] - 0.09722) < 5e-5)
check('C2 degree 3: c silent, h loud; degrees 1, 2 silent for both', q['c'][2] < 1e-12 and q['h'][2] > 1e-3 and max(q['c'][:2] + q['h'][:2]) < 1e-12)
dh = [n for _, n, _ in facets(Nh)]
qd = [Ql(dh, l)[0] for l in (1, 2, 3)]
print('J27 face normals (= h dent directions) Q1..Q3:', ['%.6f' % x for x in qd])
check('C3 J27 face normals silent in 1, 2, loud in 3 (Tacitus study table; to-turn h dents)', max(qd[:2]) < 1e-12 and qd[2] > 1e-3)

# ---------- D ----------
phi = (1 + sp.sqrt(5)) / 2
cleo = sp.simplify(sp.Rational(5, 12) * (3 + sp.sqrt(5)) * 8 / 20)          # icosahedron edge 2, midradius phi
a = 2 / phi                                                                  # dodecahedron with midradius phi: phi^2 a / 2 = phi
dtet = sp.simplify((15 + 7 * sp.sqrt(5)) / 4 * a**3 / 60)
check('D1 Cleo-Icos 1/2 + sqrt5/6, D tetrahedron 1/6 + sqrt5/30, ratio (5 + sqrt5)/2',
      sp.simplify(cleo - (sp.Rational(1, 2) + sp.sqrt(5) / 6)) == 0 and sp.simplify(dtet - (sp.Rational(1, 6) + sp.sqrt(5) / 30)) == 0
      and sp.simplify(cleo / dtet - (5 + sp.sqrt(5)) / 2) == 0, f'{cleo} {dtet}')
check('D2 control: icosahedron midradius at edge 2 is phi', sp.simplify(phi * 2 / 2 - phi) == 0)
print(f'{sum(ok)} of {len(ok)} checks passed')
print('FINAL ok' if all(ok) else 'FINAL FAIL')
