/-
Debrunner's theorem, step 3, item 1: the Hadwiger invariant `Φ_f` as an integral over the edge points.

For `f : ℝ →ₗ[ℚ] ℚ` with `f π = 0` the *Hadwiger density* of a set `P` at a point `x` is
`hDensity f hf P x = f (dihedral angle class of P at x)` (the canon's `edgeAngle`, read through `angleFun`); it is
`f (dihedral (tcone P x))` at edge points and `0` elsewhere (`hDensity_of_isEdgePoint`,
`hDensity_of_not_isEdgePoint`, `hDensity_eq_indicator`).

For a convex polytope (`IsPoly`):
* `hadwiger_dehnSet_eq_integral`: `Φ_f(dehnSet P) = ∫ hDensity f hf P dH¹`;
* `hadwiger_dehnSet_eq_setIntegral`: `Φ_f(dehnSet P) = ∫ over the edge points x of P of f(dihedral (tcone P x)) dH¹`;
* `integrable_hDensity`, and the sum over finitely many polytopes (`sum_hadwiger_eq_integral`).

Congruent copies: `hDensity_image` (the density moves with the isometry), `hadwiger_dehnSet_image`,
`integral_hDensity_image`, `sum_hadwiger_copies` (`Σ over n copies of P of Φ_f = n · Φ_f(P)`), from the canon's
`dehnSet_image`.

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Hadwiger

@[expose] public section

set_option linter.unusedSectionVars false

open scoped RealInnerProductSpace Real
open Set MeasureTheory Measure Module TensorProduct
open DehnCanon.Library

namespace Debrunner

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- **The Hadwiger density** of `P` at `x`: `f` of the dihedral angle class of `P` at `x` (zero off the edges). -/
noncomputable def hDensity (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (P : Set E) (x : E) : ℝ :=
  (angleFun f hf (edgeAngle P x) : ℝ)

lemma edgeAngle_of_isEdgePoint {P : Set E} {x : E} (hx : IsEdgePoint P x) :
    edgeAngle P x = Submodule.Quotient.mk (dihedral (tcone P x)) := by
  unfold edgeAngle theta; rw [ite_eq_left hx.2]; rfl

lemma edgeAngle_of_not_isEdgePoint {P : Set E} {x : E} (hx : ¬ IsEdgePoint P x) : edgeAngle P x = 0 := by
  by_cases hP : x ∈ P
  · unfold edgeAngle theta; rw [ite_eq_right fun h => hx ⟨hP, h⟩]
  · exact edgeAngle_of_notMem hP

lemma hDensity_of_isEdgePoint (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} {x : E} (hx : IsEdgePoint P x) :
    hDensity f hf P x = f (dihedral (tcone P x)) := by
  rw [hDensity, edgeAngle_of_isEdgePoint hx, angleFun_mk]

lemma hDensity_of_not_isEdgePoint (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} {x : E}
    (hx : ¬ IsEdgePoint P x) : hDensity f hf P x = 0 := by
  rw [hDensity, edgeAngle_of_not_isEdgePoint hx, map_zero, Rat.cast_zero]

/-- The density is `f(dihedral (tcone P x))` on the edge points of `P` and zero elsewhere. -/
lemma hDensity_eq_indicator (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (P : Set E) :
    hDensity f hf P = {x | IsEdgePoint P x}.indicator (fun x => (f (dihedral (tcone P x)) : ℝ)) := by
  funext x
  by_cases hx : IsEdgePoint P x
  · rw [indicator_of_mem (show x ∈ {x | IsEdgePoint P x} from hx), hDensity_of_isEdgePoint f hf hx]
  · rw [indicator_of_notMem (show x ∉ {x | IsEdgePoint P x} from hx), hDensity_of_not_isEdgePoint f hf hx]

/-- The density moves with a rigid motion. -/
lemma hDensity_image (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (g : E ≃ᵃⁱ[ℝ] E) (P : Set E) (x : E) :
    hDensity f hf (g '' P) (g x) = hDensity f hf P x := by
  rw [hDensity, hDensity, edgeAngle_image]

lemma isEdgePoint_iff_exists {P : Set E} {x : E} :
    IsEdgePoint P x ↔ ∃ T ∈ edgeCones P, x ∈ edgeSet P T :=
  ⟨fun hx => ⟨tcone P x, ⟨x, hx, rfl⟩, hx.1, rfl⟩, fun ⟨_, hT, hxT⟩ => isEdgePoint_of_mem_edgeSet hT hxT⟩

/-- The edge points of a polytope form a measurable set. -/
lemma measurableSet_isEdgePoint {P : Set E} (hP : IsPoly P) : MeasurableSet {x | IsEdgePoint P x} := by
  have h : {x | IsEdgePoint P x} = ⋃ T ∈ edgeCones P, edgeSet P T := by
    ext x; simp only [mem_ofPred_eq, mem_iUnion, exists_prop]; exact isEdgePoint_iff_exists
  rw [h]
  exact MeasurableSet.biUnion (edgeCones_finite hP).countable fun T _ => measurableSet_edgeSet hP T

/-- On a polytope the density is a finite sum of constants on the edges. -/
lemma hDensity_eq_sum (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P) (x : E) :
    hDensity f hf P x = ∑ T ∈ (edgeCones_finite hP).toFinset,
      (edgeSet P T).indicator (fun _ => (f (dihedral T) : ℝ)) x := by
  classical
  by_cases hx : IsEdgePoint P x
  · have hT : tcone P x ∈ (edgeCones_finite hP).toFinset := by
      rw [Set.Finite.mem_toFinset]; exact ⟨x, hx, rfl⟩
    rw [Finset.sum_eq_single_of_mem _ hT, indicator_of_mem (show x ∈ edgeSet P (tcone P x) from ⟨hx.1, rfl⟩),
      hDensity_of_isEdgePoint f hf hx]
    intro T _ hne
    exact indicator_of_notMem (fun h => hne h.2.symm) _
  · rw [hDensity_of_not_isEdgePoint f hf hx]
    symm
    refine Finset.sum_eq_zero fun T hT => indicator_of_notMem (fun h => hx ?_) _
    rw [Set.Finite.mem_toFinset] at hT
    exact isEdgePoint_of_mem_edgeSet hT h

/-- An edge with a non-zero angle class has finite length. -/
lemma edgeSet_measure_ne_top {P : Set E} (hP : IsPoly P) {T : Set E} (hθ : theta T ≠ 0) :
    μH[1] (edgeSet P T) ≠ ⊤ := by
  obtain ⟨hb, ι, _, a, b, rfl⟩ := hP
  refine ne_top_of_le_ne_top (support_finite a b hb) (measure_mono ?_)
  intro y hy
  show edgeAngle (sol a b) y ≠ 0
  unfold edgeAngle; rw [hy.2]; exact hθ

lemma integrable_edgeTerm (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P) {T : Set E}
    (hT : T ∈ edgeCones P) :
    Integrable ((edgeSet P T).indicator (fun _ => (f (dihedral T) : ℝ))) μH[1] := by
  by_cases h0 : (f (dihedral T) : ℝ) = 0
  · rw [h0]; simp
  · rw [integrable_indicator_iff (measurableSet_edgeSet hP T)]
    refine integrableOn_const (edgeSet_measure_ne_top hP ?_)
    rw [theta_of_mem_edgeCones hT]
    intro h
    apply h0
    have e : f (dihedral T) = angleFun f hf (Submodule.Quotient.mk (dihedral T)) := rfl
    rw [e, h, map_zero, Rat.cast_zero]

/-- **The density of a polytope is integrable** for the length measure. -/
lemma integrable_hDensity (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P) :
    Integrable (hDensity f hf P) μH[1] := by
  have h : hDensity f hf P = fun x => ∑ T ∈ (edgeCones_finite hP).toFinset,
      (edgeSet P T).indicator (fun _ => (f (dihedral T) : ℝ)) x := funext (hDensity_eq_sum f hf hP)
  rw [h]
  exact integrable_finsetSum _ fun T hT =>
    integrable_edgeTerm f hf hP ((Set.Finite.mem_toFinset _).1 hT)

/-- `Φ_f(P) = Σ over edge cones T of length(edge of T) · f(dihedral T)`. -/
theorem hadwiger_dehnSet_eq_sum_cones (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P) :
    hadwiger f hf (dehnSet P) = ∑ T ∈ (edgeCones_finite hP).toFinset,
      (μH[1] (edgeSet P T)).toReal * (f (dihedral T) : ℝ) := by
  rw [dehnSet_eq_sum_edgeTerm hP, hadwiger_sum]
  exact Finset.sum_congr rfl fun T _ => hadwiger_edgeTerm f hf _ _

/-- **The integral form of the Hadwiger invariant**: for a convex polytope,
`Φ_f(dehnSet P) = ∫ hDensity f hf P dH¹`. -/
theorem hadwiger_dehnSet_eq_integral (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P) :
    hadwiger f hf (dehnSet P) = ∫ x, hDensity f hf P x ∂μH[1] := by
  have h : (fun x => hDensity f hf P x) = fun x => ∑ T ∈ (edgeCones_finite hP).toFinset,
      (edgeSet P T).indicator (fun _ => (f (dihedral T) : ℝ)) x := funext (hDensity_eq_sum f hf hP)
  rw [h, integral_finsetSum _ fun T hT => integrable_edgeTerm f hf hP ((Set.Finite.mem_toFinset _).1 hT),
    hadwiger_dehnSet_eq_sum_cones f hf hP]
  refine Finset.sum_congr rfl fun T _ => ?_
  rw [integral_indicator_const _ (measurableSet_edgeSet hP T), smul_eq_mul, measureReal_def]

/-- **The integral form over the edge points**: for a convex polytope,
`Φ_f(dehnSet P) = ∫ over the edge points x of P of f(dihedral (tcone P x)) dH¹`. -/
theorem hadwiger_dehnSet_eq_setIntegral (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P) :
    hadwiger f hf (dehnSet P) = ∫ x in {x | IsEdgePoint P x}, (f (dihedral (tcone P x)) : ℝ) ∂μH[1] := by
  rw [hadwiger_dehnSet_eq_integral f hf hP, hDensity_eq_indicator,
    integral_indicator (measurableSet_isEdgePoint hP)]

/-- A congruent copy has the same Hadwiger invariant. -/
theorem hadwiger_dehnSet_image (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (g : E ≃ᵃⁱ[ℝ] E) (P : Set E) :
    hadwiger f hf (dehnSet (g '' P)) = hadwiger f hf (dehnSet P) := by
  rw [dehnSet_image]

/-- The integral of the density is the same for a congruent copy. -/
theorem integral_hDensity_image (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} (hP : IsPoly P)
    (g : E ≃ᵃⁱ[ℝ] E) :
    ∫ x, hDensity f hf (g '' P) x ∂μH[1] = ∫ x, hDensity f hf P x ∂μH[1] := by
  rw [← hadwiger_dehnSet_eq_integral f hf (hP.image g), ← hadwiger_dehnSet_eq_integral f hf hP,
    dehnSet_image]

/-- **Sum over finitely many polytopes**: `Σ Φ_f(T i) = ∫ Σ hDensity (T i) dH¹`. -/
theorem sum_hadwiger_eq_integral (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {ι : Type*} (s : Finset ι)
    (T : ι → Set E) (hT : ∀ i ∈ s, IsPoly (T i)) :
    ∑ i ∈ s, hadwiger f hf (dehnSet (T i)) = ∫ x, ∑ i ∈ s, hDensity f hf (T i) x ∂μH[1] := by
  rw [integral_finsetSum s fun i hi => integrable_hDensity f hf (hT i hi)]
  exact Finset.sum_congr rfl fun i hi => hadwiger_dehnSet_eq_integral f hf (hT i hi)

/-- `n` congruent copies of `P` have total Hadwiger invariant `n · Φ_f(P)`. -/
theorem sum_hadwiger_copies (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {ι : Type*} (s : Finset ι)
    (g : ι → E ≃ᵃⁱ[ℝ] E) (P : Set E) :
    ∑ i ∈ s, hadwiger f hf (dehnSet (g i '' P)) = s.card * hadwiger f hf (dehnSet P) := by
  simp only [hadwiger_dehnSet_image, Finset.sum_const, nsmul_eq_mul]

end Debrunner
