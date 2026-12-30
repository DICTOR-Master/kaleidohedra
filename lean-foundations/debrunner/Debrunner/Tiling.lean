/-
Debrunner's theorem, step 3, item 2: tilings and tangent cones.

**The notion of tiling** is DICTO's, copied word for word from the Lean entry of *Goldberg Revisited, Part II*
(`GoldbergRevisited/Statement.lean`, as vendored in the heptahedra-ladder entry, `DehnPeriodic.lean`): `Space`,
`IsConvexBody`, `IsTiling`.  That definition carries no periodicity (periodicity is a separate hypothesis of the
periodic theorem there), so it is the notion used here unchanged: copies `g i '' P` of a convex body by isometries
(mirror images allowed), countably many, covering space, with pairwise disjoint interiors, locally finite.

General families (any real inner product space; tiles `T i` that are convex polytopes in the canon's sense
`IsPoly`, locally finite, covering, with disjoint interiors):
* `tilesAt_finite`: only finitely many tiles contain a given point;
* `eventually_mem_imp`: near `x`, every tile met contains `x`;
* `exists_mem_tcone`, `iUnion_tcone_tilesAt`: the tangent cones at `x` of the tiles containing `x` cover space;
* `LocallyConic`, `locallyConic_of_isPoly`: near `x` a polytope coincides with `x + tcone P x`;
* `disjoint_interior_tcone`: tangent cones at a common point of sets with disjoint interiors have disjoint
  interiors (for locally conic sets);
* **`tiles_wedgeAngle_sum`**: if the lineality space of every cone at `x` contains `K`, the angles of the cones
  round `K` add to 2π; **`tiles_dihedral_sum`**: if every cone at `x` has lineality space exactly `K`, the
  dihedral angles add to 2π; `tiles_sum_hDensity_eq_zero`: then the Hadwiger densities add to `0`.
* The same for `IsTiling` (`IsTiling.tilesAt_finite`, `IsTiling.iUnion_tcone`, `IsTiling.dihedral_sum`, …).

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Integral
public import Debrunner.AngleSum

@[expose] public section

set_option linter.unusedSectionVars false

open scoped RealInnerProductSpace Real Topology
open Set MeasureTheory Measure Module Filter
open DehnCanon.Library

namespace Debrunner

/-! ### DICTO's notion of tiling (word for word from Goldberg Revisited II, `Statement.lean`) -/

section statementDefs

open Set

abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- `P` is a convex body: compact, convex, with non-empty interior -/
def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

/-- **the isometric copies `g i '' P` tile space**: (d) `P` is a convex body (compact, convex, non-empty
interior), the index type is countable, and the copies (a) cover space, (b) have pairwise disjoint interiors, and
(c) are locally finite: every bounded set meets only finitely many of them -/
def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite

end statementDefs

/-! ### Families of tiles: finitely many at a point, cones covering space -/

section Family

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The tiles containing `x`. -/
def tilesAt {ι : Type*} (T : ι → Set E) (x : E) : Set ι := {i | x ∈ T i}

/-- A family is locally finite (in the sense of `IsTiling`): every bounded set meets finitely many members. -/
def LocFin {ι : Type*} (T : ι → Set E) : Prop :=
  ∀ B : Set E, Bornology.IsBounded B → {i | (T i ∩ B).Nonempty}.Finite

/-- **Only finitely many tiles contain a given point.** -/
lemma tilesAt_finite {ι : Type*} {T : ι → Set E} (hlf : LocFin T) (x : E) : (tilesAt T x).Finite := by
  refine (hlf {x} Bornology.isBounded_singleton).subset fun i hi => ?_
  exact ⟨x, hi, rfl⟩

/-- Near `x`, every closed tile that is met contains `x`. -/
lemma eventually_mem_imp {ι : Type*} {T : ι → Set E} (hcl : ∀ i, IsClosed (T i)) (hlf : LocFin T)
    (x : E) : ∀ᶠ y in 𝓝 x, ∀ i, y ∈ T i → x ∈ T i := by
  have hS := hlf (Metric.ball x 1) Metric.isBounded_ball
  have h1 : ∀ᶠ y in 𝓝 x, ∀ i ∈ {i | (T i ∩ Metric.ball x 1).Nonempty}, x ∉ T i → y ∉ T i := by
    rw [hS.eventually_all]
    intro i _
    by_cases hx : x ∈ T i
    · exact Eventually.of_forall fun _ h => absurd hx h
    · exact Filter.mem_of_superset ((hcl i).isOpen_compl.mem_nhds hx) fun _ hy _ => hy
  filter_upwards [h1, Metric.ball_mem_nhds x one_pos] with y hy hyb i hyi
  by_contra hx
  exact hy i ⟨y, hyi, hyb⟩ hx hyi

/-- **Every direction at `x` stays, for a while, in some tile containing `x`.** -/
lemma exists_mem_tcone {ι : Type*} {T : ι → Set E} (hcl : ∀ i, IsClosed (T i)) (hlf : LocFin T)
    (hcover : ⋃ i, T i = univ) (x v : E) : ∃ i, v ∈ tcone (T i) x := by
  have hc : Tendsto (fun t : ℝ => x + t • v) (𝓝 0) (𝓝 x) := by
    have hc0 : Continuous fun t : ℝ => x + t • v := by fun_prop
    simpa using hc0.tendsto 0
  have h1 : ∀ᶠ t in 𝓝[>] (0 : ℝ), ∀ i, x + t • v ∈ T i → x ∈ T i :=
    nhdsWithin_le_nhds (hc.eventually (eventually_mem_imp hcl hlf x))
  obtain ⟨t, ht, htpos⟩ := (h1.and self_mem_nhdsWithin).exists
  have hmem : x + t • v ∈ ⋃ i, T i := by rw [hcover]; trivial
  obtain ⟨i, hi⟩ := mem_iUnion.1 hmem
  exact ⟨i, ht i hi, t, htpos, hi⟩

/-- **The tangent cones at `x` of the tiles containing `x` cover space.** -/
lemma iUnion_tcone_tilesAt {ι : Type*} {T : ι → Set E} (hcl : ∀ i, IsClosed (T i)) (hlf : LocFin T)
    (hcover : ⋃ i, T i = univ) (x : E) : ⋃ i : tilesAt T x, tcone (T i) x = univ := by
  refine eq_univ_of_forall fun v => ?_
  obtain ⟨i, hi⟩ := exists_mem_tcone hcl hlf hcover x v
  exact mem_iUnion.2 ⟨⟨i, hi.1⟩, hi⟩

/-! ### Locally conic sets: disjoint interiors pass to the tangent cones -/

/-- Near `x`, the set `C` coincides with `x + tcone C x`. -/
def LocallyConic (C : Set E) (x : E) : Prop := ∀ᶠ y in 𝓝 x, y - x ∈ tcone C x → y ∈ C

/-- **A polytope is locally conic at every point** (the inactive constraints stay strict nearby). -/
lemma locallyConic_sol {ι : Type} [Finite ι] (a : ι → E) (b : ι → ℝ) (x : E) :
    LocallyConic (sol a b) x := by
  by_cases hx : x ∈ sol a b
  · have hev : ∀ᶠ y in 𝓝 x, ∀ i, ⟪a i, x⟫ < b i → ⟪a i, y⟫ < b i := by
      rw [eventually_all]
      intro i
      by_cases hi : ⟪a i, x⟫ < b i
      · have hcont : Continuous fun y : E => ⟪a i, y⟫ := by fun_prop
        exact Filter.mem_of_superset ((isOpen_lt hcont continuous_const).mem_nhds hi) fun _ hy _ => hy
      · exact Eventually.of_forall fun _ h => absurd h hi
    filter_upwards [hev] with y hy hyx i
    rw [tcone_sol a b hx] at hyx
    by_cases hi : ⟪a i, x⟫ = b i
    · have h1 : ⟪a i, y - x⟫ ≤ 0 := hyx i hi
      rw [inner_sub_right, hi] at h1
      linarith
    · exact (hy i (lt_of_le_of_ne (hx i) hi)).le
  · exact Eventually.of_forall fun y hy => absurd hy.1 hx

lemma locallyConic_of_isPoly {P : Set E} (hP : IsPoly P) (x : E) : LocallyConic P x := by
  obtain ⟨-, ι, _, a, b, rfl⟩ := hP
  exact locallyConic_sol a b x

/-- The interior of a tangent cone is closed under positive scaling. -/
lemma smul_mem_interior_tcone {C : Set E} {x v : E} (hv : v ∈ interior (tcone C x)) {s : ℝ}
    (hs : 0 < s) : s • v ∈ interior (tcone C x) := by
  have hopen : IsOpen ((fun w : E => s⁻¹ • w) ⁻¹' interior (tcone C x)) :=
    isOpen_interior.preimage (continuous_const.smul continuous_id)
  refine interior_maximal (fun w hw => ?_) hopen ?_
  · have h := smul_mem_tcone (interior_subset hw) hs
    rwa [smul_smul, mul_inv_cancel₀ hs.ne', one_smul] at h
  · show s⁻¹ • s • v ∈ interior (tcone C x)
    rwa [smul_smul, inv_mul_cancel₀ hs.ne', one_smul]

/-- **Tangent cones of sets with disjoint interiors have disjoint interiors** (locally conic sets at a common
point). -/
lemma disjoint_interior_tcone {C₁ C₂ : Set E} {x : E} (h1 : LocallyConic C₁ x) (h2 : LocallyConic C₂ x)
    (hd : Disjoint (interior C₁) (interior C₂)) :
    Disjoint (interior (tcone C₁ x)) (interior (tcone C₂ x)) := by
  rw [Set.disjoint_left]
  intro v hv1 hv2
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1 (h1.and h2)
  set W := interior (tcone C₁ x) ∩ interior (tcone C₂ x)
  set O : Set E := Metric.ball x δ ∩ (fun y => y - x) ⁻¹' W
  have hO : IsOpen O :=
    Metric.isOpen_ball.inter ((isOpen_interior.inter isOpen_interior).preimage
      (continuous_id.sub continuous_const))
  have hO1 : O ⊆ interior C₁ :=
    interior_maximal (fun y hy => (hball y hy.1).1 (interior_subset hy.2.1)) hO
  have hO2 : O ⊆ interior C₂ :=
    interior_maximal (fun y hy => (hball y hy.1).2 (interior_subset hy.2.2)) hO
  set t : ℝ := δ / (2 * (‖v‖ + 1))
  have ht : 0 < t := div_pos hδ (by positivity)
  have hy : x + t • v ∈ O := by
    refine ⟨?_, ?_⟩
    · rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_pos ht]
      have h3 : t * ‖v‖ < t * (‖v‖ + 1) := by nlinarith
      have h4 : t * (‖v‖ + 1) = δ / 2 := by
        simp only [t]; field_simp
      linarith
    · show x + t • v - x ∈ W
      rw [add_sub_cancel_left]
      exact ⟨smul_mem_interior_tcone hv1 ht, smul_mem_interior_tcone hv2 ht⟩
  exact Set.disjoint_left.1 hd (hO1 hy) (hO2 hy)

/-! ### Angle sums at a point of a tiling by polytopes -/

/-- **Angles round a line at a point of a tiling.** Tiles that are convex polytopes, locally finite, covering
space, with pairwise disjoint interiors: if the lineality space of the tangent cone at `x` of each tile containing
`x` contains `K`, the angles of these cones round `K` add to 2π. -/
theorem tiles_wedgeAngle_sum [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] {ι : Type*}
    {T : ι → Set E} (hpoly : ∀ i, IsPoly (T i)) (hlf : LocFin T) (hcover : ⋃ i, T i = univ)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) (x : E) (K : Submodule ℝ E)
    (hK : ∀ i ∈ tilesAt T x, K ≤ linSpace (tcone (T i) x)) :
    ∑ i ∈ (tilesAt_finite hlf x).toFinset, wedgeAngle (tcone (T i) x) K = 2 * π := by
  have hmem : ∀ j : (tilesAt_finite hlf x).toFinset, x ∈ T j :=
    fun j => (Set.Finite.mem_toFinset (tilesAt_finite hlf x)).1 j.2
  rw [← Finset.sum_coe_sort (tilesAt_finite hlf x).toFinset]
  refine tcone_sum_eq_two_pi K (fun j : (tilesAt_finite hlf x).toFinset => T j) (fun j => (hpoly j).convex) hmem
    (fun j => hK j (hmem j)) ?_ ?_
  · intro j k hjk
    exact disjoint_interior_tcone (locallyConic_of_isPoly (hpoly j) x) (locallyConic_of_isPoly (hpoly k) x)
      (hdisj fun h => hjk (Subtype.ext h))
  · refine eq_univ_of_forall fun v => ?_
    obtain ⟨i, hi⟩ := exists_mem_tcone (fun i => (hpoly i).isClosed) hlf hcover x v
    exact mem_iUnion.2 ⟨⟨i, (Set.Finite.mem_toFinset _).2 hi.1⟩, hi⟩

/-- **Dihedral angles round an edge of a tiling add to 2π**: at a point `x` where the tangent cone of every tile
containing `x` has lineality space exactly `K`. -/
theorem tiles_dihedral_sum [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] {ι : Type*}
    {T : ι → Set E} (hpoly : ∀ i, IsPoly (T i)) (hlf : LocFin T) (hcover : ⋃ i, T i = univ)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) (x : E) (K : Submodule ℝ E)
    (hK : ∀ i ∈ tilesAt T x, linSpace (tcone (T i) x) = K) :
    ∑ i ∈ (tilesAt_finite hlf x).toFinset, dihedral (tcone (T i) x) = 2 * π := by
  rw [← tiles_wedgeAngle_sum hpoly hlf hcover hdisj x K fun i hi => (hK i hi).ge]
  refine Finset.sum_congr rfl fun i hi => ?_
  rw [dihedral, hK i ((Set.Finite.mem_toFinset _).1 hi)]

/-- **The Hadwiger densities of the tiles add to zero** at a point where every tile containing it has
lineality space exactly the line `K`. -/
theorem tiles_sum_hDensity_eq_zero [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] {ι : Type*}
    {T : ι → Set E} (hpoly : ∀ i, IsPoly (T i)) (hlf : LocFin T) (hcover : ⋃ i, T i = univ)
    (hdisj : Pairwise fun i j => Disjoint (interior (T i)) (interior (T j))) (x : E) (K : Submodule ℝ E)
    (hK1 : finrank ℝ K = 1) (hK : ∀ i ∈ tilesAt T x, linSpace (tcone (T i) x) = K)
    (f : ℝ →ₗ[ℚ] ℚ) (hf : f π = 0) :
    ∑ i ∈ (tilesAt_finite hlf x).toFinset, hDensity f hf (T i) x = 0 := by
  have h : ∀ i ∈ (tilesAt_finite hlf x).toFinset,
      hDensity f hf (T i) x = ((f (dihedral (tcone (T i) x)) : ℚ) : ℝ) := by
    intro i hi
    have hi' := (Set.Finite.mem_toFinset _).1 hi
    exact hDensity_of_isEdgePoint f hf ⟨hi', by rw [hK i hi', hK1]⟩
  rw [Finset.sum_congr rfl h, ← Rat.cast_sum, ← _root_.map_sum,
    tiles_dihedral_sum hpoly hlf hcover hdisj x K hK, apply_two_pi hf, Rat.cast_zero]

end Family

/-! ### The same for DICTO's `IsTiling` (congruent copies of one polytope) -/

section Tiling

variable {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space}

lemma IsTiling.locFin (h : IsTiling P g) : LocFin fun i => g i '' P := h.2.2.2.2

lemma IsTiling.cover (h : IsTiling P g) : ⋃ i, g i '' P = univ := h.2.2.1

lemma IsTiling.disj (h : IsTiling P g) :
    Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P)) := h.2.2.2.1

/-- **In a tiling only finitely many tiles contain a given point.** -/
lemma IsTiling.tilesAt_finite (h : IsTiling P g) (x : Space) : (tilesAt (fun i => g i '' P) x).Finite :=
  Debrunner.tilesAt_finite h.locFin x

/-- **In a tiling by a polytope, the tangent cones at `x` of the tiles containing `x` cover space.** -/
lemma IsTiling.iUnion_tcone (h : IsTiling P g) (hP : IsPoly P) (x : Space) :
    ⋃ i : tilesAt (fun i => g i '' P) x, tcone (g i '' P) x = univ :=
  iUnion_tcone_tilesAt (fun i => (hP.image (g i)).isClosed) h.locFin h.cover x

/-- **In a tiling by a polytope, the tangent cones at a common point have pairwise disjoint interiors.** -/
lemma IsTiling.disjoint_interior_tcone (h : IsTiling P g) (hP : IsPoly P) (x : Space) {i j : ι}
    (hij : i ≠ j) : Disjoint (interior (tcone (g i '' P) x)) (interior (tcone (g j '' P) x)) :=
  Debrunner.disjoint_interior_tcone (locallyConic_of_isPoly (hP.image (g i)) x)
    (locallyConic_of_isPoly (hP.image (g j)) x) (h.disj hij)

/-- **In a tiling by a polytope, the dihedral angles at a point where every tile's cone has the same lineality
line add to 2π.** -/
theorem IsTiling.dihedral_sum (h : IsTiling P g) (hP : IsPoly P) (x : Space) (K : Submodule ℝ Space)
    (hK : ∀ i ∈ tilesAt (fun i => g i '' P) x, linSpace (tcone (g i '' P) x) = K) :
    ∑ i ∈ (h.tilesAt_finite x).toFinset, dihedral (tcone (g i '' P) x) = 2 * π :=
  tiles_dihedral_sum (fun i => hP.image (g i)) h.locFin h.cover h.disj x K hK

/-- The angles round `K` add to 2π where every tile's cone contains `K` in its lineality space. -/
theorem IsTiling.wedgeAngle_sum (h : IsTiling P g) (hP : IsPoly P) (x : Space) (K : Submodule ℝ Space)
    (hK : ∀ i ∈ tilesAt (fun i => g i '' P) x, K ≤ linSpace (tcone (g i '' P) x)) :
    ∑ i ∈ (h.tilesAt_finite x).toFinset, wedgeAngle (tcone (g i '' P) x) K = 2 * π :=
  tiles_wedgeAngle_sum (fun i => hP.image (g i)) h.locFin h.cover h.disj x K hK

end Tiling

end Debrunner
