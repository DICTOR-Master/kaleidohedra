# Dodecahedron-icosahedron heptahedra study (30 Dec 2026, DICTO's question of 30 Dec; with Claude (Anthropic)).
# Exact in Q(sqrt5) throughout (q5.py). Questions 1-6 of the study README; C/O control alongside every claim.
# Run: python3 dodeca_icosa.py  (about 30 s).
import itertools, functools, sys, time
from fractions import Fraction as Fr
from q5 import *

T0 = time.time()
FAILS = []
def check(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)

O = V(0, 0, 0)

# ---------------- solids ----------------
def cyc(p):
    a, b, c = p; return [(a, b, c), (b, c, a), (c, a, b)]
def signs(p):
    out = set()
    for s in itertools.product([1, -1], repeat=3):
        out.add(tuple(Q5.c(x) * k for x, k in zip(p, s)))
    return out

ICO = sorted({q for p in signs(V(0, 1, PHI)) for q in cyc(p)}, key=vf)
DOD = sorted(signs(V(1, 1, 1)) | {q for p in signs(V(0, PHI, IPHI)) for q in cyc(p)}, key=vf)
assert len(ICO) == 12 and len(DOD) == 20

def min_d2(P):
    return min(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(P, 2))
def nbrs(P):
    m = min_d2(P); return {p: [q for q in P if q != p and dot(sub(p, q), sub(p, q)) == m] for p in P}

# duality alignment: each dodecahedron face must face an icosahedron vertex
NI, ND = nbrs(ICO), nbrs(DOD)
DFACES = {}
for X in ICO:
    m = max(dot(X, v) for v in DOD); F = [v for v in DOD if dot(X, v) == m]
    if len(F) != 5: ICO = None; break
    DFACES[X] = F
assert ICO is not None, "alignment"
check("duality alignment: each of the 12 icosahedron vertex directions carries one dodecahedron face (5 vertices)", len(DFACES) == 12)
IFACES = [f for f in itertools.combinations(ICO, 3) if all(b in NI[a] for a, b in itertools.combinations(f, 2))]
check("icosahedron: 12 vertices, 20 faces; dodecahedron: 20 vertices, 12 faces", len(IFACES) == 20 and len(DFACES) == 12)
# every dodecahedron vertex lies on the three-fold axis of one icosahedron face
for v in DOD:
    assert sum(1 for f in IFACES if parallel(v, add(add(f[0], f[1]), f[2])) and dot(v, add(add(f[0], f[1]), f[2])).sign() > 0) == 1

# tetrahedra (centre corner O kept, three outer corners cut), with the outer-corner kinds
def D_tets():
    out = []
    for X, F in DFACES.items():
        C = mean(F)
        for v in F:
            for w in ND[v]:
                if w in F and vf(v) < vf(w): out.append((C, v, w))
    return out
def I_tets(): return [tuple(f) for f in IFACES]
OCT = [V(1, 0, 0), V(-1, 0, 0), V(0, 1, 0), V(0, -1, 0), V(0, 0, 1), V(0, 0, -1)]
CUBE = sorted(signs(V(1, 1, 1)), key=vf)
def O_tets():
    return [(V(a, 0, 0), V(0, b, 0), V(0, 0, c)) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
def C_tets():
    out = []; NC = nbrs(CUBE)
    for Fc in OCT:
        F = [v for v in CUBE if dot(v, Fc) == 1]
        for v in F:
            for w in NC[v]:
                if w in F and vf(v) < vf(w): out.append((Fc, v, w))
    return out

TETS = {"D": D_tets(), "I": I_tets(), "C": C_tets(), "O": O_tets()}
check("tetrahedra per body: D 60, I 20, C 24, O 8", [len(TETS[k]) for k in "DICO"] == [60, 20, 24, 8])
PIECES = {k: [three_cut_piece(O, t) for t in TETS[k]] for k in TETS}

def tetv(t): return tet_vol(O, *t)
PIECE_VOL = {k: tetv(TETS[k][0]) * Fr(8, 9) for k in TETS}
for k in TETS:
    vs = {tetv(t) for t in TETS[k]}
    check(f"{k}: all tetrahedra congruent volume; piece = 8/9 of its tetrahedron", len(vs) == 1)

def poly_volume(H, Vs):
    """exact volume of the convex polytope with H-rep H and vertex set Vs"""
    F = facets(H, Vs); c = mean(list(Vs)); tot = ZERO
    for (n, h), S in F:
        fc = mean(S); e1 = sub(S[0], fc); e2 = cross(n, e1)
        def key(p):
            d = sub(p, fc); return (dot(d, e1), dot(d, e2))
        def half(p):
            x, y = key(p); return 0 if (y.sign() > 0 or (y == 0 and x.sign() > 0)) else 1
        def cmp(p, q):
            hp, hq = half(p), half(q)
            if hp != hq: return hp - hq
            (xp, yp), (xq, yq) = key(p), key(q)
            return -(xp * yq - yp * xq).sign()
        S2 = sorted(S, key=functools.cmp_to_key(cmp))
        for i in range(1, len(S2) - 1):
            tot = tot + tet_vol(c, S2[0], S2[i], S2[i + 1])
    return tot

# ================= Q1 and Q5: the parallelepipeds =================
print("\n=== Q1 / Q5: the D parallelepiped, axes, relation to the I parallelepiped ===")
C0, v0, w0 = TETS["D"][0]
X1 = next(X for X in ICO if parallel(X, C0) and dot(X, C0).sign() > 0)
fv = next(f for f in IFACES if X1 in f and parallel(v0, add(add(f[0], f[1]), f[2])))
fw = next(f for f in IFACES if X1 in f and parallel(w0, add(add(f[0], f[1]), f[2])))
shared = [x for x in fv if x in fw]; X2 = next(x for x in shared if x != X1)
X3 = next(x for x in fv if x not in shared); X4 = next(x for x in fw if x not in shared)
print("dodecahedron vertices (+-1,+-1,+-1), cyclic (0,+-phi,+-1/phi); icosahedron vertices cyclic (0,+-1,+-phi)")
print("D tetrahedron  O, C =", C0, ", v =", v0, ", v' =", w0)
print("D parallelepiped edges (2/3)C, (2/3)v, (2/3)v' :", mul(Fr(2, 3), C0), mul(Fr(2, 3), v0), mul(Fr(2, 3), w0))
L = [dot(C0, C0), dot(v0, v0), dot(w0, w0)]
print("squared lengths |C|^2, |v|^2, |v'|^2 =", L, "=", [round(float(x), 6) for x in L])
cos2 = {"C,v": dot(C0, v0) ** 2 / (L[0] * L[1]), "C,v'": dot(C0, w0) ** 2 / (L[0] * L[2]), "v,v'": dot(v0, w0) ** 2 / (L[1] * L[2])}
import math
for k, c2 in cos2.items():
    print(f"cos^2({k}) = {c2}  -> angle {math.degrees(math.acos(math.sqrt(float(c2)))):.4f} deg")
check("cos^2 angles exact: (C,v) = (C,v') = (5+2sqrt5)/15, (v,v') = 5/9",
      cos2["v,v'"] == Q5(Fr(5, 9)) and cos2["C,v"] == cos2["C,v'"] == (5 + 2 * S5) / 15)
check("axes: C on a five-fold axis (an icosahedron vertex), v and v' on three-fold axes (icosahedron face centres)",
      parallel(C0, X1) and parallel(v0, add(add(fv[0], fv[1]), fv[2])) and parallel(w0, add(add(fw[0], fw[1]), fw[2])))
check("not similar to a golden rhombohedron (its three edges are not equal: |C|^2 != |v|^2)", L[0] != L[1])
c_rel = ratio(add(X3, X4), add(X1, X2))
lam = ratio(C0, X1); mu = ratio(v0, add(add(X1, X2), X3)); mu2 = ratio(w0, add(add(X1, X2), X4))
print("I edges X1, X2, X3 =", X1, X2, X3, "; X4 (across the edge X1X2) =", X4)
print("X3 + X4 = c (X1 + X2) with c =", c_rel, "= 1/phi^2" if c_rel == 1 / (PHI * PHI) else "")
print("C = lambda X1, v = mu (X1+X2+X3), v' = mu (X1+X2+X4):  lambda =", lam, " mu =", mu, " mu' =", mu2)
check("Q5 relation: D edges = (lambda X1, mu(X1+X2+X3), mu((1+c)(X1+X2) - X3)) with lambda, mu, c in Q(sqrt5)", mu == mu2)
dD = det3(C0, v0, w0); dI = det3(X1, X2, X3)
check("det(C, v, v') = -lambda mu^2 (2 + c) det(X1, X2, X3)", dD == -lam * mu * mu * (2 + c_rel) * dI, f"ratio {dD / dI}")
print("volume ratio |det D| / |det I| (these coordinates) =", abs(float(dD / dI)), "=", dD / dI if dD.sign() > 0 else -(dD / dI))
# control: the cube / octahedron
Fc, cv, cw = TETS["C"][0]
e1 = Fc
f_c = [x for x in OCT if dot(x, cv) == 1]; f_w = [x for x in OCT if dot(x, cw) == 1]
sh = [x for x in f_c if x in f_w]; e2 = next(x for x in sh if x != e1)
e3 = next(x for x in f_c if x not in sh); e4 = next(x for x in f_w if x not in sh)
cc = add(e3, e4)
check("CONTROL C/O: C piece edges = (F, X1+X2+X3, X1+X2+X4) with X = octahedron vertices, X3 + X4 = 0 (c = 0)",
      is_zero(cc) and Fc == e1 and cv == add(add(e1, e2), e3) and cw == add(add(e1, e2), e4))
check("CONTROL C/O: the O piece's parallelepiped is a cube (edges equal and orthogonal)",
      all(dot(a, b) == 0 for a, b in itertools.combinations(TETS["O"][0], 2)) and len({dot(a, a) for a in TETS["O"][0]}) == 1)
check("I piece's parallelepiped is the prolate golden rhombohedron: equal edges, cos = +1/sqrt5",
      all(dot(a, b) * dot(a, b) / (dot(a, a) * dot(b, b)) == Q5(Fr(1, 5)) and dot(a, b).sign() > 0
          for a, b in itertools.combinations(TETS["I"][0], 2)))

# zonohedra: which fine zonotopal tilings contain a cell similar to the D parallelepiped
print("\n--- zonohedra: cells similar to the D parallelepiped (fine zonotopal tilings: one cell per independent triple) ---")
def upto_sign(P):
    out = []
    for p in P:
        if not any(parallel(p, q) for q in out): out.append(p)
    return out
FIVE = upto_sign(ICO)                      # 6 five-fold, length^2 = 1 + phi^2
FIVE_r = upto_sign([mean(F) for F in DFACES.values()])   # same axes, length r (dodecahedron face centres)
THREE = upto_sign(DOD)                     # 10 three-fold, length^2 = 3 (dodecahedron vertices)
TWO = upto_sign([add(a, b) for a in ICO for b in NI[a]])  # 15 two-fold
check("star sizes: 6 five-fold, 10 three-fold, 15 two-fold axes", (len(FIVE), len(THREE), len(TWO)) == (6, 10, 15))
GD = [[dot(a, b) for b in (C0, v0, w0)] for a in (C0, v0, w0)]
def similar_to_D(t):
    G = [[dot(a, b) for b in t] for a in t]
    for p in itertools.permutations(range(3)):
        for s in itertools.product([1, -1], repeat=3):
            k = (G[p[0]][p[0]]) / GD[0][0]
            if all(G[p[i]][p[j]] * s[i] * s[j] == k * GD[i][j] for i in range(3) for j in range(3)): return True
    return False
def count_D(gens):
    n = 0; tot = 0
    for t in itertools.combinations(gens, 3):
        if det3(*t) == 0: continue
        tot += 1; n += similar_to_D(t)
    return n, tot
cube_axes = upto_sign(CUBE)   # the 4 three-fold axes of the inscribed cube (Kepler)
zsets = [("golden zonohedra on n five-fold axes, n = 3..6 (prolate rhombohedron, Bilinski RD, rhombic icosahedron, triacontahedron), every subset",
          [list(s) for n in range(3, 7) for s in itertools.combinations(FIVE, n)]),
         ("Kepler rhombic dodecahedron (4 three-fold axes of an inscribed cube)", [cube_axes]),
         ("zonohedron on the 10 three-fold axes (90 faces)", [THREE]),
         ("zonohedron on the 15 two-fold axes", [TWO]),
         ("6 five-fold + 15 two-fold", [FIVE + TWO]),
         ("10 three-fold + 15 two-fold", [THREE + TWO])]
for name, sets in zsets:
    res = [count_D(g) for g in sets]
    print(f"  {name}: D-similar cells {sum(r[0] for r in res)} (of {sum(r[1] for r in res)} cells over {len(sets)} zonohedra)")
    check(f"no D cell in: {name.split(' (')[0]}", sum(r[0] for r in res) == 0)
nD, nt = count_D(FIVE_r + THREE)
print(f"  6 five-fold of length r (dodecahedron face centres) + 10 three-fold of length R (vertices): {nD} D cells of {nt}")
check("the mixed 16-axis zonohedron (face-centre and vertex vectors of the dodecahedron) has exactly 30 D cells = 60 D pieces", nD == 30)
nD2, _ = count_D(FIVE + THREE)
check("with the five-fold vectors at the icosahedron length instead, no D cell (the length ratio r/R is forced)", nD2 == 0, f"({nD2})")

# ================= Q2 and Q6: the bodies and their hulls =================
print("\n=== Q2 / Q6: bodies of 60 D, 20 I, 24 C, 8 O pieces and their hulls ===")
PARENT = {"D": (DOD, list(DFACES.values())), "I": (ICO, [list(f) for f in IFACES]),
          "C": (CUBE, [[v for v in CUBE if dot(v, F) == 1] for F in OCT]), "O": (OCT, [list(t) for t in O_tets()])}
def hull_planes(k):
    P, faces = PARENT[k]; NB = nbrs(P); H = []
    for f in faces:
        n = mean(f); H.append((n, dot(n, f[0])))  # parent face plane (regular solids: normal along the face centre)
        assert all(dot(n, x) == dot(n, f[0]) for x in f)
    for X in P:
        Y = NB[X][0]; p = add(mul(Fr(2, 3), X), mul(Fr(1, 3), Y)); H.append((X, dot(X, p)))
    return H
HULL = {}
for k in "DICO":
    H = hull_planes(k)
    allv = {x for (_, Vt) in PIECES[k] for x in Vt}
    ok_in = all(dot(n, x) <= h for x in allv for n, h in H)
    PV = hrep_vertices(H)
    ok_v = PV <= allv
    F, E = edges_of(H, PV)
    HULL[k] = (H, PV, F, E)
    sizes = sorted(len(S) for _, S in F)
    from collections import Counter
    print(f"{k} body: hull = {len(F)} faces {dict(Counter(sizes))} (face size: count), {len(PV)} vertices, {len(E)} edges")
    check(f"{k}: every piece vertex inside the {len(H)} candidate planes, and every vertex of that polytope is a piece vertex => hull exact",
          ok_in and ok_v)
# D hull: decagons + triangles; side lengths
H, PV, F, E = HULL["D"]
el = Counter(dot(sub(a, b), sub(a, b)) for a, b in E)
print("D hull edge lengths^2:", {str(k): v for k, v in el.items()})
edge2 = min_d2(DOD)
check("D hull = dodecahedron with each vertex cut by the plane through the 1/3 points of its three edges: 12 decagons + 20 triangles",
      sorted(len(S) for _, S in F) == [3] * 20 + [10] * 12)
check("decagon sides alternate a/3 (30 middle thirds of the dodecahedron edges) and phi a/3 (60 = the triangle sides): not the Archimedean truncated dodecahedron",
      set(el) == {edge2 / 9, edge2 * PHI * PHI / 9} and el[edge2 / 9] == 30 and el[edge2 * PHI * PHI / 9] == 60)
print("  (Archimedean truncation needs the cut at 1/(2+phi) =", 1 / (2 + PHI), "of the edge, here 1/3)")
H, PV, F, E = HULL["I"]
el = Counter(dot(sub(a, b), sub(a, b)) for a, b in E)
TIstd = set()
for p in [V(0, 1, 3 * PHI), V(1, 2 + PHI, 2 * PHI), V(PHI, 2, 2 * PHI + 1)]:
    for q in signs(p): TIstd |= set(cyc(q))
check("I hull = the Archimedean truncated icosahedron (vertex set = 1/3 x the standard even permutations of (0,1,3phi), (1,2+phi,2phi), (phi,2,2phi+1))",
      {mul(3, x) for x in PV} == TIstd and len(el) == 1)
H, PV, F, E = HULL["O"]
check("CONTROL O: hull = truncated octahedron (6 squares + 8 hexagons, all edges equal)", sorted(len(S) for _, S in F) == [4] * 6 + [6] * 8
      and len({dot(sub(a, b), sub(a, b)) for a, b in E}) == 1)
H, PV, F, E = HULL["C"]
el = Counter(dot(sub(a, b), sub(a, b)) for a, b in E)
check("CONTROL C: hull = cube cut at the 1/3 points of the edges: 6 octagons + 8 triangles, sides 2/3 and 2sqrt2/3 alternating (not Archimedean)",
      sorted(len(S) for _, S in F) == [3] * 8 + [8] * 6 and set(el) == {Q5(Fr(4, 9)), Q5(Fr(8, 9))})

# volumes and pits
print("\n--- volumes and pits (exact) ---")
VOL = {}
for k in "DICO":
    H, PV, F, E = HULL[k]
    hv = poly_volume(H, PV); bv = len(TETS[k]) * PIECE_VOL[k]
    VOL[k] = (hv, bv)
    P, faces = PARENT[k]; NB = nbrs(P)
    # pits: at each outer corner X, the removed corners X + (star(X) - X)/3, trimmed by the hull
    pits = {}
    kinds = {}
    for t in TETS[k]:
        for X in t: kinds.setdefault(X, []).append(t)
    for X, star in kinds.items():
        union = sum((tetv(t) for t in star), ZERO) / 27
        if X in P:   # a parent vertex: the hull cuts off the corner conv(X, (2X+Y)/3 for neighbours Y)
            nb = NB[X]
            if len(nb) == 3: corner = tet_vol(X, *[add(mul(Fr(2, 3), X), mul(Fr(1, 3), y)) for y in nb])
            else:
                # pyramid over the vertex figure: split from X into triangles of the (planar, convex) neighbour polygon
                pts = [add(mul(Fr(2, 3), X), mul(Fr(1, 3), y)) for y in nb]
                cpt = mean(pts); ring = []
                cur = nb[0]; order = [cur]
                while len(order) < len(nb):
                    cur = next(y for y in nb if y not in order and y in nbrs(P)[order[-1]]); order.append(cur)
                pts = [add(mul(Fr(2, 3), X), mul(Fr(1, 3), y)) for y in order]
                corner = sum((tet_vol(X, cpt, pts[i], pts[(i + 1) % len(pts)]) for i in range(len(pts))), ZERO)
            pit = union - corner
        else:
            pit = union
        pits.setdefault((len(star), "vertex" if X in P else "face centre"), set()).add(pit)
    tot = ZERO
    for key, s in pits.items():
        assert len(s) == 1
        p = next(iter(s)); n = sum(1 for X, st in kinds.items() if (len(st), "vertex" if X in P else "face centre") == key)
        tot = tot + n * p
        print(f"  {k}: {n} pits at the {key[1]} corners ({key[0]} pieces meet): volume {p} = {float(p):.9f}")
    print(f"  {k}: hull volume {hv} = {float(hv):.9f}; body {bv} = {float(bv):.9f}")
    check(f"{k}: hull - body = sum of the pits exactly", hv - bv == tot)
check("CONTROL O: body = hull (no pits): 8 O pieces ARE the truncated octahedron", VOL["O"][0] == VOL["O"][1])
check("I: pits only at the 12 vertices (the 20 hexagons are the pieces' own outer faces)", VOL["I"][0] != VOL["I"][1])
for k in "DIC":
    print(f"  {k}: body / hull = {VOL[k][1] / VOL[k][0]} = {float(VOL[k][1] / VOL[k][0]):.6f}")
# D pit depths
Cc = C0
print("D face-centre pit: a pentagonal pyramid, apex 2C/3, depth r/3 under the face plane; D vertex pit: tip 2v/3 under the hull triangle")
v = v0; tri_h2 = dot(v, add(mul(Fr(2, 3), v), mul(Fr(1, 3), w0))) ** 2 / dot(v, v)
tip_h2 = dot(mul(Fr(2, 3), v), v) ** 2 / dot(v, v)
print("  vertex pit: squared heights along v: triangle plane", tri_h2, "tip", tip_h2, "-> depth", math.sqrt(float(tri_h2)) - math.sqrt(float(tip_h2)))
# duality: face/vertex counts
for a, b in [("D", "I"), ("C", "O")]:
    Fa, Fb = len(HULL[a][2]), len(HULL[b][2]); Va, Vb = len(HULL[a][1]), len(HULL[b][1])
    check(f"{a} hull and {b} hull are NOT polar duals: faces {Fa} vs {Fb}, vertices {Va} vs {Vb} (duals swap faces and vertices)",
          not (Fa == Vb and Va == Fb))

# ================= Q6: the 32-direction family =================
print("\n=== Q6: the family of solids with the 12 five-fold + 20 three-fold face planes (C60 directions) ===")
N5 = ICO; N3 = DOD
def support(Vs, N): return {max(dot(n, x) for x in Vs) for n in N}
def rho2(Vs, N5, N3):
    s5 = support(Vs, N5); s3 = support(Vs, N3); assert len(s5) == 1 and len(s3) == 1
    s5 = next(iter(s5)); s3 = next(iter(s3))
    return s5, s3, (s5 * s5 * dot(N3[0], N3[0])) / (s3 * s3 * dot(N5[0], N5[0]))
def fam_poly(N5, N3, s5, s3):
    H = [(n, s5) for n in N5] + [(n, s3) for n in N3]
    PV = hrep_vertices(H); F = facets(H, PV); return H, PV, F
ICOSID = {mul(Fr(1, 2), add(a, b)) for a in DOD for b in ND[a]}
cases = [("dodecahedron", set(DOD)), ("D hull", HULL["D"][1]), ("icosidodecahedron", ICOSID),
         ("I hull = truncated icosahedron", HULL["I"][1]), ("icosahedron", set(ICO))]
R2 = {}
for name, Vs in cases:
    s5, s3, r2 = rho2(list(Vs), N5, N3); R2[name] = r2
    H, PV, F = fam_poly(N5, N3, s5, s3)
    sz = Counter(len(S) for _, S in F)
    print(f"  {name:32s} support ratio^2 (five-fold / three-fold distance)^2 = {r2} = {float(r2):.6f}; ratio {math.sqrt(float(r2)):.6f}; faces {dict(sz)}")
check("ordering of the support ratio: dodecahedron < D hull < icosidodecahedron < truncated icosahedron < icosahedron",
      R2["dodecahedron"] < R2["D hull"] < R2["icosidodecahedron"] < R2["I hull = truncated icosahedron"] < R2["icosahedron"])
# canonical (midsphere) check of the truncated icosahedron
H, PV, F, E = HULL["I"]
def edge_dist2(a, b):
    d = sub(b, a); return dot(a, a) - dot(a, d) ** 2 / dot(d, d)
check("the truncated icosahedron is canonical: all 90 edges at one distance from the centre (midsphere)", len({edge_dist2(a, b) for a, b in E}) == 1)
H, PV, F, E = HULL["D"]
check("the D hull is not canonical: its edges lie at two distances", len({edge_dist2(a, b) for a, b in E}) > 1,
      str(sorted(float(x) for x in {edge_dist2(a, b) for a, b in E})))
# a C60-type member between the icosidodecahedron and the icosahedron: decagon/triangle type below, pentagon/hexagon above
for name in ["D hull"]:
    pass
print("  => D hull lies on the truncated-DODECAHEDRON side of the icosidodecahedron (decagons + triangles), the I hull on the C60 side")
# (b): matching the 20 hexagon planes: D body inside the TI?  matching the 12 pentagon planes: D sticks out?
s5D, s3D, _ = rho2(list(HULL["D"][1]), N5, N3); s5I, s3I, _ = rho2(list(HULL["I"][1]), N5, N3)
k3 = s3I / s3D; k5 = s5I / s5D
print("  scale D so its three-fold support equals the TI's (k =", k3, "): five-fold support", k3 * s5D, "vs TI", s5I,
      "->", "inside, touching only the 20 hexagon planes" if k3 * s5D < s5I else "outside")
print("  scale D so its five-fold support equals the TI's (k =", k5, "): three-fold support", k5 * s3D, "vs TI", s3I,
      "->", "sticks out through the 20 hexagon planes" if k5 * s3D > s3I else "inside")
check("Q6(b,c): no single scale gives D and I bodies the same 32 support values (ratios differ)", R2["D hull"] != R2["I hull = truncated icosahedron"])
# (d) control
print("--- Q6(d) control: the 6 four-fold + 8 three-fold family ---")
casesC = [("cube", set(CUBE)), ("C hull", HULL["C"][1]), ("cuboctahedron", {mul(Fr(1, 2), add(a, b)) for a in CUBE for b in nbrs(CUBE)[a]}),
          ("O hull = truncated octahedron", HULL["O"][1]), ("octahedron", set(OCT))]
R2C = {}
for name, Vs in casesC:
    s5, s3, r2 = rho2(list(Vs), OCT, CUBE); R2C[name] = r2
    H, PV, F = fam_poly(OCT, CUBE, s5, s3)
    print(f"  {name:32s} support ratio^2 = {r2} = {float(r2):.6f}; faces {dict(Counter(len(S) for _, S in F))}")
check("CONTROL: cube < C hull < cuboctahedron < truncated octahedron < octahedron (same pattern as D, I)",
      R2C["cube"] < R2C["C hull"] < R2C["cuboctahedron"] < R2C["O hull = truncated octahedron"] < R2C["octahedron"])

# ================= Q6(e): one heptahedron filling the truncated icosahedron, flat =================
print("\n=== Q6(e): cones from the centre over symmetric regions of the truncated icosahedron ===")
def lateral(a, b, inside):
    return plane_through(O, a, b, inside)
def cone_piece(Hbody, gens):
    cen = mean(list(gens)); H = list(Hbody) + [lateral(gens[i], gens[(i + 1) % len(gens)], cen) for i in range(len(gens))]
    PV = hrep_vertices(H); F = facets(H, PV); return H, PV, F
def describe(F): return dict(Counter(len(S) for _, S in F))
HTI, PVTI = HULL["I"][0], HULL["I"][1]; VTI = VOL["I"][0]
Hf, PVf, Ff = cone_piece(HTI, list(TETS["I"][0]))
vf_ = poly_volume(Hf, PVf)
print("  face cone (over one hexagon + three fifths of pentagons) = TI cap cone(X1,X2,X3):", len(Ff), "faces", describe(Ff), len(PVf), "vertices")
check("Q6(e) the face-cone piece is a heptahedron with 3 triangles, 3 pentagons, 1 hexagon, 10 vertices (the DICTO Heptahedron's face vector)",
      len(Ff) == 7 and describe(Ff) == {3: 3, 5: 3, 6: 1} and len(PVf) == 10)
check("Q6(e) 20 congruent copies fill the truncated icosahedron exactly: 20 x volume = TI volume", 20 * vf_ == VTI, f"{vf_} x 20 = {VTI}")
Ipc = PIECES["I"][0][1]
check("Q6(e) the face-cone piece contains the I piece (DICTO Heptahedron)", all(dot(n, x) <= h for x in Ipc for n, h in Hf))
pitI = (VOL["I"][0] - VOL["I"][1]) / 12
check("Q6(e) face-cone piece = I piece + three fifths of a pentagonal pit (pits filled)", vf_ - PIECE_VOL["I"] == Fr(3, 5) * pitI)
X = TETS["I"][0][0]
tcut = next(dot(n, X) for n, h in HTI if parallel(n, X))  # plane n.x = h with n = X
tval = next(h for n, h in HTI if n == X) / dot(X, X)
print("  its corner cut at X: plane perpendicular to OX through the 1/3 points of the two outer edges; meets OX at t X with t =", tval,
      "=", float(tval), "(the DICTO rule cuts at t = 2/3)")
check("t = (2 + 1/sqrt5)/3", tval == (2 + 1 / S5) / 3)
ppar = [1 for ((n1, _), S1), ((n2, _), S2) in itertools.combinations(Ff, 2) if parallel(n1, n2)]
check("Q4: the flat face-cone piece has NO parallel faces, so it is not half of any parallelepiped (a 7-faced half keeps all 6 faces: 3 parallel pairs)", len(ppar) == 0)
# symmetry: mirror planes -> all copies direct
def refl(x, n): return sub(x, mul(2 * dot(x, n) / dot(n, n), n))
tI = TETS["I"][0]
mirr_ok = all({refl(x, sub(tI[i], tI[j])) for x in PVf} == set(PVf) for i, j in [(0, 1), (1, 2), (0, 2)])
check("the face-cone piece has the three mirrors of its face (normals X_i - X_j; vertex set kept): 20 direct copies, no mirror images needed", mirr_ok,
      "(it is TI cap the cone over an icosahedron face; the rotation group of order 60 is transitive on the 20 faces)")
# other members of the C60 family: same 7 faces
s5I_, s3I_, _ = rho2(list(PVTI), N5, N3)
for f5 in [Fr(97, 100), Fr(103, 100)]:
    Hm = [(n, s5I_ * f5) for n in N5] + [(n, s3I_) for n in N3]
    PVm = hrep_vertices(Hm); Fm = facets(Hm, PVm)
    Hc, PVc, Fc_ = cone_piece(Hm, list(TETS["I"][0]))
    vm = poly_volume(Hm, PVm); vc = poly_volume(Hc, PVc)
    check(f"other C60-type member (pentagon depth x {f5}): body {describe(Fm)}; face-cone piece {describe(Fc_)}; 20 x piece = body",
          describe(Fm) == {5: 12, 6: 20} and describe(Fc_) == {3: 3, 5: 3, 6: 1} and 20 * vc == vm)
# control: the O piece = TO cap octant
Ho, PVo, Fo = cone_piece(HULL["O"][0], list(TETS["O"][0]))
check("CONTROL: TO cap octant = the O piece itself (same 10 vertices), 7 faces", set(PVo) == set(PIECES["O"][0][1]) and len(Fo) == 7)
# the vertex cone (60) and its halves (120)
Vt = next(iter(PVTI)); Pc = next(x for x in ICO if dot(x, Vt) == max(dot(y, Vt) for y in ICO))
# the two hexagons at Vt: faces of TI containing Vt along three-fold normals
Hh = [n for n, h in HTI if any(parallel(n, d) for d in DOD) and dot(n, Vt) == h]
Hp = [n for n, h in HTI if parallel(n, Pc) and dot(n, Vt) == h]
check("each TI vertex: one pentagon + two hexagons", len(Hh) == 2 and len(Hp) == 1)
Hv, PVv, Fv = cone_piece(HTI, [Hp[0], Hh[0], Hh[1]])
vv = poly_volume(Hv, PVv)
print("  vertex cone (centre + 1/5 pentagon + two 1/6 hexagons):", len(Fv), "faces", describe(Fv), "; 60 x volume = TI:", 60 * vv == VTI)
check("Q6(e) vertex cone has 6 faces (not a heptahedron); 60 copies fill the TI", len(Fv) == 6 and 60 * vv == VTI)
mhh = add(Hh[0], Hh[1])
Hv2, PVv2, Fv2 = cone_piece(HTI, [Hp[0], Hh[0], mhh])
vv2 = poly_volume(Hv2, PVv2)
check("Q6(e) its half (cut by the mirror through the vertex) has 5 faces; 120 fill the TI", len(Fv2) == 5 and 120 * vv2 == VTI, describe(Fv2))
# D-type cone in the TI: over (5-fold, 3-fold, 3-fold) = cone(C, v, v')
Hd, PVd, Fd = cone_piece(HTI, [C0, v0, w0])
vd = poly_volume(Hd, PVd)
check("Q6(e) the D-type cone (over a five-fold and two adjacent three-fold axes) in the TI: 60 fill it", 60 * vd == VTI, f"faces {len(Fd)} {describe(Fd)}")
# flat D piece in the D hull, flat C piece in the C hull
Hd2, PVd2, Fd2 = cone_piece(HULL["D"][0], [C0, v0, w0]); vd2 = poly_volume(Hd2, PVd2)
check("flat D piece (D hull cap cone(C,v,v')): 60 fill the D hull", 60 * vd2 == VOL["D"][0], f"faces {len(Fd2)} {describe(Fd2)}")
Hc2, PVc2, Fc2 = cone_piece(HULL["C"][0], list(TETS["C"][0])); vc2 = poly_volume(Hc2, PVc2)
check("CONTROL flat C piece (C hull cap cone(F,v,v')): 24 fill the C hull", 24 * vc2 == VOL["C"][0], f"faces {len(Fc2)} {describe(Fc2)}")

# ================= Q3: both groupings at once =================
print("\n=== Q3: cluster centres forced by the parallelepiped pairing ===")
for k in "DICO":
    ts = [mul(Fr(2, 3), add(add(t[0], t[1]), t[2])) for t in TETS[k]]
    rows = [[x.a for x in t] + [x.b for x in t] for t in ts]
    r = rank_rows(rows)
    print(f"  {k}: the {len(ts)} translations t = (2/3)(A+B+C) to the partner clusters span a Z-module of rank {r} over Q")
    if r == 3 and all(x.b == 0 for t in ts for x in t):
        # lattice: covolume = gcd of 3x3 minors / scale^3
        from math import gcd
        den = 1
        for t in ts:
            for x in t: den = den * x.a.denominator // gcd(den, x.a.denominator)
        iv = [[int(x.a * den) for x in t] for t in ts]
        g = 0
        for a, b, c in itertools.combinations(iv, 3):
            d = (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]))
            g = gcd(g, abs(d))
        cov = Fr(g, den ** 3); bodyv = VOL[k][1]
        print(f"     lattice covolume {cov}; body volume {bodyv}; density of clusters on this lattice = {bodyv / cov}")
        RANK_DENS = (k, bodyv / cov)
        if k == "O": check("CONTROL O: rank 3, a lattice (bcc), cluster density exactly 1: the truncated-octahedron tiling", bodyv / cov == 1)
        if k == "C": print(f"     C: density {bodyv / cov} {'> 1: clusters on the forced lattice overlap -> no such tiling for C either' if bodyv / cov > 1 else ''}")
    if k in "DI": check(f"{k}: rank 6 > 3 -> the forced cluster centres are dense -> impossible", r == 6)
# the parallel-face lemma for each piece
print("--- lemma: two convex pieces making a parallelepiped are the M2a halves (parallel faces of each piece) ---")
for k in "DICO":
    H, Vt = PIECES[k][0]
    F = facets(H, set(Vt))
    pairs = [(len(S1), len(S2)) for ((n1, _), S1), ((n2, _), S2) in itertools.combinations(F, 2) if parallel(n1, n2)]
    hexpar = any(6 in p for p in pairs)
    check(f"{k} piece: 7 faces; parallel face pairs = 3 (pentagon || triangle each); the hexagon parallel to none", len(F) == 7 and len(pairs) == 3
          and all(sorted(p) == [3, 5] for p in pairs) and not hexpar, str(pairs))

# ================= Q4: golden halves round a common uncut corner =================
print("\n=== Q4: dihedral angle at O of the golden tetrahedra (spherical-triangle angle) ===")
def dihedral_cos(t):
    a, b, c = t
    n1 = cross(a, b); n2 = cross(a, c)
    return dot(n1, n2), dot(n1, n1) * dot(n2, n2)
pro = TETS["I"][0]
Xa = ICO[0]; obl = None
for b_, c_ in itertools.combinations(ICO, 2):
    if all(dot(p, q) * dot(p, q) / (dot(p, p) * dot(q, q)) == Q5(Fr(1, 5)) and dot(p, q).sign() < 0 for p, q in [(Xa, b_), (Xa, c_), (b_, c_)]):
        obl = (Xa, b_, c_); break
for name, t in [("prolate (I piece)", pro), ("oblate", obl)]:
    num, den = dihedral_cos(t)
    c2 = num * num / den
    print(f"  {name}: cos^2 of the dihedral at edge OX = {c2}; sign {num.sign()} -> {math.degrees(math.acos(float(num) / math.sqrt(float(den)))):.4f} deg")
num, den = dihedral_cos(pro); check("prolate: dihedral 72 deg exactly (cos^2 = (3-sqrt5)/8, cos > 0)", num * num / den == (3 - S5) / 8 and num.sign() > 0)
num, den = dihedral_cos(obl); check("oblate: dihedral 144 deg exactly (cos^2 = (3+sqrt5)/8, cos < 0)", num * num / den == (3 + S5) / 8 and num.sign() < 0)

print(f"\nelapsed {time.time() - T0:.1f} s")
print("FINAL", "ok" if not FAILS else "FAIL " + "; ".join(FAILS))
