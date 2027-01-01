/-
The heptahedra of the deltahedra: the Dehn invariant of J84, the snub disphenoid (1 January 2027).

* `j84Set`: the solid of the 12 face planes of `Coords.lean` (edge 2). `j84_isEdgeData`: 12 faces, 8 corners, 18 edges.
* `dehnSet_J84`: its Dehn invariant is `2 ⊗ S` with the `S` of the paper's Table 2,
  `S = 6 arccos((4q − 1)/3) + 8 arccos(−3q − 2q²/3) + 4 arccos(−(1 + 11q + 2q²)/3)`, `q = q84` the positive root of
  `2x³ + 11x² + 4x − 1`.
* `S84_not_ratPi`: `S` is not a rational multiple of π, by the criterion of `DehnCriterion.lean`. The cosines lie in
  ℚ(q) and the sines in √q · ℚ(q), so the numbers `24e^{iθ}` lie in ℤ[y, ρ], `y = 2q` (a root of
  `X³ + 11X² + 8X − 4`), `ρ = 2i√q`, `ρ² = −2y`. At the place above 3 with `ι = γ² − γ + 1` their three residues are
  not 0 (their inverses are γ² + γ + 1, −γ² − γ, γ).
* `dehnSet_J84_ne_zero`, `J84_copy_ne_zero`: not zero, for every similar copy.
* `control_cube_J84`: at the same place the criterion gives nothing for the cube (angle sum 12 · π/2), whose Dehn
  invariant is zero.

Tables by `scripts/gen_dehn_j17_j84.py`, certificates by `scripts/cert_dehn_j17_j84.py`. With Claude (Anthropic).
-/
import DeltahedraHeptahedra.Coords
import DeltahedraHeptahedra.DehnCriterion
import DehnCanon.Dehn3Solids

open scoped RealInnerProductSpace
open Polynomial DehnCanon.Library DeltaDist DeltaHepta.Coords

namespace DeltaHepta.J84

set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false
set_option maxHeartbeats 2000000
set_option maxRecDepth 20000

/-- The cosines of the three dihedral angles. -/
noncomputable def j84Cos : Fin 3 → ℝ :=
  ![(4 * r84 ^ 2 - 1) / 3, -3 * r84 ^ 2 - 2 * r84 ^ 4 / 3, -(1 + 11 * r84 ^ 2 + 2 * r84 ^ 4) / 3]
/-- Their sines. -/
noncomputable def j84Sin : Fin 3 → ℝ :=
  ![r84 * (2 * r84 ^ 4 + 13 * r84 ^ 2 + 5) / 3, r84 * (r84 ^ 4 + 31 * r84 ^ 2 / 6 + 7 / 6),
    r84 * (5 / 6 - 3 * r84 ^ 2 / 2 - r84 ^ 4 / 3)]

lemma j84_sin_pos (c : Fin 3) : 0 < j84Sin c := by
  have h0 := r84_pos
  have h1 : r84 < (0.42 : ℝ) := lt_trans r84_hi (by norm_num)
  have h2 : r84 ^ 2 < (0.18 : ℝ) := by nlinarith
  have h4 : r84 ^ 4 < (0.04 : ℝ) := by nlinarith [sq_nonneg (r84 ^ 2)]
  fin_cases c
  · show 0 < r84 * (2 * r84 ^ 4 + 13 * r84 ^ 2 + 5) / 3; positivity
  · show 0 < r84 * (r84 ^ 4 + 31 * r84 ^ 2 / 6 + 7 / 6); positivity
  · show 0 < r84 * (5 / 6 - 3 * r84 ^ 2 / 2 - r84 ^ 4 / 3); exact mul_pos h0 (by linarith)

lemma j84_cos_sin (c : Fin 3) : j84Cos c ^ 2 + j84Sin c ^ 2 = 1 := by
  have h := r84_rel
  fin_cases c
  · show ((4 * r84 ^ 2 - 1) / 3) ^ 2 + (r84 * (2 * r84 ^ 4 + 13 * r84 ^ 2 + 5) / 3) ^ 2 = 1
    linear_combination (2 * r84 ^ 4 / 9 + 5 * r84 ^ 2 / 3 + 8 / 9) * h
  · show (-3 * r84 ^ 2 - 2 * r84 ^ 4 / 3) ^ 2 + (r84 * (r84 ^ 4 + 31 * r84 ^ 2 / 6 + 7 / 6)) ^ 2 = 1
    linear_combination (r84 ^ 4 / 2 + 95 * r84 ^ 2 / 36 + 1) * h
  · show (-(1 + 11 * r84 ^ 2 + 2 * r84 ^ 4) / 3) ^ 2 + (r84 * (5 / 6 - 3 * r84 ^ 2 / 2 - r84 ^ 4 / 3)) ^ 2 = 1
    linear_combination (r84 ^ 4 / 18 + 5 * r84 ^ 2 / 12 + 8 / 9) * h

/-- The two faces of each edge (corners `j84Ea`, `j84Eb`). -/
def j84Fi : Fin 18 → Fin 12 := ![0, 2, 0, 1, 3, 5, 7, 5, 6, 8, 0, 5, 1, 2, 7, 3, 10, 4]
def j84Fj : Fin 18 → Fin 12 := ![1, 3, 2, 4, 4, 6, 8, 7, 9, 9, 10, 10, 6, 11, 11, 8, 11, 9]
/-- The three corners of each face, and its neighbour across the side opposite each corner. -/
def j84Q : Fin 12 → Fin 3 → Fin 8 := ![![0, 2, 4], ![0, 2, 6], ![0, 3, 4], ![0, 3, 7], ![0, 6, 7], ![1, 2, 5], ![1, 2, 6], ![1, 3, 5], ![1, 3, 7], ![1, 6, 7], ![2, 4, 5], ![3, 4, 5]]
def j84A : Fin 12 → Fin 3 → Fin 12 := ![![10, 2, 1], ![6, 4, 0], ![11, 0, 3], ![8, 4, 2], ![9, 3, 1], ![10, 7, 6], ![1, 9, 5], ![11, 5, 8], ![3, 9, 7], ![4, 8, 6], ![11, 5, 0], ![10, 7, 2]]
/-- Three faces through each corner. -/
def j84T : Fin 8 → Fin 3 → Fin 12 := ![![0, 1, 2], ![5, 6, 7], ![0, 1, 5], ![2, 3, 7], ![0, 2, 10], ![5, 7, 10], ![1, 4, 6], ![3, 4, 8]]
/-- The class of the dihedral angle at each edge (6, 8, 4 edges). -/
def j84C : Fin 18 → Fin 3 := ![2, 2, 0, 1, 1, 2, 2, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0]

lemma j84_normal_sq (f : Fin 12) : ⟪j84N f, j84N f⟫ = 12 := by
  have h := r84_rel
  rw [inner_self3]; fin_cases f
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((11 : ℝ) + (23 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((39 / 4 : ℝ) + (26 : ℝ) * r84 ^ 2 + (5 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((11 : ℝ) + (23 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((11 : ℝ) + (23 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N] <;> linear_combination ((11 : ℝ) + (23 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h

lemma j84_gram (e : Fin 18) : ⟪j84N (j84Fi e), j84N (j84Fj e)⟫ = -(12 * j84Cos (j84C e)) := by
  have h := r84_rel
  fin_cases e
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((25 / 4 : ℝ) + (18 : ℝ) * r84 ^ 2 + (3 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((25 / 4 : ℝ) + (18 : ℝ) * r84 ^ 2 + (3 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((7 / 4 : ℝ) + (37 / 2 : ℝ) * r84 ^ 2 + (4 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((25 / 4 : ℝ) + (18 : ℝ) * r84 ^ 2 + (3 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((25 / 4 : ℝ) + (18 : ℝ) * r84 ^ 2 + (3 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((7 / 4 : ℝ) + (37 / 2 : ℝ) * r84 ^ 2 + (4 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((7 / 4 : ℝ) + (37 / 2 : ℝ) * r84 ^ 2 + (4 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((-3 / 2 : ℝ) + (11 / 4 : ℝ) * r84 ^ 2 + (1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((7 / 4 : ℝ) + (37 / 2 : ℝ) * r84 ^ 2 + (4 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((3 : ℝ) + (-7 / 4 : ℝ) * r84 ^ 2 + (-1 / 2 : ℝ) * r84 ^ 4) * h
  · simp [j84N, j84Fi, j84Fj, j84C, j84Cos, inner3] <;> linear_combination ((3 : ℝ) + (-7 / 4 : ℝ) * r84 ^ 2 + (-1 / 2 : ℝ) * r84 ^ 4) * h

/-- **The snub disphenoid J84** (edge 2), as its 12 face half-spaces. -/
def j84Set : Set R3 := sol j84N j84B

theorem j84_bounded : Bornology.IsBounded (sol j84N j84B) := by
  have h0 := r84_pos
  have h1 : (0.41 : ℝ) < r84 := lt_trans (by norm_num) r84_lo
  have h1' : r84 < (0.42 : ℝ) := lt_trans r84_hi (by norm_num)
  have h2 : r84 ^ 2 < (0.18 : ℝ) := by nlinarith
  have h3 : r84 ^ 3 < (0.08 : ℝ) := by nlinarith
  have h4 : r84 ^ 4 < (0.04 : ℝ) := by nlinarith [sq_nonneg (r84 ^ 2)]
  have h5 : r84 ^ 5 < (0.02 : ℝ) := by nlinarith [pow_pos h0 4]
  obtain ⟨G, hG⟩ : ∃ G : ℝ, G = (9 / 2 : ℝ) * r84 + (13 / 2 : ℝ) * r84 ^ 3 + (1 : ℝ) * r84 ^ 5 := ⟨_, rfl⟩
  obtain ⟨E, hE⟩ : ∃ E : ℝ, E = (1 : ℝ) + (9 : ℝ) * r84 ^ 2 + (2 : ℝ) * r84 ^ 4 := ⟨_, rfl⟩
  obtain ⟨B, hB⟩ : ∃ B : ℝ, B = (6 : ℝ) * r84 + (22 : ℝ) * r84 ^ 3 + (4 : ℝ) * r84 ^ 5 := ⟨_, rfl⟩
  have G1 : 1 ≤ G := by rw [hG]; linarith [pow_pos h0 3, pow_pos h0 5]
  have E1 : 1 ≤ E := by rw [hE]; linarith [pow_pos h0 2, pow_pos h0 4]
  have E3 : E ≤ 3 := by rw [hE]; linarith
  have B5 : B ≤ 5 := by rw [hB]; linarith
  refine bounded_of_coords 20 (fun x hx i => ?_)
  have e4 : G * x 0 + E * x 1 ≤ B := by have h := hx 4; rw [hG, hE, hB]; simp [j84N, j84B, inner3] at h ⊢; linarith
  have e9 : -(G * x 0) + E * x 1 ≤ B := by have h := hx 9; rw [hG, hE, hB]; simp [j84N, j84B, inner3] at h ⊢; linarith
  have e10 : -(E * x 1) + G * x 2 ≤ B := by have h := hx 10; rw [hG, hE, hB]; simp [j84N, j84B, inner3] at h ⊢; linarith
  have e11 : -(E * x 1) - G * x 2 ≤ B := by have h := hx 11; rw [hG, hE, hB]; simp [j84N, j84B, inner3] at h ⊢; linarith
  have g : ∀ C t : ℝ, 1 ≤ C → C * t ≤ 20 → t ≤ 20 := fun C t hC ht => by
    by_contra hc; push Not at hc; nlinarith
  have yu := g E (x 1) E1 (by linarith)
  have yl := g E (-x 1) E1 (by linarith)
  have xu := g G (x 0) G1 (by linarith)
  have xl := g G (-x 0) G1 (by linarith)
  have zu := g G (x 2) G1 (by linarith)
  have zl := g G (-x 2) G1 (by linarith)
  fin_cases i <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] <;> rw [abs_le] <;>
    constructor <;> linarith

theorem isPoly_J84 : IsPoly j84Set := ⟨j84_bounded, Fin 12, inferInstance, j84N, _, rfl⟩

/-- **The corners, faces and edges of J84 satisfy `IsEdgeData`.** -/
theorem j84_isEdgeData : IsEdgeData j84N j84B j84P j84Fi j84Fj j84Ea j84Eb :=
  isEdgeData_of_triangles j84Z j84Q j84A j84T j84Fi j84Fj j84Ea j84Eb j84_bounded j84_tight j84_lt
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

/-- The angle sum of J84 (the paper's Table 2). -/
noncomputable def S84 : ℝ :=
  6 * Real.arccos ((4 * q84 - 1) / 3) + 8 * Real.arccos (-3 * q84 - 2 * q84 ^ 2 / 3) +
    4 * Real.arccos (-(1 + 11 * q84 + 2 * q84 ^ 2) / 3)

lemma S84_eq : S84 = 6 * Real.arccos (j84Cos 0) + 8 * Real.arccos (j84Cos 1) + 4 * Real.arccos (j84Cos 2) := by
  have h : r84 ^ 4 = (r84 ^ 2) ^ 2 := by ring
  simp only [S84, j84Cos, h, r84_sq]; rfl

/-- **Proposition 5, J84, the value**: the Dehn invariant of the snub disphenoid of edge 2 is `2 ⊗ S`. -/
theorem dehnSet_J84 : dehnSet j84Set = edgeTerm 2 S84 := by
  unfold j84Set
  rw [dehnSet_equal_edges j84_isEdgeData (by norm_num : (0 : ℝ) < 12) j84_edge j84_normal_sq j84_gram
    (fun e => by have := j84_cos_sin (j84C e); have := pow_pos (j84_sin_pos (j84C e)) 2; linarith), S84_eq]
  congr 1
  simp [Fin.sum_univ_succ, j84C]; ring

/-! ### The place above 3 -/

/-- The minimal polynomial of `2q`. -/
noncomputable def m84 : ℤ[X] := X ^ 3 + 11 * X ^ 2 + 8 * X - 4

lemma m84_degree : m84.degree = 3 := by unfold m84; compute_degree!
lemma m84_monic : m84.Monic := by unfold m84; monicity!

/-- {1, 2q, 4q²} has no integer relation. -/
lemma j84_indep (R : ℤ[X]) (hR : R.degree < m84.degree) (h : aeval (2 * q84) R = 0) : R = 0 := by
  rw [m84_degree] at hR
  have hn : R.natDegree < 3 := by
    by_cases h0 : R = 0
    · rw [h0]; simp
    · exact (natDegree_lt_iff_degree_lt h0).2 hR
  rw [aeval_eq_sum_range' hn] at h
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zsmul_eq_mul, pow_zero, pow_one, mul_one, zero_add] at h
  obtain ⟨c0, c1, c2⟩ := indep_J84_basis (a := R.coeff 0) (b := 2 * R.coeff 1) (c := 4 * R.coeff 2) q84_root
    (by push_cast; linear_combination h)
  ext k
  rw [coeff_zero]
  by_cases hk : k < 3
  · interval_cases k <;> omega
  · exact coeff_eq_zero_of_natDegree_lt (by omega)

/-- The field of characteristic 3 of the residues. -/
abbrev F3 : Type := AlgebraicClosure (ZMod 3)

lemma three_F3 : (3 : F3) = 0 := by exact_mod_cast CharP.cast_eq_zero F3 3

lemma exists_gamma : ∃ γ : F3, γ ^ 3 + 11 * γ ^ 2 + 8 * γ - 4 = 0 := by
  obtain ⟨γ, h⟩ := IsAlgClosed.exists_root (X ^ 3 + 11 * X ^ 2 + 8 * X - 4 : F3[X]) (by
    have : (X ^ 3 + 11 * X ^ 2 + 8 * X - 4 : F3[X]).degree = 3 := by compute_degree!
    rw [this]; decide)
  exact ⟨γ, by simpa [IsRoot] using h⟩

theorem j84_place {γ : F3} (hγ : γ ^ 3 + 11 * γ ^ 2 + 8 * γ - 4 = 0) :
    Place m84 (2 * X) (2 * q84) (((2 * r84 : ℝ) : ℂ) * Complex.I) γ (γ ^ 2 - γ + 1) where
  monic := m84_monic
  root := by simp [m84, map_ofNat]; linear_combination 4 * q84_root
  indep := j84_indep
  re := by simp
  im := by simpa using r84_pos.ne'
  sq := by
    have h := congrArg (fun t : ℝ => (t : ℂ)) r84_sq
    simp [map_ofNat] at h ⊢
    rw [mul_pow, mul_pow, Complex.I_sq, h]; ring
  root' := by simp [m84, map_ofNat]; exact hγ
  sq' := by simp [map_ofNat]; linear_combination (γ - 13) * hγ + (46 * γ ^ 2 + 36 * γ - 17) * three_F3
  three := three_F3

/-- **S is not a rational multiple of π** (Proposition 5, J84). -/
theorem S84_not_ratPi : S84 ∉ ratPi := by
  obtain ⟨γ, hγ⟩ := exists_gamma
  have P := j84_place hγ
  have h3 := three_F3
  have hq := r84_sq
  have hq2 : r84 ^ 4 = q84 ^ 2 := by rw [← hq]; ring
  have ua := red_arccos (y := 2 * q84) (γ := γ) (ι := γ ^ 2 - γ + 1) (t := 2 * r84) 24 (j84_sin_pos 0).le (j84_cos_sin 0) rfl
    (16 * X - 8) (2 * X ^ 2 + 26 * X + 20)
    (by simp [j84Cos, map_ofNat, hq]; ring) (by simp [j84Sin, map_ofNat, hq, hq2]; ring)
  have ub := red_arccos (y := 2 * q84) (γ := γ) (ι := γ ^ 2 - γ + 1) (t := 2 * r84) 24 (j84_sin_pos 1).le (j84_cos_sin 1) rfl
    (-4 * X ^ 2 - 36 * X) (3 * X ^ 2 + 31 * X + 14)
    (by simp [j84Cos, map_ofNat, hq, hq2]; ring) (by simp [j84Sin, map_ofNat, hq, hq2]; ring)
  have uc := red_arccos (y := 2 * q84) (γ := γ) (ι := γ ^ 2 - γ + 1) (t := 2 * r84) 24 (j84_sin_pos 2).le (j84_cos_sin 2) rfl
    (-4 * X ^ 2 - 44 * X - 8) (-X ^ 2 - 9 * X + 10)
    (by simp [j84Cos, map_ofNat, hq, hq2]; ring) (by simp [j84Sin, map_ofNat, hq, hq2]; ring)
  have na : aeval γ (16 * X - 8 : ℤ[X]) + (γ ^ 2 - γ + 1) * aeval γ (2 * X ^ 2 + 26 * X + 20 : ℤ[X]) ≠ 0 := by
    apply left_ne_zero_of_mul_eq_one (b := γ ^ 2 + γ + 1)
    simp [map_ofNat]
    linear_combination (2 * γ ^ 3 + 4 * γ ^ 2 - 38 * γ + 436) * hγ + (-1482 * γ ^ 2 - 1202 * γ + 585) * h3
  have nb : aeval γ (-4 * X ^ 2 - 36 * X : ℤ[X]) + (γ ^ 2 - γ + 1) * aeval γ (3 * X ^ 2 + 31 * X + 14 : ℤ[X]) ≠ 0 := by
    apply left_ne_zero_of_mul_eq_one (b := -γ ^ 2 - γ)
    simp [map_ofNat]
    linear_combination (-3 * γ ^ 3 + 2 * γ ^ 2 - 8 * γ + 97) * hγ + (-330 * γ ^ 2 - 274 * γ + 129) * h3
  have nc : aeval γ (-4 * X ^ 2 - 44 * X - 8 : ℤ[X]) + (γ ^ 2 - γ + 1) * aeval γ (-X ^ 2 - 9 * X + 10 : ℤ[X]) ≠ 0 := by
    apply left_ne_zero_of_mul_eq_one (b := γ)
    simp [map_ofNat]
    linear_combination (-γ ^ 2 + 3 * γ - 11) * hγ + (10 * γ ^ 2 + 34 * γ - 15) * h3
  have U := P.red_mul (P.red_mul (P.red_pow ua 6) (P.red_pow ub 8)) (P.red_pow uc 4)
  have e : Complex.exp (S84 * Complex.I) = Complex.exp (Real.arccos (j84Cos 0) * Complex.I) ^ 6 *
      Complex.exp (Real.arccos (j84Cos 1) * Complex.I) ^ 8 * Complex.exp (Real.arccos (j84Cos 2) * Complex.I) ^ 4 := by
    rw [← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_add, ← Complex.exp_add,
      S84_eq]
    congr 1; push_cast; ring
  have e2 : ((24 : ℤ) : ℂ) ^ 18 * Complex.exp (S84 * Complex.I) =
      (((24 : ℤ) : ℂ) * Complex.exp (Real.arccos (j84Cos 0) * Complex.I)) ^ 6 *
      (((24 : ℤ) : ℂ) * Complex.exp (Real.arccos (j84Cos 1) * Complex.I)) ^ 8 *
      (((24 : ℤ) : ℂ) * Complex.exp (Real.arccos (j84Cos 2) * Complex.I)) ^ 4 := by rw [e]; ring
  exact P.not_ratPi (M := 24) (k := 18) (by decide) (by norm_num) (e2 ▸ U)
    (mul_ne_zero (mul_ne_zero (pow_ne_zero 6 na) (pow_ne_zero 8 nb)) (pow_ne_zero 4 nc))

/-- **Proposition 5, J84: the Dehn invariant of the snub disphenoid is not zero.** -/
theorem dehnSet_J84_ne_zero : dehnSet j84Set ≠ 0 := by
  rw [dehnSet_J84]; exact edgeTerm_ne_zero (by norm_num) S84_not_ratPi

/-- Any size, any position: no similar copy of J84 has Dehn invariant zero. -/
theorem J84_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy j84Set Q) : dehnSet Q ≠ 0 :=
  (dehnSet_similarCopy_eq_zero_iff h).not.2 dehnSet_J84_ne_zero

/-- **Control.** The cube has Dehn invariant zero and the angle sum 12 · π/2; at the place used for J84 every residue of
`24^k e^{iS}` is 0 for it, so the criterion cannot be applied. -/
theorem control_cube_J84 {γ : F3} (hγ : γ ^ 3 + 11 * γ ^ 2 + 8 * γ - 4 = 0) {k : ℕ} (hk : k ≠ 0) {f : F3}
    (hf : Red (2 * q84) (((2 * r84 : ℝ) : ℂ) * Complex.I) γ (γ ^ 2 - γ + 1)
      ((24 : ℂ) ^ k * Complex.exp ((12 * (Real.pi / 2) : ℝ) * Complex.I)) f) :
    dehnSet (cubeSet 1) = 0 ∧ f = 0 := by
  refine ⟨dehnSet_cube 1 one_pos, (j84_place hγ).red_zero_of_ratPi (M := 24) (by decide) hk
    (S := 12 * (Real.pi / 2)) ((mem_ratPi_iff _).2 ⟨6, by push_cast; ring⟩) (by exact_mod_cast hf)⟩

end DeltaHepta.J84
