import CornerVariants.Check4
import DictoHeptahedra.Stars

/-!
# The body is 8/9 of the solid

The body of a set (the pieces of whole shell 0: in each cone the heptahedron keeping the apex, `body_eq_pieces`) has
`8/9` of the volume of the solid, for every set satisfying Corollary 2 (`body_volume`), so for the fifteen sets of Sections
3 and 4 (`body_fifteen`). From the coning and the volume of one piece: the cones cover the solid and meet only in their
faces (planes, volume zero), and each heptahedron has `8/9` of the volume of its tetrahedron (#126, Proposition 10(a):
`DictoHeptahedra.volume_cutTet`, vendored verbatim from #126's Lean in `DictoHeptahedra/Stars.lean`; the three corners cut
at a third are copies at scale `1/3`, each `1/27` of the cone).

With Claude (Anthropic).
-/

namespace CornerVariants

open MeasureTheory DictoHeptahedra

/-- The body: in each cone the heptahedron keeping the apex. -/
def body {ι : Type*} (A : R3) (X : ι → Fin 3 → R3) : Set R3 := ⋃ k, cutTet A (X k 0) (X k 1) (X k 2)

/-- The body is the set of pieces of whole shell 0 (the moved pieces with lattice vector 0). -/
theorem body_eq_pieces {ι : Type*} (A : R3) (X : ι → Fin 3 → R3) :
    body A X = ⋃ k, pieceSet A X ⟨k, true, (0, 0, 0)⟩ := by
  unfold body
  refine Set.iUnion_congr fun k => ?_
  ext x
  simp only [pieceSet, Piece.lat, cond_true, Set.mem_setOf_eq, cutTet_eq_half1, stp]
  simp [latv]

lemma tet_eq_tetra (A : R3) (X : Fin 3 → R3) : tet A X = tetra A (X 0) (X 1) (X 2) := by
  ext x; constructor
  · rintro ⟨s, hs, hsum, rfl⟩
    rw [Fin.sum_univ_three] at hsum
    exact ⟨s 0, s 1, s 2, hs 0, hs 1, hs 2, hsum, by simp [cpt, Fin.sum_univ_three, add_assoc]⟩
  · rintro ⟨a, b, c, ha, hb, hc, hs, rfl⟩
    refine ⟨![a, b, c], fun i => by fin_cases i <;> simpa, by simpa [Fin.sum_univ_three] using hs, ?_⟩
    simp [cpt, Fin.sum_univ_three, add_assoc]

lemma stdTet_compact : IsCompact stdTet := by
  refine (isCompact_Icc (a := (0 : Fin 3 → ℝ)) (b := 1)).of_isClosed_subset stdTet_closed (fun m hm => ?_)
  obtain ⟨h0, h1, h2, hs⟩ := hm
  refine ⟨fun i => ?_, fun i => ?_⟩ <;> fin_cases i <;> simp <;> linarith

lemma stdCut_compact : IsCompact stdCut := by
  refine stdTet_compact.of_isClosed_subset ?_ (fun m hm => hm.1)
  have : stdCut = stdTet ∩ ({m | m 0 ≤ 2 / 3} ∩ ({m | m 1 ≤ 2 / 3} ∩ {m | m 2 ≤ 2 / 3})) := by
    ext m; simp only [stdCut, Set.mem_setOf_eq, Set.mem_inter_iff]
  rw [this]
  exact stdTet_closed.inter ((isClosed_le (continuous_apply 0) continuous_const).inter
    ((isClosed_le (continuous_apply 1) continuous_const).inter (isClosed_le (continuous_apply 2) continuous_const)))

lemma image_compact {S : Set R3} (hS : IsCompact S) (O a b c : R3) :
    IsCompact ((fun y => O + y) '' (linA a b c '' S)) :=
  (hS.image (LinearMap.continuous_of_finiteDimensional _)).image (continuous_const.add continuous_id)

lemma tetra_meas (O X₁ X₂ X₃ : R3) : MeasurableSet (tetra O X₁ X₂ X₃) := by
  rw [tetra_eq_image]; exact (image_compact stdTet_compact _ _ _ _).isClosed.measurableSet

lemma cutTet_meas (O X₁ X₂ X₃ : R3) : MeasurableSet (cutTet O X₁ X₂ X₃) := by
  rw [cutTet_eq_image]; exact (image_compact stdCut_compact _ _ _ _).isClosed.measurableSet

lemma cutTet_sub_tetra (O X₁ X₂ X₃ : R3) : cutTet O X₁ X₂ X₃ ⊆ tetra O X₁ X₂ X₃ := by
  rw [tetra_eq_cut_union]
  exact Set.subset_union_left.trans (Set.subset_union_left.trans Set.subset_union_left)

/-- A face of a cone through its apex: volume zero. -/
lemma face_null (A a b c : R3) (i : Fin 3) :
    volume ((fun y => A + y) '' (linA a b c '' {m : Fin 3 → ℝ | m i = 0})) = 0 := by
  rw [Set.image_add_left, measure_preimage_add, Measure.addHaar_image_linearMap]
  exact mul_eq_zero_of_right _ (Measure.pi_hyperplane _ i _)

/-- Two cones with disjoint interiors meet in a set of volume zero. -/
lemma tet_inter_null {ι : Type*} {A : R3} {X : ι → Fin 3 → R3}
    (hD : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k') {k k' : ι} (hne : k ≠ k') :
    volume (tet A (X k) ∩ tet A (X k')) = 0 := by
  let Zf : ι → Set R3 := fun j => ⋃ i : Fin 3,
    (fun y => A + y) '' (linA (X j 0 - A) (X j 1 - A) (X j 2 - A) '' {m : Fin 3 → ℝ | m i = 0})
  have hZ : ∀ j, volume (Zf j) = 0 := fun j => measure_iUnion_null fun i => face_null _ _ _ _ i
  have key : ∀ j x, x ∈ tet A (X j) → x ∈ scone A (X j) ∨ x ∈ Zf j := by
    rintro j x ⟨s, hs, -, rfl⟩
    by_cases h : ∀ i, 0 < s i
    · exact Or.inl ⟨s, h, rfl⟩
    · push Not at h
      obtain ⟨i, hi⟩ := h
      refine Or.inr (Set.mem_iUnion.2 ⟨i, ⟨linA (X j 0 - A) (X j 1 - A) (X j 2 - A) s,
        ⟨s, le_antisymm hi (hs i), rfl⟩, ?_⟩⟩)
      simp [cpt, linA, Fin.sum_univ_three, add_assoc]
  refine measure_mono_null (t := Zf k ∪ Zf k') ?_ (measure_union_null (hZ k) (hZ k'))
  rintro x ⟨hx, hx'⟩
  rcases key k x hx with h1 | h1
  · rcases key k' x hx' with h2 | h2
    · exact absurd (hD k k' x h1 h2) hne
    · exact Or.inr h2
  · exact Or.inl h1

/-- **The body is 8/9 of the solid**, for every set satisfying Corollary 2 (finitely many cones). -/
theorem body_volume {ι : Type*} [Fintype ι] {P : Set R3} {A : R3} {X : ι → Fin 3 → R3} (h : Cor2 P A X) :
    9 * volume (body A X) = 8 * volume P := by
  obtain ⟨hU, hD, -⟩ := h
  have hT : ∀ k, tet A (X k) = tetra A (X k 0) (X k 1) (X k 2) := fun k => tet_eq_tetra A (X k)
  have hdis : Pairwise (Function.onFun (AEDisjoint volume) fun k => tetra A (X k 0) (X k 1) (X k 2)) := by
    intro k k' hne
    show volume (tetra A (X k 0) (X k 1) (X k 2) ∩ tetra A (X k' 0) (X k' 1) (X k' 2)) = 0
    rw [← hT, ← hT]; exact tet_inter_null hD hne
  have hdis' : Pairwise (Function.onFun (AEDisjoint volume) fun k => cutTet A (X k 0) (X k 1) (X k 2)) := fun k k' hne =>
    (hdis hne).mono (cutTet_sub_tetra _ _ _ _) (cutTet_sub_tetra _ _ _ _)
  have hP : volume P = ∑ k, volume (tetra A (X k 0) (X k 1) (X k 2)) := by
    rw [hU]
    simp only [hT]
    rw [measure_iUnion₀ hdis fun k => (tetra_meas _ _ _ _).nullMeasurableSet, tsum_fintype]
  have hB : volume (body A X) = ∑ k, volume (cutTet A (X k 0) (X k 1) (X k 2)) := by
    rw [body, measure_iUnion₀ hdis' fun k => (cutTet_meas _ _ _ _).nullMeasurableSet, tsum_fintype]
  rw [hB, hP, Finset.mul_sum, Finset.mul_sum]
  exact Finset.sum_congr rfl fun k _ => volume_cutTet _ _ _ _

/-- **The body is 8/9 of the solid for the fifteen sets** of Sections 3 and 4 (corner, edge midpoint, face centre of
T, C, O, D, I). -/
theorem body_fifteen :
    9 * volume (body (SolidT.Pt 0) (triX SolidT.Z SolidT.Pt SolidT.fv 0)) = 8 * volume (solid SolidT.N SolidT.H) ∧
    9 * volume (body (SolidT.Pt 8) (triX SolidT.Z SolidT.Pt SolidT.fv 8)) = 8 * volume (solid SolidT.N SolidT.H) ∧
    9 * volume (body (SolidT.Pt 4) (triX SolidT.Z SolidT.Pt SolidT.fv 4)) = 8 * volume (solid SolidT.N SolidT.H) ∧
    9 * volume (body (SolidC.Pt 0) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0)) = 8 * volume (solid SolidC.N SolidC.H) ∧
    9 * volume (body (SolidC.Pt 14) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14)) = 8 * volume (solid SolidC.N SolidC.H) ∧
    9 * volume (body (SolidC.Pt 8) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8)) = 8 * volume (solid SolidC.N SolidC.H) ∧
    9 * volume (body (SolidO.Pt 0) (triX SolidO.Z SolidO.Pt SolidO.fv 0)) = 8 * volume (solid SolidO.N SolidO.H) ∧
    9 * volume (body (SolidO.Pt 14) (triX SolidO.Z SolidO.Pt SolidO.fv 14)) = 8 * volume (solid SolidO.N SolidO.H) ∧
    9 * volume (body (SolidO.Pt 6) (triX SolidO.Z SolidO.Pt SolidO.fv 6)) = 8 * volume (solid SolidO.N SolidO.H) ∧
    9 * volume (body (SolidD.Pt 0) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0)) = 8 * volume (solid SolidD.N SolidD.H) ∧
    9 * volume (body (SolidD.Pt 32) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32)) = 8 * volume (solid SolidD.N SolidD.H) ∧
    9 * volume (body (SolidD.Pt 20) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20)) = 8 * volume (solid SolidD.N SolidD.H) ∧
    9 * volume (body (SolidI.Pt 0) (triX SolidI.Z SolidI.Pt SolidI.fv 0)) = 8 * volume (solid SolidI.N SolidI.H) ∧
    9 * volume (body (SolidI.Pt 32) (triX SolidI.Z SolidI.Pt SolidI.fv 32)) = 8 * volume (solid SolidI.N SolidI.H) ∧
    9 * volume (body (SolidI.Pt 12) (triX SolidI.Z SolidI.Pt SolidI.fv 12)) = 8 * volume (solid SolidI.N SolidI.H) :=
  ⟨body_volume SolidT.corner_set, body_volume SolidT.edge_set, body_volume SolidT.face_set,
   body_volume SolidC.corner_set, body_volume SolidC.edge_set, body_volume SolidC.face_set,
   body_volume SolidO.corner_set, body_volume SolidO.edge_set, body_volume SolidO.face_set,
   body_volume SolidD.corner_set, body_volume SolidD.edge_set, body_volume SolidD.face_set,
   body_volume SolidI.corner_set, body_volume SolidI.edge_set, body_volume SolidI.face_set⟩

end CornerVariants
