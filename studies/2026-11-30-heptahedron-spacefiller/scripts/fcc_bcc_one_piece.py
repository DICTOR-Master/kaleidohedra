# FCC and BCC, one piece stretched (30 Dec 2026, DICTO "the heptahedra is a common link between fcc and bcc"; with Claude (Anthropic)).
# Exact only: Fractions, and numbers a + b sqrt5 with Fraction a, b (class Q5).
# One frame for both: d1..d4 = (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1) (the cube's four body diagonals, mutual angle 109.47 deg).
#   B = Z-span(d1, d2, d3) = 2Z^3 u (2Z^3 + (1,1,1))   (bcc; the same set as L in halfcube_two_groupings.py)
#   F = {x in 2Z^3 : x1 + x2 + x3 = 0 mod 4}          (fcc)
#   RD = {|x_a +- x_b| <= 2}, vertices (+-2,0,0).. and (+-1,+-1,+-1)  (Kepler's rhombic dodecahedron)
#   R_i = {sum_{j != i} t_j d_j : 0 <= t_j <= 1}  (109.47 deg rhombohedron, corner 0, far corner -d_i); its two halves cut by
#   sum t = 3/2 (normal to its 3-fold axis d_i): T-heptahedra (the tetrahedron's DICTO Heptahedron, up to scale).
# (1) RD = Voronoi cell of F; RD = the 8 halves of R_1..R_4; RD + F refined = a T tiling with hexagons in 4 directions;
#     the native T tiling (R_4 + B, every R_4 halved) has hexagons in 1 direction and NO translate of RD is a union of its pieces.
# (2) R_4 is a primitive cell of B; B = 4 F* (reciprocal of F, scaled); quotients Z^3/B and B/F.
# (3) One form: Z^3 > B > F, index 4 each; O: hull cell of Z^3, 8 pieces = Voronoi cell of B; T: hull cell of B, 8 pieces =
#     Voronoi cell of F. C, I, D: the zonotope route (4 vectors, every triple a congruent copy of the hull) searched exhaustively.
# (4) No affine map takes the TO grouping to the RD grouping (faces 14 vs 12; quotient groups); the M1-type map A (cube -> R_4)
#     and the Bain map M (B -> F) each do half of the job.
# (5) Relation to #130: each O piece = 9 of #130's centre cones of the TO; no T piece is a union of #130's cones of the RD.
import itertools, sys
from fractions import Fraction as Fr
from math import gcd

OK = True
def check(name, cond):
    global OK
    OK &= bool(cond)
    print(("  ok   " if cond else "  FAIL ") + name)

def dot(a, b): return sum(x * y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def mul(c, a): return tuple(c * x for x in a)
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def det3(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
            + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))
def cols(*v): return [[v[j][i] for j in range(3)] for i in range(3)]
def inv3(m):
    d = det3(m)
    c = [[(m[(j + 1) % 3][(i + 1) % 3] * m[(j + 2) % 3][(i + 2) % 3] - m[(j + 1) % 3][(i + 2) % 3] * m[(j + 2) % 3][(i + 1) % 3])
          for j in range(3)] for i in range(3)]
    return [[Fr(c[i][j]) / d for j in range(3)] for i in range(3)]
def mv(m, v): return tuple(sum(m[i][k] * v[k] for k in range(3)) for i in range(3))
def solve3(A, b):
    d = det3(A)
    if d == 0: return None
    out = []
    for k in range(3):
        M = [list(r) for r in A]
        for i in range(3): M[i][k] = b[i]
        out.append(Fr(det3(M)) / d)
    return tuple(out)
def rank(vs):
    D = [list(map(Fr, v)) for v in vs]; r = 0
    for c in range(3):
        p = next((i for i in range(r, len(D)) if D[i][c] != 0), None)
        if p is None: continue
        D[r], D[p] = D[p], D[r]
        for i in range(len(D)):
            if i != r and D[i][c] != 0:
                f = D[i][c] / D[r][c]; D[i] = [x - f * y for x, y in zip(D[i], D[r])]
        r += 1
    return r

class Poly:
    """convex polytope {x : a.x <= b}, exact vertices, facets, edges"""
    def __init__(s, H):
        s.H = H; V = set()
        for (a1, b1), (a2, b2), (a3, b3) in itertools.combinations(H, 3):
            x = solve3([a1, a2, a3], [b1, b2, b3])
            if x is not None and all(dot(a, x) <= b for a, b in H): V.add(x)
        s.V = sorted(V)
        tight = {v: [a for a, b in H if dot(a, v) == b] for v in s.V}
        s.facets = {}
        for a, b in H:
            S = frozenset(v for v in s.V if dot(a, v) == b)
            if len(S) >= 3 and rank([sub(v, next(iter(S))) for v in S]) == 2:
                key = frozenset(S)
                s.facets.setdefault(key, a)
        s.E = [(u, v) for u, v in itertools.combinations(s.V, 2)
               if rank([a for a in tight[u] if a in tight[v]]) == 2]
def sep(P, Q):
    """True iff the interiors of the convex polytopes P, Q are disjoint (separating axis test, exact)"""
    N = list(P.facets.values()) + list(Q.facets.values())
    N += [cross(sub(e[1], e[0]), sub(f[1], f[0])) for e in P.E for f in Q.E]
    for n in N:
        if n == (0, 0, 0): continue
        pa = [dot(n, v) for v in P.V]; qa = [dot(n, v) for v in Q.V]
        if max(pa) <= min(qa) or max(qa) <= min(pa): return True
    return False
def para(P, extra=None):
    """halfspaces of the parallelepiped o + sum t_k e_k (0<=t<=1), optional cut sum t <= c (extra=(c, +1)) or >= c (extra=(c,-1))"""
    o, E = P; Mi = inv3(cols(*E)); H = []
    for k in range(3):
        r = tuple(Mi[k]); off = dot(r, o)
        H += [(mul(-1, r), -off), (r, 1 + off)]
    if extra:
        c, sg = extra; r = tuple(sum(Mi[k][i] for k in range(3)) for i in range(3)); off = dot(r, o)
        H.append((mul(sg, r), sg * (c + off)))
    return H

d = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
RDH = [(s, 2) for s in {tuple(sg * x for x in v) for v in [(1, 1, 0), (1, -1, 0), (1, 0, 1), (1, 0, -1), (0, 1, 1), (0, 1, -1)] for sg in (1, -1)}]
RD = Poly(RDH)
def inF(x): return all(c % 2 == 0 for c in x) and sum(x) % 4 == 0
def inB(x): return len({c % 2 for c in x}) == 1

print("(1) RD = Voronoi cell of F; RD = 8 T-heptahedra; the two T tilings")
check(f"RD: {len(RD.V)} vertices, {len(RD.facets)} faces", len(RD.V) == 14 and len(RD.facets) == 12)
nbr = [q for q in itertools.product(range(-4, 5), repeat=3) if inF(q) and dot(q, q) == 8]
check("the 12 faces bisect 0 and the 12 nearest F points (+-2,+-2,0)..", len(nbr) == 12 and
      all(any(a == mul(Fr(1, 2), q) and b == Fr(dot(q, q), 4) for a, b in RDH) for q in nbr))
R2 = max(dot(v, v) for v in RD.V)
cand = [q for q in itertools.product(range(-8, 9), repeat=3) if inF(q) and q != (0, 0, 0) and dot(q, q) <= 4 * R2]
check(f"every RD vertex is no nearer to any of the {len(cand)} F points with |q|^2 <= 4R^2 = {4 * R2} than to 0 (so RD = Voronoi cell, RD + F tiles)",
      all(2 * dot(v, q) <= dot(q, q) for v in RD.V for q in cand))
pieces = []
for i in range(4):
    E = [d[j] for j in range(4) if j != i]
    lo = Poly(para(((0, 0, 0), E), (Fr(3, 2), 1))); hi = Poly(para(((0, 0, 0), E), (Fr(3, 2), -1)))
    pieces += [(f"R{i+1} half at corner 0", lo, d[i]), (f"R{i+1} half at corner -d{i+1}", hi, d[i])]
    check(f"R{i+1}: edges d_j (j != {i+1}) pairwise cos -1/3, far corner -d{i+1}, |det| = 4; halves 10 vertices, faces 3+3+1",
          all(dot(E[a], E[b]) == -1 for a, b in ((0, 1), (0, 2), (1, 2))) and add(add(E[0], E[1]), E[2]) == mul(-1, d[i])
          and abs(det3(cols(*E))) == 4 and len(lo.V) == 10 and len(hi.V) == 10 and len(lo.facets) == 7 and len(hi.facets) == 7)
check("all 8 halves inside RD", all(all(dot(a, v) <= b for a, b in RDH for v in P.V) for _, P, _ in pieces))
check("the 8 halves have pairwise disjoint interiors (exact separating planes, 28 pairs)",
      all(sep(P, Q) for (_, P, _), (_, Q, _) in itertools.combinations(pieces, 2)))
print("  volumes: each half = |det|/2 = 2, eight = 16 = vol RD (cube [-1,1]^3 8 + six square pyramids 6 x 4/3)")
for nm, P, n in pieces:
    print(f"    {nm}: hexagon normal {n}; vertices {[tuple(str(c) for c in v) for v in P.V]}")
# congruence with the study's T piece: Gram of a_k = (2/3)(X_k - O) for the regular tetrahedron of edge 3 (circumradius^2 27/8)
Ga = [[Fr(3, 2) if a == b else Fr(-1, 2) for b in range(3)] for a in range(3)]
Gd = [[dot(d[a], d[b]) for b in range(1, 4)] for a in range(1, 4)]
check("Gram(d2,d3,d4) = 2 Gram(study T hull edges): R_i = sqrt2 x the study's T hull, halves = sqrt2 x T (similar, as for O on 30 Dec)",
      all(Gd[a][b] == 2 * Ga[a][b] for a in range(3) for b in range(3)))
check("the RD refinement uses hexagon normals d1, d2, d3, d4 (4 directions)", len({n for _, _, n in pieces}) == 4)
# native T tiling: R_4 + B, each cut by sum t = 3/2 (normal d4): one hexagon direction. Is any translate RD + c a union of its pieces?
E4 = [d[0], d[1], d[2]]
lo4 = Poly(para(((0, 0, 0), E4), (Fr(3, 2), 1))); hi4 = Poly(para(((0, 0, 0), E4), (Fr(3, 2), -1)))
def lattice_pieces(base, gens, rng):
    out = []
    for k in itertools.product(range(-rng, rng + 1), repeat=3):
        p = add(add(mul(k[0], gens[0]), mul(k[1], gens[1])), mul(k[2], gens[2]))
        for P in base: out.append([add(v, p) for v in P.V])
    return out
def union_test(base, gens, rng, vol_piece):
    """all translates c (mod the lattice) with an RD vertex at a piece vertex; return those where RD + c = union of pieces"""
    Mi = inv3(cols(*gens))
    def red(c):
        t = mv(Mi, c); t = tuple(x - (x.numerator // x.denominator) for x in t)
        return tuple(sum(t[k] * gens[k][i] for k in range(3)) for i in range(3))
    cs = {red(sub(w, r)) for P in base for w in P.V for r in RD.V}
    allp = lattice_pieces(base, gens, rng); hits = []
    for c in cs:
        n = sum(1 for V in allp if all(dot(a, v) <= b + dot(a, c) for a, b in RDH for v in V))
        if n * vol_piece == 16: hits.append(c)
    return len(cs), hits
nc, hits = union_test([lo4, hi4], E4, 7, 2)   # |t_k| <= 7.2/sqrt2 < 6 for every point of RD + c: range 7 covers all
check(f"native T tiling (R_4 + B, hexagons all normal to d4): of {nc} candidate translates RD + c, none is a union of pieces", hits == [])
Fgen = [(2, 2, 0), (2, 0, 2), (0, 2, 2)]
ncF, hitsF = union_test([P for _, P, _ in pieces], Fgen, 2, 2)
check(f"CONTROL: the RD refinement over F passes the same test ({ncF} candidates, hit at 0)", (0, 0, 0) in hitsF)

print("(2) the T hull and the reciprocal lattice")
check("B = Z-span(d1,d2,d3) equals 2Z^3 u (2Z^3+(1,1,1)): generators each way",
      all(inB(x) for x in d) and all(all(c.denominator == 1 for c in mv(inv3(cols(*E4)), g)) for g in [(2, 0, 0), (0, 2, 0), (0, 0, 2), (1, 1, 1)]))
check("R_4 is a primitive cell of B (edges a basis of B, volume 4 = covolume of B)", abs(det3(cols(*E4))) == 4)
Fm = cols(*Fgen)
dual = [tuple(4 * x for x in r) for r in [tuple(row) for row in inv3(Fm)]]   # rows of F^-1 = dual basis vectors; times 4
T = [mv(inv3(cols(*E4)), v) for v in dual]
check(f"4 F* has basis {[tuple(int(c) for c in v) for v in dual]}; in the basis d1,d2,d3 an integer matrix of det +-1, so 4 F* = B (and F = 4 B*)",
      all(c.denominator == 1 for v in T for c in v) and abs(det3([list(v) for v in T])) == 1)
def snf_divisors(m):
    m = [[int(x) for x in r] for r in m]
    g1 = 0
    for r in m:
        for x in r: g1 = gcd(g1, x)
    g2 = 0
    for (a, b), (c, e) in itertools.product(itertools.combinations(range(3), 2), repeat=2):
        g2 = gcd(g2, m[a][c] * m[b][e] - m[a][e] * m[b][c])
    D = abs(det3(m)); return (g1, g2 // g1, D // g2)
inv_ZB = snf_divisors(cols(*E4))
FinB = [mv(inv3(cols(*E4)), f) for f in Fgen]
inv_BF = snf_divisors([list(v) for v in FinB])
check(f"Z^3/B invariant factors {inv_ZB} = (Z/2)^2; B/F invariant factors {inv_BF} = Z/4; F in B index 4", inv_ZB == (1, 2, 2) and inv_BF == (1, 1, 4))
check("(1,1,1) has order 4 in B/F: (2,2,2) not in F, (4,4,4) in F", not inF((2, 2, 2)) and inF((4, 4, 4)))
minF = sum(1 for q in itertools.product(range(-3, 4), repeat=3) if inF(q) and dot(q, q) == 8)
check(f"Z^3 is no multiple of B* = F/4 (shortest vectors: 6 in Z^3, {minF} in F)", minF == 12)

print("(3) one form, and C, I, D")
TO = Poly([(s, Fr(3, 2)) for s in itertools.product((1, -1), repeat=3)] + [(e, 1) for e in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]])
check(f"TO (30 Dec): {len(TO.V)} vertices, {len(TO.facets)} faces; Voronoi cell of L = B (30 Dec (3)); 8 unit half cubes (hull lattice Z^3)",
      len(TO.V) == 24 and len(TO.facets) == 14)
print("  ONE FORM (exact, this frame): Z^3 > B > F, each of index 4.")
print("    O: hull (cube) = primitive cell of Z^3 (sc); 8 O pieces = TO = Voronoi cell of B (bcc).")
print("    T: hull (R_4)  = primitive cell of B (bcc);  8 T pieces = RD = Voronoi cell of F (fcc).")
print("    The bcc lattice B is the Voronoi lattice of O and the hull lattice of T. Duality: B = 4F*, F = 4B*; no such relation Z^3 ~ B*.")
# Q(sqrt5) arithmetic
class Q5:
    __slots__ = ("a", "b")
    def __init__(s, a, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): return s + (-(o if isinstance(o, Q5) else Q5(o)))
    def __rsub__(s, o): return Q5(o) - s
    def __mul__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __truediv__(s, o):
        o = o if isinstance(o, Q5) else Q5(o); n = o.a * o.a - 5 * o.b * o.b
        return s * Q5(o.a / n, -o.b / n)
    def __eq__(s, o): o = o if isinstance(o, Q5) else Q5(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        if s.b == 0: return (s.a > 0) - (s.a < 0)
        if s.a == 0: return (s.b > 0) - (s.b < 0)
        if (s.a > 0) == (s.b > 0): return 1 if s.a > 0 else -1
        big = s.a * s.a > 5 * s.b * s.b
        return ((1 if s.a > 0 else -1) if big else (1 if s.b > 0 else -1))
    def __repr__(s): return f"{s.a}+{s.b}r5" if s.b else f"{s.a}"
phi = Q5(Fr(1, 2), Fr(1, 2)); iphi = phi - 1
def qdot(u, v): return sum((x * y for x, y in zip(u, v)), Q5(0))
def qsub(u, v): return tuple(x - y for x, y in zip(u, v))
def qcross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def Qv(*x): return tuple(c if isinstance(c, Q5) else Q5(c) for c in x)
dod = [Qv(*v) for v in itertools.product((1, -1), repeat=3)]
for s1, s2 in itertools.product((1, -1), repeat=2):
    for cyc in range(3):
        v = [Q5(0), s1 * iphi, s2 * phi]; v = v[3 - cyc:] + v[:3 - cyc]; dod.append(tuple(v))
nrm = (Q5(0), phi, Q5(1))
mx = None
for v in dod:
    t = qdot(v, nrm)
    if mx is None or (t - mx).sign() > 0: mx = t
face = [v for v in dod if qdot(v, nrm) == mx]
fc = tuple(sum((v[i] for v in face), Q5(0)) / 5 for i in range(3))
e2 = None
for u, v in itertools.combinations(dod, 2):
    t = qdot(qsub(u, v), qsub(u, v))
    if e2 is None or (t - e2).sign() < 0: e2 = t
u0 = face[0]; u1 = next(v for v in face if v != u0 and qdot(qsub(u0, v), qsub(u0, v)) == e2)
cones = {"T": [Qv(1, 1, 1), Qv(1, -1, -1), Qv(-1, 1, -1)], "O": [Qv(1, 0, 0), Qv(0, 1, 0), Qv(0, 0, 1)],
         "C": [Qv(1, 0, 0), Qv(1, 1, 1), Qv(1, 1, -1)], "I": [(Q5(0), Q5(1), phi), (Q5(0), Q5(-1), phi), (phi, Q5(0), Q5(1))],
         "D": [fc, u0, u1]}
check(f"dodecahedron face found exactly: {len(face)} vertices, edge^2 {e2}", len(face) == 5)
def gram(V): return [[qdot(a, b) for b in V] for a in V]
def equiv(G1, G2):
    for p in itertools.permutations(range(3)):
        for s in itertools.product((1, -1), repeat=3):
            if all(G1[i][j] == s[i] * s[j] * G2[p[i]][p[j]] for i in range(3) for j in range(3)): return True
    return False
def qdet(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
            + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))
def qsolve(G, g):
    D = qdet(G); out = []
    for k in range(3):
        M = [list(r) for r in G]
        for i in range(3): M[i][k] = g[i]
        out.append(qdet(M) / D)
    return out
for nm, V in cones.items():
    G = gram(V); offs = {G[0][1], G[0][2], G[1][2]}; S = set(offs) | {-x for x in offs}; diag = {G[0][0], G[1][1], G[2][2]}
    sols = []; vor = 0
    for g in itertools.product(S, repeat=3):
        x = qsolve(G, list(g)); n4 = sum((x[i] * g[i] for i in range(3)), Q5(0))
        if n4 not in diag: continue
        G4 = [[G[i][j] for j in range(3)] + [g[i]] for i in range(3)] + [list(g) + [n4]]
        if all(equiv([[G4[a][b] for b in tr] for a in tr], G) for tr in [(0, 1, 3), (0, 2, 3), (1, 2, 3)]):
            v4 = tuple(sum((x[k] * V[k][i] for k in range(3)), Q5(0)) for i in range(3)); W = list(V) + [v4]
            good = True
            for i, j in itertools.combinations(range(4), 2):
                n = qcross(W[i], W[j]); t = (Q5(0), Q5(0), Q5(0))
                for k in range(4):
                    if k not in (i, j):
                        sg = qdot(n, W[k]).sign(); t = tuple(a + sg * b for a, b in zip(t, W[k]))
                if any(c != 0 for c in qcross(n, t)): good = False
            sols.append(g); vor += good
    hull = "cube" if nm == "O" else ("109.47 rhombohedron" if nm == "T" else "parallelepiped")
    print(f"  {nm}: hull Gram diag {sorted(map(repr, diag))}, off {sorted(map(repr, offs))}: fourth vectors with all four triples "
          f"congruent to the hull: {len(sols)}; of those, zonotope = Euclidean Voronoi cell: {vor}")
    if nm == "T": check("T: such 4-vector zonotopes exist and are Voronoi cells (the RD)", len(sols) > 0 and vor == len(sols))
    if nm == "O": check("O: none (four pairwise orthogonal vectors in R^3 impossible); O uses the corner route instead", len(sols) == 0)
    if nm in "CID": check(f"{nm}: no 4-vector zonotope of congruent hulls is a Voronoi cell", vor == 0)
print("  corner route (8 pieces round their common kept corner, as O -> TO): the body of a Platonic parent; T gives 4 (truncated")
print("  tetrahedron, not a parallelohedron); C, I, D bodies are pitted (CORRECTION 30 Nov), non-convex, so no Voronoi cell.")

print("(4) one affine map from the O grouping to the T grouping?")
check("TO has 14 faces, RD 12: no affine map takes the TO (or its tiling) to the RD (or its tiling)", len(TO.facets) == 14 and len(RD.facets) == 12)
check("no linear map takes (Z^3, B) onto (B, F): the quotients (Z/2)^2 and Z/4 differ", inv_ZB != inv_BF)
A = cols(*E4)   # e_k -> d_k: unit cube -> R_4, Z^3 -> B
Q = Poly([((-1, 0, 0), 0), ((0, -1, 0), 0), ((0, 0, -1), 0), ((1, 0, 0), 1), ((0, 1, 0), 1), ((0, 0, 1), 1), ((1, 1, 1), Fr(3, 2))])
check("A (e_k -> d_k) maps Q onto the half of R_4 at corner 0 (a T piece) and Z^3 onto B", sorted(mv(A, v) for v in Q.V) == lo4.V)
def edges2(V, E): return sorted(dot(sub(mv(A, u), mv(A, v)), sub(mv(A, u), mv(A, v))) for u, v in E)
ref = edges2(Q.V, Q.E); cong = []
for s in itertools.product((1, -1), repeat=3):
    Vs = [tuple(si * x for si, x in zip(s, v)) for v in Q.V]; Es = [(tuple(si * x for si, x in zip(s, u)), tuple(si * x for si, x in zip(s, v))) for u, v in Q.E]
    if edges2(Vs, Es) == ref: cong.append(s)
check(f"of the 8 TO pieces s.Q, A sends only s = {cong} to T pieces (edge lengths); the other 6 go to other halves of R-shapes",
      sorted(cong) == [(-1, -1, -1), (1, 1, 1)])
check("A(B) contains A(1,1,1) = d1+d2+d3 = (1,1,-1), not in F: A does not take the bcc Voronoi lattice of O to F",
      not inF(mv(A, (1, 1, 1))))
M = [[1, 1, 0], [1, -1, 0], [0, 0, 2]]
MtM = [[sum(M[k][i] * M[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
check("Bain map M = [[1,1,0],[1,-1,0],[0,0,2]]: M^T M = diag(2,2,4), so M = sqrt2 x (orthogonal) x stretch sqrt2 along z (c/a 1 -> sqrt2)",
      MtM == [[2, 0, 0], [0, 2, 0], [0, 0, 4]])
check("M(B) = F (images of d1,d2,d3 in F, |det M| x covol B = 4 x 4 = 16 = covol F)", all(inF(mv(M, v)) for v in E4) and abs(det3(M)) == 4)
check("M(Z^3) is not B (M(1,0,0) = (1,1,0)); M(TO) still has 14 faces, not the RD", not inB(mv(M, (1, 0, 0))))

print("(5) against #130's centre cones")
hexv = [v for v in TO.V if all(c >= 0 for c in v) and sum(v) == Fr(3, 2)]
hc = (Fr(1, 2),) * 3
def ang_order(V, c):
    out = [V[0]]
    while len(out) < len(V):
        nxt = [v for v in V if v not in out and dot(sub(v, out[-1]), sub(v, out[-1])) == Fr(1, 2)]
        out.append(nxt[0] if len(out) == 1 else next(v for v in nxt if v != out[-2]))
    return out
hv = ang_order(hexv, hc)
C9 = [((0, 0, 0), hc, hv[k], hv[(k + 1) % 6]) for k in range(6)]
for ax in range(3):
    e = [0, 0, 0]; e[ax] = 1; a = list(e); b = list(e); a[(ax + 1) % 3] = Fr(1, 2); b[(ax + 2) % 3] = Fr(1, 2)
    C9.append(((0, 0, 0), tuple(e), tuple(a), tuple(b)))
vols = [abs(Fr(det3(cols(sub(t[1], t[0]), sub(t[2], t[0]), sub(t[3], t[0]))))) / 6 for t in C9]
def tet(t):
    c = mul(Fr(1, 4), add(add(t[0], t[1]), add(t[2], t[3]))); H = []
    for k in range(4):
        p = [t[j] for j in range(4) if j != k]; n = cross(sub(p[1], p[0]), sub(p[2], p[0]))
        if dot(n, sub(c, p[0])) > 0: n = mul(-1, n)
        H.append((n, dot(n, p[0])))
    return Poly(H)
P9 = [tet(t) for t in C9]
check("the octant's 9 TO cones (6 over the hexagon, 3 over square quarters, faces split at their centres as in #130) lie in Q,"
      " are interior-disjoint, and have total volume 1/2 = vol Q: each O piece = 9 of #130's cones",
      all(all(dot(a, v) <= b for a, b in Q.H for v in t) for t in C9) and all(sep(p, q) for p, q in itertools.combinations(P9, 2)) and sum(vols) == Fr(1, 2))
check("each T piece of the RD has its hexagon on a plane missing the centre 0, with centre -d_i/2 inside the open RD:"
      " no T piece is a union of #130's centre cones", all(all(dot(a, mul(Fr(-1, 2), di)) < b for a, b in RDH) for di in d))
print("FINAL ok" if OK else "FINAL FAIL")
