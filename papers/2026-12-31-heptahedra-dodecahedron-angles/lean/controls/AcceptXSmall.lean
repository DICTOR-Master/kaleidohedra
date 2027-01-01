import DodAngles.XSmall

/-! Positive twin of the negative control `RejectXSmall.lean`: every `example` below must be ACCEPTED. -/

open Filter Topology DodAngles

example : Tendsto (fun n : ℕ => ((HeptaShells.angleCount HeptaShells.dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2)
    atTop (𝓝 (216 + 108 / Real.pi ^ 2)) := dodecahedron_limit

example : ∃ C : ℝ, ∀ n : ℕ, 1 ≤ n → (X n : ℝ) ≤ C * (n : ℝ) ^ (3 / 2 + 1 / 100 : ℝ) := X_pow (by norm_num)

-- Lemma A at `m = 16`, `v² ≡ 0`, `v ≤ 16`: five solutions, with `⌊√m⌋`.
example : ((Finset.range 17).filter (fun v : ℕ => (16 : ℤ) ∣ 1 * (v : ℤ) ^ 2 + 0 * v + 0)).card = 5 := by decide +kernel

-- Each cone fails the edge test with exactly one other cone.
example : CTL.all (fun T => (CTL.filter (fun W => opp T W && !okQ T W)).length == 1) = true := by decide +kernel
