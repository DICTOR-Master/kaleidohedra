module

public import DodAngles.AxisCones

@[expose] public section

/-!
# Theorem 4(a) of the paper: the certificate checker for the windows of the ordered pairs of middle cones

For two projected cones `U, V` (exact, in `ℤ[φ]³`) and triples `t, u` with all entries `≥ 1`, the points
`lin3n U t` and `lin3n V u` point the same way round the axis only if

* `E_a = Σ t_k u_l a_kl = 0` and `E_b = Σ t_k u_l b_kl = 0`, where `a_kl + b_kl φ = (U_k × V_l) · A`
  (the cross product of the two points is 0, so its product with the axis vector `A` is 0 in `ℤ[φ]`), and
* `D = Σ t_k u_l (U_k · V_l) > 0`.

An emptiness certificate is a list of terms `(kind, μ, c)`, `μ` a monomial in `t, u`, `c ∈ ℤ[φ]`: the polynomial
`P = Σ c μ F_kind` with `F_0 = E_a`, `F_1 = E_b`, `F_2 = -D`, such that every term of kind 2 has `c ≥ 0`, some term of
kind 2 has `c > 0`, and every coefficient of `P`, once its monomials are collected, is `≥ 0`. Then at a coincidence
`P = -(Σ_{kind 2} c μ) D < 0`, while `P ≥ 0` for entries `≥ 0`: no coincidence (`cert_sound`). A Positivstellensatz
certificate in the sense of Pólya and Handelman, checked exactly by the kernel.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

/-- An integer from its zigzag code `0, -1, 1, -2, 2, ...` (`2k ↦ k`, `2k + 1 ↦ -(k + 1)`). -/
def zdec (n : ℕ) : ℤ := if n % 2 = 0 then Int.ofNat (n / 2) else Int.negSucc (n / 2)

/-- All entries of a triple are at least 1. -/
def pos3 (t : ℕ × ℕ × ℕ) : Prop := 1 ≤ t.1 ∧ 1 ≤ t.2.1 ∧ 1 ≤ t.2.2

/-- Exponents of a monomial in `t1, t2, t3, u1, u2, u3`. -/
abbrev E6 := ℕ × ℕ × ℕ × ℕ × ℕ × ℕ

def eAdd (e f : E6) : E6 :=
  (e.1 + f.1, e.2.1 + f.2.1, e.2.2.1 + f.2.2.1, e.2.2.2.1 + f.2.2.2.1, e.2.2.2.2.1 + f.2.2.2.2.1,
    e.2.2.2.2.2 + f.2.2.2.2.2)

noncomputable def mono (e : E6) (t u : ℕ × ℕ × ℕ) : ℝ :=
  (t.1 : ℝ) ^ e.1 * (t.2.1 : ℝ) ^ e.2.1 * (t.2.2 : ℝ) ^ e.2.2.1 * (u.1 : ℝ) ^ e.2.2.2.1 *
    (u.2.1 : ℝ) ^ e.2.2.2.2.1 * (u.2.2 : ℝ) ^ e.2.2.2.2.2

lemma mono_add (e f : E6) (t u : ℕ × ℕ × ℕ) : mono (eAdd e f) t u = mono e t u * mono f t u := by
  simp only [mono, eAdd, pow_add]; ring

lemma mono_nonneg (e : E6) (t u : ℕ × ℕ × ℕ) : 0 ≤ mono e t u := by unfold mono; positivity

lemma mono_pos (e : E6) {t u : ℕ × ℕ × ℕ} (ht : pos3 t) (hu : pos3 u) : 0 < mono e t u := by
  obtain ⟨h1, h2, h3⟩ := ht
  obtain ⟨h4, h5, h6⟩ := hu
  have : (0 : ℝ) < t.1 := by exact_mod_cast h1
  have : (0 : ℝ) < t.2.1 := by exact_mod_cast h2
  have : (0 : ℝ) < t.2.2 := by exact_mod_cast h3
  have : (0 : ℝ) < u.1 := by exact_mod_cast h4
  have : (0 : ℝ) < u.2.1 := by exact_mod_cast h5
  have : (0 : ℝ) < u.2.2 := by exact_mod_cast h6
  unfold mono; positivity

/-! ## Sparse polynomials with coefficients in `ℤ[φ]` -/

abbrev Poly := List (E6 × ZP)

noncomputable def evalP (P : Poly) (t u : ℕ × ℕ × ℕ) : ℝ := (P.map (fun p => ev p.2 * mono p.1 t u)).sum

lemma evalP_nil (t u : ℕ × ℕ × ℕ) : evalP [] t u = 0 := by simp [evalP]

lemma evalP_cons (p : E6 × ZP) (P : Poly) (t u : ℕ × ℕ × ℕ) :
    evalP (p :: P) t u = ev p.2 * mono p.1 t u + evalP P t u := by simp [evalP]

lemma evalP_append (P Q : Poly) (t u : ℕ × ℕ × ℕ) : evalP (P ++ Q) t u = evalP P t u + evalP Q t u := by
  simp [evalP]

/-- Add one term, merging it with a term of the same monomial. -/
def ins (p : E6 × ZP) : Poly → Poly
  | [] => [p]
  | q :: Q => if q.1 = p.1 then (q.1, zpAdd q.2 p.2) :: Q else q :: ins p Q

/-- Collect the monomials. -/
def collect : Poly → Poly
  | [] => []
  | p :: P => ins p (collect P)

lemma evalP_ins (p : E6 × ZP) (Q : Poly) (t u : ℕ × ℕ × ℕ) :
    evalP (ins p Q) t u = ev p.2 * mono p.1 t u + evalP Q t u := by
  induction Q with
  | nil => simp [ins, evalP]
  | cons q Q ih =>
    unfold ins
    split_ifs with h
    · rw [evalP_cons, evalP_cons, ev_add, h]; ring
    · rw [evalP_cons, evalP_cons, ih]; ring

lemma evalP_collect (P : Poly) (t u : ℕ × ℕ × ℕ) : evalP (collect P) t u = evalP P t u := by
  induction P with
  | nil => rfl
  | cons p P ih => rw [collect, evalP_ins, evalP_cons, ih]

lemma evalP_nonneg {P : Poly} (h : P.all (fun p => zNN p.2) = true) (t u : ℕ × ℕ × ℕ) : 0 ≤ evalP P t u := by
  induction P with
  | nil => simp [evalP]
  | cons p P ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    rw [evalP_cons]
    exact add_nonneg (mul_nonneg (nn_ev h.1) (mono_nonneg _ _ _)) (ih h.2)

lemma evalP_map (μ : E6) (c : ZP) (L : Poly) (t u : ℕ × ℕ × ℕ) :
    evalP (L.map (fun p => (eAdd μ p.1, zpMul c p.2))) t u = ev c * mono μ t u * evalP L t u := by
  induction L with
  | nil => simp [evalP]
  | cons p L ih =>
    rw [List.map_cons, evalP_cons, evalP_cons, ih, ev_mul, mono_add]; ring

/-! ## The three bilinear forms of a pair of cones -/

/-- The monomial `t_k u_l`. -/
def eT (k l : ℕ) : E6 :=
  (if k = 0 then 1 else 0, if k = 1 then 1 else 0, if k = 2 then 1 else 0,
    if l = 0 then 1 else 0, if l = 1 then 1 else 0, if l = 2 then 1 else 0)

def corner (T : Tet) (k : ℕ) : ZV := if k = 0 then T.1 else if k = 1 then T.2.1 else T.2.2

/-- `(U × V) · A`. -/
def sAB (U V : ZV) : ZP := zvDot (zvCross U V) dA

/-- Coefficient of kind 0 (`a`), 1 (`b`) or 2 and more (`-U · V`). -/
def coefK (kind : ℕ) (U V : ZV) : ZP :=
  if kind = 0 then ((sAB U V).1, 0) else if kind = 1 then ((sAB U V).2, 0) else zpNeg (zvDot U V)

def idx9 : List (ℕ × ℕ) := [(0, 0), (0, 1), (0, 2), (1, 0), (1, 1), (1, 2), (2, 0), (2, 1), (2, 2)]

def bil (kind : ℕ) (U V : Tet) : Poly :=
  idx9.map (fun kl => (eT kl.1 kl.2, coefK kind (corner U kl.1) (corner V kl.2)))

/-- The value of the form of each kind at `(t, u)`. -/
noncomputable def Fk (kind : ℕ) (U V : Tet) (t u : ℕ × ℕ × ℕ) : ℝ :=
  if kind = 0 then ((sAB (lin3n U t) (lin3n V u)).1 : ℝ)
  else if kind = 1 then ((sAB (lin3n U t) (lin3n V u)).2 : ℝ)
  else - ev (zvDot (lin3n U t) (lin3n V u))

set_option maxHeartbeats 2000000 in
lemma evalP_bil (kind : ℕ) (U V : Tet) (t u : ℕ × ℕ × ℕ) : evalP (bil kind U V) t u = Fk kind U V t u := by
  have hk : kind = 0 ∨ kind = 1 ∨ (kind ≠ 0 ∧ kind ≠ 1) := by omega
  simp only [evalP, bil, idx9, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, eT, corner, Fk, coefK, sAB]
  generalize dA = A
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := U
  obtain ⟨⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩, ⟨⟨e1, e2⟩, ⟨e3, e4⟩, ⟨e5, e6⟩⟩, ⟨⟨f1, f2⟩, ⟨f3, f4⟩, ⟨f5, f6⟩⟩⟩ := V
  obtain ⟨x, y, z⟩ := t
  obtain ⟨x', y', z'⟩ := u
  obtain ⟨⟨g1, g2⟩, ⟨g3, g4⟩, ⟨g5, g6⟩⟩ := A
  rcases hk with rfl | rfl | ⟨h0, h1⟩
  all_goals simp +decide only [mono, ev, lin3n, lin, zvDot, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul,
    zpNeg, ↓reduceIte, pow_zero, pow_one, mul_one, one_mul, *]
  all_goals push_cast; ring


/-! ## Certificates -/

/-- A certificate term: kind, monomial, coefficient. -/
abbrev CTerm := ℕ × E6 × ZP

def expE (U V : Tet) (c : CTerm) : Poly := (bil c.1 U V).map (fun p => (eAdd c.2.1 p.1, zpMul c.2.2 p.2))

def expand (U V : Tet) (C : List CTerm) : Poly := C.flatMap (expE U V)

lemma evalP_expand (U V : Tet) (C : List CTerm) (t u : ℕ × ℕ × ℕ) :
    evalP (expand U V C) t u = (C.map (fun c => ev c.2.2 * mono c.2.1 t u * Fk c.1 U V t u)).sum := by
  induction C with
  | nil => simp [expand, evalP]
  | cons c C ih =>
    simp only [expand, List.flatMap_cons] at ih ⊢
    rw [evalP_append, ih, expE, evalP_map, evalP_bil, List.map_cons, List.sum_cons]

lemma evalP_pos {P : Poly} (h : P.all (fun p => zNN p.2) = true) (h' : P.any (fun p => zpPos p.2) = true)
    {t u : ℕ × ℕ × ℕ} (ht : pos3 t) (hu : pos3 u) : 0 < evalP P t u := by
  induction P with
  | nil => simp at h'
  | cons p P ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [List.any_cons, Bool.or_eq_true] at h'
    rw [evalP_cons]
    have h0 := evalP_nonneg h.2 t u
    have h1 := mul_nonneg (nn_ev h.1) (mono_nonneg p.1 t u)
    rcases h' with h' | h'
    · have := mul_pos (pos_ev h') (mono_pos p.1 ht hu); linarith
    · have := ih h.2 h'; linarith

/-- The certificate check: terms of kind 2 have coefficient `≥ 0`; some term of kind 2 has coefficient `> 0`, or some
collected coefficient is `> 0`; every collected coefficient is `≥ 0`. -/
def certOK (U V : Tet) (C : List CTerm) : Bool :=
  C.all (fun c => decide (c.1 < 2) || zNN c.2.2) &&
    (C.any (fun c => decide (2 ≤ c.1) && zpPos c.2.2) || (collect (expand U V C)).any (fun p => zpPos p.2)) &&
    (collect (expand U V C)).all (fun p => zNN p.2)


lemma sum_map_nonpos {ι : Type} (L : List ι) (f : ι → ℝ) (h : ∀ x ∈ L, f x ≤ 0) : (L.map f).sum ≤ 0 := by
  induction L with
  | nil => simp
  | cons a L ih =>
    rw [List.map_cons, List.sum_cons]
    have := h a List.mem_cons_self
    have := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    linarith

lemma sum_neg {ι : Type} (L : List ι) (f : ι → ℝ) (h1 : ∀ x ∈ L, f x ≤ 0) (h2 : ∃ x ∈ L, f x < 0) :
    (L.map f).sum < 0 := by
  induction L with
  | nil => simp at h2
  | cons a L ih =>
    rw [List.map_cons, List.sum_cons]
    have hL : (L.map f).sum ≤ 0 := sum_map_nonpos L f (fun x hx => h1 x (List.mem_cons_of_mem _ hx))
    obtain ⟨x, hx, hfx⟩ := h2
    rcases List.mem_cons.mp hx with rfl | hx
    · linarith [h1 x List.mem_cons_self]
    · have := ih (fun y hy => h1 y (List.mem_cons_of_mem _ hy)) ⟨x, hx, hfx⟩
      linarith [h1 a List.mem_cons_self]

/-- **Soundness.** A certificate excludes every coincidence of a point strictly inside `U` with a point strictly
inside `V`. -/
theorem cert_sound {U V : Tet} {C : List CTerm} (hC : certOK U V C = true) {t u : ℕ × ℕ × ℕ} (ht : pos3 t)
    (hu : pos3 u) : ¬ sameDir (lin3n U t) (lin3n V u) := by
  intro hs
  simp only [certOK, Bool.and_eq_true, Bool.or_eq_true] at hC
  obtain ⟨⟨hg, hany⟩, hcol⟩ := hC
  have hz : sAB (lin3n U t) (lin3n V u) = (0, 0) := by
    rw [sAB, hs.1]; simp [zvDot, zvZero, zpAdd, zpMul]
  have hD : 0 < ev (zvDot (lin3n U t) (lin3n V u)) := pos_ev hs.2
  have hterm : ∀ c ∈ C, ev c.2.2 * mono c.2.1 t u * Fk c.1 U V t u ≤ 0 := by
    intro c hc
    have := List.all_eq_true.mp hg c hc
    simp only [Bool.or_eq_true, decide_eq_true_eq] at this
    unfold Fk
    split_ifs with h0 h1
    · rw [hz]; simp
    · rw [hz]; simp
    · rcases this with h | h
      · omega
      · have := nn_ev h
        have := mono_nonneg c.2.1 t u
        have : 0 ≤ ev c.2.2 * mono c.2.1 t u := mul_nonneg (by assumption) (by assumption)
        nlinarith
  have hle : evalP (expand U V C) t u ≤ 0 := by
    rw [evalP_expand]; exact sum_map_nonpos C _ hterm
  rcases hany with hany | hany
  · have hneg : evalP (expand U V C) t u < 0 := by
      rw [evalP_expand]
      apply sum_neg _ _ hterm
      obtain ⟨c, hc, h⟩ := List.any_eq_true.mp hany
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      refine ⟨c, hc, ?_⟩
      unfold Fk
      rw [if_neg (by omega), if_neg (by omega)]
      have := mul_pos (pos_ev h.2) (mono_pos c.2.1 ht hu)
      nlinarith
    have := evalP_nonneg hcol t u
    rw [evalP_collect] at this
    linarith
  · have := evalP_pos hcol hany ht hu
    rw [evalP_collect] at this
    linarith

/-! ## Decoding of the data -/

/-- A term from nine natural numbers: kind, six exponents, the two zigzag codes of the coefficient. -/
def decT (l : List ℕ) : CTerm :=
  (l.getD 0 0, (l.getD 1 0, l.getD 2 0, l.getD 3 0, l.getD 4 0, l.getD 5 0, l.getD 6 0),
    (zdec (l.getD 7 0), zdec (l.getD 8 0)))

def decC (L : List (List ℕ)) : List CTerm := L.map decT

/-- The projected cone of index `j`. -/
def cone (j : ℕ) : Tet := PB.getD j zT

/-- The two halves `t3 ≥ t2` and `t2 ≥ t3` of a cone, as cones of their own:
`lin3n T (a, b, b + c) = lin3n (halfA T) (a, b, c)` and `lin3n T (a, b + c, c) = lin3n (halfB T) (a, b, c)`. -/
def halfA (T : Tet) : Tet := (T.1, zvAdd T.2.1 T.2.2, T.2.2)
def halfB (T : Tet) : Tet := (T.1, T.2.1, zvAdd T.2.1 T.2.2)

lemma lin_halfA (T : Tet) (a b c : ℕ) : lin3n T (a, b, b + c) = lin3n (halfA T) (a, b, c) := by
  obtain ⟨T1, T2, T3⟩ := T
  simp only [halfA]
  zvring'

lemma lin_halfB (T : Tet) (a b c : ℕ) : lin3n T (a, b + c, c) = lin3n (halfB T) (a, b, c) := by
  obtain ⟨T1, T2, T3⟩ := T
  simp only [halfB]
  zvring'

/-- A point of the segment `t2 = t3` of a cone whose corner `T.1` and `T.2.1 + T.2.2` lie in one mirror plane is in
that mirror plane. -/
lemma mirror_seg {T : Tet} (hm : mir2 T.1 (zvAdd T.2.1 T.2.2) = true) (a b : ℕ) : inMirror (lin3n T (a, b, b)) := by
  obtain ⟨bv, hb, hb2⟩ := List.any_eq_true.mp hm
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hb2
  refine ⟨bv, hb, ?_⟩
  obtain ⟨T1, T2, T3⟩ := T
  simp only at hb2
  rw [cross_lin, lin_qq, ← cross_add, hb2.1, hb2.2, zero_comb]

/-- The certificate check for a pair of cones whose first cone is split into its two halves along a mirror segment. -/
def halvesOK (U V : Tet) (C1 C2 : List CTerm) : Bool :=
  mir2 U.1 (zvAdd U.2.1 U.2.2) && certOK (halfA U) V C1 && certOK (halfB U) V C2

theorem halves_sound {U V : Tet} {C1 C2 : List CTerm} (hC : halvesOK U V C1 C2 = true) {t u : ℕ × ℕ × ℕ}
    (ht : pos3 t) (hu : pos3 u) (hm : ¬ inMirror (lin3n U t)) : ¬ sameDir (lin3n U t) (lin3n V u) := by
  simp only [halvesOK, Bool.and_eq_true] at hC
  obtain ⟨⟨hmir, h1⟩, h2⟩ := hC
  obtain ⟨a, b, c⟩ := t
  obtain ⟨ha, hb, hc⟩ := ht
  simp only at ha hb hc
  rcases Nat.lt_trichotomy c b with hcb | rfl | hbc
  · obtain ⟨d, rfl⟩ : ∃ d, b = d + c := ⟨b - c, by omega⟩
    rw [lin_halfB]
    exact cert_sound h2 ⟨ha, by simp only; omega, hc⟩ hu
  · exact absurd (mirror_seg hmir a c) hm
  · obtain ⟨d, rfl⟩ : ∃ d, c = b + d := ⟨c - b, by omega⟩
    rw [lin_halfA]
    exact cert_sound h1 ⟨ha, hb, by simp only; omega⟩ hu

/-- A witness: both triples positive, the first point in no mirror plane, the two points in one class. -/
def witOK (U V : Tet) (t u : ℕ × ℕ × ℕ) : Bool :=
  decide (1 ≤ t.1) && decide (1 ≤ t.2.1) && decide (1 ≤ t.2.2) && decide (1 ≤ u.1) && decide (1 ≤ u.2.1) &&
    decide (1 ≤ u.2.2) && bdG.all (fun b => !decide (zvCross (lin3n U t) b = zvZero)) &&
    decide (zvCross (lin3n U t) (lin3n V u) = zvZero) && zpPos (zvDot (lin3n U t) (lin3n V u))

/-- The window `W(j, i)` is non-empty: a ray strictly inside cone `j`, in no mirror plane, shares its class with a ray
strictly inside cone `i`. -/
def win (j i : ℕ) : Prop :=
  ∃ t u : ℕ × ℕ × ℕ, pos3 t ∧ pos3 u ∧ ¬ inMirror (lin3n (cone j) t) ∧ sameDir (lin3n (cone j) t) (lin3n (cone i) u)

theorem win_of_wit {j i : ℕ} {t u : ℕ × ℕ × ℕ} (h : witOK (cone j) (cone i) t u = true) : win j i := by
  simp only [witOK, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.not_eq_true',
    decide_eq_false_iff_not] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, hm⟩, hc⟩, hp⟩ := h
  refine ⟨t, u, ⟨h1, h2, h3⟩, ⟨h4, h5, h6⟩, ?_, hc, hp⟩
  rintro ⟨b, hb, hb2⟩
  exact hm b hb hb2

theorem not_win_of_cert {j i : ℕ} {C : List CTerm} (h : certOK (cone j) (cone i) C = true) : ¬ win j i := by
  rintro ⟨t, u, ht, hu, -, hs⟩
  exact cert_sound h ht hu hs

theorem not_win_of_halves {j i : ℕ} {C1 C2 : List CTerm} (h : halvesOK (cone j) (cone i) C1 C2 = true) :
    ¬ win j i := by
  rintro ⟨t, u, ht, hu, hm, hs⟩
  exact halves_sound h ht hu hm hs

/-! ## One entry of the data -/

/-- The triple of a list. -/
def tr3 (l : List ℕ) : ℕ × ℕ × ℕ := (l.getD 0 0, l.getD 1 0, l.getD 2 0)

/-- The check of one entry `(j, i, tag, L1, L2)`: a witness `[t, u]` (tag 0), an emptiness certificate `L1` (tag 1),
or certificates `L1`, `L2` on the two halves of cone `j` (tag 2). -/
def entOK (x : ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)) : Bool :=
  if x.2.2.1 = 0 then witOK (cone x.1) (cone x.2.1) (tr3 (x.2.2.2.1.getD 0 [])) (tr3 (x.2.2.2.1.getD 1 []))
  else if x.2.2.1 = 1 then certOK (cone x.1) (cone x.2.1) (decC x.2.2.2.1)
  else halvesOK (cone x.1) (cone x.2.1) (decC x.2.2.2.1) (decC x.2.2.2.2)

theorem entOK_win {x : ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)} (h : entOK x = true) (h0 : x.2.2.1 = 0) :
    win x.1 x.2.1 := by
  rw [entOK, if_pos h0] at h
  exact win_of_wit h

theorem entOK_not_win {x : ℕ × ℕ × ℕ × List (List ℕ) × List (List ℕ)} (h : entOK x = true) (h0 : x.2.2.1 ≠ 0) :
    ¬ win x.1 x.2.1 := by
  rw [entOK, if_neg h0] at h
  split_ifs at h
  · exact not_win_of_cert h
  · exact not_win_of_halves h

end DodAngles
