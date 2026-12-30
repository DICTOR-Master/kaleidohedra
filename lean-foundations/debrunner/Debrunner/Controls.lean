/-
Controls for `Debrunner.DehnEdges`: the edge reading is not vacuous, and each of its two factors matters.

* The regular tetrahedron of the canon (`tetraSet`, Dehn invariant not zero) has at least one edge in the sense
  of `edges` (`control_tetra_has_edge`); so `edgeCones` is not always empty.
* Dropping the dihedral angles (all set to 0), or the lengths (all set to 0), gives a sum that is zero, which
  differs from the tetrahedron's Dehn invariant (`control_angles_matter`, `control_lengths_matter`).
* Positive control: for the cube of the canon (Dehn invariant zero) the edge sum is zero
  (`control_cube_edge_sum`), as it must be.

With Claude (Anthropic). No `sorry`.
-/
module

public import Debrunner.DehnEdges
public import DehnCanon.Dehn4Similar
public import Debrunner.Hadwiger
public import Debrunner.AngleSum

@[expose] public section

open DehnCanon.Library
open scoped RealInnerProductSpace

namespace Debrunner

theorem control_tetra_has_edge : (edgeCones tetraSet).Nonempty := by
  by_contra h
  rw [Set.not_nonempty_iff_eq_empty] at h
  apply dehnSet_tetra_ne_zero
  rw [dehnSet_eq_sum_edgeCones isPoly_tetra]
  apply Finset.sum_eq_zero
  intro T hT
  rw [Set.Finite.mem_toFinset, h] at hT
  exact absurd hT (Set.notMem_empty T)

theorem control_tetra_edges_nonempty : (edges tetraSet).Nonempty :=
  control_tetra_has_edge.image _

theorem control_angles_matter :
    dehnSet tetraSet ≠ ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm (edgeLength e) 0 := by
  have h0 : ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm (edgeLength e) 0 = 0 := by
    apply Finset.sum_eq_zero; intro e _
    have := edgeTerm_rat (edgeLength e) 0
    rwa [Rat.cast_zero, zero_mul] at this
  rw [h0]; exact dehnSet_tetra_ne_zero

theorem control_lengths_matter :
    dehnSet tetraSet ≠ ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm 0 (edgeDihedral tetraSet e) := by
  have h0 : ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm 0 (edgeDihedral tetraSet e) = 0 := by
    apply Finset.sum_eq_zero; intro e _
    exact TensorProduct.zero_tmul _ _
  rw [h0]; exact dehnSet_tetra_ne_zero

theorem control_cube_edge_sum :
    ∑ e ∈ (edges_finite (isPoly_cube 1)).toFinset, edgeTerm (edgeLength e) (edgeDihedral (cubeSet 1) e) = 0 := by
  rw [← dehnSet_eq_sum_edges (isPoly_cube 1)]
  exact dehnSet_cube 1 one_pos

/-! ### Controls for `Debrunner.Hadwiger`

* Must fail: without `f π = 0` the map `ℓ ⊗ θ ↦ ℓ · f θ` is not well defined on the Dehn target
  (`control_hadwiger_needs_pi`: some `f` admits no such linear map).
* Positive twins: some Hadwiger invariant of the regular tetrahedron is non-zero
  (`control_hadwiger_tetra`, so the separation is not vacuous); all vanish on the cube (`control_hadwiger_cube`).
-/

theorem control_hadwiger_needs_pi :
    ∃ f : ℝ →ₗ[ℚ] ℚ, ¬ ∃ Φ : DehnSpace →ₗ[ℚ] ℝ, ∀ ℓ θ : ℝ, Φ (edgeTerm ℓ θ) = ℓ * (f θ : ℝ) := by
  obtain ⟨f, hf⟩ : ∃ f : Module.Dual ℚ ℝ, f Real.pi ≠ 0 := by
    by_contra hc
    push Not at hc
    exact Real.pi_ne_zero ((Module.forall_dual_apply_eq_zero_iff ℚ Real.pi).1 hc)
  refine ⟨f, fun ⟨Φ, hΦ⟩ => hf ?_⟩
  have h1 := hΦ 1 Real.pi
  have h0 : edgeTerm 1 Real.pi = 0 := by
    have := edgeTerm_rat 1 1
    rwa [Rat.cast_one, one_mul] at this
  rw [h0, map_zero, one_mul] at h1
  exact_mod_cast h1.symm

theorem control_hadwiger_tetra :
    ∃ (f : ℝ →ₗ[ℚ] ℚ) (hf : f Real.pi = 0), hadwiger f hf (dehnSet tetraSet) ≠ 0 := by
  by_contra h
  push Not at h
  exact dehnSet_tetra_ne_zero ((dehnSet_eq_zero_iff_hadwiger _).2 h)

theorem control_hadwiger_cube (f : ℝ →ₗ[ℚ] ℚ) (hf : f Real.pi = 0) :
    hadwiger f hf (dehnSet (cubeSet 1)) = 0 := by
  rw [dehnSet_cube 1 one_pos, map_zero]

/-! ### Controls for `Debrunner.AngleSum`

The line `K` = the third coordinate axis of `R3`, the half-space `H = {x₀ ≤ 0}` and its mirror `H' = {x₀ ≥ 0}`.

* Positive: `H` has angle π round `K` (`control_halfSpace_angle`); `H` and `H'` have disjoint interiors and
  cover space, and their angles add to 2π by the theorem (`control_two_halfSpaces`).
* Must fail: the sum is 2π *without the cover hypothesis* (`control_cover_needed`: the single half-space is a
  counterexample, π ≠ 2π); and *without disjoint interiors* (`control_disjoint_needed`: space taken twice
  covers, angle sum 4π).
-/

/-- The third coordinate axis. -/
noncomputable def axisK : Submodule ℝ R3 := ℝ ∙ EuclideanSpace.single 2 1

/-- The first unit normal. -/
noncomputable def nrm : R3 := EuclideanSpace.single 0 1

lemma nrm_ne_zero : nrm ≠ 0 := by
  intro h
  have := congrArg (fun v : R3 => v 0) h
  simp [nrm] at this

lemma nrm_mem_orth : nrm ∈ axisKᗮ := by
  rw [axisK, Submodule.mem_orthogonal_singleton_iff_inner_right]
  simp [nrm, EuclideanSpace.inner_single_left]

lemma neg_nrm_mem_orth : -nrm ∈ axisKᗮ := Submodule.neg_mem _ nrm_mem_orth

/-- Opposite closed half-spaces have disjoint interiors. -/
lemma disjoint_interior_halfSpaces {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {c : E} (hc : c ≠ 0) :
    Disjoint (interior {v : E | ⟪c, v⟫ ≤ 0}) (interior {v : E | ⟪-c, v⟫ ≤ 0}) := by
  rw [Set.disjoint_left]
  intro v h1 h2
  have hcont : Continuous fun t : ℝ => v + t • c := by fun_prop
  have hev : (fun t : ℝ => v + t • c) ⁻¹' interior {v : E | ⟪c, v⟫ ≤ 0} ∈ nhds (0 : ℝ) :=
    hcont.continuousAt.preimage_mem_nhds (by rw [zero_smul, add_zero]; exact isOpen_interior.mem_nhds h1)
  have h4 : ∀ᶠ t in nhdsWithin (0 : ℝ) (Set.Ioi 0), v + t • c ∈ interior {v : E | ⟪c, v⟫ ≤ 0} :=
    nhdsWithin_le_nhds hev
  have h3 := h4.and (self_mem_nhdsWithin (s := Set.Ioi (0 : ℝ)) (a := 0))
  obtain ⟨t, ht, htpos⟩ := h3.exists
  have ha0 : v + t • c ∈ {v : E | ⟪c, v⟫ ≤ 0} := interior_subset ht
  have hb0 : v ∈ {v : E | ⟪-c, v⟫ ≤ 0} := interior_subset h2
  have ha : ⟪c, v + t • c⟫ ≤ 0 := ha0
  have hb : ⟪-c, v⟫ ≤ 0 := hb0
  rw [inner_add_right, inner_smul_right] at ha
  rw [inner_neg_left] at hb
  have hcc : 0 < ⟪c, c⟫ := real_inner_self_pos.2 hc
  have htp : (0 : ℝ) < t := htpos
  nlinarith

theorem control_halfSpace_angle : wedgeAngle {v : R3 | ⟪nrm, v⟫ ≤ 0} axisK = Real.pi :=
  wedgeAngle_halfSpace axisK nrm_ne_zero nrm_mem_orth

lemma halfSpaces_cover : (⋃ i, (![{v : R3 | ⟪nrm, v⟫ ≤ 0}, {v : R3 | ⟪-nrm, v⟫ ≤ 0}] : Fin 2 → Set R3) i)
    = Set.univ := by
  apply Set.eq_univ_of_forall
  intro v
  rw [Set.mem_iUnion]
  rcases le_total ⟪nrm, v⟫ 0 with h | h
  · exact ⟨0, h⟩
  · refine ⟨1, ?_⟩
    show ⟪-nrm, v⟫ ≤ 0
    rw [inner_neg_left]; linarith

theorem control_two_halfSpaces :
    ∑ i, wedgeAngle ((![{v : R3 | ⟪nrm, v⟫ ≤ 0}, {v : R3 | ⟪-nrm, v⟫ ≤ 0}] : Fin 2 → Set R3) i) axisK
      = 2 * Real.pi := by
  apply wedgeAngle_sum_eq_two_pi
  · intro i; fin_cases i
    · exact convex_halfSpace' nrm
    · exact convex_halfSpace' (-nrm)
  · intro i; fin_cases i
    · exact halfSpace_add_mem nrm_mem_orth
    · exact halfSpace_add_mem neg_nrm_mem_orth
  · intro i j hij
    fin_cases i <;> fin_cases j
    · exact absurd rfl hij
    · exact disjoint_interior_halfSpaces nrm_ne_zero
    · have := disjoint_interior_halfSpaces nrm_ne_zero
      exact this.symm
    · exact absurd rfl hij
  · exact halfSpaces_cover

/-- Must fail: the cover hypothesis cannot be dropped (a single half-space has angle π, not 2π). -/
theorem control_cover_needed :
    ¬ ∀ T : Fin 1 → Set R3, (∀ i, Convex ℝ (T i)) → (∀ i, ∀ v ∈ T i, ∀ k ∈ axisK, v + k ∈ T i) →
      (Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) →
      ∑ i, wedgeAngle (T i) axisK = 2 * Real.pi := by
  intro h
  have := h (fun _ => {v : R3 | ⟪nrm, v⟫ ≤ 0}) (fun _ => convex_halfSpace' nrm)
    (fun _ => halfSpace_add_mem nrm_mem_orth) (fun i j hij => absurd (Subsingleton.elim i j) hij)
  rw [Fin.sum_univ_one, control_halfSpace_angle] at this
  linarith [Real.pi_pos]

/-- Must fail: disjointness of interiors cannot be dropped (space taken twice: 4π). -/
theorem control_disjoint_needed :
    ¬ ∀ T : Fin 2 → Set R3, (∀ i, Convex ℝ (T i)) → (∀ i, ∀ v ∈ T i, ∀ k ∈ axisK, v + k ∈ T i) →
      (⋃ i, T i) = Set.univ → ∑ i, wedgeAngle (T i) axisK = 2 * Real.pi := by
  intro h
  have := h (fun _ => Set.univ) (fun _ => convex_univ) (fun _ _ _ _ _ => Set.mem_univ _)
    (Set.iUnion_const _)
  rw [Fin.sum_univ_two, wedgeAngle_univ] at this
  linarith [Real.pi_pos]

end Debrunner
