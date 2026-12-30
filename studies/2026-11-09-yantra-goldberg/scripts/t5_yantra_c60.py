# T5 tie (30 Dec 2026, DICTO "yes to all ties"): the 20-yantra layout (Cleo sphere) against the C60 Heptahedron.
# With Claude (Anthropic). Question: do the yantra's regions read off the 20 C60 Heptahedra (outer faces or cut lines on the
# sphere), and do diamond yantras (two Cleo-Icos sharing a face) match pairs of C60 Heptahedra across a hexagon-hexagon edge?
# Part A: exact in Q(sqrt5) (q5.py of studies/2026-12-30-dodeca-icosa-heptahedra), no floating point in any decision.
# Part B: the DICTO Yantra GF1 (degree 160, #103 Theorem 9) from its stored 40-digit values; every exclusion below is a
#         separation far above 1e-30, every coincidence below 1e-35; conditions re-checked on the stored data first.
# Controls: pass (bottom point = hex-hex edge midpoint; t3 legs of a diamond coincide; I piece draws the same lines);
#           fail (scale 0.98: contacts and t3 coincidences break).
# Run from this scripts/ folder: python t5_yantra_c60.py (needs mpmath; uses q5.py, model.py and golden_family.json of the studies named in the code, or copies alongside)
import itertools, json, sys, time
from fractions import Fraction as Fr
import mpmath as mp, os
for p in ("../../2026-12-30-dodeca-icosa-heptahedra/scripts", "../../2026-11-09-golayantra/scripts"): sys.path.insert(0, p)
from q5 import Q5, PHI
from model import all_conditions, order_ok
mp.mp.dps = 60
T0 = time.time()
FAILS = []
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)

# ---------------- Part A: exact geometry ----------------
def add(p, q): return tuple(a + b for a, b in zip(p, q))
def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def mul(k, p): return tuple(k * a for a in p)
def dot(p, q): return sum((a * b for a, b in zip(p, q)), Q5(0))
def cross(p, q): return (p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0])
def det(p, q, r): return dot(p, cross(q, r))
def iszero(p): return all(a == 0 for a in p)
Z = Q5(0); O = (Z, Z, Z)
ICO = []
for s1 in (1, -1):
    for s2 in (1, -1):
        base = (Q5(0), Q5(s1), s2 * PHI)
        for k in range(3): ICO.append(tuple(base[(i - k) % 3] for i in range(3)))
ICO = list(dict.fromkeys(ICO))
d2 = lambda p, q: dot(sub(p, q), sub(p, q))
EDGES = [(i, j) for i, j in itertools.combinations(range(12), 2) if d2(ICO[i], ICO[j]) == 4]
FACES = [t for t in itertools.combinations(range(12), 3) if all(d2(ICO[a], ICO[b]) == 4 for a, b in itertools.combinations(t, 2))]
chk("icosahedron: 12 vertices, 30 edges, 20 faces", (len(ICO), len(EDGES), len(FACES)) == (12, 30, 20))
third = Fr(1, 3)
def h(i, j): return add(mul(Q5(Fr(2, 3)), ICO[i]), mul(Q5(third), ICO[j]))          # TI vertex on edge ij, 1/3 from i
NB = {i: [j for j in range(12) if (min(i, j), max(i, j)) in EDGES] for i in range(12)}
def pc(i):                                                                              # pentagon centre on O X_i
    s = O
    for j in NB[i]: s = add(s, h(i, j))
    return mul(Q5(Fr(1, 5)), s)
TIV = {h(i, j) for i in range(12) for j in NB[i]}
chk("60 TI vertices (edges cut at 1/3), all at one distance from the centre", len(TIV) == 60 and len({dot(v, v) for v in TIV}) == 1)
chk("pentagon centres lie on the rays O X_i (exact cross product zero)", all(iszero(cross(pc(i), ICO[i])) for i in range(12)))

def piece(F):   # C60 Heptahedron over face F: vertex set (10)
    a, b, c = F
    return {O, pc(a), pc(b), pc(c), h(a, b), h(b, a), h(b, c), h(c, b), h(a, c), h(c, a)}

# A1: the incircle of the face triangle is the incircle of the piece's hexagon; contact points
r2_ok = True; top_ok = True; foot_ok = True; tanr = set()
for F in FACES:
    X = [ICO[k] for k in F]
    g = mul(Q5(third), add(add(X[0], X[1]), X[2]))
    r2 = Q5(Fr(1, 3))                                  # inradius^2 of the side-2 triangle
    lines = []                                          # (point, direction, foot)
    for i in range(3):
        j, k = (i + 1) % 3, (i + 2) % 3
        lines.append((X[j], sub(X[k], X[j]), mul(Q5(Fr(1, 2)), add(X[j], X[k]))))                      # edge (hex-hex side)
        lines.append((h(F[i], F[j]), sub(h(F[i], F[k]), h(F[i], F[j])), add(mul(Q5(Fr(2, 3)), X[i]), mul(Q5(Fr(1, 6)), add(X[j], X[k])))))  # cut (hex-pent side)
    for p, dvec, foot in lines:
        on = iszero(cross(sub(foot, p), dvec))           # foot on the line
        perp = dot(sub(foot, g), dvec) == 0
        foot_ok &= on and perp
        r2_ok &= d2(foot, g) == r2
    for i in range(3):                                   # top point (toward corner i) = midpoint of the cut side near X_i
        m = add(mul(Q5(Fr(2, 3)), X[i]), mul(Q5(Fr(1, 6)), add(X[(i + 1) % 3], X[(i + 2) % 3])))
        top_ok &= sub(m, g) == mul(Q5(Fr(1, 2)), sub(X[i], g)) and m == mul(Q5(Fr(1, 2)), add(h(F[i], F[(i + 1) % 3]), h(F[i], F[(i + 2) % 3])))
    tanr.add(r2 / dot(g, g))
chk("A1 all six sides of every piece's hexagon (3 hex-hex = middle thirds of the icosahedron edges, 3 hex-pent = cut sides) touch the face incircle (distance^2 = 1/3 exactly, feet on the sides)", r2_ok and foot_ok)
chk("A1 the top point of a corner-oriented yantra (circle point toward X_i) = midpoint of the hex-pent side near X_i; the bottom point = midpoint of the hex-hex side opposite", top_ok)
chk("A2 seen from the centre the circle has tan^2 rho = 1/phi^4 exactly, the Cleo-sphere cap (tan rho = 1/phi^2)", tanr == {1 / PHI ** 4}, tanr)

# A3: the piece's lines on the sphere. Faces of the piece through O: planes (O, X_i, X_j). Outer edges: TI edges.
def plane_key(n):   # projective normal, exact normalisation
    for a in n:
        if a != 0: return tuple(x / a for x in n)
def ti_edges():
    E = []
    for i, j in EDGES:
        E.append((h(i, j), h(j, i), 'hh'))
    for i in range(12):
        nb = NB[i]
        for j, k in itertools.combinations(nb, 2):
            if (min(j, k), max(j, k)) in EDGES: E.append((h(i, j), h(i, k), 'hp'))
    return E
TIE = ti_edges()
chk("90 TI edges: 30 hexagon-hexagon, 60 hexagon-pentagon", len(TIE) == 90 and sum(e[2] == 'hh' for e in TIE) == 30)
PLANES = {}
for p, q, kind in TIE: PLANES.setdefault(plane_key(cross(p, q)), set()).add(kind)
MIRRORS = {plane_key(cross(ICO[i], ICO[j])) for i, j in EDGES}
chk("great circles of the TI edges: 15 carry hex-hex edges (= the 15 mirror planes, also the pieces' lateral planes), 60 hex-pent edges lie on 30 more",
    len(PLANES) == 45 and {k for k, v in PLANES.items() if 'hh' in v} == MIRRORS and all(v == {'hh'} or v == {'hp'} for v in PLANES.values()))
# triangle-pentagon edges of a piece (pentagon centre to TI vertex) lie on the lateral (mirror) planes
tp_ok = all(plane_key(cross(pc(i), h(i, j))) in MIRRORS for i in range(12) for j in NB[i])
chk("A3 every edge of a C60 Heptahedron lies on one of these 45 great circles (pentagon-centre edges on mirror planes); in its own face the piece draws exactly 6 lines, all tangent to the yantra circle", tp_ok)

# A4: diamonds = adjacent faces <-> pairs of C60 Heptahedra sharing a lateral pentagon over a hex-hex edge
P = {F: piece(F) for F in FACES}
adj = []; share_ok = True; other_ok = True
for F, G in itertools.combinations(FACES, 2):
    common = set(F) & set(G); S = P[F] & P[G]
    if len(common) == 2:
        i, j = sorted(common); n = cross(ICO[i], ICO[j])
        side = lambda V: {dot(n, v).sign() for v in V if dot(n, v) != 0}
        share_ok &= len(S) == 5 and all(dot(n, v) == 0 for v in S) and S == {O, pc(i), pc(j), h(i, j), h(j, i)} \
            and len(side(P[F]) | side(P[G])) == 2 and len(side(P[F])) == 1
        # the half-turn about the edge-midpoint axis maps one piece onto the other
        m = add(ICO[i], ICO[j]); mm = dot(m, m)
        rot = lambda v: sub(mul(dot(v, m) * 2 / mm, m), v)
        share_ok &= {rot(v) for v in P[F]} == P[G]
        adj.append((F, G))
    else:
        other_ok &= len(S) <= 2
chk("A4 30 diamonds (faces sharing an edge); in each the two C60 Heptahedra share exactly one face, the lateral pentagon (O, two pentagon centres, the hex-hex edge), lie on opposite sides, and the half-turn about the edge midpoint swaps them",
    len(adj) == 30 and share_ok)
chk("A4 pieces over non-adjacent faces share at most the edge O-to-pentagon-centre (no other face sharing)", other_ok)
# A5: control (pass): the DICTO Icosahedron Heptahedron (cut at t = 2/3, parallel to the opposite face) has the same outer
# hexagon and its cut triangle's apex (2/3) X_i projects to X_i, as does the pentagon centre: the same drawing on the sphere.
I_ok = all(dot(sub(h(F[0], F[1]), mul(Q5(Fr(2, 3)), ICO[F[0]])), cross(ICO[F[1]], ICO[F[2]])) == 0 for F in FACES)
chk("A5 CONTROL (pass): the DICTO Icosahedron Heptahedron's corner cut contains the same TI points, so its outer face projects to the same hexagon + 3 corner triangles: the drawing on the sphere does not tell the C60 Heptahedron from the I piece", I_ok)

# A6: perfect matchings of the 20 pieces into 10 diamonds, and classes under the icosahedral group
FIDX = {F: n for n, F in enumerate(FACES)}
ADJ = {n: set() for n in range(20)}
for F, G in adj: ADJ[FIDX[F]].add(FIDX[G]); ADJ[FIDX[G]].add(FIDX[F])
def matchings(free):
    if not free: yield frozenset(); return
    a = min(free)
    for b in ADJ[a] & free:
        for m in matchings(free - {a, b}): yield m | {frozenset((a, b))}
MS = list(matchings(frozenset(range(20))))
def inv3(M):
    a, b, c = M; dt = det(a, b, c)
    cols = [cross(b, c), cross(c, a), cross(a, b)]
    return [mul(1 / dt, v) for v in cols]   # rows of inverse^T
def matvec(cols, v): return tuple(sum((cols[k][i] * v[k] for k in range(3)), Q5(0)) for i in range(3))
GROUP = []
B0 = [ICO[0], ICO[NB[0][0]]]; c0 = [k for k in NB[0] if k in NB[NB[0][0]]][0]; B0.append(ICO[c0])
Binv = inv3(B0)     # coordinates: v = sum_k <Binv[k], v> B0[k]
SET = set(ICO)
for v0 in range(12):
    for v1 in NB[v0]:
        for v2 in [k for k in NB[v0] if k in NB[v1]]:
            imgs = [ICO[v0], ICO[v1], ICO[v2]]
            f = lambda v, imgs=imgs: matvec(imgs, tuple(dot(Binv[k], v) for k in range(3)))
            if {f(v) for v in ICO} == SET:
                GROUP.append((f, det(*imgs) == det(*B0)))
chk("icosahedral group: 120 symmetries, 60 rotations", len(GROUP) == 120 and sum(g[1] for g in GROUP) == 60)
def face_perm(f):
    return {FIDX[F]: FIDX[tuple(sorted(ICO.index(f(ICO[k])) for k in F))] for F in FACES}
PERMS = [(face_perm(f), r) for f, r in GROUP]
def orbits(rot_only):
    seen = set(); out = []
    for m in MS:
        if m in seen: continue
        orb = {frozenset(frozenset(p[x] for x in e) for e in m) for p, r in PERMS if r or not rot_only}
        seen |= orb; out.append(len(orb))
    return out
o_rot, o_all = orbits(True), orbits(False)
chk("A6 the 20 C60 Heptahedra pair into 10 diamonds in exactly 36 ways (perfect matchings of the dodecahedron graph)", len(MS) == 36)
print(f"   classes: {len(o_rot)} under the 60 rotations (orbit sizes {sorted(o_rot)}), {len(o_all)} under all 120 symmetries (sizes {sorted(o_all)})")
print(f"   Part A done, {time.time() - T0:.1f} s")

# ---------------- Part B: the DICTO Yantra GF1 on the sphere ----------------
GF = json.load(open("golden_family.json" if os.path.exists("golden_family.json") else "../../2026-11-08-tetra-yantra/golden_family.json"))['GF1']
tri = {k: {int(i): mp.mpf(v['a']) for i, v in GF[k].items()} for k in ('b', 'w')}
tri['a'] = {int(i): mp.mpf(v['a']) for i, v in GF['apex'].items()}
res = max(abs(v) for _, v in all_conditions(tri))
chk("B0 stored GF1 meets all 23 yantra conditions (residual < 1e-35) and the configuration (corners in the closed disc)", res < mp.mpf('1e-35') and order_ok(tri, tol=mp.mpf('1e-35')), mp.nstr(res, 3))
b, w, a = tri['b'], tri['w'], tri['a']
LINES = []
for i in range(1, 10):
    L, R, A = (-w[i], b[i]), (w[i], b[i]), (mp.mpf(0), a[i])
    LINES += [(L, R, f't{i} base'), (L, A, f't{i} left'), (R, A, f't{i} right')]
# B1: theorem (any admissible yantra): every side is a non-degenerate segment in the closed disc, so its line is a secant
# and lies on no tangent line. Margin: largest distance of a yantra line from the circle centre (0, 1/2), against 1/2.
def dist_centre(p, q):
    (x1, y1), (x2, y2) = p, q
    return abs((x2 - x1) * (y1 - mp.mpf(1) / 2) - (y2 - y1) * (x1 - 0)) / mp.sqrt((x2 - x1) ** 2 + (y2 - y1) ** 2)
dmax = max(dist_centre(p, q) for p, q, _ in LINES)
far = max(LINES, key=lambda L: dist_centre(L[0], L[1]))
chk("B1 every yantra line is a secant of its circle (largest distance from the centre < 1/2), so none lies on any of the 6 tangent lines of its C60 Heptahedron: no yantra side on a hexagon side, cut side or lateral plane",
    dmax < mp.mpf('0.5') - mp.mpf('1e-3'), f"max distance {mp.nstr(dmax, 12)} ({far[2]}) against 0.5")
# B2/B3 on the sphere: one face carries everything (the TI plane set and point sets are invariant under the icosahedral group,
# the three corner choices are related by the face's 3-fold turn, and the yantra is mirror symmetric).
fq = lambda q: mp.mpf(q.numerator) / q.denominator
mpf3 = lambda v: mp.matrix([fq(x.a) + fq(x.b) * mp.sqrt(5) for x in v])
def unit(v): return v / mp.norm(v)
def frame(F, corner, orient, lam):
    X = [mpf3(ICO[k]) for k in F]; g = (X[0] + X[1] + X[2]) / 3
    up = unit(X[corner] - g) * (1 if orient == 'corner' else -1)
    nrm = unit(g); rt = mp.matrix([nrm[1] * up[2] - nrm[2] * up[1], nrm[2] * up[0] - nrm[0] * up[2], nrm[0] * up[1] - nrm[1] * up[0]])
    r = mp.sqrt(mp.mpf(1) / 3)
    return lambda x, d: g + (2 * x * r * lam) * rt + (2 * (mp.mpf(1) / 2 - d) * r * lam) * up
def cr(p, q): return mp.matrix([p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0]])
def gc(Pf, line): return unit(cr(Pf(*line[0]), Pf(*line[1])))
def ang(n1, n2): return mp.norm(cr(n1, n2))       # sin of the angle between planes
PL = [(unit(mpf3(k)), 'mirror (hex-hex/lateral)' if PLANES[k] == {'hh'} else 'hex-pent') for k in PLANES]
PTS = [(unit(mpf3(v)), 'TI vertex') for v in TIV] + [(unit(mpf3(v)), 'pentagon centre / icosa vertex') for v in ICO] \
    + [(unit(mpf3(mul(Q5(third), add(add(ICO[F[0]], ICO[F[1]]), ICO[F[2]])))), 'hexagon centre') for F in FACES] \
    + [(unit(mpf3(add(ICO[i], ICO[j]))), 'hex-hex edge midpoint') for i, j in EDGES]
F0 = FACES[0]
for orient in ('corner', 'edge'):
    Pf = frame(F0, 0, orient, 1)
    G = [(gc(Pf, L), L[2]) for L in LINES]
    best = min(((ang(n, m), nm, k) for n, nm in G for m, k in PL), key=lambda t: t[0])
    chk(f"B2 [{orient} orientation] no yantra great circle is a great circle of the C60 Heptahedra (27 x 45 planes): smallest sine {mp.nstr(best[0], 6)} ({best[1]} / {best[2]})",
        best[0] > mp.mpf('1e-4'))
    # the yantra's own special directions: top, bottom, and the side direction rt (point at infinity of the face plane
    # where all nine parallel bases meet; it is a two-fold axis, i.e. a hex-hex edge midpoint 90 deg away)
    top, bot = unit(Pf(0, 0)), unit(Pf(0, 1)); side = unit(Pf(1, mp.mpf(1) / 2) - Pf(0, mp.mpf(1) / 2))
    def where(p):
        for q, nm in ((top, 'top'), (bot, 'bottom'), (side, 'side at infinity')):
            if ang(p, q) < mp.mpf('1e-35'): return nm
        return 'other'
    hits = sorted((abs(mp.fdot(n, p)), nm, k, where(p)) for n, nm in G for p, k in PTS)
    exact = sorted({(nm, k, wh) for v, nm, k, wh in hits if v < mp.mpf('1e-35')})
    near = [(mp.nstr(v, 4), nm, k) for v, nm, k, _ in hits if mp.mpf('1e-35') <= v < mp.mpf('1e-2')]
    print(f"   B3 [{orient}] yantra great circles through the C60 points (TI vertices, pentagon/hexagon centres, hex-hex edge midpoints):")
    print(f"      exact (< 1e-35), distinct (line, point kind, where): {len(exact)}: {exact}")
    print(f"      near misses (1e-35 .. 1e-2, |sin|): {list(dict.fromkeys(near))[:8]}")
    print(f"      next gap above the exact ones: {mp.nstr(min(v for v, _, _, _ in hits if v >= mp.mpf('1e-35')), 6)}")
    legs = 't3' if orient == 'corner' else 't7'; end = 'bottom' if orient == 'corner' else 'top'
    expect = {(f'{legs} left', 'hex-hex edge midpoint', end), (f'{legs} right', 'hex-hex edge midpoint', end)} \
        | {(f't{i} base', 'hex-hex edge midpoint', 'side at infinity') for i in range(1, 10)}
    chk(f"B3 [{orient}] the only exact incidences are the {legs} legs through the {end} point (a hex-hex edge midpoint, where two circles touch) and the nine parallel bases through the side two-fold axis (their common point at infinity); no yantra line through a TI vertex, pentagon or hexagon centre",
        set(exact) == expect)
# B4: diamond continuation: both yantras oriented with their bottoms on the shared hex-hex edge
def diamond(lam):
    F, G = adj[0]; e = set(F) & set(G)
    cF = [n for n, k in enumerate(F) if k not in e][0]; cG = [n for n, k in enumerate(G) if k not in e][0]
    PF, PG = frame(F, cF, 'corner', lam), frame(G, cG, 'corner', lam)
    GF_ = [(gc(PF, L), L[2]) for L in LINES]; GG = [(gc(PG, L), L[2]) for L in LINES]
    pairs = sorted((ang(n, m), x, y) for n, x in GF_ for m, y in GG)
    i, j = sorted(e); mid = unit(mpf3(add(ICO[i], ICO[j])))
    bottom = PF(0, 1); touch = ang(unit(bottom), mid)
    return pairs, touch
pairs, touch = diamond(1)
same = [(x, y) for s, x, y in pairs if s < mp.mpf('1e-35')]
chk("B4 CONTROL (pass): across a diamond with both bottoms on the shared hex-hex edge, exactly the t3 legs run on (2 coincident great circles), through the edge midpoint", sorted(same) in ([('t3 left', 't3 right'), ('t3 right', 't3 left')], [('t3 left', 't3 left'), ('t3 right', 't3 right')]) and touch < mp.mpf('1e-40'), same)
print(f"   next closest pair across the diamond: sine {mp.nstr(min(s for s, _, _ in pairs if s >= mp.mpf('1e-35')), 6)}")
pairs, touch = diamond(mp.mpf('0.98'))
chk("B5 CONTROL (fail): at scale 0.98 the bottom leaves the hex-hex edge midpoint and no two lines of the diamond coincide",
    touch > mp.mpf('1e-3') and min(s for s, _, _ in pairs) > mp.mpf('1e-4'), f"bottom off by sine {mp.nstr(touch, 5)}; closest pair {mp.nstr(min(s for s, _, _ in pairs), 5)}")
# B6: which yantra corners touch the hexagon? Corners on the circle and the six contact directions
onc = [(f't{i}', mp.atan2(w[i], mp.mpf(1) / 2 - b[i]) * 180 / mp.pi) for i in (3, 7)]
print("   B6 corners of t3 and t7 on the circle, angle from the top (deg):", [(n, mp.nstr(x, 10)) for n, x in onc],
      " contact directions of the hexagon sides: 0, 60, 120, 180 (and mirror)")
c6 = min(abs(x - k) for _, x in onc for k in (60, 120))
chk("B6 no yantra corner on the circle is at a contact point other than the top and the bottom (t3, t7 corners miss 60 and 120 deg)", c6 > mp.mpf('1e-2'), f"nearest {mp.nstr(c6, 6)} deg")
print(f"\nTotal {time.time() - T0:.1f} s")
print("FINAL ok" if not FAILS else f"FINAL FAIL: {FAILS}")
