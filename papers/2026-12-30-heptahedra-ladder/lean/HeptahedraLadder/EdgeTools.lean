module

public import Mathlib
public import DehnCanon.Dehn5Edges

@[expose] public section

/-!
# Tools for reading the edges of a convex solid from its corners and faces

Used by `C60Edges` and `FlatEdges` to apply the Dehn Canon's edge reading `IsEdgeData.dehnSet_eq` (study 5,
`DehnCanon/Dehn5Edges.lean`, copied byte-for-byte with its imports into `DehnCanon/`) to the C60 Heptahedron and to
the flat T, C and D pieces.

Copied with their proofs unchanged from the Dehn Canon (DICTO, Palomar PALOMAR-2026-11-20-000003):
`inner3'`, `ind3`, `nonneg_of_comb3` (study 5, `DehnCanon/Dehn5Fuji.lean`) and `false_of_comb` (study 7,
`DehnCanon/Dehn7Dodeca.lean`), here in the namespace `HeptahedraLadder.EdgeTools`.

New here: `theta_eq_zero_of_gram` (two faces whose normals make an angle with `4 cos² ∈ {0, 1, 2, 3}` meet at a
rational multiple of π, so the edge adds nothing; from the Canon's `theta_pair` and `angle_mem_ratPi_of_gram`),
`div_sqrt_eq`, `term_of_zero`, and `sqrt5_gt`, `sqrt5_lt` with their analogues for √2.

With Claude (Anthropic). No `sorry`.
-/

open scoped RealInnerProductSpace
open Set Module TensorProduct DehnCanon.Library

namespace HeptahedraLadder.EdgeTools

/-! ### Copied from the Dehn Canon (unchanged) -/

/-- The inner product of ℝ³ in coordinates. -/
lemma inner3' (x v : R3) : ⟪x, v⟫ = x 0 * v 0 + x 1 * v 1 + x 2 * v 2 := by
  simp [EuclideanSpace.inner_eq_star_dotProduct, Fin.sum_univ_three, dotProduct]; ring

/-- Three vectors of ℝ³ with nonzero determinant `D` have no common perpendicular direction. -/
lemma ind3 {x y z : R3} {D : ℝ}
    (hD : x 0 * (y 1 * z 2 - y 2 * z 1) - x 1 * (y 0 * z 2 - y 2 * z 0) + x 2 * (y 0 * z 1 - y 1 * z 0) = D)
    (hD0 : D ≠ 0) (v : R3) (h1 : ⟪x, v⟫ = 0) (h2 : ⟪y, v⟫ = 0) (h3 : ⟪z, v⟫ = 0) : v = 0 := by
  rw [inner3'] at h1 h2 h3
  have e0 : D * v 0 = 0 := by
    rw [← hD]
    linear_combination (y 1 * z 2 - y 2 * z 1) * h1 - (x 1 * z 2 - x 2 * z 1) * h2 +
      (x 1 * y 2 - x 2 * y 1) * h3
  have e1 : D * v 1 = 0 := by
    rw [← hD]
    linear_combination -(y 0 * z 2 - y 2 * z 0) * h1 + (x 0 * z 2 - x 2 * z 0) * h2 -
      (x 0 * y 2 - x 2 * y 0) * h3
  have e2 : D * v 2 = 0 := by
    rw [← hD]
    linear_combination (y 0 * z 1 - y 1 * z 0) * h1 - (x 0 * z 1 - x 1 * z 0) * h2 +
      (x 0 * y 1 - x 1 * y 0) * h3
  ext k
  fin_cases k
  · exact (mul_eq_zero.1 e0).resolve_left hD0
  · exact (mul_eq_zero.1 e1).resolve_left hD0
  · exact (mul_eq_zero.1 e2).resolve_left hD0

/-- `u ≥ 0` from a combination with coefficients ≥ 0 of three numbers ≥ 0. -/
lemma nonneg_of_comb3 {u A B C a b c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hA : 0 ≤ A)
    (hB : 0 ≤ B) (hC : 0 ≤ C) (h : u = a * A + b * B + c * C) : 0 ≤ u := by
  rw [h]; exact add_nonneg (add_nonneg (mul_nonneg ha hA) (mul_nonneg hb hB)) (mul_nonneg hc hC)

section farkas

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Two faces with no common point.** If `a nᵢ + a' nⱼ = μ₁ n_c₁ + μ₂ n_c₂ + μ₃ n_c₃` with `μ ≥ 0` and
`μ₁ b_c₁ + μ₂ b_c₂ + μ₃ b_c₃ < a bᵢ + a' bⱼ`, no point of the solid lies on both faces `i` and `j`. -/
lemma false_of_comb {ι : Type} {n : ι → E} {b : ι → ℝ} {i j c₁ c₂ c₃ : ι} {a a' μ₁ μ₂ μ₃ : ℝ}
    (h₁ : 0 ≤ μ₁) (h₂ : 0 ≤ μ₂) (h₃ : 0 ≤ μ₃)
    (hrel : a • n i + a' • n j = μ₁ • n c₁ + μ₂ • n c₂ + μ₃ • n c₃)
    (hb : μ₁ * b c₁ + μ₂ * b c₂ + μ₃ * b c₃ < a * b i + a' * b j)
    {x : E} (hx : x ∈ sol n b) (hi : ⟪n i, x⟫ = b i) (hj : ⟪n j, x⟫ = b j) : False := by
  have h := congrArg (fun w => ⟪w, x⟫) hrel
  simp only [inner_add_left, real_inner_smul_left] at h
  rw [hi, hj] at h
  have e1 : μ₁ * ⟪n c₁, x⟫ ≤ μ₁ * b c₁ := mul_le_mul_of_nonneg_left (hx c₁) h₁
  have e2 : μ₂ * ⟪n c₂, x⟫ ≤ μ₂ * b c₂ := mul_le_mul_of_nonneg_left (hx c₂) h₂
  have e3 : μ₃ * ⟪n c₃, x⟫ ≤ μ₃ * b c₃ := mul_le_mul_of_nonneg_left (hx c₃) h₃
  linarith

end farkas

/-! ### New tools -/

lemma sqrt5_gt : (2.236 : ℝ) < √5 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)

lemma sqrt5_lt : (√5 : ℝ) < 2.2361 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)

lemma sqrt2_sq : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)

lemma sqrt2_gt : (1.4142 : ℝ) < √2 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)

lemma sqrt2_lt : (√2 : ℝ) < 1.4143 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)

/-- Signs of numbers `a + b √2` from `1.4142 < √2 < 1.4143`. -/
macro "s2sign" : tactic =>
  `(tactic| (have h1 := sqrt2_gt; have h3 := sqrt2_lt; have h2 := sqrt2_sq; linarith))

/-- Signs of numbers `a + b √5` from `2.236 < √5 < 2.2361`. -/
macro "s5sign" : tactic =>
  `(tactic| (have h1 := sqrt5_gt; have h3 := sqrt5_lt; have h2 := sqrt5_sq; linarith))

/-- **Two faces whose normals satisfy `4 ⟪nᵢ, nⱼ⟫² = k ⟪nᵢ, nᵢ⟫ ⟪nⱼ, nⱼ⟫` with `k ≤ 3` meet at a rational multiple of
π** (90°, 60° or 120°, 45° or 135°, 30° or 150°): the angle class of the edge is zero. -/
theorem theta_eq_zero_of_gram {ι : Type} (a : ι → R3) {A : Set ι} {i j : ι} (hA : A = {i, j})
    {X Y d : ℝ} (hX : 0 < X) (hY : 0 < Y) (hxx : ⟪a i, a i⟫ = X) (hyy : ⟪a j, a j⟫ = Y)
    (hxy : ⟪a i, a j⟫ = d) {k : ℕ} (hk : k ≤ 3) (h : 4 * d ^ 2 = k * (X * Y)) :
    theta (cone a A) = 0 := by
  have hk' : (k : ℝ) ≤ 3 := by exact_mod_cast hk
  have hXY : 0 < X * Y := mul_pos hX hY
  have hne : ⟪a i, a i⟫ * ⟪a j, a j⟫ ≠ ⟪a i, a j⟫ ^ 2 := by
    rw [hxx, hyy, hxy]; intro h2; nlinarith
  have hi : a i ≠ 0 := by intro h0; rw [h0, inner_zero_left] at hxx; linarith
  have hj : a j ≠ 0 := by intro h0; rw [h0, inner_zero_left] at hyy; linarith
  rw [theta_pair a hA (linIndep_pair_of_gram hne), Submodule.Quotient.mk_eq_zero]
  refine Submodule.sub_mem _ pi_mem_ratPi (angle_mem_ratPi_of_gram hi hj (k := k) (by omega) ?_)
  rw [hxx, hyy, hxy, h]

/-- `d / √P = c` from `d² = c² P` when `d` and `c` have the same sign. -/
lemma div_sqrt_eq {d c P : ℝ} (hP : 0 < P) (hs : 0 ≤ d * c) (h : d ^ 2 = c ^ 2 * P) : d / √P = c := by
  have hs2 : √P ^ 2 = P := Real.sq_sqrt hP.le
  have hsP : 0 < √P := Real.sqrt_pos.2 hP
  have key : (d - c * √P) * (d + c * √P) = 0 := by linear_combination h - c ^ 2 * hs2
  have hd : d = c * √P := by
    rcases mul_eq_zero.1 key with h1 | h1
    · linarith
    · have hneg : d = -(c * √P) := by linarith
      rw [hneg] at hs
      have e1 : 0 ≤ -(c ^ 2 * √P) := by linarith [show -(c * √P) * c = -(c ^ 2 * √P) by ring]
      have e2 : c ^ 2 * √P = 0 := le_antisymm (by linarith) (by positivity)
      have hc0 : c = 0 := by
        rcases mul_eq_zero.1 e2 with h2 | h2
        · exact pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h2
        · linarith
      rw [hneg, hc0]; ring
  rw [hd, mul_div_assoc, div_self hsP.ne', mul_one]


/-- An edge whose angle class is zero contributes the term of an edge of length 0. -/
lemma term_of_zero {L : ℝ} {t : Angle} (h : t = 0) : L ⊗ₜ[ℚ] t = edgeTerm 0 0 := by
  rw [h, tmul_zero]; simp [edgeTerm]

end HeptahedraLadder.EdgeTools
