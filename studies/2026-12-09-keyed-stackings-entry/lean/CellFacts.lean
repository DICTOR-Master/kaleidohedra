module

public import KeyedStackings.Contact

@[expose] public section

/-!
# Sanity of the cell data, and the eclipsed placements of ice
-/

namespace KeyedStackings

/-- every corner of every face lies in the cell and on its face's bisector plane (integer form) -/
def cornersOK (A : Cell) : Bool := A.faces.all fun f => f.corners.all fun c =>
  (A.faces.all fun φ => decide (2 * φ.nu.g c ≤ φ.nu.g φ.nu)) && (2 * f.nu.g c == f.nu.g f.nu)

/-- **The cell data are consistent.** Every corner of every face of the six cells lies in the cell and on the
bisector plane of its face. -/
theorem cells_corners_on_faces' : ∀ A ∈ [rd, trd, iceCC, iceHH, iceHC, iceCH], ∀ f ∈ A.faces, ∀ c ∈ f.corners,
    c.toE ∈ A.set ∧ 2 * gR f.nu.toE c.toE = gR f.nu.toE f.nu.toE := by
  have h : ∀ A ∈ [rd, trd, iceCC, iceHH, iceHC, iceCH], cornersOK A = true := by decide +kernel
  intro A hA f hf c hc
  have := h A hA
  simp only [cornersOK, List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at this
  obtain ⟨h1, h2⟩ := this f hf c hc
  refine ⟨?_, ?_⟩
  · simp only [Cell.set, Set.mem_setOf_eq]
    intro φ hφ
    rw [gR_toE, gR_toE]
    have : ((2 * φ.nu.g c : ℤ) : ℝ) ≤ φ.nu.g φ.nu := by exact_mod_cast h1 φ hφ
    push_cast at this; linarith
  · rw [gR_toE, gR_toE]
    have : ((2 * f.nu.g c : ℤ) : ℝ) = f.nu.g f.nu := by exact_mod_cast h2
    push_cast at this; linarith

/-- **The eclipsed placements of ice.** The key admits 48 placements of an ice cell on the bare hexagons of the
ice cells; exactly 24 of them are excluded (some triangle face of the cell is such that every placement of any ice
cell on it overlaps the placed cell); the other 24 are the true contacts. -/
theorem ice_eclipsed' : (bareHexagonFlags.length, (bareHexagonFlags.filter id).length) = (48, 24) := by
  decide +kernel

end KeyedStackings
