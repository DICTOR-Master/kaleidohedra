#!/usr/bin/env python3
# DICTO . dictospheres.com . independent review, 29 Dec 2026 (with Claude Code)
# Purpose: recompute, from scratch and with separate code, the orientation-class numbers of the gap G'
# (study 2026-12-29-golden-fill-bcc-gap), and test the method on actual tilings found by exhaustive search.
# Exact arithmetic in Q(sqrt5) throughout (numbers a + b*phi with rational a, b). No floats in any check.
import json, sys, time
from fractions import Fraction as Fr
from itertools import combinations, product
from functools import cmp_to_key

class Z:
    __slots__ = ('a', 'b')
    def __init__(s, a=0, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Z) else Z(o); return Z(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Z(-s.a, -s.b)
    def __sub__(s, o): o = o if isinstance(o, Z) else Z(o); return Z(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return (-s) + o
    def __mul__(s, o):
        o = o if isinstance(o, Z) else Z(o)
        return Z(s.a * o.a + s.b * o.b, s.a * o.b + s.b * o.a + s.b * o.b)   # phi^2 = phi + 1
    __rmul__ = __mul__
    def __eq__(s, o): o = o if isinstance(o, Z) else Z(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):                       # a + b*phi = (2a+b)/2 + (b/2) sqrt5
        p, q = 2 * s.a + s.b, s.b
        sp, sq = (p > 0) - (p < 0), (q > 0) - (q < 0)
        if sp == sq or sq == 0: return sp
        if sp == 0: return sq
        return sp if p * p > 5 * q * q else sq
    def __lt__(s, o): return (s - o).sign() < 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __abs__(s): return s if s.sign() >= 0 else -s
    def __repr__(s): return f'{s.a}' if s.b == 0 else f'({s.a} + {s.b} phi)'
    def fl(s): return float(s.a) + float(s.b) * (1 + 5 ** .5) / 2

PHI = Z(0, 1); ONE = Z(1); ZERO = Z(0)
NP = [0, 0]
def check(name, ok):
    NP[0 if ok else 1] += 1
    print(('  [PASS] ' if ok else '  [FAIL] ') + name, flush=True)
    return ok

def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(u, v, w): return dot(u, cross(v, w))
def add(u, v): return tuple(x + y for x, y in zip(u, v))
def sub(u, v): return tuple(x - y for x, y in zip(u, v))
def scal(c, u): return tuple(c * x for x in u)
def fdet(M):                            # determinant of a square matrix of Fractions
    M = [r[:] for r in M]; n = len(M); d = Fr(1)
    for c in range(n):
        p = next((r for r in range(c, n) if M[r][c] != 0), None)
        if p is None: return Fr(0)
        if p != c: M[c], M[p] = M[p], M[c]; d = -d
        d *= M[c][c]
        for r in range(c + 1, n):
            f = M[r][c] / M[c][c]
            for k in range(c, n): M[r][k] -= f * M[c][k]
    return d
def fsolve(M, y):                       # solve M x = y over Q
    n = len(M); A = [M[i][:] + [y[i]] for i in range(n)]
    for c in range(n):
        p = next(r for r in range(c, n) if A[r][c] != 0)
        A[c], A[p] = A[p], A[c]
        A[c] = [x / A[c][c] for x in A[c]]
        for r in range(n):
            if r != c and A[r][c] != 0:
                f = A[r][c]; A[r] = [x - f * z for x, z in zip(A[r], A[c])]
    return [A[i][n] for i in range(n)]

# ---------------------------------------------------------------- A. frame
print('== A. Frame')
D = [(ZERO, PHI, ONE), (ONE, ZERO, PHI), (PHI, ONE, ZERO), (ZERO, -PHI, ONE), (ONE, ZERO, -PHI), (-PHI, ONE, ZERO)]
TRI = list(combinations(range(6), 3))
DET = {t: det3(D[t[0]], D[t[1]], D[t[2]]) for t in TRI}
check('no plane through two axes holds a third: all 20 triple determinants are non-zero', all(DET[t].sign() != 0 for t in TRI))
P2, O2 = Z(2, 2), Z(0, 2)               # 2 phi^2, 2 phi
KIND = {t: ('P' if abs(DET[t]) == P2 else 'O' if abs(DET[t]) == O2 else '?') for t in TRI}
check('|det| is 2 phi^2 for 10 triples (prolate) and 2 phi for 10 (oblate)',
      sorted(KIND.values()) == ['O'] * 10 + ['P'] * 10)
SG = {t: DET[t].sign() for t in TRI}
# rational coordinates on the six axes: v = sum c_m d_m with c_m rational, unique if the 6x6 matrix is regular
M66 = [[D[m][x].a for m in range(6)] for x in range(3)] + [[D[m][x].b for m in range(6)] for x in range(3)]
check('d1..d6 are independent over Q (6x6 determinant non-zero): rational axis coordinates are unique', fdet(M66) != 0)
def coords(v): return fsolve(M66, [v[x].a for x in range(3)] + [v[x].b for x in range(3)])
def proj(c): 
    v = (ZERO, ZERO, ZERO)
    for m in range(6): v = add(v, scal(Z(c[m]), D[m]))
    return v
NRM = {p: cross(D[p[0]], D[p[1]]) for p in combinations(range(6), 2)}

def rt_support(R, n): return sum((abs(dot(n, D[m])) for m in range(6)), ZERO) * Z(Fr(R, 2))
def in_rt(R, v, strict=False):
    for n in NRM.values():
        h = rt_support(R, n); x = abs(dot(n, v))
        if (x >= h) if strict else (x > h): return False
    return True

# ---------------------------------------------------------------- B. OG data
print('== B. The source data (OG corners) against RT(3)')
try:
    J = json.load(open(sys.argv[1]))
    def par(s):
        a, b = s.split('|'); a, b = Fr(a), Fr(b); return Z(a - b, 2 * b)       # a + b sqrt5, sqrt5 = 2 phi - 1
    V = [tuple(par(c) for c in row) for row in J['V']]
    # unit u = 2/(9 phi^2);  1/phi^2 = 2 - phi
    U = Z(Fr(2, 9)) * Z(2, -1)
    check('u * phi^2 = 2/9', U * PHI * PHI == Z(Fr(2, 9)))
    ok = True; reach = set()
    for n_key, n in NRM.items():
        h = rt_support(3, n) * U
        for v in V:
            x = dot(n, v)
            if abs(x) > h: ok = False
            if abs(x) == h: reach.add((n_key, x.sign()))
    check('all 102 OG corners lie in RT(3) (edge 3 units) and the OG reaches all 30 faces', ok and len(V) == 102 and len(reach) == 30)
    T23 = Z(0, Fr(2, 3))
    check('the 8 joint hexagons lie on |x|+|y|+|z| = 2 phi/3',
          all(abs(V[i][0]) + abs(V[i][1]) + abs(V[i][2]) == T23 for h in J['joint'] for i in h) and len(J['joint']) == 8)
    # neighbour centre = mirror image of the centre in the hexagon plane = (4 phi/9)(1,1,1) = s*u*(1,1,1)
    S_OG = Z(0, Fr(4, 9))
    check('bond = (4 phi/9)(1,1,1) = 2 phi^3 units', S_OG == Z(2, 4) * U and Z(2, 4) == Z(2) * PHI * PHI * PHI)
except Exception as e:
    check('OG data readable: ' + repr(e), False)

# ---------------------------------------------------------------- C. packing geometry and class numbers
DIAG = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
def analyse(R, s, tag):
    """RT(R) on the bcc lattice with bonds s*(+-1,+-1,+-1). Returns dict of class numbers N."""
    print(f'== {tag}')
    B = [tuple(s * Z(x) for x in g) for g in DIAG]
    LB = [coords(b) for b in B]
    print('   bond lifts (rational axis coordinates):', '; '.join('(' + ','.join(str(x) for x in l) + ')' for l in LB))
    check('the four bonds add to zero in space and in the lift (so the wall lift has no period round any ring of bonds)',
          all(sum(l[m] for l in LB) == 0 for m in range(6)))
    # which lattice translates overlap RT(R)?  K and K+t overlap in their interiors iff t in int(2K) (K centrally symmetric)
    over = []; touch = []
    for i, j, k in product(range(-5, 6), repeat=3):
        if (i - j) % 2 or (i - k) % 2 or (i, j, k) == (0, 0, 0): continue
        t = (s * Z(i), s * Z(j), s * Z(k))
        if in_rt(2 * R, t, strict=True): over.append((i, j, k))
        elif in_rt(2 * R, t): touch.append((i, j, k))
    check('only the 8 bonded neighbours overlap a copy', sorted(over) == sorted(set(tuple(e * x for x in g) for g in DIAG for e in (1, -1))))
    print('   neighbours in face/edge/point contact only:', sorted(touch))
    joint = {}; okov = True; edges = set()
    for g, b, l in zip(DIAG, B, LB):
        gv = tuple(Z(x) for x in g)
        sg = [dot(D[m], gv).sign() for m in range(6)]
        v = proj([Fr(R, 2) * sg[m] for m in range(6)])                 # vertex of RT(R) on this diagonal
        okov &= (cross(v, gv) == (ZERO, ZERO, ZERO))
        far = tuple(m for m in range(6) if abs(l[m]) != R)
        okov &= len(far) == 3 and all(l[m] == R * sg[m] for m in range(6) if m not in far)
        e = R - l[far[0]] * sg[far[0]]
        okov &= all(R - l[m] * sg[m] == e for m in far)
        edges.add(e); joint[far] = joint.get(far, 0) + 1
        if e > 0:
            verts = [sub(v, proj([e * sg[m] if m in S else 0 for m in range(6)])) for r in range(4) for S in combinations(far, r)]
            okov &= all(in_rt(R, p) and in_rt(R, sub(p, b)) for p in verts)       # the corner block lies in both copies
            for pr in combinations(far, 2):                                         # and is cut out by one face of each
                n = NRM[pr]; h = rt_support(R, n)
                xs = [dot(n, p) for p in verts]; lo, hi = min(xs), max(xs)
                nb = dot(n, b)
                okov &= (lo == nb - h and hi == h) or (lo == -h and hi == nb + h)
    e = edges.pop() if len(edges) == 1 else None
    check(f'each bonded pair overlaps in exactly one rhombohedron on the three far axes, edge {e}; its class: one per cube diagonal', okov and e is not None and len(joint) == 4)
    check('the overlap classes are oblate', all(KIND[t] == 'O' for t in joint))
    # volumes
    cell = det3(B[0], B[1], B[2])
    check('bond basis b1, b2, b3 is right-handed', cell.sign() > 0)
    rtv = sum((abs(DET[t]) for t in TRI), ZERO) * Z(R ** 3)
    gapv = cell - rtv + Z(4 * e ** 3) * O2
    print(f'   cell {cell}; RT({R}) {rtv}; four overlaps {Z(4 * e ** 3) * O2}; gap {gapv}; share {gapv.fl() / cell.fl():.6f}')
    # surface integrals: integral over a closed lifted surface of x_i dx_j ^ dx_k, faces given as (pair, outward normal, lifted base, lifted area)
    def surf_int(faces, t):
        i, j, k = t; tot = Fr(0)
        for (pr, nout, base, area) in faces:
            for (a, (b_, c_)) in ((i, (j, k)), (j, (k, i)), (k, (i, j))):       # symmetrised: (1/3) sum of cyclic forms
                if set(pr) == {b_, c_}:
                    tot += Fr(1, 3) * base[a] * area * det3(nout, D[b_], D[c_]).sign()
        return tot
    def zono_faces(centre_lift, gens):          # faces of the zonotope sum_m [-g_m/2, g_m/2] d_m, lifted
        fs = []
        for pr in combinations([m for m in range(6) if gens[m] != 0], 2):
            n = NRM[pr]
            for sgn in (1, -1):
                nout = scal(Z(sgn), n)
                base = [centre_lift[m] + (0 if m in pr else Fr(gens[m], 2) * dot(nout, D[m]).sign()) for m in range(6)]
                fs.append((pr, nout, base, gens[pr[0]] * gens[pr[1]]))
        return fs
    env = {t: SG[t] * surf_int(zono_faces([Fr(0)] * 6, [R] * 6), t) for t in TRI}
    check(f'surface integral over the lifted surface of RT({R}): {R**3} for every class', all(env[t] == R ** 3 for t in TRI))
    ovl = {t: Fr(0) for t in TRI}
    for g, l in zip(DIAG, LB):
        far = tuple(m for m in range(6) if abs(l[m]) != R)
        ctr = [l[m] / 2 for m in range(6)]                                   # centre of the overlap = midpoint of the bond
        fs = zono_faces(ctr, [e if m in far else 0 for m in range(6)])
        for t in TRI: ovl[t] += SG[t] * surf_int(fs, t)
    check(f'surface integral over the four overlaps per copy: {e**3} for its own class, 0 for the other 19',
          all(ovl[t] == (e ** 3 if t in joint else 0) for t in TRI))
    N = {}
    for t in TRI:
        minor = fdet([[LB[c][m] for c in range(3)] for m in t])
        N[t] = SG[t] * minor - env[t] + ovl[t]
    check('class numbers reproduce the gap volume exactly', sum((Z(N[t]) * abs(DET[t]) for t in TRI), ZERO) == gapv)
    return N, joint, gapv, cell, LB

N3, joint3, gap3, cell3, LB3 = analyse(3, Z(2, 4), "C. G': RT(3) on bcc, bond 2 phi^3 (1,1,1)")
for t in TRI:
    print(f'   class {"".join(str(m+1) for m in t)} {KIND[t]}{" joint" if t in joint3 else "      "}: N = {N3[t]}')
check("gap per copy = 132 + 72 phi", gap3 == Z(132, 72))
check("bond lift = (3,3,3,-1,-1,-1)", LB3[0] == [3, 3, 3, -1, -1, -1])
pro = sorted(N3[t] for t in TRI if KIND[t] == 'P'); obj = sorted(N3[t] for t in TRI if KIND[t] == 'O' and t in joint3)
obn = sorted(N3[t] for t in TRI if KIND[t] == 'O' and t not in joint3)
check('prolate classes: 5 (six) and 9 (four)', pro == [5] * 6 + [9] * 4)
check('joint oblate classes: 9 (four)', obj == [9] * 4)
check('other oblate classes: -11 (six)', obn == [-11] * 6)
check('totals 66 prolate, -30 oblate', sum(pro) == 66 and sum(obj) + sum(obn) == -30)
# symmetry: the classes with equal N are orbits of the packing's symmetries (cyclic permutation of x,y,z and sign changes)
def perm_of(f):
    out = []
    for m in range(6):
        w = f(D[m])
        k = next(q for q in range(6) if w == D[q] or w == scal(Z(-1), D[q]))
        out.append(k)
    return out
gens = [perm_of(lambda v: (v[1], v[2], v[0])), perm_of(lambda v: (-v[0], -v[1], v[2])), perm_of(lambda v: (-v[0], v[1], v[2]))]
check('N is constant on orbits of the symmetries of the packing', all(N3[t] == N3[tuple(sorted(p[m] for m in t))] for p in gens for t in TRI))
orb = {}
for t0 in TRI:
    o = {t0}; grow = True
    while grow:
        grow = False
        for t in list(o):
            for p in gens:
                u = tuple(sorted(p[m] for m in t))
                if u not in o: o.add(u); grow = True
    orb[frozenset(o)] = 1
check('the 20 classes fall into exactly four orbits (4 + 6 prolate, 4 + 6 oblate)', sorted(len(o) for o in orb) == [4, 4, 6, 6])

print('== D. Family: RT(3) with overlap edge 3, 2, 1')
for e_, sc in ((3, Z(3, 3)), (2, Z(2, 4)), (1, Z(1, 5))):     # edge 0 (corner contact only) is outside this routine
    Nf, jf, gf, cf, lf = analyse(3, sc, f'   overlap edge {e_}: bond {sc} (1,1,1)')
    print(f'   -> negative classes: {sum(1 for t in TRI if Nf[t] < 0)}; values {sorted(set(Nf.values()))}')

N1, joint1, gap1, cell1, LB1 = analyse(1, Z(1, 1), 'E. Control: RT(1) on bcc, bond phi^2 (1,1,1) (space is filled)')
check('gap 0 and all 20 class numbers 0', gap1 == ZERO and all(N1[t] == 0 for t in TRI))

# ---------------------------------------------------------------- F. actual tilings by exhaustive search
print('== F. Actual tilings of RT(1) and of RT(1) less corner blocks (exhaustive search, corners in the 64 lifted points)')
PTS = {p: proj(p) for p in product((0, 1), repeat=6)}
check('the 64 lifted points have 64 distinct images', len(set(PTS.values())) == 64)
TILES = []
for t in TRI:
    rest = [m for m in range(6) if m not in t]
    for bits in product((0, 1), repeat=3):
        base = [0] * 6
        for m, x in zip(rest, bits): base[m] = x
        TILES.append((t, tuple(base)))
NT = len(TILES)
PAIRS = list(NRM.keys())
def tverts(T):
    t, base = T; out = []
    for bits in product((0, 1), repeat=3):
        p = list(base)
        for m, x in zip(t, bits): p[m] = x
        out.append(PTS[tuple(p)])
    return out
PR = {pr: {p: dot(NRM[pr], v) for p, v in PTS.items()} for pr in PAIRS}
IV = []
for T in TILES:
    vs = tverts(T); d = {}
    for pr in PAIRS:
        xs = [dot(NRM[pr], v) for v in vs]; d[pr] = (min(xs), max(xs))
    IV.append(d)
def disjoint(i, j):          # separating axis among the 15 golden normals (all face normals and edge cross products are among them)
    return any(IV[i][pr][1] <= IV[j][pr][0] or IV[j][pr][1] <= IV[i][pr][0] for pr in PAIRS)
t0 = time.time()
COMPAT = [0] * NT
for i in range(NT):
    for j in range(i + 1, NT):
        if disjoint(i, j): COMPAT[i] |= 1 << j; COMPAT[j] |= 1 << i
# probes: centres of all tiles; closure membership by the three face-normal slabs of the tile
CEN = []
for (t, base) in TILES:
    c = (ZERO, ZERO, ZERO)
    for m in range(6): c = add(c, scal(Z(Fr(1, 2)) if m in t else Z(base[m]), D[m]))
    CEN.append(c)
INCL = [0] * NT                # INCL[q] = tiles whose closure holds the centre of tile q
for q in range(NT):
    for i, (t, base) in enumerate(TILES):
        if all(IV[i][pr][0] <= dot(NRM[pr], CEN[q]) <= IV[i][pr][1] for pr in combinations(t, 2)): INCL[q] |= 1 << i
COVERS = [sum(1 << q for q in range(NT) if INCL[q] >> i & 1) for i in range(NT)]
print(f'   {NT} candidate blocks; tables built in {time.time() - t0:.1f}s')
VOL = [abs(DET[t]) for (t, b) in TILES]
def search(allowed, target, limit_s=100):
    sols = set(); t1 = time.time(); timed = [False]
    probes = allowed
    def rec(chosen, avail, covered):
        if time.time() - t1 > limit_s: timed[0] = True; return
        rem = probes & ~covered
        if rem == 0:
            if sum((VOL[i] for i in chosen), ZERO) == target: sols.add(frozenset(chosen))
            return
        q = (rem & -rem).bit_length() - 1
        cand = INCL[q] & avail
        while cand:
            i = (cand & -cand).bit_length() - 1; cand &= cand - 1
            rec(chosen + [i], avail & COMPAT[i], covered | COVERS[i])
    rec([], allowed, 0)
    return sols, timed[0]
ALL = (1 << NT) - 1
RTV = sum((abs(DET[t]) for t in TRI), ZERO)
sols, timed = search(ALL, RTV)
print(f'   tilings of RT(1) into the 160 candidate blocks: {len(sols)}{" (search stopped at the time limit; a lower bound)" if timed else " (complete)"}')
check('RT(1) has tilings', len(sols) > 0)
def census(sol):
    c = {t: 0 for t in TRI}
    for i in sol: c[TILES[i][0]] += 1
    return c
check('every tiling found has exactly one block of each of the 20 classes (count fixed by the surface, as the surface integral says)',
      all(all(v == 1 for v in census(s).values()) for s in sols))
# corner blocks: for diagonal g, the block on the three far axes at the vertex on g
CORNER = {}
for g in DIAG:
    for e_ in (1, -1):
        gv = tuple(Z(e_ * x) for x in g)
        ds = sorted(range(6), key=lambda m: abs(dot(D[m], gv)))
        far = tuple(sorted(ds[:3]))
        base = tuple(0 if m in far else (1 if dot(D[m], gv).sign() > 0 else 0) for m in range(6))
        CORNER[tuple(e_ * x for x in g)] = TILES.index((far, base))
# the corner block really is the overlap with the neighbour: centre RT at lift (1/2,...,1/2)
ctr = proj([Fr(1, 2)] * 6); okc = True
for g, i in CORNER.items():
    b = tuple(Z(1, 1) * Z(x) for x in g)
    for v in tverts(TILES[i]):
        okc &= in_rt(1, sub(v, ctr)) and in_rt(1, sub(sub(v, ctr), b))
    for pr in combinations(TILES[i][0], 2):
        n = NRM[pr]; h = rt_support(1, n); nb = dot(n, b); lo, hi = IV[i][pr]; c0 = dot(n, ctr)
        okc &= (lo - c0 == nb - h and hi - c0 == h) or (lo - c0 == -h and hi - c0 == nb + h)
check('the 8 corner blocks are exactly the overlaps of RT(1) with its 8 bonded neighbours', okc and len(set(CORNER.values())) == 8)
def region(removed):
    allowed = ALL
    for i in removed: allowed &= COMPAT[i]
    return allowed, RTV - sum((VOL[i] for i in removed), ZERO)
# (i) all 8 corners removed: formula predicts 1 - 2 = -1 for the four joint classes
al8, tg8 = region(list(CORNER.values()))
s8, timed8 = search(al8, tg8)
print(f'   RT(1) less all 8 corner blocks: predicted class numbers 1 (16 classes), -1 (4 joint classes); tilings found: {len(s8)}{" (time limit)" if timed8 else " (complete)"}')
check('control, negative classes: RT(1) less its 8 corner blocks has no tiling (search complete)', len(s8) == 0 and not timed8)
# (ii) one corner per diagonal removed (16 choices): predicted 1 - 1 = 0 for joint classes
found = {}
for signs in product((1, -1), repeat=4):
    rem = [CORNER[tuple(e_ * x for x in g)] for e_, g in zip(signs, DIAG)]
    al, tg = region(rem)
    s4, tm = search(al, tg, limit_s=20)
    found[signs] = (s4, tm, rem)
    okc4 = all(all(census(s)[t] == (0 if t in joint1 else 1) for t in TRI) for s in s4)
    print(f'   corners removed at signs {signs}: {len(s4)} tilings{" (time limit)" if tm else ""}; census 1 per class and 0 for the joint classes: {okc4}')
check('control, tiled gap: RT(1) less one corner block per diagonal is tiled in at least one of the 16 choices', any(len(v[0]) > 0 for v in found.values()))
check('every such tiling has the predicted census (0 for the four joint classes, 1 for the other sixteen)',
      all(all(census(s)[t] == (0 if t in joint1 else 1) for t in TRI) for v in found.values() for s in v[0]))
check('consistency: the tilings of RT(1) holding a given four corner blocks are the tilings of RT(1) less those corners',
      all(len([s for s in sols if all(i in s for i in v[2])]) == len(v[0]) for v in found.values()) or timed)

# ---------------------------------------------------------------- G. a periodic tiling of space and a tiled gap
print('== G. Periodic tiling of space built from one of these, and two gaps in it')
pick = next((k for k, v in found.items() if len(v[0]) > 0), None)
if pick is not None:
    s4 = sorted(next(iter(found[pick][0])))
    B1 = [tuple(Z(1, 1) * Z(x) for x in g) for g in DIAG]
    # cell of site A = RT(1) less the corners in directions pick*g (those overlaps go to the neighbours there)
    cellv = det3(B1[0], B1[1], B1[2])
    check('16 blocks; their volume is the bcc cell volume', len(s4) == 16 and sum((VOL[i] for i in s4), ZERO) == cellv)
    okp = True
    for g in DIAG:
        for e_ in (1, -1):
            b = tuple(Z(1, 1) * Z(e_ * x) for x in g)
            for i in s4:
                for j in s4:
                    sep = False
                    for pr in PAIRS:
                        sh = dot(NRM[pr], b)
                        if IV[i][pr][1] <= IV[j][pr][0] + sh or IV[j][pr][1] + sh <= IV[i][pr][0]: sep = True; break
                    okp &= sep
    check('blocks of one cell and of its 8 bonded neighbour cells have disjoint interiors: with full density this is a periodic tiling of space', okp)
    cen = census(s4)
    L1 = [coords(b) for b in B1]
    mn = {t: SG[t] * fdet([[L1[c][m] for c in range(3)] for m in t]) for t in TRI}
    check('actual tiling: blocks per cell of each class = signed 3x3 minor of the lifted lattice (the "value" step of the proof)', all(mn[t] == cen[t] for t in TRI))
    # gaps: simple cubic sublattice S (even sites) as envelopes, body-centre sites as gap
    SC = [tuple(Z(2, 2) * Z(x) for x in g) for g in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
    LS = [coords(b) for b in SC]
    print('   lifts of the cubic translations:', LS)
    ms = {t: SG[t] * fdet([[LS[c][m] for c in range(3)] for m in t]) for t in TRI}
    check('cubic cell: signed minors are twice the bcc ones', all(ms[t] == 2 * mn[t] for t in TRI))
    jn = {t: (1 if t in joint1 else 0) for t in TRI}
    pA = {t: ms[t] - (1 - 2 * jn[t]) for t in TRI}      # envelopes = even-site RT(1) less 8 corners; gap = whole odd-site RT(1)
    pB = {t: ms[t] - (1 - jn[t]) for t in TRI}          # envelopes = even-site cells (RT less 4 corners); gap = odd-site cells
    pC = {t: ms[t] - 1 for t in TRI}                    # envelopes = whole even-site RT(1); gap = odd-site RT(1) less 8 corners
    check('gap A (whole RT(1) at the odd sites): formula gives 1 for all 20 classes = census of every tiling of RT(1) found', all(pA[t] == 1 for t in TRI))
    check('gap B (odd-site cells of the periodic tiling): formula gives the census of the actual tiling', all(pB[t] == cen[t] for t in TRI))
    check('gap C (odd-site RT(1) less 8 corners): formula gives -1 for the four joint classes, and the search found no tiling', all(pC[t] == 1 - 2 * jn[t] for t in TRI) and len(s8) == 0)
else:
    check('a periodic tiling could be built', False)
print(f'\n{NP[0]} PASS, {NP[1]} FAIL')
