/-
The Dehn table (DICTO, decision 1a of 21 Dec 2026): the bridge pieces of the Platonic mixes (#47, #106) are necessary,
per repeating unit, because their Dehn invariants must cancel those of the dodecahedra and icosahedra.

One basis for every angle: the classes modulo ℚπ of `tetDihedral = arccos(1/3)`, `wordAlpha = arccos(1/√5)` and
`wordBeta` (the Dehn Canon's three angles; independent over ℚ modulo π, `tet_word_angles_indep`).

* `alphaPart`: the ℚ-linear reading of a Dehn invariant that keeps the length factor of `wordAlpha` and forgets
  `tetDihedral` and `wordBeta`: `alphaPart (L ⊗ α) = L`, `alphaPart (L ⊗ T) = alphaPart (L ⊗ β) = 0`.
* `alphaPart_dod`, `alphaPart_ico`, `alphaPart_tetra`, `alphaPart_oct`: the readings of the Platonic solids of the
  canon: the dodecahedron and the icosahedron are negative, the tetrahedron and octahedron zero, at every size.
* `unit_without_bridges` (**the necessity theorem**): let finitely many tiles each be a similar copy (any size,
  any position) of the dodecahedron, icosahedron, tetrahedron or octahedron, or a piece of Dehn invariant zero
  (cubes, rhombic dodecahedra, any solid with rational dihedral angles: `dehnSet_cube`, `dehnSet_cubeRD`,
  `dehnSet_sol_eq_zero_of_rational`). If their Dehn invariants add up to zero, none of them is a dodecahedron or
  an icosahedron.
* `bridges_alphaPart` (**the bridge budget**): in any family of tiles whose Dehn invariants add up to zero, the
  tiles that are not similar copies of the dodecahedron or icosahedron carry an `alphaPart` equal to minus that of
  the dodecahedra and icosahedra; it is positive as soon as one dodecahedron or icosahedron is present.
* Controls: `octet_control` (two tetrahedra and one octahedron of one edge add up to zero: the hypothesis of the
  necessity theorem can hold); `cube_control`; `dod_alphaPart_ne_zero` (negative control: the dodecahedron is not
  invisible to the reading).

What the hypothesis means. For a tiling of space periodic under a lattice (or of a slab periodic under a plane
lattice, with flat faces), one tile from each translation class makes a fundamental domain, which is scissors
congruent by translations to a parallelepiped (a prism over the plane cell for a slab), of Dehn invariant zero; so
the Dehn invariants of the tiles of one repeating unit add up to zero. That classical step is NOT formalised here:
it is the hypothesis `hsum`. The local edge argument of DICTO's platonic-fill entry (`platonic_mix`) excludes the
dodecahedron and icosahedron from every tiling by Platonic solids and rational-angle pieces, periodic or not; the
statements here are the Dehn form of that necessity, with the quantitative budget the bridges must meet.

Credits: the Dehn Canon (DICTO, Palomar PALOMAR-2026-11-20-000003): `dehnSet`, `dehnSet_similarCopy`,
`lengthPart`, `lengthPart_tmul`, `lengthPart_smul`, `dehnSet_dod_ab`, `dehnSet_ico_ab`, `dehnSet_tetra_tet`,
`dehnSet_oct`, `dehnSet_cube`, `tet_word_angles_indep` (with the method of `tet_not_mem_span` and
`not_scissorsCongruent_tet_ab`); Mathlib `Submodule.exists_dual_map_eq_bot_of_notMem`, `Finset.sum_eq_zero_iff_of_nonneg`.
Dehn (1901) for the invariant. With Claude (Anthropic). No `sorry`.
-/
module

public import DehnCanon.Dehn8Cross

@[expose] public section

open scoped RealInnerProductSpace Real
open Set Module TensorProduct

namespace DehnTable

open DehnCanon.Library

/-- The angle class of `wordAlpha = arccos(1/√5)` is not a rational combination of those of `tetDihedral` and
`wordBeta`. -/
theorem alpha_not_mem_span : (Submodule.Quotient.mk wordAlpha : Angle) ∉
    Submodule.span ℚ {(Submodule.Quotient.mk tetDihedral : Angle), Submodule.Quotient.mk wordBeta} := by
  intro hm
  obtain ⟨a, b, hab⟩ := Submodule.mem_span_pair.1 hm
  have hz : (Submodule.Quotient.mk (wordAlpha - a • tetDihedral - b • wordBeta) : Angle) = 0 := by
    rw [Submodule.Quotient.mk_sub, Submodule.Quotient.mk_sub, Submodule.Quotient.mk_smul,
      Submodule.Quotient.mk_smul, ← hab]
    abel
  rw [Submodule.Quotient.mk_eq_zero] at hz
  have := (tet_word_angles_indep (-a) 1 (-b) (by
    convert hz using 1
    simp only [Rat.smul_def]; push_cast; ring)).2.1
  exact one_ne_zero this

/-- A ℚ-linear form on the angle classes that kills `tetDihedral` and `wordBeta` and not `wordAlpha`. -/
theorem exists_alpha_form : ∃ f : Module.Dual ℚ Angle, f (Submodule.Quotient.mk wordAlpha) = 1 ∧
    f (Submodule.Quotient.mk tetDihedral) = 0 ∧ f (Submodule.Quotient.mk wordBeta) = 0 := by
  obtain ⟨f, hf, hf0⟩ := Submodule.exists_dual_map_eq_bot_of_notMem alpha_not_mem_span inferInstance
  have hz : ∀ x ∈ ({(Submodule.Quotient.mk tetDihedral : Angle), Submodule.Quotient.mk wordBeta} : Set Angle),
      f x = 0 := by
    intro x hx
    have h3 := Submodule.mem_map_of_mem (f := f) (Submodule.subset_span (R := ℚ) hx)
    rw [hf0] at h3
    exact (Submodule.mem_bot ℚ).1 h3
  refine ⟨(f (Submodule.Quotient.mk wordAlpha))⁻¹ • f, ?_, ?_, ?_⟩
  · rw [LinearMap.smul_apply, smul_eq_mul, inv_mul_cancel₀ hf]
  · rw [LinearMap.smul_apply, hz _ (Set.mem_insert _ _), smul_zero]
  · rw [LinearMap.smul_apply, hz _ (Set.mem_insert_of_mem _ rfl), smul_zero]

/-- The fixed form of `exists_alpha_form`. -/
noncomputable def alphaForm : Module.Dual ℚ Angle := exists_alpha_form.choose

lemma alphaForm_alpha : alphaForm (Submodule.Quotient.mk wordAlpha) = 1 := exists_alpha_form.choose_spec.1
lemma alphaForm_tet : alphaForm (Submodule.Quotient.mk tetDihedral) = 0 := exists_alpha_form.choose_spec.2.1
lemma alphaForm_beta : alphaForm (Submodule.Quotient.mk wordBeta) = 0 := exists_alpha_form.choose_spec.2.2

/-- **The `wordAlpha` reading of a Dehn invariant**: the length factor of `arccos(1/√5)`. -/
noncomputable def alphaPart : DehnSpace →ₗ[ℚ] ℝ := lengthPart alphaForm

lemma alphaPart_tmul_alpha (L : ℝ) : alphaPart (L ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle)) = L := by
  simp [alphaPart, lengthPart_tmul, alphaForm_alpha]

lemma alphaPart_tmul_beta (L : ℝ) : alphaPart (L ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle)) = 0 := by
  simp [alphaPart, lengthPart_tmul, alphaForm_beta]

lemma alphaPart_edgeTerm_tet (L : ℝ) : alphaPart (edgeTerm L tetDihedral) = 0 := by
  simp [alphaPart, edgeTerm, lengthPart_tmul, alphaForm_tet]

lemma alphaPart_smul (t : ℝ) (x : DehnSpace) : alphaPart (t • x) = t * alphaPart x := lengthPart_smul _ t x

/-- The dodecahedron of the canon reads `−30 (2√5 − 2)`. -/
theorem alphaPart_dod : alphaPart (dehnSet dodSet) = -30 * (2 * √5 - 2) := by
  rw [dehnSet_dod_ab, map_add, alphaPart_tmul_alpha, alphaPart_tmul_beta, add_zero]

/-- The icosahedron of the canon reads `−120`. -/
theorem alphaPart_ico : alphaPart (dehnSet icoSet) = -120 := by
  rw [dehnSet_ico_ab, map_add, alphaPart_tmul_alpha, alphaPart_tmul_beta, add_zero]

theorem alphaPart_tetra : alphaPart (dehnSet tetraSet) = 0 := by
  rw [dehnSet_tetra_tet, alphaPart_edgeTerm_tet]

theorem alphaPart_oct : alphaPart (dehnSet octSet) = 0 := by
  rw [dehnSet_oct, alphaPart_edgeTerm_tet]

lemma two_sqrt5_sub_two_pos : 0 < 2 * √5 - 2 := by
  have : (1 : ℝ) < √5 := by
    rw [show (1 : ℝ) = √1 by simp]; exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  linarith

/-- The weight of a tile in the `wordAlpha` budget: `30 (2√5 − 2) a` for a dodecahedron at scale `a`, `120 a` for
an icosahedron at scale `a`, zero otherwise; its reading is minus its weight. -/
lemma tile_weight {Q : Set R3}
    (h : IsSimilarCopy dodSet Q ∨ IsSimilarCopy icoSet Q ∨ IsSimilarCopy tetraSet Q ∨ IsSimilarCopy octSet Q ∨
      dehnSet Q = 0) :
    ∃ c : ℝ, 0 ≤ c ∧ alphaPart (dehnSet Q) = -c ∧
      ((IsSimilarCopy dodSet Q ∨ IsSimilarCopy icoSet Q) → 0 < c) := by
  by_cases hd : IsSimilarCopy dodSet Q
  · obtain ⟨a, ha, e⟩ := dehnSet_similarCopy hd
    refine ⟨a * (30 * (2 * √5 - 2)), by have := two_sqrt5_sub_two_pos; positivity, ?_,
      fun _ => by have := two_sqrt5_sub_two_pos; positivity⟩
    rw [e, alphaPart_smul, alphaPart_dod]; ring
  by_cases hi : IsSimilarCopy icoSet Q
  · obtain ⟨a, ha, e⟩ := dehnSet_similarCopy hi
    refine ⟨a * 120, by positivity, ?_, fun _ => by positivity⟩
    rw [e, alphaPart_smul, alphaPart_ico]; ring
  refine ⟨0, le_rfl, ?_, fun h' => (h'.elim hd hi).elim⟩
  rcases h with h | h | h | h | h
  · exact (hd h).elim
  · exact (hi h).elim
  · obtain ⟨a, -, e⟩ := dehnSet_similarCopy h
    rw [e, alphaPart_smul, alphaPart_tetra]; ring
  · obtain ⟨a, -, e⟩ := dehnSet_similarCopy h
    rw [e, alphaPart_smul, alphaPart_oct]; ring
  · rw [h, map_zero]; ring

/-- **The bridge pieces are necessary, per repeating unit.** Finitely many tiles, each a similar copy of the
dodecahedron, the icosahedron, the tetrahedron or the octahedron (any sizes, any positions), or a piece of Dehn
invariant zero: if their Dehn invariants add up to zero (as those of one repeating unit of a periodic tiling do),
no tile is a dodecahedron or an icosahedron. -/
theorem unit_without_bridges {ι : Type*} (s : Finset ι) (P : ι → Set R3)
    (hP : ∀ i ∈ s, IsSimilarCopy dodSet (P i) ∨ IsSimilarCopy icoSet (P i) ∨ IsSimilarCopy tetraSet (P i) ∨
      IsSimilarCopy octSet (P i) ∨ dehnSet (P i) = 0)
    (hsum : ∑ i ∈ s, dehnSet (P i) = 0) :
    ∀ i ∈ s, ¬ IsSimilarCopy dodSet (P i) ∧ ¬ IsSimilarCopy icoSet (P i) := by
  classical
  choose c hc0 hcr hcpos using fun i (hi : i ∈ s) => tile_weight (hP i hi)
  set c' : ι → ℝ := fun i => if hi : i ∈ s then c i hi else 0 with hc'
  have hread : alphaPart (∑ i ∈ s, dehnSet (P i)) = -∑ i ∈ s, c' i := by
    rw [map_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl (fun i hi => ?_)
    simp [hc', hi, hcr i hi]
  rw [hsum, map_zero] at hread
  have hz : ∑ i ∈ s, c' i = 0 := by linarith
  have hnn : ∀ i ∈ s, 0 ≤ c' i := fun i hi => by simpa [hc', hi] using hc0 i hi
  have hall := (Finset.sum_eq_zero_iff_of_nonneg hnn).1 hz
  intro i hi
  have h0 : c i hi = 0 := by have := hall i hi; simpa [hc', hi] using this
  refine ⟨fun hd => ?_, fun hI => ?_⟩
  · exact absurd h0 (hcpos i hi (Or.inl hd)).ne'
  · exact absurd h0 (hcpos i hi (Or.inr hI)).ne'

open Classical in
/-- **The bridge budget.** In any finite family of tiles whose Dehn invariants add up to zero, the tiles that are
not similar copies of the dodecahedron or the icosahedron (the bridges, with the other Platonic solids and the
zero pieces among them) carry the `wordAlpha` reading `30 (2√5 − 2) Σ a_D + 120 Σ a_I`, the sum over the
dodecahedra and icosahedra at their scales: it is positive as soon as one of them is present. -/
theorem bridges_alphaPart {ι : Type*} (s : Finset ι) (P : ι → Set R3) (hsum : ∑ i ∈ s, dehnSet (P i) = 0)
    (j : ι) (hj : j ∈ s) (hDI : IsSimilarCopy dodSet (P j) ∨ IsSimilarCopy icoSet (P j)) :
    0 < alphaPart (∑ i ∈ s.filter (fun i => ¬ (IsSimilarCopy dodSet (P i) ∨ IsSimilarCopy icoSet (P i))),
      dehnSet (P i)) := by
  have hsplit := Finset.sum_filter_add_sum_filter_not s
    (fun i => IsSimilarCopy dodSet (P i) ∨ IsSimilarCopy icoSet (P i)) (fun i => dehnSet (P i))
  rw [hsum] at hsplit
  have hneg : alphaPart (∑ i ∈ s.filter (fun i => IsSimilarCopy dodSet (P i) ∨ IsSimilarCopy icoSet (P i)),
      dehnSet (P i)) < 0 := by
    rw [map_sum]
    have hjf : j ∈ s.filter (fun i => IsSimilarCopy dodSet (P i) ∨ IsSimilarCopy icoSet (P i)) :=
      Finset.mem_filter.2 ⟨hj, hDI⟩
    have key : ∀ i ∈ s.filter (fun i => IsSimilarCopy dodSet (P i) ∨ IsSimilarCopy icoSet (P i)),
        alphaPart (dehnSet (P i)) < 0 := by
      intro i hi
      have hi2 := (Finset.mem_filter.1 hi).2
      obtain ⟨c, -, hc, hpos⟩ := tile_weight (hi2.elim Or.inl (fun h => Or.inr (Or.inl h)))
      rw [hc]; linarith [hpos hi2]
    exact Finset.sum_neg key ⟨j, hjf⟩
  have := congrArg alphaPart hsplit
  rw [map_add, map_zero] at this
  linarith

/-! ### Controls -/

/-- Positive control: two tetrahedra and one octahedron of one edge (the octet's repeating unit) add up to zero,
so the hypothesis of `unit_without_bridges` is met by tetrahedra and octahedra alone. -/
theorem octet_control : dehnSet tetraSet + dehnSet tetraSet + (2 : ℝ) • dehnSet octSet = 0 := by
  rw [dehnSet_tetra_tet, dehnSet_oct, edgeTerm, edgeTerm, TensorProduct.smul_tmul', ← TensorProduct.add_tmul,
    ← TensorProduct.add_tmul]
  rw [show 12 * √2 + 12 * √2 + (2 : ℝ) • (-12 * √2) = 0 by rw [smul_eq_mul]; ring, TensorProduct.zero_tmul]

theorem cube_control : dehnSet (cubeSet 1) = 0 := dehnSet_cube 1 one_pos

/-- Negative control: the reading sees the dodecahedron. -/
theorem dod_alphaPart_ne_zero : alphaPart (dehnSet dodSet) ≠ 0 := by
  rw [alphaPart_dod]; have := two_sqrt5_sub_two_pos; intro h; nlinarith

end DehnTable
