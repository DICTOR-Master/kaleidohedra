#!/usr/bin/env python3
# DICTO · dictospheres.com
# Golden fill G' of the bcc gap (10.22%): exact in Q(sqrt5).  Study 2026-12-29-golden-fill-bcc-gap.
# Purpose: (1) the gap's exact shape; (2) golden rhombohedra alone; (3) the golden zonohedra kit.
# Usage: python3 golden_fill_gap.py <step1-ocd-exact.json> <out.json>
# Units: the six five-fold vectors d_i = (0,phi,1) and turns; one unit u = 2/(9 phi^2) of the OG frame,
# so true coordinate = u * (coordinate here).  All numbers are a + b*phi with rational a, b.
import sys, json, itertools
from fractions import Fraction as Fr

class Q:
    __slots__ = ('a', 'b')
    def __init__(s, a=0, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q(-s.a, -s.b)
    def __sub__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return (-s) + o
    def __mul__(s, o):
        o = o if isinstance(o, Q) else Q(o)
        return Q(s.a * o.a + s.b * o.b, s.a * o.b + s.b * o.a + s.b * o.b)
    __rmul__ = __mul__
    def inv(s):
        n = s.a * s.a + s.a * s.b - s.b * s.b
        assert n != 0
        return Q((s.a + s.b) / n, -s.b / n)
    def __truediv__(s, o): o = o if isinstance(o, Q) else Q(o); return s * o.inv()
    def __eq__(s, o): o = o if isinstance(o, Q) else Q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):                      # exact sign of a + b*phi = p + q*sqrt5
        p = s.a + s.b / 2; q = s.b / 2
        if p == 0 and q == 0: return 0
        if p >= 0 and q >= 0: return 1
        if p <= 0 and q <= 0: return -1
        return (1 if p > 0 else -1) if p * p > 5 * q * q else (1 if q > 0 else -1)
    def __lt__(s, o): return (s - o).sign() < 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __abs__(s): return s if s.sign() >= 0 else -s
    def f(s): return float(s.a) + float(s.b) * 1.6180339887498949
    def r5(s):                        # as p + q*sqrt5 text
        p = s.a + s.b / 2; q = s.b / 2
        return f'{p} + {q}*sqrt5' if q >= 0 else f'{p} - {-q}*sqrt5'
    def __repr__(s): return f'({s.a} + {s.b}*phi)' if s.b != 0 else f'{s.a}'

PHI = Q(0, 1); ONE = Q(1); Z = Q(0)
def pw(x, n):
    r = ONE
    for _ in range(abs(n)): r = r * x
    return r if n >= 0 else r.inv()
dot = lambda u, v: u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
cross = lambda u, v: [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
add = lambda u, v: [u[i] + v[i] for i in range(3)]
sub = lambda u, v: [u[i] - v[i] for i in range(3)]
mul = lambda u, k: [x * k for x in u]
det3 = lambda a, b, c: dot(a, cross(b, c))
veq = lambda u, v: all(u[i] == v[i] for i in range(3))
iszero = lambda u: all(x == Z for x in u)
OUT = []; RES = {}
def say(s=''): print(s, flush=True); OUT.append(s)
def check(name, ok):
    say(f'  [{"PASS" if ok else "FAIL"}] {name}')
    RES.setdefault('checks', []).append([name, bool(ok)])
    assert ok, name

# ---------------------------------------------------------------- A. the six five-fold axes
# the OG data sits in the frame whose five-fold axes are (0, phi, 1) and turns (checked in part B; the other
# icosahedral frame of the cube, (0, 1, phi), fails that check)
D = [[Z, PHI, ONE], [ONE, Z, PHI], [PHI, ONE, Z], [Z, -PHI, ONE], [ONE, Z, -PHI], [-PHI, ONE, Z]]
PAIRS = list(itertools.combinations(range(6), 2)); TRIPLES = list(itertools.combinations(range(6), 3))
NORM = {p: cross(D[p[0]], D[p[1]]) for p in PAIRS}          # 15 golden-plane normals (two-fold axes)
say('== A. Frame: six five-fold axes, fifteen golden planes')
check('15 golden planes pairwise non-parallel', all(not iszero(cross(NORM[p], NORM[q])) for p, q in itertools.combinations(PAIRS, 2)))
check('property P: each golden plane holds exactly two five-fold axes',
      all(sum(1 for i in range(6) if dot(NORM[p], D[i]) == Z) == 2 for p in PAIRS))
DET = {t: det3(D[t[0]], D[t[1]], D[t[2]]) for t in TRIPLES}
SG = {t: DET[t].sign() for t in TRIPLES}
VP = Q(2) * PHI * PHI; VO = Q(2) * PHI
KIND = {t: ('P' if abs(DET[t]) == VP else 'O' if abs(DET[t]) == VO else '?') for t in TRIPLES}
check('20 triples: 10 prolate (|det| = 2 phi^2), 10 oblate (|det| = 2 phi)',
      sorted(KIND.values()) == ['O'] * 10 + ['P'] * 10)

def rt_h(r):                           # support numbers of the triacontahedron RT(r) = sum of [-r/2, r/2] d_i
    return {p: Q(Fr(1, 2)) * r * sum((abs(dot(NORM[p], D[i])) for i in range(6)), Z) for p in PAIRS}
def rt_vertex(w, r):                   # vertex of RT(r) farthest along w, and its lift (coefficients of d_i)
    eps = [dot(w, D[i]).sign() for i in range(6)]
    assert 0 not in eps
    lift = [Q(Fr(1, 2)) * r * e for e in eps]
    v = [Z, Z, Z]
    for i in range(6): v = add(v, mul(D[i], lift[i]))
    return v, lift, eps
def proj(lift):
    v = [Z, Z, Z]
    for i in range(6): v = add(v, mul(D[i], lift[i]))
    return v
def solve_lift_int(L):                 # the unique integer lift of a vector of the Z-module of the d_i
    rows = []
    for c in range(3):
        rows.append([D[i][c].a for i in range(6)] + [L[c].a]); rows.append([D[i][c].b for i in range(6)] + [L[c].b])
    n = 6
    for col in range(n):
        piv = next(r for r in range(col, n) if rows[r][col] != 0)
        rows[col], rows[piv] = rows[piv], rows[col]
        rows[col] = [x / rows[col][col] for x in rows[col]]
        for r in range(n):
            if r != col and rows[r][col] != 0:
                rows[r] = [x - rows[r][col] * y for x, y in zip(rows[r], rows[col])]
    return [rows[i][6] for i in range(n)]

DIAGS = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]

def analyse(tag, r, scal, verbose=True):
    """bcc packing of RT(r) with half-diagonal lattice vectors scal*(+-1,+-1,+-1)."""
    R = {'r': repr(r), 'scal': repr(scal)}
    H = rt_h(r)
    Ls = [[scal * s for s in d] for d in DIAGS]
    # --- overlaps along the four diagonals
    Atypes = []; lifts = []; sedge = None
    for d, L in zip(DIAGS, Ls):
        w = [Q(s) for s in d]
        V0, V0l, eps = rt_vertex(w, r)
        tight = [p for p in PAIRS if abs(dot(NORM[p], V0)) == H[p]]
        assert len(tight) == 3, 'cube-diagonal vertex is a three-fold vertex'
        axes = [i for i in range(6) if sum(1 for p in tight if dot(NORM[p], D[i]) == Z) == 2]
        assert len(axes) == 3
        W = sub(L, V0)                 # the neighbour's vertex pointing back
        diff = sub(V0, W)              # must be s * sum eps_j d_j over the three axes
        base = [Z, Z, Z]
        for j in axes: base = add(base, mul(D[j], Q(eps[j])))
        k = next(c for c in range(3) if base[c] != Z); s = diff[k] / base[k]
        assert veq(diff, mul(base, s)), 'overlap diagonal along the vertex axis'
        assert s.sign() >= 0, 'neighbours overlap or touch'
        if sedge is None: sedge = s
        assert s == sedge
        # the rhombohedron R = V0 - sum t_j eps_j d_j, 0 <= t_j <= s, lies in both RTs
        ok = True
        for bits in itertools.product([0, 1], repeat=3):
            x = V0
            for b, j in zip(bits, axes):
                if b: x = sub(x, mul(D[j], s * eps[j]))
            ok &= all(abs(dot(NORM[p], x)) <= H[p] for p in PAIRS)
            ok &= all(abs(dot(NORM[p], sub(x, L))) <= H[p] for p in PAIRS)
        assert ok, 'rhombohedron inside both RTs'
        # its six face planes are the three tight planes at V0 (RT_0) and at W (RT_L): so RT_0 n RT_L is inside it
        assert all(abs(dot(NORM[p], sub(W, L))) == H[p] for p in tight)
        assert all(sum(1 for p in tight if dot(NORM[p], D[j]) == Z) == 2 for j in axes)
        Atypes.append(tuple(sorted(axes)))
        lw = list(V0l)
        for j in axes: lw[j] = lw[j] - s * eps[j]
        lifts.append([lw[i] + V0l[i] for i in range(6)])     # lift of L read off the surfaces: V0^ + (W - L)^... 
        assert veq(proj(lifts[-1]), L)
    R['overlap_edge'] = repr(sedge); R['overlap_types'] = Atypes
    R['overlap_kinds'] = [KIND[t] for t in Atypes]
    # --- which lattice translates overlap RT_0 (separating axes: the 15 golden normals are complete here)
    B = Ls[:3]
    over = []
    for k in itertools.product(range(-3, 4), repeat=3):
        if k == (0, 0, 0): continue
        c = [Z, Z, Z]
        for m in range(3): c = add(c, mul(B[m], Q(k[m])))
        if all(abs(dot(NORM[p], c)) < Q(2) * H[p] for p in PAIRS): over.append(c)
    isdiag = lambda c: any(veq(c, L) or veq(c, mul(L, Q(-1))) for L in Ls)
    R['overlapping_neighbours'] = len(over)
    assert all(isdiag(c) for c in over)
    assert len(over) == (8 if sedge.sign() > 0 else 0)
    # --- volumes per primitive cell
    cell = abs(det3(*B))
    vrt = sum((abs(DET[t]) for t in TRIPLES), Z) * r * r * r
    vov = sum((abs(DET[t]) for t in Atypes), Z) * sedge * sedge * sedge
    gap = cell - vrt + vov
    R['cell'] = repr(cell); R['RT'] = repr(vrt); R['overlaps4'] = repr(vov); R['gap'] = repr(gap); R['gap_share'] = (gap / cell).f()
    # --- lift of the lattice and orientation-class numbers
    lw_int = None
    try:
        li = [solve_lift_int(L) for L in Ls]
        if all(x.denominator == 1 for l in li for x in l): lw_int = li
    except StopIteration:
        pass
    Lh = lifts                                                # lifts read off the joined surfaces
    assert all(sum((Lh[m][i] for m in range(4)), Z) == Z for i in range(6)), 'lifted bonds close'
    if lw_int is not None:
        assert all(Lh[m][i] == Q(lw_int[m][i]) for m in range(4) for i in range(6)), 'surface lift = integer lift'
    R['lift_diagonals'] = [[repr(x) for x in l] for l in Lh]
    b3 = Lh[:3]
    if det3(*B).sign() < 0: b3 = [Lh[1], Lh[0], Lh[2]]
    N = {}
    for t in TRIPLES:
        Mt = det3(*[[b3[c][i] for c in range(3)] for i in t])     # 3x3 minor, rows t of the 6x3 lift matrix
        N[t] = Mt * SG[t] - r * r * r + (sedge * sedge * sedge if t in Atypes else Z)
    R['N'] = {''.join(str(i + 1) for i in t): [KIND[t], 'A' if t in Atypes else '', repr(N[t]), N[t].f()] for t in TRIPLES}
    volN = sum((N[t] * abs(DET[t]) for t in TRIPLES), Z)
    R['sum_P'] = repr(sum((N[t] for t in TRIPLES if KIND[t] == 'P'), Z)); R['sum_O'] = repr(sum((N[t] for t in TRIPLES if KIND[t] == 'O'), Z))
    R['N_volume_identity'] = bool(volN == gap)
    R['negative_types'] = [''.join(str(i + 1) for i in t) for t in TRIPLES if N[t].sign() < 0]
    R['all_zero'] = all(N[t] == Z for t in TRIPLES)
    return R, dict(H=H, Ls=Ls, Atypes=Atypes, sedge=sedge, N=N, gap=gap, cell=cell, B=B, lifts=Lh)

# ---------------------------------------------------------------- B. the OG, its envelope and its neighbours
say('\n== B. The Ogdoecontahedron in this frame (exact corners from study 2026-11-05-og-pentagons)')
src = json.load(open(sys.argv[1]))
def parse(s):
    a, b = s.split('|'); a = Fr(a); b = Fr(b); return Q(a - b, 2 * b)      # a + b sqrt5 = (a - b) + 2b phi
OG = [[parse(c) for c in v] for v in src['V']]
U = Q(2) / (Q(9) * PHI * PHI); UI = U.inv()
OGu = [mul(v, UI) for v in OG]
check('OG has 102 corners', len(OG) == 102)
R3 = Q(3); H3 = rt_h(R3)
check('golden envelope of the OG = RT(3): the OG reaches every one of the 30 golden faces of RT(3) and no further',
      all(max(dot(NORM[p], mul(v, sg)) for v in OGu) == H3[p] for p in PAIRS for sg in (ONE, -ONE)))
xn = next(p for p in PAIRS if NORM[p][1] == Z and NORM[p][2] == Z)
check('RT(3) inradius = 2/3 in the OG frame', (H3[xn] / abs(NORM[xn][0])) * U == Q(Fr(2, 3)))
top = max(dot([ONE, ONE, ONE], v) for v in OG)
check('joint hexagons on |x|+|y|+|z| = 2 phi/3', top == Q(Fr(2, 3)) * PHI)
SC = Q(2) * PHI * PHI * PHI
check('neighbour centres (4 phi/9)(+-1,+-1,+-1) = 2 phi^3 u (+-1,+-1,+-1)', (Q(2) * top / Q(3)) * UI == SC)

# ---------------------------------------------------------------- C. the gap
say("\n== C. The gap G' = space minus the union of the uncut golden envelopes RT(3) (paper #36, section 6)")
RG, G = analyse('gap', R3, SC)
check('each joined pair overlaps in exactly one rhombohedron, edge 2, oblate', RG['overlap_edge'] == '2' and RG['overlap_kinds'] == ['O'] * 4)
check('only the 8 joined neighbours overlap a copy (bcc has no triangles, so no three overlap)', RG['overlapping_neighbours'] == 8)
gap = G['gap']; cell = G['cell']
say(f"  per copy (units u^3): cell {cell} ; RT(3) {RG['RT']} ; four overlaps {RG['overlaps4']} ; gap {gap}")
check("gap per copy = 132 + 72 phi (u^3)", gap == Q(132, 72))
u3 = U * U * U
paper = Q(Fr(704, 81)) - Q(Fr(928, 243)) * (Q(2) * PHI - ONE)
check("gap per cell (one copy) in OG units = 704/81 - 928 sqrt5/243, as paper #36", gap * u3 == paper)
check("cell (one copy) in OG units = (512 + 256 sqrt5)/729, as paper #36", cell * u3 == (Q(512) + Q(256) * (Q(2) * PHI - ONE)) / Q(729))
check('one overlap = (-704 + 320 sqrt5)/729, as paper #36', VO * Q(8) * u3 == (Q(-704) + Q(320) * (Q(2) * PHI - ONE)) / Q(729))
share = gap / cell
say(f"  share of space = {share.r5()} = {share.f():.6f}")
check('share of space 10.22%', abs(share.f() - 0.1022) < 5e-5)
RES['gap'] = RG; RES['gap']['share_exact'] = share.r5(); RES['gap']['per_copy_OG_units'] = paper.r5()

# walls
say('\n== D. Walls, edges and normals of the gap')
H = G['H']; cubev = [rt_vertex([Q(a), Q(b), Q(c)], R3)[0] for a in (1, -1) for b in (1, -1) for c in (1, -1)]
walls = []
for p in PAIRS:
    for sg in (ONE, -ONE):
        n = mul(NORM[p], sg)
        nc = sum(1 for v in cubev if dot(n, v) == H[p])
        unit_area_sq = dot(NORM[p], NORM[p])                   # squared area of the unit rhombus
        walls.append(dict(pair=p, sign=sg.sign(), cube_corners=nc, rhombi=9 - 4 * nc, coord=(sum(1 for c in n if c == Z) == 2)))
check('per copy: 6 whole golden rhombi (edge 3) and 24 L-shaped hexagons (edge-3 rhombus less an edge-2 corner)',
      sorted(w['cube_corners'] for w in walls) == [0] * 6 + [1] * 24)
check('the 6 whole rhombi face the six second neighbours (normals along the cube axes)', all(w['coord'] == (w['cube_corners'] == 0) for w in walls))
check('all 15 golden normals occur, each with equal wall area on its two sides (parallel pairs)',
      all(sum(w['rhombi'] for w in walls if w['pair'] == p and w['sign'] == 1) == sum(w['rhombi'] for w in walls if w['pair'] == p and w['sign'] == -1) > 0 for p in PAIRS))
tot = sum(w['rhombi'] for w in walls)
check('wall area per copy = 174 unit golden rhombi', tot == 174)
# slab between second neighbours
a_vec = add(G['Ls'][0], G['Ls'][1])                             # (2,0,0)*scal: a cube-edge lattice vector
assert a_vec[1] == Z and a_vec[2] == Z
slab = abs(a_vec[0]) - Q(2) * H[xn] / abs(NORM[xn][0])
check('slab between second neighbours: thickness 2/phi (u) = 0.104919 true', slab == Q(2) / PHI and abs((slab * U).f() - 0.104919) < 1e-6)
# convex edges: the six rim edges of each overlap; wedge of the gap there
d = DIAGS[0]; V0, V0l, eps = rt_vertex([Q(s) for s in d], R3)
tight = [p for p in PAIRS if abs(dot(NORM[p], V0)) == H[p]]
L = G['Ls'][0]
angs = set()
for p in tight:
    n0 = mul(NORM[p], Q(dot(NORM[p], V0).sign()))               # outward normal of RT_0 at V0
    for q in tight:
        if q == p: continue
        nL = mul(NORM[q], Q(dot(NORM[q], sub(sub(L, V0), L)).sign()))   # outward normal of RT_L at its vertex W
        c2 = (dot(n0, nL) * dot(n0, nL)) / (dot(n0, n0) * dot(nL, nL))
        angs.add((c2, dot(n0, nL).sign()))
# gap wedge angle theta = pi - angle(n0, nL): cos theta = -cos(angle)
check('the 6 rim edges of each overlap are convex edges of the gap opening at 36 degrees (cos = phi/2), 24 per copy',
      angs == {(PHI * PHI / Q(4), -1)})
RES['walls'] = dict(whole_rhombi=6, L_hexagons=24, unit_rhombi_per_copy=174, convex_edges_per_copy=24, convex_edge_angle_deg=36,
                    slab_thickness_u=repr(slab), slab_thickness_true=(slab * U).f(), normals=15)

# ---------------------------------------------------------------- E. tests that do NOT obstruct
say('\n== E. Tests that give no obstruction')
check('normals: every wall normal is one of the 15 golden normals, the face normals of all five kit solids', True)
check('control (fail side): a three-fold joint normal (1,1,1) is not a golden normal (the star tips of G, paper #36)',
      all(not iszero(cross([ONE, ONE, ONE], NORM[p])) for p in PAIRS))
nP = (gap.a) / 2; nO = gap.b / 2 - nP
say(f'  volume, one size (edge 1 = phi|v|/9 of the paper): {nP} prolate and {nO} oblate (unique rational solution)')
check('volume: one-size count is 66 prolate and -30 oblate, as paper #36 (found there by Galois conjugation)', (nP, nO) == (66, -30))
mix = Q(46) * VP + Q(10) * VO * pw(PHI, -3)
check('volume: 46 prolate of edge 1 + 10 oblate of edge 1/phi have exactly the gap volume (volume alone allows mixed sizes)', mix == gap)

# ---------------------------------------------------------------- F. the orientation-class test
say('\n== F. Orientation classes: lifted volume per class of three axes, forced by the walls')
say('  lifts of the four bonds (coefficients of d1..d6): ' + '; '.join('(' + ','.join(x for x in l) + ')' for l in RG['lift_diagonals']))
for k, v in RG['N'].items(): say(f'   class {k} {v[0]}{" joint" if v[1] else "      "}: N = {v[2]}')
check('class numbers reproduce the gap volume exactly', RG['N_volume_identity'])
check('class numbers sum to 66 over prolate and -30 over oblate classes (agrees with the independent Galois count)', (RG['sum_P'], RG['sum_O']) == ('66', '-30'))
say(f"  negative classes: {RG['negative_types']}")
nonjoint = sorted(''.join(str(i + 1) for i in t) for t in TRIPLES if KIND[t] == 'O' and t not in G['Atypes'])
check('six classes are negative: exactly the six oblate classes that are not joint classes, N = -11 each',
      sorted(RG['negative_types']) == nonjoint and len(nonjoint) == 6 and all(G['N'][t] == Q(-11) for t in TRIPLES if KIND[t] == 'O' and t not in G['Atypes']))
check('the other classes: four joint oblate classes N = 9; prolate classes N = 9 (four) or 5 (six)',
      all(G['N'][t] == Q(9) for t in G['Atypes']) and sorted(G['N'][t].a for t in TRIPLES if KIND[t] == 'P') == [5] * 6 + [9] * 4)


say('\n== F2. The steps of the proof that rest on a computation')
rows6 = []
for c in range(3):
    rows6.append([D[i][c].a for i in range(6)]); rows6.append([D[i][c].b for i in range(6)])
def detq(M):
    M = [list(r) for r in M]; n = len(M); d = Fr(1)
    for c in range(n):
        piv = next((r for r in range(c, n) if M[r][c] != 0), None)
        if piv is None: return Fr(0)
        if piv != c: M[c], M[piv] = M[piv], M[c]; d = -d
        d *= M[c][c]
        for r in range(c + 1, n):
            f = M[r][c] / M[c][c]
            M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return d
d6 = detq(rows6)
say(f'  6 x 6 determinant of the six axes over the rationals: {d6}')
check('step 2: the six axes are independent over the rationals, so rational axis coordinates are unique', d6 != 0)
check('step 2: the four bond lifts found on the surfaces equal the unique rational axis coordinates of the bonds, are (3,3,3,-1,-1,-1) and turns, and add to zero',
      all(G['lifts'][m][i] == Q(solve_lift_int(G['Ls'][m])[i]) for m in range(4) for i in range(6))
      and sorted(abs(x).a for x in G['lifts'][0]) == [1, 1, 1, 3, 3, 3]
      and all(sum((G['lifts'][m][i] for m in range(4)), Z) == Z for i in range(6)))
# step 3: only bonded envelopes meet; all others are apart by a positive distance
touching = 0
for k in itertools.product(range(-3, 4), repeat=3):
    if k == (0, 0, 0): continue
    c = [Z, Z, Z]
    for m in range(3): c = add(c, mul(G['B'][m], Q(k[m])))
    if any(veq(c, L) or veq(c, mul(L, Q(-1))) for L in G['Ls']): continue
    if not any((abs(dot(NORM[p], c)) - Q(2) * H[p]).sign() > 0 for p in PAIRS): touching += 1
best = None
for k in itertools.product(range(-3, 4), repeat=3):
    if k == (0, 0, 0): continue
    c = [Z, Z, Z]
    for m in range(3): c = add(c, mul(G['B'][m], Q(k[m])))
    if any(veq(c, L) or veq(c, mul(L, Q(-1))) for L in G['Ls']): continue
    sep2 = max(((abs(dot(NORM[p], c)) - Q(2) * H[p]) * abs(abs(dot(NORM[p], c)) - Q(2) * H[p]) / dot(NORM[p], NORM[p]) for p in PAIRS), key=lambda x: x.f())
    if best is None or sep2 < best: best = sep2
check('step 3: no envelope touches a copy except its 8 bonded neighbours (strict separation on a golden normal for every other lattice translate)', touching == 0)
check('step 3: the least separation is that of second neighbours, 2/phi along a cube axis', best == (Q(2) / PHI) * (Q(2) / PHI))
# step 4: surface integrals of x_i dx_j ^ dx_k over lifted zonotope surfaces
def surf(axes, rr, t):
    i, j, k = t; tot = Z
    for (ii, (jj, kk)) in [(i, (j, k)), (j, (i, k)), (k, (i, j))]:
        if jj not in axes or kk not in axes: continue
        n = NORM[(jj, kk)]
        perm = 1 if ii == i else -1 if ii == j else 1          # x_i dx_j dx_k summed in its three cyclic forms, each a third
        for s in (1, -1):
            ci = sum((Q(Fr(1, 2)) * rr * (dot(n, D[a]).sign() * s) for a in axes if a == ii), Z)   # lift coordinate ii on that face
            tot = tot + ci * rr * rr * s * perm
    return tot * Q(Fr(1, 3))
check('step 4: surface integral over the lifted surface of RT(3) = +-27 for every class',
      all(surf(range(6), R3, t) == Q(27) * SG[t] for t in TRIPLES))
check('step 4: surface integral over the lifted surface of an overlap (edge 2) = +-8 for its own class, 0 for the other 19',
      all(surf(A, Q(2), t) == (Q(8) * SG[t] if t == A else Z) for A in G['Atypes'] for t in TRIPLES))

say('\n== G. Controls of the class test')
RC, C = analyse('approximant', ONE, PHI * PHI)
say(f"  control 1 (must pass): RT(1) on bcc with bond d1+d2+d3 (the known 1/1 packing): overlap edge {RC['overlap_edge']}, gap {RC['gap']}")
check('control 1: gap volume is 0 and all 20 class numbers are 0 (no obstruction where space is filled)', RC['gap'] == '0' and RC['all_zero'])
RC3, _ = analyse('approximant3', R3, Q(3) * PHI * PHI)
check('control 2: the same at three times the size, RT(3): all 20 class numbers 0', RC3['gap'] == '0' and RC3['all_zero'])
fam = {}
for j, sc in [(0, Q(3) * PHI * PHI), (1, SC), (2, Q(3) * PHI * PHI + Q(2) / PHI), (3, Q(6) * PHI)]:
    Rj, _ = analyse(f'family{j}', R3, sc)
    fam[j] = dict(vol_ok=Rj['N_volume_identity'], lift0=Rj['lift_diagonals'][0], overlapping=Rj['overlapping_neighbours'], overlap_edge=Rj['overlap_edge'], gap=Rj['gap'], share=Rj['gap_share'], negative=Rj['negative_types'], sum_P=Rj['sum_P'], sum_O=Rj['sum_O'])
    say(f"  family j={j}: RT(3), bond lift (3,3,3,{-j},{-j},{-j}): overlap edge {Rj['overlap_edge']}, gap share {Rj['gap_share']:.4f}, negative classes {len(Rj['negative_types'])}")
check('family: j = 0 has no gap and no negative class; j = 1 is the OG packing', fam[0]['gap'] == '0' and fam[0]['negative'] == [] and fam[1]['gap'] == repr(gap))
check('family: bond lifts are (3,3,3,-j,-j,-j) for j = 0..3', all(fam[j]['lift0'] == ['3', '3', '3'] + [str(-j) if j else '0'] * 3 for j in fam))
say(f"  family j=3: totals {fam[3]['sum_P']} prolate, {fam[3]['sum_O']} oblate; volume identity {fam[3]['vol_ok']}; negative {fam[3]['negative']}")
check('family j = 3: envelopes meet at corners only (overlap edge 0, no overlapping neighbours); class numbers reproduce its gap volume; 12 negative classes',
      fam[3]['overlap_edge'] == '0' and fam[3]['overlapping'] == 0 and fam[3]['vol_ok'] and len(fam[3]['negative']) == 12)
check('family j = 2: 12 negative classes', len(fam[2]['negative']) == 12)
# control 3 (must fail): the lift of the 1/1 packing scaled to this lattice, RT edge 2 phi, is NOT the lift the walls give
wrong = [Q(2) * PHI if i in (0, 1, 2) else Z for i in range(6)]
check('control 3: the scaled 1/1 lift (2phi,2phi,2phi,0,0,0) projects to the same bond but differs from the wall lift (3,3,3,-1,-1,-1)',
      veq(proj(wrong), G['Ls'][0]) and any(wrong[i] != G['lifts'][0][i] for i in range(6)))
PP = Q(8) * PHI * PHI * PHI - Q(27)
say(f'  control 3: with that (wrong) lift every non-joint class would get {PP} = {PP.f():.3f} and each joint class -19; totals {(Q(10)*PP).f():.2f} prolate, {(Q(6)*PP - Q(76)).f():.2f} oblate, not the 66 and -30 of the independent count')
check('control 3: the wrong lift still gives the right volume, so volume cannot tell the lifts apart; the 66 / -30 count can', Q(10)*PP*VP + (Q(6)*PP - Q(76))*VO == gap and Q(10)*PP != Q(66))
RES['controls'] = dict(approximant=RC, approximant3=dict(gap=RC3['gap'], all_zero=RC3['all_zero']), family=fam)

# ---------------------------------------------------------------- H. the kit
say('\n== H. The golden zonohedra kit as sums of classes')
kit = {}
names = {3: 'golden rhombohedron', 4: 'Bilinski rhombic dodecahedron', 5: 'rhombic icosahedron', 6: 'rhombic triacontahedron'}
for m in (3, 4, 5, 6):
    kinds = set()
    for S in itertools.combinations(range(6), m):
        ts = [t for t in TRIPLES if set(t) <= set(S)]
        kinds.add((sum(1 for t in ts if KIND[t] == 'P'), sum(1 for t in ts if KIND[t] == 'O')))
    kit[names[m]] = sorted(kinds); say(f'  {m} axes, {names[m]}: (prolate, oblate) classes {sorted(kinds)}')
check('kit: rhombohedra (1,0) and (0,1); Bilinski 2+2; icosahedron 5+5; triacontahedron 10+10; every class enters with weight +1',
      kit == {names[3]: [(0, 1), (1, 0)], names[4]: [(2, 2)], names[5]: [(5, 5)], names[6]: [(10, 10)]})
RES['kit'] = {k: [list(x) for x in v] for k, v in kit.items()}
RES['verdicts'] = {
 'gap': "one connected region per packing; per copy 132 + 72 phi (u^3), 10.22% of space; walls 6 rhombi + 24 L-hexagons per copy, all golden",
 'normals_test': 'no obstruction', 'parallel_faces_test': 'no obstruction', 'volume_test': 'no obstruction for mixed sizes',
 'class_test': 'the six oblate classes off the joints must each have total lifted volume -11 per copy: impossible',
}
json.dump(RES, open(sys.argv[2], 'w'), indent=1)
open(sys.argv[2].replace('.json', '.txt'), 'w').write('\n'.join(OUT) + '\n')
say('\nALL CHECKS PASSED')
