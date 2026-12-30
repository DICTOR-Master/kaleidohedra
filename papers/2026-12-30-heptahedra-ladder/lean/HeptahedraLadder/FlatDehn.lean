import Mathlib
import DehnCanon.DehnCanon1
import HeptahedraLadder.C60Dehn

/-!
# The flat T and C pieces have non-zero Dehn invariants (Theorem 6 of "From Cube to C60", in part)

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 6. A flat piece is the Platonic solid truncated at
1/3 of its edges, cut by one face cone. Exact counterpart of `flat_five.py` (study commit 30a0d8f54). Edge `a` of
the Platonic solid; `δ = arccos(1/3)` is the Canon's `tetDihedral`.

Edge lists (length, interior dihedral angle), from the exact script:
* flat T piece (15 edges): 3 middle face edges `a/3` at `δ/2` (half the tetrahedron's dihedral angle; the lateral
  plane is a mirror), 3 corner-cut edges `a/3` at `π − ρ_T`, 6 triangle–pentagon edges at `π/2`, 3 centre-to-axis
  edges at `2π/3`;
* flat C piece at 1/3 (20 edges): 4 middle face edges `a/3` at `π/4`, 4 corner-cut edges `√2 a/3` at `π − ρ_C`,
  8 triangle–pentagon edges at `π/2`, 4 centre-to-axis edges at `2π/3`.
Here `ρ` is the angle between a corner axis and a neighbouring face axis. The lengths of the edges at rational
angles are left as arbitrary parameters: the results hold for every value.

Proved: `rhoT_eq : ρ_T = δ` and `rhoC_two : 2 ρ_C = π − δ` from the axes; `dehn_flatT = −(1/2) a ⊗ [δ]`,
`dehn_flatC = (2√2/3) a ⊗ [δ]`, both non-zero for `a ≠ 0` (`tetDihedral_not_ratPi`, Dehn Canon). Not done: the
flat D piece (two edge lengths), and the edge lists as edge lists of the solids (inputs, as in the Canon's tables).

With Claude (Anthropic). No `sorry`.
-/

open Real TensorProduct

namespace HeptahedraLadder.Flat

open DehnCanon.Library HeptahedraLadder.C60

/-- ρ_T: the angle between the tetrahedron's corner axis `(1,1,1)` and the neighbouring face axis `(−1,1,1)`. -/
noncomputable def rhoT : ℝ :=
  arccos ((1 * (-1) + 1 * 1 + 1 * 1) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √((-1) ^ 2 + 1 ^ 2 + 1 ^ 2)))

/-- ρ_C: the angle between the cube's corner axis `(1,1,1)` and the neighbouring face axis `(0,0,1)`. -/
noncomputable def rhoC : ℝ :=
  arccos ((1 * 0 + 1 * 0 + 1 * 1) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 0 ^ 2 + 1 ^ 2)))

theorem rhoT_eq : rhoT = tetDihedral := by
  unfold rhoT tetDihedral
  congr 1
  rw [show (1 : ℝ) ^ 2 + 1 ^ 2 + 1 ^ 2 = 3 by norm_num, show ((-1 : ℝ)) ^ 2 + 1 ^ 2 + 1 ^ 2 = 3 by norm_num,
    Real.mul_self_sqrt (by norm_num)]
  norm_num

lemma cos_rhoC : cos rhoC = 1 / √3 := by
  unfold rhoC
  have e : ((1 : ℝ) * 0 + 1 * 0 + 1 * 1) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 0 ^ 2 + 1 ^ 2)) = 1 / √3 := by
    norm_num
  have h3 : (1 : ℝ) < √3 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)
  have hp : (0 : ℝ) < 1 / √3 := by positivity
  rw [e, Real.cos_arccos (by linarith)]
  rw [div_le_one (by linarith)]; linarith

/-- **2 ρ_C = π − δ**: so `ρ_C ≡ −δ/2` modulo ℚπ. -/
theorem rhoC_two : 2 * rhoC = π - tetDihedral := by
  have hc : cos (2 * rhoC) = -(1 / 3) := by
    rw [Real.cos_two_mul, cos_rhoC, div_pow, Real.sq_sqrt (by norm_num)]; norm_num
  have hmem : 0 ≤ 2 * rhoC ∧ 2 * rhoC ≤ π := by
    have h1 : rhoC ≤ π / 2 := by
      unfold rhoC; apply Real.arccos_le_pi_div_two.mpr; positivity
    exact ⟨by have := Real.arccos_nonneg ((1 * 0 + 1 * 0 + 1 * 1) /
      (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 0 ^ 2 + 1 ^ 2))); unfold rhoC; linarith, by linarith⟩
  unfold tetDihedral
  rw [← Real.arccos_neg, ← hc, Real.arccos_cos hmem.1 hmem.2]

/-- The edge list of the flat T piece (tetrahedron edge `a`; `ℓ₁, ℓ₂` the lengths of the edges at rational angles). -/
noncomputable def flatTEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 3 (a / 3, tetDihedral / 2) ++ List.replicate 3 (a / 3, π - rhoT) ++
    List.replicate 6 (ℓ₁, π / 2) ++ List.replicate 3 (ℓ₂, 2 * π / 3)

/-- The edge list of the flat C piece at 1/3 (cube edge `a`). -/
noncomputable def flatCEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 4 (a / 3, π / 4) ++ List.replicate 4 (√2 * a / 3, π - rhoC) ++
    List.replicate 8 (ℓ₁, π / 2) ++ List.replicate 4 (ℓ₂, 2 * π / 3)

/-- **The Dehn invariant of the flat T piece is `−(1/2) a ⊗ [arccos(1/3)]`.** -/
theorem dehn_flatT (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatTEdges a ℓ₁ ℓ₂) = (-(1 / 2) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : DehnCanon.Library.Angle) := by
  unfold flatTEdges
  rw [dehn_append, dehn_append, dehn_append,
    show π / 2 = ((1 / 2 : ℚ) : ℝ) * π by push_cast; ring,
    show 2 * π / 3 = ((2 / 3 : ℚ) : ℝ) * π by push_cast; ring,
    dehn_replicate_rat, dehn_replicate_rat, add_zero, add_zero, dehn_replicate, dehn_replicate,
    mk_eq_of_sub (tetDihedral / 2) ((1 / 2 : ℚ) • tetDihedral) 0 (by rw [Rat.smul_def]; push_cast; ring),
    mk_eq_of_sub (π - rhoT) ((-1 : ℚ) • tetDihedral) 1 (by rw [rhoT_eq, Rat.smul_def]; push_cast; ring),
    Submodule.Quotient.mk_smul, Submodule.Quotient.mk_smul, ← TensorProduct.smul_tmul,
    ← TensorProduct.smul_tmul, ← add_tmul]
  congr 1
  simp only [Rat.smul_def]; push_cast; ring

theorem dehn_flatT_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatTEdges a ℓ₁ ℓ₂) ≠ 0 := by
  rw [dehn_flatT]
  exact edgeTerm_ne_zero (mul_ne_zero (by norm_num) ha) tetDihedral_not_ratPi

/-- **The Dehn invariant of the flat C piece at 1/3 is `(2√2/3) a ⊗ [arccos(1/3)]`.** -/
theorem dehn_flatC (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatCEdges a ℓ₁ ℓ₂) = (2 * √2 / 3 * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : DehnCanon.Library.Angle) := by
  unfold flatCEdges
  rw [dehn_append, dehn_append, dehn_append,
    show π / 4 = ((1 / 4 : ℚ) : ℝ) * π by push_cast; ring,
    show π / 2 = ((1 / 2 : ℚ) : ℝ) * π by push_cast; ring,
    show 2 * π / 3 = ((2 / 3 : ℚ) : ℝ) * π by push_cast; ring,
    dehn_replicate_rat, dehn_replicate_rat, dehn_replicate_rat, zero_add, add_zero, add_zero,
    dehn_replicate,
    mk_eq_of_sub (π - rhoC) ((1 / 2 : ℚ) • tetDihedral) (1 / 2)
      (by have := rhoC_two; rw [Rat.smul_def]; push_cast; linarith),
    Submodule.Quotient.mk_smul, ← TensorProduct.smul_tmul]
  congr 1
  simp only [Rat.smul_def]; push_cast; ring

theorem dehn_flatC_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatCEdges a ℓ₁ ℓ₂) ≠ 0 := by
  rw [dehn_flatC]
  exact edgeTerm_ne_zero (mul_ne_zero (by positivity) ha) tetDihedral_not_ratPi

end HeptahedraLadder.Flat
