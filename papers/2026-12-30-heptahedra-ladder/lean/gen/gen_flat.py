"""Generate the IsEdgeData certificate of a flat piece (centre cone over one face of a Platonic solid, cut by the
face plane and by the k corner planes square to the corner axes), exact arithmetic in Q(sqrt5).

Usage: python3 gen_flat.py <piece> > Out.lean   (piece in c60, fT, fC, fD)
Faces: 0..k-1 lateral (through O, V_e, V_{e+1}), k..2k-1 corner cuts (at V_e), 2k the face plane.
"""
import sys, itertools
from fractions import Fraction as Fr


RAD = 5


class Q5:
    __slots__ = ("a", "b")

    def __init__(self, a, b=0):
        self.a = Fr(a); self.b = Fr(b)

    def __add__(s, o): o = q(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = q(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return q(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = q(o); return Q5(s.a * o.a + RAD * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def conj(s): return Q5(s.a, -s.b)
    def norm(s): return s.a * s.a - RAD * s.b * s.b
    def __truediv__(s, o):
        o = q(o); n = o.norm(); assert n != 0
        r = s * o.conj(); return Q5(r.a / n, r.b / n)
    def __rtruediv__(s, o): return q(o) / s
    def iszero(s): return s.a == 0 and s.b == 0
    def __eq__(s, o): o = q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if a > 0 and b > 0: return 1
        if a < 0 and b < 0: return -1
        # a and b of opposite signs: compare a^2 and 5 b^2
        if a > 0: return 1 if a * a > RAD * b * b else -1
        return -1 if a * a > RAD * b * b else 1
    def f(s): return float(s.a) + float(s.b) * RAD ** 0.5
    def __repr__(s): return lean(s)


def q(x): return x if isinstance(x, Q5) else Q5(x)


def frac(r):
    r = Fr(r)
    if r.denominator == 1:
        return str(r.numerator) if r.numerator >= 0 else f"({r.numerator})"
    return f"({r.numerator} / {r.denominator})"


def lean(x):
    x = q(x)
    if x.b == 0: return frac(x.a)
    bs = f"√{RAD}" if x.b == 1 else f"{frac(x.b)} * √{RAD}"
    if x.a == 0: return f"({bs})"
    return f"({frac(x.a)} + {bs})"


def vlean(v): return "!₂[" + ", ".join(lean(c) for c in v) + "]"


def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]


def cross(u, v): return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]


def det(u, v, w): return dot(u, cross(v, w))


def solve3(rows, rhs):
    """solve rows * x = rhs (rows: 3 vectors), Cramer"""
    D = det(*rows)
    if D.iszero(): return None
    cols = [[rows[i][j] for i in range(3)] for j in range(3)]
    res = []
    for j in range(3):
        cc = [c[:] for c in cols]
        cc[j] = rhs[:]
        # det of matrix with columns cc
        M = [[cc[jj][i] for jj in range(3)] for i in range(3)]
        res.append(det(*M) / D)
    return res


def solve_comb(target, vecs):
    """target = sum mu_i vecs_i (three vecs): returns mu or None"""
    # columns are vecs: rows of matrix A with A mu = target: A[i][j] = vecs[j][i]
    rows = [[vecs[j][i] for j in range(3)] for i in range(3)]
    return solve3(rows, target)


phi = Q5(Fr(1, 2), Fr(1, 2))
S5 = Q5(0, 1)


def piece(name):
    if name == "c60":
        V = [[Q5(1), phi, Q5(0)], [Q5(0), Q5(1), phi], [phi, Q5(0), Q5(1)]]
        Nf, bf = [Q5(1), Q5(1), Q5(1)], phi + 1
        cc = [phi + Fr(4, 3)] * 3
    elif name == "fT":
        V = [[Q5(1), Q5(1), Q5(1)], [Q5(1), Q5(-1), Q5(-1)], [Q5(-1), Q5(1), Q5(-1)]]
        Nf, bf = [Q5(1), Q5(1), Q5(-1)], Q5(1)
        cc = [Q5(Fr(5, 3))] * 3
    elif name == "fC":
        V = [[Q5(1), Q5(1), Q5(1)], [Q5(-1), Q5(1), Q5(1)], [Q5(-1), Q5(-1), Q5(1)], [Q5(1), Q5(-1), Q5(1)]]
        Nf, bf = [Q5(0), Q5(0), Q5(1)], Q5(1)
        cc = [Q5(Fr(7, 3))] * 4
    elif name == "fC2":
        V = [[Q5(1), Q5(1), Q5(1)], [Q5(-1), Q5(1), Q5(1)], [Q5(-1), Q5(-1), Q5(1)], [Q5(1), Q5(-1), Q5(1)]]
        Nf, bf = [Q5(0), Q5(0), Q5(1)], Q5(1)
        cc = [Q5(1, 1)] * 4
    elif name == "fD2":
        ip = phi - 1
        V = [[Q5(1), Q5(1), Q5(1)], [Q5(0), phi, ip], [Q5(-1), Q5(1), Q5(1)], [-ip, Q5(0), phi], [ip, Q5(0), phi]]
        Nf, bf = [Q5(0), Q5(1), phi], 1 + phi
        cc = [Q5(1, Fr(4, 5))] * 5
    elif name == "fD":
        ip = phi - 1  # 1/phi
        V = [[Q5(1), Q5(1), Q5(1)], [Q5(0), phi, ip], [Q5(-1), Q5(1), Q5(1)], [-ip, Q5(0), phi], [ip, Q5(0), phi]]
        Nf, bf = [Q5(0), Q5(1), phi], 1 + phi
        cc = [Q5(2, Fr(1, 3))] * 5
    else:
        raise SystemExit("unknown piece")
    k = len(V)
    for v in V: assert dot(Nf, v) == bf, (v, dot(Nf, v), bf)
    N, B = [], []
    for e in range(k):
        c = cross(V[e], V[(e + 1) % k])
        s = dot(c, Nf).sign()
        assert s != 0
        n = [-x for x in c] if s > 0 else c
        N.append(n); B.append(Q5(0))
    for e in range(k):
        N.append(V[e]); B.append(cc[e])
    N.append(Nf); B.append(bf)
    return k, N, B


def main():
    global RAD
    name = sys.argv[1]
    if name == "fC2":
        RAD = 2
    p = name
    k, N, B = piece(name)
    F = len(N)
    # vertices
    pts = {}
    for tri in itertools.combinations(range(F), 3):
        x = solve3([N[t] for t in tri], [B[t] for t in tri])
        if x is None: continue
        if all((B[m] - dot(N[m], x)).sign() >= 0 for m in range(F)):
            pts[tuple(x)] = None
    P = [list(t) for t in pts]
    # order: the centre first, then by tight sets
    P.sort(key=lambda x: (not all(c.iszero() for c in x), [m for m in range(F) if (B[m] - dot(N[m], x)).iszero()]))
    nV = len(P)
    S = [[B[m] - dot(N[m], P[v]) for v in range(nV)] for m in range(F)]
    Z = [[S[m][v].iszero() for v in range(nV)] for m in range(F)]
    tight = [[m for m in range(F) if Z[m][v]] for v in range(nV)]
    # edges
    edges = []
    single = {}
    none_ = []
    for i, j in itertools.combinations(range(F), 2):
        common = [v for v in range(nV) if Z[i][v] and Z[j][v]]
        if len(common) >= 3: raise SystemExit(f"faces {i},{j} share {common}")
        if len(common) == 2: edges.append((i, j, common[0], common[1]))
        elif len(common) == 1: single[(i, j)] = common[0]
        else: none_.append((i, j))

    # edge classification: d = -<ni,nj>, X, Y, cos^2 = d^2/(XY)
    def gram(i, j): return dot(N[i], N[j])

    def etype(e):
        i, j = e[0], e[1]
        X, Y, d = gram(i, i), gram(j, j), -gram(i, j)
        c2 = d * d / (X * Y)
        return c2, d.sign()

    types = {}
    for e in edges:
        types.setdefault((etype(e)[0], etype(e)[1]), []).append(e)
    sys.stderr.write(f"{name}: {F} faces, {nV} corners, {len(edges)} edges, {len(single)} single-corner pairs, "
                     f"{len(none_)} disjoint pairs\n")
    for (c2, sg), es in types.items():
        r4 = 4 * c2
        e0 = es[0]
        L2 = sum(((P[e0[2]][t] - P[e0[3]][t]) * (P[e0[2]][t] - P[e0[3]][t]) for t in range(3)), Q5(0))
        sys.stderr.write(f"  type cos^2={lean(c2)} (~{c2.f():.5f}) sign={sg} 4cos^2={lean(r4)} count={len(es)} "
                         f"len^2={lean(L2)} faces={[(e[0], e[1]) for e in es]}\n")
        for e in es:
            L2e = sum(((P[e[2]][t] - P[e[3]][t]) * (P[e[2]][t] - P[e[3]][t]) for t in range(3)), Q5(0))
            assert L2e == L2, "edge lengths differ within a type"
    if len(sys.argv) > 2 and sys.argv[2] == "info":
        for v in range(nV): sys.stderr.write(f"  P{v} = {vlean(P[v])} tight {tight[v]}\n")
        return
    if len(sys.argv) > 2 and sys.argv[2] == "link":
        assert name == "c60"
        out = []
        w = out.append
        ico = [[0, 1, phi], [1, phi, 0], [phi, 0, 1], [0, 1, -phi], [1, -phi, 0], [-phi, 0, 1], [0, -1, phi],
               [-1, phi, 0], [phi, 0, -1], [0, -1, -phi], [-1, -phi, 0], [-phi, 0, -1]]
        Dn = [[1, 1, 1], [1, 1, -1], [1, -1, 1], [1, -1, -1], [-1, 1, 1], [-1, 1, -1], [-1, -1, 1], [-1, -1, -1],
              [0, phi, phi - 1], [phi, phi - 1, 0], [phi - 1, 0, phi], [0, phi, 1 - phi], [phi, 1 - phi, 0],
              [1 - phi, 0, phi], [0, -phi, phi - 1], [-phi, phi - 1, 0], [phi - 1, 0, -phi], [0, -phi, 1 - phi],
              [-phi, 1 - phi, 0], [1 - phi, 0, -phi]]
        extra = [("ico", v, [q(c) for c in ico[v]], phi + Fr(4, 3)) for v in range(12)] + \
                [("D", g, [q(c) for c in Dn[g]], phi + 1) for g in range(20)]
        for kind, idx, n, b in extra:
            best = max(range(nV), key=lambda v: dot(n, P[v]).f())
            done = False
            for c1, c2, c3 in itertools.combinations(tight[best], 3):
                sol_ = solve_comb(n, [N[c1], N[c2], N[c3]])
                if sol_ is None: continue
                if all(m.sign() >= 0 for m in sol_):
                    m1, m2, m3 = sol_
                    U = m1 * B[c1] + m2 * B[c2] + m3 * B[c3]
                    assert (b - U).sign() >= 0, (kind, idx)
                    rhs = "C60Cover.φ + 4 / 3" if kind == "ico" else "C60Cover.φ + 1"
                    vec = "C60Cover.icoV" if kind == "ico" else "C60Cover.D"
                    w(f"lemma c60_link_{kind}_{idx} {{x : R3}} (hx : x ∈ c60Set) :")
                    w(f"    C60Cover.dot ({vec} {idx}) (fun i => x i) ≤ {rhs} := by")
                    w(f"  have ht := sqrt5_sq; have h1 := sqrt5_gt; have h3 := sqrt5_lt")
                    for nm, c in (("fa", c1), ("fb", c2), ("fc", c3)):
                        w(f"  have {nm} : ⟪({vlean(N[c])} : R3), x⟫ ≤ {lean(B[c])} := hx {c}")
                    w(f"  rw [inner3] at fa fb fc")
                    ux = f"{lean(n[0])} * x 0 + {lean(n[1])} * x 1 + {lean(n[2])} * x 2"
                    w(f"  have u := nonneg_of_comb3 (u := {lean(U)} - ({ux}))")
                    w(f"    (a := {lean(m1)}) (b := {lean(m2)}) (c := {lean(m3)}) (by s5sign) (by s5sign) (by s5sign)")
                    w(f"    (sub_nonneg.2 fa) (sub_nonneg.2 fb) (sub_nonneg.2 fc) (by grind)")
                    w(f"  simp only [C60Cover.dot, {vec}, C60Cover.φ, Matrix.cons_val_zero, Matrix.cons_val_one,")
                    w(f"    Matrix.cons_val_two, Matrix.cons_val, Matrix.head_cons, Matrix.tail_cons]")
                    w(f"  linarith\n")
                    done = True
                    break
            assert done, (kind, idx)
        print("\n".join(out))
        return
    # ---- Lean output ----
    out = []
    w = out.append
    pre = p
    w(f"/-! ### `{p}`: faces, corners, edges (generated by `gen_flat.py {name}`, exact in ℚ(√5)) -/\n")
    w(f"/-- Outward normals: faces 0..{k-1} lateral (through the centre and an edge of the face), "
      f"{k}..{2*k-1} corner cuts, {2*k} the face plane. -/")
    w(f"noncomputable def {p}N : Fin {F} → R3 :=\n  ![" + ",\n    ".join(vlean(n) for n in N) + "]\n")
    w(f"noncomputable def {p}B : Fin {F} → ℝ :=\n  ![" + ", ".join(lean(b) for b in B) + "]\n")
    w(f"/-- The piece, as the intersection of its {F} face half-spaces. -/")
    w(f"def {p}Set : Set R3 := sol {p}N {p}B\n")
    w(f"/-- The {nV} corners. -/")
    w(f"noncomputable def {p}P : Fin {nV} → R3 :=\n  ![" + ",\n    ".join(vlean(x) for x in P) + "]\n")
    w(f"/-- The table \"face `m` passes through corner `k`\". -/")
    w(f"def {p}Z : Fin {F} → Fin {nV} → Bool :=\n  ![" + ",\n    ".join(
        "![" + ", ".join("true" if Z[m][v] else "false" for v in range(nV)) + "]" for m in range(F)) + "]\n")
    w(f"/-- The values `b m − ⟪n m, p k⟫`. -/")
    w(f"noncomputable def {p}S : Fin {F} → Fin {nV} → ℝ :=\n  ![" + ",\n    ".join(
        "![" + ", ".join(lean(S[m][v]) for v in range(nV)) + "]" for m in range(F)) + "]\n")
    nE = len(edges)
    # order edges by type key order given in TYPE_ORDER (irrational first), stable
    w(f"/-- The {nE} edges: the two faces of each edge … -/")
    w(f"def {p}Fi : Fin {nE} → Fin {F} := ![" + ", ".join(str(e[0]) for e in edges) + "]")
    w(f"def {p}Fj : Fin {nE} → Fin {F} := ![" + ", ".join(str(e[1]) for e in edges) + "]\n")
    w(f"/-- … and its two corners. -/")
    w(f"def {p}Vk : Fin {nE} → Fin {nV} := ![" + ", ".join(str(e[2]) for e in edges) + "]")
    w(f"def {p}Vl : Fin {nE} → Fin {nV} := ![" + ", ".join(str(e[3]) for e in edges) + "]\n")
    for m in range(F):
        w(f"lemma {p}_slack_{m} (k : Fin {nV}) : {p}B {m} - ⟪{p}N {m}, {p}P k⟫ = {p}S {m} k := by")
        w(f"  have ht := sqrt5_sq")
        w(f"  fin_cases k <;> simp [{p}B, {p}N, {p}P, {p}S, inner3] <;> grind\n")
    w(f"lemma {p}_slack (m : Fin {F}) (k : Fin {nV}) : {p}B m - ⟪{p}N m, {p}P k⟫ = {p}S m k := by")
    w(f"  fin_cases m")
    for m in range(F):
        w(f"  · exact {p}_slack_{m} k")
    w("")
    for m in range(F):
        w(f"lemma {p}S_spec_{m} (k : Fin {nV}) :")
        w(f"    ({p}Z {m} k = true → {p}S {m} k = 0) ∧ ({p}Z {m} k = false → 0 < {p}S {m} k) := by")
        w(f"  have h1 := sqrt5_gt; have h3 := sqrt5_lt")
        w(f"  fin_cases k <;> simp [{p}Z, {p}S] <;> linarith\n")
    w(f"lemma {p}S_spec (m : Fin {F}) (k : Fin {nV}) :")
    w(f"    ({p}Z m k = true → {p}S m k = 0) ∧ ({p}Z m k = false → 0 < {p}S m k) := by")
    w(f"  fin_cases m")
    for m in range(F):
        w(f"  · exact {p}S_spec_{m} k")
    w("")
    w(f"lemma {p}_tight (m : Fin {F}) (k : Fin {nV}) (h : {p}Z m k = true) : ⟪{p}N m, {p}P k⟫ = {p}B m := by")
    w(f"  have h1 := {p}_slack m k\n  have h2 := ({p}S_spec m k).1 h\n  linarith\n")
    w(f"lemma {p}_lt (m : Fin {F}) (k : Fin {nV}) (h : {p}Z m k = false) : ⟪{p}N m, {p}P k⟫ < {p}B m := by")
    w(f"  have h1 := {p}_slack m k\n  have h2 := ({p}S_spec m k).2 h\n  linarith\n")
    w(f"lemma {p}_le (m : Fin {F}) (k : Fin {nV}) : ⟪{p}N m, {p}P k⟫ ≤ {p}B m := by")
    w(f"  cases h : {p}Z m k\n  · exact ({p}_lt m k h).le\n  · exact ({p}_tight m k h).le\n")
    w(f"/-- The statement of `IsEdgeData.cover` for `{p}`. -/")
    w(f"def {p}Cover (x : R3) (i j : Fin {F}) : Prop :=")
    w(f"  (∃ e, ({{i, j}} : Set (Fin {F})) = {{{p}Fi e, {p}Fj e}} ∧")
    w(f"    x ∈ segment ℝ ({p}P ({p}Vk e)) ({p}P ({p}Vl e))) ∨ ∃ k, x = {p}P k\n")
    inds = {}

    def ind(i, j, c):
        key = (i, j, c)
        if key not in inds:
            D = det(N[i], N[j], N[c])
            assert not D.iszero()
            nm = f"{p}_ind_{i}_{j}_{c}"
            inds[key] = nm
            w(f"lemma {nm} (v : R3) (h1 : ⟪{p}N {i}, v⟫ = 0) (h2 : ⟪{p}N {j}, v⟫ = 0)")
            w(f"    (h3 : ⟪{p}N {c}, v⟫ = 0) : v = 0 :=")
            w(f"  ind3 (D := {lean(D)}) (by have ht := sqrt5_sq; simp [{p}N] <;> grind) (by intro h; s5sign) v h1 h2 h3\n")
        return inds[key]

    def tl(m, v): return f"({p}_tight {m} {v} (by decide))"
    def lt_(m, v): return f"({p}_lt {m} {v} (by decide))"

    covers = []
    for i, j in itertools.combinations(range(F), 2):
        hdr = (f"lemma {p}_cover_{i}_{j} {{x : R3}} (hx : x ∈ sol {p}N {p}B) (hi : ⟪{p}N {i}, x⟫ = {p}B {i})\n"
               f"    (hj : ⟪{p}N {j}, x⟫ = {p}B {j}) : {p}Cover x {i} {j} :=")
        found = [t for t, e in enumerate(edges) if (e[0], e[1]) == (i, j)]
        if found:
            t = found[0]; e = edges[t]
            Pv, Qv = e[2], e[3]
            cs = [c for c in range(F) if Z[c][Qv] and not Z[c][Pv] and not det(N[i], N[j], N[c]).iszero()]
            c2s = [c for c in range(F) if Z[c][Pv] and not Z[c][Qv]]
            assert cs and c2s, (i, j)
            c, c2 = cs[0], c2s[0]
            nm = ind(i, j, c)
            w(hdr)
            w(f"  Or.inl ⟨{t}, rfl, mem_segment_of_tight {nm}")
            w(f"    {tl(i, Pv)} {tl(i, Qv)} {tl(j, Pv)}")
            w(f"    {tl(j, Qv)} {tl(c, Qv)} {lt_(c, Pv)}")
            w(f"    {tl(c2, Pv)} {lt_(c2, Qv)} hx hi hj⟩\n")
        elif (i, j) in single:
            v = single[(i, j)]
            others = [m for m in tight[v] if m not in (i, j)]
            done = False
            for c, c2 in itertools.permutations(others, 2):
                if det(N[i], N[j], N[c]).iszero(): continue
                # n_c + mu n_c2 = a n_i + a' n_j  <=>  a n_i + a' n_j - mu n_c2 = n_c
                sol_ = solve_comb(N[c], [N[i], N[j], [-x for x in N[c2]]])
                if sol_ is None: continue
                a, a2, mu = sol_
                if mu.sign() > 0:
                    nm = ind(i, j, c)
                    w(hdr)
                    w(f"  Or.inr ⟨{v}, eq_of_tight {nm}")
                    w(f"    {tl(c, v)} {tl(c2, v)} {tl(i, v)}")
                    w(f"    {tl(j, v)} (μ := {lean(mu)}) (a := {lean(a)}) (a' := {lean(a2)}) (by s5sign)")
                    w(f"    (by have ht := sqrt5_sq; ext t; fin_cases t <;> simp [{p}N] <;> grind) hx hi hj⟩\n")
                    done = True
                    break
            assert done, ("single", i, j)
        else:
            # maximise (n_i + n_j) . x over the corners
            tgt = [N[i][t] + N[j][t] for t in range(3)]
            best = max(range(nV), key=lambda v: dot(tgt, P[v]).f())
            done = False
            for c1, c2, c3 in itertools.combinations(tight[best], 3):
                sol_ = solve_comb(tgt, [N[c1], N[c2], N[c3]])
                if sol_ is None: continue
                if all(m.sign() >= 0 for m in sol_):
                    m1, m2, m3 = sol_
                    lhs = m1 * B[c1] + m2 * B[c2] + m3 * B[c3]
                    assert (B[i] + B[j] - lhs).sign() > 0
                    w(hdr)
                    w(f"  (false_of_comb (i := {i}) (j := {j}) (c₁ := {c1}) (c₂ := {c2}) (c₃ := {c3}) (a := 1) (a' := 1)")
                    w(f"    (μ₁ := {lean(m1)}) (μ₂ := {lean(m2)}) (μ₃ := {lean(m3)}) (by s5sign) (by s5sign) (by s5sign)")
                    w(f"    (by have ht := sqrt5_sq; ext t; fin_cases t <;> simp [{p}N] <;> grind)")
                    w(f"    (by simp [{p}B] <;> s5sign) hx hi hj).elim\n")
                    done = True
                    break
            assert done, ("none", i, j)
        covers.append((i, j))
    for i0 in range(F - 1):
        w(f"lemma {p}_cover_from_{i0} {{x : R3}} (hx : x ∈ sol {p}N {p}B) (j : Fin {F}) (hij : ({i0} : Fin {F}) < j)")
        w(f"    (hi : ⟪{p}N {i0}, x⟫ = {p}B {i0}) (hj : ⟪{p}N j, x⟫ = {p}B j) : {p}Cover x {i0} j := by")
        w(f"  fin_cases j <;> first")
        w(f"    | exact absurd hij (by decide)")
        for (i, j) in covers:
            if i == i0:
                w(f"    | exact {p}_cover_{i}_{j} hx hi hj")
        w("")
    w(f"lemma {p}_cover_lt {{x : R3}} (hx : x ∈ sol {p}N {p}B) : ∀ i j : Fin {F}, i < j →")
    w(f"    ⟪{p}N i, x⟫ = {p}B i → ⟪{p}N j, x⟫ = {p}B j → {p}Cover x i j := by")
    w(f"  intro i j hij hi hj")
    w(f"  fin_cases i")
    for i0 in range(F - 1):
        w(f"  · exact {p}_cover_from_{i0} hx j hij hi hj")
    w(f"  · exact absurd hij (by simp [Fin.lt_iff_val_lt_val]; omega)")
    w("")
    w(f"lemma {p}_cover {{x : R3}} (hx : x ∈ sol {p}N {p}B) (i j : Fin {F}) (hij : i ≠ j)")
    w(f"    (hi : ⟪{p}N i, x⟫ = {p}B i) (hj : ⟪{p}N j, x⟫ = {p}B j) : {p}Cover x i j := by")
    w(f"  rcases lt_or_gt_of_ne hij with h | h")
    w(f"  · exact {p}_cover_lt hx i j h hi hj")
    w(f"  · rcases {p}_cover_lt hx j i h hj hi with ⟨e, he, hseg⟩ | hk")
    w(f"    · exact Or.inl ⟨e, (Set.pair_comm i j).trans he, hseg⟩")
    w(f"    · exact Or.inr hk\n")
    # bounded
    w(f"set_option maxHeartbeats 1000000 in")
    w(f"theorem {p}_bounded : Bornology.IsBounded (sol {p}N {p}B) := by")
    bounds = []
    lines = []
    for r in range(3):
        for sgn in (1, -1):
            tgt = [Q5(sgn if t == r else 0) for t in range(3)]
            best = max(range(nV), key=lambda v: dot(tgt, P[v]).f())
            done = False
            for c1, c2, c3 in itertools.combinations(tight[best], 3):
                sol_ = solve_comb(tgt, [N[c1], N[c2], N[c3]])
                if sol_ is None: continue
                if all(m.sign() >= 0 for m in sol_):
                    m1, m2, m3 = sol_
                    U = m1 * B[c1] + m2 * B[c2] + m3 * B[c3]
                    bounds.append(abs(U.f()))
                    u = f"{lean(U)} - x {r}" if sgn == 1 else f"{lean(U)} + x {r}"
                    lines.append(f"  have u{r}{'p' if sgn == 1 else 'm'} : 0 ≤ {u} :=")
                    lines.append(f"    nonneg_of_comb3 (a := {lean(m1)}) (b := {lean(m2)}) (c := {lean(m3)}) (by s5sign) (by s5sign)")
                    lines.append(f"      (by s5sign) (sub_nonneg.2 f{c1}) (sub_nonneg.2 f{c2}) (sub_nonneg.2 f{c3}) (by grind)")
                    done = True
                    break
            assert done, ("bound", r, sgn)
    C = int(max(bounds)) + 1
    w(f"  refine bounded_of_coords {C} (fun x hx i => ?_)")
    w(f"  have ht := sqrt5_sq")
    w(f"  have h1 := sqrt5_gt")
    w(f"  have h3 := sqrt5_lt")
    for m in range(F):
        w(f"  have f{m} : ⟪({vlean(N[m])} : R3), x⟫ ≤ {lean(B[m])} := hx {m}")
    w(f"  rw [" + ", ".join(["inner3"] * 1) + f"] at " + " ".join(f"f{m}" for m in range(F)))
    for l in lines: w(l)
    w(f"  have key : |x 0| ≤ {C} ∧ |x 1| ≤ {C} ∧ |x 2| ≤ {C} :=")
    w(f"    ⟨abs_le.2 ⟨by linarith, by linarith⟩, abs_le.2 ⟨by linarith, by linarith⟩,")
    w(f"      abs_le.2 ⟨by linarith, by linarith⟩⟩")
    w(f"  fin_cases i")
    w(f"  exacts [key.1, key.2.1, key.2.2]\n")
    w(f"/-- `{p}` is a convex polytope. -/")
    w(f"theorem isPoly_{p} : IsPoly {p}Set := ⟨{p}_bounded, Fin {F}, inferInstance, {p}N, _, rfl⟩\n")
    w(f"/-- Three faces through each corner. -/")
    w(f"def {p}T : Fin {nV} → Fin {F} × Fin {F} × Fin {F} :=")
    w("  ![" + ", ".join(f"({t[0]}, {t[1]}, {t[2]})" for t in tight) + "]\n")
    w(f"lemma {p}T_spec : ∀ k, ({p}T k).1 ≠ ({p}T k).2.1 ∧ ({p}T k).1 ≠ ({p}T k).2.2 ∧")
    w(f"    ({p}T k).2.1 ≠ ({p}T k).2.2 ∧ {p}Z ({p}T k).1 k = true ∧ {p}Z ({p}T k).2.1 k = true ∧")
    w(f"    {p}Z ({p}T k).2.2 k = true := by decide\n")
    w(f"lemma {p}E_ne : ∀ e, {p}Fi e ≠ {p}Fj e := by decide\n")
    w(f"lemma {p}E_inj : ∀ e e', ({{{p}Fi e, {p}Fj e}} : Finset (Fin {F})) = {{{p}Fi e', {p}Fj e'}} → e = e' := by")
    w(f"  decide\n")
    w(f"lemma {p}E_tight : ∀ e, {p}Z ({p}Fi e) ({p}Vk e) = true ∧ {p}Z ({p}Fi e) ({p}Vl e) = true ∧")
    w(f"    {p}Z ({p}Fj e) ({p}Vk e) = true ∧ {p}Z ({p}Fj e) ({p}Vl e) = true := by decide\n")
    w(f"lemma {p}E_other : ∀ e m, m ≠ {p}Fi e → m ≠ {p}Fj e →")
    w(f"    {p}Z m ({p}Vk e) = false ∨ {p}Z m ({p}Vl e) = false := by decide\n")
    w(f"/-- **The corners, faces and edges of `{p}` satisfy `IsEdgeData`.** -/")
    w(f"theorem {p}_isEdgeData : IsEdgeData {p}N {p}B {p}P {p}Fi {p}Fj {p}Vk {p}Vl where")
    w(f"  bounded := {p}_bounded")
    w(f"  corner_mem := fun k m => {p}_le m k")
    w(f"  corner_three := fun k => by")
    w(f"    obtain ⟨h1, h2, h3, t1, t2, t3⟩ := {p}T_spec k")
    w(f"    exact ⟨_, _, _, h1, h2, h3, {p}_tight _ _ t1, {p}_tight _ _ t2, {p}_tight _ _ t3⟩")
    w(f"  faces_ne := {p}E_ne")
    w(f"  faces_inj := fun e e' h => by")
    w(f"    apply {p}E_inj")
    w(f"    apply Finset.coe_injective")
    w(f"    rw [Finset.coe_pair, Finset.coe_pair]")
    w(f"    exact h")
    w(f"  tight := fun e => by")
    w(f"    obtain ⟨t1, t2, t3, t4⟩ := {p}E_tight e")
    w(f"    exact ⟨{p}_tight _ _ t1, {p}_tight _ _ t2, {p}_tight _ _ t3, {p}_tight _ _ t4⟩")
    w(f"  other := fun e m h1 h2 => by")
    w(f"    rcases {p}E_other e m h1 h2 with h | h")
    w(f"    · exact Or.inl ({p}_lt _ _ h)")
    w(f"    · exact Or.inr ({p}_lt _ _ h)")
    w(f"  cover := fun x hx i j hij hi hj => {p}_cover hx i j hij hi hj\n")
    # gram data per edge, for the hand-written angle part
    w(f"/-! Gram data of the edges (for the angles): `X = ⟪nᵢ, nᵢ⟫`, `Y = ⟪nⱼ, nⱼ⟫`, `d = −⟪nᵢ, nⱼ⟫`. -/")
    for t, e in enumerate(edges):
        i, j = e[0], e[1]
        X, Y, d = gram(i, i), gram(j, j), -gram(i, j)
        L2 = sum(((P[e[2]][s] - P[e[3]][s]) * (P[e[2]][s] - P[e[3]][s]) for s in range(3)), Q5(0))
        c2 = d * d / (X * Y)
        w(f"-- edge {t}: faces {i},{j} corners {e[2]},{e[3]}: X = {lean(X)}, Y = {lean(Y)}, d = {lean(d)}, "
          f"cos² = {lean(c2)}, XY = {lean(X*Y)}, XY - d² = {lean(X*Y - d*d)}, len² = {lean(L2)}")
    import os
    pre_f = f"prelude_{p}.lean"
    prelude = open(pre_f).read() if os.path.exists(pre_f) else ""
    partB(p, N, B, P, edges, F, w, prelude)
    text = "\n".join(out)
    if RAD == 2:
        for a_, b_ in (("sqrt5_sq", "sqrt2_sq"), ("s5sign", "s2sign"), ("sqrt5_gt", "sqrt2_gt"), ("sqrt5_lt", "sqrt2_lt")):
            text = text.replace(a_, b_)
    print(text)


# PART B (angles, lengths, terms, dehnSet), driven by TYPES
TYPES = {
  "c60": {
    ("((3 / 8) + (-1 / 8) * √5)", 1): dict(kind="zero", c="((√5 - 1) / 4)", cform="lit", ang="arccos_cos_two_pi_div_five", z="mk_two_pi_div_five"),
    ("((1 / 2) + (-1 / 6) * √5)", 1): dict(kind="angle", c="√((3 - √5) / 6)", cform="sqrtpos", r="((3 - √5) / 6)", ang="c60_ang_half", th="theta2 / 2", L="2 / 3"),
    ("((1 / 3) + (2 / 15) * √5)", -1): dict(kind="angle", c="-√((5 + 2 * √5) / 15)", cform="sqrtneg", r="((5 + 2 * √5) / 15)", ang="c60_ang_cut", th="theta1", L="2 / 3"),
  },
  "fT": {
    ("(2 / 3)", 1): dict(kind="angle", c="√(2 / 3)", cform="sqrtpos", r="(2 / 3)", ang="fT_ang_half", th="tetDihedral / 2", L="2 * √2 / 3"),
    ("(1 / 9)", -1): dict(kind="angle", c="(-1 / 3)", cform="lit", ang="fT_ang_cut", th="π - rhoT", L="2 * √2 / 3"),
  },
  "fC": {
    ("(1 / 3)", -1): dict(kind="angle", c="-√(1 / 3)", cform="sqrtneg", r="(1 / 3)", ang="fC_ang_cut", th="π - rhoC", L="2 * √2 / 3"),
  },
  "fC2": {
    ("(1 / 3)", -1): dict(kind="angle", c="-√(1 / 3)", cform="sqrtneg", r="(1 / 3)", ang="fC_ang_cut", th="π - rhoC", L="2 * √2 - 2"),
  },
  "fD2": {
    ("((1 / 2) + (-1 / 10) * √5)", 1): dict(kind="angle", c="√((5 - √5) / 10)", cform="sqrtpos", r="((5 - √5) / 10)", ang="fD_ang_half", th="dodDihedral / 2", L="√5 * (√5 - 1) / 5"),
    ("((1 / 3) + (2 / 15) * √5)", -1): dict(kind="angle", c="-√((5 + 2 * √5) / 15)", cform="sqrtneg", r="((5 + 2 * √5) / 15)", ang="fD_ang_cut", th="π - rhoD", L="√5 * (√5 - 1) / 5"),
  },
  "fD": {
    ("((1 / 2) + (-1 / 10) * √5)", 1): dict(kind="angle", c="√((5 - √5) / 10)", cform="sqrtpos", r="((5 - √5) / 10)", ang="fD_ang_half", th="dodDihedral / 2", L="(√5 - 1) / 3"),
    ("((1 / 3) + (2 / 15) * √5)", -1): dict(kind="angle", c="-√((5 + 2 * √5) / 15)", cform="sqrtneg", r="((5 + 2 * √5) / 15)", ang="fD_ang_cut", th="π - rhoD", L="2 / 3"),
  },
}


def partB(p, N, B, P, edges, F, w, prelude):
    T = TYPES[p]
    w(prelude)
    nE = len(edges)
    lens, angs = [], []
    H = "have ht := sqrt5_sq; have h2 : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)"
    Fs = f"(Fin {F})"
    for t, e in enumerate(edges):
        i, j = e[0], e[1]
        X, Y, G = dot(N[i], N[i]), dot(N[j], N[j]), dot(N[i], N[j])
        D = -G
        c2 = D * D / (X * Y)
        w(f"lemma {p}_gram_{t} : ⟪{p}N {i}, {p}N {i}⟫ = {lean(X)} ∧ ⟪{p}N {j}, {p}N {j}⟫ = {lean(Y)} ∧")
        w(f"    ⟪{p}N {i}, {p}N {j}⟫ = {lean(G)} := by")
        w(f"  have ht := sqrt5_sq")
        w(f"  refine ⟨?_, ?_, ?_⟩ <;> rw [inner3'] <;> simp [{p}N] <;> grind\n")
        r4 = 4 * c2
        if r4.b == 0 and r4.a.denominator == 1 and 0 <= r4.a <= 3:
            K = int(r4.a)
            w(f"lemma {p}_theta_{t} : theta (cone {p}N ({{{i}, {j}}} : Set {Fs})) = 0 :=")
            w(f"  theta_eq_zero_of_gram {p}N rfl (X := {lean(X)}) (Y := {lean(Y)}) (d := {lean(G)}) (by s5sign) (by s5sign)")
            w(f"    {p}_gram_{t}.1 {p}_gram_{t}.2.1 {p}_gram_{t}.2.2 (k := {K}) (by norm_num) (by have ht := sqrt5_sq; grind)\n")
            lens.append("0"); angs.append("0")
            continue
        key = (lean(c2), D.sign())
        s = T[key]
        W = X * Y - D * D
        if s["cform"] == "sqrtpos":
            sign = "(mul_nonneg (by s5sign) (Real.sqrt_nonneg _))"
            hsq = f"(by have hs := Real.sq_sqrt (by s5sign : (0 : ℝ) ≤ {s['r']}); grind)"
        elif s["cform"] == "sqrtneg":
            sign = "(mul_nonneg_of_nonpos_of_nonpos (by s5sign) (neg_nonpos.2 (Real.sqrt_nonneg _)))"
            hsq = f"(by have hs := Real.sq_sqrt (by s5sign : (0 : ℝ) ≤ {s['r']}); grind)"
        elif D.sign() > 0:
            sign = "(mul_nonneg (by s5sign) (by s5sign))"
            hsq = "(by grind)"
        else:
            sign = "(mul_nonneg_of_nonpos_of_nonpos (by s5sign) (by s5sign))"
            hsq = "(by grind)"
        target = "0" if s["kind"] == "zero" else f"(Submodule.Quotient.mk ({s['th']}) : DehnCanon.Library.Angle)"
        w(f"lemma {p}_theta_{t} : theta (cone {p}N ({{{i}, {j}}} : Set {Fs})) = {target} := by")
        w(f"  have ht := sqrt5_sq")
        w(f"  rw [theta_pair_of_gram {p}N rfl (X := {lean(X)}) (Y := {lean(Y)}) (d := {lean(D)}) (by s5sign)")
        w(f"      {p}_gram_{t}.1 {p}_gram_{t}.2.1 (by rw [{p}_gram_{t}.2.2] <;> ring)")
        w(f"      (by intro h; have e : ({lean(X)} : ℝ) * {lean(Y)} - {lean(D)} ^ 2 = {lean(W)} := by grind")
        w(f"          rw [h, sub_self] at e; s5sign),")
        w(f"    div_sqrt_eq (c := {s["c"]}) (mul_pos (by s5sign) (by s5sign)) {sign}")
        w(f"      {hsq}, {s['ang']}]")
        if s["kind"] == "zero":
            w(f"  exact {s['z']}")
        w("")
        if s["kind"] == "zero":
            lens.append("0"); angs.append("0")
        else:
            w(f"lemma {p}_dist_{t} : dist ({p}P ({p}Vk {t})) ({p}P ({p}Vl {t})) = {s['L']} :=")
            w(f"  dist3 _ _ (by have := Real.sqrt_nonneg (2 : ℝ); s5sign)")
            w(f"    (by {H}; simp [{p}P, {p}Vk, {p}Vl] <;> grind)\n")
            lens.append(s["L"]); angs.append(s["th"])
    w(f"/-- The lengths of the {nE} edges (0 for the edges at a rational multiple of π, which add nothing) … -/")
    w(f"noncomputable def {p}Len : Fin {nE} → ℝ :=\n  ![" + ", ".join(lens) + "]\n")
    w(f"/-- … and their interior angles (0 for those edges). -/")
    w(f"noncomputable def {p}Ang : Fin {nE} → ℝ :=\n  ![" + ", ".join(angs) + "]\n")
    w(f"lemma {p}_term (e : Fin {nE}) :")
    w(f"    dist ({p}P ({p}Vk e)) ({p}P ({p}Vl e)) ⊗ₜ[ℚ] theta (cone {p}N ({{{p}Fi e, {p}Fj e}} : Set {Fs})) =")
    w(f"      edgeTerm ({p}Len e) ({p}Ang e) := by")
    w(f"  fin_cases e")
    for t, e in enumerate(edges):
        if lens[t] == "0":
            w(f"  · exact term_of_zero {p}_theta_{t}")
        else:
            w(f"  · exact congrArg₂ _ {p}_dist_{t} {p}_theta_{t}")
    w("")
    w(f"/-- **The Dehn invariant of `{p}Set`, as a set, is the value of its edge list.** -/")
    w(f"theorem dehnSet_{p}_list : dehnSet {p}Set = dehn (List.ofFn fun e : Fin {nE} => ({p}Len e, {p}Ang e)) := by")
    w(f"  unfold {p}Set")
    w(f"  rw [{p}_isEdgeData.dehnSet_eq]")
    w(f"  unfold dehn")
    w(f"  rw [List.map_ofFn, List.sum_ofFn]")
    w(f"  exact Finset.sum_congr rfl (fun e _ => {p}_term e)\n")


main()
