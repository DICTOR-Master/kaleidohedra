module

public import KeyedStackings.MetalMain
public import KeyedStackings.MetalCheckRDRD
public import KeyedStackings.MetalCheckRDTRD
public import KeyedStackings.MetalCheckTRDRD
public import KeyedStackings.MetalCheckTRDTRD

@[expose] public section

/-!
# The close-packed cells: census, contacts, and the stackings forced
-/

namespace KeyedStackings

open Matrix

theorem metalChecks : MetalChecks := by
  intro A hA B hB
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hA hB
  rcases hA with rfl | rfl <;> rcases hB with rfl | rfl
  exacts [pairOK_rd_rd, pairOK_rd_trd, pairOK_trd_rd, pairOK_trd_trd]

theorem metal_faces_ok : ∀ b : Bool, ∀ g ∈ (cellOf b).faces, g.ok = true ∧ g.corners.Nodup := by decide

theorem cornerSet_eq (f : Face) : f.cornerSet = ((f.corners.map V3.toE).toFinset : Set E3) := by
  ext x; simp [Face.cornerSet, eq_comm]

theorem ncard_cornerSet (f : Face) (h : f.corners.Nodup) : f.cornerSet.ncard = f.corners.length := by
  rw [cornerSet_eq, Set.ncard_coe_finset, List.toFinset_card_of_nodup (h.map V3.toE_injective), List.length_map]

/-- every listed placement carries the corners of `g` onto those of `f` -/
theorem placementsBoth_sound (f g : Face) (hf : f.corners.Nodup) (hg : g.corners.Nodup) {p : RMotion}
    (hp : p ∈ placementsBoth f g) (hG : p.isG = true) : p.toMotion hG '' g.cornerSet = f.cornerSet := by
  unfold placementsBoth at hp
  split_ifs at hp with hlen
  · simp only [List.mem_filter, placesOn, Bool.and_eq_true, List.all_eq_true, List.any_eq_true] at hp
    obtain ⟨-, -, hmap⟩ := hp
    have hq := p.isG_q hG
    have hsub : p.toMotion hG '' g.cornerSet ⊆ f.cornerSet := by
      rintro _ ⟨_, ⟨h, hh, rfl⟩, rfl⟩
      obtain ⟨c, hc, hm⟩ := hmap h hh
      exact ⟨c, hc, by rw [RMotion.toMotion_apply, (RMotion.maps_iff _ hq _ _).mp hm]⟩
    refine Set.eq_of_subset_of_ncard_le hsub ?_ (by rw [cornerSet_eq]; exact Finset.finite_toSet _)
    rw [Set.ncard_image_of_injective _ (p.toMotion hG).injective, ncard_cornerSet _ hf, ncard_cornerSet _ hg, hlen]
  · simp at hp

/-- the listed placements are motions -/
theorem metal_placements_isG : ∀ b b' : Bool, ∀ f ∈ (cellOf b).faces, ∀ g ∈ (cellOf b').faces,
    ∀ p ∈ placementsBoth f g, p.isG = true := by
  intro b b' f hf g hg p hp
  have h := pairOK_spec (metalChecks (cellOf b) (by cases b <;> simp [cellOf]) (cellOf b')
    (by cases b' <;> simp [cellOf])) hf hg
  have := h.2.2.1 p hp
  simp only [placementOK, Bool.and_eq_true] at this
  exact this.1.1

theorem cell_cases {A : Cell} (h : A = rd ∨ A = trd) : ∃ b, A = cellOf b := by
  rcases h with rfl | rfl
  · exact ⟨false, rfl⟩
  · exact ⟨true, rfl⟩

/-- **Census (close-packed cells).** A motion carries the corners of face `g` of one cell onto the corners of face
`f` of another exactly when it is one of the listed placements. -/
theorem metal_census' (A B : Cell) (hA : A = rd ∨ A = trd) (hB : B = rd ∨ B = trd) (f : Face) (hf : f ∈ A.faces)
    (g : Face) (hg : g ∈ B.faces) (R : Motion) :
    R '' g.cornerSet = f.cornerSet ↔ ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  obtain ⟨b, rfl⟩ := cell_cases hA
  obtain ⟨b', rfl⟩ := cell_cases hB
  constructor
  · intro hR
    exact census R f g hR (metal_faces_ok b' g hg).1 (metal_faces_ok b f hf).2
  · rintro ⟨p, hp, hRp⟩
    have hG := metal_placements_isG b b' f hf g hg p hp
    rw [← placementsBoth_sound f g (metal_faces_ok b f hf).2 (metal_faces_ok b' g hg).2 hp hG]
    congr 1; funext x; rw [hRp, RMotion.toMotion_apply]

/-- **Counts (close-packed cells).** Placements of a cell on a cell (beyond the face), those that tilt the layers, and
those admitted by the key (edge pair + dot), for the four pairs RD on RD, TRD on RD, RD on TRD, TRD on TRD. -/
theorem metal_counts_rd_rd' : ((allPlacements rd rd).length, ((allPlacements rd rd).filter tilted).length,
    (allAdmitted rd rd).length, ((allAdmitted rd rd).filter tilted).length) = (576, 432, 144, 0) := by
  decide +kernel

theorem metal_counts_rd_trd' : ((allPlacements rd trd).length, ((allPlacements rd trd).filter tilted).length,
    (allAdmitted rd trd).length, ((allAdmitted rd trd).filter tilted).length) = (288, 216, 72, 0) := by
  decide +kernel

theorem metal_counts_trd_rd' : ((allPlacements trd rd).length, ((allPlacements trd rd).filter tilted).length,
    (allAdmitted trd rd).length, ((allAdmitted trd rd).filter tilted).length) = (288, 216, 72, 0) := by
  decide +kernel

theorem metal_counts_trd_trd' : ((allPlacements trd trd).length, ((allPlacements trd trd).filter tilted).length,
    (allAdmitted trd trd).length, ((allAdmitted trd trd).filter tilted).length) = (216, 72, 144, 0) := by
  decide +kernel

/-- **Contacts (close-packed cells).** In a keyed face-to-face packing by copies of the two cells, every face `f` of
every copy `i` is covered by a face `g` of another copy `j`, placed by an admitted placement: `M j = M i ∘ p`. -/
theorem metal_contact' {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, ∀ x, M j x = M i (p.toFun x) := by
  obtain ⟨j, hji, g, hg, p, hp, -, -, hM⟩ :=
    contact hP [rd, trd] (fun i => by rcases hτ i with h | h <;> simp [h]) metalExtra metalChecks i f hf
  exact ⟨j, hji, g, hg, p, hp, hM⟩

/-- **Keyed close-packed cells force the stackings.** In every keyed face-to-face packing by copies of the rhombic
and trapezo-rhombic dodecahedra (in particular in every keyed face-to-face tiling of space), there are a motion `Φ`
and a close-packed stacking `a` such that every copy is `Φ` of the cell of a site of `a` (the points at least as
close to the site as to every site within distance one), of the TRD exactly when its layer is h, and every site's
cell is exactly one copy. -/
theorem metal_tiling_is_stacking' {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ k m n, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE ∧
        (τ i = trd ↔ letter a k = true)) ∧
      ∀ k m n, ∃! i, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE :=
  metal_main hP hτ metalChecks i0

end KeyedStackings
