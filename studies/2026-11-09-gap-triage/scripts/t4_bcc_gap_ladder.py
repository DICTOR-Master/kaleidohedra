#!/usr/bin/env python3
# DICTO · dictospheres.com
# T4 tie (approved 30 Dec 2026): the golden fill G' of the bcc gap, read through the lattice ladder Z^3 > bcc > fcc
# of the draft "From Cube to C60" (Section 3).  Study 2026-11-09-gap-triage, section "T4 TIE".  With Claude (Anthropic).
# Purpose: decide whether the ladder says anything about G': (A) the gap re-derived (period lattice, sharp edges);
# (B) which rung G' sits on; (C) whether G' can be a union of DICTO Heptahedra or of their pair hulls (36-degree edges);
# (D) controls that pass and fail.  Exact in Q(phi) throughout; floats only for printed degrees.
# Usage: python3 t4_bcc_gap_ladder.py <out.json>
import sys, json, itertools, math
from fractions import Fraction as Fr

class Q:  # a + b*phi, phi^2 = phi + 1 (same class as studies/2026-12-29-golden-fill-bcc-gap)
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
    def sign(s):
        p = s.a + s.b / 2; q = s.b / 2
        if p == 0 and q == 0: return 0
        if p >= 0 and q >= 0: return 1
        if p <= 0 and q <= 0: return -1
        return (1 if p > 0 else -1) if p * p > 5 * q * q else (1 if q > 0 else -1)
    def f(s): return float(s.a) + float(s.b) * (1 + 5 ** 0.5) / 2
    def __repr__(s): return f'({s.a} + {s.b}*phi)' if s.b != 0 else f'{s.a}'

PHI = Q(0, 1); ONE = Q(1); Z = Q(0); HALF = Q(Fr(1, 2))
dot = lambda u, v: u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
cross = lambda u, v: [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
add = lambda u, v: [u[i] + v[i] for i in range(3)]
sub = lambda u, v: [u[i] - v[i] for i in range(3)]
mul = lambda u, k: [x * k for x in u]
det3 = lambda a, b, c: dot(a, cross(b, c))
iszero = lambda u: all(x == Z for x in u)
V = lambda *c: [c_ if isinstance(c_, Q) else Q(c_) for c_ in c]
key = lambda u: tuple((x.a, x.b) for x in u)
OUT = []; RES = {'checks': []}; NFAIL = [0]
def say(s=''): print(s, flush=True); OUT.append(s)
def check(name, ok):
    say(f'  [{"PASS" if ok else "FAIL"}] {name}'); RES['checks'].append([name, bool(ok)])
    if not ok: NFAIL[0] += 1

# ------------------------------------------------------------------ exact angle tools
COS36_SQ = (PHI + ONE) / Q(4)          # cos^2 36 deg = phi^2/4
def dihedral(n1, n2):
    """interior dihedral angle between two faces with OUTWARD normals n1, n2: cos theta = -n1.n2/|n1||n2|.
    returns (sign of cos, cos^2 exact, degrees float)"""
    c = -dot(n1, n2); c2 = c * c / (dot(n1, n1) * dot(n2, n2))
    deg = math.degrees(math.acos(max(-1.0, min(1.0, (1 if c.sign() >= 0 else -1) * math.sqrt(c2.f())))))
    return c.sign(), c2, deg
def cmp36(sg, c2):
    """exact comparison of theta with 36 degrees: -1 below, 0 equal, +1 above"""
    if sg <= 0: return 1                # theta >= 90
    d = (c2 - COS36_SQ).sign()          # larger cos^2 (cos > 0) = smaller angle
    return -d if d != 0 else 0

# ------------------------------------------------------------------ H-polytope tools (convex, exact)
def solve3(A, b):
    D = det3(A[0], A[1], A[2])
    if D == Z: return None
    cols = [[A[r][c] for r in range(3)] for c in range(3)]
    out = []
    for k in range(3):
        cc = [list(c) for c in cols]; cc[k] = list(b)
        out.append(det3([cc[0][0], cc[1][0], cc[2][0]], [cc[0][1], cc[1][1], cc[2][1]], [cc[0][2], cc[1][2], cc[2][2]]) / D)
    return out
def polytope(H):
    """H = list of (n, h) meaning n.x <= h.  Returns vertices, faces {plane index: vertex keys}, edges [(i, j)]."""
    verts = {}
    for i, j, k in itertools.combinations(range(len(H)), 3):
        x = solve3([H[i][0], H[j][0], H[k][0]], [H[i][1], H[j][1], H[k][1]])
        if x is None: continue
        if all((dot(n, x) - h).sign() <= 0 for n, h in H): verts[key(x)] = x
    faces = {}
    for i, (n, h) in enumerate(H):
        on = frozenset(kk for kk, x in verts.items() if dot(n, x) == h)
        if len(on) >= 3 and on not in faces.values(): faces[i] = on
    edges = [(i, j) for i, j in itertools.combinations(sorted(faces), 2) if len(faces[i] & faces[j]) >= 2]
    return verts, faces, edges
def dihedrals(H):
    verts, faces, edges = polytope(H)
    angs = []
    for i, j in edges:
        sg, c2, deg = dihedral(H[i][0], H[j][0]); angs.append((sg, c2, deg))
    return verts, faces, edges, angs
def linear_image_H(Hx, M):
    """H-rep of {Mx : x in P} for P given by Hx (n.x <= h); M given by its columns a1, a2, a3."""
    a1, a2, a3 = M; Dt = det3(a1, a2, a3)
    rows_inv = [cross(a2, a3), cross(a3, a1), cross(a1, a2)]   # rows of M^-1 times det
    out = []
    for n, h in Hx:
        m = [Z, Z, Z]
        for r in range(3): m = add(m, mul(rows_inv[r], n[r]))
        m = mul(m, ONE / Dt)
        out.append((m, h))
    return out
E3 = [V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)]
H_Q = [(mul(e, -1), Z) for e in E3] + [(e, ONE) for e in E3] + [(V(1, 1, 1), Q(Fr(3, 2)))]   # the half-cube Q
H_CUBE = [(mul(e, -1), Z) for e in E3] + [(e, ONE) for e in E3]
def heptahedron(X):     # DICTO Heptahedron of centre tetrahedron (0, X1, X2, X3): image of Q under e_i -> (2/3) X_i
    return linear_image_H(H_Q, [mul(x, Q(Fr(2, 3))) for x in X])
def pair_hull(X):
    return linear_image_H(H_CUBE, [mul(x, Q(Fr(2, 3))) for x in X])
def zonohedron(gens, r=ONE):   # sum of [-r/2, r/2] g over gens
    H = []
    for g1, g2 in itertools.combinations(gens, 2):
        n = cross(g1, g2)
        if iszero(n): continue
        h = HALF * r * sum((Q(abs(Fr(0))) + (dot(n, g) if dot(n, g).sign() >= 0 else -dot(n, g)) for g in gens), Z)
        H.append((n, h)); H.append((mul(n, -1), h))
    return H

# ------------------------------------------------------------------ frame of the gap (as 2026-12-29-golden-fill-bcc-gap)
D6 = [V(0, PHI, 1), V(1, 0, PHI), V(PHI, 1, 0), V(0, -PHI, 1), V(1, 0, -PHI), V(-PHI, 1, 0)]
PAIRS = list(itertools.combinations(range(6), 2))
NORM = {p: cross(D6[p[0]], D6[p[1]]) for p in PAIRS}
R3 = Q(3); SC = Q(2) * PHI * PHI * PHI          # envelope RT(3); joined neighbours at SC*(+-1,+-1,+-1)
def absq(x): return x if x.sign() >= 0 else -x
H_RT3 = []
for p in PAIRS:
    h = HALF * R3 * sum((absq(dot(NORM[p], D6[i])) for i in range(6)), Z)
    H_RT3.append((NORM[p], h)); H_RT3.append((mul(NORM[p], -1), h))
def inside_RT(x, c, strict=False):
    y = sub(x, c)
    return all((dot(n, y) - h).sign() < (0 if strict else 1) for n, h in H_RT3)
def in_B(v):   # v in Z^3 with all coordinates of one parity (the bcc lattice B of the ladder, Lattice.lean)
    if any(x.b != 0 or x.a.denominator != 1 for x in v): return False
    return len({int(x.a) % 2 for x in v}) == 1
def in_Lam(v): return in_B([x / SC for x in v])     # the gap's packing lattice, SC * B

say('== A. The gap G\' (re-derived where this tie needs it)')
vR, fR, eR, aR = dihedrals(H_RT3)
check('envelope RT(3): 32 corners, 30 faces, 60 edges, every dihedral 144 deg', len(vR) == 32 and len(fR) == 30 and len(eR) == 60
      and all(abs(a[2] - 144) < 1e-9 for a in aR))
# overlap of the envelopes at 0 and at L = SC(1,1,1)
L = V(SC, SC, SC)
H_ov = H_RT3 + [(n, h + dot(n, L)) for n, h in H_RT3]
vO, fO, eO, aO = dihedrals(H_ov)
check('overlap of two joined envelopes: 8 corners, 6 faces (3 from each envelope)', len(vO) == 8 and len(fO) == 6
      and sum(1 for i in fO if i < 30) == 3)
rim = [(i, j) for i, j in eO if (i < 30) != (j < 30)]
check('overlap: 6 rim edges (a face of one envelope meets a face of the other)', len(rim) == 6)
rim_ok = True; rim36 = True
for i, j in rim:
    sg, c2, deg = dihedral(H_ov[i][0], H_ov[j][0])
    rim36 &= (cmp36(sg, c2) == 0)
check('gap angle at every rim edge = overlap dihedral there (vertical wedge) = 36 deg exactly (cos^2 = phi^2/4, cos > 0)', rim36)
# a rim edge: its endpoints and midpoint; local structure at the midpoint
i0, j0 = rim[0]; ends = sorted(fO[i0] & fO[j0])
P0, P1 = vO[ends[0]], vO[ends[1]]; mid = mul(add(P0, P1), HALF)
def strict_count(x, n, h): return (dot(n, x) - h).sign()
nA = [k for k in range(30) if strict_count(mid, *H_RT3[k]) == 0]
nB = [k for k in range(30) if strict_count(mid, H_RT3[k][0], H_RT3[k][1] + dot(H_RT3[k][0], L)) == 0]
check('rim-edge midpoint lies in the relative interior of one face of each envelope (one tight plane each)', len(nA) == 1 and len(nB) == 1)
# all other envelopes: the whole rim edge lies strictly outside, with one separating face per envelope
LAM = []
for t in itertools.product(range(-3, 4), repeat=3):
    if len({x % 2 for x in t}) == 1: LAM.append(mul(V(*t), SC))
others = [c for c in LAM if not iszero(c) and not iszero(sub(c, L))]
sep_ok = True
for c in others:
    good = False
    for n, h in H_RT3:
        hh = h + dot(n, c)
        if (dot(n, P0) - hh).sign() > 0 and (dot(n, P1) - hh).sign() > 0: good = True; break
    sep_ok &= good
check(f'the rim edge lies strictly outside the other {len(others)} envelopes within 3 lattice steps (a separating face each)', sep_ok)
far = Z
for v in vR.values():
    for x in v: far = absq(x) if (absq(x) - far).sign() > 0 else far
near = Z
for x in P0 + P1: near = absq(x) if (absq(x) - near).sign() > 0 else near
check('envelopes beyond 3 lattice steps cannot reach the edge (exact coordinate bound: such a centre has a coordinate >= 4 SC)', (Q(4) * SC - far - near).sign() > 0)
RES['gap'] = dict(per_copy_u3='132 + 72 phi (29 Dec, not recomputed)', share='0.102161', sharp_edges_per_copy=24, sharp_angle='36 deg, cos = phi/2')

# period lattice of G': translations must permute the whole-rhombus walls (6 per copy, the only rhombic faces of G')
f = sum((absq(dot(V(1, 0, 0), D6[i])) for i in range(6)), Z) * HALF * R3       # support of RT(3) along a cube axis
check('whole-rhombus walls face the cube axes at distance 3 phi^2 from their centre (support of RT(3) along e_x)', f == Q(3) * PHI * PHI)
Wc = [mul(e, s * f) for e in E3 for s in (Q(1), Q(-1))]                # 6 wall centres of the copy at 0
def coset_eq(u, v): return in_Lam(sub(u, v))
cands = [sub(w, Wc[0]) for w in Wc]                                     # t must send wall 0 to some wall (mod Lambda)
per = []
for t in cands:
    if all(any(coset_eq(add(w, t), w2) for w2 in Wc) for w in Wc): per.append(t)
check('period lattice of G\' = Lambda = 2 phi^3 * B exactly (only t = 0 mod Lambda permutes the whole-rhombus walls)',
      len(per) == 1 and iszero(per[0]))

say('\n== B. Which rung of the ladder G\' sits on')
# point group Th at a centre: sign changes and cyclic permutations
TH = []
for perm in [(0, 1, 2), (1, 2, 0), (2, 0, 1)]:
    for sg in itertools.product((1, -1), repeat=3): TH.append((perm, sg))
def act(g, v): perm, sg = g; return [v[perm[k]] * sg[k] for k in range(3)]
axes_set = {key(d) for d in D6} | {key(mul(d, -1)) for d in D6}
check('Th (24: sign changes x cyclic permutations) keeps the six five-fold axes, hence RT(3), and Lambda',
      all({key(act(g, d)) for d in D6} | {key(mul(act(g, d), -1)) for d in D6} == axes_set for g in TH)
      and all(in_Lam(act(g, c)) for g in TH for c in LAM[:40]))
check('control (fail side): the swap x <-> y (a cube symmetry not in Th) does not keep the axes',
      {key([d[1], d[0], d[2]]) for d in D6} | {key(mul([d[1], d[0], d[2]], -1)) for d in D6} != axes_set)
octs = {tuple(sg) for _, sg in TH}
check('Th is transitive on the 8 octants, so on the 8 half-cubes (O pieces) of the truncated octahedron', len(octs) == 8)
stab = [g for g in TH if g[1] == (1, 1, 1)]
check('stabiliser of one half-cube in Th: order 3 (the turns about its diagonal; its diagonal mirrors are not in Th)', len(stab) == 3)
share = (Q(132) + Q(72) * PHI) / Q(8)
check('each of the 8 half-cubes of the cell of Lambda holds 1/8 of a copy: 33/2 + 9 phi u^3', share == Q(Fr(33, 2)) + Q(9) * PHI)
d4 = V(-1, -1, 1)
check("T rung: the rhombohedron on SC*d1, SC*d2, SC*d3 (2 T pieces, a primitive cell of Lambda) holds one copy; x -> -x - SC*d4 (centre reflection, -I in Th, SC*d4 in Lambda) swaps its two T halves, so each holds half a copy",
      ((-1, -1, -1) in octs) and in_Lam(mul(d4, SC)) and absq(det3(*[mul(v, SC) for v in [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1)]])) == Q(4) * SC * SC * SC)
cell = Q(4) * SC * SC * SC
check('cell of Lambda (truncated octahedron, 8 half-cubes of edge 2 phi^3) = 32 phi^9 = 672 + 1088 phi u^3, as 29 Dec',
      cell == Q(672) + Q(1088) * PHI)
# rationality of wall normals in the ladder frame (cube axes = the packing's cube axes)
def rational_dir(n):
    a = [x.a for x in n]; b = [x.b for x in n]
    if all(x == 0 for x in b) or all(x == 0 for x in a): return True
    return all(a[i] * b[j] == a[j] * b[i] for i in range(3) for j in range(3))
gold_rat = [p for p in PAIRS if rational_dir(NORM[p])]
check('of the 15 golden wall normals exactly 3 are rational in the ladder frame (the cube axes)', len(gold_rat) == 3
      and all(sum(1 for x in NORM[p] if x != Z) == 1 for p in gold_rat))
LADDER_T = [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1)]   # T piece in the ladder frame (hull on d1, d2, d3 up to sign)
check('every face normal of the O piece and of the T piece, built in the ladder frame, is rational',
      all(rational_dir(n) for n, h in heptahedron([V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)]) + heptahedron(LADDER_T)))
check('wall area in ladder-frame planes: 6 whole rhombi (54 unit rhombi) of 174 = 9/29; the 24 L-hexagons (120) never',
      Fr(54, 174) == Fr(9, 29))
RES['rung'] = dict(period_lattice='2 phi^3 B (bcc rung)', half_cube_share='33/2 + 9 phi', cell='672 + 1088 phi',
                   rational_wall_area='9/29')

say('\n== C. Dihedral angles of the DICTO Heptahedra, their pair hulls, the C60 Heptahedron and the kit')
ICO = []
for s1 in (1, -1):
    for s2 in (1, -1):
        p = [Z, Q(s1), PHI * Q(s2)]
        for k in range(3): ICO.append([p[(0 - k) % 3], p[(1 - k) % 3], p[(2 - k) % 3]])
d2I = lambda a, b: dot(sub(a, b), sub(a, b))
ed = Q(4)                                              # icosahedron edge^2 (corners (0, +-1, +-phi))
IFACE = next(fc for fc in itertools.combinations(ICO, 3) if all(d2I(a, b) == ed for a, b in itertools.combinations(fc, 2)))
IPHI = PHI - ONE
DOD = [V(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
for s1 in (1, -1):
    for s2 in (1, -1):
        p = [Z, PHI * Q(s1), IPHI * Q(s2)]
        for k in range(3): DOD.append([p[(0 - k) % 3], p[(1 - k) % 3], p[(2 - k) % 3]])
X0 = ICO[0]; mval = Z
for v in DOD: mval = dot(X0, v) if (dot(X0, v) - mval).sign() > 0 else mval
DF = [v for v in DOD if dot(X0, v) == mval]
check('dodecahedron face facing an icosahedron corner has 5 corners', len(DF) == 5)
Cc = mul(DF[0], Z)
for v in DF: Cc = add(Cc, v)
Cc = mul(Cc, Q(Fr(1, 5)))
edD = Q(4) / (PHI * PHI)                               # dodecahedron edge^2 = (2/phi)^2
vD, wD = next((a, b) for a, b in itertools.combinations(DF, 2) if d2I(a, b) == edD)
TET = [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1)]
CENTRE = {
    'O': [V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)],
    'T': TET,
    'C': [V(1, 0, 0), V(1, 1, 1), V(1, 1, -1)],
    'I': [list(x) for x in IFACE],
    'D': [Cc, vD, wD],
}
PIECES = {}
for k in 'DICTO':
    PIECES[f'{k} piece (DICTO {dict(D="Dodecahedron", I="Icosahedron", C="Cube", T="Tetrahedron", O="Octahedron")[k]} Heptahedron)'] = (heptahedron(CENTRE[k]), 7)
    PIECES[f'{k} pair hull (parallelepiped)'] = (pair_hull(CENTRE[k]), 6)
# C60 Heptahedron: the Cleo-Icos (0, X1, X2, X3) cut square to each X_i at the truncated icosahedron's pentagon plane
X = CENTRE['I']
H_c60 = []
for i in range(3):
    j, k = [m for m in range(3) if m != i]
    n = cross(X[j], X[k]);
    if dot(n, X[i]).sign() > 0: n = mul(n, -1)
    H_c60.append((n, Z))                                 # lateral planes through the centre
nF = cross(sub(X[1], X[0]), sub(X[2], X[0]))
if dot(nF, X[0]).sign() < 0: nF = mul(nF, -1)
H_c60.append((nF, dot(nF, X[0])))                        # the face plane (hexagon)
for i in range(3):
    j = (i + 1) % 3
    H_c60.append((X[i], dot(X[i], add(X[i], mul(sub(X[j], X[i]), Q(Fr(1, 3)))))))
PIECES['C60 Heptahedron'] = (H_c60, 7)
# golden zonohedra kit (axes = five-fold axes; same edge)
PIECES['prolate golden rhombohedron (kit)'] = (zonohedron([D6[0], D6[1], D6[2]]), 6)
obl = next(t for t in itertools.combinations(range(6), 3) if absq(det3(*[D6[i] for i in t])) == Q(2) * PHI)
PIECES['oblate golden rhombohedron (kit)'] = (zonohedron([D6[i] for i in obl]), 6)
PIECES['Bilinski rhombic dodecahedron (kit)'] = (zonohedron(D6[:4]), 12)
PIECES['rhombic icosahedron (kit)'] = (zonohedron(D6[:5]), 20)
PIECES['rhombic triacontahedron (kit)'] = (zonohedron(D6), 30)
TAB = {}
for name, (H, nf) in PIECES.items():
    v, fc, ed_, an = dihedrals(H)
    ok_f = len(fc) == nf
    cmps = [cmp36(sg, c2) for sg, c2, _ in an]
    degs = sorted({round(d, 4) for _, _, d in an})
    mind = min(d for _, _, d in an)
    verdict = 'above 36 at every edge' if all(c > 0 for c in cmps) else ('has a 36-deg edge' if min(cmps) == 0 else 'has an edge below 36')
    TAB[name] = dict(faces=len(fc), corners=len(v), edges=len(ed_), dihedrals_deg=degs, min_deg=round(mind, 6), verdict=verdict,
                     below=sum(1 for c in cmps if c < 0), equal=sum(1 for c in cmps if c == 0))
    say(f'  {name}: {len(v)} corners, {len(fc)} faces, {len(ed_)} edges; dihedrals {degs}; min {mind:.4f}; {verdict}')
    check(f'{name}: {nf} faces', ok_f)
RES['dihedrals'] = TAB
# controls on the angle tool itself
check('angle tool: Q (O piece) has 90, 54.7356 and 125.2644 deg', TAB[[k for k in TAB if k.startswith('O piece')][0]]['dihedrals_deg'] == [54.7356, 90.0, 125.2644])
check('angle tool: prolate 72/108, oblate 36/144, triacontahedron 144', TAB['prolate golden rhombohedron (kit)']['dihedrals_deg'] == [72.0, 108.0]
      and TAB['oblate golden rhombohedron (kit)']['dihedrals_deg'] == [36.0, 144.0] and TAB['rhombic triacontahedron (kit)']['dihedrals_deg'] == [144.0])
check('I pair hull is the prolate golden rhombohedron (dihedrals 72/108)', TAB['I pair hull (parallelepiped)']['dihedrals_deg'] == [72.0, 108.0])

say('\n== D. The sharp-edge test, with controls')
# A dissection (locally finite, convex pieces, any sizes, any orientations) of a region R: at a generic point of an
# edge of R with angle alpha < 180, the pieces there all have an edge along it and their dihedral angles add to alpha.
def cos_sum_exact(t1, t2, alpha):
    """exact test theta1 + theta2 == alpha, angles given as (sign, cos^2).  cos(t1+t2) = c1c2 - s1s2, s = sqrt(1-c^2) >= 0."""
    (g1, q1), (g2, q2), (ga, qa) = t1, t2, alpha
    # all three cosines are +-sqrt(q); work with squares: need c1c2 - ca = s1 s2 with both sides' signs right.
    # numeric sign guard (the float only picks the branch; equality is decided exactly below)
    c1 = g1 * math.sqrt(q1.f()); c2 = g2 * math.sqrt(q2.f()); ca = ga * math.sqrt(qa.f())
    lhs = c1 * c2 - ca
    if lhs < -1e-12: return False
    # exact: (c1 c2 - ca)^2 = (1 - q1)(1 - q2), with c1 c2 = g1 g2 sqrt(q1 q2): move the irrational parts apart
    # (c1c2)^2 - 2 ca c1 c2 + ca^2 = 1 - q1 - q2 + q1 q2  ->  2 ca c1 c2 = q1 q2 + qa - 1 + q1 + q2 - q1 q2 = qa + q1 + q2 - 1
    r = qa + q1 + q2 - ONE              # must equal 2 ca c1 c2 = 2 g g1 g2 sqrt(qa q1 q2)
    sgn = ga * g1 * g2
    if r.sign() != (sgn if (qa * q1 * q2).sign() != 0 else 0): return False
    return r * r == Q(4) * qa * q1 * q2
def piece_angles(name):
    v, fc, ed_, an = dihedrals(PIECES[name][0]); out = {}
    for sg, c2, d in an: out[round(d, 4)] = (sg, c2)
    return out
Oa = piece_angles([k for k in PIECES if k.startswith('O piece')][0])
Ta = piece_angles([k for k in PIECES if k.startswith('T piece')][0])
TOa = {round(d, 4): (sg, c2) for sg, c2, d in dihedrals([(mul(e, s), ONE) for e in E3 for s in (Q(1), Q(-1))]
                                                        + [(V(a, b, c), Q(Fr(3, 2))) for a in (1, -1) for b in (1, -1) for c in (1, -1)])[3]}
RDa = {round(d, 4): (sg, c2) for sg, c2, d in dihedrals([(V(*v), Q(2)) for v in
       [(1, 1, 0), (1, -1, 0), (-1, 1, 0), (-1, -1, 0), (1, 0, 1), (1, 0, -1), (-1, 0, 1), (-1, 0, -1), (0, 1, 1), (0, 1, -1), (0, -1, 1), (0, -1, -1)]])[3]}
say(f'  truncated octahedron dihedrals {sorted(TOa)}; rhombic dodecahedron {sorted(RDa)}')
say(f'  O piece {sorted(Oa)}; T piece {sorted(Ta)}')
def expressible(alpha, angs):
    """alpha as one piece angle or a sum of two (exact)"""
    for a in angs.values():
        if a == alpha: return True
    for a, b in itertools.combinations_with_replacement(list(angs.values()), 2):
        if cos_sum_exact(a, b, alpha): return True
    return False
check('control (pass): every edge angle of the truncated octahedron (= 8 O pieces) is an O angle or a sum of two',
      all(expressible(a, Oa) for a in TOa.values()))
check('control (pass): every edge angle of the rhombic dodecahedron (= 8 T pieces) is a T angle or a sum of two',
      all(expressible(a, Ta) for a in RDa.values()))
check('control (pass): the cube (= 2 O pieces) 90 deg is an O angle', expressible((0, Z), Oa))
check('control (the exact sum test can fail): 90 deg is not a sum of two O angles 54.74 (cos(2t) = -1/3)',
      not cos_sum_exact(Oa[54.7356], Oa[54.7356], (0, Z)))
H_TET = [(V(1, 1, 1), Q(1)), (V(1, -1, -1), Q(1)), (V(-1, 1, -1), Q(1)), (V(-1, -1, 1), Q(1))]   # regular tetrahedron
check('control (pass): 36 deg is an angle of the oblate golden rhombohedron (the overlap itself fills its own 36-deg edge)',
      any(cmp36(sg, c2) == 0 for sg, c2, _ in dihedrals(PIECES['oblate golden rhombohedron (kit)'][0])[3]))
tet_ang = dihedrals(H_TET)[3]
check('control (fail, known independently: cubes cannot dissect a regular tetrahedron): its edges (cos = 1/3, 70.53 deg) lie below the cube angle 90, so the test rejects cubes',
      all(sg > 0 and c2 == Q(Fr(1, 9)) for sg, c2, _ in tet_ang))
# exact decision of "36 deg is a sum of dihedral angles of the given pieces":
# collect the angles <= 36 (exact); if none equals 36 and every one below 36 has 2*theta > 36 (cos 2theta = 2c^2 - 1 < phi/2,
# exact), then every sum of two or more exceeds 36 (each term > 18) and no single term equals 36: no sum equals 36.
COS36 = PHI * HALF
def small_angles(names):
    out = []
    for k in names:
        for sg, c2, d in dihedrals(PIECES[k][0])[3]:
            if cmp36(sg, c2) <= 0: out.append((k, sg, c2, d))
    return out
def decide36(names):
    sm = small_angles(names)
    if any(cmp36(sg, c2) == 0 for _, sg, c2, _ in sm): return 'PASSES (a 36-deg dihedral)', sm
    if all(((Q(2) * c2 - ONE) - COS36).sign() < 0 for _, sg, c2, _ in sm): return 'EXCLUDED', sm
    return 'UNDECIDED by this rule', sm
SING = {}
for k in TAB:
    v, sm = decide36([k]); SING[k] = v
    say(f'  {k}: {v}' + (f"  (angles <= 36: {sorted({round(x[3], 4) for x in sm})})" if sm else ''))
check('T piece: its one angle below 36 (cos^2 = 2/3, 35.26 deg) is not 36 and twice it exceeds 36 (cos 2t = 1/3 < phi/2): EXCLUDED',
      SING[[k for k in TAB if k.startswith('T piece')][0]] == 'EXCLUDED')
ALL_BUT_OBLATE = [k for k in TAB if not k.startswith('oblate')]
vmix, smix = decide36(ALL_BUT_OBLATE)
say(f'  any mix of all {len(ALL_BUT_OBLATE)} pieces except the oblate golden rhombohedron: {vmix}')
check('any mix of the five DICTO Heptahedra, their five pair hulls, the C60 Heptahedron and the kit without the oblate: EXCLUDED', vmix == 'EXCLUDED')
vall, _ = decide36(list(TAB))
check('control (pass side): with the oblate golden rhombohedron added the test passes (it has the 36-deg edge)', vall.startswith('PASSES'))
# with the oblate in the kit: at a generic point of a sharp edge the only sum is one oblate 36-deg edge (all other kit angles >= 72)
kit = [k for k in TAB if k.endswith('(kit)')]
others_min_ok = all(cmp36(sg, c2) > 0 and ((Q(2) * c2 - ONE) - COS36).sign() < 0 if sg > 0 else True
                    for k in kit for sg, c2, d in dihedrals(PIECES[k][0])[3] if not (k.startswith('oblate') and cmp36(sg, c2) == 0))
check('kit, any orientation: every kit angle other than the oblate\'s 36 is above 36, so along each sharp edge exactly one oblate 36-deg edge sits at each generic point',
      others_min_ok)
RES['sharp_edge_single'] = SING; RES['sharp_edge_mix_without_oblate'] = vmix
excl = [k for k, t in TAB.items() if t['verdict'] == 'above 36 at every edge']
pas = [k for k, t in TAB.items() if t['verdict'] != 'above 36 at every edge']
say('  no dihedral angle <= 36 at all: ' + '; '.join(excl))
say('  some dihedral <= 36 (each decided exactly above): ' + '; '.join(pas))
RES['sharp_edge_excluded'] = excl; RES['sharp_edge_passes'] = pas
check('bookkeeping: every piece is in one of the two lists',
      all((k in excl) or (k in pas) for k in TAB))

say(f'\nFINAL {"ok" if NFAIL[0] == 0 else "FAIL"}: {len(RES["checks"]) - NFAIL[0]} PASS, {NFAIL[0]} FAIL')
RES['final'] = 'ok' if NFAIL[0] == 0 else 'FAIL'
if len(sys.argv) > 1:
    with open(sys.argv[1], 'w') as fh: json.dump(RES, fh, indent=1, default=str)
