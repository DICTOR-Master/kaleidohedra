module

public import DodAngles.WinCert

@[expose] public section

/-!
# Proposition 5 of the paper (property S): definitions, Proposition 5(a), and the certificate checks

For an ordered pair of cones `(U, V)` let `a_kl + b_kl φ = (U_k × V_l) · A` (exact, `mA`, `mB`). For the cones of the
exact model these are, up to positive factors of the rows and columns, the matrices `B0`, `B1` of the proof of
Theorem 3 of the paper (the corners are projected along the axis, which multiplies every `det(A, X, Y)` by
`(A · A)² = 9`); property (S) does not change under such factors.

* `propS_sound` (**Proposition 5(a)**): if some real combination `x a + y b` has no negative entry and is not 0, no
  ray strictly inside `U` lies in the class of a ray strictly inside `V`.
* `isLin_iff`: `isLin` (all four coefficients of the cubic vanish) iff `det(a + x b) = 0` for every rational `x`.
* `propS_of_sOK`: (S) from an exact `(x, y) ∈ ℤ²`; `not_propS_of_stOK`: not (S) from a Stiemke vector, `λ_kl ≥ 1` with
  `Σ λ_kl (a_kl, b_kl) = 0`.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

def mA (U V : Tet) (q : ℕ) : ℤ := (sAB (corner U (q / 3)) (corner V (q % 3))).1
def mB (U V : Tet) (q : ℕ) : ℤ := (sAB (corner U (q / 3)) (corner V (q % 3))).2

/-- Property (S): some real combination `x a + y b` has no negative entry and is not 0. -/
def propS (U V : Tet) : Prop :=
  ∃ x y : ℝ, (∀ q < 9, 0 ≤ x * mA U V q + y * mB U V q) ∧ (∃ q < 9, 0 < x * mA U V q + y * mB U V q)

lemma sum9 (f : ℕ → ℝ) : ((List.range 9).map f).sum = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 := by
  simp only [List.range_succ, List.range_zero, List.map_append, List.map_cons, List.map_nil, List.sum_append,
    List.sum_cons, List.sum_nil, List.nil_append]
  ring

lemma sum9z (f : ℕ → ℤ) : ((List.range 9).map f).sum = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 := by
  simp only [List.range_succ, List.range_zero, List.map_append, List.map_cons, List.map_nil, List.sum_append,
    List.sum_cons, List.sum_nil, List.nil_append]
  ring

lemma lt9 {q : ℕ} (h : q < 9) : q = 0 ∨ q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 ∨ q = 5 ∨ q = 6 ∨ q = 7 ∨ q = 8 := by omega

/-- The two forms `E_a`, `E_b` at `(t, u)`, as sums over the nine entries. -/
lemma bil_sum (kind : ℕ) (hk : kind < 2) (U V : Tet) (t u : ℕ × ℕ × ℕ) :
    evalP (bil kind U V) t u = ((List.range 9).map (fun q =>
      ((if kind = 0 then mA U V q else mB U V q : ℤ) : ℝ) * mono (eT (q / 3) (q % 3)) t u)).sum := by
  rw [sum9]
  have : kind = 0 ∨ kind = 1 := by omega
  rcases this with rfl | rfl
  all_goals simp +decide only [evalP, bil, idx9, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, coefK,
    mA, mB, ev, ↓reduceIte, Int.cast_zero, zero_mul, add_zero]
  all_goals ring

/-- **Proposition 5(a).** -/
theorem propS_sound {U V : Tet} (h : propS U V) {t u : ℕ × ℕ × ℕ} (ht : pos3 t) (hu : pos3 u) :
    ¬ sameDir (lin3n U t) (lin3n V u) := by
  intro hs
  obtain ⟨x, y, hall, q0, hq0, hpos⟩ := h
  have hz : sAB (lin3n U t) (lin3n V u) = (0, 0) := by
    rw [sAB, hs.1]; simp [zvDot, zvZero, zpAdd, zpMul]
  have e0 := evalP_bil 0 U V t u
  have e1 := evalP_bil 1 U V t u
  simp only [Fk, hz, ↓reduceIte, one_ne_zero, Int.cast_zero] at e0 e1
  rw [bil_sum 0 (by omega)] at e0
  rw [bil_sum 1 (by omega)] at e1
  simp only [↓reduceIte, one_ne_zero] at e0 e1
  set f : ℕ → ℝ := fun q => (x * mA U V q + y * mB U V q) * mono (eT (q / 3) (q % 3)) t u with hf
  have hsum : ((List.range 9).map f).sum = 0 := by
    rw [sum9] at e0 e1 ⊢
    simp only [hf]
    linear_combination x * e0 + y * e1
  have hnn : ∀ z ∈ (List.range 9).map f, 0 ≤ z := by
    intro z hz'
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hz'
    exact mul_nonneg (hall q (List.mem_range.mp hq)) (mono_nonneg _ _ _)
  have hle := List.single_le_sum hnn (f q0) (List.mem_map.mpr ⟨q0, List.mem_range.mpr hq0, rfl⟩)
  have := mul_pos hpos (mono_pos (eT (q0 / 3) (q0 % 3)) ht hu)
  simp only [hf] at hle
  linarith

/-! ## Linear pairs: `det(a + x b) ≡ 0` -/

def det3 (m : ℕ → ℚ) : ℚ :=
  m 0 * (m 4 * m 8 - m 5 * m 7) - m 1 * (m 3 * m 8 - m 5 * m 6) + m 2 * (m 3 * m 7 - m 4 * m 6)

/-- `det(a + x b)`. -/
def detP (U V : Tet) (x : ℚ) : ℚ := det3 (fun q => (mA U V q : ℚ) + x * mB U V q)

/-- The four coefficients of the cubic `det(a + x b)`. -/
def dcoef (a b : ℕ → ℚ) : ℚ × ℚ × ℚ × ℚ :=
  (det3 a,
   det3 (fun q => if q < 3 then b q else a q) + det3 (fun q => if 3 ≤ q ∧ q < 6 then b q else a q) +
     det3 (fun q => if 6 ≤ q then b q else a q),
   det3 (fun q => if q < 3 then a q else b q) + det3 (fun q => if 3 ≤ q ∧ q < 6 then a q else b q) +
     det3 (fun q => if 6 ≤ q then a q else b q),
   det3 b)

lemma det3_expand (a b : ℕ → ℚ) (x : ℚ) : det3 (fun q => a q + x * b q) =
    (dcoef a b).1 + (dcoef a b).2.1 * x + (dcoef a b).2.2.1 * x ^ 2 + (dcoef a b).2.2.2 * x ^ 3 := by
  simp +decide only [det3, dcoef, ↓reduceIte]
  ring

/-- The pair is linear: all four coefficients of `det(a + x b)` vanish. -/
def isLin (U V : Tet) : Bool := decide (dcoef (fun q => (mA U V q : ℚ)) (fun q => (mB U V q : ℚ)) = (0, 0, 0, 0))

theorem isLin_iff (U V : Tet) : isLin U V = true ↔ ∀ x : ℚ, detP U V x = 0 := by
  have hx : ∀ x : ℚ, detP U V x = _ := fun x => det3_expand (fun q => (mA U V q : ℚ)) (fun q => (mB U V q : ℚ)) x
  simp only [isLin, decide_eq_true_eq, hx]
  generalize dcoef (fun q => (mA U V q : ℚ)) (fun q => (mB U V q : ℚ)) = d
  obtain ⟨c0, c1, c2, c3⟩ := d
  simp only [Prod.mk.injEq]
  constructor
  · rintro ⟨rfl, rfl, rfl, rfl⟩ x; ring
  · intro h
    have a0 := h 0
    have a1 := h 1
    have a2 := h (-1)
    have a3 := h 2
    norm_num at a0 a1 a2 a3
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith


/-! ## Certificates for (S) and for its failure -/

/-- `(x, y)` is an (S) combination. -/
def sOK (U V : Tet) (x y : ℤ) : Bool :=
  (List.range 9).all (fun q => decide (0 ≤ x * mA U V q + y * mB U V q)) &&
    (List.range 9).any (fun q => decide (0 < x * mA U V q + y * mB U V q))

theorem propS_of_sOK {U V : Tet} {x y : ℤ} (h : sOK U V x y = true) : propS U V := by
  simp only [sOK, Bool.and_eq_true, List.all_eq_true, List.any_eq_true, List.mem_range, decide_eq_true_eq] at h
  obtain ⟨h1, q, hq, h2⟩ := h
  refine ⟨x, y, fun q hq => ?_, q, hq, ?_⟩
  · have := h1 q hq; exact_mod_cast this
  · exact_mod_cast h2

/-- A Stiemke vector: all entries `≥ 1`, `Σ λ_q a_q = Σ λ_q b_q = 0`. -/
def stOK (U V : Tet) (l : List ℕ) : Bool :=
  (List.range 9).all (fun q => decide (1 ≤ l.getD q 0)) &&
    decide (((List.range 9).map (fun q => (l.getD q 0 : ℤ) * mA U V q)).sum = 0) &&
    decide (((List.range 9).map (fun q => (l.getD q 0 : ℤ) * mB U V q)).sum = 0)

theorem not_propS_of_stOK {U V : Tet} {l : List ℕ} (h : stOK U V l = true) : ¬ propS U V := by
  rintro ⟨x, y, hall, q0, hq0, hpos⟩
  simp only [stOK, Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at h
  obtain ⟨⟨hl, ha⟩, hb⟩ := h
  set f : ℕ → ℝ := fun q => (l.getD q 0 : ℝ) * (x * mA U V q + y * mB U V q) with hf
  have ha' : (((List.range 9).map (fun q => (l.getD q 0 : ℤ) * mA U V q)).sum : ℝ) = 0 := by exact_mod_cast ha
  have hb' : (((List.range 9).map (fun q => (l.getD q 0 : ℤ) * mB U V q)).sum : ℝ) = 0 := by exact_mod_cast hb
  have hsum : ((List.range 9).map f).sum = 0 := by
    rw [sum9z] at ha hb
    rw [sum9]
    simp only [hf]
    have ha2 : ((l.getD 0 0 : ℤ) * mA U V 0 + l.getD 1 0 * mA U V 1 + l.getD 2 0 * mA U V 2 + l.getD 3 0 * mA U V 3 +
      l.getD 4 0 * mA U V 4 + l.getD 5 0 * mA U V 5 + l.getD 6 0 * mA U V 6 + l.getD 7 0 * mA U V 7 +
      l.getD 8 0 * mA U V 8 : ℝ) = 0 := by exact_mod_cast ha
    have hb2 : ((l.getD 0 0 : ℤ) * mB U V 0 + l.getD 1 0 * mB U V 1 + l.getD 2 0 * mB U V 2 + l.getD 3 0 * mB U V 3 +
      l.getD 4 0 * mB U V 4 + l.getD 5 0 * mB U V 5 + l.getD 6 0 * mB U V 6 + l.getD 7 0 * mB U V 7 +
      l.getD 8 0 * mB U V 8 : ℝ) = 0 := by exact_mod_cast hb
    push_cast at ha2 hb2
    linear_combination x * ha2 + y * hb2
  have hnn : ∀ z ∈ (List.range 9).map f, 0 ≤ z := by
    intro z hz'
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hz'
    exact mul_nonneg (by positivity) (hall q (List.mem_range.mp hq))
  have hle := List.single_le_sum hnn (f q0) (List.mem_map.mpr ⟨q0, List.mem_range.mpr hq0, rfl⟩)
  have h1 : (1 : ℝ) ≤ l.getD q0 0 := by exact_mod_cast hl q0 hq0
  have : 0 < f q0 := by simp only [hf]; exact mul_pos (by linarith) hpos
  linarith

/-- The check of one entry `(j, i, tag, x, y, λ, w)` of the data of Proposition 5: tag 0 linear; tag 1 quadratic with
the (S) combination of zigzag codes `x, y`; tag 2 quadratic with the Stiemke vector `λ` (the window flag `w` is checked
against Theorem 4(a) in `PropS`). -/
def pOK (x : ℕ × ℕ × ℕ × ℕ × ℕ × List ℕ × ℕ) : Bool :=
  if x.2.2.1 = 0 then isLin (cone x.1) (cone x.2.1)
  else if x.2.2.1 = 1 then !isLin (cone x.1) (cone x.2.1) && sOK (cone x.1) (cone x.2.1) (zdec x.2.2.2.1) (zdec x.2.2.2.2.1)
  else !isLin (cone x.1) (cone x.2.1) && stOK (cone x.1) (cone x.2.1) x.2.2.2.2.2.1

end DodAngles
