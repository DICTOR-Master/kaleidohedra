#!/usr/bin/env python3
# Crystal parallels of the heptahedra (29 Dec 2026; DICTO's ideas, with Claude (Anthropic)).
# DICTO, 29 Dec 2026: "copper atoms seem to match the pyramidal arrangement of heptahedra, are there any other parallels for the
# different platonic heptahedra"; "doesn't octahedron match the four-sided pyramid reading of the copper atoms but grown in a
# different way"; "try to find real world equivalence for cube and octahedron".
# PURPOSE: decide exactly (a) whether the brief's copper and magnesium sites are the Cu and Mg positions of MgCu2 (C15);
# (b) whether #126's octahedron build is an affine image of an octahedron of T heptahedra; (c) the site sets, symmetry groups and
# known structure types of the cube's and octahedron's heptahedra; (d) Mackay / Bergman clusters against the I and D builds.
# Exact arithmetic throughout (whole numbers, fractions, Q(sqrt 5)); the only floats are bounds for a search box and the
# measured Bergman parameters. Structure data: Mehl et al., The AFLOW Library of Crystallographic Prototypes: Part 1,
# Comput. Mater. Sci. 136 (2017) S1-S828, arXiv:1607.02532 (entries A2B_cF24_227_d_a, A3B_cP4_221_d_a, AB3C_cP5_221_a_c_b,
# AB3_cP4_221_a_c, AB3_tP4_123_a_ce, ABC2_tP4_123_d_a_f, A3B_cI8_229_b_a, AB32C48_cI162_204_a_2efg_2gh), typed in below from the
# paper; the label AB6_cI14_229_a_d-001 (High Pressure Cubic CaH6) from the index of Part 4 (Eckert et al., arXiv:2401.06875).
# Run: python3 crystal_parallels.py   (seconds; no packages)
import itertools, math, sys
from fractions import Fraction as Fr

RES = []
def check(name, cond, info=''):
    RES.append(bool(cond))
    print(('ok    ' if cond else 'FAIL  ') + name + ((' : ' + str(info)) if info != '' else ''), flush=True)
def head(t): print('\n=== ' + t + ' ===', flush=True)

# ------------------------------------------------------------------ Q(sqrt 5)
class Q5:
    __slots__ = ('a', 'b')
    def __init__(s, a=0, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = q5(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = q5(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return q5(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = q5(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __truediv__(s, o): o = q5(o); n = o.a * o.a - 5 * o.b * o.b; return s * Q5(o.a / n, -o.b / n)
    def __eq__(s, o): o = q5(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 0 if (a == 0 and b == 0) else 1
        if a <= 0 and b <= 0: return -1
        return (1 if a > 0 else -1) if a * a > 5 * b * b else (1 if b > 0 else -1)
    def __lt__(s, o): return (s - q5(o)).sign() < 0
    def __float__(s): return float(s.a) + float(s.b) * 5 ** 0.5
    def __repr__(s): return f'{s.a}' if s.b == 0 else f'({s.a}{"+" if s.b > 0 else "-"}{abs(s.b)}r5)'
def q5(x): return x if isinstance(x, Q5) else Q5(x)
PHI = Q5(Fr(1, 2), Fr(1, 2))
def vadd(u, v): return tuple(a + b for a, b in zip(u, v))
def vsub(u, v): return tuple(a - b for a, b in zip(u, v))
def vsc(k, u): return tuple(k * a for a in u)
def dot(u, v): return sum((a * b for a, b in zip(u, v)), Q5(0))
def det3(a, b, c):
    return (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]))
def coords(basis, P):
    """Coordinates of P in a basis of three vectors (Cramer, exact)."""
    D = det3(*basis)
    return tuple(det3(*[P if j == i else basis[j] for j in range(3)]) / D for i in range(3))
def rat(x):
    x = q5(x); assert x.b == 0, x; return x.a

# ------------------------------------------------------------------ the piece in its own frame (#126 Proposition 3)
# s-coordinates: X = O + s1 a1 + s2 a2 + s3 a3, a_i = (2/3)(X_i - O). The piece H is the half s1+s2+s3 <= 3/2 of the unit cell,
# H' the other half. Corners of H at cell n: n + c, c in HC; of H': n + (1,1,1) - c. Long-edge sites: n + e_i/2, n + (1,1,1) - e_i/2.
E = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
H2 = Fr(1, 2)
HC = [(Fr(0),) * 3] + [tuple(Fr(x) for x in e) for e in E] + \
     [tuple(Fr(E[i][k]) + H2 * E[j][k] for k in range(3)) for i in range(3) for j in range(3) if j != i]
HL = [tuple(H2 * x for x in e) for e in E]
ONE3 = (Fr(1),) * 3
def piece(kind, n):
    """(corners, long-edge sites, tip) of the piece of kind 'H' or 'W' (turned) at cell n, in s-coordinates."""
    if kind == 'H':
        return [vadd(n, c) for c in HC], [vadd(n, c) for c in HL], tuple(Fr(x) for x in n)
    return [vsub(vadd(n, ONE3), c) for c in HC], [vsub(vadd(n, ONE3), c) for c in HL], vadd(n, ONE3)
assert len(set(HC)) == 10
def comps_le(d): return [(a, b, c) for a in range(d + 1) for b in range(d + 1 - a) for c in range(d + 1 - a - b)]
def filled_build(d):
    """Filled build of depth d in one cone (#126 Theorem 7): H at n, sum <= d; H' at m, sum <= d - 1."""
    return [('H', n) for n in comps_le(d)] + ([('W', m) for m in comps_le(d - 1)] if d >= 1 else [])
def Ppyr(n): return n * (n + 1) * (2 * n + 1) // 6
S0 = [(Fr(0),) * 3] + HL                       # the site set of the tiling, modulo the lattice: 0, a1/2, a2/2, a3/2
def in_S(s):
    """Is the point with s-coordinates s a site of the tiling (lattice point or midpoint of a lattice edge along a_i)?"""
    t = [2 * x for x in s]
    return all(x.denominator == 1 for x in t) and sum(1 for x in t if x % 2) <= 1

# ================================================================== (a) MgCu2
head('(a) the regular piece and MgCu2 (C15)')
B4 = [(-3, -3, -3), (3, 3, -3), (3, -3, 3), (-3, 3, 3)]
def brief_solid(o, s):
    """The brief's solid: s = 1 is D centred at o; s = -1 is U (signs reversed) centred at o. Returns corners, long sites."""
    c = [tuple(s * x for x in v) for v in B4]
    p = lambda i, j: tuple(o[a] + (2 * c[i][a] + c[j][a]) // 3 for a in range(3))
    tip = tuple(o[a] + c[0][a] for a in range(3))
    return [tip] + [p(i, j) for i in (1, 2, 3) for j in range(4) if j != i], [p(0, i) for i in (1, 2, 3)]
def brief_arrangement(R):
    out = []
    for w in itertools.product(range(-R, R + 1), repeat=3):
        if sum(w) % 2 == 0:
            o = tuple(4 * x for x in w)
            out.append((o, 1, o)); out.append((tuple(x + 2 for x in o), -1, tuple(x + 2 for x in o)))
    return out                                   # (centre of the uncut tetrahedron, sign, the same centre)
FCC8 = [(0, 0, 0), (0, 4, 4), (4, 0, 4), (4, 4, 0)]
def red8(P): return min(tuple((P[a] + t[a]) % 8 for a in range(3)) for t in FCC8)
ARR = brief_arrangement(2)
cu_res, mg_res, corner_res = set(), set(), set()
for o, s, cen in ARR:
    c, l = brief_solid(o, s)
    cu_res |= {red8(P) for P in c + l}; corner_res |= {red8(P) for P in c}; mg_res.add(red8(cen))
check('brief arrangement, per primitive cell: 2 solids, 4 copper-site classes, 2 centre classes',
      len(cu_res) == 4 and len(mg_res) == 2, (sorted(cu_res), sorted(mg_res)))
check('corners alone already give every copper-site class (long-edge sites are corners of neighbouring solids)', corner_res == cu_res)
# AFLOW A2B_cF24_227_d_a (Cu2Mg, C15, Fd-3m No. 227; Friauf 1927), Cartesian coordinates in units of a, times 8:
AF_MG = {red8(p) for p in [(1, 1, 1), (7, 7, 7)]}                              # 8a: (1/8,1/8,1/8), (7/8,7/8,7/8)
AF_CU = {red8(p) for p in [(4, 4, 4), (2, 2, 4), (2, 4, 2), (4, 2, 2)]}          # 16d: (1/2,1/2,1/2), (1/4,1/4,1/2), ...
SP = []
for perm in itertools.permutations(range(3)):
    for sg in itertools.product((1, -1), repeat=3):
        SP.append((perm, sg))
def act(R, P): return tuple(R[1][a] * P[R[0][a]] for a in range(3))
TR = [t for t in itertools.product(range(8), repeat=3) if red8(t) == t]
def similarities(cu, mg, CU, MG):
    """All maps P -> R P + t (R one of the 48 cube isometries, t modulo the lattice) taking cu onto CU and mg onto MG."""
    out = []
    for R in SP:
        for t in TR:
            if {red8(vadd(act(R, P), t)) for P in cu} == CU and (mg is None or {red8(vadd(act(R, P), t)) for P in mg} == MG):
                out.append((R, t))
    return out
sims = similarities(cu_res, mg_res, AF_CU, AF_MG)
ident = [t for R, t in sims if R == ((0, 1, 2), (1, 1, 1))]
check('ONE similarity takes copper sites onto Cu 16d AND centres onto Mg 8a (x = (P + t)/8 in units of a)', len(sims) > 0,
      f'{len(sims)} maps in all (48 = the point group order, as expected); pure translations t = {ident}')
check('copper sites alone onto Cu 16d', len(similarities(cu_res, None, AF_CU, None)) == 48)
# controls
hid = ((1, 2, 0), (1, -1, -1)); hidt = (3, 5, 2)
cu_h = {red8(vadd(act(hid, P), hidt)) for P in AF_CU}; mg_h = {red8(vadd(act(hid, P), hidt)) for P in AF_MG}
check('control (known structure recovered): AFLOW C15 moved by a hidden isometry is found again', len(similarities(cu_h, mg_h, AF_CU, AF_MG)) == 48)
MG_8b = {red8(vadd(p, (4, 4, 4))) for p in AF_MG}
check('control (wrong structure rejected): Mg on 8b (centres of the small Cu4 tetrahedra) with Cu 16d', len(similarities(cu_res, mg_res, AF_CU, MG_8b)) == 0)
CU_16c = {red8(vadd(p, (4, 4, 4))) for p in AF_CU}
check('control (wrong structure rejected): Cu on 16c with Mg 8a', len(similarities(cu_res, mg_res, CU_16c, AF_MG)) == 0)
FCC_ALL = {red8(p) for p in itertools.product((0, 2, 4, 6), repeat=3) if (p[0] + p[1] + p[2]) % 4 == 0}
check('control (wrong structure rejected): all points of the fine face-centred lattice (copper metal, A1)', len(FCC_ALL) == 8 and len(similarities(cu_res, None, FCC_ALL, None)) == 0)
mg_limb = set()
for o, s, cen in ARR: mg_limb.add(red8(tuple(cen[a] - 2 * s for a in range(3))))   # centre of the small tetrahedron at the limb
check('control (wrong site rejected): "Mg" at the centre of the limb tetrahedron instead', len(similarities(cu_res, mg_limb, AF_CU, AF_MG)) == 0)
# one solid, with t = the pure translation found
t0 = ident[0]
check('that translation is t = (-1,-1,-1) modulo the lattice: x = (P - (1,1,1))/8 in units of a', red8((-1, -1, -1)) == t0)
def is_cu(P): return red8(vadd(P, t0)) in AF_CU
def is_mg(P): return red8(vadd(P, t0)) in AF_MG
c, l = brief_solid((0, 0, 0), 1)
check('all 10 corners of a solid are Cu; none is Mg', all(is_cu(P) for P in c) and not any(is_mg(P) for P in c))
check('the 3 long-edge sites are Cu', all(is_cu(P) for P in l))
def bary(P):
    Bq = [tuple(Fr(x) for x in v) for v in B4]
    bs = [vsub(Bq[i], Bq[0]) for i in (1, 2, 3)]
    lam = coords(bs, tuple(q5(x) for x in vsub(tuple(Fr(x) for x in P), Bq[0])))
    lam = [rat(x) for x in lam]
    return [1 - sum(lam)] + lam
def in_D(P, strict=False):
    b = bary(P)
    if strict: return all(x > 0 for x in b) and all(x < Fr(2, 3) for x in b[1:])
    return all(x >= 0 for x in b) and all(x <= Fr(2, 3) for x in b[1:])
box = list(itertools.product(range(-3, 4), repeat=3))
cu_in = {P for P in box if is_cu(P) and in_D(P)}
mg_in = [P for P in box if is_mg(P) and in_D(P)]
check('Cu positions of C15 in the closed solid = exactly its 13 sites (10 corners + 3 long-edge)', cu_in == set(c + l) and len(cu_in) == 13)
check('Mg positions of C15 in the closed solid = exactly one, the centre of the uncut tetrahedron, strictly inside',
      mg_in == [(0, 0, 0)] and in_D((0, 0, 0), strict=True))
d2 = sorted(sum(x * x for x in P) for P in c + l)
check('Mg to its 12 Cu neighbours (all sites but the tip): squared distance 11 (a sqrt(11)/8); tip at 27', d2 == [11] * 12 + [27], d2)
check('shortest Cu-Cu = the short edge: squared 8, a sqrt(2)/4', min(sum((a - b) ** 2 for a, b in zip(P, Q)) for P in c + l for Q in c + l if P != Q) == 8)
tipcount = {}
for o, s, cen in brief_arrangement(3):
    cc, ll = brief_solid(o, s); tipcount[cc[0]] = tipcount.get(cc[0], 0) + 1
inner = [v for P, v in tipcount.items() if max(abs(x) for x in P) <= 6]
check('in the MgCu2 arrangement a point is the tip of at most 2 solids (exactly 2 at every tip)', set(inner) == {2}, sorted(set(inner)))
print('      per primitive cell: 2 heptahedra, 2 Mg, 4 Cu  ->  one heptahedron per formula unit MgCu2')

# ================================================================== symmetry finder (by hand, exact)
def gram(basis): return [[dot(basis[i], basis[j]) for j in range(3)] for i in range(3)]
def qf(G, u, v): return sum((G[i][j] * (u[i] * v[j]) for i in range(3) for j in range(3)), Q5(0))
def isometries(G):
    """All whole-number matrices M (columns c_j) with M^T G M = G: the isometries of the lattice fixing the origin."""
    Gf = [[float(G[i][j]) for j in range(3)] for i in range(3)]
    D = (Gf[0][0] * (Gf[1][1] * Gf[2][2] - Gf[1][2] * Gf[2][1]) - Gf[0][1] * (Gf[1][0] * Gf[2][2] - Gf[1][2] * Gf[2][0])
         + Gf[0][2] * (Gf[1][0] * Gf[2][1] - Gf[1][1] * Gf[2][0]))
    inv = [(Gf[(k + 1) % 3][(k + 1) % 3] * Gf[(k + 2) % 3][(k + 2) % 3] - Gf[(k + 1) % 3][(k + 2) % 3] ** 2) / D for k in range(3)]
    cand = []
    for j in range(3):
        Bk = [int(math.floor(math.sqrt(Gf[j][j] * inv[k]) + 1e-6)) for k in range(3)]     # |v_k| <= sqrt(G_jj (G^-1)_kk)
        cand.append([v for v in itertools.product(*[range(-b, b + 1) for b in Bk]) if qf(G, v, v) == G[j][j]])
    Ms = []
    for c0 in cand[0]:
        for c1 in cand[1]:
            if qf(G, c0, c1) != G[0][1]: continue
            for c2 in cand[2]:
                if qf(G, c0, c2) == G[0][2] and qf(G, c1, c2) == G[1][2]: Ms.append((c0, c1, c2))
    return Ms
def mapply(M, p): return tuple(sum(M[j][i] * p[j] for j in range(3)) for i in range(3))
def mod1(p): return tuple(x - math.floor(x) for x in p)
def mmul(M, N): return tuple(mapply(M, N[j]) for j in range(3))
def mdet(M): return det3(*[tuple(q5(x) for x in col) for col in M]).a
def mtrace(M): return M[0][0] + M[1][1] + M[2][2]
TYPE = {(1, 3): '1', (1, -1): '2', (1, 0): '3', (1, 1): '4', (1, 2): '6', (-1, -3): '-1', (-1, 1): 'm', (-1, 0): '-3', (-1, -1): '-4', (-1, -2): '-6'}
PG = {('-1', '1'): '-1', ('-1', '1', '2', 'm'): '2/m'}
def pg_name(tally):
    key = tuple(sorted(tally.items()))
    names = {
        (('-1', 1), ('-3', 8), ('-4', 6), ('1', 1), ('2', 9), ('3', 8), ('4', 6), ('m', 9)): 'm-3m',
        (('-1', 1), ('-4', 2), ('1', 1), ('2', 5), ('4', 2), ('m', 5)): '4/mmm',
        (('-1', 1), ('-3', 2), ('1', 1), ('2', 3), ('3', 2), ('m', 3)): '-3m',
        (('-1', 1), ('1', 1), ('2', 3), ('m', 3)): 'mmm',
        (('-1', 1), ('1', 1), ('2', 1), ('m', 1)): '2/m',
        (('-1', 1), ('1', 1)): '-1',
        (('-4', 6), ('1', 1), ('2', 3), ('3', 8), ('m', 6)): '-43m',
        (('-4', 2), ('1', 1), ('2', 3), ('m', 2)): '-42m',
        (('1', 1), ('2', 1), ('4', 2), ('m', 4)): '4mm',
        (('1', 1), ('3', 2), ('m', 3)): '3m',
        (('1', 1), ('m', 1)): 'm',
        (('1', 1),): '1',
    }
    return names.get(key, str(key))
def tally_of(Ms):
    t = {}
    for M in Ms:
        k = TYPE[(int(mdet(M)), int(mtrace(M)))]; t[k] = t.get(k, 0) + 1
    return t
def proper(M): return M if mdet(M) == 1 else tuple(tuple(-x for x in col) for col in M)
BOX3 = [v for v in itertools.product(range(-3, 4), repeat=3) if v != (0, 0, 0)]
def axis(R):
    sol = [v for v in BOX3 if mapply(R, v) == v]
    return min(sol, key=lambda v: (sum(abs(x) for x in v), v))
def idet(u, v, w): return abs(u[0] * (v[1] * w[2] - v[2] * w[1]) - u[1] * (v[0] * w[2] - v[2] * w[0]) + u[2] * (v[0] * w[1] - v[1] * w[0]))
def kernel_index(c, K):
    """Smallest non-zero |det(c, v, w)| over whole-number v, w in the kernel of K (the lattice plane across the axis c)."""
    ker = [v for v in BOX3 if all(sum(K[j][i] * v[j] for j in range(3)) == 0 for i in range(3))]
    return min(d for d in (idet(c, v, w) for v in ker for w in ker) if d)
I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
def madd(*Ms): return tuple(tuple(sum(M[j][i] for M in Ms) for i in range(3)) for j in range(3))
def bravais(pg, Ms):
    P = {}
    for M in Ms:
        P.setdefault(TYPE[(int(mdet(M)), int(mtrace(M)))], []).append(M)
    if pg == 'm-3m':
        ax = sorted({tuple(sorted([axis(R), tuple(-x for x in axis(R))])[1]) for R in P['4']})
        assert len(ax) == 3; return {1: 'cP', 2: 'cI', 4: 'cF'}[idet(*ax)]
    if pg == '4/mmm':
        R = P['4'][0]; return {1: 'tP', 2: 'tI'}[kernel_index(axis(R), madd(I3, mmul(R, R)))]
    if pg == '-3m':
        R = P['3'][0]; return {1: 'hP', 3: 'hR'}[kernel_index(axis(R), madd(I3, R, mmul(R, R)))]
    if pg == '2/m':
        R = P['2'][0]; return {1: 'mP', 2: 'mC'}[kernel_index(axis(R), madd(I3, R))]
    if pg == 'mmm':
        ax = sorted({max(axis(R), tuple(-x for x in axis(R))) for R in P['2']}); idx = idet(*ax)
        if idx in (1, 4): return {1: 'oP', 4: 'oF'}[idx]
        return 'oI' if all(sum(a[k] for a in ax) % 2 == 0 for k in range(3)) else 'oC'   # which half vector is in the lattice
    if pg == '-1': return 'aP'
    return '?'
SGNAME = {('m-3m', 'cP'): 'Pm-3m (No. 221)', ('m-3m', 'cF'): 'Fm-3m (No. 225)', ('m-3m', 'cI'): 'Im-3m (No. 229)',
          ('4/mmm', 'tP'): 'P4/mmm (No. 123)', ('4/mmm', 'tI'): 'I4/mmm (No. 139)', ('-3m', 'hR'): 'R-3m (No. 166)',
          ('mmm', 'oP'): 'Pmmm (No. 47)', ('mmm', 'oC'): 'Cmmm (No. 65)', ('mmm', 'oI'): 'Immm (No. 71)', ('mmm', 'oF'): 'Fmmm (No. 69)',
          ('2/m', 'mC'): 'C2/m (No. 12)', ('2/m', 'mP'): 'P2/m (No. 10)', ('-1', 'aP'): 'P-1 (No. 2)'}
GRID8 = [tuple(Fr(x, 8) for x in v) for v in itertools.product(range(8), repeat=3)]
def analyse(name, basis, pts, show=True):
    """Symmetry group of a periodic coloured point set. basis: three lattice vectors (Cartesian, exact); pts: list of
    (colour, fractional coordinates in the basis). Returns a dict; prints one block."""
    G = gram(basis)
    pts = [(c, mod1(tuple(Fr(x) for x in p))) for c, p in pts]
    S = set(pts); assert len(S) == len(pts), 'repeated point'
    Ms = isometries(G)
    ops = []
    c0, p0 = pts[0]
    for M in Ms:
        Mp0 = mapply(M, p0)
        for c1, p1 in pts:
            if c1 != c0: continue
            t = mod1(vsub(p1, Mp0))
            if {(c, mod1(vadd(mapply(M, p), t))) for c, p in pts} == S: ops.append((M, t))
    trans = [t for M, t in ops if M == I3]
    PGm = sorted({M for M, t in ops})
    tal = tally_of(PGm); pg = pg_name(tal)
    brav = bravais(pg, PGm) if len(trans) == 1 else 'not primitive'
    def stab(p): return [M for M, t in ops if mod1(vadd(mapply(M, p), t)) == mod1(p)]
    symm = any(len(stab(g)) == len(PGm) for g in GRID8)
    sg = SGNAME.get((pg, brav), '?') if symm else '?'
    if not symm and pg == 'm-3m' and brav == 'cF':
        # the cF groups of class m-3m that are not Fm-3m: Fm-3c (best sites 432, m-3), Fd-3m (-43m), Fd-3c (23, -3: order 12)
        if any(pg_name(tally_of(stab(g))) == '-43m' for g in GRID8): sg = 'Fd-3m (No. 227)'
    seen, orbits = set(), []
    for c, p in pts:
        if (c, p) in seen: continue
        orb = {(c, mod1(vadd(mapply(M, p), t))) for M, t in ops}; seen |= orb
        st = stab(p)
        orbits.append((c, len(orb), len(st), pg_name(tally_of(st)), tuple(str(x) for x in p)))
    out = dict(name=name, order=len(PGm), pg=pg, brav=brav, symmorphic=symm, sg=sg, orbits=orbits, ops=ops, ntrans=len(trans), G=G)
    if show:
        print(f'  {name}: lattice isometries {len(Ms)}; point group {pg} (order {len(PGm)}); lattice {brav}; '
              f'{"symmorphic" if symm else "not symmorphic"}; space group {sg}')
        for c, n, so, sn, rep in orbits:
            print(f'      orbit {c}: {n} per primitive cell, site symmetry {sn} (order {so}), e.g. ({", ".join(rep)})')
    return out
CUB = [(q5(1), q5(0), q5(0)), (q5(0), q5(1), q5(0)), (q5(0), q5(0), q5(1))]
def fr3(*v): return tuple(Fr(x) for x in v)

head('controls for the symmetry finder: AFLOW structures typed in, then one wrong structure')
FCCB = [(q5(0), q5(H2), q5(H2)), (q5(H2), q5(0), q5(H2)), (q5(H2), q5(H2), q5(0))]
def cart_to(basis, P): return tuple(rat(x) for x in coords(basis, tuple(q5(x) for x in P)))
c15 = [('Mg', cart_to(FCCB, fr3(Fr(1, 8), Fr(1, 8), Fr(1, 8)))), ('Mg', cart_to(FCCB, fr3(Fr(7, 8), Fr(7, 8), Fr(7, 8))))] + \
      [('Cu', cart_to(FCCB, p)) for p in [fr3(H2, H2, H2), fr3(Fr(1, 4), Fr(1, 4), H2), fr3(Fr(1, 4), H2, Fr(1, 4)), fr3(H2, Fr(1, 4), Fr(1, 4))]]
r = analyse('AFLOW Cu2Mg (C15)', FCCB, c15)
check('control: C15 recovered as Fd-3m, Mg site -43m, Cu site -3m', r['sg'] == 'Fd-3m (No. 227)' and [o[3] for o in r['orbits']] == ['-43m', '-3m'])
reo3 = [('Re', fr3(0, 0, 0)), ('O', fr3(H2, 0, 0)), ('O', fr3(0, H2, 0)), ('O', fr3(0, 0, H2))]
r = analyse('AFLOW alpha-ReO3 (D0_9)', CUB, reo3)
check('control: ReO3 recovered as Pm-3m, 1 + 3 sites', r['sg'] == 'Pm-3m (No. 221)' and [o[1] for o in r['orbits']] == [1, 3])
pero = [('Ca', fr3(0, 0, 0)), ('Ti', fr3(H2, H2, H2)), ('O', fr3(0, H2, H2)), ('O', fr3(H2, 0, H2)), ('O', fr3(H2, H2, 0))]
r = analyse('AFLOW cubic perovskite (E2_1)', CUB, pero)
check('control: perovskite recovered as Pm-3m', r['sg'] == 'Pm-3m (No. 221)')
TET = [(q5(1), q5(0), q5(0)), (q5(0), q5(1), q5(0)), (q5(0), q5(0), q5(Fr(13, 10)))]
r = analyse('AFLOW CuTi3 (L6_0), c/a = 1.3', TET, [('Cu', fr3(0, 0, 0)), ('Ti', fr3(H2, H2, 0)), ('Ti2', fr3(0, H2, H2)), ('Ti2', fr3(H2, 0, H2))])
check('control: CuTi3 recovered as P4/mmm', r['sg'] == 'P4/mmm (No. 123)')
BCC = [(q5(-H2), q5(H2), q5(H2)), (q5(H2), q5(-H2), q5(H2)), (q5(H2), q5(H2), q5(-H2))]
r = analyse('body-centred cubic (A2)', BCC, [('W', fr3(0, 0, 0))])
check('control: A2 recovered as Im-3m', r['sg'] == 'Im-3m (No. 229)')
bad = list(c15); bad[2] = ('Cu', cart_to(FCCB, fr3(H2, H2, Fr(5, 8))))
r = analyse('C15 with one Cu moved (wrong)', FCCB, bad)
check('control: the wrong structure is rejected (not Fd-3m)', r['sg'] != 'Fd-3m (No. 227)' and r['order'] < 48)

# ================================================================== the six pieces: site sets and symmetry of the tilings
head('(c) the periodic tilings of #126 Corollary 2 (piece + turned piece on the lattice a1, a2, a3): site sets and symmetry')
def cyc(v): return [v, (v[2], v[0], v[1]), (v[1], v[2], v[0])]
ICO = []
for s1 in (1, -1):
    for s2 in (1, -1): ICO += cyc((q5(0), q5(s1), s2 * PHI))
IPH = PHI - 1
DOD = [tuple(q5(x) for x in v) for v in itertools.product((1, -1), repeat=3)]
for s1 in (1, -1):
    for s2 in (1, -1): DOD += cyc((q5(0), s1 * IPH, s2 * PHI))
def n2(v): return dot(v, v)
def ico_faces():
    return [(ICO[i], ICO[j], ICO[k]) for i, j, k in itertools.combinations(range(12), 3)
            if n2(vsub(ICO[i], ICO[j])) == 4 and n2(vsub(ICO[i], ICO[k])) == 4 and n2(vsub(ICO[j], ICO[k])) == 4]
def dod_cones():
    e2 = min((n2(vsub(DOD[i], DOD[j])) for i in range(20) for j in range(i + 1, 20)), key=float)
    out = []
    for ax in [(v[1], v[0], v[2]) for v in ICO]:     # the twelve five-fold axes of this dodecahedron: (1, 0, phi) and its images
        ds = [dot(ax, v) for v in DOD]; top = max(ds, key=float)
        f = [v for v, d in zip(DOD, ds) if d == top]; assert len(f) == 5
        C = tuple(sum((v[k] for v in f), Q5(0)) / 5 for k in range(3))
        out += [(C, p, q) for p, q in itertools.combinations(f, 2) if n2(vsub(p, q)) == e2]
    return out
IF = ico_faces(); DC = dod_cones()
assert len(IF) == 20 and len(DC) == 60
q3 = lambda *v: tuple(q5(x) for x in v)
PIECES = {   # outer corners X1, X2, X3 of one centre tetrahedron (centre O = 0); a_i = (2/3) X_i
    'T regular (the brief; #126 Theorem 1)': [q3(3, 3, 0), q3(3, 0, 3), q3(0, 3, 3)],
    'T of #126 (centre to face of the tetrahedron)': [q3(3, 3, 3), q3(3, -3, -3), q3(-3, 3, -3)],
    'O (centre to face of the octahedron)': [q3(3, 0, 0), q3(0, 3, 0), q3(0, 0, 3)],
    'C (centre, face centre, two ends of an edge)': [q3(Fr(3, 2), 0, 0), q3(Fr(3, 2), Fr(3, 2), Fr(3, 2)), q3(Fr(3, 2), Fr(3, 2), Fr(-3, 2))],
    'I (centre to face of the icosahedron: Cleo-Icos)': list(IF[0]),
    'D (centre, face centre, two ends of an edge)': list(DC[0]),
}
G3596 = Fr(35, 96)   # centroid of the piece H: (35/96)(a1 + a2 + a3); of the turned piece: (61/96)(a1 + a2 + a3)
# check of the centroid: tetrahedron (0, 3/2 e_i) of volume 9/16 and centroid 3/8, minus three corners of volume 1/48 each
check('centroid of the piece = (35/96)(a1+a2+a3)', (Fr(9, 16) * Fr(3, 8) - Fr(1, 48) * Fr(11, 8)) / Fr(1, 2) == G3596 and Fr(9, 16) - 3 * Fr(1, 48) == H2)
SITES = [('lattice point (tips, cut corners)', fr3(0, 0, 0)), ('edge midpoint (hexagon corners, long-edge sites)', fr3(H2, 0, 0)),
         ('edge midpoint (hexagon corners, long-edge sites)', fr3(0, H2, 0)), ('edge midpoint (hexagon corners, long-edge sites)', fr3(0, 0, H2))]
SITES1 = [('site', p) for c, p in SITES]
CENT = [('centroid of a piece', (G3596,) * 3), ('centroid of a piece', (1 - G3596,) * 3)]
PAIRC = [('hexagon centre', fr3(H2, H2, H2))]
TETC = [('centre of the uncut tetrahedron', (Fr(3, 8),) * 3), ('centre of the uncut tetrahedron', (Fr(5, 8),) * 3)]
SUM = {}
for nm, X in PIECES.items():
    basis = [vsc(Fr(2, 3), x) for x in X]
    print(f'\n {nm}: Gram matrix of a1, a2, a3 = {gram(basis)}')
    SUM[nm] = (analyse('sites, all alike', basis, SITES1), analyse('the tiling itself (sites + piece centroids)', basis, SITES1 + CENT),
               analyse('sites + hexagon centres', basis, SITES1 + PAIRC), analyse('sites + centres of the uncut tetrahedra', basis, SITES1 + TETC))
T, T6, O, C, I, D = [SUM[k] for k in PIECES]
check('T regular: sites + uncut centres = Fd-3m, sites one orbit (-3m), centres one orbit (-43m): the C15 arrangement',
      T[3]['sg'] == 'Fd-3m (No. 227)' and [o[3] for o in T[3]['orbits']] == ['-3m', '-43m'])
check('T regular: the tiling itself (which limb is kept) has only R-3m', T[1]['sg'] == 'R-3m (No. 166)')
check('O: sites = Pm-3m, orbits 1 (m-3m) + 3 (4/mmm)', O[0]['sg'] == 'Pm-3m (No. 221)' and [(o[1], o[3]) for o in O[0]['orbits']] == [(1, 'm-3m'), (3, '4/mmm')])
check('O: sites + hexagon centres = Pm-3m', O[2]['sg'] == 'Pm-3m (No. 221)' and [(o[1], o[3]) for o in O[2]['orbits']] == [(1, 'm-3m'), (3, '4/mmm'), (1, 'm-3m')])
check('O: the tiling itself has only R-3m; uncut centres break the cubic symmetry', O[1]['sg'] == 'R-3m (No. 166)' and O[3]['sg'] == 'R-3m (No. 166)')
check('C: sites = P4/mmm, orbits 1 + 1 + 2', C[0]['sg'] == 'P4/mmm (No. 123)' and sorted(o[1] for o in C[0]['orbits']) == [1, 1, 2])
check('I and T of #126: sites = R-3m; D: sites = Cmmm', I[0]['sg'] == 'R-3m (No. 166)' and T6[0]['sg'] == 'R-3m (No. 166)' and D[0]['sg'] == 'Cmmm (No. 65)')
print('  summary: ' + '; '.join(f'{k.split(" (")[0]}: sites {v[0]["sg"]}, tiling {v[1]["sg"]}' for k, v in SUM.items()))

# ---- O: literal comparison with AFLOW ReO3 and perovskite; Cu3Au and CsCl as controls
head('(c) octahedron: comparison with AFLOW prototypes (same point set, species by kind of corner)')
def same_cubic(A, Bset):
    """Maps p -> R p + t (R of the 48, t in halves) taking the coloured set A onto Bset for some matching of colours."""
    A = [(c, tuple(Fr(x) for x in p)) for c, p in A]; Bset = [(c, tuple(Fr(x) for x in p)) for c, p in Bset]
    ca, cb = sorted({c for c, p in A}), sorted({c for c, p in Bset})
    if len(ca) != len(cb) or len(A) != len(Bset): return []
    out = []
    for R in SP:
        for t in itertools.product((Fr(0), H2), repeat=3):
            img = [(c, mod1(vadd(act(R, p), t))) for c, p in A]
            for pm in itertools.permutations(cb):
                m = dict(zip(ca, pm))
                if {(m[c], p) for c, p in img} == {(c, mod1(p)) for c, p in Bset}: out.append((R, t, m))
    return out
osites = [('L', fr3(0, 0, 0)), ('M', fr3(H2, 0, 0)), ('M', fr3(0, H2, 0)), ('M', fr3(0, 0, H2))]
m = same_cubic(osites, reo3)
check('O sites = AFLOW ReO3 positions literally (Re 1a = lattice points, O 3d = edge midpoints)', any(t == (0, 0, 0) and R == ((0, 1, 2), (1, 1, 1)) for R, t, mm in m), m[0][2] if m else '')
m = same_cubic(osites + [('X', fr3(H2, H2, H2))], pero)
check('O sites + hexagon centres = AFLOW cubic perovskite after the origin shift (1/2,1/2,1/2)', len(m) > 0,
      (tuple(str(x) for x in m[0][1]), m[0][2]) if m else '')
cu3au = [('Au', fr3(0, 0, 0)), ('Cu', fr3(0, H2, H2)), ('Cu', fr3(H2, 0, H2)), ('Cu', fr3(H2, H2, 0))]
check('control (wrong structure rejected): O sites are not Cu3Au (L1_2)', same_cubic(osites, cu3au) == [])
check('control (wrong structure rejected): lattice points + hexagon centres with the midpoints left in are not CsCl (B2)',
      same_cubic(osites + [('X', fr3(H2, H2, H2))], [('Cs', fr3(0, 0, 0)), ('Cl', fr3(H2, H2, H2))]) == [])
h13 = [p for p in itertools.product([Fr(k, 2) for k in range(0, 3)], repeat=3) if in_S(p) and sum(p) <= Fr(3, 2) and max(p) <= 1]
check('a closed piece holds exactly 13 sites of the tiling (its 10 corners and 3 long-edge sites): true for every piece, by the affine map',
      set(h13) == set(HC + HL) and len(h13) == 13)

# ---- O: the body tiling (truncated octahedra), and #126's build
head('(c) octahedron: the tiling by bodies (truncated octahedra, 8 pieces each) and the build of #126')
def to_tiling_pieces(R):
    """Unit cubes; each is cut across the diagonal joining its all-even corner to its all-odd corner (the two body centres)."""
    out = []
    for n in itertools.product(range(-R, R), repeat=3):
        sg = tuple(1 if x % 2 == 0 else -1 for x in n)                  # the all-even corner is n + (0 or 1)
        ev = tuple(n[k] if n[k] % 2 == 0 else n[k] + 1 for k in range(3))
        od = tuple(2 * n[k] + 1 - ev[k] for k in range(3))
        for tip, s in ((ev, sg), (od, tuple(-x for x in sg))):
            cs = [tuple(tip[k] + s[k] * c[k] for k in range(3)) for c in HC]
            ls = [tuple(tip[k] + s[k] * c[k] for k in range(3)) for c in HL]
            out.append((tip, cs, ls))
    return out
TOP = to_tiling_pieces(2)
at0 = [p for p in TOP if p[0] == (0, 0, 0)]
tov = {c for p in at0 for c in p[1] if c not in [(Fr(0),) * 3] and sum(abs(x) for x in c) == Fr(3, 2)}
check('8 pieces have their tip at a body centre; their hexagon corners are the 24 corners (+-1, +-1/2, 0) of the truncated octahedron',
      len(at0) == 8 and tov == {tuple(Fr(s) * x for s, x in zip(sg, pm)) for pm in itertools.permutations((Fr(1), H2, Fr(0))) for sg in itertools.product((1, -1), repeat=3)} and len(tov) == 24)
kinds = {}
for tip, cs, ls in TOP:
    for j, c in enumerate(cs): kinds.setdefault(c, set()).add('tip' if j == 0 else ('cut corner' if j <= 3 else 'hexagon corner'))
    for c in ls: kinds.setdefault(c, set()).add('long-edge site')
inner = {c: k for c, k in kinds.items() if max(abs(x) for x in c) <= 1}
check('in the body tiling every site has one kind only (tip, cut corner, hexagon corner or long-edge site)', all(len(k) == 1 for k in inner.values()))
BCC2 = [vsc(2, b) for b in BCC]                                             # body centres: all-even and all-odd points
cell = [(list(k)[0], cart_to(BCC2, c)) for c, k in kinds.items() if max(abs(x) for x in c) <= 2]
cellset = {}
for k, p in cell: cellset[mod1(p)] = k
r = analyse('body tiling, sites coloured by kind', BCC2, [(k, p) for p, k in cellset.items()])
check('body tiling: Im-3m; orbits per primitive cell 1 tip, 3 cut corners, 6 hexagon corners, 6 long-edge sites',
      r['sg'] == 'Im-3m (No. 229)' and sorted((o[0], o[1], o[3]) for o in r['orbits']) == [('cut corner', 3, '4/mmm'), ('hexagon corner', 6, '-42m'), ('long-edge site', 6, '4mm'), ('tip', 1, 'm-3m')])
check('body tiling: its sites, kinds forgotten, are again the ReO3 point set of the unit cube',
      all(in_S(c) for c in kinds) and {mod1(c) for c in inner} == set(S0))
conv = lambda c: mod1(tuple(x / 2 for x in c))                              # the cubic cell of edge 2 (two bodies)
KS = {k: {conv(c) for c, kk in kinds.items() if kk == {k}} for k in ('tip', 'cut corner', 'hexagon corner', 'long-edge site')}
Icen = lambda S: {mod1(vadd(p, t)) for p in S for t in (fr3(0, 0, 0), fr3(H2, H2, H2))}
Q4, Q34 = Fr(1, 4), Fr(3, 4)
check('body tiling, tips + cut corners = AFLOW high-pressure H3S (A3B_cI8_229_b_a): S 2a (0,0,0) on the tips, H 6b (1/2,0,0), ... on the cut corners',
      KS['tip'] == Icen({fr3(0, 0, 0)}) and KS['cut corner'] == Icen({fr3(H2, 0, 0), fr3(0, H2, 0), fr3(0, 0, H2)}))
D12 = Icen({fr3(Q4, 0, H2), fr3(Q34, 0, H2), fr3(H2, Q4, 0), fr3(H2, Q34, 0), fr3(0, H2, Q4), fr3(0, H2, Q34)})
check('body tiling, tips + hexagon corners = positions 2a + 12d (1/4,0,1/2), ... of Im-3m: the label AB6_cI14_229_a_d of high-pressure cubic CaH6 (Ca on the tips, H on the hexagon corners)',
      KS['hexagon corner'] == D12 and len(D12) == 12)
check('control (wrong sites rejected): the long-edge sites are 12e (x,0,0) with x = 1/4, not 12d',
      KS['long-edge site'] != D12 and KS['long-edge site'] == Icen({tuple(Fr(s, 4) if i == k else Fr(0) for i in range(3)) for k in range(3) for s in (1, 3)}))
def o_build(d):
    out = []
    for sg in itertools.product((1, -1), repeat=3):
        for kind, n in filled_build(d):
            cs, ls, tip = piece(kind, n)
            out.append((sg, kind, frozenset(tuple(s * x for s, x in zip(sg, c)) for c in cs), [tuple(s * x for s, x in zip(sg, c)) for c in ls],
                        tuple(s * x for s, x in zip(sg, tip))))
    return out
for d in range(0, 4):
    ob = o_build(d)
    sites = set().union(*[set(p[2]) | set(p[3]) for p in ob])
    ok = len({p[2] for p in ob}) == 8 * Ppyr(d + 1) and all(in_S(s) for s in sites)
    check(f'#126 octahedron build, depth {d}: {8 * Ppyr(d + 1)} pieces; all {len(sites)} sites lie in ONE periodic set, the ReO3 set of the unit cube', ok)

# ---- cube: P4/mmm, compressed ReO3; AFLOW P4/mmm prototypes as controls; the build's three domains
head('(c) cube: the tetragonal cell, comparison with AFLOW P4/mmm prototypes, and the build of #126')
a1, a2, a3 = [vsc(Fr(2, 3), x) for x in PIECES['C (centre, face centre, two ends of an edge)']]
t1, t2, cc = vsub(a2, a1), vsub(a3, a1), a1
check('cube piece: a1 = (1,0,0), a2 = (1,1,1), a3 = (1,1,-1) in units of a third of the cube edge', (a1, a2, a3) == (q3(1, 0, 0), q3(1, 1, 1), q3(1, 1, -1)))
check('tetragonal cell t1 = a2 - a1, t2 = a3 - a1, c = a1: right angles, |t1|^2 = |t2|^2 = 2, |c|^2 = 1, same lattice (det 1)',
      dot(t1, t2) == 0 and dot(t1, cc) == 0 and dot(t2, cc) == 0 and n2(t1) == 2 and n2(t2) == 2 and n2(cc) == 1
      and abs(det3(*[coords([a1, a2, a3], v) for v in (t1, t2, cc)]).a) == 1)
TB = [t1, t2, cc]
csites = [('S', cart_to(TB, tuple(sum((s[k] * b[k2] for k, b in zip(range(3), (a1, a2, a3))), Q5(0)) for k2 in range(3)))) for s in S0]
csites = [(c, mod1(p)) for c, p in csites]
print('      cube sites in the tetragonal cell:', sorted(tuple(str(x) for x in p) for c, p in csites))
check('cube sites = 1a (0,0,0), 1b (0,0,1/2), 2e (0,1/2,1/2), (1/2,0,1/2) of P4/mmm', {p for c, p in csites} == {fr3(0, 0, 0), fr3(0, 0, H2), fr3(0, H2, H2), fr3(H2, 0, H2)})
def same_tet(A, Bset):
    """Maps of P4/mmm's normaliser (swap of the two a axes, shifts by halves) taking the point set A onto Bset, colours forgotten."""
    A = {mod1(p) for c, p in A}; Bs = {mod1(tuple(Fr(x) for x in p)) for c, p in Bset}
    return [(sw, t) for sw in (0, 1) for t in itertools.product((Fr(0), H2), repeat=3)
            if {mod1(vadd(((p[1], p[0], p[2]) if sw else p), t)) for p in A} == Bs]
reo3t = [('Re', fr3(0, 0, 0)), ('O', fr3(H2, 0, 0)), ('O', fr3(0, H2, 0)), ('O', fr3(0, 0, H2))]
m = same_tet(csites, reo3t)
check('cube sites = the ReO3 positions in a cell compressed along one fourfold axis to c/a = 1/sqrt(2) (shift (0,0,1/2): "Re" on the a1 midpoints)',
      m == [(0, (Fr(0), Fr(0), H2)), (1, (Fr(0), Fr(0), H2))], [(sw, tuple(str(x) for x in t)) for sw, t in m])
check('... and c^2/a^2 = 1/2 exactly, so it is NOT similar to cubic ReO3 (which needs 1)', n2(cc) / n2(t1) == Fr(1, 2) and C[0]['order'] == 16)
cuti3 = [('a', fr3(0, 0, 0)), ('c', fr3(H2, H2, 0)), ('e', fr3(0, H2, H2)), ('e', fr3(H2, 0, H2))]
cacuo2 = [('a', fr3(0, 0, 0)), ('d', fr3(H2, H2, H2)), ('f', fr3(0, H2, 0)), ('f', fr3(H2, 0, 0))]
check('control (wrong structures rejected): cube sites are not the CuTi3 (L6_0) positions, nor the CaCuO2 positions', same_tet(csites, cuti3) == [] and same_tet(csites, cacuo2) == [])
check('control (known structure recovered): the same test finds CaCuO2 in a shifted copy of itself', len(same_tet([(c, vadd(p, fr3(H2, H2, 0))) for c, p in cacuo2], cacuo2)) > 0)
ccen = mod1(cart_to(TB, tuple((a1[k] + a2[k] + a3[k]) * H2 for k in range(3))))
check('cube: the hexagon centres fall on (1/2,1/2,1/2) of the tetragonal cell, the empty place of the layer z = 1/2', ccen == fr3(H2, H2, H2))
check('cube, sites + hexagon centres: not the CaCuO2 and not the CuTi3 positions either', same_tet(csites + [('X', ccen)], cacuo2) == [] and same_tet(csites + [('X', ccen)], cuti3) == [])
# the build: 24 cones
CV = [q3(*v) for v in itertools.product((Fr(3, 2), Fr(-3, 2)), repeat=3)]
ccones = []
for ax in range(3):
    for sg in (1, -1):
        f = [v for v in CV if v[ax] == sg * Fr(3, 2)]
        Cc = tuple(sum((v[k] for v in f), Q5(0)) / 4 for k in range(3))
        ccones += [(ax, [vsc(Fr(2, 3), x) for x in (Cc, p, q)]) for p, q in itertools.combinations(f, 2) if n2(vsub(p, q)) == 9]
assert len(ccones) == 24
def in_dom(k, P):
    s = coords(ccones[k][1], P)
    return all(x.b == 0 for x in s) and in_S(tuple(x.a for x in s))
def dom_gens(k):
    b = ccones[k][1]; return [vsc(H2, v) for v in b] + list(b)
def same_dom(j, k):
    def sub(j, k):   # periodic set of cone j inside that of cone k: the base points and the translates by a_i
        b = ccones[j][1]
        return all(in_dom(k, vsc(H2, v)) for v in b) and all(all(x.b == 0 and x.a.denominator == 1 for x in coords(ccones[k][1], v)) for v in b)
    return sub(j, k) and sub(k, j)
classes = []
for k in range(24):
    for cl in classes:
        if same_dom(cl[0], k): cl.append(k); break
    else: classes.append([k])
check('cube build: the 24 cones carry 3 different periodic site sets, 8 cones each (one per fourfold axis)',
      sorted(len(c) for c in classes) == [8, 8, 8] and all(len({ccones[k][0] for k in cl}) == 1 for cl in classes))
allc = set()
for k in range(24):
    b = ccones[k][1]
    for kind, n in filled_build(2):
        cs, ls, tip = piece(kind, n)
        for s in cs + ls: allc.add(tuple(sum((s[i] * b[i][j] for i in range(3)), Q5(0)) for j in range(3)))
def cube_class(P):
    x = [rat(v) for v in P]; odd = [(2 * v) % 2 == 1 for v in x]
    if all((2 * v).denominator == 1 for v in x):
        if not any(odd): return 'whole-number point'
        if all(odd): return 'body centre'
        if sum(odd) == 1: return 'edge midpoint'
    return 'other'
cls = {}
for P in allc: cls[cube_class(P)] = cls.get(cube_class(P), 0) + 1
check('cube build (depth 2): every site is a whole-number point, a body centre or an edge midpoint of the unit grid (a third of the cube edge)',
      'other' not in cls, cls)

# ================================================================== (b) the octahedron question
head("(b) #126's octahedron build against octahedra of T heptahedra")
def to_s(P):                                           # brief coordinates -> #126 frame (phi) -> s-coordinates of T0 (a_i = 2 f_i)
    x, y, z = [Fr(5 - v, 2) for v in P]
    return ((x + y - z) / 4, (x - y + z) / 4, (-x + y + z) / 4)
okU = okD = True; cells = set()
for o, s, cen in brief_arrangement(2):
    cs, ls = brief_solid(o, s)
    img = frozenset(to_s(P) for P in cs)
    n = tuple(min(p[k] for p in img) for k in range(3))
    kind = 'H' if s == -1 else 'W'
    pc, pl, tip = piece(kind, n)
    good = img == frozenset(pc) and {to_s(P) for P in ls} == set(pl) and to_s(cs[0]) == tip and all(x.denominator == 1 for x in n)
    if s == -1: okU &= good
    else: okD &= good
    cells.add((kind, n))
check('one affine map A (phi of PROOFS Section 7, then s-coordinates) sends the whole MgCu2 arrangement onto the unit cubes, each cut across the SAME diagonal (1,1,1): U -> half H, D -> half H\'',
      okU and okD and len(cells) == len(brief_arrangement(2)))
check('so A sends the copper sites onto the ReO3 point set of the unit cube (all sites of the octahedron-piece tiling)',
      all(in_S(to_s(P)) for o, s, cen in brief_arrangement(2) for P in sum(brief_solid(o, s), [])))
for d in (0, 1, 2, 3):
    ob = o_build(d); Rr = d + 3
    tiling = {frozenset(piece(k, n)[0]) for k in 'HW' for n in itertools.product(range(-Rr, Rr), repeat=3)}
    common = [p for p in ob if p[2] in tiling]
    ok = len(ob) == 8 * Ppyr(d + 1) and len(common) == 2 * Ppyr(d + 1) and {p[0] for p in common} == {(1, 1, 1), (-1, -1, -1)}
    check(f'depth {d}: of the {len(ob)} pieces of #126\'s octahedron build, exactly {2 * Ppyr(d + 1)} are pieces of that one tiling: the cones +++ and ---', ok)
ob = o_build(2)
check("#126's octahedron build: 8 pieces have their tip at the centre", sum(1 for p in ob if p[4] == (0, 0, 0)) == 8)
f = [(1, 1, 0), (1, 0, 1), (0, 1, 1)]
reg = []
for sg in itertools.product((1, -1), repeat=3):
    v = [tuple(sg[i] * x for x in f[i]) for i in range(3)]
    cosines = [Fr(sum(a * b for a, b in zip(v[i], v[j])), 2) for i, j in ((0, 1), (0, 2), (1, 2))]
    if cosines == [H2] * 3: reg.append(sg)
check('a linear map making the cone +++ regular (e_i -> f_i) makes the cone of signs s regular only for s = +++ and ---', sorted(reg) == [(-1, -1, -1), (1, 1, 1)])
# the eight regular pyramids, one in each octant (the body with the chat's count 8, 40, 112, ...)
def eight_pyramids(d):
    out = []
    for sg in itertools.product((1, -1), repeat=3):
        for kind, n in filled_build(d):
            cs, ls, tip = piece(kind, n)
            w = [tuple(sg[j] * sum(2 * c[i] * f[i][j] for i in range(3)) for j in range(3)) for c in cs]
            out.append((sg, frozenset(w)))
    return out
for d in (0, 1, 2, 3):
    ep = eight_pyramids(d)
    ok = len({p[1] for p in ep}) == 8 * Ppyr(d + 1) and all(all(sg[j] * c[j] >= 0 for j in range(3)) for sg, cs in ep for c in cs)
    check(f'eight regular triangular pyramids, one in each octant, apex at the centre, depth {d}: {8 * Ppyr(d + 1)} pieces, each cone inside its own octant (no overlaps)', ok)
gaps = []
for sg in itertools.product((1, -1), repeat=3):
    P = (1, 0, 0); x, y, z = [Fr(sg[j] * P[j]) for j in range(3)]
    s = ((x + y - z) / 4, (x - y + z) / 4, (-x + y + z) / 4)
    gaps.append(all(v >= 0 for v in s))
check('... but they leave the six axis directions uncovered (the point (1,0,0) is in none of the eight cones): not a filled octahedron', not any(gaps))
print('      exact: eight regular corners have solid angle 8 (3 arccos(1/3) - pi) < 4 pi, since arccos(1/3) < pi/2')

# ================================================================== (d) icosahedron and dodecahedron
head('(d) icosahedron and dodecahedron builds: Mackay and Bergman')
def wpt(b, s): return tuple(sum((s[i] * b[i][j] for i in range(3)), Q5(0)) for j in range(3))
def mackay(k):   # Mackay icosahedron with k shells round the centre: triangular lattice of each face, levels 0..k
    return {wpt(F, n) for F in IF for n in comps_le(k)}
def Nmack(i): return (10 * i ** 3 - 15 * i ** 2 + 11 * i - 3) // 3          # Canestrari, Nelli, Ferrando (arXiv:2406.07137): i shells with the centre
for k in range(0, 5):
    Mk = mackay(k); shell = {wpt(F, n) for F in IF for n in comps_le(k) if sum(n) == k}
    check(f'control (known cluster recovered): Mackay icosahedron, {k} shells: {len(Mk)} sites; outer shell {len(shell)}',
          len(Mk) == Nmack(k + 1) and (k == 0 or len(shell) == 10 * k * k + 2))
def X_of(cones, d):
    X, mid = set(), set()
    for F in cones:
        for kind, n in filled_build(d):
            cs, ls, tip = piece(kind, n)
            for j, c in enumerate(cs): (X if j <= 3 else mid).add(wpt(F, c))
            for c in ls: mid.add(wpt(F, c))
    return X, mid
for d in range(0, 3):
    X, mid = X_of(IF, d); Mk = mackay(d + 1)
    extra = X - Mk
    check(f'icosahedron filled build, depth {d}: tips + cut corners = the Mackay icosahedron of {d + 1} shells ({len(Mk)} sites) plus {20 * d * (d + 1) // 2} face points of the next shell',
          Mk <= X and len(extra) == 20 * d * (d + 1) // 2 and extra <= mackay(d + 2), f'{len(X)} points; midpoint sites {len(mid)}')
for n in range(0, 4):
    tri = set(); verts = set()
    for F in IF:
        for kind, cellv in [('H', c) for c in comps_le(n) if sum(c) == n] + [('W', c) for c in comps_le(n - 1) if sum(c) == n - 1]:
            cs, ls, tip = piece(kind, cellv)
            t = frozenset(wpt(F, c) for c in cs[1:4]); tri.add(t); verts |= t
    shell = {wpt(F, c) for F in IF for c in comps_le(n + 1) if sum(c) == n + 1}
    check(f'icosahedron skin {n}: its {20 * (n + 1) ** 2} pieces stand on the {20 * (n + 1) ** 2} triangles of Mackay shell {n + 1} ({10 * (n + 1) ** 2 + 2} sites), three cut corners on three neighbouring sites',
          len(tri) == 20 * (n + 1) ** 2 and verts == shell and len(shell) == 10 * (n + 1) ** 2 + 2)
Xd, midd = X_of(DC, 0)
check('control (wrong cluster rejected): dodecahedron body, tips + cut corners = 33 points (centre, 12, 20), not a Mackay icosahedron (13, 55, ...)', len(Xd) == 33)
Xi, midi = X_of(IF, 0); M2 = {wpt(F, tuple(Fr(x, 2) for x in n)) for F in IF for n in comps_le(2)}
check('control (wrong cluster rejected): ALL sites of the icosahedron body (85) are not the 55-site Mackay icosahedron of half spacing: 25 of its sites, the 30 edge-midpoint sites missing',
      len(Xi | midi) == 85 and len(M2) == 55 and len((Xi | midi) & M2) == 25 and len(M2 - (Xi | midi)) == 30)
for k in range(1, 4):
    sh = {wpt(F, n) for F in DC for n in comps_le(k) if sum(n) == k}
    check(f'dodecahedron: cut corners of skin {k - 1} = {30 * k * k + 2} points (the count 10T + 2 of the class (k,k), T = 3k^2), on the flat faces of a dodecahedron', len(sh) == 30 * k * k + 2)
def shells(pts):
    sh = {}
    for P in pts: sh[n2(P)] = sh.get(n2(P), 0) + 1
    return sorted(((float(r) ** 0.5, c, r) for r, c in sh.items()))
def show(name, pts, hc):
    sh = [s for s in shells(pts) if s[0] > 0]; r0 = sh[0][0]
    print(f'      {name}: ' + ', '.join(f'{c} at {r / r0:.3f}' for r, c, e in sh) + f' ; hexagon centres (not sites): ' + ', '.join(f'{c} at {r / r0:.3f}' for r, c, e in shells(hc)))
    return [(c, r / r0) for r, c, e in sh]
ihc = {wpt(F, (H2, H2, H2)) for F in IF}; dhc = {wpt(F, (H2, H2, H2)) for F in DC}
si = show('icosahedron body, shells of sites (count at radius / innermost radius)', Xi | midi, ihc)
sd = show('dodecahedron body', Xd | midd, dhc)
check('icosahedron body: sites 12, 12, 60 at radii 1 : 2 : 2.606 (icosahedron, icosahedron, truncated icosahedron); the 20 hexagon centres at 2.384',
      [c for c, r in si] == [12, 12, 60] and abs(si[1][1] - 2) < 1e-12)
# Bergman cluster from the AFLOW parameters (measured values: floats). Im-3, a = 14.16; sites 2a, 12e, 12e, 16f, 24g x3, 48h.
x2, x3, x4, y5, z5, y6, z6, y7, z7, x8, y8, z8 = 0.8203, 0.5998, 0.1836, 0.2942, 0.8806, 0.0908, 0.8499, 0.1748, 0.6993, 0.686, 0.0969, 0.332
gen = {'Mg 12e (x2)': (x2, 0, .5), 'Mg 12e (x3)': (x3, 0, .5), 'Mg 16f': (x4, x4, x4), 'Mg 24g': (0, y5, z5), 'Zn 24g I': (0, y6, z6), 'Zn 24g II': (0, y7, z7), 'Zn 48h': (x8, y8, z8)}
berg = []
for nm, p in gen.items():
    pts = set()
    for cy in range(3):
        qv = (p[cy], p[(cy + 1) % 3], p[(cy + 2) % 3])
        for sg in itertools.product((1, -1), repeat=3):
            for cen in ((0, 0, 0), (.5, .5, .5)):
                v = tuple(round(((sg[i] * qv[i] + cen[i] + .5) % 1.0) - .5, 6) for i in range(3))
                pts.add(v)
    rr = {}
    for v in pts:
        r = round(math.sqrt(sum(x * x for x in v)), 4)
        if r < 0.56: rr[r] = rr.get(r, 0) + 1
    for r, c in rr.items(): berg.append((r, c, nm))
berg.sort(); b0 = berg[0][0]
print('      Bergman cluster round the 2a site of Mg32(Al,Zn)49 (AFLOW parameters): ' + ', '.join(f'{c} {nm} at {r / b0:.3f}' for r, c, nm in berg))
bs = [(c, r / b0) for r, c, nm in berg]
def tot(lo, hi, L): return sum(c for c, r in L if lo < r < hi)
check('control (known cluster recovered): Bergman cluster as published: 12 at 1, 20 (12 + 8) at 1.81, 12 at 1.98, 60 (24 + 24 + 6 + 6) at 2.66 to 3.03',
      bs[0] == (12, 1.0) and tot(1.80, 1.82, bs) == 20 and tot(1.97, 2.0, bs) == 12 and tot(2.6, 3.05, bs) == 60 and tot(1.0, 3.05, bs) == 92,
      [(c, round(r, 3)) for c, r in bs])
check('icosahedron body against the Bergman cluster: both have 12 at 1, 12 at about 2 (2 exactly against 1.983) and a shell of 60; but the body has no '
      'site between the two icosahedra where Bergman has 20, and its 60 are at 2.606, below the Bergman range 2.663 to 3.029: NOT the same point set',
      tot(1.0, 1.999, si) == 0 and tot(1.0, 1.97, bs) == 20 and [c for c, r in si] == [12, 12, 60] and si[2][1] < min(r for c, r in bs if 2.6 < r < 3.05))
check('dodecahedron body against the Bergman cluster: 12, 20, 12 at 1 : 1.258 : 2 against 1 : 1.81 : 1.98: NOT the same point set',
      [c for c, r in sd[:3]] == [12, 20, 12] and abs(sd[1][1] - 1.81) > 0.5)
print('\n' + ('FINAL ok' if all(RES) else 'FINAL FAIL') + f' ({sum(RES)} of {len(RES)} checks)')
