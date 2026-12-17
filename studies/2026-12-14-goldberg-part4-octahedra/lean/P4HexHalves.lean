module

public import GoldbergRevisited.HeptaHex
public import GoldbergRevisited.P4Bipyramid

@[expose] public section

/-!
# Goldberg's 8-IV (central halves of the symmetric hexagonal prism) fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335, Section 2: 8-IV, the ungulated hexagonal
prism, "one-half of a symmetric hexagonal prism cut by a plane through its center which cuts the opposite bases".

Part III's prism `hexQ w b c L dx` (`HeptaHex.lean`) over the hexagon `(0, ±(b + c))`, `(±w, ±b)`, lateral vector `(dx, 0, L)`,
fills space. The point reflection in its centre `(dx/2, 0, L/2)` maps it onto itself and exchanges the two sides of every plane
through the centre, so every such half fills space (`fillsSpace_half`). Goldberg's 8-IV is the member whose plane cuts both
bases and the lateral faces as he draws it (F8, 18 edges, 2222-(12), checked exactly in the Part IV study, `exact_iv.py`); other
central planes give the heptahedra and the truncated prisms listed there. The theorem holds for every central plane.
-/

namespace GoldbergRevisited

open Set MeasureTheory

variable {w b c L dx : ℝ}

/-- the point reflection in the centre of the prism -/
noncomputable def p4sigC (L dx : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR p4negM p4negM_ortho (dL L dx)

theorem p4sigC_sigC (z : Space) : p4sigC L dx (p4sigC L dx z) = z := by
  ext i; fin_cases i <;> simp [p4sigC, isoR_coord, p4negM, dL]

theorem p4sigC_pt (p q r : ℝ) : p4sigC L dx !₂[p, q, r] = !₂[dx - p, -q, L - r] := by
  ext i; fin_cases i <;> simp [p4sigC, isoR_coord, p4negM, dL] <;> ring

theorem p4sigC_hexQ_sub : p4sigC L dx '' hexQ w b c L dx ⊆ hexQ w b c L dx := by
  rw [hexQ, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [hexPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rw [p4sigC_pt] <;> simp only [hexPts] <;> pick_pt

/-- **Goldberg's 8-IV and the other central halves**: the half of the symmetric hexagonal prism by the plane through its
centre with normal `(n₀, n₁, n₂)` (`2d = n₀ dx + n₂ L`) -/
def goldberg8IV (w b c L dx n₀ n₁ n₂ d : ℝ) : Set Space :=
  hexQ w b c L dx ∩ {z | inner ℝ (!₂[n₀, n₁, n₂] : Space) z ≤ d}

/-- **every central half of the symmetric hexagonal prism fills space** (8-IV among them) -/
theorem goldberg8IV_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) {n₀ n₁ n₂ d : ℝ}
    (hn : ¬ (n₀ = 0 ∧ n₁ = 0 ∧ n₂ = 0)) (hd : 2 * d = n₀ * dx + n₂ * L) :
    FillsSpace (goldberg8IV w b c L dx n₀ n₁ n₂ d) := by
  refine fillsSpace_half (hexQ_fillsSpace dx hw hb hc hL) (isCompact_hexQ _ _ _ _ _) (convex_hexQ _ _ _ _ _)
    (p4sigC L dx) (image_eq_of_invol p4sigC_sigC p4sigC_hexQ_sub) p4sigC_sigC ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0,
      by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, p4sigC, isoR_coord, p4negM, dL]; linear_combination (-1 : ℝ) * hd

end GoldbergRevisited
