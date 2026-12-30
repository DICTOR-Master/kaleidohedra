# Generator for the third Lean pass of "From Cube to C60" (Prop. 5 corner route, Theorem 3).
# Exact arithmetic in Q(sqrt5) (pairs of Fractions). Emits Lean data and reports the certificates.
# Run: python3 gen_t3.py  (prints a report; writes the Lean data files given on the command line)
import itertools, sys
from fractions import Fraction as Fr

class Q5:
    __slots__ = ("a", "b")
    def __init__(s, a, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = c5(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): return s + (-c5(o))
    def __rsub__(s, o): return c5(o) - s
    def __mul__(s, o): o = c5(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s):
        n = s.a * s.a - 5 * s.b * s.b; return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * c5(o).inv()
    def __rtruediv__(s, o): return c5(o) * s.inv()
    def __eq__(s, o): o = c5(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if a == 0 and b == 0: return 0
        if a >= 0 and b >= 0: return 1
        if a <= 0 and b <= 0: return -1
        if a > 0: return 1 if a * a > 5 * b * b else -1
        return 1 if 5 * b * b > a * a else -1
    def __float__(s): return float(s.a) + float(s.b) * 5 ** 0.5
    def lean(s): return "⟨%s, %s⟩" % (fq(s.a), fq(s.b))
    def __repr__(s): return "(%s+%s√5)" % (s.a, s.b)
def c5(x): return x if isinstance(x, Q5) else Q5(x)
def fq(x):
    x = Fr(x)
    return str(x.numerator) if x.denominator == 1 else "%d/%d" % (x.numerator, x.denominator)

def V(*xs): return tuple(c5(x) for x in xs)
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def mul(k, u): return tuple(c5(k) * a for a in u)
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(cross(a, b), c)
def vlean(u): return "⟨%s, %s, %s⟩" % tuple(x.lean() for x in u)
def mean(P): 
    s = (Q5(0), Q5(0), Q5(0))
    for p in P: s = add(s, p)
    return mul(Fr(1, len(P)), s)
def matvec(M, v): return tuple(dot(r, v) for r in M)
def matmul(A, B): return tuple(tuple(sum((A[i][k] * B[k][j] for k in range(3)), Q5(0)) for j in range(3)) for i in range(3))
def transpose(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))
def ID(): return tuple(tuple(Q5(1 if i == j else 0) for j in range(3)) for i in range(3))
def cols(a, b, c): return transpose((a, b, c))   # matrix with columns a, b, c
def inv3(M):
    a, b, c = M; d = det3(a, b, c)
    # rows of inverse: (b x c, c x a, a x b) are columns of adj^T ... compute via cofactors
    C0, C1, C2 = cross(b, c), cross(c, a), cross(a, b)   # M^-1 = [C0 C1 C2] / d  (columns)  when M has rows a,b,c
    return cols(mul(1 / d, C0), mul(1 / d, C1), mul(1 / d, C2))

PHI = Q5(Fr(1, 2), Fr(1, 2)); IPHI = Q5(Fr(-1, 2), Fr(1, 2))
def cyc(p): a, b, c = p; return [(a, b, c), (b, c, a), (c, a, b)]
def signs(p):
    out = []
    for s in itertools.product([1, -1], repeat=3):
        q = tuple(x * k for x, k in zip(p, s))
        if q not in out: out.append(q)
    return out
def d2(u, v): w = sub(u, v); return dot(w, w)

def order_face(F, axis):
    # cyclic order round axis (exact: sort by angle using a reference frame, float is enough to ORDER; check adjacency exactly)
    import math
    c = mean(F); e1 = sub(F[0], c); e2 = cross(axis, e1)
    def ang(p):
        d = sub(p, c); return math.atan2(float(dot(d, e2)), float(dot(d, e1)))
    return sorted(F, key=ang)

def solid(kind):
    if kind == "D":
        P = signs(V(1, 1, 1)) + [q for p in signs(V(0, PHI, IPHI)) for q in cyc(p)]
        axes = [q for p in signs(V(0, 1, PHI)) for q in cyc(p)]
        faces = []
        for X in axes:
            m = max((dot(X, v) for v in P), key=float)
            F = [v for v in P if dot(X, v) == m]; assert len(F) == 5
            faces.append(order_face(F, X))
        return P, faces
    if kind == "C":
        P = signs(V(1, 1, 1))
        axes = [V(1, 0, 0), V(-1, 0, 0), V(0, 1, 0), V(0, -1, 0), V(0, 0, 1), V(0, 0, -1)]
        faces = [order_face([v for v in P if dot(X, v) == 1], X) for X in axes]
        return P, faces
    if kind == "I":
        P = [q for p in signs(V(0, 1, PHI)) for q in cyc(p)]
        m = min((d2(a, b) for a, b in itertools.combinations(P, 2)), key=float)
        faces = []
        for f in itertools.combinations(range(12), 3):
            if all(d2(P[i], P[j]) == m for i, j in itertools.combinations(f, 2)):
                F = [P[i] for i in f]; ax = mean(F)
                if det3(*F).sign() < 0: F = [F[0], F[2], F[1]]
                faces.append(F)
        assert len(faces) == 20
        return P, faces

def tets(kind):
    P, faces = solid(kind)
    if kind == "I":
        return P, faces, [((f,), tuple(F)) for f, F in enumerate(faces)]
    T = []
    for f, F in enumerate(faces):
        c = mean(F); k = len(F)
        for e in range(k): T.append(((f, e), (c, F[e], F[(e + 1) % k])))
    return P, faces, T

def gram(t): return tuple(tuple(dot(t[i], t[j]) for j in range(3)) for i in range(3))

# ---------- piece coordinates ----------
def coords(t, x):
    """(a,b,c) with x = aA + bB + cC"""
    L = cols(*t); N = inv3(L); return matvec(N, x)
def in_piece(t, x):
    a, b, c = coords(t, x)
    return all(s.sign() >= 0 for s in (a, b, c, Fr(2, 3) - a, Fr(2, 3) - b, Fr(2, 3) - c, 1 - a - b - c))
def violated(t, x):
    """certificate: (k, n) with the dual vector n of the violated constraint"""
    L = cols(*t); N = inv3(L)   # rows of N are dual vectors nA, nB, nC
    nA, nB, nC = N
    a, b, c = matvec(N, x)
    for k, (n, val, ok) in enumerate([(nA, a, a.sign() >= 0), (nB, b, b.sign() >= 0), (nC, c, c.sign() >= 0),
                                       (nA, a, (Fr(2, 3) - a).sign() >= 0), (nB, b, (Fr(2, 3) - b).sign() >= 0),
                                       (nC, c, (Fr(2, 3) - c).sign() >= 0)]):
        if not ok: return k, n
    s = add(add(nA, nB), nC)
    if (1 - a - b - c).sign() < 0: return 6, s
    return None

# ---------- reflections ----------
def refl_matrix(n):
    nn = dot(n, n)
    return tuple(tuple((Q5(1) if i == j else Q5(0)) - 2 * n[i] * n[j] / nn for j in range(3)) for i in range(3))

def find_index(T, trip):
    """index j and slot permutation sigma with trip[s] = T[j][sigma(s)]... we need r * L_j = L_{j'} P_sigma,
    i.e. column s of r L_j (= r * T[j][s]) equals column sigma(s) of L_{j'} (= T[j'][sigma(s)])."""
    for j2, (_, t2) in enumerate(T):
        for sg in itertools.permutations(range(3)):
            if all(trip[s] == t2[sg[s]] for s in range(3)): return j2, sg
    return None

def report(kind):
    P, faces, T = tets(kind)
    n = len(T)
    G = gram(T[0][1])
    out = {"kind": kind, "P": P, "faces": faces, "T": T, "G": G}
    assert all(gram(t) == G for _, t in T), "gram"
    assert all(det3(*t).sign() != 0 for _, t in T)
    print(f"== {kind}: {n} tets; Gram {G}; det G = {det3(*G)}")
    return out

if __name__ == "__main__":
    for k in "CID": report(k)

QC = [V(0,0,0), V(1,0,0), V(0,1,0), V(0,0,1), V(1,Fr(1,2),0), V(1,0,Fr(1,2)), V(Fr(1,2),1,0), V(0,1,Fr(1,2)), V(Fr(1,2),0,1), V(0,Fr(1,2),1)]
def gform(G, x): return sum((x[i] * x[j] * G[i][j] for i in range(3) for j in range(3)), Q5(0))

def analyse(kind):
    R = report(kind); T = R["T"]; G = R["G"]; n = len(T)
    t0 = T[0][1]
    # ---- Prop 5 midpoint ----
    if kind in "DC":
        k = 5 if kind == "D" else 4
        j1 = 0; j2 = 2   # tets (f=0,e=0), (f=0,e=2)
        p = add(mul(Fr(2,3), T[j1][1][0]), mul(Fr(1,3), T[j1][1][1]))
        q = add(mul(Fr(2,3), T[j2][1][0]), mul(Fr(1,3), T[j2][1][1]))
        pc = ((j1, (Fr(2,3), Fr(1,3), Fr(0))), (j2, (Fr(2,3), Fr(1,3), Fr(0))))
    else:
        X0, X1, X2 = t0
        P = R["P"]; m2 = d2(X0, X1)
        nbX0 = [Y for Y in P if d2(X0, Y) == m2]
        Y = next(Y for Y in nbX0 if d2(Y, X1) != m2 and Y != X1)   # neighbour of X0 not adjacent to X1
        # face containing X0 and Y
        j2 = next(j for j, (_, t) in enumerate(T) if X0 in t and Y in t)
        t2 = T[j2][1]; cc = [Fr(2,3) if t2[s] == X0 else (Fr(1,3) if t2[s] == Y else Fr(0)) for s in range(3)]
        p = add(mul(Fr(2,3), X0), mul(Fr(1,3), X1)); q = add(mul(Fr(2,3), X0), mul(Fr(1,3), Y))
        pc = ((0, (Fr(2,3), Fr(1,3), Fr(0))), (j2, tuple(cc)))
    m = mul(Fr(1,2), add(p, q))
    certs = [violated(t, m) for _, t in T]
    assert all(c is not None for c in certs), "midpoint in body"
    R["mid"] = (p, q, m, pc, certs)
    print(f"  Prop5: midpoint {m} outside all {n} pieces; constraint kinds used {sorted(set(c[0] for c in certs))}")
    # ---- reflections ----
    if kind in "DC":
        C, v, w = t0; mvw = mul(Fr(1,2), add(v, w))
        normals = [cross(C, v), cross(C, mvw), cross(v, w)]
    else:
        X0, X1, X2 = t0; cen = mean(t0); m01 = mul(Fr(1,2), add(X0, X1))
        normals = [cross(X0, X1), cross(X0, cen), cross(m01, cen)]
    refl = [refl_matrix(nv) for nv in normals]
    for r in refl: assert matmul(transpose(r), r) == ID() and transpose(r) == r
    act = []
    for r in refl:
        row = []
        for j, (_, t) in enumerate(T):
            res = find_index(T, tuple(matvec(r, x) for x in t)); assert res is not None, "refl action"
            row.append(res)
        act.append(row)
    R["refl"] = refl; R["act"] = act
    # ---- BFS words ----
    from collections import deque
    start = (0, (0, 1, 2)); seen = {start: []}; dq = deque([start])
    while dq:
        st = dq.popleft(); j, sg = st
        for i in range(3):
            j2, s2 = act[i][j]
            nsg = tuple(s2[sg[x]] for x in range(3))
            ns = (j2, nsg)
            if ns not in seen: seen[ns] = [i] + seen[st]; dq.append(ns)
    words = []
    for j in range(n):
        best = min((w for (jj, sg), w in seen.items() if jj == j), key=len); words.append(best)
    aut = [pi for pi in itertools.permutations(range(3)) if all(G[pi[i]][pi[j]] == G[i][j] for i in range(3) for j in range(3))]
    autw = [seen[(0, pi)] for pi in aut]
    R["words"] = words; R["aut"] = aut; R["autw"] = autw
    print(f"  group: {len(seen)} states reached (|group| = {len(seen)}); max word length {max(len(w) for w in words)}; Aut(G) = {aut}")
    # ---- antipodes ----
    anti = [find_index(T, tuple(mul(-1, x) for x in t)) for _, t in T]
    assert all(a is not None for a in anti); R["anti"] = anti
    # ---- t' vectors ----
    L0 = cols(*t0); N0 = inv3(L0)
    tp = [matvec(N0, add(add(t[0], t[1]), t[2])) for _, t in T]
    R["tp"] = tp
    rows = [[x.a for x in u] + [x.b for x in u] for u in tp]
    # rank and 6 independent indices
    def rank(rs):
        M = [list(r) for r in rs]; rk = 0; cols_ = len(M[0]) if M else 0
        for c in range(cols_):
            piv = next((i for i in range(rk, len(M)) if M[i][c] != 0), None)
            if piv is None: continue
            M[rk], M[piv] = M[piv], M[rk]
            for i in range(len(M)):
                if i != rk and M[i][c] != 0:
                    f = M[i][c] / M[rk][c]; M[i] = [a - f * b for a, b in zip(M[i], M[rk])]
            rk += 1
        return rk
    rk = rank(rows); print(f"  t' module rank over Q: {rk}")
    R["rank"] = rk
    if rk == 6:
        idx = []
        for j in range(n):
            if rank([rows[i] for i in idx + [j]]) == len(idx) + 1: idx.append(j)
            if len(idx) == 6: break
        R["idx6"] = idx
        # W with W * (columns c_j) = I : the 6x6 matrix A with A[r][c] = rows[idx[c]][r]; n = A^-1 (A n)
        A = [[rows[idx[c]][r] for c in range(6)] for r in range(6)]
        # invert A
        M = [A[i][:] + [Fr(1 if i == j else 0) for j in range(6)] for i in range(6)]
        for c in range(6):
            piv = next(i for i in range(c, 6) if M[i][c] != 0); M[c], M[piv] = M[piv], M[c]
            pv = M[c][c]; M[c] = [x / pv for x in M[c]]
            for i in range(6):
                if i != c and M[i][c] != 0:
                    f = M[i][c]; M[i] = [a - f * b for a, b in zip(M[i], M[c])]
        R["Ainv"] = [row[6:] for row in M]
        print(f"  6 independent t' at indices {idx}")
    else:
        # C: small delta' with y, y + delta' in open Q
        cand = []
        for a, b in itertools.product(range(n), repeat=2):
            d = sub(tp[a], tp[b])
            if all(x.b == 0 for x in d) and any(x.a != 0 for x in d):
                cand.append((max(abs(float(x)) for x in d), a, b, d))
        cand.sort(key=lambda z: z[0]); print("  smallest differences t'_a - t'_b:", [(round(c[0],3), c[3]) for c in cand[:4]])
        R["delta"] = cand[0]
    # ---- affine-G analysis on Q corners ----
    gd = [[gform(G, sub(a, b)) for b in QC] for a in QC]
    zc = {}
    for c in range(1, 10):
        q = next((q for q in range(10) if all(gd[c][q2] != gd[0][q] for q2 in range(10))), None)
        zc[c] = q
    print("  z=0 certificate (corner c -> corner q with gd(0,q) not a distance from c):", zc)
    R["zc"] = zc
    E = [1, 2, 3]
    trip = []
    for c1, c2, c3 in itertools.product(range(10), repeat=3):
        cs = (c1, c2, c3)
        if all(gd[0][cs[i]] == gd[0][E[i]] for i in range(3)) and all(gd[cs[i]][cs[j]] == gd[E[i]][E[j]] for i in range(3) for j in range(3)):
            trip.append(cs)
    print("  candidate images of (e0,e1,e2):", trip)
    R["trip"] = trip
    return R

if __name__ == "__main__" and len(sys.argv) > 1 and sys.argv[1] == "analyse":
    for k in "CID": analyse(k)

# ======================= Lean emission =======================
def perm_index(sg): return list(itertools.permutations(range(3))).index(tuple(sg))
NAMES = {"D": ("Fin 12 × Fin 5", 12, 5), "C": ("Fin 6 × Fin 4", 6, 4), "I": ("Fin 20", 20, 1)}
def fin_list(xs): return "![" + ", ".join(str(x) for x in xs) + "]"
def emit(kind):
    R = analyse(kind); T = R["T"]; P = R["P"]; faces = R["faces"]; G = R["G"]
    kap, nf, k = NAMES[kind]; n = len(T)
    vidx = lambda v: P.index(v)
    def kidx(j):  # Lean term for index j of kappa
        return f"({j // k}, {j % k})" if kind != "I" else str(j)
    def table(vals):  # function kappa -> X from list over j
        if kind == "I": return "![" + ", ".join(vals) + "]"
        rows = ["![" + ", ".join(vals[f * k:(f + 1) * k]) + "]" for f in range(nf)]
        return "fun p => (![" + ",\n    ".join(rows) + "] : Fin %d → Fin %d → _) p.1 p.2" % (nf, k)
    L = []
    w = L.append
    w(f"/-- The {len(P)} corners of the solid, exact. -/")
    w(f"def vert5 : Fin {len(P)} → V5 :=\n  ![" + ",\n    ".join("![" + ", ".join(x.lean() for x in v) + "]" for v in P) + "]")
    w(f"/-- The faces, each a cyclic list of corners. -/")
    w(f"def face : Fin {len(faces)} → Fin {len(faces[0])} → Fin {len(P)} :=\n  ![" + ",\n    ".join(fin_list([vidx(v) for v in F]) for F in faces) + "]")
    if kind != "I":
        cs = " ".join("(vert5 (face f %d))" % e for e in range(k))
        expr = "vert5 (face f 0)"
        for e in range(1, k): expr = f"add5 ({expr}) (vert5 (face f {e}))"
        w(f"/-- The face centres. -/\ndef centre5 (f : Fin {nf}) : V5 := smul5 (1 / {k}) ({expr})")
        w(f"/-- The centre tetrahedra `(O; face centre, two adjacent corners)`. -/\ndef tet5 (p : {kap}) : Fin 3 → V5 :=\n  ![centre5 p.1, vert5 (face p.1 p.2), vert5 (face p.1 (p.2 + 1))]")
    else:
        w(f"/-- The centre tetrahedra `(O; the three corners of a face)`. -/\ndef tet5 (f : Fin 20) : Fin 3 → V5 := fun s => vert5 (face f s)")
    def m5(M): return "![" + ", ".join("![" + ", ".join(x.lean() for x in row) + "]" for row in M) + "]"
    w(f"/-- The common Gram matrix of the tetrahedra (in slot order). -/\ndef G5 : M5 := {m5(G)}")
    w(f"/-- Three mirror reflections generating the symmetry group of the solid (walls of a chamber in tetrahedron 0). -/")
    w(f"def r5 : Fin 3 → M5 := ![" + ",\n  ".join(m5(r) for r in R["refl"]) + "]")
    act = R["act"]
    w(f"/-- `r5 i` maps tetrahedron `j` to tetrahedron `actK i j`, slot `s` to slot `app6 (actS i j) s`. -/")
    w(f"def actK : Fin 3 → {kap} → {kap} := ![" + ",\n  ".join("(" + table([kidx(act[i][j][0]) for j in range(n)]) + ")" for i in range(3)) + "]")
    w(f"def actS : Fin 3 → {kap} → Fin 6 := ![" + ",\n  ".join("(" + table([str(perm_index(act[i][j][1])) for j in range(n)]) + ")" for i in range(3)) + "]")
    w(f"/-- A word in the reflections taking tetrahedron 0 to tetrahedron `j`. -/")
    w(f"def words : {kap} → List (Fin 3) := " + table(["[" + ", ".join(map(str, ww)) + "]" for ww in R["words"]]))
    aut = [perm_index(p) for p in R["aut"]]
    w(f"/-- The slot permutations keeping the Gram matrix. -/\ndef autL : List (Fin 6) := [{', '.join(map(str, aut))}]")
    aw = ["[]"] * 6
    for p, ww in zip(aut, R["autw"]): aw[p] = "[" + ", ".join(map(str, ww)) + "]"
    w(f"/-- For each of them, a word in the reflections keeping tetrahedron 0 and permuting its slots so. -/\ndef autW : Fin 6 → List (Fin 3) := ![{', '.join(aw)}]")
    anti = R["anti"]
    w(f"/-- `−tet j` is tetrahedron `anti j` with slots permuted by `antiS j`. -/")
    w(f"def anti : {kap} → {kap} := " + table([kidx(a[0]) for a in anti]))
    w(f"def antiS : {kap} → Fin 6 := " + table([str(perm_index(a[1])) for a in anti]))
    w(f"/-- `t'_j = L₀⁻¹ (A_j + B_j + C_j)`: the partner translation of piece `j` in the frame of piece 0. -/")
    w(f"def tp5 : {kap} → V5 := " + table(["![" + ", ".join(x.lean() for x in v) + "]" for v in R["tp"]]))
    p, q, m, pc, certs = R["mid"]
    (j1, w1), (j2, w2) = pc
    w(f"/-- Prop. 5: two points of the body (on the pieces `{kidx(j1)}`, `{kidx(j2)}`) and their midpoint. -/")
    w(f"def midP : V5 := ![{', '.join(x.lean() for x in p)}]\ndef midQ : V5 := ![{', '.join(x.lean() for x in q)}]\ndef midM : V5 := ![{', '.join(x.lean() for x in m)}]")
    w(f"def midJ1 : {kap} := {kidx(j1)}\ndef midJ2 : {kap} := {kidx(j2)}")
    w(f"def midW1 : Fin 3 → ℚ := ![{', '.join(fq(x) for x in w1)}]\ndef midW2 : Fin 3 → ℚ := ![{', '.join(fq(x) for x in w2)}]")
    w(f"/-- For each piece, the constraint violated by the midpoint and its dual vector. -/")
    w(f"def certK : {kap} → Fin 7 := " + table([str(c[0]) for c in certs]))
    w(f"def certN : {kap} → V5 := " + table(["![" + ", ".join(x.lean() for x in c[1]) + "]" for c in certs]))
    zc = R["zc"]
    w(f"/-- `z = 0` certificate: for each corner `c ≠ 0` of `Q`, a corner `q` whose `G`-distance from `0` is no `G`-distance from `c`. -/")
    w(f"def zq : Fin 10 → Fin 10 := ![0, {', '.join(str(zc[c]) for c in range(1, 10))}]")
    if R["rank"] == 6:
        w(f"/-- Six `t'` vectors independent over ℚ (rank 6), and the inverse of their 6 × 6 rational coordinate matrix. -/")
        w(f"def idx6 : Fin 6 → {kap} := ![{', '.join(kidx(j) for j in R['idx6'])}]")
        w(f"def Ainv : Fin 6 → Fin 6 → ℚ := ![" + ", ".join("![" + ", ".join(fq(x) for x in row) + "]" for row in R["Ainv"]) + "]")
    else:
        _, a, b, d = R["delta"]
        w(f"/-- A short difference `t'_a − t'_b` in the frame of piece 0. -/\ndef dA : {kap} := {kidx(a)}\ndef dB : {kap} := {kidx(b)}")
    return "\n\n".join(L) + "\n"

if __name__ == "__main__" and len(sys.argv) > 2 and sys.argv[1] == "emit":
    out = emit(sys.argv[2])
    open(sys.argv[3], "w").write(out)

def realexpr(q):
    # a + b sqrt5 = (a - b) + 2b phi
    c0, c1 = q.a - q.b, 2 * q.b
    def num(x): 
        s = fq(x); return s if x >= 0 else "(" + s + ")"
    if c1 == 0: return fq(c0) if c0 >= 0 else "-" + fq(-c0)
    ph = "phiG" if c1 == 1 else ("-phiG" if c1 == -1 else f"{num(c1)} * phiG")
    if c0 == 0: return ph
    return f"{ph} - 1" if c0 == -1 and c1 == 1 else (f"1 - phiG" if c0 == 1 and c1 == -1 else f"{fq(c0)} + {ph}")
def emit_real(kind, vname, fname):
    P, faces = solid(kind) if kind != "I" else solid("I")
    if kind == "I":
        _, faces, T = tets("I"); P = solid("I")[0]
    out = [f"def {vname} : Fin {len(P)} → R3 :=\n  ![" + ",\n    ".join("![" + ", ".join(realexpr(x) for x in v) + "]" for v in P) + "]",
           f"def {fname} : Fin {len(faces)} → Fin {len(faces[0])} → Fin {len(P)} :=\n  ![" + ",\n    ".join(fin_list([P.index(v) for v in F]) for F in faces) + "]"]
    return "\n\n".join(out)
if __name__ == "__main__" and len(sys.argv) > 1 and sys.argv[1] == "real":
    for k, vn, fn in [("D", "dodVert", "dodFace"), ("I", "icoVert", "icoFace"), ("C", "cubeVert", "cubeFace")]:
        print(emit_real(k, vn, fn)); print()
