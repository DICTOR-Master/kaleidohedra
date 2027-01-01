"""Generate DeltahedraHeptahedra/Coords.lean (1 Jan 2027): exact corners of J84 (snub disphenoid, edge 2) and
J17 (gyroelongated square bipyramid, edge 4), their edges, their 12 and 16 faces as supporting planes, and the
squared distances from the centre O = origin (Table 1). Exact arithmetic (sympy, reduction modulo the minimal
polynomial of the field generator); run on the compute host."""
import itertools, sys
from fractions import Fraction
import sympy as sp
import mpmath as mp

mp.mp.dps = 80
X = sp.Symbol('X')


def lp(e, v):
    """polynomial in X (rational coefficients) -> Lean term in the variable name v."""
    e = sp.expand(e)
    if e == 0:
        return "0"
    p = sp.Poly(e, X)
    terms = []
    for (k,), c in sorted(p.terms()):
        c = sp.Rational(c)
        cs = f"({c.p} : ℝ)" if c.q == 1 else f"({c.p} / {c.q} : ℝ)"
        if k == 0:
            terms.append(cs)
        elif k == 1:
            terms.append(f"{cs} * {v}")
        else:
            terms.append(f"{cs} * {v} ^ {k}")
    return "(" + " + ".join(terms) + ")"


def ratbounds(x, digits=40):
    lo = Fraction(int(mp.floor(x * 10**digits)), 10**digits)
    hi = lo + Fraction(1, 10**digits)
    return lo, hi


def lf(fr):
    return f"({fr.numerator} / {fr.denominator} : ℝ)"


def solid(rel, xval, P, edge):
    n = len(P)
    red = lambda e: (lambda qr: (list(qr[0]) or [0], qr[1]))(sp.reduced(sp.expand(e), [rel], X))
    ev = lambda e: mp.mpf(sp.N(sp.sympify(e).subs(X, xval), 70))
    P = [tuple(red(c)[1] for c in p) for p in P]
    d2 = lambda a, b: sum((a[i] - b[i]) ** 2 for i in range(3))
    E = [(i, j) for i, j in itertools.combinations(range(n), 2) if abs(ev(d2(P[i], P[j])) - edge**2) < 1e-40]
    adj = set(E)
    F = []
    for i, j, k in itertools.combinations(range(n), 3):
        if {(i, j), (i, k), (j, k)} <= adj:
            a, b, c = P[i], P[j], P[k]
            u = [b[t] - a[t] for t in range(3)]
            w = [c[t] - a[t] for t in range(3)]
            N = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]
            N = [red(x)[1] for x in N]
            B = red(sum(N[t] * a[t] for t in range(3)))[1]
            sl = [ev(B - sum(N[t] * P[m][t] for t in range(3))) for m in range(n)]
            oth = [sl[m] for m in range(n) if m not in (i, j, k)]
            if all(s > 1e-30 for s in oth):
                F.append(((i, j, k), N, B))
            elif all(s < -1e-30 for s in oth):
                F.append(((i, j, k), [-x for x in N], -B))
    return P, E, F, red


def emit_solid(L, nm, v, rel, xval, P, edge, deg, hname, boundname):
    P, E, F, red = solid(rel, xval, P, edge)
    n, ne, nf = len(P), len(E), len(F)
    print(nm, n, ne, nf, file=sys.stderr)
    lo, hi = ratbounds(mp.mpf(sp.N(xval, 70)))

    def lower(S):
        p = sp.Poly(sp.expand(S), X)
        tot = Fraction(0)
        for (k,), c in p.terms():
            c = Fraction(int(sp.Rational(c).p), int(sp.Rational(c).q))
            tot += c if k == 0 else c * (lo**k if c > 0 else hi**k)
        return tot
    L.append(f"/-- The {n} corners. -/")
    L.append(f"noncomputable def {nm}P : Fin {n} → R3 :=")
    L.append("  ![" + ",\n    ".join("!₂[" + ", ".join(lp(c, v) for c in p) + "]" for p in P) + "]")
    L.append("")
    L.append(f"/-- The {ne} edges: their two corners. -/")
    L.append(f"def {nm}Ea : Fin {ne} → Fin {n} := ![" + ", ".join(str(e[0]) for e in E) + "]")
    L.append(f"def {nm}Eb : Fin {ne} → Fin {n} := ![" + ", ".join(str(e[1]) for e in E) + "]")
    L.append("")
    L.append(f"/-- **The {ne} edges of {nm.upper()} all have length {edge}.** -/")
    L.append(f"theorem {nm}_edge (e : Fin {ne}) : dist ({nm}P ({nm}Ea e)) ({nm}P ({nm}Eb e)) = {edge} := by")
    L.append(f"  have h := {hname}")
    L.append(f"  apply dist3 _ _ (by norm_num)")
    L.append(f"  fin_cases e")
    for (i, j) in E:
        q, rem = red(sum((P[i][t] - P[j][t])**2 for t in range(3)) - edge**2)
        assert rem == 0
        L.append(f"  · simp [{nm}P, {nm}Ea, {nm}Eb] <;> linear_combination {lp(q[0] if q else 0, v)} * h")
    L.append("")
    L.append(f"/-- The {nf} faces: outward normals `{nm}N`, offsets `{nm}B`, corners `{nm}F`. -/")
    L.append(f"noncomputable def {nm}N : Fin {nf} → R3 :=")
    L.append("  ![" + ",\n    ".join("!₂[" + ", ".join(lp(c, v) for c in f[1]) + "]" for f in F) + "]")
    L.append(f"noncomputable def {nm}B : Fin {nf} → ℝ := ![" + ", ".join(lp(f[2], v) for f in F) + "]")
    L.append(f"def {nm}F : Fin {nf} → Fin {n} × Fin {n} × Fin {n} := ![" +
             ", ".join(f"({f[0][0]}, {f[0][1]}, {f[0][2]})" for f in F) + "]")
    L.append(f"/-- Corner `k` lies on face `f`. -/")
    L.append(f"def {nm}Z (f : Fin {nf}) (k : Fin {n}) : Bool := k = ({nm}F f).1 || k = ({nm}F f).2.1 || k = ({nm}F f).2.2")
    S = [[red(f[2] - sum(f[1][t] * P[m][t] for t in range(3)))[1] for m in range(n)] for f in F]
    L.append(f"/-- The slacks `{nm}B f − ⟪{nm}N f, {nm}P k⟫`, reduced. -/")
    L.append(f"noncomputable def {nm}S : Fin {nf} → Fin {n} → ℝ :=")
    L.append("  ![" + ",\n    ".join("![" + ", ".join(lp(s, v) for s in row) + "]" for row in S) + "]")
    L.append("")
    for fi, f in enumerate(F):
        L.append(f"lemma {nm}_slack_{fi} (k : Fin {n}) : {nm}B {fi} - ⟪{nm}N {fi}, {nm}P k⟫ = {nm}S {fi} k := by")
        L.append(f"  have h := {hname}")
        L.append(f"  fin_cases k")
        for m in range(n):
            q, rem = red(f[2] - sum(f[1][t] * P[m][t] for t in range(3)) - S[fi][m])
            assert sp.expand(rem) == 0, (nm, fi, m, rem, S[fi][m])
            L.append(f"  · simp [{nm}B, {nm}N, {nm}P, {nm}S, inner3] <;> linear_combination {lp(q[0] if q else 0, v)} * h")
        L.append("")
    L.append(f"lemma {nm}_slack (f : Fin {nf}) (k : Fin {n}) : {nm}B f - ⟪{nm}N f, {nm}P k⟫ = {nm}S f k := by")
    L.append("  fin_cases f")
    for fi in range(nf):
        L.append(f"  · exact {nm}_slack_{fi} k")
    L.append("")
    for fi, f in enumerate(F):
        for m in range(n):
            if m in f[0]:
                assert S[fi][m] == 0
            else:
                assert lower(S[fi][m]) > 0, (nm, fi, m, S[fi][m])
    L.append(f"/-- The three corners of each face lie on its plane … -/")
    L.append(f"theorem {nm}_tight (f : Fin {nf}) (k : Fin {n}) (h : {nm}Z f k = true) : ⟪{nm}N f, {nm}P k⟫ = {nm}B f := by")
    L.append(f"  have e := {nm}_slack f k")
    L.append(f"  suffices {nm}S f k = 0 by linarith")
    L.append(f"  revert h; fin_cases f <;> fin_cases k <;> simp [{nm}Z, {nm}F, {nm}S]")
    L.append("")
    L.append(f"/-- … and every other corner lies strictly inside. -/")
    L.append(f"theorem {nm}_lt (f : Fin {nf}) (k : Fin {n}) (h : {nm}Z f k = false) : ⟪{nm}N f, {nm}P k⟫ < {nm}B f := by")
    L.append(f"  have e := {nm}_slack f k")
    L.append(f"  suffices 0 < {nm}S f k by linarith")
    L.append(f"  obtain ⟨{', '.join(f'l{k}, u{k}' for k in range(1, deg))}⟩ := {boundname}")
    L.append(f"  revert h; fin_cases f <;> fin_cases k <;> simp [{nm}Z, {nm}F, {nm}S] <;> linarith")
    L.append("")
    L.append(f"/-- Every corner lies in the solid bounded by the {nf} face planes. -/")
    L.append(f"theorem {nm}_le (f : Fin {nf}) (k : Fin {n}) : ⟪{nm}N f, {nm}P k⟫ ≤ {nm}B f := by")
    L.append(f"  cases h : {nm}Z f k")
    L.append(f"  · exact ({nm}_lt f k h).le")
    L.append(f"  · exact ({nm}_tight f k h).le")
    L.append("")
    D = [red(sum(c**2 for c in p))[1] for p in P]
    L.append(f"/-- Squared distances from the centre `O = 0` to the corners. -/")
    L.append(f"noncomputable def {nm}D : Fin {n} → ℝ := ![" + ", ".join(lp(d, v) for d in D) + "]")
    L.append(f"theorem {nm}_norm (k : Fin {n}) : ⟪{nm}P k, {nm}P k⟫ = {nm}D k := by")
    L.append(f"  have h := {hname}")
    L.append(f"  rw [inner_self3]")
    L.append(f"  fin_cases k")
    for m in range(n):
        q, rem = red(sum(c**2 for c in P[m]) - D[m])
        assert rem == 0
        L.append(f"  · simp [{nm}P, {nm}D] <;> linear_combination {lp(q[0] if q else 0, v)} * h")
    L.append("")
    return P, E, F, D, lo, hi, red


def main():
    out = sys.argv[1]
    g = X
    P17 = [(2, 2, g**3), (-2, 2, g**3), (-2, -2, g**3), (2, -2, g**3),
           (2 * g**2, 0, -g**3), (0, 2 * g**2, -g**3), (-2 * g**2, 0, -g**3), (0, -2 * g**2, -g**3),
           (0, 0, g**3 + 2 * g**2), (0, 0, -g**3 - 2 * g**2)]
    P17 = [tuple(sp.sympify(c) for c in p) for p in P17]
    r = X
    w = (2 * r**4 + 9 * r**2 + 1) / sp.Integer(4)
    s = w * (2 * r**5 + 11 * r**3 + 4 * r)
    t = 2 * w
    P84 = [(t, r, 0), (-t, r, 0), (0, -r, t), (0, -r, -t), (1, -s, 0), (-1, -s, 0), (0, s, 1), (0, s, -1)]
    P84 = [tuple(sp.sympify(c) for c in p) for p in P84]
    rel17 = X**4 - 2
    rel84 = 2 * X**6 + 11 * X**4 + 4 * X**2 - 1
    qn = [x for x in sp.Poly(2 * X**3 + 11 * X**2 + 4 * X - 1).nroots(n=70) if x.is_real and x > 0][0]
    rn = sp.sqrt(qn)
    body = ["/-! ### J17 -/", ""]
    r17 = emit_solid(body, 'j17', 'g4', rel17, sp.root(2, 4), P17, 4, 4, 'g4_four', 'g4_bounds')
    body += ["/-! ### J84 -/", ""]
    r84 = emit_solid(body, 'j84', 'r84', rel84, rn, P84, 2, 6, 'r84_rel', 'r84_bounds')
    red84 = r84[6]
    assert red84(2 * w**2 + r**2 - 1)[1] == 0
    assert red84(s**2 * 2 * r**2 - (1 - r**2))[1] == 0
    qs = red84(s**2 * 2 * r**2 - (1 - r**2))[0][0]
    qw = red84(2 * w**2 + r**2 - 1)[0][0]
    qi = red84(r * (2 * r**5 + 11 * r**3 + 4 * r) - 1)
    assert qi[1] == 0
    lo17, hi17 = r17[4], r17[5]
    lo84, hi84 = r84[4], r84[5]
    head = []
    A = head.append
    A("/-")
    A("The heptahedra of the deltahedra: exact corners of J84 and J17 (1 January 2027).")
    A("")
    A("* J17, the gyroelongated square bipyramid, edge 4, centre O = 0: square antiprism corners (±2, ±2, g³),")
    A("  (±2g², 0, −g³), (0, ±2g², −g³) and apexes (0, 0, ±(g³ + 2g²)), with g = `g4` = 2^(1/4) (g² = √2).")
    A("* J84, the snub disphenoid, edge 2, centre O = 0: (±t, r, 0), (0, −r, ±t), (±1, −s, 0), (0, s, ±1), with")
    A("  q the positive root of 2x³ + 11x² + 4x − 1, r = √q, s = √((1 − q)/(2q)), t = √(2 − 2q) (`s84_eq`, `t84_eq`);")
    A("  all lie in ℚ(r), of degree 6: w = (2r⁴ + 9r² + 1)/4 = √((1 − q)/2), t = 2w, s = w (2r⁵ + 11r³ + 4r).")
    A("* For each: every edge has the stated length (`j17_edge`, `j84_edge`: 24 and 18 edges); each of the 16 and 12")
    A("  triangles is a face: its plane passes through its three corners and has every other corner strictly on one")
    A("  side (`_tight`, `_lt`); the squared distances from O (`_norm`), which give Table 1's triples and face counts")
    A("  (`j17_table`, `j84_table`, `_faces_`).")
    A("")
    A("Generated by `scripts/gen_coords.py` (exact arithmetic with sympy: reduction modulo g⁴ − 2 and")
    A("2r⁶ + 11r⁴ + 4r² − 1; signs from rational bounds on the generator, 40 digits), run on the compute host.")
    A("With Claude (Anthropic).")
    A("-/")
    A("import DeltahedraHeptahedra.Distances.Field")
    A("import DehnCanon.Dehn4Simplex")
    A("")
    A("open scoped RealInnerProductSpace")
    A("open DehnCanon.Library DeltaDist")
    A("")
    A("namespace DeltaHepta.Coords")
    A("")
    A("set_option linter.unusedTactic false")
    A("set_option linter.unreachableTactic false")
    A("set_option linter.unnecessarySeqFocus false")
    A("set_option linter.unusedSimpArgs false")
    A("set_option maxHeartbeats 4000000")
    A("")
    A("lemma inner_self3 (x : R3) : ⟪x, x⟫ = x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 := by")
    A("  rw [real_inner_self_eq_norm_sq, EuclideanSpace.norm_sq_eq, Fin.sum_univ_three]; simp [Real.norm_eq_abs, sq_abs]")
    A("")
    A("/-! ### The generator g = 2^(1/4) of J17 -/")
    A("")
    A("lemma g4_pos : 0 < g4 := Real.sqrt_pos.2 (Real.sqrt_pos.2 two_pos)")
    A("")
    A("lemma g4_four : g4 ^ 4 = 2 := by")
    A("  rw [show g4 ^ 4 = (g4 ^ 2) ^ 2 by ring, g4_sq, Real.sq_sqrt (by norm_num)]")
    A("")
    A(f"lemma g4_lo : {lf(lo17)} < g4 := by")
    A("  by_contra h; push_neg at h")
    A("  have := pow_le_pow_left₀ g4_pos.le h 4")
    A("  rw [g4_four] at this; norm_num at this")
    A("")
    A(f"lemma g4_hi : g4 < {lf(hi17)} := by")
    A("  by_contra h; push_neg at h")
    A("  have := pow_le_pow_left₀ (by norm_num) h 4")
    A("  rw [g4_four] at this; norm_num at this")
    A("")
    A("/-- Bounds on the powers g, g², g³ (the monomials of the reduced slacks). -/")
    A("lemma g4_bounds : " + " ∧ ".join(f"{lf(lo17)} ^ {k} < g4 ^ {k} ∧ g4 ^ {k} < {lf(hi17)} ^ {k}" for k in range(1, 4)) + " := by")
    A("  have l := g4_lo; have u := g4_hi")
    A("  have h0 : (0 : ℝ) ≤ " + lf(lo17) + " := by norm_num")
    A("  refine ⟨" + ", ".join(
        f"pow_lt_pow_left₀ l h0 (by norm_num : ({k} : ℕ) ≠ 0), pow_lt_pow_left₀ u g4_pos.le (by norm_num : ({k} : ℕ) ≠ 0)"
        for k in range(1, 4)) + "⟩")
    A("")
    A("/-! ### The generator r = √q of J84 -/")
    A("")
    A("/-- q, the positive root of 2x³ + 11x² + 4x − 1. -/")
    A("noncomputable def q84 : ℝ := Classical.choose exists_q")
    A("lemma q84_pos : 0 < q84 := (Classical.choose_spec exists_q).1")
    A("lemma q84_root : 2 * q84 ^ 3 + 11 * q84 ^ 2 + 4 * q84 - 1 = 0 := (Classical.choose_spec exists_q).2")
    A("/-- r = √q. -/")
    A("noncomputable def r84 : ℝ := √q84")
    A("lemma r84_pos : 0 < r84 := Real.sqrt_pos.2 q84_pos")
    A("lemma r84_sq : r84 ^ 2 = q84 := Real.sq_sqrt q84_pos.le")
    A("lemma r84_rel : 2 * r84 ^ 6 + 11 * r84 ^ 4 + 4 * r84 ^ 2 - 1 = 0 := by")
    A("  have h := q84_root; rw [← r84_sq] at h; linear_combination h")
    A("")
    A(f"lemma r84_lo : {lf(lo84)} < r84 := by")
    A("  by_contra h; push_neg at h")
    A("  have h2 := pow_le_pow_left₀ r84_pos.le h 2")
    A("  have h4 := pow_le_pow_left₀ r84_pos.le h 4")
    A("  have h6 := pow_le_pow_left₀ r84_pos.le h 6")
    A("  have := r84_rel; norm_num at h2 h4 h6; linarith")
    A("")
    A(f"lemma r84_hi : r84 < {lf(hi84)} := by")
    A("  by_contra h; push_neg at h")
    A("  have h0 : (0 : ℝ) ≤ " + lf(hi84) + " := by norm_num")
    A("  have h2 := pow_le_pow_left₀ h0 h 2")
    A("  have h4 := pow_le_pow_left₀ h0 h 4")
    A("  have h6 := pow_le_pow_left₀ h0 h 6")
    A("  have := r84_rel; norm_num at h2 h4 h6; linarith")
    A("")
    A("/-- Bounds on the powers r, …, r⁵ (the monomials of the reduced slacks). -/")
    A("lemma r84_bounds : " + " ∧ ".join(f"{lf(lo84)} ^ {k} < r84 ^ {k} ∧ r84 ^ {k} < {lf(hi84)} ^ {k}" for k in range(1, 6)) + " := by")
    A("  have l := r84_lo; have u := r84_hi")
    A("  have h0 : (0 : ℝ) ≤ " + lf(lo84) + " := by norm_num")
    A("  refine ⟨" + ", ".join(
        f"pow_lt_pow_left₀ l h0 (by norm_num : ({k} : ℕ) ≠ 0), pow_lt_pow_left₀ u r84_pos.le (by norm_num : ({k} : ℕ) ≠ 0)"
        for k in range(1, 6)) + "⟩")
    A("")
    A("/-- w = (2r⁴ + 9r² + 1)/4, t = 2w, s = w (2r⁵ + 11r³ + 4r) (and 1/r = 2r⁵ + 11r³ + 4r, `r84_inv`). -/")
    A("noncomputable def w84 : ℝ := (2 * r84 ^ 4 + 9 * r84 ^ 2 + 1) / 4")
    A("noncomputable def t84 : ℝ := 2 * w84")
    A("noncomputable def s84 : ℝ := w84 * (2 * r84 ^ 5 + 11 * r84 ^ 3 + 4 * r84)")
    A("lemma r84_inv : r84 * (2 * r84 ^ 5 + 11 * r84 ^ 3 + 4 * r84) = 1 := by linear_combination r84_rel")
    A("lemma w84_pos : 0 < w84 := by unfold w84; positivity")
    A("lemma s84_pos : 0 < s84 := by have := r84_pos; have := w84_pos; unfold s84; positivity")
    A("lemma t84_pos : 0 < t84 := by unfold t84; linarith [w84_pos]")
    A("/-- w = √((1 − q)/2). -/")
    A("theorem w84_sq : 2 * w84 ^ 2 = 1 - q84 := by")
    A(f"  rw [← r84_sq]; unfold w84; linear_combination {lp(qw, 'r84')} * r84_rel")
    A("/-- t = √(2 − 2q). -/")
    A("theorem t84_eq : t84 = √(2 - 2 * q84) := by")
    A("  rw [eq_comm, Real.sqrt_eq_iff_mul_self_eq_of_pos t84_pos]; unfold t84; linear_combination 2 * w84_sq")
    A("/-- s = √((1 − q)/(2q)). -/")
    A("theorem s84_eq : s84 = √((1 - q84) / (2 * q84)) := by")
    A("  rw [eq_comm, Real.sqrt_eq_iff_mul_self_eq_of_pos s84_pos, eq_div_iff (by linarith [q84_pos]), ← r84_sq]")
    A(f"  unfold s84 w84; linear_combination {lp(qs, 'r84')} * r84_rel")
    A("")
    P17r, E17, F17, D17 = r17[0], r17[1], r17[2], r17[3]
    P84r, E84, F84, D84 = r84[0], r84[1], r84[2], r84[3]

    def classes(D, F, xval):
        vals = sorted(set(sp.expand(d) for d in D), key=lambda d: float(sp.N(d.subs(X, xval))))
        near = [vals.index(sp.expand(d)) for d in D]
        cnt = {}
        for f in F:
            key = sum(1 for i in f[0] if near[i] == 0)
            cnt[key] = cnt.get(key, 0) + 1
        return vals, near, cnt
    v17, n17, c17 = classes(D17, F17, sp.root(2, 4))
    v84, n84, c84 = classes(D84, F84, rn)
    print(v17, c17, v84, c84, file=sys.stderr)
    T = []
    B = T.append
    B("/-! ### Table 1 -/")
    B("")
    for nm, v, vals, near, cnt, nf, n in (('j17', 'g4', v17, n17, c17, 16, 10), ('j84', 'r84', v84, n84, c84, 12, 8)):
        assert len(vals) == 2
        B(f"/-- The two distance classes of the corners of {nm.upper()}: class 0 nearer O. -/")
        B(f"def {nm}Cl : Fin {n} → Fin 2 := ![" + ", ".join(map(str, near)) + "]")
        B(f"theorem {nm}_D_cl (k : Fin {n}) : {nm}D k = if {nm}Cl k = 0 then {lp(vals[0], v)} else {lp(vals[1], v)} := by")
        B(f"  fin_cases k <;> simp [{nm}D, {nm}Cl]")
        B(f"/-- The number of corners of a face in class 0. -/")
        B(f"def {nm}Near (f : Fin {nf}) : ℕ := (if {nm}Cl ({nm}F f).1 = 0 then 1 else 0) + (if {nm}Cl ({nm}F f).2.1 = 0 then 1 else 0) + (if {nm}Cl ({nm}F f).2.2 = 0 then 1 else 0)")
        for key, c in sorted(cnt.items()):
            B(f"theorem {nm}_faces_{key} : (Finset.univ.filter (fun f : Fin {nf} => {nm}Near f = {key})).card = {c} := by decide")
        B(f"theorem {nm}_faces_two_classes : ∀ f : Fin {nf}, " + " ∨ ".join(f"{nm}Near f = {key}" for key in sorted(cnt)) + " := by decide")
        B("")
    B("/-- **Table 1, J17** (edge 1, so squared distances / 16): the corners nearer O at c = 1/2 + √2/8, the two apexes at")
    B("c + 2^(1/4)/2 (`j17_faces_3`, `j17_faces_2`: 8 faces with triple (c, c, c), 8 with (c, c, c + 2^(1/4)/2)). -/")
    B("theorem j17_table (k : Fin 10) : ⟪j17P k, j17P k⟫ / 16 =")
    B("    if j17Cl k = 0 then 1 / 2 + √2 / 8 else 1 / 2 + √2 / 8 + g4 / 2 := by")
    B("  rw [j17_norm, j17_D_cl, ← g4_sq]; split_ifs <;> ring")
    B("")
    B("/-- **Table 1, J84** (edge 1, so squared distances / 4): a = (2 − q)/4 for the four corners nearer O,")
    B("b = (1 + s²)/4 for the other four (`j84_faces_2`, `j84_faces_1`: 8 faces with (a, a, b), 4 with (a, b, b)). -/")
    B("theorem j84_table (k : Fin 8) : ⟪j84P k, j84P k⟫ / 4 =")
    B("    if j84Cl k = 0 then (2 - q84) / 4 else (1 + s84 ^ 2) / 4 := by")
    qa = red84(v84[0] - (2 - X**2))
    qb = red84(v84[1] - (1 + s**2))
    assert qa[1] == 0 and qb[1] == 0
    B("  rw [j84_norm, j84_D_cl, ← r84_sq]; unfold s84 w84; split_ifs")
    B(f"  · linear_combination (1 / 4 : ℝ) * {lp(qa[0][0], 'r84')} * r84_rel")
    B(f"  · linear_combination (1 / 4 : ℝ) * {lp(qb[0][0], 'r84')} * r84_rel")
    B("")
    B("/-! ### Proposition 4 (i): no sphere through all corners -/")
    B("")
    B("lemma sphere_eq {P Q : R3} {ρ : ℝ} (h : dist P Q = ρ) : ⟪P, P⟫ - 2 * ⟪P, Q⟫ + ⟪Q, Q⟫ = ρ ^ 2 := by")
    B("  rw [← h, dist_eq_norm, norm_sub_sq_real, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq]")
    B("")
    for nm, n, facts in (('j17', 10, 'have := g4_pos'), ('j84', 8, 'obtain ⟨l1, u1, l2, u2, l3, u3, l4, u4, l5, u5⟩ := r84_bounds')):
        B(f"/-- **No point is at one distance from all corners of {nm.upper()}** (Proposition 4 (i) for {nm.upper()}). -/")
        B(f"theorem {nm}_no_sphere (Q : R3) (ρ : ℝ) : ¬ ∀ k, dist ({nm}P k) Q = ρ := by")
        B(f"  intro h")
        B(f"  {facts}")
        for k in range(n):
            B(f"  have e{k} := sphere_eq (h {k}); rw [{nm}_norm] at e{k}")
        B(f"  simp [{nm}P, {nm}D, inner3] at " + " ".join(f"e{k}" for k in range(n)))
        B(f"  linarith")
        B("")
    B("end DeltaHepta.Coords")
    open(out, 'w').write("\n".join(head + body + T) + "\n")


if __name__ == "__main__":
    main()
