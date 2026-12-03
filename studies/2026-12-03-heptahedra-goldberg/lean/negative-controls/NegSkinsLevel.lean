-- NEGATIVE CONTROL (must FAIL to compile): the sections of skin d taken by the plane s₀ + s₁ + s₂ = d + 2 instead of d + 1.
-- Expected: errors in both cases (the up and the down triangles are the sections by d + 1 only).
import DictoHeptahedra.Skins

open DictoHeptahedraProof

theorem neg_section_eq (d : ℕ) {X : Tile} (hX : inSkin d X) : solid X ∩ level ((d : ℝ) + 2) = sect X := by
  rcases X with n | m
  · have h : (isum n : ℝ) = d := by exact_mod_cast hX.2
    have := piece_section n; rw [h] at this; exact this
  · have h : (isum m : ℝ) + 1 = d := by exact_mod_cast hX.2
    have := window_section m
    rw [show (isum m : ℝ) + 2 = d + 1 by linarith] at this; exact this
