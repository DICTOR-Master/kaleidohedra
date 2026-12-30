/-
Debrunner's theorem, step 1: the general edge reading of the Dehn invariant.

The Dehn Canon defines `dehnSet P` from the set alone: at each point `x` of `P` it takes the tangent cone
`tcone P x` (the directions that stay in `P`), and adds up, over the points whose cone has a line as its
lineality space, (length) ⊗ (angle class of the cone round that line).  Here we group those points by their
tangent cone and show that the groups are the edges of `P`:

* `edgeSet P T`: the points of `P` whose tangent cone is exactly `T`; `edgeCones P`: the cones `T` met at an
  edge point (a point whose cone has a one-dimensional lineality space); `edges P`: the sets `edgeSet P T`
  for `T ∈ edgeCones P`.  All three are defined from `P` alone.
* For a convex set `P`, every `edgeSet P T` is convex (`convex_edgeSet`), and for an edge cone it lies on one
  line, the lineality line of `T` through any of its points (`edgeSet_subset_line`): it is a segment.  The
  `edgeSet`s for different cones are disjoint (`disjoint_edgeSet`), and an edge determines its cone
  (`edgeSet_injOn`), so it is maximal: every point of `P` with the same local shape belongs to it.
* For a convex polytope (`IsPoly`: bounded, finitely many half-spaces) there are finitely many edges
  (`edgeCones_finite`, `edges_finite`), and
  `dehnSet P = Σ over edges e of length(e) ⊗ dihedral(e)` (`dehnSet_eq_sum_edges`), with length the
  1-dimensional Hausdorff measure and dihedral the angle of the tangent cone round its edge line
  (`dehnSet_eq_sum_edgeCones`, `dehnSet_eq_sum_edgeTerm` for the cone-indexed forms).

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import DehnCanon.Dehn2Edges
public import DehnCanon.Dehn3Sector

@[expose] public section

open scoped RealInnerProductSpace
open Set MeasureTheory Measure Module TensorProduct
open DehnCanon.Library

namespace Debrunner

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-! ### Definitions, from the set alone -/

/-- An edge point of `P`: a point of `P` whose tangent cone has a line as its lineality space. -/
def IsEdgePoint (P : Set E) (x : E) : Prop := x ∈ P ∧ finrank ℝ (linSpace (tcone P x)) = 1

/-- The points of `P` whose tangent cone is exactly `T`. -/
def edgeSet (P T : Set E) : Set E := {y | y ∈ P ∧ tcone P y = T}

/-- The tangent cones of `P` at its edge points (the wedges of its edges). -/
def edgeCones (P : Set E) : Set (Set E) := {T | ∃ x, IsEdgePoint P x ∧ tcone P x = T}

/-- **The edges of `P`**: for each edge cone `T`, the set of points of `P` with tangent cone `T`. -/
def edges (P : Set E) : Set (Set E) := edgeSet P '' edgeCones P

/-- The length of an edge: its 1-dimensional Hausdorff measure. -/
noncomputable def edgeLength [MeasurableSpace E] [BorelSpace E] (e : Set E) : ℝ := (μH[1] e).toReal

/-- The dihedral angle of a wedge `T`: its angle round its lineality line (in `[0, 2π]`). -/
noncomputable def dihedral [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] (T : Set E) : ℝ :=
  wedgeAngle T (linSpace T)

/-- The dihedral angle of the edge `e` of `P`: the dihedral angle of the tangent cone at any of its points
(they all have the same cone); `0` for the empty set. -/
noncomputable def edgeDihedral [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]
    (P e : Set E) : ℝ :=
  by classical exact if h : e.Nonempty then dihedral (tcone P h.some) else 0

/-! ### Tangent cones of convex sets -/

lemma mem_tcone {P : Set E} {x v : E} : v ∈ tcone P x ↔ x ∈ P ∧ ∃ t : ℝ, 0 < t ∧ x + t • v ∈ P :=
  Iff.rfl

lemma zero_mem_tcone {P : Set E} {x : E} (hx : x ∈ P) : (0 : E) ∈ tcone P x :=
  ⟨hx, 1, one_pos, by rw [smul_zero, add_zero]; exact hx⟩

lemma sub_mem_tcone {P : Set E} {x y : E} (hx : x ∈ P) (hy : y ∈ P) : y - x ∈ tcone P x :=
  ⟨hx, 1, one_pos, by rw [one_smul, add_sub_cancel]; exact hy⟩

lemma smul_mem_tcone {P : Set E} {x v : E} (hv : v ∈ tcone P x) {s : ℝ} (hs : 0 < s) :
    s • v ∈ tcone P x := by
  obtain ⟨hx, t, ht, hm⟩ := hv
  refine ⟨hx, t / s, div_pos ht hs, ?_⟩
  rw [smul_smul, div_mul_cancel₀ t hs.ne']; exact hm

/-- In a convex set, a shorter step in a direction that stays inside also stays inside. -/
lemma add_smul_mem_of_le {P : Set E} (hP : Convex ℝ P) {x v : E} (hx : x ∈ P) {t s : ℝ}
    (ht : 0 < t) (hxt : x + t • v ∈ P) (hs0 : 0 ≤ s) (hst : s ≤ t) : x + s • v ∈ P := by
  have h := hP hx hxt (sub_nonneg.2 ((div_le_one ht).2 hst)) (div_nonneg hs0 ht.le) (sub_add_cancel 1 _)
  have e : (1 - s / t) • x + (s / t) • (x + t • v) = x + s • v := by
    rw [smul_add, smul_smul, div_mul_cancel₀ s ht.ne', ← add_assoc, ← add_smul, sub_add_cancel, one_smul]
  rw [e] at h; exact h

lemma add_mem_tcone {P : Set E} (hP : Convex ℝ P) {x v w : E} (hv : v ∈ tcone P x)
    (hw : w ∈ tcone P x) : v + w ∈ tcone P x := by
  obtain ⟨hx, t, ht, hmt⟩ := hv
  obtain ⟨-, t', ht', hmt'⟩ := hw
  set m := min t t'
  have hm : 0 < m := lt_min ht ht'
  have h1 : x + m • v ∈ P := add_smul_mem_of_le hP hx ht hmt hm.le (min_le_left _ _)
  have h2 : x + m • w ∈ P := add_smul_mem_of_le hP hx ht' hmt' hm.le (min_le_right _ _)
  refine ⟨hx, m / 2, half_pos hm, ?_⟩
  have h := hP h1 h2 (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
  have e : (1 / 2 : ℝ) • (x + m • v) + (1 / 2 : ℝ) • (x + m • w) = x + (m / 2) • (v + w) := by
    match_scalars <;> ring
  rw [e] at h; exact h

/-- For a convex set, the lineality space of a tangent cone is the set of directions `v` with `v` and `-v`
in the cone. -/
lemma mem_linSpace_tcone {P : Set E} (hP : Convex ℝ P) {x : E} (hx : x ∈ P) {v : E} :
    v ∈ linSpace (tcone P x) ↔ v ∈ tcone P x ∧ -v ∈ tcone P x := by
  constructor
  · intro hv
    induction hv using Submodule.span_induction with
    | mem u hu => exact hu
    | zero => rw [neg_zero]; exact ⟨zero_mem_tcone hx, zero_mem_tcone hx⟩
    | add u w _ _ hu hw =>
      refine ⟨add_mem_tcone hP hu.1 hw.1, ?_⟩
      rw [neg_add]; exact add_mem_tcone hP hu.2 hw.2
    | smul c u _ hu =>
      rcases lt_trichotomy c 0 with hc | hc | hc
      · have e1 : c • u = (-c) • (-u) := by rw [neg_smul_neg]
        have e2 : -(c • u) = (-c) • u := by rw [neg_smul]
        exact ⟨by rw [e1]; exact smul_mem_tcone hu.2 (neg_pos.2 hc),
          by rw [e2]; exact smul_mem_tcone hu.1 (neg_pos.2 hc)⟩
      · rw [hc, zero_smul, neg_zero]; exact ⟨zero_mem_tcone hx, zero_mem_tcone hx⟩
      · rw [← smul_neg]; exact ⟨smul_mem_tcone hu.1 hc, smul_mem_tcone hu.2 hc⟩
  · intro hv; exact Submodule.subset_span hv

/-- Along an open segment of a convex set, the tangent cone can only grow. -/
lemma tcone_subset_of_mem_openSegment {P : Set E} (hP : Convex ℝ P) {x y z : E} (hx : x ∈ P)
    (hy : y ∈ P) (hz : z ∈ openSegment ℝ x y) : tcone P x ⊆ tcone P z := by
  obtain ⟨a, b, ha, hb, hab, rfl⟩ := hz
  rintro v ⟨-, t, ht, hm⟩
  refine ⟨hP hx hy ha.le hb.le hab, a * t, mul_pos ha ht, ?_⟩
  have h := hP hm hy ha.le hb.le hab
  have e : a • (x + t • v) + b • y = a • x + b • y + (a * t) • v := by
    rw [smul_add, smul_smul]; abel
  rw [e] at h; exact h

/-- **The tangent cone is constant on an open segment between two points with the same cone.** -/
lemma tcone_eq_of_mem_openSegment {P : Set E} (hP : Convex ℝ P) {x y z : E} (hx : x ∈ P)
    (hy : y ∈ P) (hxy : tcone P x = tcone P y) (hz : z ∈ openSegment ℝ x y) :
    tcone P z = tcone P x := by
  refine Subset.antisymm ?_ (tcone_subset_of_mem_openSegment hP hx hy hz)
  obtain ⟨a, b, ha, hb, hab, rfl⟩ := hz
  rintro v ⟨-, t, ht, hm⟩
  -- a step beyond `x`, away from `y`, stays in `P`
  have hxy' : x - y ∈ tcone P x := by rw [hxy]; exact sub_mem_tcone hy hx
  obtain ⟨-, r, hr, hw⟩ := hxy'
  have hc : 0 < b + r := add_pos hb hr
  have hb' : 0 ≤ b / (b + r) := div_nonneg hb.le hc.le
  have hr' : 0 ≤ r / (b + r) := div_nonneg hr.le hc.le
  have hsum : b / (b + r) + r / (b + r) = 1 := by field_simp
  have h := hP hw hm hb' hr' hsum
  have ha' : a = 1 - b := by linarith
  subst ha'
  have e : (b / (b + r)) • (x + r • (x - y)) + (r / (b + r)) • ((1 - b) • x + b • y + t • v) =
      x + (r * t / (b + r)) • v := by
    match_scalars <;> field_simp <;> ring
  rw [e] at h
  exact ⟨hx, r * t / (b + r), div_pos (mul_pos hr ht) hc, h⟩

/-! ### Edges of convex sets are segments -/

lemma mem_edgeSet {P T : Set E} {y : E} : y ∈ edgeSet P T ↔ y ∈ P ∧ tcone P y = T := Iff.rfl

/-- **Each `edgeSet` of a convex set is convex.** -/
theorem convex_edgeSet {P : Set E} (hP : Convex ℝ P) (T : Set E) : Convex ℝ (edgeSet P T) := by
  rw [convex_iff_openSegment_subset]
  rintro x ⟨hx, hxT⟩ y ⟨hy, hyT⟩ z hz
  refine ⟨hP.openSegment_subset hx hy hz, ?_⟩
  rw [tcone_eq_of_mem_openSegment hP hx hy (hxT.trans hyT.symm) hz, hxT]

/-- Two points with the same tangent cone `T` differ by a vector of the lineality space of `T`. -/
lemma sub_mem_linSpace_of_mem_edgeSet {P T : Set E} {x y : E} (hx : x ∈ edgeSet P T)
    (hy : y ∈ edgeSet P T) : y - x ∈ linSpace T := by
  apply Submodule.subset_span
  refine ⟨?_, ?_⟩
  · rw [← hx.2]; exact sub_mem_tcone hx.1 hy.1
  · rw [neg_sub, ← hy.2]; exact sub_mem_tcone hy.1 hx.1

/-- **Each edge lies on one line**: the lineality line of its cone through any of its points. -/
theorem edgeSet_subset_line {P T : Set E} {x : E} (hx : x ∈ edgeSet P T) :
    edgeSet P T ⊆ {y | y - x ∈ linSpace T} :=
  fun _ hy => sub_mem_linSpace_of_mem_edgeSet hx hy

lemma disjoint_edgeSet (P : Set E) {T T' : Set E} (h : T ≠ T') :
    Disjoint (edgeSet P T) (edgeSet P T') :=
  Set.disjoint_left.2 fun _ hx hx' => h (hx.2.symm.trans hx'.2)

lemma edgeSet_nonempty {P T : Set E} (hT : T ∈ edgeCones P) : (edgeSet P T).Nonempty := by
  obtain ⟨x, hx, rfl⟩ := hT; exact ⟨x, hx.1, rfl⟩

/-- An edge determines its cone (so distinct edge cones give distinct edges). -/
lemma edgeSet_injOn (P : Set E) : InjOn (edgeSet P) (edgeCones P) := by
  intro T hT T' _ h
  obtain ⟨x, hx⟩ := edgeSet_nonempty hT
  have hx' : x ∈ edgeSet P T' := h ▸ hx
  exact hx.2.symm.trans hx'.2

/-- **Edges are maximal**: a point of `P` with the same tangent cone as a point of an edge is on the edge. -/
lemma mem_edgeSet_of_tcone_eq {P T : Set E} {x y : E} (hx : x ∈ edgeSet P T) (hy : y ∈ P)
    (h : tcone P y = tcone P x) : y ∈ edgeSet P T :=
  ⟨hy, h.trans hx.2⟩

lemma isEdgePoint_of_mem_edgeSet {P T : Set E} (hT : T ∈ edgeCones P) {y : E}
    (hy : y ∈ edgeSet P T) : IsEdgePoint P y := by
  obtain ⟨x, hx, rfl⟩ := hT
  exact ⟨hy.1, by rw [hy.2]; exact hx.2⟩

/-- An interior point is not an edge point (its cone is everything) in dimension other than one. -/
lemma tcone_eq_univ_of_mem_interior {P : Set E} {x : E} (hx : x ∈ interior P) : tcone P x = univ := by
  refine eq_univ_of_forall fun v => ⟨interior_subset hx, ?_⟩
  have hc : Continuous fun t : ℝ => x + t • v := by fun_prop
  have hm : {t : ℝ | x + t • v ∈ interior P} ∈ nhds (0 : ℝ) :=
    hc.continuousAt.preimage_mem_nhds (by rw [zero_smul, add_zero]; exact isOpen_interior.mem_nhds hx)
  have h1 : ∀ᶠ t in nhdsWithin (0 : ℝ) (Ioi 0), x + t • v ∈ interior P := nhdsWithin_le_nhds hm
  obtain ⟨t, ht, htpos⟩ := (h1.and self_mem_nhdsWithin).exists
  exact ⟨t, htpos, interior_subset ht⟩

lemma not_isEdgePoint_of_mem_interior [FiniteDimensional ℝ E] {P : Set E} {x : E}
    (hE : finrank ℝ E ≠ 1) (hx : x ∈ interior P) : ¬ IsEdgePoint P x := by
  rintro ⟨-, h⟩
  have hlin : linSpace (tcone P x) = ⊤ := by
    rw [tcone_eq_univ_of_mem_interior hx, eq_top_iff]
    intro v _
    exact Submodule.subset_span ⟨mem_univ v, mem_univ (-v)⟩
  rw [hlin, finrank_top] at h
  exact hE h

/-! ### Polytopes: finitely many edges, and the edge reading of `dehnSet` -/

section Poly

variable [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
lemma tcone_sol_mem_range {ι : Type} [Finite ι] (a : ι → E) (b : ι → ℝ) {x : E} (hx : x ∈ sol a b) :
    tcone (sol a b) x ∈ range (cone a) :=
  ⟨act a b x, (tcone_sol a b hx).symm⟩

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
/-- **A polytope has finitely many edge cones.** -/
theorem edgeCones_finite {P : Set E} (hP : IsPoly P) : (edgeCones P).Finite := by
  obtain ⟨-, ι, _, a, b, rfl⟩ := hP
  refine (Set.finite_range (cone a)).subset ?_
  rintro T ⟨x, hx, rfl⟩
  exact tcone_sol_mem_range a b hx.1

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
/-- **A polytope has finitely many edges.** -/
theorem edges_finite {P : Set E} (hP : IsPoly P) : (edges P).Finite :=
  (edgeCones_finite hP).image _

omit [FiniteDimensional ℝ E] in
lemma measurableSet_act_eq {ι : Type} [Finite ι] (a : ι → E) (b : ι → ℝ) (A : Set ι) :
    MeasurableSet {x : E | act a b x = A} := by
  have h : {x : E | act a b x = A} = ⋂ i, {x : E | ⟪a i, x⟫ = b i ↔ i ∈ A} := by
    ext x
    simp only [mem_ofPred_eq, mem_iInter]
    constructor
    · intro h i; rw [← h]; rfl
    · intro h; ext i; exact h i
  rw [h]
  refine MeasurableSet.iInter fun i => ?_
  have hcl : MeasurableSet {x : E | ⟪a i, x⟫ = b i} :=
    (isClosed_eq (by fun_prop) continuous_const).measurableSet
  by_cases hi : i ∈ A
  · have h2 : {x : E | ⟪a i, x⟫ = b i ↔ i ∈ A} = {x : E | ⟪a i, x⟫ = b i} := by
      ext x; simp [hi]
    rw [h2]; exact hcl
  · have h2 : {x : E | ⟪a i, x⟫ = b i ↔ i ∈ A} = {x : E | ⟪a i, x⟫ = b i}ᶜ := by
      ext x; simp [hi]
    rw [h2]; exact hcl.compl

omit [FiniteDimensional ℝ E] in
/-- The points of a polytope with a given tangent cone form a measurable set. -/
lemma measurableSet_edgeSet {P : Set E} (hP : IsPoly P) (T : Set E) : MeasurableSet (edgeSet P T) := by
  classical
  obtain ⟨-, ι, _, a, b, rfl⟩ := hP
  have h : edgeSet (sol a b) T = sol a b ∩ ⋃ A ∈ {A : Set ι | cone a A = T}, {x | act a b x = A} := by
    ext x
    simp only [mem_edgeSet, mem_inter_iff, mem_iUnion, mem_ofPred_eq, exists_prop]
    constructor
    · rintro ⟨hx, hT⟩; exact ⟨hx, act a b x, by rw [← tcone_sol a b hx, hT], rfl⟩
    · rintro ⟨hx, A, hA, hxA⟩; exact ⟨hx, by rw [tcone_sol a b hx, hxA, hA]⟩
  rw [h]
  exact (isClosed_sol a b).measurableSet.inter
    (MeasurableSet.biUnion (Set.toFinite _).countable fun A _ => measurableSet_act_eq a b A)

/-- **The edge reading of the Dehn invariant (cone-indexed form)**: for a convex polytope,
`dehnSet P = Σ over edge cones T of length{points of P with tangent cone T} ⊗ (angle class of T)`. -/
theorem dehnSet_eq_sum_edgeCones {P : Set E} (hP : IsPoly P) :
    dehnSet P = ∑ T ∈ (edgeCones_finite hP).toFinset, (μH[1] (edgeSet P T)).toReal ⊗ₜ[ℚ] theta T := by
  classical
  obtain ⟨hb, ι, hι, a, b, rfl⟩ := hP
  set S : Set (Set E) := range (cone a) with hSdef
  have hSfin : S.Finite := Set.finite_range _
  have : Fintype S := hSfin.fintype
  let c : E → Option S := fun x =>
    if h : x ∈ sol a b then some ⟨tcone (sol a b) x, tcone_sol_mem_range a b h⟩ else none
  let φ : Option S → Angle := fun o => o.elim 0 fun T => theta T.1
  have hφ : edgeAngle (sol a b) = φ ∘ c := by
    funext x
    show _ = φ (c x)
    by_cases hx : x ∈ sol a b
    · simp only [c, hx, ↓reduceDIte]; rfl
    · simp only [c, hx, ↓reduceDIte]; exact edgeAngle_of_notMem hx
  have hfib : ∀ T : S, c ⁻¹' {some T} = edgeSet (sol a b) T.1 := by
    intro T; ext x
    show c x = some T ↔ _
    by_cases hx : x ∈ sol a b
    · simp only [c, hx, ↓reduceDIte, Option.some.injEq, mem_edgeSet, true_and]
      exact ⟨fun h => congrArg Subtype.val h, fun h => Subtype.ext h⟩
    · simp only [c, hx, ↓reduceDIte, reduceCtorEq, mem_edgeSet, false_and]
  have hfibn : c ⁻¹' {none} = (sol a b)ᶜ := by
    ext x
    show c x = none ↔ x ∉ sol a b
    by_cases hx : x ∈ sol a b
    · simp only [c, hx, ↓reduceDIte, reduceCtorEq, false_iff, not_not]
    · simp only [c, hx, ↓reduceDIte, not_false_eq_true]
  have hpoly : IsPoly (sol a b) := ⟨hb, ι, hι, a, b, rfl⟩
  have hc : ∀ k, MeasurableSet (c ⁻¹' {k}) := by
    intro k
    cases k with
    | none => rw [hfibn]; exact (isClosed_sol a b).measurableSet.compl
    | some T => rw [hfib]; exact measurableSet_edgeSet hpoly T.1
  have hfin : ∀ k, φ k ≠ 0 → μH[1] (c ⁻¹' {k}) ≠ ⊤ := by
    intro k hk
    refine ((measure_mono ?_).trans_lt (support_finite a b hb).lt_top).ne
    intro x hx
    have hx' : c x = k := hx
    show edgeAngle (sol a b) x ≠ 0
    rw [hφ]
    show φ (c x) ≠ 0
    rw [hx']; exact hk
  have h1 : dehnSet (sol a b) = ∑ k, (μH[1] (c ⁻¹' {k})).toReal ⊗ₜ[ℚ] φ k := by
    show tsum1 μH[1] (edgeAngle (sol a b)) = _
    rw [hφ]; exact tsum1_eq_sum μH[1] c hc φ hfin
  rw [h1, Fintype.sum_option]
  have hnone : (μH[1] (c ⁻¹' {none})).toReal ⊗ₜ[ℚ] φ none = 0 := TensorProduct.tmul_zero _ _
  rw [hnone, zero_add]
  have h2 : ∑ T : S, (μH[1] (c ⁻¹' {some T})).toReal ⊗ₜ[ℚ] φ (some T) =
      ∑ T ∈ hSfin.toFinset, (μH[1] (edgeSet (sol a b) T)).toReal ⊗ₜ[ℚ] theta T := by
    rw [← Finset.sum_coe_sort hSfin.toFinset]
    refine Fintype.sum_equiv (Equiv.subtypeEquivRight fun T => (Set.Finite.mem_toFinset hSfin).symm)
      _ _ fun T => ?_
    rw [hfib]; rfl
  rw [h2]
  symm
  apply Finset.sum_subset
  · intro T hT
    rw [Set.Finite.mem_toFinset] at hT ⊢
    obtain ⟨x, hx, rfl⟩ := hT
    exact tcone_sol_mem_range a b hx.1
  · intro T _ hT
    rw [Set.Finite.mem_toFinset] at hT
    rcases (edgeSet (sol a b) T).eq_empty_or_nonempty with he | ⟨x, hx⟩
    · rw [he, measure_empty, ENNReal.toReal_zero, TensorProduct.zero_tmul]
    · have hfr : finrank ℝ (linSpace T) ≠ 1 := by
        intro h
        exact hT ⟨x, ⟨hx.1, by rw [hx.2]; exact h⟩, hx.2⟩
      unfold theta
      rw [ite_eq_right hfr, TensorProduct.tmul_zero]

lemma theta_of_mem_edgeCones {P T : Set E} (hT : T ∈ edgeCones P) :
    theta T = Submodule.Quotient.mk (dihedral T) := by
  obtain ⟨x, hx, rfl⟩ := hT
  unfold theta; rw [ite_eq_left hx.2]; rfl

/-- **The edge reading (real form)**: `dehnSet P = Σ over edge cones T of edgeTerm (length) (dihedral T)`. -/
theorem dehnSet_eq_sum_edgeTerm {P : Set E} (hP : IsPoly P) :
    dehnSet P = ∑ T ∈ (edgeCones_finite hP).toFinset, edgeTerm (edgeLength (edgeSet P T)) (dihedral T) := by
  rw [dehnSet_eq_sum_edgeCones hP]
  refine Finset.sum_congr rfl fun T hT => ?_
  rw [Set.Finite.mem_toFinset] at hT
  rw [theta_of_mem_edgeCones hT]; rfl

lemma edgeDihedral_edgeSet {P T : Set E} (hT : T ∈ edgeCones P) :
    edgeDihedral P (edgeSet P T) = dihedral T := by
  unfold edgeDihedral
  rw [dite_eq_left (edgeSet_nonempty hT), (edgeSet_nonempty hT).some_mem.2]

/-- **The general edge reading of the Dehn invariant.**  For a convex polytope `P` (a bounded intersection of
finitely many half-spaces), `dehnSet P` is the sum over its finitely many edges `e` of
`length(e) ⊗ dihedral(e)`, where an edge is a maximal set of points of `P` with one tangent cone whose
lineality space is a line (a segment, by `convex_edgeSet` and `edgeSet_subset_line`), its length is its
1-dimensional Hausdorff measure and its dihedral angle is the angle of that cone round the line. -/
theorem dehnSet_eq_sum_edges {P : Set E} (hP : IsPoly P) :
    dehnSet P = ∑ e ∈ (edges_finite hP).toFinset, edgeTerm (edgeLength e) (edgeDihedral P e) := by
  classical
  rw [dehnSet_eq_sum_edgeTerm hP]
  have himg : (edges_finite hP).toFinset = (edgeCones_finite hP).toFinset.image (edgeSet P) := by
    ext e; simp [edges]
  rw [himg, Finset.sum_image]
  · refine Finset.sum_congr rfl fun T hT => ?_
    rw [Set.Finite.mem_toFinset] at hT
    rw [edgeDihedral_edgeSet hT]
  · intro T hT T' hT' h
    rw [Finset.mem_coe, Set.Finite.mem_toFinset] at hT hT'
    exact edgeSet_injOn P hT hT' h

/-- **The dihedral angle from the outward normals.**  When the wedge of an edge is cut out by two half-spaces
with outward normals `n₁`, `n₂` (not parallel), in 3-space, its dihedral angle is `π − ∠(n₁, n₂)`. -/
theorem dihedral_two_planes [Fact (finrank ℝ E = 3)] {T : Set E} {n₁ n₂ : E}
    (hT : T = {v | ⟪n₁, v⟫ ≤ 0 ∧ ⟪n₂, v⟫ ≤ 0}) (h : LinearIndependent ℝ ![n₁, n₂]) :
    dihedral T = Real.pi - InnerProductGeometry.angle n₁ n₂ := by
  have hc : T = cone ![n₁, n₂] Set.univ := by
    rw [hT]; ext v; rw [mem_cone_pair]; rfl
  unfold dihedral
  rw [hc, linSpace_cone]
  exact wedgeAngle_two_planes n₁ n₂ h

/-- The edge reading with the dihedral angles read from outward normals: if every edge wedge of the polytope
`P` is cut out by two non-parallel half-spaces with outward normals `n₁ T`, `n₂ T`, then
`dehnSet P = Σ over edges of edgeTerm (length) (π − ∠(n₁, n₂))`. -/
theorem dehnSet_eq_sum_normals [Fact (finrank ℝ E = 3)] {P : Set E} (hP : IsPoly P) (n₁ n₂ : Set E → E)
    (hT : ∀ T ∈ edgeCones P, T = {v | ⟪n₁ T, v⟫ ≤ 0 ∧ ⟪n₂ T, v⟫ ≤ 0})
    (hn : ∀ T ∈ edgeCones P, LinearIndependent ℝ ![n₁ T, n₂ T]) :
    dehnSet P = ∑ T ∈ (edgeCones_finite hP).toFinset,
      edgeTerm (edgeLength (edgeSet P T)) (Real.pi - InnerProductGeometry.angle (n₁ T) (n₂ T)) := by
  rw [dehnSet_eq_sum_edgeTerm hP]
  refine Finset.sum_congr rfl fun T hT' => ?_
  rw [Set.Finite.mem_toFinset] at hT'
  rw [dihedral_two_planes (hT T hT') (hn T hT')]

end Poly

end Debrunner
