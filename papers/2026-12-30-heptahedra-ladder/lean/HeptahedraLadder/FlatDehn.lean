module

public import Mathlib
public import DehnCanon.DehnCanon1
public import HeptahedraLadder.C60Dehn

@[expose] public section

/-!
# The flat T, C and D pieces have non-zero Dehn invariants (Theorem 6 of "From Cube to C60")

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
`dehn_flatC = (2√2/3) a ⊗ [δ]`, both non-zero for `a ≠ 0` (`tetDihedral_not_ratPi`, Dehn Canon); the flat D
piece below: `dehn_flatD = −(5/6) a ⊗ [α] + (5φ/3) a ⊗ [α + β]`, non-zero for `a ≠ 0`. The edge lists are joined
to the solids in `FlatEdges` and `FlatEdgesD` (`dehnSet_fT`, `dehnSet_fC`, `dehnSet_fD`, through the Canon's
`IsEdgeData.dehnSet_eq`).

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

/-! ### The flat D piece

Dodecahedron with corners `(±1,±1,±1)` and the cyclic permutations of `(0, ±φ, ±1/φ)`; its face normals are the
icosahedron corners, the cyclic permutations of `(0, ±1, ±φ)`. The face with axis `(0,1,φ)` has the corners
`(±1,1,1)`, `(0,φ,1/φ)`, `(±1/φ,0,φ)`; the face with axis `(0,−1,φ)` shares its edge `(±1/φ,0,φ)`. -/

/-- ρ_D: the angle between the dodecahedron's corner axis `(1,1,1)` and the axis `(0,1,φ)` of a face through that
corner. -/
noncomputable def rhoD : ℝ :=
  arccos ((1 * 0 + 1 * 1 + 1 * φ) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 1 ^ 2 + φ ^ 2)))

/-- **`π − ρ_D = α + β`**: it is the angle θ₁ of the C60 Heptahedron (`theta1_from_normals`, `theta1_eq`). -/
theorem rhoD_eq : π - rhoD = wordAlpha + wordBeta := by
  rw [← theta1_eq]; exact theta1_from_normals

/-- The dodecahedron's interior dihedral angle: π minus the angle between the outward normals `(0,1,φ)` and
`(0,−1,φ)` of two adjacent faces. -/
noncomputable def dodDihedral : ℝ :=
  π - arccos ((0 * 0 + 1 * (-1) + φ * φ) / (√(0 ^ 2 + 1 ^ 2 + φ ^ 2) * √(0 ^ 2 + (-1) ^ 2 + φ ^ 2)))

/-- **The dodecahedron's dihedral angle is `π − α`**, `α = arccos(1/√5)`. -/
theorem dodDihedral_eq : dodDihedral = π - wordAlpha := by
  have hφ : φ = (1 + √5) / 2 := rfl
  have h5 := sqrt5_sq
  have hA : (0 : ℝ) ^ 2 + 1 ^ 2 + φ ^ 2 = (5 + √5) / 2 := by rw [hφ]; linear_combination (1 / 4 : ℝ) * h5
  have hB : (0 : ℝ) ^ 2 + (-1) ^ 2 + φ ^ 2 = (5 + √5) / 2 := by rw [hφ]; linear_combination (1 / 4 : ℝ) * h5
  have key : (0 * 0 + 1 * (-1) + φ * φ) / (√(0 ^ 2 + 1 ^ 2 + φ ^ 2) * √(0 ^ 2 + (-1) ^ 2 + φ ^ 2)) = √5 / 5 := by
    rw [hA, hB, Real.mul_self_sqrt (by positivity), div_eq_div_iff (by positivity) (by norm_num), hφ]
    linear_combination (3 / 4 : ℝ) * h5
  unfold dodDihedral wordAlpha
  rw [key]

/-- The edge list of the flat D piece at 1/3 (dodecahedron edge `a`): 5 middle face edges `a/3` at half the
dihedral angle (the lateral plane is a mirror), 5 corner-cut edges `φ a/3` at `π − ρ_D`, 10 triangle–pentagon
edges at `π/2`, 5 centre-to-axis edges at `2π/3`. -/
noncomputable def flatDEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 5 (a / 3, dodDihedral / 2) ++ List.replicate 5 (φ * a / 3, π - rhoD) ++
    List.replicate 10 (ℓ₁, π / 2) ++ List.replicate 5 (ℓ₂, 2 * π / 3)

/-- **The Dehn invariant of the flat D piece at 1/3 is `−(5/6) a ⊗ [α] + (5φ/3) a ⊗ [α + β]`.** -/
theorem dehn_flatD (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatDEdges a ℓ₁ ℓ₂) =
      (-(5 / 6) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : DehnCanon.Library.Angle) +
        (5 * φ * a / 3) ⊗ₜ[ℚ] (Submodule.Quotient.mk (wordAlpha + wordBeta) : DehnCanon.Library.Angle) := by
  unfold flatDEdges
  rw [dehn_append, dehn_append, dehn_append,
    show π / 2 = ((1 / 2 : ℚ) : ℝ) * π by push_cast; ring,
    show 2 * π / 3 = ((2 / 3 : ℚ) : ℝ) * π by push_cast; ring,
    dehn_replicate_rat, dehn_replicate_rat, add_zero, add_zero, dehn_replicate, dehn_replicate,
    mk_eq_of_sub (dodDihedral / 2) ((-1 / 2 : ℚ) • wordAlpha) (1 / 2)
      (by rw [dodDihedral_eq, Rat.smul_def]; push_cast; ring),
    rhoD_eq, Submodule.Quotient.mk_smul, ← TensorProduct.smul_tmul]
  congr 2
  · simp only [Rat.smul_def]; push_cast; ring
  · push_cast; ring

/-- **The Dehn invariant of the flat D piece is not zero** (`a ≠ 0`): the lengths `a/3` and `φ a/3` are
independent over ℚ (√5 is irrational) and α is not a rational multiple of π. -/
theorem dehn_flatD_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatDEdges a ℓ₁ ℓ₂) ≠ 0 := by
  rw [dehn_flatD]
  refine tmul_add_tmul_ne_zero ?_ wordAlpha_class_ne_zero
  rw [Submodule.mem_span_singleton]
  rintro ⟨q, hq⟩
  rw [Rat.smul_def] at hq
  have h1 : ((q : ℝ) * φ + 1 / 2) * a = 0 := by linear_combination (3 / 5 : ℝ) * hq
  have h2 : (q : ℝ) * φ = -1 / 2 := by
    rcases mul_eq_zero.mp h1 with h | h
    · linarith
    · exact absurd h ha
  have hq0 : (q : ℝ) ≠ 0 := by intro h; rw [h] at h2; norm_num at h2
  have h3 : (q : ℝ) * √5 = -1 - q := by
    have hφ : φ = (1 + √5) / 2 := rfl
    rw [hφ] at h2; linear_combination 2 * h2
  have h4 : √5 = (-1 - q) / q := eq_div_of_mul_eq hq0 (by linarith [h3])
  exact irrational_sqrt5 ⟨(-1 - q) / q, by push_cast; exact h4.symm⟩

/-! ### The deep flat C and D pieces

Cut at the depth that makes the face a regular polygon: for C at `1 − √2/2` of the edge (the truncated cube; the
face becomes a regular octagon), for D at `(5 − √5)/10` (the truncated dodecahedron; a regular decagon). The
middle face edges and the corner-cut edges then have one length: `(√2 − 1) a` for C, `√5 a/5` for D. -/

/-- The icosahedron's dihedral angle θ₂ = arccos(−√5/3) is not a rational multiple of π (Niven's theorem applied to
2θ₂: cos 2θ₂ = 1/9). -/
theorem theta2_not_ratPi : theta2 ∉ ratPi := by
  rw [mem_ratPi_iff]
  rintro ⟨r, hr⟩
  have h1 := one_lt_sqrt5
  have h3 := sqrt5_lt_three
  have hcos : Real.cos theta2 = -(√5 / 3) := by
    unfold theta2; rw [Real.cos_arccos] <;> linarith
  have h2 : Real.cos (2 * theta2) = 1 / 9 := by
    rw [Real.cos_two_mul, hcos]
    linear_combination (2 / 9) * sqrt5_sq
  have hn := niven (θ := 2 * theta2) ⟨2 * r, by rw [hr]; push_cast; ring⟩
    ⟨1 / 9, by rw [h2]; norm_num⟩
  rw [h2] at hn
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hn
  norm_num at hn

/-- The edge list of the deep flat C piece (cube edge `a`, cut at `1 − √2/2`): 4 middle face edges `(√2 − 1) a` at
`π/4`, 4 corner-cut edges `(√2 − 1) a` at `π − ρ_C`, 8 edges at `π/2`, 4 centre-to-axis edges at `2π/3`. -/
noncomputable def flatCDeepEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 4 ((√2 - 1) * a, π / 4) ++ List.replicate 4 ((√2 - 1) * a, π - rhoC) ++
    List.replicate 8 (ℓ₁, π / 2) ++ List.replicate 4 (ℓ₂, 2 * π / 3)

/-- **The Dehn invariant of the deep flat C piece is `(2√2 − 2) a ⊗ [δ]`.** -/
theorem dehn_flatCDeep (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatCDeepEdges a ℓ₁ ℓ₂) =
      ((2 * √2 - 2) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : DehnCanon.Library.Angle) := by
  unfold flatCDeepEdges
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

theorem dehn_flatCDeep_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatCDeepEdges a ℓ₁ ℓ₂) ≠ 0 := by
  rw [dehn_flatCDeep]
  have h2 : (1 : ℝ) < √2 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)
  exact edgeTerm_ne_zero (mul_ne_zero (by linarith) ha) tetDihedral_not_ratPi

/-- The edge list of the deep flat D piece (dodecahedron edge `a`, cut at `(5 − √5)/10`): 5 middle face edges
`√5 a/5` at half the dihedral angle, 5 corner-cut edges `√5 a/5` at `π − ρ_D`, 10 edges at `π/2`, 5 centre-to-axis
edges at `2π/3`. -/
noncomputable def flatDDeepEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 5 (√5 * a / 5, dodDihedral / 2) ++ List.replicate 5 (√5 * a / 5, π - rhoD) ++
    List.replicate 10 (ℓ₁, π / 2) ++ List.replicate 5 (ℓ₂, 2 * π / 3)

/-- **The Dehn invariant of the deep flat D piece is `−(√5/2) a ⊗ [θ₂]`**, θ₂ = arccos(−√5/3). -/
theorem dehn_flatDDeep (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatDDeepEdges a ℓ₁ ℓ₂) =
      (-(√5 / 2) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk theta2 : DehnCanon.Library.Angle) := by
  unfold flatDDeepEdges
  rw [dehn_append, dehn_append, dehn_append,
    show π / 2 = ((1 / 2 : ℚ) : ℝ) * π by push_cast; ring,
    show 2 * π / 3 = ((2 / 3 : ℚ) : ℝ) * π by push_cast; ring,
    dehn_replicate_rat, dehn_replicate_rat, add_zero, add_zero, dehn_replicate, dehn_replicate, ← tmul_add,
    show (Submodule.Quotient.mk (dodDihedral / 2) : DehnCanon.Library.Angle) + Submodule.Quotient.mk (π - rhoD) =
      Submodule.Quotient.mk (dodDihedral / 2 + (π - rhoD)) from rfl,
    mk_eq_of_sub (dodDihedral / 2 + (π - rhoD)) ((-1 / 2 : ℚ) • theta2) (3 / 2)
      (by rw [dodDihedral_eq, rhoD_eq, theta2_eq, Rat.smul_def]; push_cast; ring),
    Submodule.Quotient.mk_smul, ← TensorProduct.smul_tmul]
  congr 1
  simp only [Rat.smul_def]; push_cast; ring

theorem dehn_flatDDeep_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatDDeepEdges a ℓ₁ ℓ₂) ≠ 0 := by
  rw [dehn_flatDDeep]
  have h1 := one_lt_sqrt5
  exact edgeTerm_ne_zero (mul_ne_zero (by linarith) ha) theta2_not_ratPi

end HeptahedraLadder.Flat
