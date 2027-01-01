import DodAngles.XSmall

/-! Negative control: every `example` below must be REJECTED (the file must fail to compile).
(1) the limit is not `216 + 107/π²`;
(2) the power bound is not proved with the exponent `3/2` itself;
(3) the edge test does not hold for all pairs of different cones: the 48 pairs of `opp_count` need `opp`;
(4) Lemma A is false with `m` for `⌊√m⌋` (here `τ(p²) = 3`, `s = 1680`, `p = 41`). -/

open Filter Topology DodAngles

example : Tendsto (fun n : ℕ => ((HeptaShells.angleCount HeptaShells.dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2)
    atTop (𝓝 (216 + 107 / Real.pi ^ 2)) := dodecahedron_limit

example : ∃ C : ℝ, ∀ n : ℕ, 1 ≤ n → (X n : ℝ) ≤ C * (n : ℝ) ^ (3 / 2 + 0 : ℝ) := X_pow (by norm_num)

example : CTL.all (fun T => CTL.all (fun W => decide (T = W) || !opp T W || okQ T W)) = true := by decide +kernel

example : ((Finset.range 1681).filter (fun v : ℕ => (1681 : ℤ) ∣ 1 * (v : ℤ) ^ 2 + 0 * v + 0)).card ≤
    3 * (1 * 1680 / 1681 + 1) := by decide +kernel
