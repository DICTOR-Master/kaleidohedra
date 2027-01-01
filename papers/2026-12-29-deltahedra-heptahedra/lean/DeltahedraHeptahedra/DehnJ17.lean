/-
The heptahedra of the deltahedra: the Dehn invariant of J17, the gyroelongated square bipyramid (1 January 2027).

* `j17Set`: the solid of the 16 face planes of `Coords.lean` (edge 4). `j17_isEdgeData`: 16 faces, 10 corners, 24 edges.
* `dehnSet_J17`: its Dehn invariant is `4 ⊗ S` with the `S` of the paper's Table 2,
  `S = 8 arccos(−1/3) + 8 arccos((1 − 2√2)/3) + 8 arccos((1 − 2·2^(1/4) − √2)/3)`.
* `S17_not_ratPi`: `S` is not a rational multiple of π, by the criterion of `DehnCriterion.lean` at the place above 3 of
  ℚ(2^(1/4), i) with `γ² + γ + 2 = 0`, `ι = γ − 1`: the residues of `3e^{iθ}` for the three angles are 1, γ + 1, γ.
* `dehnSet_J17_ne_zero`, `J17_copy_ne_zero`: not zero, for every similar copy.
* `control_cube_J17`: at the same place the criterion gives nothing for the cube (angle sum 12 · π/2), whose Dehn
  invariant is zero.
* `control_tetrahedron_residue`: the residue of `3e^{iα}`, α the angle of the regular tetrahedron, is 0 at this place.

Tables by `scripts/gen_dehn_j17_j84.py`, certificates by `scripts/cert_dehn_j17_j84.py`. With Claude (Anthropic).
-/
import DeltahedraHeptahedra.Coords
import DeltahedraHeptahedra.DehnCriterion
import DehnCanon.Dehn3Solids

open scoped RealInnerProductSpace
open Polynomial DehnCanon.Library DeltaDist DeltaHepta.Coords

namespace DeltaHepta.J17

set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false
set_option maxHeartbeats 2000000
set_option maxRecDepth 20000

/-- The cosines of the three dihedral angles. -/
noncomputable def j17Cos : Fin 3 → ℝ := ![-1 / 3, (1 - 2 * g4 ^ 2) / 3, (1 - 2 * g4 - g4 ^ 2) / 3]
/-- Their sines. -/
noncomputable def j17Sin : Fin 3 → ℝ := ![2 * g4 ^ 2 / 3, 2 * g4 / 3, (g4 ^ 3 + g4 ^ 2 - 2) / 3]

lemma j17_sin_pos (c : Fin 3) : 0 < j17Sin c := by
  have h0 := g4_pos
  have h1 : (1.18 : ℝ) < g4 := lt_trans (by norm_num) g4_lo
  have h2 : (1.39 : ℝ) < g4 ^ 2 := by nlinarith
  have h3 : (1.6 : ℝ) < g4 ^ 3 := by nlinarith
  fin_cases c
  · show 0 < 2 * g4 ^ 2 / 3; positivity
  · show 0 < 2 * g4 / 3; positivity
  · show 0 < (g4 ^ 3 + g4 ^ 2 - 2) / 3; linarith

lemma j17_cos_sin (c : Fin 3) : j17Cos c ^ 2 + j17Sin c ^ 2 = 1 := by
  have h := g4_four
  fin_cases c
  · show (-1 / 3 : ℝ) ^ 2 + (2 * g4 ^ 2 / 3) ^ 2 = 1; linear_combination (4 / 9 : ℝ) * h
  · show ((1 - 2 * g4 ^ 2) / 3) ^ 2 + (2 * g4 / 3) ^ 2 = 1; linear_combination (4 / 9 : ℝ) * h
  · show ((1 - 2 * g4 - g4 ^ 2) / 3) ^ 2 + ((g4 ^ 3 + g4 ^ 2 - 2) / 3) ^ 2 = 1
    linear_combination (g4 ^ 2 / 9 + 2 * g4 / 9 + 2 / 9) * h

/-- The two faces of each edge (corners `j17Ea`, `j17Eb`). -/
def j17Fi : Fin 24 → Fin 16 := ![0, 2, 2, 0, 1, 5, 0, 5, 1, 8, 5, 8, 6, 2, 8, 3, 4, 11, 12, 7, 12, 10, 14, 13]
def j17Fj : Fin 24 → Fin 16 := ![1, 3, 4, 4, 3, 6, 7, 7, 6, 9, 10, 10, 9, 11, 11, 9, 12, 13, 13, 14, 14, 15, 15, 15]
/-- The three corners of each face, and its neighbour across the side opposite each corner. -/
def j17Q : Fin 16 → Fin 3 → Fin 10 := ![![0, 1, 5], ![0, 1, 8], ![0, 3, 4], ![0, 3, 8], ![0, 4, 5], ![1, 2, 6], ![1, 2, 8], ![1, 5, 6], ![2, 3, 7], ![2, 3, 8], ![2, 6, 7], ![3, 4, 7], ![4, 5, 9], ![4, 7, 9], ![5, 6, 9], ![6, 7, 9]]
def j17A : Fin 16 → Fin 3 → Fin 16 := ![![7, 4, 1], ![6, 3, 0], ![11, 4, 3], ![9, 1, 2], ![12, 0, 2], ![10, 7, 6], ![9, 1, 5], ![14, 5, 0], ![11, 10, 9], ![3, 6, 8], ![15, 8, 5], ![13, 8, 2], ![14, 13, 4], ![15, 12, 11], ![15, 12, 7], ![13, 14, 10]]
/-- Three faces through each corner. -/
def j17T : Fin 10 → Fin 3 → Fin 16 := ![![0, 1, 2], ![0, 1, 5], ![5, 6, 8], ![2, 3, 8], ![2, 4, 11], ![0, 4, 7], ![5, 7, 10], ![8, 10, 11], ![1, 3, 6], ![12, 13, 14]]
/-- The class of the dihedral angle at each edge (8, 8, 8 edges). -/
def j17C : Fin 24 → Fin 3 := ![2, 2, 1, 1, 0, 2, 1, 1, 0, 2, 1, 1, 0, 1, 1, 0, 2, 2, 0, 2, 0, 2, 0, 0]

lemma j17_normal_sq (f : Fin 16) : ⟪j17N f, j17N f⟫ = 192 := by
  have h := g4_four
  rw [inner_self3]; fin_cases f
  · simp [j17N] <;> linear_combination ((64 : ℝ) + (64 : ℝ) * g4 ^ 2) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ) + (64 : ℝ) * g4 ^ 2) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ) + (64 : ℝ) * g4 ^ 2) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ) + (64 : ℝ) * g4 ^ 2) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination ((64 : ℝ)) * h
  · simp [j17N] <;> linear_combination 0 * h
  · simp [j17N] <;> linear_combination 0 * h
  · simp [j17N] <;> linear_combination 0 * h
  · simp [j17N] <;> linear_combination 0 * h

lemma j17_gram (e : Fin 24) : ⟪j17N (j17Fi e), j17N (j17Fj e)⟫ = -(192 * j17Cos (j17C e)) := by
  have h := g4_four
  fin_cases e
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination ((64 : ℝ) * g4) * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination ((64 : ℝ) * g4) * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination ((64 : ℝ) * g4) * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination ((64 : ℝ) * g4) * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h
  · simp [j17N, j17Fi, j17Fj, j17C, j17Cos, inner3] <;> linear_combination 0 * h

/-- **The gyroelongated square bipyramid J17** (edge 4), as its 16 face half-spaces. -/
def j17Set : Set R3 := sol j17N j17B

theorem j17_bounded : Bornology.IsBounded (sol j17N j17B) := by
  have h0 := g4_pos
  have h1 : (1.18 : ℝ) < g4 := lt_trans (by norm_num) g4_lo
  have h1' : g4 < (1.19 : ℝ) := lt_trans g4_hi (by norm_num)
  have h2 : (1.39 : ℝ) < g4 ^ 2 := by nlinarith
  have h2' : g4 ^ 2 < (1.42 : ℝ) := by nlinarith
  have h3' : g4 ^ 3 < (1.7 : ℝ) := by nlinarith
  refine bounded_of_coords 20 (fun x hx i => ?_)
  have e1 := hx 1; have e3 := hx 3; have e6 := hx 6; have e9 := hx 9
  have e12 := hx 12; have e13 := hx 13; have e14 := hx 14; have e15 := hx 15
  simp [j17N, j17B, inner3] at e1 e3 e6 e9 e12 e13 e14 e15
  have zu : x 2 ≤ 5 := by linarith
  have zl : -5 ≤ x 2 := by linarith
  have g : ∀ t : ℝ, g4 ^ 2 * t ≤ 10 → t ≤ 20 := fun t ht => by
    by_contra hc; push Not at hc; nlinarith
  have xu := g (x 0) (by linarith)
  have xl := g (-x 0) (by linarith)
  have yu := g (x 1) (by linarith)
  have yl := g (-x 1) (by linarith)
  fin_cases i <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] <;> rw [abs_le] <;>
    constructor <;> linarith

theorem isPoly_J17 : IsPoly j17Set := ⟨j17_bounded, Fin 16, inferInstance, j17N, _, rfl⟩

/-- **The corners, faces and edges of J17 satisfy `IsEdgeData`.** -/
theorem j17_isEdgeData : IsEdgeData j17N j17B j17P j17Fi j17Fj j17Ea j17Eb :=
  isEdgeData_of_triangles j17Z j17Q j17A j17T j17Fi j17Fj j17Ea j17Eb j17_bounded j17_tight j17_lt
    (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

/-- The angle sum of J17 (the paper's Table 2). -/
noncomputable def S17 : ℝ :=
  8 * Real.arccos (-1 / 3) + 8 * Real.arccos ((1 - 2 * √2) / 3) + 8 * Real.arccos ((1 - 2 * g4 - √2) / 3)

lemma S17_eq : S17 = 8 * Real.arccos (j17Cos 0) + 8 * Real.arccos (j17Cos 1) + 8 * Real.arccos (j17Cos 2) := by
  unfold S17; rw [← g4_sq]; rfl

/-- **Proposition 5, J17, the value**: the Dehn invariant of the gyroelongated square bipyramid of edge 4 is `4 ⊗ S`. -/
theorem dehnSet_J17 : dehnSet j17Set = edgeTerm 4 S17 := by
  unfold j17Set
  rw [dehnSet_equal_edges j17_isEdgeData (by norm_num : (0 : ℝ) < 192) j17_edge j17_normal_sq j17_gram
    (fun e => by have := j17_cos_sin (j17C e); have := pow_pos (j17_sin_pos (j17C e)) 2; linarith), S17_eq]
  congr 1
  simp [Fin.sum_univ_succ, j17C]; ring

/-! ### The place above 3 -/

/-- {1, g, g², g³} has no integer relation: the hypothesis `indep` of `Place` for X⁴ − 2. -/
lemma j17_indep (R : ℤ[X]) (hR : R.degree < (X ^ 4 - C 2 : ℤ[X]).degree) (h : aeval g4 R = 0) : R = 0 := by
  rw [degree_X_pow_sub_C (by norm_num)] at hR
  have hn : R.natDegree < 4 := by
    by_cases h0 : R = 0
    · rw [h0]; simp
    · exact (natDegree_lt_iff_degree_lt h0).2 hR
  rw [aeval_eq_sum_range' hn] at h
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zsmul_eq_mul, pow_zero, pow_one, mul_one, zero_add] at h
  obtain ⟨c0, c1, c2, c3⟩ := indep_J17_basis h
  ext k
  rw [coeff_zero]
  by_cases hk : k < 4
  · interval_cases k <;> assumption
  · exact coeff_eq_zero_of_natDegree_lt (by omega)

/-- The field of characteristic 3 of the residues. -/
abbrev F3 : Type := AlgebraicClosure (ZMod 3)

lemma three_F3 : (3 : F3) = 0 := by exact_mod_cast CharP.cast_eq_zero F3 3

lemma exists_gamma : ∃ γ : F3, γ ^ 2 + γ + 2 = 0 := by
  obtain ⟨γ, h⟩ := IsAlgClosed.exists_root (X ^ 2 + X + C 2 : F3[X]) (by
    rw [show (X ^ 2 + X + C 2 : F3[X]) = C 1 * X ^ 2 + C 1 * X + C 2 by simp, degree_quadratic one_ne_zero]
    decide)
  exact ⟨γ, by simpa [IsRoot] using h⟩

theorem j17_place {γ : F3} (hγ : γ ^ 2 + γ + 2 = 0) :
    Place (X ^ 4 - C 2 : ℤ[X]) 1 g4 Complex.I γ (γ - 1) where
  monic := monic_X_pow_sub_C _ (by norm_num)
  root := by simp [map_ofNat, g4_four]
  indep := j17_indep
  re := by simp
  im := by simp
  sq := by simp
  root' := by simp [map_ofNat]; linear_combination (γ ^ 2 - γ - 1) * hγ + γ * three_F3
  sq' := by simp; linear_combination hγ - γ * three_F3
  three := three_F3

/-- **S is not a rational multiple of π** (Proposition 5, J17). -/
theorem S17_not_ratPi : S17 ∉ ratPi := by
  obtain ⟨γ, hγ⟩ := exists_gamma
  have P := j17_place hγ
  have h3 := three_F3
  have hI : Complex.I = ((1 : ℝ) : ℂ) * Complex.I := by simp
  have ua := red_arccos (γ := γ) (ι := γ - 1) 3 (j17_sin_pos 0).le (j17_cos_sin 0) hI (-1) (2 * X ^ 2)
    (by simp [j17Cos]; norm_num) (by simp [j17Sin, map_ofNat]; ring)
  have ub := red_arccos (γ := γ) (ι := γ - 1) 3 (j17_sin_pos 1).le (j17_cos_sin 1) hI (1 - 2 * X ^ 2) (2 * X)
    (by simp [j17Cos, map_ofNat]; ring) (by simp [j17Sin, map_ofNat]; ring)
  have uc := red_arccos (γ := γ) (ι := γ - 1) 3 (j17_sin_pos 2).le (j17_cos_sin 2) hI (1 - 2 * X - X ^ 2)
    (X ^ 3 + X ^ 2 - 2) (by simp [j17Cos, map_ofNat]; ring) (by simp [j17Sin, map_ofNat]; ring)
  have na : aeval γ (-1 : ℤ[X]) + (γ - 1) * aeval γ (2 * X ^ 2 : ℤ[X]) ≠ 0 := by
    apply left_ne_zero_of_mul_eq_one (b := 1)
    simp [map_ofNat]; linear_combination (2 * γ - 4) * hγ + 2 * h3
  have nb : aeval γ (1 - 2 * X ^ 2 : ℤ[X]) + (γ - 1) * aeval γ (2 * X : ℤ[X]) ≠ 0 := by
    apply left_ne_zero_of_mul_eq_one (b := γ)
    simp [map_ofNat]; linear_combination (-2) * hγ + (γ + 1) * h3
  have nc : aeval γ (1 - 2 * X - X ^ 2 : ℤ[X]) + (γ - 1) * aeval γ (X ^ 3 + X ^ 2 - 2 : ℤ[X]) ≠ 0 := by
    apply left_ne_zero_of_mul_eq_one (b := γ + 1)
    simp [map_ofNat]; linear_combination (γ ^ 3 - 4 * γ - 2) * hγ + (3 * γ + 2) * h3
  have U := P.red_mul (P.red_mul (P.red_pow ua 8) (P.red_pow ub 8)) (P.red_pow uc 8)
  have e : Complex.exp (S17 * Complex.I) = Complex.exp (Real.arccos (j17Cos 0) * Complex.I) ^ 8 *
      Complex.exp (Real.arccos (j17Cos 1) * Complex.I) ^ 8 * Complex.exp (Real.arccos (j17Cos 2) * Complex.I) ^ 8 := by
    rw [← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_add, ← Complex.exp_add,
      S17_eq]
    congr 1; push_cast; ring
  have e2 : ((3 : ℤ) : ℂ) ^ 24 * Complex.exp (S17 * Complex.I) =
      (((3 : ℤ) : ℂ) * Complex.exp (Real.arccos (j17Cos 0) * Complex.I)) ^ 8 *
      (((3 : ℤ) : ℂ) * Complex.exp (Real.arccos (j17Cos 1) * Complex.I)) ^ 8 *
      (((3 : ℤ) : ℂ) * Complex.exp (Real.arccos (j17Cos 2) * Complex.I)) ^ 8 := by rw [e]; ring
  exact P.not_ratPi (M := 3) (k := 24) dvd_rfl (by norm_num) (e2 ▸ U)
    (mul_ne_zero (mul_ne_zero (pow_ne_zero 8 na) (pow_ne_zero 8 nb)) (pow_ne_zero 8 nc))

/-- **Proposition 5, J17: the Dehn invariant of the gyroelongated square bipyramid is not zero.** -/
theorem dehnSet_J17_ne_zero : dehnSet j17Set ≠ 0 := by
  rw [dehnSet_J17]; exact edgeTerm_ne_zero (by norm_num) S17_not_ratPi

/-- Any size, any position: no similar copy of J17 has Dehn invariant zero. -/
theorem J17_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy j17Set Q) : dehnSet Q ≠ 0 :=
  (dehnSet_similarCopy_eq_zero_iff h).not.2 dehnSet_J17_ne_zero

/-- **Control.** The cube has Dehn invariant zero and the angle sum 12 · π/2; at the place used for J17 every residue of
`3^k e^{iS}` is 0 for it, so the criterion cannot be applied. -/
theorem control_cube_J17 {γ : F3} (hγ : γ ^ 2 + γ + 2 = 0) {k : ℕ} (hk : k ≠ 0) {f : F3}
    (hf : Red g4 Complex.I γ (γ - 1) ((3 : ℂ) ^ k * Complex.exp ((12 * (Real.pi / 2) : ℝ) * Complex.I)) f) :
    dehnSet (cubeSet 1) = 0 ∧ f = 0 := by
  refine ⟨dehnSet_cube 1 one_pos, (j17_place hγ).red_zero_of_ratPi (M := 3) dvd_rfl hk
    (S := 12 * (Real.pi / 2)) ((mem_ratPi_iff _).2 ⟨6, by push_cast; ring⟩) (by exact_mod_cast hf)⟩

/-- **Control.** An octahedron and two tetrahedra of the same edge have the angle sum 12(π − α) + 12α = 12π: at the place where
the octahedron's angle (cosine −1/3) has residue 1, the tetrahedron's angle α (cosine 1/3) has residue 0. -/
theorem control_tetrahedron_residue {γ : F3} (hγ : γ ^ 2 + γ + 2 = 0) :
    aeval γ (1 : ℤ[X]) + (γ - 1) * aeval γ (2 * X ^ 2 : ℤ[X]) = 0 := by
  have h3 := three_F3
  simp [map_ofNat]; linear_combination (2 * γ - 4) * hγ + 3 * h3

end DeltaHepta.J17
