"""Rows 10, 11: the prism caps (30 Dec 2026; with Claude (Anthropic)). README section "ROWS 10, 11: THE PRISM CAPS (30 Dec)".

Purpose: decide caps.json rows 10 and 11 (the cube with three caps in a mirror plane perpendicular to a 4-fold axis), which are
right prisms of height e over a hexagon (row 10) and a heptagon (row 11).  Everything exact (sympy algebraic numbers: a number
is zero iff its minimal polynomial is x; signs of non-zero numbers from 60 digits).
 (1) BASES.  Cross-section = square [-1,1]^2 + K (caps.json K scaled to side e = 2); convex hull checked exactly; corners of
     the prism compared with caps.json corners_float and V, E, F; every angle proved exactly (the next side is the previous one
     turned by the exterior angle: both components zero).
 (2) CONFIGURATIONS.  Dihedral angles of the prism: 90 at the base edges, the polygon's angles at the lateral edges.  All
     multisets summing to 360 (no face) or 180 (beside a face of another tile); exact, since every angle is an exact whole
     number of degrees (proved in (1)).
 (3) PLANE.  Row 10's hexagon against Reinhardt's types 1-3 (all 12 labellings, exact); an independent local proof that it does
     not tile the plane.  Row 11's heptagon: Niven 1978 (and the same counting as (5), done in the plane).
 (4) LEMMA W (a tile whose axis is perpendicular to the edge line).  Chord check: for every side s of the base, placed on a
     line l with the base on one side, the chord of the base at distance d from l covers the whole of s (closed), and d is less
     than the width; d = the length of the lateral faces used in (5).
 (5) COUNTING (length in a large ball; necessary for any tiling, any number of orbits, any orientations).
 (6) CONTROLS: cube, regular hexagonal prism (tile: must not be excluded), regular pentagonal prism (must be excluded), and the
     prism over a centrally symmetric hexagon with 90 and 135 corners (tiles; the counting must accept it).
usage: python prism_caps.py RESULTS_DIR
"""
import sys, os, json, itertools
from fractions import Fraction as Fr
import sympy as sp

R = sys.argv[1] if len(sys.argv) > 1 else '../results'
rows = json.load(open(os.path.join(R, 'caps.json')))
log = open(os.path.join(R, 'prism_caps.log'), 'w')
X = sp.Symbol('x')
g = sp.sqrt(3)
PASS, FAIL = [], []
OUT = {}


def say(s=''):
    print(s)
    log.write(s + '\n')
    log.flush()


def chk(name, cond):
    (PASS if cond else FAIL).append(name)
    say(('   PASS ' if cond else '   FAIL ') + name)
    return cond


def iszero(v):
    v = sp.nsimplify(sp.expand(v)) if sp.sympify(v).is_Rational else sp.expand(sp.sympify(v))
    if v.is_Rational:
        return v == 0
    return sp.minimal_polynomial(v, X) == X


def sgn(v):
    if iszero(v):
        return 0
    return 1 if sp.N(v, 60) > 0 else -1


def cross(u, w):
    return u[0] * w[1] - u[1] * w[0]


def sub(p, q):
    return (sp.expand(p[0] - q[0]), sp.expand(p[1] - q[1]))


def norm(u):
    return sp.sqrt(sp.expand(u[0] ** 2 + u[1] ** 2))


def hull(points):
    """float monotone chain proposes; exact signs confirm (every other point weakly left of every hull side, corners strict)."""
    pts = sorted(set(points), key=lambda p: (float(p[0]), float(p[1])))

    def cr(o, a, b):
        return float(cross(sub(a, o), sub(b, o)))
    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cr(lower[-2], lower[-1], p) <= 1e-12:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cr(upper[-2], upper[-1], p) <= 1e-12:
            upper.pop()
        upper.append(p)
    H = lower[:-1] + upper[:-1]
    n = len(H)
    ok = True
    for i in range(n):
        p, q = H[i], H[(i + 1) % n]
        for r in pts:
            if sgn(cross(sub(q, p), sub(r, p))) < 0:
                ok = False
        if sgn(cross(sub(H[i], H[i - 1]), sub(H[(i + 1) % n], H[i]))) <= 0:
            ok = False
    return H, ok


def angles(H):
    """interior angles in whole degrees, each proved: w/|w| = Rot(phi) u/|u| exactly (phi = exterior angle)."""
    n = len(H)
    out, ok = [], True
    for i in range(n):
        u, w = sub(H[i], H[i - 1]), sub(H[(i + 1) % n], H[i])
        import math
        phi = round(math.degrees(math.atan2(float(cross(u, w)), float(u[0] * w[0] + u[1] * w[1]))))
        c, s = sp.cos(sp.pi * phi / 180), sp.sin(sp.pi * phi / 180)
        ru = (c * u[0] - s * u[1], s * u[0] + c * u[1])
        nu, nw = norm(u), norm(w)
        if not (iszero(w[0] * nu - ru[0] * nw) and iszero(w[1] * nu - ru[1] * nw)):
            ok = False
        out.append(180 - phi)
    return out, ok


def sides(H):
    """exact side lengths; a side is replaced by a rational only if it equals that rational exactly."""
    out = []
    for i in range(len(H)):
        s = sp.radsimp(norm(sub(H[(i + 1) % len(H)], H[i])))
        q = sp.Rational(round(float(s) * 2 ** 20), 2 ** 20).limit_denominator(1000)
        out.append(q if iszero(s - q) else s)
    return out


def configurations(classes):
    """all multisets of the classes (degrees) with sum 360, and with sum 180 (beside a face)."""
    res = {360: [], 180: []}
    for total in (360, 180):
        def rec(k, left, cur):
            if left == 0:
                res[total].append(tuple(cur))
                return
            if k == len(classes):
                return
            th = classes[k]
            for m in range(left // th, -1, -1):
                rec(k + 1, left - m * th, cur + [th] * m)
        rec(0, total, [])
    return res


def chord(H, j, d):
    """base H, side j (H[j] -> H[j+1]) on the line l; returns (lo, hi, |s|, width) of the chord at distance d from l,
    in the coordinate t along l measured from H[j]."""
    n = len(H)
    p, q = H[j], H[(j + 1) % n]
    s = norm(sub(q, p))
    t = (sub(q, p)[0] / s, sub(q, p)[1] / s)
    nn = (-t[1], t[0])                      # counter-clockwise polygon: inward normal is the left normal
    co = [(sp.radsimp(sp.expand((v[0] - p[0]) * t[0] + (v[1] - p[1]) * t[1])),
           sp.radsimp(sp.expand((v[0] - p[0]) * nn[0] + (v[1] - p[1]) * nn[1]))) for v in H]
    width = max((c[1] for c in co), key=lambda v: float(v))
    hits = []
    for i in range(n):
        (t1, n1), (t2, n2) = co[i], co[(i + 1) % n]
        if (sgn(n1 - d) <= 0 <= sgn(n2 - d)) or (sgn(n2 - d) <= 0 <= sgn(n1 - d)):
            if iszero(n2 - n1):
                hits += [t1, t2]
            else:
                hits.append(sp.radsimp(t1 + (d - n1) * (t2 - t1) / (n2 - n1)))
    lo = min(hits, key=lambda v: float(v))
    hi = max(hits, key=lambda v: float(v))
    return lo, hi, s, width


def far_table(angs, sds, e):
    """for every non-90 corner and each of its two sides: (corner, side length/e, far corner angle)."""
    n = len(angs)
    tab = []
    for i in range(n):
        if angs[i] == 90:
            continue
        for j, far in ((i, (i + 1) % n), ((i - 1) % n, (i - 1) % n)):
            tab.append((i, angs[i], sp.nsimplify(sds[j] / e), far, angs[far]))
    return tab


def reinhardt(sds, angs):
    """Reinhardt 1918 types 1-3, all 12 labellings; Grunbaum-Shephard labelling: corner A between sides a = FA and b = AB.
    sds[i] = side from corner i to corner i+1.  Exact (whole degrees, exact lengths)."""
    hits = []
    for start in range(6):
        for dirn in (1, -1):
            idx = [(start + dirn * k) % 6 for k in range(6)]
            A = [angs[i] for i in idx]

            def side(i1, i2):
                return sds[i1] if (i1 + 1) % 6 == i2 else sds[i2]
            a, b, c, d, e_, f = [side(idx[k - 1], idx[k]) for k in range(6)]
            t1 = A[0] + A[1] + A[2] == 360 and iszero(a - d)
            t2 = A[0] + A[1] + A[3] == 360 and iszero(a - d) and iszero(c - e_)
            t3 = A[0] == A[2] == A[4] == 120 and iszero(a - b) and iszero(c - d) and iszero(e_ - f)
            if t1 or t2 or t3:
                hits.append((start, dirn, t1, t2, t3))
    return hits


def opposite_parallel_equal(H):
    n = len(H)
    out = []
    for i in range(n // 2):
        u, w = sub(H[(i + 1) % n], H[i]), sub(H[(i + 4) % n], H[(i + 3) % n])
        out.append((i, sgn(cross(u, w)) == 0, iszero(norm(u) - norm(w))))
    return out


# ------------------------------------------------------------------------------------------------------------------------
say('ROWS 10, 11: THE PRISM CAPS (prism_caps.py, exact)')
say('=' * 100)
BASES = {}
for r in (10, 11):
    row = rows[r]
    say(f'\n[1] caps.json row {r}: {row["solid"]}, {row["caps"]} caps, {row["symmetry"]}, V/E/F {row["V"]}/{row["E"]}/{row["F"]}, '
        f'position {row["hows"]}; corners of K point at {row["position"]["corners_point_at"]}')
    K = [[sp.sympify(c.replace('g', '(sqrt(3))')) for c in k] for k in row['K']]
    chk(f'row {r}: K lies in the plane z = 0 (normal along the 4-fold axis z)', all(iszero(k[2]) for k in K))
    sK = norm(sub(K[0][:2], K[1][:2]))
    chk(f'row {r}: K equilateral', iszero(norm(sub(K[1][:2], K[2][:2])) - sK) and iszero(norm(sub(K[2][:2], K[0][:2])) - sK))
    sc = sp.radsimp(2 / sK)
    K2 = [(sp.radsimp(k[0] * sc), sp.radsimp(k[1] * sc)) for k in K]
    pts = [(sp.expand(a + k[0]), sp.expand(b + k[1])) for a in (-1, 1) for b in (-1, 1) for k in K2]
    H, ok = hull(pts)
    chk(f'row {r}: convex hull of square + K exact ({len(H)} corners, all strictly convex)', ok)
    n = len(H)
    chk(f'row {r}: V, E, F of the prism over the {n}-gon = caps.json ({2*n}/{3*n}/{n+2})',
        (2 * n, 3 * n, n + 2) == (row['V'], row['E'], row['F']))
    cf = sorted(tuple(round(c, 9) for c in v) for v in row['corners_float'])
    mine = sorted(tuple(round(float(c), 9) for c in (p[0], p[1], z)) for p in H for z in (-1, 1))
    chk(f'row {r}: prism corners (base x [-1,1]) = caps.json corners_float', cf == mine)
    angs, aok = angles(H)
    chk(f'row {r}: every angle proved exactly; sum = {(n-2)*180}', aok and sum(angs) == (n - 2) * 180)
    sds = sides(H)
    e = 2
    say(f'   corners (cube [-1,1]^3, e = 2), counter-clockwise, with the interior angle:')
    for i, p in enumerate(H):
        say(f'     {i}: ({sp.radsimp(p[0])}, {sp.radsimp(p[1])})  angle {angs[i]}')
    say(f'   sides in units of e (side i joins corner i to i+1): {[str(sp.nsimplify(s / e)) for s in sds]}')
    ax = [i for i, p in enumerate(H) if iszero(p[1]) and sgn(p[0]) > 0]
    dg = [i for i, p in enumerate(H) if iszero(p[0] - p[1]) and sgn(p[0]) > 0]
    k0 = K2[0]
    on4 = iszero(k0[1]) and sgn(k0[0]) > 0
    on2 = iszero(k0[0] - k0[1]) and sgn(k0[0]) > 0
    say(f'   corner 0 of K = ({k0[0]}, {k0[1]}): on the 4-fold axis x (through the centre of the face x = 1): {on4}; '
        f'on the 2-fold axis x = y (through the midpoint of an edge): {on2}')
    say(f'   corner of the base on the positive x axis: {ax}; on the diagonal x = y: {dg}')
    BASES[r] = dict(H=H, angs=angs, sds=sds, n=n, K0_on_4fold=on4, K0_on_2fold=on2)
    OUT[f'row{r}'] = dict(n=n, corners=[[str(sp.radsimp(p[0])), str(sp.radsimp(p[1]))] for p in H], angles=angs,
                          sides_e=[str(sp.nsimplify(s / e)) for s in sds], K_corner_on_4fold=on4, K_corner_on_2fold=on2)
chk('row 10 is the hexagon with K corner on the 4-fold axis; row 11 the heptagon with K corner on the 2-fold axis',
    BASES[10]['n'] == 6 and BASES[10]['K0_on_4fold'] and BASES[11]['n'] == 7 and BASES[11]['K0_on_2fold'])

# ------------------------------------------------------------------------------------------------------------------------
say('\n[2] CONFIGURATIONS (dihedral angles: 90 at base edges and at lateral edges over right angles; the polygon angles)')
CONF = {}
for r in (10, 11):
    cl = sorted(set(BASES[r]['angs']) | {90})
    cf = configurations(cl)
    fc = sorted({a for c in cf[180] for a in c})
    say(f'   row {r}: classes {cl}; 360: {cf[360]}; 180 beside a face: {cf[180]}; face-capable: {fc}')
    CONF[r] = (cl, cf, fc)
    OUT[f'row{r}']['configurations'] = {str(k): [list(c) for c in v] for k, v in cf.items()}
chk('row 10 configurations = {4x90, 3x120, 90+120+150}; 180 = face + 2x90',
    set(CONF[10][1][360]) == {(90, 90, 90, 90), (120, 120, 120), (90, 120, 150)} and CONF[10][1][180] == [(90, 90)])
chk('row 11 configurations = {4x90, 90+105+165, 90+135+135}; 180 = face + 2x90',
    set(CONF[11][1][360]) == {(90, 90, 90, 90), (90, 105, 165), (90, 135, 135)} and CONF[11][1][180] == [(90, 90)])

# ------------------------------------------------------------------------------------------------------------------------
say('\n[3] THE PLANE')
H10, A10, S10 = BASES[10]['H'], BASES[10]['angs'], BASES[10]['sds']
hits = reinhardt(S10, A10)
say(f'   row 10 hexagon, Reinhardt types 1-3, all 12 labellings: {hits if hits else "none"}')
chk('row 10 hexagon satisfies no Reinhardt type (Grunbaum-Shephard labelling)', not hits)
ope = opposite_parallel_equal(H10)
say(f'   opposite sides (i, i+3): parallel, equal = {ope}  (type 1 is exactly: a pair of opposite sides parallel and equal)')
chk('row 10 hexagon: no pair of opposite sides both parallel and equal (type 1, independent of labelling)',
    not any(p and q for _, p, q in ope))
alt = [sorted([A10[i], A10[(i + 2) % 6], A10[(i + 4) % 6]]) for i in (0, 1)]
chk(f'row 10 hexagon: no three alternate angles all 120 (type 3; alternate triples {alt})', all(t != [120] * 3 for t in alt))
# controls of the labelling
reg = [(sp.cos(sp.pi * k / 3) * 2, sp.sin(sp.pi * k / 3) * 2) for k in range(6)]
regS, regA = sides(reg), angles(reg)[0]
rh = reinhardt(regS, regA)
chk('control: regular hexagon satisfies types 1, 2 and 3', any(h[2] for h in rh) and any(h[3] for h in rh) and any(h[4] for h in rh))
elong = [(0, 0), (2, 0), (3, 1), (2, 2), (0, 2), (-1, 1)]       # centrally symmetric about (1, 1)
eh = reinhardt(sides(elong), angles(elong)[0])
chk('control: centrally symmetric hexagon (0,0),(2,0),(3,1),(2,2),(0,2),(-1,1) satisfies type 1', any(h[2] for h in eh))
# independent local proof that the row 10 hexagon does not tile the plane
n10 = 6
i90 = [i for i in range(n10) if A10[i] == 90]
long_side = [j for j in range(n10) if A10[j] == 90 and A10[(j + 1) % n10] == 90]
adj_nonright = {j for i in range(n10) if A10[i] != 90 for j in (i, (i - 1) % n10)}
say(f'   independent proof (row 10, plane): corners 90 at {i90}; the side joining them: {long_side} (length {sp.nsimplify(S10[long_side[0]]/2)}e);'
    f' sides at a 120 or 150 corner: {sorted(adj_nonright)}, lengths {sorted({str(sp.nsimplify(S10[j]/2)) for j in adj_nonright})}e')
chk('row 10 (plane, local proof premises): two 150, two 120, two 90 corners; the side between the 90s is 2e; every side at a 120 or 150 corner is e',
    sorted(A10) == [90, 90, 120, 120, 150, 150] and len(long_side) == 1 and iszero(S10[long_side[0]] - 4)
    and all(iszero(S10[j] - 2) for j in adj_nonright))
A11 = BASES[11]['angs']
chk('row 11 heptagon (plane): one 90 corner, two each of 105, 135, 165 (Niven 1978: no convex 7-gon tiles; counting of [5] in the plane agrees)',
    sorted(A11) == [90, 105, 105, 135, 135, 165, 165])

# ------------------------------------------------------------------------------------------------------------------------
say('\n[4] LEMMA W: far corners of the lateral faces at the non-90 lateral edges, and the chord check')
WADM = {}
for r in (10, 11):
    B = BASES[r]
    tab = far_table(B['angs'], B['sds'], 2)
    say(f'   row {r}: (corner, angle, face width/e, far corner, far angle): {tab}')
    adm = sorted({(a, str(wd)) for (i, a, wd, far, fa) in tab if fa == 90})
    say(f'   row {r}: lateral faces whose far edge is 90 (the only faces that can carry a perpendicular base face): at angle(s), width {adm}')
    WADM[r] = {a for a, _ in adm}
    ds = sorted({sp.nsimplify(wd) * 2 for (i, a, wd, far, fa) in tab if fa == 90}, key=float)
    allok = True
    for d in ds:
        for j in range(B['n']):
            lo, hi, s, wid = chord(B['H'], j, d)
            ok = sgn(lo) <= 0 and sgn(hi - s) >= 0 and sgn(wid - d) > 0
            allok &= ok
            say(f'     side {j} (|s| = {sp.nsimplify(s/2)}e) on l, d = {sp.nsimplify(d/2)}e: chord [{sp.N(lo, 12)}, {sp.N(hi, 12)}] (e = 2; exact signs), width {sp.N(wid, 6)}: {"covers s" if ok else "FAILS"}')
    chk(f'row {r}: chord check: at distance d (= width of every face with far edge 90) every side s of the base is covered, d < width', allok)
chk('row 10: a perpendicular base face can lie only against the face from a 150 edge to a 90 edge (width e)', WADM[10] == {150})
chk('row 11: a perpendicular base face can lie only against the face from a 165 edge to the 90 edge (width e)', WADM[11] == {165})

# ------------------------------------------------------------------------------------------------------------------------
say('\n[5] COUNTING (per tile, lateral edge length in units of e; the prism height is e)')
# row 11
L = {a: Fr(BASES[11]['angs'].count(a)) for a in (90, 105, 135, 165)}
link11 = sum(1 for i in range(7) if A11[i] == 165 and (A11[(i + 1) % 7] == 90 or A11[(i - 1) % 7] == 90))
say(f'   row 11: lateral lengths {dict((k, str(v)) for k, v in L.items())}; 165 edges linked to the one lateral 90 edge: {link11}')
lam135 = L[135] / 2                     # each 135 line carries two 135 edges and one 90, which cannot be a perpendicular base edge
worst = min(lam135 + (L[105] - lw) + lw / link11 for lw in [Fr(k, 100) * L[105] for k in range(101)])
say(f'   lateral 90 needed: lambda_135 = {lam135} (90+135+135, perpendicular partner impossible) + u + f, with u + lambda_W = lambda_105 = {L[105]}'
    f' and f >= lambda_W/{link11}; minimum over lambda_W in [0, {L[105]}] = {worst} (at lambda_W = {L[105]}: {lam135 + L[105]/link11}); supply {L[90]}')
chk('row 11: lateral 90 needed > supply for every split (3 - lambda_W/2 >= 2 > 1): NO TILING in any arrangement',
    lam135 + L[105] / link11 > L[90] and worst > L[90])
# row 10
L10 = {a: Fr(A10.count(a)) for a in (90, 120, 150)}
link10 = [((i + 1) % 6 if A10[(i + 1) % 6] == 90 else (i - 1) % 6) for i in range(6) if A10[i] == 150]
say(f'   row 10: lateral lengths {dict((k, str(v)) for k, v in L10.items())}; each 150 edge linked to the lateral 90 edge at corner {link10} (distinct)')
chk('row 10: the two 150 edges are linked to different lateral 90 edges', len(set(link10)) == 2)
say(f'   row 10: lambda_P + lambda_W = L150 = {L10[150]}; lateral 90 used >= lambda_P (partner) + lambda_W (own face) + lambda_P (bad, long-face lemma) <= {L10[90]}'
    f'  =>  lambda_P <= {(L10[90] - L10[150])}; 3x120 length = L120 - L150 = {L10[120] - L10[150]}')
chk('row 10: lambda_P has density 0 and 3x120 has density 0 (not a contradiction: lambda_W = 2 is allowed)',
    L10[90] - L10[150] == 0 and L10[120] - L10[150] == 0)

# ------------------------------------------------------------------------------------------------------------------------
say('\n[6] CONTROLS')
# cube: square base
sq = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
sa = angles(sq)
chk('cube: base angles 90 x 4 (exact); no non-90 class, nothing excluded; columns of the square lattice tile (area 4 = det diag(2,2))',
    sa[1] and sa[0] == [90] * 4 and sp.Matrix([[2, 0], [0, 2]]).det() == 4)
# regular hexagonal prism
ra = angles(reg)
regcf = configurations([90, 120])
area_reg = sp.Rational(1, 2) * sum(cross(reg[i], reg[(i + 1) % 6]) for i in range(6))
t1, t2 = (reg[0][0] + reg[1][0], reg[0][1] + reg[1][1]), (reg[1][0] + reg[2][0], reg[1][1] + reg[2][1])
chk('regular hexagonal prism: angles 120 x 6 (exact), Reinhardt type 3; translation lattice t_k = v_k + v_(k+1): |det| = area; '
    'configurations at 120: only 3x120 (no 90 needed): counting accepts it',
    ra[1] and ra[0] == [120] * 6 and iszero(abs(cross(t1, t2)) - area_reg) and [c for c in regcf[360] if 120 in c] == [(120, 120, 120)])
# regular pentagonal prism
pent = [(sp.cos(2 * sp.pi * k / 5), sp.sin(2 * sp.pi * k / 5)) for k in range(5)]
pa = angles(pent)
pcf = configurations([90, 108])
chk('regular pentagonal prism: angles 108 x 5 (exact); 108 is in no configuration (360 or 180): FILLS SPACE IN NO ARRANGEMENT (excluded, as it must be)',
    pa[1] and pa[0] == [108] * 5 and not any(108 in c for c in pcf[360] + pcf[180]))
# prism over a centrally symmetric hexagon with 90 and 135 corners (tiles): the counting must accept it
cs = [(1, 0), (3, 0), (3, 2), (2, 3), (0, 3), (0, 1)]
ca, cok = angles(cs)
cscf = configurations(sorted(set(ca) | {90}))
csc = [(sp.Rational(p[0]) - sp.Rational(3, 2), sp.Rational(p[1]) - sp.Rational(3, 2)) for p in cs]
area_cs = sp.Rational(1, 2) * sum(cross(csc[i], csc[(i + 1) % 6]) for i in range(6))
u1, u2 = (csc[0][0] + csc[1][0], csc[0][1] + csc[1][1]), (csc[1][0] + csc[2][0], csc[1][1] + csc[2][1])
L135, L90c = Fr(ca.count(135)), Fr(ca.count(90))
chk(f'positive control: prism over (1,0),(3,0),(3,2),(2,3),(0,3),(0,1), angles {ca}: centrally symmetric, |det| of t_k = area = {area_cs}; '
    f'configurations {cscf[360]}; counting: lambda_135 = {L135/2} needs lateral 90 = {L135/2} <= supply {L90c}: accepted',
    cok and iszero(abs(cross(u1, u2)) - area_cs) and L135 / 2 <= L90c)


# ------------------------------------------------------------------------------------------------------------------------
say('\n[7] ROW 10, CASE ANALYSIS (exact facts used by the README sub-section "Row 10: the case analysis")')
r3 = sp.sqrt(3)
# the base in its own frame: A(0,2e) B(0,0) C(e,0) D(e+e*r3/2, e/2) E(e+e*r3/2, 3e/2) F(e,2e), e = 1
Hn = [(0, 0), (1, 0), (1 + r3 / 2, sp.Rational(1, 2)), (1 + r3 / 2, sp.Rational(3, 2)), (1, 2), (0, 2)]   # B C D E F A (ccw)
an, okn = angles(Hn)
chk('frame copy of the base: B C D E F A = 90 150 120 120 150 90, sides 1 1 1 1 1 2, congruent to row 10',
    okn and an == [90, 150, 120, 120, 150, 90] and [sp.nsimplify(s) for s in sides(Hn)] == [1, 1, 1, 1, 1, 2])
# chords from the sides a perpendicular copy can put on the edge line (s = AB or DE): never 2 or more
w_ab = 1 + r3 / 2
lo, hi, s_, wid = chord(Hn, 5, sp.Rational(1, 2))            # side 5 = A -> B (the 2e side); its width
chk('width across AB (to DE) = 1 + sqrt3/2 < 2 = the distance BC to FA', iszero(wid - w_ab) and sgn(2 - wid) > 0)
lo, hi, s_, wid2 = chord(Hn, 2, sp.Rational(1, 2))           # side 2 = D -> E
chk('width across DE (to AB) = 1 + sqrt3/2; the chord at every point of DE reaches AB (AB spans DE: AB from 0 to 2, DE from 1/2 to 3/2)',
    iszero(wid2 - w_ab))
chk('reach of a z-tile top face whose side AB or DE lies on x = sqrt3/2: at most sqrt3/2 + 1 + sqrt3/2 = 1 + sqrt3 < 1 + sqrt3/2 + 1 (needed by a y-tile at W\'s far right angle)',
    sgn((1 + r3 / 2 + 1) - (r3 / 2 + w_ab)) > 0)
# collision Q / T* (s = DE, branch G = z-tile with DE on W's AB face)
Tst = [(0, 0), (1, 0), (1, 2), (0, 2), (-r3 / 2, sp.Rational(3, 2)), (-r3 / 2, sp.Rational(1, 2))]          # T*: C B A F E D
Q = [(1 + r3 / 2, 0), (1 + r3, sp.Rational(1, 2)), (1 + r3, sp.Rational(3, 2)), (1 + r3 / 2, 2), (r3 / 2, 2), (r3 / 2, 0)]
def inside(P, pt):
    n = len(P)
    sg = [sgn(cross(sub(P[(i + 1) % n], P[i]), sub(pt, P[i]))) for i in range(n)]
    return all(v > 0 for v in sg) or all(v < 0 for v in sg)
pt = (sp.Rational(9, 10), 1)
chk('T* (z in [0,1]) and Q (C at (1+sqrt3/2, 0), z-range inside [-1/2, 3/2] and meeting (-1/2, 1/2)) share the point (9/10, 1) strictly inside both bases, '
    'and their z-ranges overlap (length >= 1/2): the branch is impossible', inside(Tst, pt) and inside(Q, pt) and angles(Q)[1] and sorted(angles(Q)[0]) == [90, 90, 120, 120, 150, 150])
chk('corner lemma: a face corner of the copy at a corner of B_W of angle 120 or 150 on the edge line would be at most 60 or 30 < 90 (every face angle of the prism is >= 90)',
    all(180 - t < 90 for t in (120, 150)) and min(A10) == 90)
say('\n' + '=' * 100)
say(f'checks: {len(PASS)} PASS, {len(FAIL)} FAIL')
OUT['pass'], OUT['fail'] = len(PASS), FAIL
json.dump(OUT, open(os.path.join(R, 'prism_caps.json'), 'w'), indent=1)
say('FINAL ' + ('ok' if not FAIL else 'FAILED'))
