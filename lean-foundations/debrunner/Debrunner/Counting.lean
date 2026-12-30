/-
Debrunner's theorem, route step 5: the counting step.

For DICTO's `IsTiling` (copies `g i '' P` of a convex body `P` by isometries, covering space, with pairwise
disjoint interiors, locally finite), the patch `ballPatch h R` is the set of tiles meeting the closed ball
`B(0,R)`; it is finite by local finiteness.  With `D = diam P`:

* **volumes add**: congruent tiles have the volume of `P` (`volume_tile`), two tiles meet in a null set (their
  intersection lies in the two frontiers, null for convex sets, `Convex.addHaar_frontier`), so `k` tiles inside a
  set `B` give `k · vol P ≤ vol B` (`card_mul_le_volume`); a set covered by `k` tiles has
  `vol ≤ k · vol P` (`volume_le_card_mul`);
* **the patch is large**: `vol B(0,R) ≤ #F_R · vol P` (`volume_ball_le_card`);
* **the boundary is thin**: every boundary tile of `F_R` (a tile of `F_R` meeting a tile outside `F_R`) lies in
  the shell `R − D < |x| ≤ R + D` (`boundaryTiles_subset_shell`), so
  `#∂F_R · vol P ≤ vol(shell) = ((R+D)³ − (R−D)³) · vol B(0,1)` (`card_boundary_mul_le`);
* **the Følner property** (`IsTiling.folner`): for every `ε > 0` some non-empty patch has `#∂F ≤ ε · #F`
  (take `R ≥ max(1, D, 8D/ε)`), which is exactly the hypothesis of `IsTiling.dehnSet_eq_zero_of_folner`.

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Cancel

@[expose] public section

set_option linter.unusedSectionVars false

open Set MeasureTheory Measure Metric Module
open scoped ENNReal

namespace Debrunner

/-! ### Volumes of tiles -/

/-- Every isometry of `Space` preserves volume (Mazur–Ulam: it is a linear isometry followed by a
translation). -/
theorem isometryEquiv_measurePreserving (f : Space ≃ᵢ Space) : MeasurePreserving f := by
  have h : (f : Space → Space) = (fun y => y + f 0) ∘ f.toRealLinearIsometryEquiv := by
    funext x; simp
  rw [h]
  exact (measurePreserving_add_right volume (f 0)).comp (LinearIsometryEquiv.measurePreserving _)

/-- An isometric copy of a measurable set has the same volume. -/
theorem volume_isometry_image (f : Space ≃ᵢ Space) {P : Set Space} (hP : MeasurableSet P) :
    volume (f '' P) = volume P := by
  have h : f '' P = f.symm ⁻¹' P := by
    ext x
    exact ⟨by rintro ⟨y, hy, rfl⟩; simpa using hy, fun hx => ⟨f.symm x, hx, by simp⟩⟩
  rw [h]
  exact (isometryEquiv_measurePreserving f.symm).measure_preimage hP.nullMeasurableSet

variable {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space}

/-- **Every tile has the volume of `P`.** -/
theorem IsTiling.volume_tile (h : IsTiling P g) (i : ι) : volume (g i '' P) = volume P :=
  volume_isometry_image (g i).toIsometryEquiv h.1.1.isClosed.measurableSet

lemma IsTiling.isCompact_tile (h : IsTiling P g) (i : ι) : IsCompact (g i '' P) :=
  h.1.1.image (g i).continuous

lemma IsTiling.convex_tile (h : IsTiling P g) (i : ι) : Convex ℝ (g i '' P) := by
  have := h.1.2.1.affine_image ((g i).toAffineEquiv : Space →ᵃ[ℝ] Space)
  simpa using this

/-- **Two different tiles meet in a null set**: the intersection lies in the two frontiers. -/
theorem IsTiling.volume_inter (h : IsTiling P g) {i j : ι} (hij : i ≠ j) :
    volume (g i '' P ∩ g j '' P) = 0 := by
  have hci := (h.isCompact_tile i).isClosed
  have hcj := (h.isCompact_tile j).isClosed
  refine measure_mono_null (t := frontier (g i '' P) ∪ frontier (g j '' P)) ?_
    (measure_union_null ((h.convex_tile i).addHaar_frontier volume)
      ((h.convex_tile j).addHaar_frontier volume))
  rintro x ⟨hxi, hxj⟩
  rw [hci.frontier_eq, hcj.frontier_eq]
  by_contra hx
  simp only [mem_union, mem_sdiff, not_or, not_and, not_not] at hx
  exact Set.disjoint_left.1 (h.disj hij) (hx.1 hxi) (hx.2 hxj)

/-- **Tiles inside a set**: `k` tiles inside `B` give `k · vol P ≤ vol B`. -/
theorem IsTiling.card_mul_le_volume (h : IsTiling P g) (S : Finset ι) {B : Set Space}
    (hS : ∀ i ∈ S, g i '' P ⊆ B) : (S.card : ℝ≥0∞) * volume P ≤ volume B := by
  have hsum : volume (⋃ i ∈ S, g i '' P) = ∑ i ∈ S, volume (g i '' P) :=
    measure_biUnion_finset₀ (fun i _ j _ hij => h.volume_inter hij)
      (fun i _ => (h.isCompact_tile i).isClosed.measurableSet.nullMeasurableSet)
  calc (S.card : ℝ≥0∞) * volume P = ∑ i ∈ S, volume (g i '' P) := by
        simp [h.volume_tile]
    _ = volume (⋃ i ∈ S, g i '' P) := hsum.symm
    _ ≤ volume B := measure_mono (iUnion₂_subset hS)

/-- **A set covered by tiles**: if `A` lies in the union of `k` tiles then `vol A ≤ k · vol P`. -/
theorem IsTiling.volume_le_card_mul (h : IsTiling P g) (S : Finset ι) {A : Set Space}
    (hA : A ⊆ ⋃ i ∈ S, g i '' P) : volume A ≤ (S.card : ℝ≥0∞) * volume P :=
  calc volume A ≤ volume (⋃ i ∈ S, g i '' P) := measure_mono hA
    _ ≤ ∑ i ∈ S, volume (g i '' P) := measure_biUnion_finset_le S _
    _ = (S.card : ℝ≥0∞) * volume P := by simp [h.volume_tile]

/-- Two points of one tile are at most `diam P` apart. -/
lemma IsTiling.dist_le_diam (h : IsTiling P g) {i : ι} {x y : Space} (hx : x ∈ g i '' P)
    (hy : y ∈ g i '' P) : dist x y ≤ diam P := by
  obtain ⟨a, ha, rfl⟩ := hx
  obtain ⟨b, hb, rfl⟩ := hy
  rw [(g i).dist_map]
  exact dist_le_diam_of_mem h.1.1.isBounded ha hb

/-! ### The patch of tiles meeting a ball -/

/-- The tiles meeting the closed ball `B(0,R)`: a finite patch. -/
noncomputable def IsTiling.ballPatch (h : IsTiling P g) (R : ℝ) : Finset ι :=
  (h.locFin (closedBall 0 R) isBounded_closedBall).toFinset

lemma IsTiling.mem_ballPatch (h : IsTiling P g) {R : ℝ} {i : ι} :
    i ∈ h.ballPatch R ↔ (g i '' P ∩ closedBall 0 R).Nonempty := by
  unfold IsTiling.ballPatch
  rw [Set.Finite.mem_toFinset]
  rfl

/-- The ball is covered by the patch. -/
lemma IsTiling.closedBall_subset_patch (h : IsTiling P g) (R : ℝ) :
    closedBall 0 R ⊆ ⋃ i ∈ h.ballPatch R, g i '' P := by
  intro x hx
  have hxu : x ∈ ⋃ i, g i '' P := by rw [h.cover]; trivial
  obtain ⟨i, hi⟩ := mem_iUnion.1 hxu
  exact mem_iUnion₂.2 ⟨i, h.mem_ballPatch.2 ⟨x, hi, hx⟩, hi⟩

lemma IsTiling.ballPatch_nonempty (h : IsTiling P g) {R : ℝ} (hR : 0 ≤ R) :
    (h.ballPatch R).Nonempty := by
  obtain ⟨i, hi, -⟩ := mem_iUnion₂.1 (h.closedBall_subset_patch R (mem_closedBall_self hR))
  exact ⟨i, hi⟩

/-- **The patch is large**: `vol B(0,R) ≤ #F_R · vol P`. -/
theorem IsTiling.volume_ball_le_card (h : IsTiling P g) (R : ℝ) :
    volume (closedBall (0 : Space) R) ≤ ((h.ballPatch R).card : ℝ≥0∞) * volume P :=
  h.volume_le_card_mul _ (h.closedBall_subset_patch R)

/-- **Boundary tiles lie in the shell** `R − D < |x| ≤ R + D`, `D = diam P`. -/
theorem IsTiling.boundaryTiles_subset_shell (h : IsTiling P g) (R : ℝ) {i : ι}
    (hi : i ∈ boundaryTiles (fun j => g j '' P) (h.ballPatch R)) :
    g i '' P ⊆ closedBall 0 (R + diam P) \ ball 0 (R - diam P) := by
  obtain ⟨hiF, j, hjF, y, hyi, hyj⟩ := mem_boundaryTiles.1 hi
  obtain ⟨z, hzi, hz⟩ := h.mem_ballPatch.1 hiF
  have hy : R < ‖y‖ := by
    by_contra hle
    exact hjF (h.mem_ballPatch.2 ⟨y, hyj, mem_closedBall_zero_iff.2 (not_lt.1 hle)⟩)
  rw [mem_closedBall_zero_iff] at hz
  intro x hx
  have h1 := h.dist_le_diam hx hzi
  have h2 := h.dist_le_diam hyi hx
  rw [dist_eq_norm] at h1 h2
  have h3 := norm_sub_norm_le x z
  have h4 := norm_sub_norm_le y x
  refine ⟨mem_closedBall_zero_iff.2 (by linarith), fun hb => ?_⟩
  rw [mem_ball_zero_iff] at hb
  linarith

/-- Volume of the shell `R − D < |x| ≤ R + D` in terms of the unit ball. -/
theorem volume_shell_add (R D : ℝ) (hD : 0 ≤ D) (hRD : D ≤ R) :
    volume (closedBall (0 : Space) (R + D) \ ball 0 (R - D)) +
        ENNReal.ofReal ((R - D) ^ 3) * volume (ball (0 : Space) 1) =
      ENNReal.ofReal ((R + D) ^ 3) * volume (ball (0 : Space) 1) := by
  have hsub : ball (0 : Space) (R - D) ⊆ closedBall 0 (R + D) :=
    ball_subset_closedBall.trans (closedBall_subset_closedBall (by linarith))
  have hu := measure_union (μ := volume)
    (disjoint_sdiff_left : Disjoint (closedBall (0 : Space) (R + D) \ ball 0 (R - D)) (ball 0 (R - D)))
    measurableSet_ball
  rw [sdiff_union_of_subset hsub, addHaar_ball volume 0 (by linarith : 0 ≤ R - D),
    addHaar_closedBall volume 0 (by linarith : 0 ≤ R + D), finrank_euclideanSpace_fin] at hu
  exact hu.symm

/-- **The boundary is thin**: `#∂F_R · vol P ≤ ((R+D)³ − (R−D)³) · vol B(0,1)`, in reals. -/
theorem IsTiling.card_boundary_mul_le (h : IsTiling P g) {R : ℝ} (hRD : diam P ≤ R) :
    ((boundaryTiles (fun j => g j '' P) (h.ballPatch R)).card : ℝ) * (volume P).toReal ≤
      ((R + diam P) ^ 3 - (R - diam P) ^ 3) * (volume (ball (0 : Space) 1)).toReal := by
  have hD : 0 ≤ diam P := diam_nonneg
  have hle := h.card_mul_le_volume _ fun i hi => h.boundaryTiles_subset_shell R hi
  have hshell := volume_shell_add R (diam P) hD hRD
  have hfin : volume (closedBall (0 : Space) (R + diam P) \ ball 0 (R - diam P)) ≠ ∞ :=
    ((isBounded_closedBall.subset sdiff_subset).measure_lt_top).ne
  have hb1 : volume (ball (0 : Space) 1) ≠ ∞ := measure_ball_lt_top.ne
  have hr := ENNReal.toReal_mono hfin hle
  have hs := congrArg ENNReal.toReal hshell
  rw [ENNReal.toReal_add hfin (ENNReal.mul_ne_top ENNReal.ofReal_ne_top hb1)] at hs
  simp only [ENNReal.toReal_mul, ENNReal.toReal_natCast,
    ENNReal.toReal_ofReal (pow_nonneg (by linarith : 0 ≤ R - diam P) 3),
    ENNReal.toReal_ofReal (pow_nonneg (by linarith : 0 ≤ R + diam P) 3)] at hr hs
  nlinarith

/-- **The patch is large**, in reals: `R³ · vol B(0,1) ≤ #F_R · vol P`. -/
theorem IsTiling.card_ball_mul_ge (h : IsTiling P g) {R : ℝ} (hR : 0 ≤ R) :
    R ^ 3 * (volume (ball (0 : Space) 1)).toReal ≤ ((h.ballPatch R).card : ℝ) * (volume P).toReal := by
  have hle := h.volume_ball_le_card R
  rw [addHaar_closedBall volume 0 hR, finrank_euclideanSpace_fin] at hle
  have hr := ENNReal.toReal_mono
    (ENNReal.mul_ne_top (ENNReal.natCast_ne_top _) h.1.1.measure_lt_top.ne) hle
  simpa [ENNReal.toReal_mul, ENNReal.toReal_ofReal (pow_nonneg hR 3)] using hr

/-- The convex body has positive finite volume. -/
lemma IsTiling.volume_pos (h : IsTiling P g) : 0 < (volume P).toReal := by
  have h0 : 0 < volume P :=
    (isOpen_interior.measure_pos volume h.1.2.2).trans_le (measure_mono interior_subset)
  exact ENNReal.toReal_pos h0.ne' h.1.1.measure_lt_top.ne

/-- **The Følner property**: for every `ε > 0` the patch of tiles meeting a large ball is non-empty and its
boundary tiles number at most `ε` times its tiles. -/
theorem IsTiling.folner (h : IsTiling P g) (ε : ℝ) (hε : 0 < ε) :
    ∃ F : Finset ι, F.Nonempty ∧ ((boundaryTiles (fun i => g i '' P) F).card : ℝ) ≤ ε * F.card := by
  set D := diam P
  have hD : 0 ≤ D := diam_nonneg
  set R := max 1 (max D (8 * D / ε))
  have hR1 : 1 ≤ R := le_max_left _ _
  have hRD : D ≤ R := (le_max_left _ _).trans (le_max_right _ _)
  have hRe : 8 * D / ε ≤ R := (le_max_right _ _).trans (le_max_right _ _)
  have hRe' : 8 * D ≤ ε * R := by
    rw [div_le_iff₀ hε] at hRe; linarith
  refine ⟨h.ballPatch R, h.ballPatch_nonempty (by linarith), ?_⟩
  have hp := h.volume_pos
  have hw : 0 < (volume (ball (0 : Space) 1)).toReal :=
    ENNReal.toReal_pos (measure_ball_pos volume 0 one_pos).ne' measure_ball_lt_top.ne
  set w := (volume (ball (0 : Space) 1)).toReal
  set p := (volume P).toReal
  set b := ((boundaryTiles (fun i => g i '' P) (h.ballPatch R)).card : ℝ)
  set N := ((h.ballPatch R).card : ℝ)
  have hB := h.card_boundary_mul_le hRD
  have hN := h.card_ball_mul_ge (by linarith : (0 : ℝ) ≤ R)
  -- `(R+D)³ − (R−D)³ = 6R²D + 2D³ ≤ 8DR²` for `D ≤ R`
  have hpoly : (R + D) ^ 3 - (R - D) ^ 3 ≤ 8 * D * R ^ 2 := by
    have : D ^ 3 ≤ D * R ^ 2 := by
      have := mul_le_mul hRD hRD hD (by linarith)
      nlinarith
    nlinarith
  have h1 : b * p ≤ 8 * D * R ^ 2 * w := hB.trans (mul_le_mul_of_nonneg_right hpoly hw.le)
  have h2 : 8 * D * R ^ 2 * w ≤ ε * R ^ 3 * w := by
    have := mul_nonneg (mul_nonneg (sub_nonneg.2 hRe') (sq_nonneg R)) hw.le
    nlinarith
  have h3 : ε * R ^ 3 * w ≤ ε * N * p := by
    have := mul_le_mul_of_nonneg_left hN hε.le
    linarith
  exact le_of_mul_le_mul_right (by linarith : b * p ≤ ε * N * p) hp

end Debrunner
