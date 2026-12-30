/-
Controls for the counting step (`Debrunner.Counting`).

* must fail, `control_overlap_fails`: without disjoint interiors, `k` sets of volume `v` inside `B` need not give
  `k · v ≤ vol B` (two copies of one ball);
* positive twin, `control_disjoint_holds`: two disjoint unit balls do give `2 · v ≤ vol(union)`.

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Counting

@[expose] public section

open Set MeasureTheory Measure Metric
open scoped ENNReal

namespace Debrunner

/-- **Must fail**: dropping disjointness, the volume count `2 · v ≤ vol B` is false for two copies of the unit
ball inside the unit ball. -/
theorem control_overlap_fails :
    ¬ ∀ (T : Fin 2 → Set Space) (B : Set Space), (∀ i, volume (T i) = volume (T 0)) →
      (∀ i, T i ⊆ B) → 2 * volume (T 0) ≤ volume B := by
  intro hall
  have h := hall (fun _ => closedBall 0 1) (closedBall 0 1) (fun _ => rfl) (fun _ => subset_rfl)
  set v := volume (closedBall (0 : Space) 1)
  have hv0 : v ≠ 0 := (measure_closedBall_pos volume 0 one_pos).ne'
  have hvt : v ≠ ∞ := measure_closedBall_lt_top.ne
  have h2 : v + v ≤ v + 0 := by simpa [two_mul] using h
  exact hv0 (le_antisymm ((ENNReal.add_le_add_iff_left hvt).1 h2) zero_le)

/-- **Positive twin**: two disjoint unit balls (centres `3` apart) give `2 · v ≤ vol(union)`. -/
theorem control_disjoint_holds :
    2 * volume (closedBall (0 : Space) 1) ≤
      volume (closedBall (0 : Space) 1 ∪ closedBall (EuclideanSpace.single 0 3) 1) := by
  have hd : Disjoint (closedBall (0 : Space) 1) (closedBall (EuclideanSpace.single 0 3) 1) := by
    apply closedBall_disjoint_closedBall
    rw [dist_comm, dist_zero_right]
    simp
    norm_num
  rw [measure_union hd measurableSet_closedBall, addHaar_closedBall_center volume
    (EuclideanSpace.single 0 3 : Space), two_mul]

end Debrunner
