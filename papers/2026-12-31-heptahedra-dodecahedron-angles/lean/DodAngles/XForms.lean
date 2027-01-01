import DodAngles.XCert

/-!
# Theorem 3, Half 2, the divisibility: the level of the partner divides the value of a quadratic form

For two of the 48 middle cones `T, W` and triples `t, u` whose points point the same way round the axis:

* `level_dvd`: the level of the primitive triple of `u` divides `qF T W t₀`, `t₀` the primitive triple of `t`;
* `opp_no`: no such `t, u` exist if all corner products of `T, W` are `≤ 0`;
* `spec_zero`: if `T = W` and `t, u` are not proportional, the special form of `T` is zero at `t`;
* `axis_zero`: a point of `T` in the class of a point of the axis cone of `g` is a zero of `qF T (g₁, g₂, 0)`.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

open Cnt (edges toZ Quad)

/-! ## The forms are quadratic -/

lemma LF_line (T : Tet) (V : ZV) (t e : ℤ × ℤ × ℤ) (v : ℤ) :
    LF T V (t.1 + v * e.1, t.2.1 + v * e.2.1, t.2.2 + v * e.2.2) =
      ((LF T V t).1 + v * (LF T V e).1, (LF T V t).2 + v * (LF T V e).2) := by
  simp only [LF, Prod.mk.injEq]
  constructor <;> ring

lemma quad_qF (T W : Tet) : Quad (qF T W) := by
  intro t e v
  have h1 : (t.1 + e.1, t.2.1 + e.2.1, t.2.2 + e.2.2) = (t.1 + 1 * e.1, t.2.1 + 1 * e.2.1, t.2.2 + 1 * e.2.2) := by
    simp only [one_mul]
  rw [h1]
  simp only [qF, LF_line]
  generalize LF T W.1 t = a
  generalize LF T W.2.1 t = b
  generalize LF T W.2.2 t = c
  generalize LF T W.1 e = a'
  generalize LF T W.2.1 e = b'
  generalize LF T W.2.2 e = c'
  ring

lemma quad_specQ (e : ℤ × ℤ × ℤ) : Quad (specQ e) := by
  rintro ⟨x, y, z⟩ ⟨e1, e2, e3⟩ v
  simp only [specQ]
  ring

/-! ## The partner equations -/

lemma ev_dot_neg {T W : Tet} (h : opp T W = true) (t u : ℕ × ℕ × ℕ) : ev (zvDot (lin3n T t) (lin3n W u)) ≤ 0 := by
  have comm : ∀ U V : ZV, ev (zvDot U V) = ev (zvDot V U) := fun U V => by rw [ev_dot, ev_dot]; ring
  have h1 : ∀ U ∈ [T.1, T.2.1, T.2.2], ev (zvDot U (lin3n W u)) ≤ 0 := by
    intro U hU
    have hU' := List.all_eq_true.mp (List.all_eq_true.mp h U hU)
    have a1 := np_ev (hU' W.1 (by simp))
    have a2 := np_ev (hU' W.2.1 (by simp))
    have a3 := np_ev (hU' W.2.2 (by simp))
    rw [comm, lin3n, ev_dot_lin, comm W.1, comm W.2.1, comm W.2.2]
    have b1 := mul_nonneg (Nat.cast_nonneg (α := ℝ) u.1) (neg_nonneg.mpr a1)
    have b2 := mul_nonneg (Nat.cast_nonneg (α := ℝ) u.2.1) (neg_nonneg.mpr a2)
    have b3 := mul_nonneg (Nat.cast_nonneg (α := ℝ) u.2.2) (neg_nonneg.mpr a3)
    linarith
  generalize lin3n W u = Y at h1 ⊢
  have a1 := h1 T.1 (by simp)
  have a2 := h1 T.2.1 (by simp)
  have a3 := h1 T.2.2 (by simp)
  rw [lin3n, ev_dot_lin]
  have b1 := mul_nonneg (Nat.cast_nonneg (α := ℝ) t.1) (neg_nonneg.mpr a1)
  have b2 := mul_nonneg (Nat.cast_nonneg (α := ℝ) t.2.1) (neg_nonneg.mpr a2)
  have b3 := mul_nonneg (Nat.cast_nonneg (α := ℝ) t.2.2) (neg_nonneg.mpr a3)
  linarith

/-- Two cones all of whose corner products are `≤ 0` share no class. -/
theorem opp_no {T W : Tet} (h : opp T W = true) (t u : ℕ × ℕ × ℕ) : ¬ sameDir (lin3n T t) (lin3n W u) := by
  intro hs
  have h1 := pos_ev hs.2
  have h2 := ev_dot_neg h t u
  linarith

lemma sA_lin (T : Tet) (V : ZV) (t : ℕ × ℕ × ℕ) : sA (lin3n T t) V = LF T V (toZ t) := by
  obtain ⟨T1, T2, T3⟩ := T
  obtain ⟨x, y, z⟩ := t
  have hadd : ∀ X Y : ZV, sA (zvAdd X Y) V = zpAdd (sA X V) (sA Y V) := by
    rintro ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩ ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩
    obtain ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩ := V
    unfold sA
    generalize dA = A
    obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
    simp only [zvDot, zvCross, zvAdd, zpAdd, zpSub, zpMul, Prod.mk.injEq]
    constructor <;> ring
  have hsm : ∀ (k : ℤ) (X : ZV), sA (zvZsmul k X) V = zpZsmul k (sA X V) := by
    rintro k ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩
    obtain ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩ := V
    unfold sA
    generalize dA = A
    obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
    simp only [zvDot, zvCross, zvZsmul, zpZsmul, zpAdd, zpSub, zpMul, Prod.mk.injEq]
    constructor <;> ring
  simp only [lin3n, lin, hadd, hsm, LF, Cnt.toZ, zpAdd, zpZsmul]

/-- The product of the cross product of two points with the axis vector, in the forms `LF`. -/
lemma dot_cross_LF (T W : Tet) (t u : ℕ × ℕ × ℕ) :
    zvDot (zvCross (lin3n T t) (lin3n W u)) dA =
      ((u.1 : ℤ) * (LF T W.1 (toZ t)).1 + u.2.1 * (LF T W.2.1 (toZ t)).1 + u.2.2 * (LF T W.2.2 (toZ t)).1,
        (u.1 : ℤ) * (LF T W.1 (toZ t)).2 + u.2.1 * (LF T W.2.1 (toZ t)).2 + u.2.2 * (LF T W.2.2 (toZ t)).2) := by
  rw [← sA_lin, ← sA_lin, ← sA_lin]
  change sA (lin3n T t) (lin3n W u) = _
  generalize lin3n T t = X
  rw [sA_anti (lin3n W u) X, sA_lin, sA_anti W.1 X, sA_anti W.2.1 X, sA_anti W.2.2 X]
  simp only [LF, Cnt.toZ, zpNeg, Prod.mk.injEq]
  constructor <;> ring

/-- The content of a triple. -/
def cont (t : ℕ × ℕ × ℕ) : ℕ := Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2)
/-- The sum of a triple. -/
def lev (t : ℕ × ℕ × ℕ) : ℕ := t.1 + t.2.1 + t.2.2
/-- The primitive triple of a triple. -/
def prim (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (t.1 / cont t, t.2.1 / cont t, t.2.2 / cont t)

lemma cont_dvd (t : ℕ × ℕ × ℕ) : cont t ∣ t.1 ∧ cont t ∣ t.2.1 ∧ cont t ∣ t.2.2 :=
  ⟨Nat.gcd_dvd_left _ _, (Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_left _ _),
    (Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_right _ _)⟩

lemma cont_mul_prim (t : ℕ × ℕ × ℕ) :
    cont t * (prim t).1 = t.1 ∧ cont t * (prim t).2.1 = t.2.1 ∧ cont t * (prim t).2.2 = t.2.2 :=
  ⟨Nat.mul_div_cancel' (cont_dvd t).1, Nat.mul_div_cancel' (cont_dvd t).2.1, Nat.mul_div_cancel' (cont_dvd t).2.2⟩

lemma lev_prim (t : ℕ × ℕ × ℕ) : cont t * lev (prim t) = lev t := by
  obtain ⟨h1, h2, h3⟩ := cont_mul_prim t
  unfold lev
  rw [Nat.mul_add, Nat.mul_add, h1, h2, h3]

/-- **The divisibility.** If the points of `T` at `t` and of `W` at `u` point the same way round the axis, the level of
the primitive triple of `u` divides the value of `qF T W` at the primitive triple of `t`. -/
theorem level_dvd {T W : Tet} {t u : ℕ × ℕ × ℕ} (ht : 0 < t.1) (hu : 0 < u.1)
    (h : sameDir (lin3n T t) (lin3n W u)) : ((lev (prim u) : ℕ) : ℤ) ∣ qF T W (toZ (prim t)) := by
  have he := cross_eqs h
  rw [dot_cross_LF] at he
  simp only [Prod.mk.injEq] at he
  obtain ⟨e1, e2⟩ := he
  have hct : 0 < cont t := Nat.gcd_pos_of_pos_left _ ht
  have hcu : 0 < cont u := Nat.gcd_pos_of_pos_left _ hu
  have hsc : ∀ V : ZV, LF T V (toZ t) =
      ((cont t : ℤ) * (LF T V (toZ (prim t))).1, (cont t : ℤ) * (LF T V (toZ (prim t))).2) := by
    intro V
    obtain ⟨h1, h2, h3⟩ := cont_mul_prim t
    have h1' : (t.1 : ℤ) = cont t * (prim t).1 := by exact_mod_cast h1.symm
    have h2' : (t.2.1 : ℤ) = cont t * (prim t).2.1 := by exact_mod_cast h2.symm
    have h3' : (t.2.2 : ℤ) = cont t * (prim t).2.2 := by exact_mod_cast h3.symm
    simp only [LF, Cnt.toZ]
    rw [h1', h2', h3']
    simp only [Prod.mk.injEq]
    constructor <;> ring
  rw [hsc W.1, hsc W.2.1, hsc W.2.2] at e1 e2
  simp only at e1 e2
  have hct' : (cont t : ℤ) ≠ 0 := by exact_mod_cast hct.ne'
  unfold qF
  generalize LF T W.1 (toZ (prim t)) = a at *
  generalize LF T W.2.1 (toZ (prim t)) = b at *
  generalize LF T W.2.2 (toZ (prim t)) = c at *
  have e1' : (u.1 : ℤ) * a.1 + u.2.1 * b.1 + u.2.2 * c.1 = 0 := by
    apply mul_left_cancel₀ hct'; linear_combination e1
  have e2' : (u.1 : ℤ) * a.2 + u.2.1 * b.2 + u.2.2 * c.2 = 0 := by
    apply mul_left_cancel₀ hct'; linear_combination e2
  set Q := (b.1 * c.2 - c.1 * b.2) + (c.1 * a.2 - a.1 * c.2) + (a.1 * b.2 - b.1 * a.2) with hQ
  have d1 : ((lev u : ℕ) : ℤ) ∣ Q * u.1 := by
    refine ⟨b.1 * c.2 - c.1 * b.2, ?_⟩
    unfold lev; push_cast; rw [hQ]
    linear_combination (b.2 - c.2) * e1' + (c.1 - b.1) * e2'
  have d2 : ((lev u : ℕ) : ℤ) ∣ Q * u.2.1 := by
    refine ⟨c.1 * a.2 - a.1 * c.2, ?_⟩
    unfold lev; push_cast; rw [hQ]
    linear_combination (c.2 - a.2) * e1' + (a.1 - c.1) * e2'
  have d3 : ((lev u : ℕ) : ℤ) ∣ Q * u.2.2 := by
    refine ⟨a.1 * b.2 - b.1 * a.2, ?_⟩
    unfold lev; push_cast; rw [hQ]
    linear_combination (a.2 - b.2) * e1' + (b.1 - a.1) * e2'
  have n1 : lev u ∣ Q.natAbs * u.1 := by
    have := Int.natAbs_dvd_natAbs.mpr d1; rwa [Int.natAbs_mul, Int.natAbs_natCast, Int.natAbs_natCast] at this
  have n2 : lev u ∣ Q.natAbs * u.2.1 := by
    have := Int.natAbs_dvd_natAbs.mpr d2; rwa [Int.natAbs_mul, Int.natAbs_natCast, Int.natAbs_natCast] at this
  have n3 : lev u ∣ Q.natAbs * u.2.2 := by
    have := Int.natAbs_dvd_natAbs.mpr d3; rwa [Int.natAbs_mul, Int.natAbs_natCast, Int.natAbs_natCast] at this
  have hg : lev u ∣ Q.natAbs * cont u := by
    have := Nat.dvd_gcd n1 (Nat.dvd_gcd n2 n3)
    rwa [Nat.gcd_mul_left, Nat.gcd_mul_left] at this
  rw [← lev_prim u, mul_comm (cont u)] at hg
  exact Int.natCast_dvd.mpr (Nat.dvd_of_mul_dvd_mul_right hcu hg)

/-- A point of `T` in the class of a point of the open sector of `g`: a zero of `qF T (g₁, g₂, 0)`. -/
theorem axis_zero {T : Tet} {g : ZV × ZV} {t : ℕ × ℕ × ℕ} {p q : ℕ} (hp : 1 ≤ p)
    (h : sameDir (lin3n T t) (Dod.comb g (p, q))) : qF T (g.1, g.2, zvZero) (toZ t) = 0 := by
  have hc : Dod.comb g (p, q) = lin3n (g.1, g.2, zvZero) (p, q, 0) := by zvring'
  rw [hc] at h
  have he := cross_eqs h
  rw [dot_cross_LF] at he
  have hz : LF T zvZero (toZ t) = (0, 0) := by simp [LF, sA, zvDot, zvCross, zvZero, zpAdd, zpSub, zpMul]
  simp only [Prod.mk.injEq] at he
  obtain ⟨e1, e2⟩ := he
  unfold qF
  simp only [hz] at e1 e2 ⊢
  generalize LF T g.1 (toZ t) = a at *
  generalize LF T g.2 (toZ t) = b at *
  have hp' : (p : ℤ) ≠ 0 := by exact_mod_cast (by omega : p ≠ 0)
  apply mul_left_cancel₀ hp'
  push_cast at e1 e2
  linear_combination b.2 * e1 - b.1 * e2

/-- Two non-proportional triples of one cone with points in one class: zeros of the special form. -/
theorem spec_zero {T : Tet} {t u : ℕ × ℕ × ℕ} (h : sameDir (lin3n T t) (lin3n T u)) (hd : crossN t u ≠ (0, 0, 0)) :
    specQ (eVec T) (toZ t) = 0 := by
  have hdot := dot_cross_lin T t u
  rw [cross_eqs h] at hdot
  simp only [Prod.mk.injEq] at hdot
  obtain ⟨ha, hb⟩ := hdot
  obtain ⟨x, y, z⟩ := t
  obtain ⟨x', y', z'⟩ := u
  have et := dot_e_zero _ _ _ _ _ _ _ _ _ (x : ℤ) y z ha.symm hb.symm (by simp only [crossN]; ring) hd
  have : (x : ℤ) * (eVec T).1 + y * (eVec T).2.1 + z * (eVec T).2.2 = 0 := by simp only [eVec]; linarith
  simp only [specQ, Cnt.toZ, this]
  norm_num

end DodAngles

#print axioms DodAngles.level_dvd
#print axioms DodAngles.axis_zero
#print axioms DodAngles.spec_zero
