module

public import KeyedStackings.IceTheoremAux
public import KeyedStackings.MetalTheorem
public import KeyedStackings.IceCheckCCCC
public import KeyedStackings.IceCheckCCHH
public import KeyedStackings.IceCheckCCHC
public import KeyedStackings.IceCheckCCCH
public import KeyedStackings.IceCheckHHCC
public import KeyedStackings.IceCheckHHHH
public import KeyedStackings.IceCheckHHHC
public import KeyedStackings.IceCheckHHCH
public import KeyedStackings.IceCheckHCCC
public import KeyedStackings.IceCheckHCHH
public import KeyedStackings.IceCheckHCHC
public import KeyedStackings.IceCheckHCCH
public import KeyedStackings.IceCheckCHCC
public import KeyedStackings.IceCheckCHHH
public import KeyedStackings.IceCheckCHHC
public import KeyedStackings.IceCheckCHCH

@[expose] public section

/-!
# The ice cells: census, contacts, and the ice stackings forced
-/

namespace KeyedStackings

theorem iceChecks : IceChecks := by
  intro A hA B hB
  rcases iceCells_cases hA with rfl | rfl | rfl | rfl <;> rcases iceCells_cases hB with rfl | rfl | rfl | rfl
  exacts [pairOK_iceCC_iceCC, pairOK_iceCC_iceHH, pairOK_iceCC_iceHC, pairOK_iceCC_iceCH,
    pairOK_iceHH_iceCC, pairOK_iceHH_iceHH, pairOK_iceHH_iceHC, pairOK_iceHH_iceCH,
    pairOK_iceHC_iceCC, pairOK_iceHC_iceHH, pairOK_iceHC_iceHC, pairOK_iceHC_iceCH,
    pairOK_iceCH_iceCC, pairOK_iceCH_iceHH, pairOK_iceCH_iceHC, pairOK_iceCH_iceCH]

theorem ice_faces_ok : ∀ A ∈ iceCells, ∀ g ∈ A.faces, g.ok = true ∧ g.corners.Nodup := by decide

/-- **Census (ice cells).** A motion carries the corners of face `g` of one cell onto the corners of face `f` of
another exactly when it is one of the listed placements. -/
theorem ice_census' (A B : Cell) (hA : A ∈ iceCells) (hB : B ∈ iceCells) (f : Face) (hf : f ∈ A.faces)
    (g : Face) (hg : g ∈ B.faces) (R : Motion) :
    R '' g.cornerSet = f.cornerSet ↔ ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  constructor
  · intro hR
    exact census R f g hR (ice_faces_ok B hB g hg).1 (ice_faces_ok A hA f hf).2
  · rintro ⟨p, hp, hRp⟩
    have hG : p.isG = true := by
      have := (pairOK_spec (iceChecks A hA B hB) hf hg).2.2.1 p hp
      simp only [placementOK, Bool.and_eq_true] at this
      exact this.1.1
    rw [← placementsBoth_sound f g (ice_faces_ok A hA f hf).2 (ice_faces_ok B hB g hg).2 hp hG]
    congr 1; funext x; rw [hRp, RMotion.toMotion_apply]

/-- **Contacts (ice cells).** In a keyed face-to-face packing by copies of the four keyed oxygen cells, every face
`f` of every copy `i` is covered by a face `g` of another copy `j`, placed by an admitted placement. -/
theorem ice_contact' {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, ∀ x, M j x = M i (p.toFun x) := by
  obtain ⟨j, hji, g, hg, p, hp, -, -, hM⟩ := contact hP iceCells hτ iceExtra iceChecks i f hf
  exact ⟨j, hji, g, hg, p, hp, hM⟩

/-- **Keyed ice cells force the ice stackings.** In every keyed face-to-face packing by copies of the four keyed
oxygen cells (in particular in every keyed face-to-face tiling of space), there are a motion `Φ` and a stacking `a`
such that every copy is `Φ` of the cell of an atom of the ice stacking `a` (the points at least as close to the
atom as to every atom within squared distance `25/24`), the cell of the atom's two letters, and every atom's cell is
exactly one copy. -/
theorem ice_tiling_is_stacking' {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a j, letter a (if up then j + 1 else j - 1))) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE :=
  ice_main hP hτ iceChecks i0

end KeyedStackings
