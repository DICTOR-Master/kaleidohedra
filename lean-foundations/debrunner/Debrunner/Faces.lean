/-
Debrunner's theorem, step 3, item 3: faces at a point, and the cancellation of the Hadwiger densities along an
edge of a tiling.

* `interior_tcone_nonempty`: a set with non-empty interior has tangent cones with non-empty interior;
  `interior_hyperplane`: a hyperplane has empty interior.
* **`cone_eq_halfSpace`**, **`tcone_eq_halfSpace`**: a polyhedral cone with non-empty interior whose lineality
  space is a hyperplane is a half-space `{⟪c, v⟫ ≤ 0}`, `c ≠ 0` perpendicular to the lineality space (a point
  inside a face of a solid polytope); `wedgeAngle_tcone_face`: its angle round any line in that hyperplane is π.
  `tcone_eq_univ_of_linSpace_eq_top`: full lineality space means the cone is all of space (an interior point).
* `hDensity_eq_f_wedgeAngle` (3-space): at a point of a solid polytope whose tangent cone contains the line `K`
  in its lineality space, the Hadwiger density is `f` of the angle round `K` (edge: the dihedral angle; face: π;
  interior: 2π; the last two give `f = 0`).
* **`tiles_sum_hDensity_eq_zero_of_le`**: at a point where every tile's cone contains `K` in its lineality space,
  the Hadwiger densities of the tiles add to zero (angles add to 2π, `f(2π) = 0`).
* **`exc_line_null`**: on a line, the points where a polytope's cone does not contain the line in its lineality
  space have length zero (finitely many crossings); `edge_exc_null` (on an edge of another set),
  `edge_exc_tiles_null` (all tiles of a locally finite family at once).
* **`edge_sum_hDensity_null`**: on every edge of every tile of a tiling by solid polytopes, the points where the
  Hadwiger densities of the tiles do not add to zero have length zero.  `IsTiling.edge_sum_hDensity_null` for
  DICTO's `IsTiling`.

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Tiling

@[expose] public section

set_option linter.unusedSectionVars false

open scoped RealInnerProductSpace Real Topology
open Set MeasureTheory Measure Module Filter
open DehnCanon.Library

namespace Debrunner

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-! ### Interiors -/

/-- A set with non-empty interior has tangent cones with non-empty interior. -/
lemma interior_tcone_nonempty {P : Set E} (hint : (interior P).Nonempty) {x : E} (hx : x ∈ P) :
    (interior (tcone P x)).Nonempty := by
  obtain ⟨p, hp⟩ := hint
  refine ⟨p - x, interior_maximal (t := (fun w => x + w) ⁻¹' interior P) (fun w hw => ?_)
    (isOpen_interior.preimage (continuous_const.add continuous_id)) ?_⟩
  · have h := sub_mem_tcone hx (interior_subset hw)
    rwa [add_sub_cancel_left] at h
  · show x + (p - x) ∈ interior P
    rwa [add_sub_cancel]

/-- A hyperplane through 0 has empty interior. -/
lemma interior_hyperplane {c : E} (hc : c ≠ 0) : interior {v : E | ⟪c, v⟫ = 0} = ∅ := by
  rw [Set.eq_empty_iff_forall_notMem]
  intro v hv
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 isOpen_interior v hv
  have hcn : 0 < ‖c‖ := norm_pos_iff.2 hc
  have hc0 : ‖c‖ ≠ 0 := hcn.ne'
  set t : ℝ := ε / (2 * ‖c‖)
  have ht : 0 < t := by positivity
  have hw : v + t • c ∈ Metric.ball v ε := by
    rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos ht]
    have h2 : t * ‖c‖ = ε / 2 := by simp only [t]; field_simp
    linarith
  have h1 : ⟪c, v + t • c⟫ = 0 := (interior_subset (hball hw) : v + t • c ∈ {v : E | ⟪c, v⟫ = 0})
  have h2 : ⟪c, v⟫ = 0 := (interior_subset hv : v ∈ {v : E | ⟪c, v⟫ = 0})
  rw [inner_add_right, inner_smul_right, h2, real_inner_self_eq_norm_sq] at h1
  have : 0 < t * ‖c‖ ^ 2 := by positivity
  linarith

/-! ### A cone whose lineality space is a hyperplane is a half-space -/

/-- **A polyhedral cone with non-empty interior whose lineality space is a hyperplane is a half-space.** -/
theorem cone_eq_halfSpace {ι : Type} (a : ι → E) (A : Set ι)
    (hfr : finrank ℝ (linCone a A) + 1 = finrank ℝ E) (hint : (interior (cone a A)).Nonempty) :
    ∃ c : E, c ≠ 0 ∧ c ∈ (linCone a A)ᗮ ∧ cone a A = {v | ⟪c, v⟫ ≤ 0} := by
  have hperp : finrank ℝ (linCone a A)ᗮ = 1 := by
    have := (linCone a A).finrank_add_finrank_orthogonal; omega
  have hmem : ∀ i ∈ A, a i ∈ (linCone a A)ᗮ := by
    intro i hi
    refine (Submodule.mem_orthogonal (linCone a A) (a i)).2 fun u hu => ?_
    rw [real_inner_comm]; exact hu i hi
  obtain ⟨i₀, hi₀, hne⟩ : ∃ i₀ ∈ A, a i₀ ≠ 0 := by
    by_contra h
    push Not at h
    have htop : linCone a A = ⊤ := eq_top_iff.2 fun v _ i hi => by rw [h i hi, inner_zero_left]
    rw [htop, finrank_top] at hfr
    omega
  have hratio : ∀ i ∈ A, ∃ r : ℝ, a i = r • a i₀ := by
    intro i hi
    have hnz : (⟨a i₀, hmem i₀ hi₀⟩ : (linCone a A)ᗮ) ≠ 0 := fun h => hne (congrArg Subtype.val h)
    obtain ⟨r, hr⟩ := (finrank_eq_one_iff_of_nonzero' _ hnz).1 hperp ⟨a i, hmem i hi⟩
    exact ⟨r, (congrArg Subtype.val hr).symm⟩
  have hnonneg : ∀ i ∈ A, ∀ r : ℝ, a i = r • a i₀ → 0 ≤ r := by
    intro i hi r hr
    by_contra hneg
    push Not at hneg
    have hsub : cone a A ⊆ {v | ⟪a i₀, v⟫ = 0} := by
      intro v hv
      have h1 : ⟪a i₀, v⟫ ≤ 0 := hv i₀ hi₀
      have h2 : ⟪a i, v⟫ ≤ 0 := hv i hi
      rw [hr, real_inner_smul_left] at h2
      show ⟪a i₀, v⟫ = 0
      nlinarith
    have h3 := interior_mono hsub
    rw [interior_hyperplane hne] at h3
    obtain ⟨v, hv⟩ := hint
    exact h3 hv
  refine ⟨a i₀, hne, hmem i₀ hi₀, Set.ext fun v => ⟨fun hv => hv i₀ hi₀, fun hv => ?_⟩⟩
  have hv' : ⟪a i₀, v⟫ ≤ 0 := hv
  show ∀ i ∈ A, ⟪a i, v⟫ ≤ 0
  intro i hi
  obtain ⟨r, hr⟩ := hratio i hi
  rw [hr, real_inner_smul_left]
  exact mul_nonpos_of_nonneg_of_nonpos (hnonneg i hi r hr) hv'

/-- **At a point inside a face of a solid polytope the tangent cone is a half-space**: a tangent cone of a
polytope with non-empty interior whose lineality space is a hyperplane. -/
theorem tcone_eq_halfSpace {P : Set E} (hP : IsPoly P) (hint : (interior P).Nonempty) {x : E} (hx : x ∈ P)
    (hfr : finrank ℝ (linSpace (tcone P x)) + 1 = finrank ℝ E) :
    ∃ c : E, c ≠ 0 ∧ c ∈ (linSpace (tcone P x))ᗮ ∧ tcone P x = {v | ⟪c, v⟫ ≤ 0} := by
  have hint' := interior_tcone_nonempty hint hx
  obtain ⟨-, ι, _, a, b, rfl⟩ := hP
  rw [tcone_sol a b hx] at hint' hfr ⊢
  rw [linSpace_cone] at hfr ⊢
  exact cone_eq_halfSpace a _ hfr hint'

/-- The angle of a face cone round any line in its lineality space is π. -/
theorem wedgeAngle_tcone_face {P : Set E} (hP : IsPoly P) (hint : (interior P).Nonempty) {x : E}
    (hx : x ∈ P) (hfr : finrank ℝ (linSpace (tcone P x)) + 1 = finrank ℝ E) {K : Submodule ℝ E}
    (hK : K ≤ linSpace (tcone P x)) : wedgeAngle (tcone P x) K = π := by
  obtain ⟨c, hc, hcL, heq⟩ := tcone_eq_halfSpace hP hint hx hfr
  rw [heq]
  exact wedgeAngle_halfSpace K hc (Submodule.orthogonal_le hK hcL)

/-- A tangent cone with full lineality space is all of space. -/
lemma tcone_eq_univ_of_linSpace_eq_top {P : Set E} (hP : Convex ℝ P) {x : E} (hx : x ∈ P)
    (h : linSpace (tcone P x) = ⊤) : tcone P x = univ := by
  refine eq_univ_of_forall fun v => ?_
  have := add_mem_of_mem_linSpace (fun _ hv _ hw => add_mem_tcone hP hv hw)
    (fun _ hv _ hs => smul_mem_tcone hv hs) (zero_mem_tcone hx) 0 (zero_mem_tcone hx) v
    (by rw [h]; trivial)
  rwa [zero_add] at this

/-! ### The density at a point whose cone contains a given line -/

/-- **The density through the angle round a line** (3-space): at a point `x` of a solid polytope whose tangent
cone contains the line `K` in its lineality space, `hDensity = f(angle of the cone round K)`. -/
theorem hDensity_eq_f_wedgeAngle [Fact (finrank ℝ E = 3)] (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) {P : Set E}
    (hP : IsPoly P) (hint : (interior P).Nonempty) {x : E} (hx : x ∈ P) {K : Submodule ℝ E}
    (hK1 : finrank ℝ K = 1) (hK : K ≤ linSpace (tcone P x)) :
    hDensity f hf P x = (f (wedgeAngle (tcone P x) K) : ℝ) := by
  have h3 : finrank ℝ E = 3 := Fact.out
  have h1 : 1 ≤ finrank ℝ (linSpace (tcone P x)) := hK1 ▸ Submodule.finrank_mono hK
  have h2 : finrank ℝ (linSpace (tcone P x)) ≤ 3 := h3 ▸ Submodule.finrank_le _
  rcases (by omega : finrank ℝ (linSpace (tcone P x)) = 1 ∨ finrank ℝ (linSpace (tcone P x)) = 2 ∨
    finrank ℝ (linSpace (tcone P x)) = 3) with h | h | h
  · have hLK : K = linSpace (tcone P x) := Submodule.eq_of_le_of_finrank_eq hK (by rw [hK1, h])
    rw [hDensity_of_isEdgePoint f hf ⟨hx, h⟩, dihedral, ← hLK]
  · rw [hDensity_of_not_isEdgePoint f hf (fun he => by rw [he.2] at h; omega),
      wedgeAngle_tcone_face hP hint hx (by omega) hK, hf, Rat.cast_zero]
  · have htop : linSpace (tcone P x) = ⊤ := Submodule.eq_top_of_finrank_eq (h.trans h3.symm)
    rw [hDensity_of_not_isEdgePoint f hf (fun he => by rw [he.2] at h; omega),
      tcone_eq_univ_of_linSpace_eq_top hP.convex hx htop, wedgeAngle_univ, apply_two_pi hf, Rat.cast_zero]

/-- **The Hadwiger densities cancel at a point where every tile's cone contains the line `K`** (3-space, tiles
solid polytopes, locally finite, covering, with disjoint interiors). -/
theorem tiles_sum_hDensity_eq_zero_of_le [Fact (finrank ℝ E = 3)] {ι : Type*} {T : ι → Set E}
    (hpoly : ∀ i, IsPoly (T i)) (hint : ∀ i, (interior (T i)).Nonempty) (hlf : LocFin T)
    (hcover : ⋃ i, T i = univ) (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (x : E) (K : Submodule ℝ E) (hK1 : finrank ℝ K = 1)
    (hK : ∀ i ∈ tilesAt T x, K ≤ linSpace (tcone (T i) x)) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    ∑ i ∈ (tilesAt_finite hlf x).toFinset, hDensity f hf (T i) x = 0 := by
  have h : ∀ i ∈ (tilesAt_finite hlf x).toFinset,
      hDensity f hf (T i) x = ((f (wedgeAngle (tcone (T i) x) K) : ℚ) : ℝ) := fun i hi =>
    hDensity_eq_f_wedgeAngle f hf (hpoly i) (hint i) ((Set.Finite.mem_toFinset (tilesAt_finite hlf x)).1 hi) hK1
      (hK i ((Set.Finite.mem_toFinset (tilesAt_finite hlf x)).1 hi))
  rw [Finset.sum_congr rfl h, ← Rat.cast_sum, ← _root_.map_sum,
    tiles_wedgeAngle_sum hpoly hlf hcover hdisj x K hK, apply_two_pi hf, Rat.cast_zero]

/-! ### The exceptional points on a line have length zero -/

/-- **On a line, the points where a polytope's tangent cone does not contain the line in its lineality space
have length zero**: they are crossings of the line with facet planes not parallel to it, one per facet. -/
theorem exc_line_null {B : Set E} (hB : IsPoly B) (x₀ : E) {K : Submodule ℝ E} (hK1 : finrank ℝ K = 1) :
    μH[1] {y | y ∈ B ∧ y - x₀ ∈ K ∧ ¬ K ≤ linSpace (tcone B y)} = 0 := by
  obtain ⟨-, ι, _, a, b, rfl⟩ := hB
  obtain ⟨u, -, hspan⟩ := finrank_eq_one_iff'.1 hK1
  let S : ι → Set E := fun i => {y | y - x₀ ∈ K ∧ ⟪a i, y⟫ = b i ∧ ⟪a i, (u : E)⟫ ≠ 0}
  have hsub : {y | y ∈ sol a b ∧ y - x₀ ∈ K ∧ ¬ K ≤ linSpace (tcone (sol a b) y)} ⊆ ⋃ i, S i := by
    rintro y ⟨hy, hyK, hnot⟩
    rw [tcone_sol a b hy, linSpace_cone] at hnot
    by_contra hno
    simp only [mem_iUnion, not_exists] at hno
    apply hnot
    intro w hw
    rw [mem_linCone]
    intro i hi
    obtain ⟨s, hs⟩ := hspan ⟨w, hw⟩
    have hs' : s • (u : E) = w := congrArg Subtype.val hs
    have hui : ⟪a i, (u : E)⟫ = 0 := by
      by_contra hne
      exact hno i ⟨hyK, hi, hne⟩
    rw [← hs', inner_smul_right, hui, mul_zero]
  have hS : ∀ i, μH[1] (S i) = 0 := by
    intro i
    have := Measure.nullSingletonClass_hausdorff E (d := 1) one_pos
    refine Set.Subsingleton.measure_zero ?_ _
    rintro y ⟨hyK, hyi, hu⟩ z ⟨hzK, hzi, -⟩
    have hyz : y - z ∈ K := by
      have := K.sub_mem hyK hzK
      rwa [sub_sub_sub_cancel_right] at this
    obtain ⟨t, ht⟩ := hspan ⟨y - z, hyz⟩
    have ht' : t • (u : E) = y - z := congrArg Subtype.val ht
    have h0 : ⟪a i, y - z⟫ = 0 := by rw [inner_sub_right, hyi, hzi, sub_self]
    rw [← ht', inner_smul_right] at h0
    have ht0 : t = 0 := (mul_eq_zero.1 h0).resolve_right hu
    rw [ht0, zero_smul] at ht'
    exact sub_eq_zero.1 ht'.symm
  exact measure_mono_null hsub (measure_iUnion_null hS)

lemma finrank_linSpace_edgeCone {P S : Set E} (hS : S ∈ edgeCones P) : finrank ℝ (linSpace S) = 1 := by
  obtain ⟨x, hx, rfl⟩ := hS
  exact hx.2

/-- On an edge of a set `P`, the points where a polytope's cone does not contain the edge line in its lineality
space have length zero. -/
theorem edge_exc_null {P S : Set E} (hS : S ∈ edgeCones P) {B : Set E} (hB : IsPoly B) :
    μH[1] {y | y ∈ edgeSet P S ∧ y ∈ B ∧ ¬ linSpace S ≤ linSpace (tcone B y)} = 0 := by
  obtain ⟨x₀, hx₀⟩ := edgeSet_nonempty hS
  refine measure_mono_null ?_ (exc_line_null hB x₀ (finrank_linSpace_edgeCone hS))
  rintro y ⟨hy, hyB, hnot⟩
  exact ⟨hyB, sub_mem_linSpace_of_mem_edgeSet hx₀ hy, hnot⟩

/-- **On an edge of a tile, the points where some tile's cone does not contain the edge line in its lineality
space have length zero** (locally finite family of polytopes: only finitely many tiles meet the edge). -/
theorem edge_exc_tiles_null {ι : Type*} {T : ι → Set E} (hpoly : ∀ i, IsPoly (T i)) (hlf : LocFin T)
    (a : ι) {S : Set E} (hS : S ∈ edgeCones (T a)) :
    μH[1] {y | y ∈ edgeSet (T a) S ∧ ∃ i, y ∈ T i ∧ ¬ linSpace S ≤ linSpace (tcone (T i) y)} = 0 := by
  have hfin := hlf (T a) (hpoly a).1
  refine measure_mono_null (t := ⋃ i ∈ {i | (T i ∩ T a).Nonempty},
    {y | y ∈ edgeSet (T a) S ∧ y ∈ T i ∧ ¬ linSpace S ≤ linSpace (tcone (T i) y)}) ?_
    ((measure_biUnion_null_iff hfin.countable).2 fun i _ => edge_exc_null hS (hpoly i))
  rintro y ⟨hy, i, hyi, hnot⟩
  exact mem_biUnion (show (T i ∩ T a).Nonempty from ⟨y, hyi, hy.1⟩) ⟨hy, hyi, hnot⟩

/-- **Cancellation along every edge** (3-space): in a tiling by solid polytopes (locally finite, covering, with
disjoint interiors), on every edge of every tile, the points where the Hadwiger densities of the tiles do not add
to zero have length zero. -/
theorem edge_sum_hDensity_null [Fact (finrank ℝ E = 3)] {ι : Type*} {T : ι → Set E}
    (hpoly : ∀ i, IsPoly (T i)) (hint : ∀ i, (interior (T i)).Nonempty) (hlf : LocFin T)
    (hcover : ⋃ i, T i = univ) (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j)))
    (a : ι) {S : Set E} (hS : S ∈ edgeCones (T a)) (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    μH[1] {y | y ∈ edgeSet (T a) S ∧
      ∑ i ∈ (tilesAt_finite hlf y).toFinset, hDensity f hf (T i) y ≠ 0} = 0 := by
  refine measure_mono_null ?_ (edge_exc_tiles_null hpoly hlf a hS)
  rintro y ⟨hy, hne⟩
  refine ⟨hy, ?_⟩
  by_contra hall
  push Not at hall
  exact hne (tiles_sum_hDensity_eq_zero_of_le hpoly hint hlf hcover hdisj y (linSpace S)
    (finrank_linSpace_edgeCone hS) (fun i hi => hall i hi) f hf)

/-! ### DICTO's `IsTiling` -/

/-- An isometric copy of a set with non-empty interior has non-empty interior. -/
lemma interior_image_nonempty (g : E ≃ᵃⁱ[ℝ] E) {P : Set E} (h : (interior P).Nonempty) :
    (interior (g '' P)).Nonempty := by
  obtain ⟨p, hp⟩ := h
  have he := g.toHomeomorph.image_interior P
  have h2 : g p ∈ g.toHomeomorph '' interior P := ⟨p, hp, rfl⟩
  rw [he] at h2
  exact ⟨g p, h2⟩

instance : Fact (finrank ℝ Space = 3) := ⟨finrank_euclideanSpace_fin⟩

/-- **Cancellation along every edge of a tiling by congruent copies of a convex polytope**: on every edge of
every tile, the points where the Hadwiger densities of the tiles do not add to zero have length zero. -/
theorem IsTiling.edge_sum_hDensity_null {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space}
    (h : IsTiling P g) (hP : IsPoly P) (a : ι) {S : Set Space} (hS : S ∈ edgeCones (g a '' P))
    (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    μH[1] {y | y ∈ edgeSet (g a '' P) S ∧
      ∑ i ∈ (h.tilesAt_finite y).toFinset, hDensity f hf (g i '' P) y ≠ 0} = 0 :=
  Debrunner.edge_sum_hDensity_null (fun i => hP.image (g i))
    (fun i => interior_image_nonempty (g i) h.1.2.2) h.locFin h.cover h.disj a hS f hf

end Debrunner
