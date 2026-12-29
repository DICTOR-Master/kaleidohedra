import Gaps36FaceRat
/-!
# Lean gaps Parts III-VI (29 Dec 2026): a rational hull cut by a rational half-space, by one kernel check

`ratHull_cut`: the hull of the rational corners `V`, cut by `n · z ≤ d`, is the hull of the rational corners `U`. The
certificate: each corner of `U` on a segment of two corners of `V` (`src`) and on the kept side; each kept corner of `V` a
corner of `U` (`kp`); each crossing point of a segment of `V` a convex combination of at most three corners of `U` (`cw`).
Every hypothesis is a decidable statement about rational numbers (`decide +kernel`). It is `hull_cut` (Part IV, from
`convexHull_inter_halfSpace`) with the arithmetic done in `ℚ`.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

theorem lin3_toSp (n v : Q3) : lin3 (toSp n) (toSp v) = (dotQ n v : ℝ) := by
  rw [lin3_apply]; simp only [toSp_apply, dotQ]; push_cast; ring

theorem toSp_vec (a b c : ℚ) : toSp ![a, b, c] = !₂[(a : ℝ), (b : ℝ), (c : ℝ)] := by
  ext i; fin_cases i <;> simp [toSp]

/-- **a rational hull cut by a half-space** -/
theorem ratHull_cut {n m : ℕ} (V : Fin n → Q3) (U : Fin m → Q3) (nr : Q3) (d : ℚ)
    (src : Fin m → Fin n × Fin n × ℚ) (kp : Fin n → Fin m) (cw : Fin n → Fin n → Fin m × Fin m × Fin m × ℚ × ℚ)
    (hsrc : ∀ k, 0 ≤ (src k).2.2 ∧ (src k).2.2 ≤ 1 ∧ dotQ nr (U k) ≤ d ∧
      ∀ c, U k c = (1 - (src k).2.2) * V (src k).1 c + (src k).2.2 * V (src k).2.1 c)
    (hkeep : ∀ i, dotQ nr (V i) ≤ d → V i = U (kp i))
    (hcross : ∀ i j, dotQ nr (V i) ≤ d → d < dotQ nr (V j) →
      0 ≤ (cw i j).2.2.2.1 ∧ 0 ≤ (cw i j).2.2.2.2 ∧ 0 ≤ 1 - (cw i j).2.2.2.1 - (cw i j).2.2.2.2 ∧
      ∀ c, (1 - (d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i))) * V i c +
          (d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i)) * V j c =
        (cw i j).2.2.2.1 * U (cw i j).1 c + (cw i j).2.2.2.2 * U (cw i j).2.1 c +
          (1 - (cw i j).2.2.2.1 - (cw i j).2.2.2.2) * U (cw i j).2.2.1 c) :
    ratHull V ∩ {z | inner ℝ (toSp nr) z ≤ (d : ℝ)} = ratHull U := by
  unfold ratHull
  refine hull_cut_le (fun i => toSp (V i)) (fun k => toSp (U k)) _ _
    (hull_cut (fun i => toSp (V i)) (fun k => toSp (U k)) (toSp nr) (d : ℝ) (fun i => decide (dotQ nr (V i) ≤ d))
      ?_ ?_ ?_ ?_ ?_)
  · intro i hi
    rw [lin3_toSp]; exact_mod_cast of_decide_eq_true hi
  · intro i hi
    rw [lin3_toSp]
    have h := of_decide_eq_false hi
    push Not at h
    exact_mod_cast h
  · intro k
    obtain ⟨h0, h1, hd, hc⟩ := hsrc k
    refine ⟨mem_hull_two (fun i => toSp (V i)) (src k).1 (src k).2.1 (((src k).2.2 : ℚ) : ℝ) (by exact_mod_cast h0) (by exact_mod_cast h1) ?_, ?_⟩
    · ext c
      simp only [toSp_apply, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
      rw [hc c]; push_cast; ring
    · rw [lin3_toSp]; exact_mod_cast hd
  · intro i hi
    have h := hkeep i (of_decide_eq_true hi)
    show toSp (V i) ∈ _
    rw [h]; exact subset_convexHull ℝ _ ⟨kp i, rfl⟩
  · intro i j hi hj
    have hi' := of_decide_eq_true hi
    have hj' : d < dotQ nr (V j) := by
      have h := of_decide_eq_false hj
      push Not at h
      exact h
    obtain ⟨h1, h2, h3, hc⟩ := hcross i j hi' hj'
    have hne : dotQ nr (V j) - dotQ nr (V i) ≠ 0 := by
      have : 0 < dotQ nr (V j) - dotQ nr (V i) := by linarith
      exact this.ne'
    refine cross_mem (fun i => toSp (V i)) (fun k => toSp (U k)) (toSp nr) (d : ℝ) i j (cw i j).1 (cw i j).2.1 (cw i j).2.2.1 (((cw i j).2.2.2.1 : ℚ) : ℝ)
      (((cw i j).2.2.2.2 : ℚ) : ℝ) ((1 - (cw i j).2.2.2.1 - (cw i j).2.2.2.2 : ℚ) : ℝ)
      (((d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i)) : ℚ) : ℝ)
      (by exact_mod_cast h1) (by exact_mod_cast h2) (by exact_mod_cast h3) (by push_cast; ring) ?_ ?_ ?_
    · rw [lin3_toSp, lin3_toSp]; exact_mod_cast hne
    · rw [lin3_toSp, lin3_toSp]
      have : (d - dotQ nr (V i)) / (dotQ nr (V j) - dotQ nr (V i)) * (dotQ nr (V j) - dotQ nr (V i)) = d - dotQ nr (V i) :=
        div_mul_cancel₀ _ hne
      exact_mod_cast this
    · ext c
      simp only [toSp_apply, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
      exact_mod_cast hc c

end GoldbergRevisited
