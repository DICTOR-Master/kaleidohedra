module

public import KeyedStackings.CellFacts
public import KeyedStackings.MetalTheorem
public import KeyedStackings.IceTheorem
public import KeyedStackings.IceCounts1
public import KeyedStackings.IceCounts2

@[expose] public section

/-!
# Keyed cells force the stackings: ice and the close-packed metals (proved)

The definitions are those of `Challenge.lean`, copied verbatim into the library module `KeyedStackings.Statement`;
the proofs are in the library `KeyedStackings` (see README.md).
-/

namespace KeyedStackings

/-- **The cell data are consistent.** Every corner of every face of the six cells lies in the cell and on the
bisector plane of its face. -/
theorem cells_corners_on_faces : ∀ A ∈ [rd, trd, iceCC, iceHH, iceHC, iceCH], ∀ f ∈ A.faces, ∀ c ∈ f.corners,
    c.toE ∈ A.set ∧ 2 * gR f.nu.toE c.toE = gR f.nu.toE f.nu.toE := by
  exact cells_corners_on_faces'

/-- **Census (close-packed cells).** A motion carries the corners of face `g` of one cell onto the corners of face
`f` of another exactly when it is one of the listed placements. -/
theorem metal_census (A B : Cell) (hA : A = rd ∨ A = trd) (hB : B = rd ∨ B = trd) (f : Face) (hf : f ∈ A.faces)
    (g : Face) (hg : g ∈ B.faces) (R : Motion) :
    R '' g.cornerSet = f.cornerSet ↔ ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  exact metal_census' A B hA hB f hf g hg R

/-- **Counts (close-packed cells).** Placements of a cell on a cell (beyond the face), those that tilt the layers, and
those admitted by the key (edge pair + dot), for the four pairs RD on RD, TRD on RD, RD on TRD, TRD on TRD. -/
theorem metal_counts_rd_rd : ((allPlacements rd rd).length, ((allPlacements rd rd).filter tilted).length,
    (allAdmitted rd rd).length, ((allAdmitted rd rd).filter tilted).length) = (576, 432, 144, 0) := by
  exact metal_counts_rd_rd'

theorem metal_counts_rd_trd : ((allPlacements rd trd).length, ((allPlacements rd trd).filter tilted).length,
    (allAdmitted rd trd).length, ((allAdmitted rd trd).filter tilted).length) = (288, 216, 72, 0) := by
  exact metal_counts_rd_trd'

theorem metal_counts_trd_rd : ((allPlacements trd rd).length, ((allPlacements trd rd).filter tilted).length,
    (allAdmitted trd rd).length, ((allAdmitted trd rd).filter tilted).length) = (288, 216, 72, 0) := by
  exact metal_counts_trd_rd'

theorem metal_counts_trd_trd : ((allPlacements trd trd).length, ((allPlacements trd trd).filter tilted).length,
    (allAdmitted trd trd).length, ((allAdmitted trd trd).filter tilted).length) = (216, 72, 144, 0) := by
  exact metal_counts_trd_trd'

/-- **Contacts (close-packed cells).** In a keyed face-to-face packing by copies of the two cells, every face `f` of
every copy `i` is covered by a face `g` of another copy `j`, placed by an admitted placement: `M j = M i ∘ p`. -/
theorem metal_contact {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, ∀ x, M j x = M i (p.toFun x) := by
  exact metal_contact' τ M hτ hP i f hf

/-- **Keyed close-packed cells force the stackings.** In every keyed face-to-face packing by copies of the rhombic
and trapezo-rhombic dodecahedra (in particular in every keyed face-to-face tiling of space), there are a motion `Φ`
and a close-packed stacking `a` such that every copy is `Φ` of the cell of a site of `a` (the points at least as
close to the site as to every site within distance one), of the TRD exactly when its layer is h, and every site's
cell is exactly one copy. -/
theorem metal_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ k m n, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE ∧
        (τ i = trd ↔ letter a k = true)) ∧
      ∀ k m n, ∃! i, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE := by
  exact metal_tiling_is_stacking' τ M hτ hP i0

/-- **Census (ice cells).** A motion carries the corners of face `g` of one cell onto the corners of face `f` of
another exactly when it is one of the listed placements. -/
theorem ice_census (A B : Cell) (hA : A ∈ iceCells) (hB : B ∈ iceCells) (f : Face) (hf : f ∈ A.faces)
    (g : Face) (hg : g ∈ B.faces) (R : Motion) :
    R '' g.cornerSet = f.cornerSet ↔ ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  exact ice_census' A B hA hB f hf g hg R

/-- **Counts (ice cells).** Placements of a copy of one keyed oxygen cell on another (beyond the face), and those
admitted by the key, for the given pair of cells. -/
theorem ice_counts_cc_cc :
    ((allPlacements iceCC iceCC).length, (allAdmitted iceCC iceCC).length) = (480, 318) := by
  exact ice_counts_cc_cc'

theorem ice_counts_cc_hh :
    ((allPlacements iceCC iceHH).length, (allAdmitted iceCC iceHH).length) = (144, 0) := by
  exact ice_counts_cc_hh'

theorem ice_counts_cc_hc :
    ((allPlacements iceCC iceHC).length, (allAdmitted iceCC iceHC).length) = (216, 72) := by
  exact ice_counts_cc_hc'

theorem ice_counts_cc_ch :
    ((allPlacements iceCC iceCH).length, (allAdmitted iceCC iceCH).length) = (408, 228) := by
  exact ice_counts_cc_ch'

theorem ice_counts_hh_cc :
    ((allPlacements iceHH iceCC).length, (allAdmitted iceHH iceCC).length) = (144, 0) := by
  exact ice_counts_hh_cc'

theorem ice_counts_hh_hh :
    ((allPlacements iceHH iceHH).length, (allAdmitted iceHH iceHH).length) = (156, 66) := by
  exact ice_counts_hh_hh'

theorem ice_counts_hh_hc :
    ((allPlacements iceHH iceHC).length, (allAdmitted iceHH iceHC).length) = (150, 42) := by
  exact ice_counts_hh_hc'

theorem ice_counts_hh_ch :
    ((allPlacements iceHH iceCH).length, (allAdmitted iceHH iceCH).length) = (150, 6) := by
  exact ice_counts_hh_ch'

theorem ice_counts_hc_cc :
    ((allPlacements iceHC iceCC).length, (allAdmitted iceHC iceCC).length) = (216, 72) := by
  exact ice_counts_hc_cc'

theorem ice_counts_hc_hh :
    ((allPlacements iceHC iceHH).length, (allAdmitted iceHC iceHH).length) = (150, 42) := by
  exact ice_counts_hc_hh'

theorem ice_counts_hc_hc :
    ((allPlacements iceHC iceHC).length, (allAdmitted iceHC iceHC).length) = (168, 60) := by
  exact ice_counts_hc_hc'

theorem ice_counts_hc_ch :
    ((allPlacements iceHC iceCH).length, (allAdmitted iceHC iceCH).length) = (198, 72) := by
  exact ice_counts_hc_ch'

theorem ice_counts_ch_cc :
    ((allPlacements iceCH iceCC).length, (allAdmitted iceCH iceCC).length) = (408, 228) := by
  exact ice_counts_ch_cc'

theorem ice_counts_ch_hh :
    ((allPlacements iceCH iceHH).length, (allAdmitted iceCH iceHH).length) = (150, 6) := by
  exact ice_counts_ch_hh'

theorem ice_counts_ch_hc :
    ((allPlacements iceCH iceHC).length, (allAdmitted iceCH iceHC).length) = (198, 72) := by
  exact ice_counts_ch_hc'

theorem ice_counts_ch_ch :
    ((allPlacements iceCH iceCH).length, (allAdmitted iceCH iceCH).length) = (360, 180) := by
  exact ice_counts_ch_ch'

/-- **The eclipsed placements of ice.** The key admits 48 placements of an ice cell on the bare hexagons of the
ice cells; exactly 24 of them are excluded (some triangle face of the cell is such that every placement of any ice
cell on it overlaps the placed cell); the other 24 are the true contacts. -/
theorem ice_eclipsed : (bareHexagonFlags.length, (bareHexagonFlags.filter id).length) = (48, 24) := by
  exact ice_eclipsed'

/-- **Contacts (ice cells).** In a keyed face-to-face packing by copies of the four keyed oxygen cells, every face
`f` of every copy `i` is covered by a face `g` of another copy `j`, placed by an admitted placement. -/
theorem ice_contact {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, ∀ x, M j x = M i (p.toFun x) := by
  exact ice_contact' τ M hτ hP i f hf

/-- **Keyed ice cells force the ice stackings.** In every keyed face-to-face packing by copies of the four keyed
oxygen cells (in particular in every keyed face-to-face tiling of space), there are a motion `Φ` and a stacking `a`
such that every copy is `Φ` of the cell of an atom of the ice stacking `a` (the points at least as close to the
atom as to every atom within squared distance `25/24`), the cell of the atom's two letters, and every atom's cell is
exactly one copy. -/
theorem ice_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a j, letter a (if up then j + 1 else j - 1))) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE := by
  exact ice_tiling_is_stacking' τ M hτ hP i0

end KeyedStackings
