module

public import GoldbergRevisited.Hepta7III
public import GoldbergRevisited.Hepta7IV

@[expose] public section

/-!
# Goldberg's 7-III-s and 7-III-s-0 (halves of the prism on a symmetric type-3 pentagon): every one fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-III-s ("1/2 of the pentagonal prism on a
symmetric pentagon of Type 3") and 7-III-s-0 (the same, "eliminate one edge").

The symmetric type-3 pentagons are `e = 1/2` in the normal form of `Hepta7III` (`BC = DE = 1/2`, `CD = 1`; mirror `x = 0`
through `A` and the midpoint of `CD`). The right prism then has the 2-fold axis `x = 0`, `z = h/2`; every plane through it
cuts the prism into two halves exchanged by the half-turn, so each half fills space (`fillsSpace_half`).
* `goldberg7IIIs_fillsSpace`: the half below `z - h/2 = m x`, for every slope `m` (7 faces, 15 edges in general).
* 7-III-s-0 is the case where the plane passes through two corners (slopes `m = ± 2h/3`, through `B` and `E`, or
  `m = ± h`, through `C` and `D`: 7 faces, 14 edges; count in the study, scripts of 12 Dec), so it is covered.
-/

namespace GoldbergRevisited

open Set MeasureTheory

section TypeThreeHalf

variable {h : ℝ}

set_option hygiene false in
macro "pick_t3" : tactic => `(tactic| (
  simp only [t3Pts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp <;> ring1)))

variable (h) in
/-- the half-turn about the line `x = 0`, `z = h/2` -/
noncomputable def t3sig : Space ≃ᵃⁱ[ℝ] Space := isoR halfTurnY halfTurnY_ortho !₂[0, 0, h]

theorem t3sig_apply (z : Space) : t3sig h z = !₂[-z 0, z 1, h - z 2] := by
  ext i; fin_cases i <;> simp [t3sig, isoR_coord, halfTurnY] <;> ring

theorem t3sig_t3sig (z : Space) : t3sig h (t3sig h z) = z := by
  rw [t3sig_apply, t3sig_apply]; ext i; fin_cases i <;> simp

theorem t3sig_sub : t3sig h '' t3 (1 / 2) h ⊆ t3 (1 / 2) h := by
  rw [t3, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [t3Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [t3sig_apply] <;> pick_t3

/-- **every plane through the 2-fold axis halves the symmetric type-3 prism into space-fillers** -/
theorem t3Half_fillsSpace (hh : 0 < h) {n₀ n₂ d : ℝ} (hn : ¬ (n₀ = 0 ∧ n₂ = 0)) (hd : 2 * d = n₂ * h) :
    FillsSpace (t3 (1 / 2) h ∩ {z | inner ℝ (!₂[n₀, 0, n₂] : Space) z ≤ d}) := by
  refine fillsSpace_half (goldberg7III_fillsSpace (by norm_num) (by norm_num) hh) (isCompact_t3 _ _) (convex_t3 _ _)
    (t3sig h) (image_eq_of_invol t3sig_t3sig t3sig_sub) t3sig_t3sig ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; rw [t3sig_apply]; simp [inner3]; linear_combination (-1 : ℝ) * hd

variable (h) in
/-- **Goldberg's 7-III-s** (and, at `m = ± 2h/3` or `m = ± h`, 7-III-s-0): the half of the symmetric prism (`e = 1/2`)
below the plane `z - h/2 = m x` through its 2-fold axis -/
def goldberg7IIIs (m : ℝ) : Set Space :=
  t3 (1 / 2) h ∩ {z | inner ℝ (!₂[-m, 0, 1] : Space) z ≤ h / 2}

theorem goldberg7IIIs_fillsSpace (hh : 0 < h) (m : ℝ) : FillsSpace (goldberg7IIIs h m) :=
  t3Half_fillsSpace hh (fun h => one_ne_zero h.2) (by ring)

end TypeThreeHalf

end GoldbergRevisited
