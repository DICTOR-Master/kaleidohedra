/-
Debrunner's theorem, step 3, item 4: cancellation inside a finite patch of tiles, and the reduction of the theorem
to a counting statement.

For a finite set `F` of tiles, the *boundary tiles* `boundaryTiles T F` are the tiles of `F` that meet a tile
outside `F`.  At a point all of whose tiles lie in `F` the Hadwiger densities of the tiles of `F` add to zero, for
almost every point (`ae_sum_hDensity_eq_zero`, from the cancellation along edges, `edge_sum_hDensity_null`).
Elsewhere only boundary tiles contribute.  So (3-space, solid polytope tiles):

* **`abs_sum_hadwiger_le`**: `|Σ_{i ∈ F} Φ_f(T i)| ≤ Σ_{i ∈ boundary of F} ∫ |hDensity (T i)| dH¹`;
* for DICTO's `IsTiling` by a convex polytope `P`, **`IsTiling.card_mul_abs_hadwiger_le`**:
  `#F · |Φ_f(P)| ≤ #(boundary of F) · ∫ |hDensity P| dH¹` (the integral is the same for every congruent copy,
  `integral_abs_hDensity_image`);
* **`IsTiling.dehnSet_eq_zero_of_folner`**: if there are finite patches whose boundary is an arbitrarily small
  fraction of the patch (`#∂F ≤ ε · #F`, `F` non-empty), then `dehnSet P = 0`.

What is left for Debrunner's theorem is that counting statement (the patches of tiles meeting a large ball:
volume counts, `#F ~ n³`, `#∂F = O(n²)`).

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Faces

@[expose] public section

set_option linter.unusedSectionVars false

open scoped RealInnerProductSpace Real Topology
open Set MeasureTheory Measure Module Filter
open DehnCanon.Library

namespace Debrunner

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The tiles of the finite patch `F` that meet a tile outside `F`. -/
noncomputable def boundaryTiles {ι : Type*} (T : ι → Set E) (F : Finset ι) : Finset ι := by
  classical exact F.filter fun i => ∃ j ∉ F, (T i ∩ T j).Nonempty

lemma mem_boundaryTiles {ι : Type*} {T : ι → Set E} {F : Finset ι} {i : ι} :
    i ∈ boundaryTiles T F ↔ i ∈ F ∧ ∃ j ∉ F, (T i ∩ T j).Nonempty := by
  classical
  unfold boundaryTiles
  exact Finset.mem_filter

lemma boundaryTiles_subset {ι : Type*} (T : ι → Set E) (F : Finset ι) : boundaryTiles T F ⊆ F :=
  fun _ h => (mem_boundaryTiles.1 h).1

lemma hDensity_of_notMem (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E} {y : E} (hy : y ∉ P) :
    hDensity f hf P y = 0 := by
  rw [hDensity, edgeAngle_of_notMem hy, map_zero, Rat.cast_zero]

/-- At a point all of whose tiles lie in `F`, the sum over `F` is the sum over the tiles at the point. -/
lemma sum_eq_sum_tilesAt (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {ι : Type*} {T : ι → Set E} (hlf : LocFin T)
    (F : Finset ι) {y : E} (hF : ∀ i, y ∈ T i → i ∈ F) :
    ∑ i ∈ F, hDensity f hf (T i) y = ∑ i ∈ (tilesAt_finite hlf y).toFinset, hDensity f hf (T i) y := by
  symm
  refine Finset.sum_subset (fun i hi => hF i ((Set.Finite.mem_toFinset (tilesAt_finite hlf y)).1 hi))
    fun i _ hi => ?_
  refine hDensity_of_notMem f hf fun hy => hi ?_
  exact (Set.Finite.mem_toFinset (tilesAt_finite hlf y)).2 hy

/-- **Inside a patch the densities cancel almost everywhere**: the points all of whose tiles lie in `F` where the
densities of the tiles of `F` do not add to zero have length zero. -/
theorem ae_sum_hDensity_eq_zero [Fact (finrank ℝ E = 3)] {ι : Type*} {T : ι → Set E}
    (hpoly : ∀ i, IsPoly (T i)) (hint : ∀ i, (interior (T i)).Nonempty) (hlf : LocFin T)
    (hcover : ⋃ i, T i = univ) (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (F : Finset ι) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    μH[1] {y | (∀ i, y ∈ T i → i ∈ F) ∧ ∑ i ∈ F, hDensity f hf (T i) y ≠ 0} = 0 := by
  refine measure_mono_null (t := ⋃ i ∈ (F : Set ι), ⋃ S ∈ edgeCones (T i),
    {y | y ∈ edgeSet (T i) S ∧ ∑ j ∈ (tilesAt_finite hlf y).toFinset, hDensity f hf (T j) y ≠ 0}) ?_ ?_
  · rintro y ⟨hF, hne⟩
    have heq := sum_eq_sum_tilesAt f hf hlf F hF
    obtain ⟨i, hiF, hi⟩ := Finset.exists_ne_zero_of_sum_ne_zero hne
    have he : IsEdgePoint (T i) y := by
      by_contra h; exact hi (hDensity_of_not_isEdgePoint f hf h)
    refine mem_biUnion (Finset.mem_coe.2 hiF) (mem_biUnion ⟨y, he, rfl⟩ ⟨⟨he.1, rfl⟩, ?_⟩)
    rwa [← heq]
  · refine (measure_biUnion_null_iff F.countable_toSet).2 fun i _ =>
      (measure_biUnion_null_iff (edgeCones_finite (hpoly i)).countable).2 fun S hS =>
        edge_sum_hDensity_null hpoly hint hlf hcover hdisj i hS f hf

/-- Off that null set, only boundary tiles contribute. -/
lemma abs_sum_le_boundary (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {ι : Type*} {T : ι → Set E} (F : Finset ι)
    {y : E} (hy : ¬ ((∀ i, y ∈ T i → i ∈ F) ∧ ∑ i ∈ F, hDensity f hf (T i) y ≠ 0)) :
    |∑ i ∈ F, hDensity f hf (T i) y| ≤ ∑ i ∈ boundaryTiles T F, |hDensity f hf (T i) y| := by
  by_cases hF : ∀ i, y ∈ T i → i ∈ F
  · have h0 : ∑ i ∈ F, hDensity f hf (T i) y = 0 := by
      by_contra h; exact hy ⟨hF, h⟩
    rw [h0, abs_zero]
    exact Finset.sum_nonneg fun _ _ => abs_nonneg _
  · push Not at hF
    obtain ⟨j, hyj, hjF⟩ := hF
    refine (Finset.abs_sum_le_sum_abs _ _).trans (le_of_eq ?_)
    symm
    refine Finset.sum_subset (boundaryTiles_subset T F) fun i hiF hiB => ?_
    by_contra hne
    have hyi : y ∈ T i := by
      by_contra hyi
      exact hne (by rw [hDensity_of_notMem f hf hyi, abs_zero])
    exact hiB (mem_boundaryTiles.2 ⟨hiF, j, hjF, y, hyi, hyj⟩)

/-- **The boundary estimate**: for a finite patch `F` of a tiling by solid polytopes in 3-space,
`|Σ_{i ∈ F} Φ_f(T i)| ≤ Σ over the boundary tiles of ∫ |hDensity| dH¹`. -/
theorem abs_sum_hadwiger_le [Fact (finrank ℝ E = 3)] {ι : Type*} {T : ι → Set E}
    (hpoly : ∀ i, IsPoly (T i)) (hint : ∀ i, (interior (T i)).Nonempty) (hlf : LocFin T)
    (hcover : ⋃ i, T i = univ) (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (F : Finset ι) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    |∑ i ∈ F, hadwiger f hf (dehnSet (T i))| ≤
      ∑ i ∈ boundaryTiles T F, ∫ y, |hDensity f hf (T i) y| ∂μH[1] := by
  rw [sum_hadwiger_eq_integral f hf F T fun i _ => hpoly i]
  have hae : ∀ᵐ y ∂μH[1], |∑ i ∈ F, hDensity f hf (T i) y| ≤
      ∑ i ∈ boundaryTiles T F, |hDensity f hf (T i) y| :=
    (measure_eq_zero_iff_ae_notMem.1 (ae_sum_hDensity_eq_zero hpoly hint hlf hcover hdisj F f hf)).mono
      fun y hy => abs_sum_le_boundary f hf F hy
  calc |∫ y, ∑ i ∈ F, hDensity f hf (T i) y ∂μH[1]|
      ≤ ∫ y, |∑ i ∈ F, hDensity f hf (T i) y| ∂μH[1] := abs_integral_le_integral_abs
    _ ≤ ∫ y, ∑ i ∈ boundaryTiles T F, |hDensity f hf (T i) y| ∂μH[1] :=
        integral_mono_ae (integrable_finsetSum _ fun i _ => integrable_hDensity f hf (hpoly i)).abs
          (integrable_finsetSum _ fun i _ => (integrable_hDensity f hf (hpoly i)).abs) hae
    _ = ∑ i ∈ boundaryTiles T F, ∫ y, |hDensity f hf (T i) y| ∂μH[1] :=
        integral_finsetSum _ fun i _ => (integrable_hDensity f hf (hpoly i)).abs

/-- The integral of `|hDensity|` is the same for a congruent copy. -/
theorem integral_abs_hDensity_image (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) (g : E ≃ᵃⁱ[ℝ] E) (P : Set E) :
    ∫ y, |hDensity f hf (g '' P) y| ∂μH[1] = ∫ x, |hDensity f hf P x| ∂μH[1] := by
  have hmp := g.toIsometryEquiv.measurePreserving_hausdorffMeasure 1
  have hme : MeasurableEmbedding g.toIsometryEquiv := g.toIsometryEquiv.toHomeomorph.measurableEmbedding
  rw [← hmp.integral_comp hme]
  congr 1
  funext x
  show |hDensity f hf (g '' P) (g x)| = _
  rw [hDensity_image]

/-! ### DICTO's `IsTiling`: the reduction to counting -/

/-- **The boundary estimate for a tiling by congruent copies of a convex polytope**:
`#F · |Φ_f(P)| ≤ #(boundary of F) · ∫ |hDensity P| dH¹`. -/
theorem IsTiling.card_mul_abs_hadwiger_le {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space}
    (h : IsTiling P g) (hP : IsPoly P) (F : Finset ι) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    (F.card : ℝ) * |hadwiger f hf (dehnSet P)| ≤
      (boundaryTiles (fun i => g i '' P) F).card * ∫ x, |hDensity f hf P x| ∂μH[1] := by
  have h1 := abs_sum_hadwiger_le (fun i => hP.image (g i)) (fun i => interior_image_nonempty (g i) h.1.2.2)
    h.locFin h.cover h.disj F f hf
  rw [sum_hadwiger_copies f hf F g P, abs_mul, Nat.abs_cast] at h1
  simp only [integral_abs_hDensity_image, Finset.sum_const, nsmul_eq_mul] at h1
  exact h1

/-- **Debrunner's theorem, reduced to counting**: if a tiling of space by congruent copies of a convex polytope
`P` has finite non-empty patches whose boundary tiles are an arbitrarily small fraction of the patch, then
`dehnSet P = 0`. -/
theorem IsTiling.dehnSet_eq_zero_of_folner {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space}
    (h : IsTiling P g) (hP : IsPoly P)
    (hF : ∀ ε : ℝ, 0 < ε → ∃ F : Finset ι, F.Nonempty ∧
      ((boundaryTiles (fun i => g i '' P) F).card : ℝ) ≤ ε * F.card) :
    dehnSet P = 0 := by
  rw [dehnSet_eq_zero_iff_hadwiger]
  intro f hf
  set M := ∫ x, |hDensity f hf P x| ∂μH[1]
  have hM : 0 ≤ M := integral_nonneg fun _ => abs_nonneg _
  have key : ∀ ε : ℝ, 0 < ε → |hadwiger f hf (dehnSet P)| ≤ ε * M := by
    intro ε hε
    obtain ⟨F, hne, hb⟩ := hF ε hε
    have hc : (0 : ℝ) < F.card := by exact_mod_cast hne.card_pos
    have h1 := h.card_mul_abs_hadwiger_le hP F f hf
    have h2 : ((boundaryTiles (fun i => g i '' P) F).card : ℝ) * M ≤ ε * F.card * M :=
      mul_le_mul_of_nonneg_right hb hM
    have h3 : (F.card : ℝ) * |hadwiger f hf (dehnSet P)| ≤ F.card * (ε * M) := by
      nlinarith
    exact le_of_mul_le_mul_left h3 hc
  have h0 : |hadwiger f hf (dehnSet P)| ≤ 0 := by
    refine le_of_forall_pos_le_add fun δ hδ => ?_
    have := key (δ / (M + 1)) (by positivity)
    have h4 : δ / (M + 1) * M ≤ δ := by
      rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
      nlinarith
    linarith
  exact abs_nonpos_iff.1 h0

end Debrunner
