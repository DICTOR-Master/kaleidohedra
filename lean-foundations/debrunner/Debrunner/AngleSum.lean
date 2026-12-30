/-
Debrunner's theorem, step 2 (route step 2, the local fact): dihedral angles round a line add to 2π.

The canon measures the angle of a cone `T` round a subspace `K` as
`wedgeAngle T K = 2π · area(T ∩ unit disc of Kᗮ) / area(unit disc of Kᗮ)`.
Here: if finitely many convex sets `T i`, each invariant under translation along `K` (a wedge with edge line
`K`, a half-space whose boundary contains `K`, or all of space), have pairwise disjoint interiors, then
their angles round `K` add to at most 2π (`wedgeAngle_sum_le_two_pi`), and exactly 2π when they cover space
(`wedgeAngle_sum_eq_two_pi`).

Proof: the slices `{w ∈ Kᗮ | w ∈ T i}` are convex; the interior of a slice lies in the interior of `T i`
(`interior_slice_subset`, by translation invariance along `K = Kᗮᗮ`), so two slices meet only on their
frontiers, which are null (`Convex.addHaar_frontier`).  Measure additivity on the unit disc of `Kᗮ` then
gives the sum.

Forms for the canon's cones: `cone a univ` with all normals in `Kᗮ` (`convex_cone`, `cone_add_mem`), and cones
closed under addition and positive scaling with `K` inside their lineality space `linSpace`
(`dihedral_sum_eq_two_pi`: cones with lineality space `K` have `dihedral` angles adding to 2π, at most 2π
without the cover).  Tangent cones of convex sets (`tcone_sum_eq_two_pi`).  Special members:
`wedgeAngle_univ` (2π) and `wedgeAngle_halfSpace` (π, a half-space containing the line).

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.DehnEdges

@[expose] public section

set_option linter.unusedSectionVars false

open scoped RealInnerProductSpace Real
open Set MeasureTheory Measure Module
open DehnCanon.Library

namespace Debrunner

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The slice of `T` by the space `Kᗮ` perpendicular to `K`. -/
def slice (T : Set E) (K : Submodule ℝ E) : Set Kᗮ := {w | (w : E) ∈ T}

lemma convex_slice {T : Set E} (hT : Convex ℝ T) (K : Submodule ℝ E) : Convex ℝ (slice T K) :=
  hT.linear_preimage Kᗮ.subtype

lemma wedgeSet_eq_slice_inter (T : Set E) (K : Submodule ℝ E) :
    wedgeSet T K = slice T K ∩ Metric.ball 0 1 := by
  ext w; simp [wedgeSet, slice, Metric.mem_ball, dist_zero_right]

lemma convex_wedgeSet {T : Set E} (hT : Convex ℝ T) (K : Submodule ℝ E) : Convex ℝ (wedgeSet T K) := by
  rw [wedgeSet_eq_slice_inter]; exact (convex_slice hT K).inter (convex_ball 0 1)

/-- A set invariant along `K` contains every point whose projection to `Kᗮ` is in its slice. -/
lemma mem_of_proj_mem_slice {T : Set E} {K : Submodule ℝ E} (hK : ∀ v ∈ T, ∀ k ∈ K, v + k ∈ T)
    {v : E} (hv : Kᗮ.orthogonalProjectionOnto v ∈ slice T K) : v ∈ T := by
  have h1 : v - (Kᗮ.orthogonalProjectionOnto v : E) ∈ K := by
    have := Kᗮ.sub_starProjection_mem_orthogonal v
    rwa [Submodule.orthogonal_orthogonal, Submodule.starProjection_apply] at this
  have := hK _ hv _ h1
  rwa [add_sub_cancel] at this

/-- The interior of the slice lies in the interior of `T` (for `T` invariant along `K`). -/
lemma interior_slice_subset {T : Set E} {K : Submodule ℝ E} (hK : ∀ v ∈ T, ∀ k ∈ K, v + k ∈ T) :
    interior (slice T K) ⊆ Subtype.val ⁻¹' interior T := by
  intro w hw
  show (w : E) ∈ interior T
  have hopen : IsOpen (Kᗮ.orthogonalProjectionOnto ⁻¹' interior (slice T K)) :=
    isOpen_interior.preimage (Kᗮ.orthogonalProjectionOnto).continuous
  refine interior_maximal (fun v hv => mem_of_proj_mem_slice hK (interior_subset hv)) hopen ?_
  show Kᗮ.orthogonalProjectionOnto (w : E) ∈ interior (slice T K)
  rw [Submodule.orthogonalProjectionOnto_mem_subspace_eq_self]; exact hw

/-- Two such sets with disjoint interiors have wedge sets meeting in a null set. -/
lemma wedgeSet_inter_null {T₁ T₂ : Set E} {K : Submodule ℝ E} (h1 : Convex ℝ T₁) (h2 : Convex ℝ T₂)
    (hK1 : ∀ v ∈ T₁, ∀ k ∈ K, v + k ∈ T₁) (hK2 : ∀ v ∈ T₂, ∀ k ∈ K, v + k ∈ T₂)
    (hd : Disjoint (interior T₁) (interior T₂)) :
    volume (wedgeSet T₁ K ∩ wedgeSet T₂ K) = 0 := by
  refine measure_mono_null (t := frontier (slice T₁ K) ∪ frontier (slice T₂ K)) ?_
    (measure_union_null ((convex_slice h1 K).addHaar_frontier volume)
      ((convex_slice h2 K).addHaar_frontier volume))
  rintro w ⟨⟨hw1, -⟩, ⟨hw2, -⟩⟩
  by_cases i1 : w ∈ interior (slice T₁ K)
  · by_cases i2 : w ∈ interior (slice T₂ K)
    · exact (Set.disjoint_left.1 hd (interior_slice_subset hK1 i1) (interior_slice_subset hK2 i2)).elim
    · right; show w ∈ closure _ \ interior _; exact ⟨subset_closure hw2, i2⟩
  · left; show w ∈ closure _ \ interior _; exact ⟨subset_closure hw1, i1⟩

lemma volume_ball_toReal_pos (K : Submodule ℝ E) : 0 < (volume (Metric.ball (0 : Kᗮ) 1)).toReal :=
  ENNReal.toReal_pos (Metric.measure_ball_pos volume 0 one_pos).ne' measure_ball_lt_top.ne

/-- The areas of the wedge sets add up to the area of their union. -/
lemma sum_volume_wedgeSet {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (T : ι → Set E)
    (hconv : ∀ i, Convex ℝ (T i)) (hK : ∀ i, ∀ v ∈ T i, ∀ k ∈ K, v + k ∈ T i)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) :
    ∑ i, (volume (wedgeSet (T i) K)).toReal = (volume (⋃ i, wedgeSet (T i) K)).toReal := by
  rw [measure_iUnion₀ ?_ ?_, tsum_fintype, ENNReal.toReal_sum (fun i _ => wedge_vol_ne_top _ _)]
  · intro i j hij
    exact wedgeSet_inter_null (hconv i) (hconv j) (hK i) (hK j) (hdisj hij)
  · intro i; exact (convex_wedgeSet (hconv i) K).nullMeasurableSet volume

/-- **Angles round a line add to at most 2π** (sets with disjoint interiors, not necessarily covering). -/
theorem wedgeAngle_sum_le_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (T : ι → Set E)
    (hconv : ∀ i, Convex ℝ (T i)) (hK : ∀ i, ∀ v ∈ T i, ∀ k ∈ K, v + k ∈ T i)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) :
    ∑ i, wedgeAngle (T i) K ≤ 2 * π := by
  have hb := volume_ball_toReal_pos K
  have hle : (volume (⋃ i, wedgeSet (T i) K)).toReal ≤ (volume (Metric.ball (0 : Kᗮ) 1)).toReal :=
    ENNReal.toReal_mono measure_ball_lt_top.ne
      (measure_mono (iUnion_subset fun i => wedgeSet_subset_ball (T i) K))
  unfold wedgeAngle
  rw [← Finset.mul_sum, ← Finset.sum_div, sum_volume_wedgeSet K T hconv hK hdisj]
  have h1 : (volume (⋃ i, wedgeSet (T i) K)).toReal / (volume (Metric.ball (0 : Kᗮ) 1)).toReal ≤ 1 :=
    (div_le_one hb).2 hle
  nlinarith [Real.pi_pos]

/-- **Angles round a line add to 2π**: convex sets invariant along `K`, with pairwise disjoint interiors,
covering space. -/
theorem wedgeAngle_sum_eq_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (T : ι → Set E)
    (hconv : ∀ i, Convex ℝ (T i)) (hK : ∀ i, ∀ v ∈ T i, ∀ k ∈ K, v + k ∈ T i)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (hcover : ⋃ i, T i = univ) :
    ∑ i, wedgeAngle (T i) K = 2 * π := by
  have hU : (⋃ i, wedgeSet (T i) K) = Metric.ball (0 : Kᗮ) 1 := by
    apply Subset.antisymm (iUnion_subset fun i => wedgeSet_subset_ball (T i) K)
    intro w hw
    have hw' : (w : E) ∈ ⋃ i, T i := by rw [hcover]; trivial
    obtain ⟨i, hi⟩ := mem_iUnion.1 hw'
    refine mem_iUnion.2 ⟨i, hi, ?_⟩
    rwa [Metric.mem_ball, dist_zero_right] at hw
  have hb := volume_ball_toReal_pos K
  unfold wedgeAngle
  rw [← Finset.mul_sum, ← Finset.sum_div, sum_volume_wedgeSet K T hconv hK hdisj, hU,
    div_self hb.ne', mul_one]

/-! ### Special members: all of space, half-spaces containing the line -/

lemma wedgeAngle_univ (K : Submodule ℝ E) : wedgeAngle (univ : Set E) K = 2 * π := by
  have h : wedgeSet (univ : Set E) K = Metric.ball 0 1 := by
    ext w; simp [wedgeSet, Metric.mem_ball, dist_zero_right]
  unfold wedgeAngle; rw [h, div_self (volume_ball_toReal_pos K).ne', mul_one]

lemma convex_halfSpace' (c : E) : Convex ℝ {v : E | ⟪c, v⟫ ≤ 0} := by
  intro x hx y hy s t hs ht _
  simp only [mem_ofPred_eq, inner_add_right, inner_smul_right] at *
  nlinarith [mul_nonneg hs (neg_nonneg.2 hx), mul_nonneg ht (neg_nonneg.2 hy)]

lemma halfSpace_add_mem {c : E} {K : Submodule ℝ E} (hcK : c ∈ Kᗮ) :
    ∀ v ∈ {v : E | ⟪c, v⟫ ≤ 0}, ∀ k ∈ K, v + k ∈ {v : E | ⟪c, v⟫ ≤ 0} := by
  intro v hv k hk
  have h0 : ⟪c, k⟫ = 0 := by
    rw [real_inner_comm]; exact (Submodule.mem_orthogonal K c).1 hcK k hk
  simp only [mem_ofPred_eq, inner_add_right, h0, add_zero] at *
  exact hv

/-- **A half-space whose boundary contains the line has angle π round it.** -/
lemma wedgeAngle_halfSpace (K : Submodule ℝ E) {c : E} (hc : c ≠ 0) (hcK : c ∈ Kᗮ) :
    wedgeAngle {v : E | ⟪c, v⟫ ≤ 0} K = π := by
  have hsplit := wedgeAngle_split (univ : Set E) K hc hcK
  rw [univ_inter, univ_inter, wedgeAngle_univ] at hsplit
  have hsym : wedgeAngle {v : E | ⟪-c, v⟫ ≤ 0} K = wedgeAngle {v : E | ⟪c, v⟫ ≤ 0} K := by
    have hmp := (LinearIsometryEquiv.neg ℝ (E := Kᗮ)).measurePreserving
    have hpre : (LinearIsometryEquiv.neg ℝ (E := Kᗮ)) ⁻¹' wedgeSet {v : E | ⟪-c, v⟫ ≤ 0} K =
        wedgeSet {v : E | ⟪c, v⟫ ≤ 0} K := by
      ext w
      simp [wedgeSet, inner_neg_left, inner_neg_right]
    unfold wedgeAngle
    rw [← hpre, hmp.measure_preimage
      ((convex_wedgeSet (convex_halfSpace' (-c)) K).nullMeasurableSet volume)]
  linarith

/-! ### The canon's cones -/

lemma convex_cone {ι : Type} (a : ι → E) (A : Set ι) : Convex ℝ (cone a A) := by
  intro x hx y hy s t hs ht _ i hi
  rw [inner_add_right, inner_smul_right, inner_smul_right]
  nlinarith [mul_nonneg hs (neg_nonneg.2 (hx i hi)), mul_nonneg ht (neg_nonneg.2 (hy i hi))]

/-- A cone of the canon whose normals are perpendicular to `K` is invariant along `K`. -/
lemma cone_add_mem {ι : Type} {a : ι → E} {A : Set ι} {K : Submodule ℝ E} (ha : ∀ i ∈ A, a i ∈ Kᗮ) :
    ∀ v ∈ cone a A, ∀ k ∈ K, v + k ∈ cone a A := by
  intro v hv k hk i hi
  have h0 : ⟪a i, k⟫ = 0 := by
    rw [real_inner_comm]; exact (Submodule.mem_orthogonal K (a i)).1 (ha i hi) k hk
  rw [inner_add_right, h0, add_zero]; exact hv i hi

/-- Wedges of the canon's form (`cone`, normals perpendicular to the line `K`) with disjoint interiors
covering space: angles add to 2π. -/
theorem cone_wedgeAngle_sum_eq_two_pi {ι : Type*} {κ : Type} [Fintype ι] (K : Submodule ℝ E) (a : ι → κ → E)
    (ha : ∀ i j, a i j ∈ Kᗮ)
    (hdisj : Pairwise fun i j => Disjoint (interior (cone (a i) univ)) (interior (cone (a j) univ)))
    (hcover : ⋃ i, cone (a i) univ = univ) :
    ∑ i, wedgeAngle (cone (a i) univ) K = 2 * π :=
  wedgeAngle_sum_eq_two_pi K _ (fun _ => convex_cone _ _) (fun i => cone_add_mem fun j _ => ha i j)
    hdisj hcover

/-! ### Cones closed under addition and positive scaling, with `K` in the lineality space -/

lemma convex_of_cone {T : Set E} (hadd : ∀ v ∈ T, ∀ w ∈ T, v + w ∈ T)
    (hsmul : ∀ v ∈ T, ∀ s : ℝ, 0 < s → s • v ∈ T) (h0 : (0 : E) ∈ T) : Convex ℝ T := by
  have hs' : ∀ v ∈ T, ∀ s : ℝ, 0 ≤ s → s • v ∈ T := by
    intro v hv s hs
    rcases hs.lt_or_eq with hs | rfl
    · exact hsmul v hv s hs
    · rw [zero_smul]; exact h0
  intro x hx y hy s t hs ht _
  exact hadd _ (hs' x hx s hs) _ (hs' y hy t ht)

/-- In a cone (closed under addition and positive scaling, containing 0) every vector of `linSpace` and its
negative lie in the cone, so the cone is invariant along `linSpace`. -/
lemma add_mem_of_mem_linSpace {T : Set E} (hadd : ∀ v ∈ T, ∀ w ∈ T, v + w ∈ T)
    (hsmul : ∀ v ∈ T, ∀ s : ℝ, 0 < s → s • v ∈ T) (h0 : (0 : E) ∈ T) :
    ∀ v ∈ T, ∀ k ∈ linSpace T, v + k ∈ T := by
  have key : ∀ k ∈ linSpace T, k ∈ T ∧ -k ∈ T := by
    intro k hk
    induction hk using Submodule.span_induction with
    | mem x hx => exact hx
    | zero => exact ⟨h0, by rw [neg_zero]; exact h0⟩
    | add x y _ _ hx hy =>
      exact ⟨hadd _ hx.1 _ hy.1, by rw [neg_add]; exact hadd _ hx.2 _ hy.2⟩
    | smul c x _ hx =>
      rcases lt_trichotomy c 0 with hc | rfl | hc
      · refine ⟨?_, ?_⟩
        · have := hsmul _ hx.2 (-c) (neg_pos.2 hc); rwa [smul_neg, neg_smul, neg_neg] at this
        · have := hsmul _ hx.1 (-c) (neg_pos.2 hc); rwa [neg_smul] at this
      · rw [zero_smul, neg_zero]; exact ⟨h0, h0⟩
      · exact ⟨hsmul _ hx.1 c hc, by rw [← smul_neg]; exact hsmul _ hx.2 c hc⟩
  intro v hv k hk
  exact hadd _ hv _ (key k hk).1

/-- **Cones round a common line.** Cones (closed under addition and positive scaling, containing 0) whose
lineality spaces contain `K`, with pairwise disjoint interiors covering space: angles round `K` add to 2π. -/
theorem cone_sum_eq_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (T : ι → Set E)
    (hadd : ∀ i, ∀ v ∈ T i, ∀ w ∈ T i, v + w ∈ T i)
    (hsmul : ∀ i, ∀ v ∈ T i, ∀ s : ℝ, 0 < s → s • v ∈ T i) (h0 : ∀ i, (0 : E) ∈ T i)
    (hK : ∀ i, K ≤ linSpace (T i))
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (hcover : ⋃ i, T i = univ) :
    ∑ i, wedgeAngle (T i) K = 2 * π :=
  wedgeAngle_sum_eq_two_pi K T (fun i => convex_of_cone (hadd i) (hsmul i) (h0 i))
    (fun i v hv k hk => add_mem_of_mem_linSpace (hadd i) (hsmul i) (h0 i) v hv k (hK i hk)) hdisj hcover

/-- The same without the cover: at most 2π. -/
theorem cone_sum_le_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (T : ι → Set E)
    (hadd : ∀ i, ∀ v ∈ T i, ∀ w ∈ T i, v + w ∈ T i)
    (hsmul : ∀ i, ∀ v ∈ T i, ∀ s : ℝ, 0 < s → s • v ∈ T i) (h0 : ∀ i, (0 : E) ∈ T i)
    (hK : ∀ i, K ≤ linSpace (T i))
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) :
    ∑ i, wedgeAngle (T i) K ≤ 2 * π :=
  wedgeAngle_sum_le_two_pi K T (fun i => convex_of_cone (hadd i) (hsmul i) (h0 i))
    (fun i v hv k hk => add_mem_of_mem_linSpace (hadd i) (hsmul i) (h0 i) v hv k (hK i hk)) hdisj

/-- **Dihedral angles round an edge add to 2π**: cones whose lineality space is exactly `K`, with disjoint
interiors covering space, have `dihedral` angles (the canon's angle round the lineality space) adding to 2π. -/
theorem dihedral_sum_eq_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (T : ι → Set E)
    (hadd : ∀ i, ∀ v ∈ T i, ∀ w ∈ T i, v + w ∈ T i)
    (hsmul : ∀ i, ∀ v ∈ T i, ∀ s : ℝ, 0 < s → s • v ∈ T i) (h0 : ∀ i, (0 : E) ∈ T i)
    (hK : ∀ i, linSpace (T i) = K)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (hcover : ⋃ i, T i = univ) :
    ∑ i, dihedral (T i) = 2 * π := by
  have h := cone_sum_eq_two_pi K T hadd hsmul h0 (fun i => (hK i).ge) hdisj hcover
  rw [← h]
  exact Finset.sum_congr rfl fun i _ => by rw [dihedral, hK i]

/-! ### Tangent cones of convex sets -/

/-- **Tangent cones at a common point.** Convex sets `P i` through `x` whose tangent cones at `x` contain the
line `K` in their lineality spaces, have disjoint interiors and cover space: their angles round `K` add to
2π.  (The cover and disjointness of the tangent cones are what a tiling must supply at `x`.) -/
theorem tcone_sum_eq_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (P : ι → Set E) {x : E}
    (hP : ∀ i, Convex ℝ (P i)) (hx : ∀ i, x ∈ P i) (hK : ∀ i, K ≤ linSpace (tcone (P i) x))
    (hdisj : Pairwise fun i j => Disjoint (interior (tcone (P i) x)) (interior (tcone (P j) x)))
    (hcover : ⋃ i, tcone (P i) x = univ) :
    ∑ i, wedgeAngle (tcone (P i) x) K = 2 * π :=
  cone_sum_eq_two_pi K _ (fun i _ hv _ hw => add_mem_tcone (hP i) hv hw)
    (fun _ _ hv _ hs => smul_mem_tcone hv hs) (fun i => zero_mem_tcone (hx i)) hK hdisj hcover

/-- The same without the cover: at most 2π (points on the boundary of a union of tiles). -/
theorem tcone_sum_le_two_pi {ι : Type*} [Fintype ι] (K : Submodule ℝ E) (P : ι → Set E) {x : E}
    (hP : ∀ i, Convex ℝ (P i)) (hx : ∀ i, x ∈ P i) (hK : ∀ i, K ≤ linSpace (tcone (P i) x))
    (hdisj : Pairwise fun i j => Disjoint (interior (tcone (P i) x)) (interior (tcone (P j) x))) :
    ∑ i, wedgeAngle (tcone (P i) x) K ≤ 2 * π :=
  cone_sum_le_two_pi K _ (fun i _ hv _ hw => add_mem_tcone (hP i) hv hw)
    (fun _ _ hv _ hs => smul_mem_tcone hv hs) (fun i => zero_mem_tcone (hx i)) hK hdisj

end Debrunner
