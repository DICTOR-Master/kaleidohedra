#!/usr/bin/env python3
# A cube from ONE heptahedron type (29 Dec 2026; DICTO's question, checks with Claude (Anthropic)).
# DICTO, 29 Dec 2026: "are we building the cube in the optimal way? could there be another structure of heptahedra that does
# parallel something in the real world?!"  then  "try but only use structures where there is only one heptahedra type to build
# the cube".
# PURPOSE: list the builds of a cube whose pieces are all congruent DICTO heptahedra (#126: a tetrahedron cut at three corners
# by a third, one corner O kept), say for each whether mirror images are needed, whether the cube is filled without pits, which
# points its corners make, the symmetry groups, the crystal structure with the same points (AFLOW Part 1), and the counts; and
# prove where a candidate cannot be one type.
# Exact arithmetic only (whole numbers and fractions; lengths enter as squares). Reused from the pyramids study:
# scripts/crystal_parallels.py (its exact symmetry-group finder `analyse`, the piece in its own frame). Structure data typed
# from Mehl, Hicks, Toher, Levy, Hanson, Hart, Curtarolo, The AFLOW Library of Crystallographic Prototypes: Part 1,
# Comput. Mater. Sci. 136 (2017) S1-S828, arXiv:1607.02532.
# Run: python3 cube_one_type.py [path to crystal_parallels.py]   (about 20 seconds; no packages). Writes ../results/counts.json.
import itertools, math, sys, os, json
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
CP = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', '..', '2026-12-29-heptahedra-pyramids', 'scripts', 'crystal_parallels.py')
_src = open(CP).read()
_i = _src.index("# ================================================================== (a) MgCu2")
_j = _src.index("# ================================================================== symmetry finder")
_k = _src.index("head('controls for the symmetry finder")
exec(compile(_src[:_i] + _src[_j:_k], 'crystal_parallels.py (definitions only)', 'exec'), globals())
q3 = lambda *v: tuple(q5(x) for x in v)
F0, F1 = Fr(0), Fr(1)
T23, T13 = Fr(2, 3), Fr(1, 3)
OUT = {}

# ------------------------------------------------------------------ plain exact vectors
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def sc(k, u): return tuple(k * a for a in u)
def dt(u, v): return sum(a * b for a, b in zip(u, v))
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det(u, v, w): return dt(u, cross(v, w))
def d2(p, q): return dt(sub(p, q), sub(p, q))
def fv(*v): return tuple(Fr(x) for x in v)
def sgn(x): return (x > 0) - (x < 0)
def vol6(T): return abs(det(sub(T[1], T[0]), sub(T[2], T[0]), sub(T[3], T[0])))
PERM3 = list(itertools.permutations(range(3)))
def par(p): return 1 if p in ((0, 1, 2), (1, 2, 0), (2, 0, 1)) else -1

def ptype(O, X):
    """Congruence type of the pointed tetrahedron (O kept; X the three cut corners): (six squared edges in the smallest
    labelling, hand). hand = 0 if the pointed tetrahedron has a mirror symmetry, else +1 or -1."""
    L = []
    for p in PERM3:
        Y = [X[i] for i in p]
        L.append(((d2(O, Y[0]), d2(O, Y[1]), d2(O, Y[2]), d2(Y[1], Y[2]), d2(Y[0], Y[2]), d2(Y[0], Y[1])),
                  sgn(det(sub(Y[0], O), sub(Y[1], O), sub(Y[2], O)))))
    m = min(k for k, s in L); S = {s for k, s in L if k == m}
    return (m, 0 if len(S) == 2 else S.pop())
def pointed(T):
    """The four pointed tetrahedra of T: list of (kept corner index, type)."""
    return [(i, ptype(T[i], [T[j] for j in range(4) if j != i])) for i in range(4)]
def hepta(O, X):
    """Corners of H(T): tip, three cut corners on the long edges, six hexagon corners; and the three long-edge sites."""
    return ([O] + [add(O, sc(T23, sub(x, O))) for x in X] + [add(X[i], sc(T13, sub(X[j], X[i]))) for i in range(3) for j in range(3) if j != i],
            [add(O, sc(T13, sub(x, O))) for x in X])
def dset(P): return sorted(d2(p, q) for p, q in itertools.combinations(P, 2))
def steps(O, X): return [sc(T23, sub(x, O)) for x in X]
def gramf(a): return [[dt(a[i], a[j]) for j in range(3)] for i in range(3)]
def is_square(q):
    q = Fr(q); return q >= 0 and math.isqrt(q.numerator) ** 2 == q.numerator and math.isqrt(q.denominator) ** 2 == q.denominator
def cell_kind(a):
    G = gramf(a)
    if any(G[i][j] != 0 for i in range(3) for j in range(3) if i != j): return 'slanted'
    if G[0][0] == G[1][1] == G[2][2]: return 'cube'
    if all(is_square(G[i][i] / G[0][0]) for i in range(3)): return 'box, edges in whole-number ratio'
    return 'box, edges NOT in whole-number ratio'
def one_type_options(tets):
    """All ways to keep one corner in each tetrahedron so that all pieces are congruent. Returns list of
    (type key, mirror images needed?, per-tetrahedron list of (kept index, hand) choices)."""
    per = [pointed(T) for T in tets]
    common = set(k for i, (k, h) in per[0])
    for P in per[1:]: common &= set(k for i, (k, h) in P)
    out = []
    for key in sorted(common):
        ch = [[(i, h) for i, (k, h) in P if k == key] for P in per]
        hands = [set(h for i, h in c) for c in ch]
        free = set.intersection(*hands)
        out.append((key, len(free) == 0, ch))
    return out
def shape(T):
    """Congruence type of the tetrahedron without a kept corner (smallest pointed key over the four corners, hand)."""
    P = [t for i, t in pointed(T)]
    m = min(k for k, h in P)
    allk = []
    for i in range(4):
        O = T[i]; X = [T[j] for j in range(4) if j != i]
        for p in PERM3:
            Y = [X[q] for q in p]
            key = (d2(O, Y[0]), d2(O, Y[1]), d2(O, Y[2]), d2(Y[1], Y[2]), d2(Y[0], Y[2]), d2(Y[0], Y[1]))
            # orientation of the labelled tetrahedron (O, Y0, Y1, Y2)
            allk.append((key, sgn(det(sub(Y[0], O), sub(Y[1], O), sub(Y[2], O)))))
    mm = min(k for k, s in allk); S = {s for k, s in allk if k == mm}
    return (mm, 0 if len(S) == 2 else S.pop())
SP = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def act(R, P): return tuple(R[1][a] * P[R[0][a]] for a in range(3))
def fit_poly(xs, ys, deg=3):
    """The polynomial of degree <= deg through the first deg+1 points, if it also passes through all the others (at least
    one more); else None. Returned as text, highest power first."""
    n = deg + 1
    if len(xs) <= n: return None
    co = [Fr(0)] * n
    for i in range(n):
        term = [Fr(ys[i])]
        for j in range(n):
            if j != i:
                den = Fr(xs[i] - xs[j]); new = [Fr(0)] * (len(term) + 1)
                for k, c in enumerate(term): new[k + 1] += c / den; new[k] -= c * xs[j] / den
                term = new
        for k, c in enumerate(term): co[k] += c
    if not all(sum(c * Fr(x) ** k for k, c in enumerate(co)) == y for x, y in zip(xs, ys)): return None
    return ' + '.join(f'({c}) n^{k}' for k, c in reversed(list(enumerate(co))) if c != 0)
def sgs(r): return r['sg'] if r['sg'] != '?' else f"point group {r['pg']}, lattice {r['brav']}" + ('' if r['symmorphic'] else ', not symmorphic')

# ================================================================== 0. one type = congruent pointed tetrahedra
head('0. Lemma A (one type <=> congruent pointed tetrahedra) and the 8/9 law: controls')
half = Fr(3, 2)
O0 = fv(0, 0, 0)
T24 = [O0, fv(0, 0, half), fv(half, half, half), fv(half, -half, half)]          # cube [-3/2, 3/2]^3: centre, face centre, two ends of an edge
P24 = pointed(T24)
keys24 = [t for i, t in P24]
check('cube tetrahedron (O, F, A, B): three pointed types, kept O, kept F, kept A = mirror image of kept B',
      len({k for k, h in keys24}) == 3 and keys24[2][0] == keys24[3][0] and keys24[2][1] == -keys24[3][1] != 0 and keys24[0][1] == 0 and keys24[1][1] == 0)
H24 = [hepta(T24[i], [T24[j] for j in range(4) if j != i])[0] for i in range(4)]
check('control (different types rejected): the three heptahedra of that one tetrahedron have three different sets of corner distances',
      len({tuple(dset(h)) for h in H24}) == 3 and dset(H24[2]) == dset(H24[3]))
g = SP[17]
Tm = [act(g, p) for p in T24]
check('control (same type recovered): a moved copy has the same pointed types and corner distances',
      [t[0] for i, t in pointed(Tm)] == [t[0] for t in keys24] and dset(hepta(Tm[0], Tm[1:])[0]) == dset(H24[0]))
check('every piece is 8/9 of its tetrahedron (three corners of 1/27 each): a cube cut into tetrahedra, each cut, is never filled', 1 - 3 * Fr(1, 27) == Fr(8, 9))

# ================================================================== (a) the cube as a pair of octahedron heptahedra
head('(a) the cube = an octahedron heptahedron + its point reflection')
TO = [O0, fv(half, 0, 0), fv(0, half, 0), fv(0, 0, half)]                         # octahedron with corners at 3/2 on the axes: centre and one face
hc, hl = hepta(TO[0], TO[1:])
check('octahedron piece, corners = the frame corners HC of #126 Proposition 3 (steps a_i = unit vectors)', set(hc) == set(HC) and set(hl) == set(HL) and steps(TO[0], TO[1:]) == [fv(1, 0, 0), fv(0, 1, 0), fv(0, 0, 1)])
def vertices(planes):
    """Vertices of {x : n.x <= c for (n, c) in planes}: exact, all triples of planes."""
    V = set()
    for (n1, c1), (n2, c2), (n3, c3) in itertools.combinations(planes, 3):
        D = det(n1, n2, n3)
        if D == 0: continue
        x = tuple(det(*[tuple(c if k == i else n[k] for k in range(3)) for n, c in ((n1, c1), (n2, c2), (n3, c3))]) / D for i in range(3))
        if all(dt(n, x) <= c for n, c in planes): V.add(x)
    return V
CUBEPL = [(fv(*[(-1 if k == i else 0) for k in range(3)]), F0) for i in range(3)] + [(fv(*[(1 if k == i else 0) for k in range(3)]), F1) for i in range(3)]
lowhalf = vertices(CUBEPL + [(fv(1, 1, 1), half)]); uphalf = vertices(CUBEPL + [(fv(-1, -1, -1), -half)])
check('the piece = unit cube cut by x + y + z <= 3/2 (same 10 corners)', lowhalf == set(hc) and len(lowhalf) == 10)
check('its point reflection in (1/2,1/2,1/2) = the other half x + y + z >= 3/2: together the cube, meeting only in the hexagon',
      uphalf == {sub(fv(1, 1, 1), c) for c in hc} and lowhalf & uphalf == {c for c in hc if sum(c) == half} and len(lowhalf & uphalf) == 6)
check('control (wrong cut rejected): cut at x + y + z <= 1 the two parts are not point reflections of each other',
      vertices(CUBEPL + [(fv(-1, -1, -1), -F1)]) != {sub(fv(1, 1, 1), c) for c in vertices(CUBEPL + [(fv(1, 1, 1), F1)])})
check('the hexagon is regular (six sides of squared length 1/2, centre the cube centre) and its plane is square to the body diagonal from the tip (0,0,0) to (1,1,1)',
      sorted(d2(p, q) for p, q in itertools.combinations(sorted(lowhalf & uphalf), 2)).count(Fr(1, 2)) == 6 and all(d2(p, fv(Fr(1, 2), Fr(1, 2), Fr(1, 2))) == Fr(1, 2) for p in lowhalf & uphalf))
check('the piece has a mirror (swap of two axes): its mirror image is itself turned, so no mirror images are needed', ptype(TO[0], TO[1:])[1] == 0)
# sites and groups
SITES1 = [('site', fr3(0, 0, 0)), ('site', fr3(H2, 0, 0)), ('site', fr3(0, H2, 0)), ('site', fr3(0, 0, H2))]
G3596 = Fr(35, 96)
CENT = [('centroid of a piece', (G3596,) * 3), ('centroid of a piece', (1 - G3596,) * 3)]
rs = analyse('sites of the cut cube grid (corners and long-edge sites)', CUB, SITES1)
check('(a) sites: Pm-3m, 1 + 3 to a cube', rs['sg'] == 'Pm-3m (No. 221)' and [(o[1], o[3]) for o in rs['orbits']] == [(1, 'm-3m'), (3, '4/mmm')])
reo3 = {fr3(0, 0, 0), fr3(H2, 0, 0), fr3(0, H2, 0), fr3(0, 0, H2)}                 # AFLOW A3B_cP4_221_d_a: Re 1a, O 3d
pero = {'Ca': {fr3(0, 0, 0)}, 'Ti': {fr3(H2, H2, H2)}, 'O': {fr3(0, H2, H2), fr3(H2, 0, H2), fr3(H2, H2, 0)}}     # AFLOW AB3C_cP5_221_a_c_b
cu3au = {fr3(0, 0, 0), fr3(0, H2, H2), fr3(H2, 0, H2), fr3(H2, H2, 0)}             # AFLOW AB3_cP4_221_a_c
SH = [tuple(t) for t in itertools.product((F0, H2), repeat=3)]
def shifted(S, t): return {mod1(vadd(p, t)) for p in S}
mysites = {p for c, p in SITES1}
check('(a) sites = AFLOW alpha-ReO3 positions literally (Re 1a: tips and cut corners; O 3d: hexagon corners and long-edge sites)', mysites == reo3)
sh = (H2, H2, H2)
check('(a) sites + hexagon centres = AFLOW cubic perovskite after the shift (1/2,1/2,1/2): Ti = tips and cut corners, O = edge midpoints, Ca = hexagon centres',
      shifted({fr3(0, 0, 0)}, sh) == pero['Ti'] and shifted(mysites - {fr3(0, 0, 0)}, sh) == pero['O'] and shifted({fr3(H2, H2, H2)}, sh) == pero['Ca'])
check('(a) tips and cut corners alone = the simple cubic lattice, AFLOW alpha-Po (A_cP1_221_a)', analyse('lattice points', CUB, [('L', fr3(0, 0, 0))], show=False)['sg'] == 'Pm-3m (No. 221)')
check('control (wrong structure rejected): the sites are not the Cu3Au positions under any shift by halves', all(shifted(mysites, t) != cu3au for t in SH))
check('control (known structure recovered): the same test finds ReO3 in a shifted copy of itself', any(shifted(shifted(reo3, sh), t) == reo3 for t in SH))
rt = analyse('division 1: every cube cut across the same diagonal (#126 Corollary 2)', CUB, SITES1 + CENT)
check('(a) division 1 (same diagonal everywhere): R-3m', rt['sg'] == 'R-3m (No. 166)' and rt['order'] == 12)
def body_pieces(lo, hi):
    """Unit cubes n in [lo, hi)^3, each cut across the diagonal from its all-even corner to its all-odd corner (division 2).
    Returns list of (tip, corners, long-edge sites, centroid)."""
    out = []
    for n in itertools.product(range(lo, hi), repeat=3):
        ev = tuple(Fr(x if x % 2 == 0 else x + 1) for x in n); od = tuple(Fr(2 * x + 1) - e for x, e in zip(n, ev))
        for tip, oth in ((ev, od), (od, ev)):
            s = sub(oth, tip)
            out.append((tip, [tuple(tip[k] + s[k] * c[k] for k in range(3)) for c in HC], [tuple(tip[k] + s[k] * c[k] for k in range(3)) for c in HL],
                        tuple(tip[k] + s[k] * G3596 for k in range(3))))
    return out
def same_pieces(lo, hi, dirn=(1, 1, 1)):
    """Unit cubes n in [lo, hi)^3, each cut across the diagonal of direction dirn (division 1)."""
    out = []
    for n in itertools.product(range(lo, hi), repeat=3):
        t0 = tuple(Fr(n[k] + (0 if dirn[k] > 0 else 1)) for k in range(3))
        for tip, s in ((t0, dirn), (tuple(t0[k] + dirn[k] for k in range(3)), tuple(-x for x in dirn))):
            out.append((tip, [tuple(tip[k] + s[k] * c[k] for k in range(3)) for c in HC], [tuple(tip[k] + s[k] * c[k] for k in range(3)) for c in HL],
                        tuple(tip[k] + s[k] * G3596 for k in range(3))))
    return out
BCC2 = [q3(-1, 1, 1), q3(1, -1, 1), q3(1, 1, -1)]
def cart_to(basis, P): return tuple(rat(x) for x in coords(basis, tuple(q5(x) for x in P)))
kinds = {}
BP = body_pieces(-2, 2)
for tip, cs, ls, cen in BP:
    for j, c in enumerate(cs): kinds.setdefault(c, set()).add('tip' if j == 0 else ('cut corner' if j <= 3 else 'hexagon corner'))
    for c in ls: kinds.setdefault(c, set()).add('long-edge site')
    kinds.setdefault(cen, set()).add('centroid of a piece')
inner = {c: k for c, k in kinds.items() if max(abs(x) for x in c) <= 1}
check('(a) division 2 (diagonal from the all-even to the all-odd corner): every site has one kind only', all(len(k) == 1 for k in inner.values()))
cellset = {}
for c, k in inner.items(): cellset[mod1(cart_to(BCC2, c))] = list(k)[0]
rb = analyse('division 2: cubes cut towards the body-centred points (8 pieces round each: truncated octahedra)', BCC2, [(k, p) for p, k in cellset.items()])
check('(a) division 2: Im-3m; to a primitive cell 1 tip (m-3m), 3 cut corners, 6 hexagon corners, 6 long-edge sites, 8 pieces (site symmetry 3m)',
      rb['sg'] == 'Im-3m (No. 229)' and sorted((o[0], o[1], o[3]) for o in rb['orbits']) ==
      [('centroid of a piece', 8, '3m'), ('cut corner', 3, '4/mmm'), ('hexagon corner', 6, '-42m'), ('long-edge site', 6, '4mm'), ('tip', 1, 'm-3m')])
conv = lambda c: mod1(tuple(x / 2 for x in c))
KS = {k: {conv(c) for c, kk in inner.items() if kk == {k}} for k in ('tip', 'cut corner')}
Icen = lambda S: {mod1(vadd(p, t)) for p in S for t in (fr3(0, 0, 0), fr3(H2, H2, H2))}
check('(a) division 2: tips = AFLOW body-centred cubic W (2a); tips + cut corners = AFLOW high-pressure H3S (S 2a, H 6b)',
      KS['tip'] == Icen({fr3(0, 0, 0)}) and KS['cut corner'] == Icen({fr3(H2, 0, 0), fr3(0, H2, 0), fr3(0, 0, H2)}))
# finite cubes: symmetry of the division, counts
def pset(P): return {frozenset(p[1]) for p in P}
def sym_order(P, c0):
    S = pset(P); n = 0
    for g in SP:
        if {frozenset(add(c0, act(g, sub(x, c0))) for x in pc) for pc in S} == S: n += 1
    return n
so1 = [sym_order(same_pieces(0, n), (Fr(n, 2),) * 3) for n in range(1, 5)]
so2c = [sym_order(body_pieces(0, n), (Fr(n, 2),) * 3) for n in range(1, 5)]
so2 = [sym_order(body_pieces(-m, m), (F0,) * 3) for m in range(1, 4)]
print('      symmetry order of the cube of edge n: division 1:', so1, '; division 2 from a corner:', so2c, '; division 2, edge 2m about a body-centred point:', so2)
check('(a) cube of edge n, division 1: symmetry order 12 (the group of the one diagonal) for every n', so1 == [12] * 4)
check('(a) cube of even edge 2m about a body-centred point, division 2: all 48 symmetries of the cube', so2 == [48] * 3)
check('(a) cube of odd edge, division 2: 12', so2c[0] == 12 and so2c[2] == 12)
# counting the divisions of the cube of edge 2m (m^3 cubes to an octant, 4 diagonals each) with all 48 symmetries
DIRS = [(1, 1, 1), (1, 1, -1), (1, -1, 1), (-1, 1, 1)]
def dnorm(d): return d if d in DIRS else tuple(-x for x in d)
def count_sym_divisions(m):
    cubes = [c for c in itertools.product([Fr(2 * k + 1, 2) for k in range(-m, m)], repeat=3)]
    seen, total = set(), 1
    for c in cubes:
        if c in seen: continue
        orb = {act(g, c) for g in SP}; seen |= orb
        stab = [g for g in SP if act(g, c) == c]
        total *= sum(1 for d in DIRS if all(dnorm(act(g, d)) == d for g in stab))
    return total
GENS = [((1, 2, 0), (1, 1, 1)), ((1, 0, 2), (-1, 1, 1)), ((0, 1, 2), (1, 1, -1))]     # 3-fold turn, 4-fold turn, mirror: generate all 48
grp = {((0, 1, 2), (1, 1, 1))}
def comp(g, h): return tuple(zip(*[(h[0][g[0][a]], g[1][a] * h[1][g[0][a]]) for a in range(3)]))
grew = True
while grew:
    new = {comp(g, h) for g in GENS for h in grp} - grp; grew = bool(new); grp |= new
check('the three chosen maps generate all 48 symmetries of the cube', len(grp) == 48 and all(act(comp(g, h), (1, 2, 3)) == act(g, act(h, (1, 2, 3))) for g in GENS for h in SP))
oct8 = list(itertools.product((1, -1), repeat=3))
brute = 0
for f in itertools.product(range(4), repeat=8):
    ok = True
    for g in GENS:
        for i, o in enumerate(oct8):
            if DIRS[f[oct8.index(act(g, o))]] != dnorm(act(g, DIRS[f[i]])): ok = False; break
        if not ok: break
    brute += ok
cs = [count_sym_divisions(m) for m in range(1, 6)]
check('(a) number of fully symmetric divisions of the cube of edge 2m = 2^(m(m^2-1)/3): 1, 4, 256, 2^20, 2^40 (edge 2 also by trying all 4^8 divisions)',
      cs == [2 ** (m * (m * m - 1) // 3) for m in range(1, 6)] and brute == 1, (brute, cs[:4]))
def counts_block(P):
    return (len(P), len({c for p in P for c in p[1]}), len({c for p in P for c in p[1] + p[2]}))
A1 = [counts_block(same_pieces(0, n)) for n in range(1, 13)]
A2 = [counts_block(body_pieces(0, n)) for n in range(1, 13)]
A2c = [counts_block(body_pieces(-m, m)) for m in range(1, 7)]
ns = list(range(1, 13))
print('      division 1, edge n = 1..12: pieces', [a[0] for a in A1], '; corners', [a[1] for a in A1], '; sites', [a[2] for a in A1])
print('      division 2 from a corner, edge n = 1..12: corners', [a[1] for a in A2], '; sites', [a[2] for a in A2])
print('      division 2, edge 2m, m = 1..6: pieces', [a[0] for a in A2c], '; corners', [a[1] for a in A2c], '; sites', [a[2] for a in A2c])
check('(a) pieces 2n^3; sites (n+1)^2 (4n+1) (all corners and edge midpoints of the grid), the same for both divisions',
      all(a[0] == 2 * n ** 3 and a[2] == (n + 1) ** 2 * (4 * n + 1) for n, a in zip(ns, A1)) and [a[2] for a in A1] == [a[2] for a in A2])
check('(a) division 1: corners 4n^3 + 9n^2 + 1', all(a[1] == 4 * n ** 3 + 9 * n ** 2 + 1 for n, a in zip(ns, A1)), fit_poly(ns, [a[1] for a in A1]))
f2e = fit_poly([n for n in ns if n % 2 == 0], [a[1] for n, a in zip(ns, A2) if n % 2 == 0]); f2o = fit_poly([n for n in ns if n % 2], [a[1] for n, a in zip(ns, A2) if n % 2])
print('      division 2 corners: even n fit', f2e, '; odd n fit', f2o)
check('(a) division 2: corners follow one cubic for even n and one for odd n (n = 1..12); the cube of edge 2m about a body-centred point is the even case',
      f2e is not None and f2o is not None and [a[1] for a in A2c] == [a[1] for n, a in zip(ns, A2) if n % 2 == 0], (f2e, f2o))
check('(a) growth by layers: the cube of edge 2m - 2 lies inside the cube of edge 2m with the same pieces; the layer adds 16(3m^2 - 3m + 1) pieces',
      all(pset(body_pieces(-(m - 1), m - 1)) < pset(body_pieces(-m, m)) and len(body_pieces(-m, m)) - len(body_pieces(-(m - 1), m - 1)) == 16 * (3 * m * m - 3 * m + 1) for m in range(1, 5)))
OUT['a_division1'] = dict(pieces=[a[0] for a in A1], corners=[a[1] for a in A1], sites=[a[2] for a in A1])
OUT['a_division2_from_corner'] = dict(corners=[a[1] for a in A2])
OUT['a_division2_edge_2m'] = dict(pieces=[a[0] for a in A2c], corners=[a[1] for a in A2c], sites=[a[2] for a in A2c])
OUT['a_symmetric_divisions_edge_2m'] = cs

# ================================================================== (b) the cube cut into tetrahedra with corners at its corners
head('(b) every cut of the cube into tetrahedra with corners at the cube corners')
V8 = [fv(*v) for v in itertools.product((0, 1), repeat=3)]
TET = [c for c in itertools.combinations(range(8), 4) if vol6([V8[i] for i in c]) != 0]
def axes_of(A, B):
    ax = []
    for T in (A, B):
        for i, j, k in itertools.combinations(range(4), 3): ax.append(cross(sub(T[j], T[i]), sub(T[k], T[i])))
    for i, j in itertools.combinations(range(4), 2):
        for k, l in itertools.combinations(range(4), 2):
            c = cross(sub(A[j], A[i]), sub(B[l], B[k]))
            if c != (0, 0, 0): ax.append(c)
    return ax
def disjoint(A, B):
    """Interiors of two tetrahedra disjoint: a separating plane exists among face planes and edge-edge planes (exact)."""
    for n in axes_of(A, B):
        pa = [dt(n, p) for p in A]; pb = [dt(n, p) for p in B]
        if max(pa) <= min(pb) or max(pb) <= min(pa): return True
    return False
TV = [[V8[i] for i in c] for c in TET]
NT = len(TET)
comp_ok = [[i != j and disjoint(TV[i], TV[j]) for j in range(NT)] for i in range(NT)]
VOL = [vol6(t) for t in TV]
found = []
def grow(cur, start, vol):
    if vol == 6: found.append(tuple(cur)); return
    for i in range(start, NT):
        if vol + VOL[i] <= 6 and all(comp_ok[i][j] for j in cur):
            cur.append(i); grow(cur, i + 1, vol + VOL[i]); cur.pop()
grow([], 0, 0)
def vmap(g, i):
    p = V8[i]; q = act(g, tuple(2 * x - 1 for x in p)); return V8.index(tuple((x + 1) / 2 for x in q))
def canon(D): return min(tuple(sorted(tuple(sorted(vmap(g, i) for i in TET[t])) for t in D)) for g in SP)
classes = {}
for D in found: classes.setdefault(canon(D), []).append(D)
def face_to_face(D):
    cnt = {}
    for t in D:
        for f in itertools.combinations(TET[t], 3): cnt[f] = cnt.get(f, 0) + 1
    return all(c == 2 or (c == 1 and any(len({V8[i][k] for i in f}) == 1 for k in range(3))) for f, c in cnt.items())
tri = [D for D in found if face_to_face(D)]
check('58 tetrahedra with corners at cube corners; 182 cuts of the cube into them, in 10 classes under the 48 symmetries',
      NT == 58 and len(found) == 182 and len(classes) == 10, (NT, len(found), len(classes)))
check('control (known count recovered): the cuts that meet face to face are the 74 triangulations of the cube, in 6 classes',
      len(tri) == 74 and len({canon(D) for D in tri}) == 6, (len(tri), len({canon(D) for D in tri})))
check('control (overlap rejected): two tetrahedra sharing an inner point are not called disjoint; two halves of a cut are',
      not disjoint(TV[0], TV[0]) and disjoint([V8[0], V8[1], V8[2], V8[4]], [V8[7], V8[6], V8[5], V8[3]]))
SHN = {}
def shname(s):
    key = tuple(sorted(s[0]))
    nm = {(2,) * 6: 'regular', (1, 1, 1, 2, 2, 2): 'corner (three right angles)', (1, 1, 1, 2, 2, 3): 'path (Kuhn; Hill)', (1, 1, 2, 2, 2, 3): 'slanted'}.get(tuple(int(x) for x in key), str(key))
    return nm + {0: '', 1: ' L', -1: ' R'}[s[1]]
B_rows = []
for cn, Ds in sorted(classes.items(), key=lambda kv: (len(kv[0]), kv[0])):
    D = Ds[0]; tets = [TV[t] for t in D]
    shp = sorted(shname(shape(T)) for T in tets)
    opts = one_type_options(tets)
    row = dict(n=len(D), members=len(Ds), face_to_face=face_to_face(D), shapes={s: shp.count(s) for s in sorted(set(shp))},
               one_type=[dict(kept=[int(x) for x in k], mirror_needed=mn, cell=cell_kind(steps(tets[0][ch[0][0][0]], [tets[0][j] for j in range(4) if j != ch[0][0][0]])),
                              hands=sorted(str(sorted(set(h for i, h in c))) for c in ch)) for k, mn, ch in opts])
    B_rows.append(row)
    print(f'  class of {len(Ds):2d} cuts, {len(D)} tetrahedra, {"face to face" if row["face_to_face"] else "NOT face to face"}: {row["shapes"]}; one type possible: {"NO" if not opts else "yes"}')
    for o in row['one_type']: print(f'        kept-corner type {o["kept"]}: mirror images needed: {o["mirror_needed"]}; pair cell: {o["cell"]}; hands available per tetrahedron: {sorted(set(o["hands"]))}')
onet = [r for r in B_rows if r['one_type']]
check('(b) 5 tetrahedra (1 regular + 4 corner): two shapes of different volume (2 : 1), so never one type', B_rows[0]['n'] == 5 and not B_rows[0]['one_type'] and B_rows[0]['members'] == 2)
onet.sort(key=lambda r: r['members'])
check('(b) of the nine classes with 6 tetrahedra exactly TWO have all six congruent, both of path tetrahedra: 3 left + 3 right round a body diagonal (4 cuts, face to face: Freudenthal 1942, Kuhn 1960), and 2 + 4 (12 cuts, not face to face)',
      len(onet) == 2 and onet[0]['members'] == 4 and onet[0]['face_to_face'] and onet[0]['shapes'] == {'path (Kuhn; Hill) L': 3, 'path (Kuhn; Hill) R': 3}
      and onet[1]['members'] == 12 and not onet[1]['face_to_face'] and sorted(onet[1]['shapes'].values()) == [2, 4])
check('(b) no cut of the cube into tetrahedra with corners at its corners has six path tetrahedra of one hand: every one-type choice needs mirror images; two choices each (kept end of the path, kept middle); no pair cell is a box',
      all(len(r['one_type']) == 2 and all(o['mirror_needed'] and o['cell'] == 'slanted' for o in r['one_type']) for r in onet)
      and not any(set(r['shapes']) <= {'path (Kuhn; Hill) L'} or set(r['shapes']) <= {'path (Kuhn; Hill) R'} for r in B_rows))
OUT['cube_corner_cuts'] = B_rows
KUHN = [[fv(0, 0, 0)] + [fv(*[sum(1 for q in p[:k + 1] if q == a) for a in range(3)]) for k in range(3)] for p in PERM3]
check('the six path tetrahedra 0, e_p1, e_p1 + e_p2, (1,1,1) are that class; left or right = the sign of the permutation; turning a path end for end is a rotation',
      canon(tuple(TET.index(tuple(sorted(V8.index(v) for v in T))) for T in KUHN)) in classes and len(classes[canon(tuple(TET.index(tuple(sorted(V8.index(v) for v in T))) for T in KUHN))]) == 4
      and all(shape(T)[1] == par(p) * shape(KUHN[0])[1] for T, p in zip(KUHN, PERM3)) and ptype(KUHN[0][0], KUHN[0][1:]) == ptype(KUHN[0][3], KUHN[0][2::-1]))
c5 = [V8[0], V8[1], V8[2], V8[4]]
k5, k0 = ptype(c5[0], c5[1:]), ptype(TO[0], TO[1:])
check('(b) the corner tetrahedron kept at the cube corner is the octahedron piece (same shape, scale 2/3); the regular one gives the regular piece of #126 Theorem 1',
      tuple(x * Fr(9, 4) for x in k5[0]) == k0[0] and k5[1] == 0 and cell_kind(steps(c5[0], c5[1:])) == 'cube')

# ================================================================== (c), (d): cuts with extra points; the candidates as pair cells
head('(c), (d) and the 48: cuts through the centre; every one-type choice of kept corners; the pair cell and its lattice tiling')
CV = [fv(*v) for v in itertools.product((half, -half), repeat=3)]
FACES = []
for ax in range(3):
    for s in (1, -1):
        f = [v for v in CV if v[ax] == s * half]
        cyc = [f[0]] + [q for q in f[1:] if d2(q, f[0]) == 9][:1]
        cyc.append([q for q in f if q not in cyc and d2(q, cyc[1]) == 9][0]); cyc.append([q for q in f if q not in cyc][0])
        FACES.append((tuple(s * half if k == ax else F0 for k in range(3)), cyc))
def cut12(bits):
    out = []
    for (Fc, c), b in zip(FACES, bits):
        out += [[O0, c[0], c[1], c[2]], [O0, c[0], c[2], c[3]]] if b == 0 else [[O0, c[1], c[2], c[3]], [O0, c[1], c[3], c[0]]]
    return out
CUT24 = [[O0, Fc, c[i], c[(i + 1) % 4]] for Fc, c in FACES for i in range(4)]
mid = lambda p, q: sc(H2, add(p, q))
CUT48 = [[O0, Fc, mid(c[i], c[(i + 1) % 4]), e] for Fc, c in FACES for i in range(4) for e in (c[i], c[(i + 1) % 4])]
def stab_order(tets):
    S = {frozenset(T) for T in tets}
    return sum(1 for g in SP if {frozenset(act(g, p) for p in T) for T in S} == S)
c12 = {}
for bits in itertools.product((0, 1), repeat=6):
    S = frozenset(frozenset(T) for T in cut12(bits))
    key = min(tuple(sorted(tuple(sorted(act(g, p) for p in T)) for T in S)) for g in SP)
    c12.setdefault(key, []).append(bits)
ord12 = sorted((stab_order(cut12(v[0])), len(v)) for v in c12.values())
print('      12 cones: the 64 choices of face diagonals fall into', len(c12), 'classes; (symmetry order, choices):', ord12)
best12 = max(c12.values(), key=lambda v: stab_order(cut12(v[0])))[0]
CUT12 = cut12(best12)
check('(c) 12 cones: the 64 choices of diagonals; the most symmetric has order 24 (the six diagonals are the edges of an inscribed regular tetrahedron); none keeps all 48',
      sum(n for o, n in ord12) == 64 and ord12[-1] == (24, 2) and all(o * n == 48 for o, n in ord12)
      and all(len({p for T in CUT12 for p in T[1:] if sum(1 for U in CUT12 if p in U[1:]) == k}) == 4 for k in (3, 6)), ord12)
check('(d) 24 cones and the 48: the cut keeps all 48 symmetries; volumes add up to the cube (27) for the 12, the 24 and the 48',
      stab_order(CUT24) == 48 and stab_order(CUT48) == 48 and all(sum(vol6(T) for T in C) == 6 * 27 for C in (CUT12, CUT24, CUT48)))
CAND = [('cube corners only: 6 path tetrahedra (Kuhn)', [[sc(3, sub(p, fv(H2, H2, H2))) for p in T] for T in KUHN]),
        ('(c) 12 cones (centre + half a face)', CUT12), ('(d) 24 cones (centre, face centre, edge)', CUT24),
        ('48 path tetrahedra (centre, face centre, edge midpoint, corner)', CUT48)]
TYPE_ROWS = []
PREP = {}
for nm, tets in CAND:
    print(f'\n {nm}: {len(tets)} tetrahedra, shapes {sorted(set(shname(shape(T)) if all(x.denominator == 1 for x in shape(T)[0]) else str(shape(T)) for T in tets))[:4]}')
    for key, mn, ch in one_type_options(tets):
        i0 = ch[0][0][0]; T = tets[0]; O = T[i0]; X = [T[j] for j in range(4) if j != i0]
        a = steps(O, X); ck = cell_kind(a)
        ds = sorted(d2(O, x) for x in X)
        if nm.startswith('cube corners') or nm.startswith('48'):
            lab = 'an end of the path' if ds[2] == 3 * ds[0] else 'a middle point of the path'
        elif nm.startswith('(c)'):
            lab = 'the centre' if O == O0 else ('the right-angled corner of the face triangle' if ds[1:] == [9, 9] else 'an acute corner of the face triangle')
        else:
            lab = 'the centre' if O == O0 else ('the face centre' if sum(1 for x in O if x == 0) == 2 else 'a cube corner')
        qa = [q3(*v) for v in a]
        r1 = analyse('lattice of tips and cut corners', qa, [('L', fr3(0, 0, 0))], show=False)
        r2 = analyse('sites', qa, SITES1, show=False)
        r3 = analyse('tiling', qa, SITES1 + CENT, show=False)
        pits = {}
        for T2, c in zip(tets, ch):
            hsel = [x for x in c if x[1] == ch[0][0][1]] or c
            for j in range(4):
                if j != hsel[0][0]: pits[T2[j]] = pits.get(T2[j], 0) + 1
        pv = sorted(set(pits.values()))
        row = dict(cut=nm, kept=lab, mirror_needed=mn, hands=sorted(set(h for c in ch for i, h in c)), gram=[[str(x) for x in r] for r in gramf(a)], cell=ck,
                   lattice=sgs(r1), sites=sgs(r2), tiling=sgs(r3), pit_corner_counts=pv, largest_pit_in_pieces=str(Fr(max(pv), 24)))
        TYPE_ROWS.append(row); PREP[(nm, lab)] = (tets, ch, a)
        print(f'   kept = {lab}: mirror images needed: {mn}; steps a = {[tuple(str(x) for x in v) for v in a]}; pair cell: {ck};')
        print(f'        lattice {sgs(r1)}; sites {sgs(r2)}; lattice tiling {sgs(r3)}; pits in one cube hold {pv} cut corners (a piece = 24): largest pit = {Fr(max(pv), 24)} piece')
OUT['types'] = TYPE_ROWS
allcells = [r['cell'] for r in TYPE_ROWS]
check('Theorem C on the candidates: no pair cell of the cuts through the centre or of the Kuhn cut is a cube; only the corner tetrahedron kept at its right-angled corner gives one',
      'cube' not in allcells and cell_kind(steps(c5[0], c5[1:])) == 'cube', sorted(set(allcells)))
rowF = [r for r in TYPE_ROWS if r['cut'].startswith('(d)') and r['kept'] == 'the face centre'][0]
check('(d) kept face centre: the pair cell is a box 1 x sqrt2 x sqrt2 (edges not in whole-number ratio); sites P4/mmm', rowF['cell'] == 'box, edges NOT in whole-number ratio' and rowF['sites'] == 'P4/mmm (No. 123)', rowF['gram'])
a24F = PREP[('(d) 24 cones (centre, face centre, edge)', 'the face centre')][2]
tb = [q3(*a24F[1]), q3(*a24F[2]), q3(*a24F[0])]
sF = {mod1(cart_to(tb, tuple(sum(s[i] * a24F[i][k] for i in range(3)) for k in range(3)))) for s in S0}
check('(d) kept face centre: sites = the ReO3 positions (lattice points + the three edge midpoints) in a box pressed to c/a = 1/sqrt2: not cubic', sF == reo3 and gramf(a24F)[0][0] * 2 == gramf(a24F)[1][1] == gramf(a24F)[2][2])
rows12 = [r for r in TYPE_ROWS if r['cut'].startswith('(c)')]
check('(c), (d) kept centre: one type without mirror images; the 48: one type, 24 left + 24 right',
      [r['mirror_needed'] for r in TYPE_ROWS if r['kept'] == 'the centre'] == [False, False] and [r['mirror_needed'] for r in TYPE_ROWS if r['cut'].startswith('48')] == [True, True]
      and sorted(shape(T)[1] for T in CUT48) == [-1] * 24 + [1] * 24)
check('pits: a piece has the volume of 24 cut corners; the largest pits are the centre pits: 24 corners (24 cones kept at face centres or cube corners) and 48 (the 48 kept at a middle point)',
      Fr(8, 9) / Fr(1, 27) == 24 and sorted(max(r['pit_corner_counts']) for r in TYPE_ROWS)[-3:] == [24, 24, 48], [(r['cut'][:12], r['kept'], r['pit_corner_counts']) for r in TYPE_ROWS])
# the site set of the path pieces (Kuhn cut and the 48): P4_2/mmc, positions 2a + 2c
aK = PREP[('cube corners only: 6 path tetrahedra (Kuhn)', 'an end of the path')][2]
rK = analyse('sites of the path piece (kept end)', [q3(*v) for v in aK], SITES1)
G131 = [lambda p: (-p[1], p[0], p[2] + H2), lambda p: (-p[0], p[1], -p[2]), lambda p: (-p[0], -p[1], -p[2])]      # P4_2/mmc: 4_2 along c, 2-fold along b, inversion
W131 = {'2a': {fr3(0, 0, 0), fr3(0, 0, H2)}, '2c': {fr3(0, H2, 0), fr3(H2, 0, H2)}, '2e': {fr3(0, 0, Fr(1, 4)), fr3(0, 0, Fr(3, 4))}}
def cartK(s): return tuple(sum(s[i] * aK[i][k] for i in range(3)) for k in range(3))
SK = {mod1(tuple(x / 2 for x in cartK(s))) for s in S0}                      # in the cube of edge 2 (the lattice of the a_i)
found131 = [(pm, t) for pm in PERM3 for t in SH if {mod1(vadd(tuple(p[pm[k]] for k in range(3)), t)) for p in SK} == W131['2a'] | W131['2c']]
check('path piece (Kuhn cut, the 48): the lattice is the simple cubic one, but the sites have only tetragonal symmetry: 16 maps to a cell, two orbits of 2 with site symmetry mmm',
      rK['order'] == 16 and rK['ntrans'] == 1 and sorted((o[1], o[3]) for o in rK['orbits']) == [(2, 'mmm'), (2, 'mmm')])
check('... they are the positions 2a + 2c of P4_2/mmc (No. 131) with c = a: the set is kept by the generators of that group (4_2 screw, 2-fold, inversion), which give 16 maps to a cell',
      len(found131) > 0 and all({mod1(g(p)) for p in W131['2a'] | W131['2c']} == W131['2a'] | W131['2c'] for g in G131), found131[:1])
check('control (wrong structure rejected): not the AFLOW PtS positions 2c + 2e of the same group (the only Part 1 entry of No. 131), under any axis order and shift by quarters',
      not any({mod1(vadd(tuple(p[pm[k]] for k in range(3)), t)) for p in SK} == W131['2c'] | W131['2e'] for pm in PERM3 for t in itertools.product([Fr(k, 4) for k in range(4)], repeat=3))
      and all({mod1(g(p)) for p in W131['2c'] | W131['2e']} == W131['2c'] | W131['2e'] for g in G131))
# P4/mmm candidates against the AFLOW Part 1 entries of No. 123 with four positions
cuti3 = {fr3(0, 0, 0), fr3(H2, H2, 0), fr3(0, H2, H2), fr3(H2, 0, H2)}; cacuo2 = {fr3(0, 0, 0), fr3(H2, H2, H2), fr3(0, H2, 0), fr3(H2, 0, 0)}
def tet_sites(a, order):
    tb = [q3(*a[i]) for i in order]
    return {mod1(cart_to(tb, tuple(sum(s[i] * a[i][k] for i in range(3)) for k in range(3)))) for s in S0}
def same_tet(A, B): return any({mod1(vadd(((p[1], p[0], p[2]) if sw else p), t)) for p in A} == B for sw in (0, 1) for t in SH)
a24O = PREP[('(d) 24 cones (centre, face centre, edge)', 'the centre')][2]
tO = [sub(a24O[1], a24O[0]), sub(a24O[2], a24O[0]), a24O[0]]
sO = {mod1(cart_to([q3(*v) for v in tO], tuple(sum(s[i] * a24O[i][k] for i in range(3)) for k in range(3)))) for s in S0}
sFt = tet_sites(a24F, (1, 2, 0))
check('(d) kept centre: sites 1a, 1b, 2e of P4/mmm; kept face centre: 1a, 1b, 2f; neither is the CuTi3 or the CaCuO2 positions (AFLOW Part 1, No. 123)',
      sO == {fr3(0, 0, 0), fr3(0, 0, H2), fr3(0, H2, H2), fr3(H2, 0, H2)} and sFt == {fr3(0, 0, 0), fr3(0, 0, H2), fr3(H2, 0, 0), fr3(0, H2, 0)}
      and not any(same_tet(A, B) for A in (sO, sFt) for B in (cuti3, cacuo2)), (sorted(tuple(str(x) for x in p) for p in sO), sorted(tuple(str(x) for x in p) for p in sFt)))
check('control (known structure recovered): the same test finds CaCuO2 in a shifted copy of itself', same_tet({mod1(vadd(p, fr3(H2, H2, 0))) for p in cacuo2}, cacuo2))
P1_166 = ['A_hR1_166_a', 'A_hR105_166_bc9h4i', 'A_hR12_166_2h', 'A7B6_hR13_166_ah_3c', 'AB_hR2_166_a_b', 'A_hR2_166_c', 'A_hR3_166_ac', 'ABC2_hR4_166_a_b_c', 'A2B3_hR5_166_c_ac', 'A5B2_hR7_166_a2c_c', 'A6B_hR7_166_g_a']
r12 = analyse('(c) 12-cone piece, sites', [q3(*v) for v in PREP[('(c) 12 cones (centre + half a face)', 'the centre')][2]], SITES1)
check('(c) sites of the 12-cone piece: R-3m, 1 point of site symmetry -3m and 3 of 2/m (letters d or e); none of the 11 AFLOW Part 1 labels of No. 166 has a position d or e',
      r12['sg'] == 'R-3m (No. 166)' and sorted((o[1], o[3]) for o in r12['orbits']) == [(1, '-3m'), (3, '2/m')]
      and not any(ch in 'de' for L in P1_166 for ch in ''.join(c for c in L.split('_166_')[1] if c.isalpha())))
# the box family: three right angles at the kept corner, legs in whole-number ratio
def tri(p, q, r): return [O0, fv(Fr(3, 2) * p, 0, 0), fv(0, Fr(3, 2) * q, 0), fv(0, 0, Fr(3, 2) * r)]
check('box family: legs 1:1:2 give a box 1 x 1 x 2 and a piece with a mirror; legs 1:2:3 a box 1 x 2 x 3 and a piece without mirror (its point reflection is its mirror image)',
      cell_kind(steps(O0, tri(1, 1, 2)[1:])) == 'box, edges in whole-number ratio' and ptype(O0, tri(1, 1, 2)[1:])[1] == 0
      and cell_kind(steps(O0, tri(1, 2, 3)[1:])) == 'box, edges in whole-number ratio' and ptype(O0, tri(1, 2, 3)[1:])[1] != 0 and cell_kind(steps(O0, tri(1, 1, 1)[1:])) == 'cube')
rbx = analyse('box family, legs 1:1:2, sites', [q3(*v) for v in steps(O0, tri(1, 1, 2)[1:])], SITES1, show=False)
check('box family: only legs 1:1:1 give sites of cubic symmetry (1:1:2: P4/mmm; 1:2:3: Pmmm)', rbx['sg'] == 'P4/mmm (No. 123)'
      and analyse('1:2:3', [q3(*v) for v in steps(O0, tri(1, 2, 3)[1:])], SITES1, show=False)['sg'] == 'Pmmm (No. 47)')

# ---- the builds from the centre (#126 Theorem 7): lattices across the walls, site sets, symmetry, counts
head('(c), (d), 48: builds from the centre (#126 Theorem 7): one lattice or several, counts')
def cones_of(tets): return [steps(T[0], T[1:]) for T in tets]
def in_lat(b, v):
    s = coords([q3(*x) for x in b], q3(*v)); return all(x.b == 0 and x.a.denominator == 1 for x in s)
def lat_eq(b1, b2): return all(in_lat(b1, v) for v in b2) and all(in_lat(b2, v) for v in b1)
def site_in(b, P):
    s = coords([q3(*x) for x in b], q3(*P)); return all(x.b == 0 for x in s) and in_S(tuple(x.a for x in s))
def sites_eq(b1, b2):
    sub1 = lambda p, q: all(site_in(q, sc(H2, v)) for v in p) and all(in_lat(q, v) for v in p)
    return sub1(b1, b2) and sub1(b2, b1)
def classes_of(items, eq):
    cl = []
    for k, it in enumerate(items):
        for c in cl:
            if eq(items[c[0]], it): c.append(k); break
        else: cl.append([k])
    return cl
def build_counts(cones, dmax):
    rows = []
    for d in range(dmax + 1):
        cor_u, cor_f, sit_f = set(), set(), set(); nu = nf = 0
        for b in cones:
            for kind, n in filled_build(d):
                cs, ls, tip = piece(kind, n)
                cc = [tuple(sum(s[i] * b[i][j] for i in range(3)) for j in range(3)) for s in cs]
                ll = [tuple(sum(s[i] * b[i][j] for i in range(3)) for j in range(3)) for s in ls]
                nf += 1; cor_f.update(cc); sit_f.update(cc); sit_f.update(ll)
                if kind == 'H': nu += 1; cor_u.update(cc)
        rows.append((nu, len(cor_u), nf, len(cor_f), len(sit_f)))
    return rows
BUILD = {}
for nm, tets in CAND[1:]:
    cones = cones_of(tets)
    lc = classes_of(cones, lat_eq); sc_ = classes_of(cones, sites_eq)
    walls = [(i, j) for i in range(len(tets)) for j in range(i + 1, len(tets)) if len(set(tets[i][1:]) & set(tets[j][1:])) == 2]
    seams = sum(1 for i, j in walls if not lat_eq(cones[i], cones[j]))
    lat = analyse('lattice', [q3(*v) for v in cones[0]], [('L', fr3(0, 0, 0))], show=False)['sg']
    bc = build_counts(cones, 5)
    BUILD[nm] = dict(cones=len(cones), lattices=len(lc), lattice=lat, site_sets=sorted(len(c) for c in sc_), walls=len(walls), seams=seams, counts=bc)
    print(f'  {nm}: {len(cones)} cones; walls {len(walls)}, seams {seams}; different lattices {len(lc)} ({lat}); different site sets {len(sc_)} (cones in each: {sorted(len(c) for c in sc_)})')
    print(f'      depth 0..5: pieces (open build) {[r[0] for r in bc]}; corners (open) {[r[1] for r in bc]}; pieces (windows filled) {[r[2] for r in bc]}; corners (filled) {[r[3] for r in bc]}; sites (filled) {[r[4] for r in bc]}')
    OUT['build ' + nm] = dict(pieces_open=[r[0] for r in bc], corners_open=[r[1] for r in bc], pieces_filled=[r[2] for r in bc], corners_filled=[r[3] for r in bc], sites_filled=[r[4] for r in bc],
                              fits=dict(corners_open=fit_poly(list(range(6)), [r[1] for r in bc]), corners_filled=fit_poly(list(range(6)), [r[3] for r in bc]), sites_filled=fit_poly(list(range(6)), [r[4] for r in bc])))
    print('      fits:', OUT['build ' + nm]['fits'])
b12, b24, b48 = [BUILD[nm] for nm, t in CAND[1:]]
check('(c) 12 cones: ONE lattice across all 18 walls, body-centred cubic (no seams); but 4 different site sets, 3 cones each',
      b12['lattices'] == 1 and b12['seams'] == 0 and b12['walls'] == 18 and b12['lattice'] == 'Im-3m (No. 229)' and b12['site_sets'] == [3, 3, 3, 3], b12)
check('(d) 24 cones (#126 build): 3 lattices, seams on the 12 cube edges, 3 site sets of 8 cones (as found in the pyramids study)',
      b24['lattices'] == 3 and b24['seams'] == 12 and b24['walls'] == 36 and b24['site_sets'] == [8, 8, 8], b24)
check('48 cones: ONE lattice across all 72 walls, simple cubic (no seams); 6 different site sets, 8 cones each',
      b48['lattices'] == 1 and b48['seams'] == 0 and b48['walls'] == 72 and b48['lattice'] == 'Pm-3m (No. 221)' and b48['site_sets'] == [8] * 6, b48)
for nm, N in zip([c[0] for c in CAND[1:]], (12, 24, 48)):
    bc = BUILD[nm]['counts']
    check(f'{N} cones: pieces {N} x tetrahedral numbers (open), {N} x square pyramidal numbers (filled)',
          all(r[0] == N * (d + 1) * (d + 2) * (d + 3) // 6 and r[2] == N * Ppyr(d + 1) for d, r in enumerate(bc)))
alt = cut12(sorted(c12.values(), key=lambda v: stab_order(cut12(v[0])))[0][0])
check('12 cones: the counts do not depend on the choice of face diagonals (least symmetric choice compared, depth 0..3)', build_counts(cones_of(alt), 3) == b12['counts'][:4])
def all_sites(cones, d):
    S = set()
    for b in cones:
        for kind, n in filled_build(d):
            cs, ls, tip = piece(kind, n)
            S.update(tuple(sum(s[i] * b[i][j] for i in range(3)) for j in range(3)) for s in cs + ls)
    return S
S12 = all_sites(cones_of(CUT12), 3)
isb = lambda p: all(x.denominator == 1 for x in p) and len({x % 2 for x in p}) == 1
ish = lambda p: all(x.denominator == 2 for x in p)
P1_229 = ['A4B3_cI14_229_c_b', 'AB4C3_cI16_229_a_c_b', 'A_cI2_229_a', 'AB12C3_cI32_229_a_h_b', 'A2B7_cI54_229_e_afh', 'A3B_cI8_229_b_a']
check('(c) 12-cone build: every site is a point of the body-centred cubic lattice (cell edge 2) or a quarter point (odd/2, odd/2, odd/2): positions 2a + 8c of Im-3m; all the quarter points occur, each cone has three of their four kinds; no AFLOW Part 1 label of No. 229 is a + c alone',
      all(isb(p) or ish(p) for p in S12) and len({tuple((x - H2) % 2 for x in p) for p in S12 if ish(p)}) == 8
      and not any(sorted(L.split('_229_')[1].split('_')) == ['a', 'c'] for L in P1_229))
S48 = all_sites(cones_of(CUT48), 3)
check('48-cone build: every site is a point of the simple cubic lattice of half the edge, and all 8 kinds occur; each cone has 4 of the 8',
      all(all((2 * x).denominator == 1 for x in p) for p in S48) and len({tuple((2 * x) % 2 for x in p) for p in S48}) == 8)
# the 12-cone pair cell and the #126 tetrahedron piece
a12 = cones_of(CUT12)[0]; G12 = gramf(a12)
aT = steps(O0, [fv(3, 3, 3), fv(3, -3, -3), fv(-3, 3, -3)]); GT = gramf(aT)
flips = [[[G12[i][j] * s[i] * s[j] for j in range(3)] for i in range(3)] for s in itertools.product((1, -1), repeat=3)]
dg = lambda a: dt(add(add(a[0], a[1]), a[2]), add(add(a[0], a[1]), a[2]))
check('(c) the pair cell of the 12-cone piece is the cell of the tetrahedron piece of #126 (the primitive cell of the body-centred cubic lattice, scale 1/2), cut across another diagonal: squared diagonal 11 against 3 for edges of squared length 3',
      any([[x * 4 for x in r] for r in Fm] in [[[GT[p[i]][p[j]] for j in range(3)] for i in range(3)] for p in PERM3] for Fm in flips)
      and dg(a12) == 11 and dg(aT) == 12 and G12[0][0] == 3 and GT[0][0] == 12, (G12, GT))
# the frame lemma: no scaled parent is a union of whole pieces
def cut_by(c):
    for n in comps_le(8):
        s = sum(n)
        if s < c < s + half or s + half < c < s + 3: return True
    return False
check('frame lemma: every plane parallel to the parent face (sum of frame coordinates = c, c = 1/4 ... 6 in quarters) passes through the inside of a piece; so no scaled copy of the cube about the centre is a union of whole pieces, at any depth',
      all(cut_by(Fr(k, 4)) for k in range(1, 25)))
check('control (a plane that cuts no piece is recognised): the planes s1 = whole number pass through no piece (every piece has s1 between n1 and n1 + 1)',
      all(min(c[0] for c in piece(k, n)[0]) >= n[0] and max(c[0] for c in piece(k, n)[0]) <= n[0] + 1 for k in 'HW' for n in comps_le(4)))

# ================================================================== (e) heptahedra on the outside; tie 1
head('(e) pits and heptahedra on the outside (tie 1: studies/2026-12-10-platonic-flat-outside)')
t24, ch24, a24 = PREP[('(d) 24 cones (centre, face centre, edge)', 'the centre')]
pits = {}
for T in t24:
    for x in T[1:]: pits[x] = pits.get(x, 0) + 1
check('#126 cube build: 6 face pits of 4 cut corners and 8 corner pits of 6: 1/6 and 1/4 of a piece (as in the 10 Dec study), so no piece of the same size fits in a pit',
      sorted(pits.values()) == [4] * 6 + [6] * 8 and Fr(4, 24) == Fr(1, 6) and Fr(6, 24) == Fr(1, 4))
tF, chF, aF = PREP[('(d) 24 cones (centre, face centre, edge)', 'the face centre')]
small = [[add(O0, sc(T13, sub(p, O0))) for p in T] for T in tF]
check('(d) kept face centre: the 24 corners cut at the centre make exactly the cube of edge 1 (a third), volume 1 = one piece, but a cube is not a heptahedron',
      all(max(abs(x) for x in p) <= H2 for T in small for p in T) and sum(vol6(T) for T in small) == 6 and sum(vol6(T) for T in tF) * Fr(8, 9) / 24 == 6)

json.dump(OUT, open(os.path.join(HERE, '..', 'results', 'counts.json'), 'w'), indent=1)
print('\n' + ('FINAL ok' if all(RES) else 'FINAL FAIL') + f': {sum(RES)} of {len(RES)} checks')
