import Mathlib
import DehnCanon.DehnCanon1

/-!
# The Dehn invariant of the C60 Heptahedron is not zero

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 5. The C60 Heptahedron (DICTO's name, 30 December
2026) is the truncated icosahedron (TI) cut by the cone from its centre over one icosahedron face. Exact
counterpart of the study script `flat_c60_dehn.py` (studies/2026-12-30-dodeca-icosa-heptahedra, commit d51e9b316).

The Dehn invariant is taken in the Dehn Canon's layer (a) (`DehnCanon.DehnCanon1`, copied byte-for-byte):
`dehn E = Σ L ⊗ [θ]` in `ℝ ⊗[ℚ] (ℝ/ℚπ)` over an edge list `E` of (length, interior dihedral angle).

The edge list (`c60HeptahedronEdges`, TI edge `a = 2/3` for icosahedron corners the cyclic permutations of
`(0, ±1, ±φ)`, cut at a third) is the 15 edges found by the exact script:
* 3 hexagon–triangle edges, length `a`, the TI hexagon–pentagon angle `θ₁ = arccos(−√((5 + 2√5)/15))`;
* 3 hexagon–pentagon edges, length `a`, half the TI hexagon–hexagon angle `θ₂ = arccos(−√5/3)` (the lateral
  mirror plane halves it);
* 6 triangle–pentagon edges (pentagon centre to corner), length `√(2(5 + √5)/45)`, angle `π/2`;
* 3 pentagon–pentagon edges (centre to pentagon centre), length `(φ + 4/3)/√(φ + 2)`, angle `2π/5`.

Proved here:
* `theta1_from_normals`, `theta2_from_normals`: θ₁ and θ₂ are π minus the angle between the outward normals
  of the two TI faces at the edge (hexagon `(1,1,1)` with pentagon `(0,1,φ)`, and with hexagon `(0,φ,φ−1)`);
* the **angle identities** `theta1_eq : θ₁ = α + β` and `theta2_eq : θ₂ = 2π − α − 2β`, with the Dehn Canon's
  word angles `α = arccos(1/√5)` (`wordAlpha`) and `β` (`wordBeta`);
* `dehn_c60Heptahedron : dehn c60HeptahedronEdges = 1 ⊗ [α]` (that is `(3/2) a ⊗ α`);
* `dehn_c60Heptahedron_ne_zero`: **it is not zero** (`wordAlpha_not_ratPi`, Niven's theorem);
* control `dehn_truncatedIcosahedron`: the TI's 90 edges give `20 ⊗ [α]`, twenty times the piece's value.

Not proved here: that this edge list is the edge list of the solid (it is the input, as in the Canon's Dehn
tables; the set-level reading `IsEdgeData.dehnSet_eq` of the Canon was not applied to this 15-edge solid), and
the step from `D ≠ 0` to "no tiling of space" (Debrunner 1980), which is not in our Lean for this solid.

Credits: the Dehn Canon (DICTO, Palomar PALOMAR-2026-11-20-000003): `DehnCanon1` (copied verbatim) and, copied
below with their proofs unchanged from `DehnCanon/Dehn4Words.lean` (dicto-geometry-lean, commit 37c146f),
`sqrt5_sq`, `one_lt_sqrt5`, `sqrt5_lt_three`, `wordAlpha`, `wordBeta`, `wordAlpha_not_ratPi`; Niven's theorem
`niven` (Mathlib). With Claude (Anthropic). No `sorry`.
-/

open Real TensorProduct

namespace DehnCanon.Library

/-! ### Copied from the Dehn Canon, `DehnCanon/Dehn4Words.lean` (unchanged) -/

lemma sqrt5_sq : (√5 : ℝ) ^ 2 = 5 := Real.sq_sqrt (by norm_num)

lemma one_lt_sqrt5 : (1 : ℝ) < √5 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)

lemma sqrt5_lt_three : (√5 : ℝ) < 3 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)

/-- α = arccos(1/√5) = 63.43…°: the angle at the three long edges of CLEO and at the short edge of AXE. -/
noncomputable def wordAlpha : ℝ := Real.arccos (√5 / 5)

/-- β = 79.18…°, cos² β = 1/3 − 2√5/15: the angle at the three short edges of CLEO and at four edges of AXE. -/
noncomputable def wordBeta : ℝ := Real.arccos ((3 - √5) / √(3 * (10 - 2 * √5)))

/-- **α is not a rational multiple of π** (Niven's theorem applied to 2α: cos 2α = −3/5). -/
theorem wordAlpha_not_ratPi : wordAlpha ∉ ratPi := by
  rw [mem_ratPi_iff]
  rintro ⟨r, hr⟩
  have h1 := one_lt_sqrt5
  have h3 := sqrt5_lt_three
  have hcos : Real.cos wordAlpha = √5 / 5 := by
    unfold wordAlpha; rw [Real.cos_arccos] <;> linarith
  have h2 : Real.cos (2 * wordAlpha) = -3 / 5 := by
    rw [Real.cos_two_mul, hcos]
    linear_combination (2 / 25) * sqrt5_sq
  have hn := niven (θ := 2 * wordAlpha) ⟨2 * r, by rw [hr]; push_cast; ring⟩
    ⟨-3 / 5, by rw [h2]; norm_num⟩
  rw [h2] at hn
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hn
  norm_num at hn

end DehnCanon.Library

namespace HeptahedraLadder.C60

open DehnCanon.Library

local notation "s5" => (√5 : ℝ)

/-- The TI hexagon–pentagon dihedral angle, 142.62°. -/
noncomputable def theta1 : ℝ := arccos (-√((5 + 2 * √5) / 15))

/-- The TI hexagon–hexagon dihedral angle (the icosahedron's dihedral angle), 138.19°. -/
noncomputable def theta2 : ℝ := arccos (-(√5 / 3))

/-- The golden ratio. -/
noncomputable def φ : ℝ := (1 + √5) / 2

/-- The TI edge for icosahedron corners the cyclic permutations of `(0, ±1, ±φ)`, cut at a third. -/
noncomputable def tiEdge : ℝ := 2 / 3

/-- **The edge list of the C60 Heptahedron** (length, interior dihedral angle): 15 edges. -/
noncomputable def c60HeptahedronEdges : List (ℝ × ℝ) :=
  List.replicate 3 (tiEdge, theta1) ++ List.replicate 3 (tiEdge, theta2 / 2) ++
    List.replicate 6 (√(2 * (5 + √5) / 45), π / 2) ++ List.replicate 3 ((φ + 4 / 3) / √(φ + 2), 2 * π / 5)

/-- The edge list of the truncated icosahedron: 60 hexagon–pentagon and 30 hexagon–hexagon edges. -/
noncomputable def truncatedIcosahedronEdges : List (ℝ × ℝ) :=
  List.replicate 60 (tiEdge, theta1) ++ List.replicate 30 (tiEdge, theta2)

/-! ### Trigonometric values of α and β -/

lemma s5_pos : (0 : ℝ) < √5 := by linarith [one_lt_sqrt5]

lemma sqrt_eq_of_sq {x y : ℝ} (hy : 0 ≤ y) (h : y ^ 2 = x) : √x = y := by
  rw [← h, Real.sqrt_sq hy]

lemma eq_of_sq_eq {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (h : x ^ 2 = y ^ 2) : x = y := by
  rw [← Real.sqrt_sq hx, h, Real.sqrt_sq hy]

lemma cos_alpha : cos wordAlpha = √5 / 5 := by
  unfold wordAlpha; rw [Real.cos_arccos] <;> nlinarith [one_lt_sqrt5, sqrt5_lt_three]

lemma sin_alpha : sin wordAlpha = 2 * √5 / 5 := by
  unfold wordAlpha
  rw [Real.sin_arccos]
  apply sqrt_eq_of_sq (by positivity)
  linear_combination (1 / 5 : ℝ) * sqrt5_sq

lemma ten_sub_pos : (0 : ℝ) < 3 * (10 - 2 * √5) := by nlinarith [sqrt5_lt_three]

/-- `cos β` and its square. -/
lemma cos_beta_sq : cos wordBeta ^ 2 = 1 / 3 - 2 * √5 / 15 := by
  have hu : √(3 * (10 - 2 * √5)) ^ 2 = 3 * (10 - 2 * √5) := Real.sq_sqrt ten_sub_pos.le
  have hupos : 0 < √(3 * (10 - 2 * √5)) := Real.sqrt_pos.mpr ten_sub_pos
  have hc : (3 - √5) / √(3 * (10 - 2 * √5)) ≤ 1 := by
    rw [div_le_one hupos]
    apply le_of_pow_le_pow_left₀ two_ne_zero hupos.le
    rw [hu]; nlinarith [sqrt5_sq, one_lt_sqrt5, sqrt5_lt_three]
  have hc' : -1 ≤ (3 - √5) / √(3 * (10 - 2 * √5)) := by
    have : 0 ≤ (3 - √5) / √(3 * (10 - 2 * √5)) := div_nonneg (by linarith [sqrt5_lt_three]) hupos.le
    linarith
  unfold wordBeta
  rw [Real.cos_arccos hc' hc, div_pow, hu, div_eq_iff ten_sub_pos.ne']
  linear_combination (1 / 5 : ℝ) * sqrt5_sq

lemma cos_beta_nonneg : 0 ≤ cos wordBeta := by
  unfold wordBeta
  have hupos : 0 < √(3 * (10 - 2 * √5)) := Real.sqrt_pos.mpr ten_sub_pos
  have h0 : 0 ≤ (3 - √5) / √(3 * (10 - 2 * √5)) := div_nonneg (by linarith [sqrt5_lt_three]) hupos.le
  have hc : (3 - √5) / √(3 * (10 - 2 * √5)) ≤ 1 := by
    have h2 : ((3 - √5) / √(3 * (10 - 2 * √5))) ^ 2 ≤ 1 := by
      rw [div_pow, Real.sq_sqrt ten_sub_pos.le, div_le_one ten_sub_pos]
      nlinarith [sqrt5_sq, one_lt_sqrt5, sqrt5_lt_three]
    nlinarith
  rw [Real.cos_arccos (by linarith) hc]; exact h0

lemma sin_beta_sq : sin wordBeta ^ 2 = (10 + 2 * √5) / 15 := by
  rw [Real.sin_sq, cos_beta_sq]; ring

lemma sin_beta_nonneg : 0 ≤ sin wordBeta := by
  unfold wordBeta; rw [Real.sin_arccos]; exact Real.sqrt_nonneg _

lemma sin_cos_beta : sin wordBeta * cos wordBeta = (5 - √5) / 15 := by
  apply eq_of_sq_eq (mul_nonneg sin_beta_nonneg cos_beta_nonneg)
    (by linarith [sqrt5_lt_three])
  rw [mul_pow, sin_beta_sq, cos_beta_sq]
  linear_combination (-1 / 45 : ℝ) * sqrt5_sq

lemma alpha_mem : 0 ≤ wordAlpha ∧ wordAlpha ≤ π / 2 := by
  refine ⟨Real.arccos_nonneg _, Real.arccos_le_pi_div_two.mpr (by positivity)⟩

lemma beta_mem : 0 ≤ wordBeta ∧ wordBeta ≤ π / 2 := by
  refine ⟨Real.arccos_nonneg _, Real.arccos_le_pi_div_two.mpr ?_⟩
  exact div_nonneg (by linarith [sqrt5_lt_three]) (Real.sqrt_nonneg _)

/-! ### The angle identities -/

/-- **θ₁ = α + β** (the Canon's ε-kind angle). -/
theorem theta1_eq : theta1 = wordAlpha + wordBeta := by
  have hc : cos (wordAlpha + wordBeta) = -√((5 + 2 * √5) / 15) := by
    rw [Real.cos_add, cos_alpha, sin_alpha]
    have hneg : 0 ≤ -(√5 / 5 * cos wordBeta - 2 * √5 / 5 * sin wordBeta) := by
      have h4 : cos wordBeta ≤ 2 * sin wordBeta := by
        nlinarith [cos_beta_sq, sin_beta_sq, cos_beta_nonneg, sin_beta_nonneg, sqrt5_sq,
          one_lt_sqrt5, sqrt5_lt_three]
      nlinarith [s5_pos]
    have hsq : √((5 + 2 * √5) / 15) = -(√5 / 5 * cos wordBeta - 2 * √5 / 5 * sin wordBeta) := by
      apply sqrt_eq_of_sq hneg
      have e : (-(√5 / 5 * cos wordBeta - 2 * √5 / 5 * sin wordBeta)) ^ 2 =
          (√5) ^ 2 / 25 * cos wordBeta ^ 2 - 4 * (√5) ^ 2 / 25 * (sin wordBeta * cos wordBeta) +
            4 * (√5) ^ 2 / 25 * sin wordBeta ^ 2 := by ring
      rw [e, cos_beta_sq, sin_beta_sq, sin_cos_beta, sqrt5_sq]
      ring
    rw [hsq]; ring
  unfold theta1
  rw [← hc, Real.arccos_cos (by linarith [alpha_mem.1, beta_mem.1])
    (by linarith [alpha_mem.2, beta_mem.2])]

lemma cos_two_beta : cos (2 * wordBeta) = -1 / 3 - 4 * √5 / 15 := by
  rw [Real.cos_two_mul, cos_beta_sq]; ring

lemma sin_two_beta : sin (2 * wordBeta) = 2 * (5 - √5) / 15 := by
  rw [Real.sin_two_mul, mul_assoc, sin_cos_beta]; ring

/-- **θ₂ = 2π − α − 2β** (the Canon's icosa-kind angle). -/
theorem theta2_eq : theta2 = 2 * π - wordAlpha - 2 * wordBeta := by
  have hc : cos (wordAlpha + 2 * wordBeta) = -(√5 / 3) := by
    rw [Real.cos_add, cos_alpha, sin_alpha, cos_two_beta, sin_two_beta]
    ring
  have hs : sin (wordAlpha + 2 * wordBeta) = -2 / 3 := by
    rw [Real.sin_add, cos_alpha, sin_alpha, cos_two_beta, sin_two_beta]
    linear_combination (-2 / 15 : ℝ) * sqrt5_sq
  have hge : π ≤ wordAlpha + 2 * wordBeta := by
    by_contra h
    push Not at h
    have := Real.sin_nonneg_of_nonneg_of_le_pi (by linarith [alpha_mem.1, beta_mem.1]) h.le
    linarith
  have hcos : cos (2 * π - wordAlpha - 2 * wordBeta) = -(√5 / 3) := by
    rw [show 2 * π - wordAlpha - 2 * wordBeta = 2 * π - (wordAlpha + 2 * wordBeta) by ring,
      Real.cos_two_pi_sub, hc]
  unfold theta2
  rw [← hcos, Real.arccos_cos (by linarith [alpha_mem.2, beta_mem.2, Real.pi_pos]) (by linarith)]

/-! ### θ₁ and θ₂ from the face normals of the truncated icosahedron -/

/-- θ₁ is π minus the angle between the outward normals `(1,1,1)` (hexagon) and `(0,1,φ)` (pentagon). -/
theorem theta1_from_normals :
    π - arccos ((1 * 0 + 1 * 1 + 1 * φ) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 1 ^ 2 + φ ^ 2))) = theta1 := by
  unfold theta1
  rw [Real.arccos_neg]
  congr 2
  have hφ : φ = (1 + √5) / 2 := rfl
  have hden : 0 < √(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 1 ^ 2 + φ ^ 2) := by positivity
  symm
  apply sqrt_eq_of_sq (div_nonneg (by rw [hφ]; positivity) hden.le)
  rw [div_pow, mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity), hφ,
    div_eq_div_iff (by positivity) (by norm_num)]
  linear_combination ((-12 - 6 * √5) / 4 : ℝ) * sqrt5_sq

/-- θ₂ is π minus the angle between the outward normals `(1,1,1)` and `(0,φ,φ−1)` of two adjacent hexagons. -/
theorem theta2_from_normals :
    π - arccos ((1 * 0 + 1 * φ + 1 * (φ - 1)) /
      (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + φ ^ 2 + (φ - 1) ^ 2))) = theta2 := by
  unfold theta2
  rw [Real.arccos_neg]
  congr 2
  have hφ : φ = (1 + √5) / 2 := rfl
  have h3 : (0 : ℝ) ^ 2 + φ ^ 2 + (φ - 1) ^ 2 = 3 := by
    rw [hφ]; linear_combination (1 / 2 : ℝ) * sqrt5_sq
  have hn : 1 * 0 + 1 * φ + 1 * (φ - 1) = √5 := by rw [hφ]; ring
  rw [h3, hn, show (1 : ℝ) ^ 2 + 1 ^ 2 + 1 ^ 2 = 3 by norm_num, Real.mul_self_sqrt (by norm_num)]

/-! ### The Dehn invariant -/

lemma mk_eq_of_sub (x y : ℝ) (q : ℚ) (h : x - y = q * π) :
    (Submodule.Quotient.mk x : DehnCanon.Library.Angle) = Submodule.Quotient.mk y := by
  rw [Submodule.Quotient.eq, mem_ratPi_iff]; exact ⟨q, h⟩

lemma dehn_append (E F : List (ℝ × ℝ)) : dehn (E ++ F) = dehn E + dehn F := by
  simp [dehn, List.map_append, List.sum_append]

lemma dehn_replicate (n : ℕ) (L θ : ℝ) : dehn (List.replicate n (L, θ)) = ((n : ℝ) * L) ⊗ₜ[ℚ]
    (Submodule.Quotient.mk θ : DehnCanon.Library.Angle) := by
  induction n with
  | zero => simp [dehn]
  | succ n ih =>
    rw [List.replicate_succ, show (L, θ) :: List.replicate n (L, θ) = [(L, θ)] ++ List.replicate n (L, θ) from rfl,
      dehn_append, ih]
    simp only [dehn, edgeTerm, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
    rw [← add_tmul]; congr 1; push_cast; ring

lemma dehn_replicate_rat (n : ℕ) (L : ℝ) (q : ℚ) : dehn (List.replicate n (L, q * π)) = 0 := by
  apply dehn_eq_zero_of_rational
  intro e he
  rw [List.mem_replicate] at he
  exact ⟨q, by rw [he.2]⟩

/-- **The Dehn invariant of the C60 Heptahedron is `(3/2)·a ⊗ [α] = 1 ⊗ [α]`** (`a = 2/3`, the TI edge). -/
theorem dehn_c60Heptahedron :
    dehn c60HeptahedronEdges = (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : DehnCanon.Library.Angle) := by
  unfold c60HeptahedronEdges
  rw [dehn_append, dehn_append, dehn_append,
    show π / 2 = ((1 / 2 : ℚ) : ℝ) * π by push_cast; ring,
    show 2 * π / 5 = ((2 / 5 : ℚ) : ℝ) * π by push_cast; ring,
    dehn_replicate_rat, dehn_replicate_rat, add_zero, add_zero,
    dehn_replicate, dehn_replicate]
  rw [← tmul_add,
    show (Submodule.Quotient.mk theta1 : DehnCanon.Library.Angle) + Submodule.Quotient.mk (theta2 / 2) =
      Submodule.Quotient.mk (theta1 + theta2 / 2) from rfl]
  have h1 : (Submodule.Quotient.mk (theta1 + theta2 / 2) : DehnCanon.Library.Angle) =
      (1 / 2 : ℚ) • Submodule.Quotient.mk wordAlpha := by
    rw [← Submodule.Quotient.mk_smul]
    apply mk_eq_of_sub _ _ 1
    rw [theta1_eq, theta2_eq, Rat.smul_def]; push_cast; ring
  rw [h1, ← TensorProduct.smul_tmul]
  congr 1
  rw [Rat.smul_def]; unfold tiEdge; push_cast; norm_num

/-- **The Dehn invariant of the C60 Heptahedron is not zero.** -/
theorem dehn_c60Heptahedron_ne_zero : dehn c60HeptahedronEdges ≠ 0 := by
  rw [dehn_c60Heptahedron]
  exact edgeTerm_ne_zero one_ne_zero wordAlpha_not_ratPi

/-- Control: the truncated icosahedron has Dehn invariant `20 ⊗ [α]`, twenty times the piece's, as it must,
since twenty congruent copies of the piece fill it. -/
theorem dehn_truncatedIcosahedron :
    dehn truncatedIcosahedronEdges = (20 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : DehnCanon.Library.Angle) ∧
      dehn truncatedIcosahedronEdges = (20 : ℚ) • dehn c60HeptahedronEdges := by
  have h : dehn truncatedIcosahedronEdges = (20 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : DehnCanon.Library.Angle) := by
    unfold truncatedIcosahedronEdges
    rw [dehn_append, dehn_replicate, dehn_replicate,
      show ((60 : ℕ) : ℝ) * tiEdge = (2 : ℚ) • ((30 : ℕ) * tiEdge) by rw [Rat.smul_def]; push_cast; ring,
      TensorProduct.smul_tmul, ← tmul_add, ← Submodule.Quotient.mk_smul,
      show (Submodule.Quotient.mk ((2 : ℚ) • theta1) : DehnCanon.Library.Angle) + Submodule.Quotient.mk theta2 =
        Submodule.Quotient.mk ((2 : ℚ) • theta1 + theta2) from rfl,
      mk_eq_of_sub ((2 : ℚ) • theta1 + theta2) wordAlpha 2 (by
        rw [theta1_eq, theta2_eq, Rat.smul_def]; push_cast; ring)]
    congr 1; unfold tiEdge; push_cast; norm_num
  refine ⟨h, ?_⟩
  rw [h, dehn_c60Heptahedron, TensorProduct.smul_tmul', Rat.smul_def]
  norm_num

end HeptahedraLadder.C60
