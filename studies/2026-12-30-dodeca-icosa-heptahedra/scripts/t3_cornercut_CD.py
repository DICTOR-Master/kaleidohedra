# T3 tie (30 Dec 2026; with Claude (Anthropic)): the corner-cut family for C and D, as the app parametrises it (kaleidohedra branch
# corner-cut-2026-12-30, src/app/hepta-slider-geometry.js, cutPlanes): tetrahedron [O, F, v, v'] (O centre, F face centre, v v' an edge
# of that face). At slider value c in [0, 1]:
#   v-cut: plane through A = v + (v' - v)/3, S = v + sigma (F - v), C = t v;  t = 2/3 + c (t_sq - 2/3), sigma = 1/3 + c (sigma_sq - 1/3),
#          t_sq, sigma_sq where the plane square to Ov through A meets Ov and vF (C: t_sq = 7/9, sigma_sq = 1/3; D: sigma_sq < 1/3);
#   v'-cut: the mirror image; F-cut: parallel to O v v' at depth (1 - c)/3 from F (none at c = 1).
# c = 0 is the DICTO Heptahedron (#126), c = 1 the flat cut (study section "FLAT HEPTAHEDRA FOR ALL FIVE", item 1, last line).
# DEHN, exact reduction: the corners cut off are K_F (homothetic to the tetrahedron, ratio (1 - c)/3) and K_v, K_v' (mirror images).
#   D(piece) = D(tet) - ((1-c)/3) D(tet) - 2 D(K_v(c)),  D(K_v) = (|vv'|/3) (x) theta_vv' + [rational-angle edges] + sum_cut l_i (x) phi_i,
#   D(tet) = |vv'| (x) theta_vv' + [rational-angle edges]  =>  D(c) = (c/3) |vv'| (x) theta_vv' - 2 sum_{i=1..3} l_i(c) (x) phi_i(c),
# l_i, phi_i the three cut edges AS, SC, CA of K_v and its angles there. C: theta_vv' = pi/4 drops.
# Output: results/t3_cornercut_CD.out.  Run: python t3_cornercut_CD.py [QMAX_C_caseB] [DEN_D]
import sys, time, itertools, math
from fractions import Fraction as Fr
from functools import reduce
import sympy as sp
import mpmath as mp
mp.mp.dps = 60
T0 = time.time(); FAILS = []
BMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 300
DEN_D = int(sys.argv[2]) if len(sys.argv) > 2 else 30
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)

class Q:  # a + b sqrt5, exact
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q(-s.a, -s.b)
    def __sub__(s, o): return s + (-(o if isinstance(o, Q) else Q(o)))
    def __rsub__(s, o): return Q(o) - s
    def __mul__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s): n = s.a * s.a - 5 * s.b * s.b; return Q(s.a / n, -s.b / n)
    def __truediv__(s, o): o = o if isinstance(o, Q) else Q(o); return s * o.inv()
    def __eq__(s, o): o = o if isinstance(o, Q) else Q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if (a > 0) == (b > 0): return 1 if a > 0 else -1
        c = a * a - 5 * b * b
        return (1 if a > 0 else -1) if c > 0 else (1 if b > 0 else -1)
    def mpf(s): return mp.mpf(s.a.numerator) / s.a.denominator + mp.mpf(s.b.numerator) / s.b.denominator * mp.sqrt(5)
    def sy(s): return sp.Rational(s.a.numerator, s.a.denominator) + sp.Rational(s.b.numerator, s.b.denominator) * sp.sqrt(5)
    def __repr__(s): return f"({s.a}{'+' if s.b >= 0 else ''}{s.b}*sqrt5)" if s.b else str(s.a)
def ratsqrt(r):
    r = Fr(r)
    if r < 0: return None
    n, d = math.isqrt(r.numerator), math.isqrt(r.denominator)
    return Fr(n, d) if n * n == r.numerator and d * d == r.denominator else None
def is_square(s):
    """is s (in Q(sqrt5), s > 0) a square in Q(sqrt5)?"""
    A, B = s.a, s.b
    if B == 0: return ratsqrt(A) is not None or ratsqrt(A / 5) is not None
    r = ratsqrt(A * A - 5 * B * B)
    if r is None: return False
    for p2 in ((A + r) / 2, (A - r) / 2):
        p = ratsqrt(p2)
        if p:
            c = Q(p, B / (2 * p))
            if c * c == s: return True
    return False
def V(*c): return tuple(x if isinstance(x, Q) else Q(x) for x in c)
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def mul(k, u): return tuple(k * a for a in u)
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))
def along(a, b, s): return add(a, mul(s, sub(b, a)))
ZERO3 = V(0, 0, 0)

phi = Q(Fr(1, 2), Fr(1, 2)); iphi = phi - 1
SOL = {}
# C: cube [-1,1]^3, face z = 1, edge v v' along x
SOL['C'] = dict(F=V(0, 0, 1), v=V(1, 1, 1), vp=V(-1, 1, 1), rat=[90, 60, 45, 120, 135, 0])
# D: dodecahedron (+-1,+-1,+-1), cyclic (0, +-phi, +-1/phi); face with normal (0, 1, phi)
DV = [V(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
for s1 in (1, -1):
    for s2 in (1, -1):
        p = (Q(0), s1 * phi, s2 * iphi); DV += [p, (p[1], p[2], p[0]), (p[2], p[0], p[1])]
nrm = (Q(0), Q(1), phi); mx = max((dot(nrm, x) for x in DV), key=lambda q: q.mpf())
face = [x for x in DV if dot(nrm, x) == mx]; assert len(face) == 5
SOL['D'] = dict(F=mul(Q(Fr(1, 5)), reduce(add, face)), v=(iphi, Q(0), phi), vp=(-iphi, Q(0), phi), rat=[90, 60, 36, 120, 144, 0])

def plane(p, q, r, inside):
    n = cross(sub(q, p), sub(r, p)); h = dot(n, p)
    return (n, h) if (dot(n, inside) - h).sign() < 0 else (mul(Q(-1), n), -h)
def polytope(H):
    pts = []
    for a, b, c in itertools.combinations(H, 3):
        d = det3(a[0], b[0], c[0])
        if d == Q(0): continue
        c23, c31, c12 = cross(b[0], c[0]), cross(c[0], a[0]), cross(a[0], b[0])
        p = tuple((a[1] * c23[i] + b[1] * c31[i] + c[1] * c12[i]) / d for i in range(3))
        if all((dot(n, p) - h).sign() <= 0 for n, h in H) and p not in pts: pts.append(p)
    F = []
    for n, h in H:
        S = frozenset(i for i, p in enumerate(pts) if dot(n, p) == h)
        if len(S) >= 3 and S not in [x[1] for x in F]: F.append(((n, h), S))
    E = [(i, j) for i, j in itertools.combinations(range(len(pts)), 2) if sum(1 for _, S in F if i in S and j in S) >= 2]
    assert len(pts) - len(E) + len(F) == 2
    return pts, F, E
def tet_vol(a, b, c, d):
    x = det3(sub(b, a), sub(c, a), sub(d, a)); return (x if x.sign() >= 0 else -x) / 6
def hull_vol(pts, F):
    g = mul(Q(Fr(1, len(pts))), reduce(add, pts)); vol = Q(0)
    for (n, h), S in F:   # fan from g over each face, face corners ordered by angle (float only for the order)
        S = list(S); cf = [sum(pts[i][k].mpf() for i in S) / len(S) for k in range(3)]
        nf = [x.mpf() for x in n]; p0 = [pts[S[0]][k].mpf() - cf[k] for k in range(3)]
        e2 = [nf[1] * p0[2] - nf[2] * p0[1], nf[2] * p0[0] - nf[0] * p0[2], nf[0] * p0[1] - nf[1] * p0[0]]
        S.sort(key=lambda i: mp.atan2(sum((pts[i][k].mpf() - cf[k]) * e2[k] for k in range(3)), sum((pts[i][k].mpf() - cf[k]) * p0[k] for k in range(3))))
        for j in range(1, len(S) - 1): vol = vol + tet_vol(g, pts[S[0]], pts[S[j]], pts[S[j + 1]])
    return vol
def interior_cos2(P, Qp, R1, R2):
    """tetrahedron-style dihedral at edge PQ between half-planes towards R1 and R2: (cos^2, sign of cos), exact"""
    u = sub(Qp, P)
    w1 = sub(sub(R1, P), mul(dot(sub(R1, P), u) / dot(u, u), u)); w2 = sub(sub(R2, P), mul(dot(sub(R2, P), u) / dot(u, u), u))
    d = dot(w1, w2); return d * d / (dot(w1, w1) * dot(w2, w2)), d.sign()
def ang(c2s):
    c2, s = c2s; return mp.acos(s * mp.sqrt(c2.mpf()))
def deg(x): return mp.nstr(mp.degrees(x), 12)

def setup(key):
    s = SOL[key]; F, v, vp = s['F'], s['v'], s['vp']
    A = along(v, vp, Fr(1, 3)); tsq = dot(A, v) / dot(v, v)
    ssq = dot(sub(A, v), v) / dot(sub(F, v), v)
    return F, v, vp, A, tsq, ssq
def corners(key, c):
    F, v, vp, A, tsq, ssq = setup(key); c = Q(c)
    t = Q(Fr(2, 3)) + c * (tsq - Fr(2, 3)); sg = Q(Fr(1, 3)) + c * (ssq - Fr(1, 3))
    return dict(F=F, v=v, vp=vp, A=A, S=along(v, F, sg), C=mul(t, v), t=t, sigma=sg, depth=(1 - c) / 3,
                Ap=along(vp, v, Fr(1, 3)), Sp=along(vp, F, sg), Cp=mul(t, vp))
def piece(key, c):
    k = corners(key, c); F, v, vp = k['F'], k['v'], k['vp']
    inside = mul(Q(Fr(1, 4)), add(add(F, v), vp))   # inside the tetrahedron, centre-ish of the piece
    inside = mul(Q(Fr(1, 2)), add(inside, mul(Q(Fr(1, 3)), add(add(F, v), vp))))
    H = [plane(F, v, vp, ZERO3), plane(ZERO3, F, v, vp), plane(ZERO3, F, vp, v), plane(ZERO3, v, vp, F),
         plane(k['A'], k['S'], k['C'], inside), plane(k['Ap'], k['Sp'], k['Cp'], inside)]
    if k['depth'] != Q(0):
        dpt = k['depth']; H.append(plane(along(F, ZERO3, dpt), along(F, v, dpt), along(F, vp, dpt), inside))
    return k, polytope(H)

def Kv_data(key, c):
    """the three cut edges of K_v = [v, A, S, C]: (length^2, (cos^2, sign)), and the fixed angle theta_vv'"""
    k = corners(key, c); v, A, S, C = k['v'], k['A'], k['S'], k['C']
    E = {'AS': (dot(sub(A, S), sub(A, S)), interior_cos2(A, S, v, C)),
         'SC': (dot(sub(S, C), sub(S, C)), interior_cos2(S, C, v, A)),
         'CA': (dot(sub(C, A), sub(C, A)), interior_cos2(C, A, v, S))}
    return k, E

print("=== C and D: setup ===")
for key in 'CD':
    F, v, vp, A, tsq, ssq = setup(key)
    print(f"  {key}: F = {F}, v = {v}, v' = {vp}; t_sq = {tsq} ({mp.nstr(tsq.mpf(), 12)}), sigma_sq = {ssq} ({mp.nstr(ssq.mpf(), 12)})")
    # the six edges of the tetrahedron [O, F, v, v']: which angles are rational
    T = {'O': ZERO3, 'F': F, 'v': v, 'p': vp}
    for e in ['OF', 'Ov', 'Op', 'Fv', 'Fp', 'vp']:
        a, b = e[0], e[1]; o = [x for x in 'OFvp' if x not in e]
        c2s = interior_cos2(T[a], T[b], T[o[0]], T[o[1]]); th = ang(c2s)
        print(f"    tetrahedron edge {e} (p = v'): angle {deg(th)} deg")
    th_vv = ang(interior_cos2(v, vp, F, ZERO3))
    SOL[key]['theta'] = th_vv
chk("C: t_sq = 7/9 and sigma_sq = 1/3 (so the C cut turns about the fixed line A S)", setup('C')[4] == Q(Fr(7, 9)) and setup('C')[5] == Q(Fr(1, 3)))
chk("D: sigma_sq < 1/3 (the D cut line A S moves)", (setup('D')[5] - Fr(1, 3)).sign() < 0)

print("=== piece checks at rational c (exact): faces, and volume = tet - K_F - 2 K_v (the three corners are disjoint) ===")
for key in 'CD':
    for c in [Fr(0), Fr(1, 4), Fr(1, 2), Fr(3, 4), Fr(1)]:
        k, (pts, F, E) = piece(key, c)
        vt = tet_vol(ZERO3, k['F'], k['v'], k['vp']); dpt = k['depth']
        vKF = vt * dpt * dpt * dpt; vKv = tet_vol(k['v'], k['A'], k['S'], k['C'])
        ok = hull_vol(pts, F) == vt - vKF - 2 * vKv
        nf = sorted(len(S) for _, S in F)
        chk(f"{key}: c = {c}: V/E/F = {len(pts)}/{len(E)}/{len(F)}, faces {nf}, volume exact", ok)

print("=== the dihedral angles of K_v along the family ===")
for key in 'CD':
    for c in [Fr(0), Fr(1, 2), Fr(1)]:
        k, E = Kv_data(key, c)
        print(f"  {key} c = {c}: " + "  ".join(f"{e}: l^2 = {L2} ({mp.nstr(mp.sqrt(L2.mpf()), 10)}), angle {deg(ang(cs))}" for e, (L2, cs) in E.items()))
# C structure, exact: SC angle is pi/2 for all c, AS length constant, and cos phi_CA = -(sqrt2/2) cos phi_AS + (1/2) sin phi_AS
okSC = all(Kv_data('C', c)[1]['SC'][1][0] == Q(0) for c in [Fr(0), Fr(1, 7), Fr(2, 5), Fr(5, 6), Fr(1)])
okAS = len({Kv_data('C', c)[1]['AS'][0] for c in [Fr(0), Fr(1, 7), Fr(2, 5), Fr(5, 6), Fr(1)]}) == 1
chk("C: the angle at SC is pi/2 for every c tested (AS is perpendicular to the mirror plane O F v, so every plane through AS is)", okSC)
chk("C: |AS| = |v'F|/3 for every c tested (fixed line)", okAS)
rel = []
for c in [Fr(0), Fr(1, 7), Fr(2, 5), Fr(5, 6), Fr(1)]:
    E = Kv_data('C', c)[1]; p1, p3 = ang(E['AS'][1]), ang(E['CA'][1])
    rel.append(abs(mp.cos(p3) - (-(mp.sqrt(2) / 2) * mp.cos(p1) + mp.sin(p1) / 2)))
chk("C: cos phi_CA = -(sqrt2/2) cos phi_AS + (1/2) sin phi_AS (spherical triangle at A; face angle 45 deg) at 5 values of c", max(rel) < mp.mpf(10) ** -50)
# D: the moving line: no angle of K_v fixed
E0, E1 = Kv_data('D', Fr(0))[1], Kv_data('D', Fr(1))[1]
print("  D: K_v angles move on all three cut edges:", {e: (deg(ang(E0[e][1])), deg(ang(E1[e][1]))) for e in E0})

# ---------------- C: explicit D(c) ----------------
print("=== C: explicit Dehn invariant ===")
cs = sp.Symbol('c'); s2 = sp.sqrt(2)
# exact symbolic K_v for C: v=(1,1,1), A=(1/3,1,1), S=(2/3,2/3,1), C = t v, t = 2/3 + c/9
tC = sp.Rational(2, 3) + cs / 9
vS, AS_, SS, CS = sp.Matrix([1, 1, 1]), sp.Matrix([sp.Rational(1, 3), 1, 1]), sp.Matrix([sp.Rational(2, 3), sp.Rational(2, 3), 1]), tC * sp.Matrix([1, 1, 1])
def sdih(P, Qp, R1, R2):
    u = Qp - P; w1 = (R1 - P) - (R1 - P).dot(u) / u.dot(u) * u; w2 = (R2 - P) - (R2 - P).dot(u) / u.dot(u) * u
    return sp.simplify(w1.dot(w2) / sp.sqrt(w1.dot(w1) * w2.dot(w2)))
cosAS = sdih(AS_, SS, vS, CS); cosCA = sdih(CS, AS_, vS, SS); lCA2 = sp.expand((CS - AS_).dot(CS - AS_)); lAS2 = (AS_ - SS).dot(AS_ - SS)
cosCA_nice = sp.sqrt(3) * (1 - cs) / (2 * sp.sqrt(cs**2 - 2 * cs + 3))
chk("C: cos phi_CA(c) = (sqrt3/2)(1 - c)/sqrt(c^2 - 2c + 3) at 6 values of c (simplified form)", all(abs(sp.N(cosCA.subs(cs, x) - cosCA_nice.subs(cs, x), 50)) < 1e-45 for x in [0, sp.Rational(1, 5), sp.Rational(1, 2), sp.Rational(2, 3), sp.Rational(9, 10), 1]))
print(f"  cos phi_AS(c) = {sp.simplify(cosAS)} = sqrt2 c / sqrt(3c^2 - 6c + 9),  cos phi_CA(c) = (sqrt3/2)(1 - c)/sqrt(c^2 - 2c + 3)")
print(f"  |AS|^2 = {lAS2},  |CA|^2(c) = {sp.factor(lCA2)}   (cube edge 2)")
print("  D_C(c) = -2 [ |AS| (x) phi_AS(c) + |CA|(c) (x) phi_CA(c) ]  (mod Q pi; phi_SC = pi/2 and the fixed tetrahedron angles are rational)")
mid = [(abs(sp.N(cosAS.subs(cs, x), 40) - mp.cos(ang(Kv_data('C', Fr(x))[1]['AS'][1]))) < 1e-35) for x in [sp.Rational(1, 3), sp.Rational(2, 3)]]
chk("C: symbolic cos phi_AS agrees with the exact construction at c = 1/3, 2/3", all(mid))
pAS0, pAS1 = ang(Kv_data('C', Fr(0))[1]['AS'][1]), ang(Kv_data('C', Fr(1))[1]['AS'][1])
print(f"  phi_AS runs from {deg(pAS0)} (c = 0, DICTO) to {deg(pAS1)} deg (c = 1); phi_CA from 60 to {deg(ang(Kv_data('C', Fr(1))[1]['CA'][1]))}")

# ---------------- C: Case A by Mann ----------------
X = sp.Symbol('X'); CYC = {}
def lcm(a, b): return a * b // math.gcd(a, b)
def mann_m(s): return reduce(lambda a, b: a * b, [p for p in sp.primerange(2, s + 1)], 1)
def is_zero_cyc(terms, n):
    if n not in CYC: CYC[n] = sp.Poly(sp.cyclotomic_poly(n, X), X, domain='QQ')
    p = sp.Poly(sum(sp.Rational(a) * X ** (e % n) for a, e in terms), X, domain='QQ'); return p.rem(CYC[n]).is_zero
def set_partitions(items):
    if not items: yield []; return
    first, rest = items[0], items[1:]
    for p in set_partitions(rest):
        for i in range(len(p)): yield p[:i] + [[first] + p[i]] + p[i + 1:]
        yield [[first]] + p
def mann_solve(N, TM, f_cos):
    """all (x, y) = (e^{i p}, e^{i b}) with x, y roots of unity solving sum TM = 0; f_cos(p) = cos b. Returns (solutions, families)."""
    Lx = Ly = 1; families = []
    for P in set_partitions(list(range(len(TM)))):
        if any(len(b) == 1 for b in P): continue
        rel = []; dead = False
        for b in P:
            m = mann_m(len(b)); M = lcm(m, N); a0, k0, x0, y0 = TM[b[0]]
            for j in b[1:]:
                a, k, ex, ey = TM[j]; v = (ex - x0, ey - y0)
                if v == (0, 0):
                    if m % (N // math.gcd(N, (k - k0) % N)) != 0: dead = True
                else: rel.append((v, M))
        if dead: continue
        vecs = [v for v, _ in rel]; rk = sp.Matrix(vecs).rank() if vecs else 0
        if rk == 2:
            bx = 0
            for (v1, M1), (v2, M2) in itertools.combinations(rel, 2):
                d = v1[0] * v2[1] - v1[1] * v2[0]
                if d: bx = math.gcd(bx, abs(d) * lcm(M1, M2))
            Lx = lcm(Lx, bx); continue
        if rk == 0:
            if all(is_zero_cyc([(TM[j][0], TM[j][1]) for j in b], N) for b in P): families.append(P)
            continue
        w = next(v for v in vecs if v != (0, 0)); g = math.gcd(*w); w = (w[0] // g, w[1] // g); G = 0
        for v, M in rel:
            kv = v[0] // w[0] if w[0] else v[1] // w[1]; G = math.gcd(G, abs(kv) * M)
        n = lcm(N, G)
        for s in range(G):
            good = True
            for b in P:
                a0, k0, x0, y0 = TM[b[0]]; tl = []
                for j in b:
                    a, k, ex, ey = TM[j]; v = (ex - x0, ey - y0)
                    kv = 0 if v == (0, 0) else (v[0] // w[0] if w[0] else v[1] // w[1])
                    tl.append((a, (k - k0) * (n // N) + kv * s * (n // G)))
                if not is_zero_cyc(tl, n): good = False; break
            if good: families.append((P, s, G))
    L = Lx; sols = []
    for j in range(L):
        p = 2 * mp.pi * j / L; cb = f_cos(p)
        if abs(cb) > 1 + mp.mpf(10) ** -40: continue
        b = mp.acos(max(min(cb, mp.mpf(1)), mp.mpf(-1)))
        for sg in (1, -1):
            u = sg * b * L / (2 * mp.pi); r = mp.nint(u)
            if abs(u - r) < mp.mpf(10) ** -30:
                kk = int(r) % L; n = lcm(L, N)
                tl = [(a, k * (n // N) + (ex * j + ey * kk) * (n // L)) for a, k, ex, ey in TM]
                if is_zero_cyc(tl, n): sols.append((sp.Rational(2 * j, L), sp.Rational(2 * kk, L)))
            elif abs(u - r) < mp.mpf(10) ** -20: print("  WARNING unresolved", j)
    return sorted(set(sols)), families, L
# 4 cos phi3 + 2 sqrt2 cos phi1 - 2 sin phi1 = 0; x = e^{i phi1}, y = e^{i phi3}; sqrt2 = z8 + z8^7, i = z8^2:
#   2y + 2/y + z8 x + z8^7 x + z8/x + z8^7/x + z8^2 x - z8^2/x = 0
TMC = [(2, 0, 0, 1), (2, 0, 0, -1), (1, 1, 1, 0), (1, 7, 1, 0), (1, 1, -1, 0), (1, 7, -1, 0), (1, 2, 1, 0), (-1, 2, -1, 0)]
for pp, bb in [(mp.mpf('1.7'), mp.mpf('0.9'))]:
    x, y, z = mp.expj(pp), mp.expj(bb), mp.expj(2 * mp.pi / 8)
    sm = sum(a * z ** k * x ** ex * y ** ey for a, k, ex, ey in TMC)
    chk("C: the 8-term sum = 4 cos phi3 + 2 sqrt2 cos phi1 - 2 sin phi1", abs(sm - (4 * mp.cos(bb) + 2 * mp.sqrt(2) * mp.cos(pp) - 2 * mp.sin(pp))) < mp.mpf(10) ** -50)
solsC, famC, LC = mann_solve(8, TMC, lambda p: -(mp.sqrt(2) / 2) * mp.cos(p) + mp.sin(p) / 2)
chk("C: no partition of rank 0 or 1 gives a one-parameter family", not famC, famC[:2])
print(f"  C: x, y are L-th roots of unity, L = {LC}; all solutions (phi_AS/pi, phi_CA/pi): {[(str(a), str(b)) for a, b in solsC]}")
lo, hi = sorted([pAS0, pAS1])
famsC = [(a, b) for a, b in solsC if lo - mp.mpf(10) ** -30 <= a * mp.pi <= hi + mp.mpf(10) ** -30 and 0 < b < 1]
print(f"  C: phi_AS range of the family [{deg(lo)}, {deg(hi)}] deg; Case A members: {[(str(a), str(b)) for a, b in famsC]}")
chk("C: CASE A members = the DICTO end only (phi_AS = pi/2, phi_CA = pi/3)", famsC == [(sp.Rational(1, 2), sp.Rational(1, 3))])

# ---------------- C: Case B (|CA|/|AS| = r rational) ----------------
NMAX = 2 * 1024 ** 2
def convergent_hit(w, nmax=NMAX, tol=mp.mpf(10) ** -40):
    x = w; h0, h1, k0, k1 = 0, 1, 1, 0
    for _ in range(200):
        a = int(mp.floor(x)); h0, h1 = h1, a * h1 + h0; k0, k1 = k1, a * k1 + k0
        if k1 > nmax: return None
        if abs(w - mp.mpf(h1) / k1) < tol: return (h1, k1)
        fr = x - a
        if fr < mp.mpf(10) ** -50: return (h1, k1)
        x = 1 / fr
    return None
chk("CONTROL: 3/7 is reported rational, sqrt2 - 1 is not", convergent_hit(mp.mpf(3) / 7) == (3, 7) and convergent_hit(mp.sqrt(2) - 1) is None)
fCA2 = sp.lambdify(cs, lCA2, 'mpmath'); fAS = sp.lambdify(cs, cosAS, 'mpmath'); fCA = sp.lambdify(cs, cosCA, 'mpmath')
lAS = mp.sqrt(mp.mpf(sp.N(lAS2, 70)))
r0, r1 = mp.sqrt(fCA2(0)) / lAS, mp.sqrt(fCA2(1)) / lAS
print(f"  C: r = |CA|/|AS| runs from {mp.nstr(r0, 15)} (c = 0) to {mp.nstr(r1, 15)} (c = 1); r^2 at the ends: {sp.nsimplify(lCA2.subs(cs, 0) / lAS2)}, {sp.nsimplify(lCA2.subs(cs, 1) / lAS2)}")
# |CA|^2 is quadratic in c; solve exactly for c given r (the root in [0, 1])
aa, bb_, cc = [sp.Poly(lCA2, cs).coeff_monomial(cs ** k) for k in (2, 1, 0)]
lo_r, hi_r = sorted([r0, r1]); zeros = []; nr = 0
# monotone on [0,1]?  vertex of the parabola:
vert = -bb_ / (2 * aa); print(f"  C: |CA|^2 = {aa} c^2 + {bb_} c + {cc}, vertex at c = {vert}")
chk("C: |CA| monotone on [0, 1] (vertex outside (0, 1))", not (0 < vert < 1))
rsC = sorted({sp.Rational(a, b) for b in range(1, BMAX + 1) for a in range(int(lo_r * b), int(hi_r * b) + 2) if lo_r < mp.mpf(a) / b < hi_r})
for r in rsC:
    rr = mp.mpf(r.p) / r.q; target = rr ** 2 * lAS ** 2
    A2, B2, C2 = mp.mpf(sp.N(aa, 70)), mp.mpf(sp.N(bb_, 70)), mp.mpf(sp.N(cc, 70)) - target
    disc = B2 ** 2 - 4 * A2 * C2; roots = [(-B2 + sg * mp.sqrt(disc)) / (2 * A2) for sg in (1, -1)]
    cv = [x for x in roots if -mp.mpf(10) ** -40 <= x <= 1 + mp.mpf(10) ** -40]; assert len(cv) == 1
    p1, p3 = mp.acos(fAS(cv[0])), mp.acos(fCA(cv[0]))
    w = (r.q * p1 + r.p * p3) / (2 * mp.pi); w -= mp.floor(w)     # D = -2 |AS| (x) (phi1 + r phi3)
    if convergent_hit(w) is not None: zeros.append(r)
    nr += 1
print(f"  C: rationals r in the open range with denominator <= {BMAX}: {nr}")
chk(f"C: CASE B: D != 0 for all {nr} of them (degree bound 2^8 for the field of e^(i(phi1 + r phi3)); convergents to 2.1e6)", not zeros, zeros[:5])

# ---------------- D: explicit form and rational c ----------------
print("=== D: explicit Dehn invariant, and every rational c with denominator <=", DEN_D, "===")
F_, v_, vp_, A_, tsqD, ssqD = setup('D'); vv2 = dot(sub(v_, vp_), sub(v_, vp_)); thD = SOL['D']['theta']
print(f"  D_D(c) = (c/3) |vv'| (x) theta + -2 sum over AS, SC, CA of l(c) (x) phi(c);  |vv'|^2 = {vv2}, theta = {deg(thD)} deg"
      " (half the dodecahedron's dihedral angle)")
# explicit closed forms in c (sympy, exact): K_v = [v, A, S(c), C(c)] for D
s5 = sp.sqrt(5)
def symv(q): return sp.Matrix([x.sy() for x in q])
vD, AD, FD = symv(v_), symv(A_), symv(F_)
sigD = sp.Rational(1, 3) + cs * (ssqD.sy() - sp.Rational(1, 3)); tDs = sp.Rational(2, 3) + cs * (tsqD.sy() - sp.Rational(2, 3))
SD_, CD_ = vD + sigD * (FD - vD), tDs * vD
for nm, (P_, Q_, R1, R2) in {"AS": (AD, SD_, vD, CD_), "SC": (SD_, CD_, vD, AD), "CA": (CD_, AD, vD, SD_)}.items():
    L2s = sp.expand((P_ - Q_).dot(P_ - Q_))
    u = Q_ - P_; uu = sp.expand(u.dot(u))
    w1 = (uu * (R1 - P_) - (R1 - P_).dot(u) * u).applyfunc(sp.expand); w2 = (uu * (R2 - P_) - (R2 - P_).dot(u) * u).applyfunc(sp.expand)
    num = sp.expand(w1.dot(w2)); rad = sp.expand(w1.dot(w1) * w2.dot(w2)); c2 = num ** 2 / rad
    print(f"  D: |{nm}|^2(c) = {sp.collect(L2s, cs)}")
    print(f"  D: cos phi_{nm}(c) = N(c) / sqrt(R(c)),  N = {sp.collect(num, cs)},  R = {sp.collect(rad, cs)}")
    ok = all(abs(sp.N(c2.subs(cs, x), 40) - Kv_data("D", Fr(x))[1][nm][1][0].mpf()) < 1e-30 for x in [sp.Rational(1, 3), sp.Rational(3, 4)])
    chk(f"D: closed form cos^2 phi_{nm} agrees with the exact construction at c = 1/3, 3/4", ok)
def dehn_components(c):
    """D_D(c) split over Q: lengths written as kappa * sqrt(s) with s a square class in Q(sqrt5), kappa in Q(sqrt5);
    returns {(class index, '1'|'sqrt5'): [(coef, angle)]}  (sqrt(s) for distinct classes are Q(sqrt5)-linearly independent)."""
    k, E = Kv_data('D', c)
    items = [(vv2 * Q(c) * Q(c) / 9, thD, Q(c) / 3 if c else None)] if c else []
    items += [(L2, ang(cs_), None) for L2, cs_ in E.values()]
    classes = []; comp = {}
    for idx, (L2, th, _) in enumerate(items):
        coef_mult = Fr(1) if idx == 0 and c else Fr(-2)
        for ci, rep in enumerate(classes):
            if is_square(L2 / rep): break
        else:
            classes.append(L2); ci = len(classes) - 1
        rep = classes[ci]; kap2 = L2 / rep
        # kappa = sqrt(kap2) in Q(sqrt5)
        A, B = kap2.a, kap2.b; kap = None
        if B == 0:
            rr_ = ratsqrt(A); kap = Q(rr_) if rr_ is not None else Q(0, ratsqrt(A / 5))
        else:
            r_ = ratsqrt(A * A - 5 * B * B)
            for p2 in ((A + r_) / 2, (A - r_) / 2):
                p_ = ratsqrt(p2)
                if p_:
                    cand = Q(p_, B / (2 * p_))
                    if cand * cand == kap2: kap = cand if cand.sign() > 0 else -cand; break
        assert kap is not None and kap * kap == kap2
        for part, val in (('1', kap.a), ('sqrt5', kap.b)):
            if val: comp.setdefault((ci, part), []).append((coef_mult * val, th))
    return comp
def comp_zero(terms):
    """is sum coef*angle in Q pi?  (degree of the field of e^{i sum} <= 2^10: sqrt5, 4 face-normal lengths, 3 sines, sin theta, i)"""
    den = reduce(lambda a, b: a * b // math.gcd(a, b), [Fr(q).denominator for q, _ in terms], 1)
    w = sum(int(Fr(q) * den) * th for q, th in terms) / (2 * mp.pi); w -= mp.floor(w)
    return convergent_hit(w) is not None
# controls: c = 0 (DICTO) must give D = 0; c = 1 must be non-zero
ctl0 = dehn_components(Fr(0)); chk("D: CONTROL c = 0 (DICTO Heptahedron): every component in Q pi (D = 0)", all(comp_zero(tm) for tm in ctl0.values()))
ctl1 = dehn_components(Fr(1)); chk("D: CONTROL c = 1 (flat cut): some component not in Q pi (D != 0)", not all(comp_zero(tm) for tm in ctl1.values()))
cvals = sorted({Fr(a, b) for b in range(1, DEN_D + 1) for a in range(1, b + 1)})
zerosD = [c for c in cvals if all(comp_zero(tm) for tm in dehn_components(c).values())]
chk(f"D: every rational c in (0, 1] with denominator <= {DEN_D} ({len(cvals)} values) has D != 0", not zerosD, zerosD[:5])
# C: the same rational-c test, as a cross-check of the Case A/B analysis
def dehn_components_C(c):
    k, E = Kv_data('C', c); comp = {}; classes = []
    for L2, cs_ in E.values():
        th = ang(cs_)
        for ci, rep in enumerate(classes):
            if (L2 / rep).b == 0 and ratsqrt((L2 / rep).a) is not None: break     # square classes over Q
        else: classes.append(L2); ci = len(classes) - 1
        q2 = (L2 / classes[ci]).a; kq = ratsqrt(q2); assert kq is not None
        comp.setdefault(ci, []).append((-2 * kq, th))
    return comp
zerosC = [c for c in cvals if all(comp_zero(tm) for tm in dehn_components_C(c).values())]
chk(f"C: cross-check, every rational c in (0, 1] with denominator <= {DEN_D} has D != 0", not zerosC, zerosC[:5])
chk("C: CONTROL c = 0 has D = 0 by the same test", all(comp_zero(tm) for tm in dehn_components_C(Fr(0)).values()))
print(f"\nFINAL {'ok' if not FAILS else 'FAIL ' + str(FAILS)}  ({time.time() - T0:.0f} s)")
