module

public import HeptaFormula.NodeCond

@[expose] public section

/-!
# Proposition 2 of the paper: when a ray is present at whole shell `n`

Let `t = (a, b, c) ≠ 0` be a primitive triple (`gcd(a, gcd(b, c)) = 1`) with level `s = a + b + c`. For `n ≥ 1`, some
positive multiple of `t` is a coefficient triple of whole shell `n` (`HeptaAngles.wcoef n`, the corners of the pieces of
whole shell `n` in one cone, `wcoef_iff`) exactly when `s ∣ n`, or `s ∣ n + 1`, or all entries are positive and
`s ∣ n + 2`, or `t` has exactly one odd entry and a positive even entry (`odd1`) and `s ∣ 2n + 1` or `s ∣ 2n + 3`
(`presence`).

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula

namespace DodAngles

lemma mod2_even {k : ℕ} (hk : k % 2 = 0) (x : ℕ) : (k * x) % 2 = 0 := by simp [Nat.mul_mod, hk]
lemma mod2_odd {k : ℕ} (hk : k % 2 = 1) (x : ℕ) : (k * x) % 2 = x % 2 := by simp [Nat.mul_mod, hk]

lemma not_all_even {a b c : ℕ} (h : Nat.gcd a (Nat.gcd b c) = 1) : ¬ (a % 2 = 0 ∧ b % 2 = 0 ∧ c % 2 = 0) := by
  rintro ⟨ha, hb, hc⟩
  have h2 : 2 ∣ Nat.gcd a (Nat.gcd b c) :=
    Nat.dvd_gcd (Nat.dvd_of_mod_eq_zero ha) (Nat.dvd_gcd (Nat.dvd_of_mod_eq_zero hb) (Nat.dvd_of_mod_eq_zero hc))
  rw [h] at h2
  exact absurd h2 (by norm_num)

lemma ksum (k a b c : ℕ) : k * a + k * b + k * c = k * (a + b + c) := by ring

lemma present_odd {n a b c j N : ℕ} (hodd : odd1 a b c) (hj : N = (a + b + c) * j)
    (hN : N = 2 * n + 1 ∨ N = 2 * n + 3) : ∃ k, 0 < k ∧ (k * a, k * b, k * c) ∈ wcoef n := by
  have hNo : N % 2 = 1 := by omega
  have hjo : j % 2 = 1 := by
    rcases Nat.mod_two_eq_zero_or_one j with h | h
    · have : (a + b + c) * j % 2 = 0 := by rw [mul_comm]; exact mod2_even h _
      omega
    · exact h
  have hj1 : 1 ≤ j := by omega
  refine ⟨j, by omega, (wcoef_iff n _ _ _).mpr ?_⟩
  rw [NC, ksum]
  right; right
  refine ⟨?_, ?_⟩
  · unfold odd1 at hodd ⊢
    rw [mod2_odd hjo, mod2_odd hjo, mod2_odd hjo]
    rcases hodd with ⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩
    · exact Or.inl ⟨h1, h2, h3, by nlinarith⟩
    · exact Or.inr (Or.inl ⟨h1, h2, h3, by nlinarith⟩)
    · exact Or.inr (Or.inr ⟨h1, h2, h3, by nlinarith⟩)
  · have : j * (a + b + c) = N := by rw [hj]; ring
    omega

/-- **Proposition 2 (presence).** -/
theorem presence {n a b c : ℕ} (hn : 1 ≤ n) (hprim : Nat.gcd a (Nat.gcd b c) = 1) :
    (∃ k, 0 < k ∧ (k * a, k * b, k * c) ∈ wcoef n) ↔
      (a + b + c ∣ n ∨ a + b + c ∣ n + 1 ∨ (1 ≤ a ∧ 1 ≤ b ∧ 1 ≤ c ∧ a + b + c ∣ n + 2) ∨
        (odd1 a b c ∧ (a + b + c ∣ 2 * n + 1 ∨ a + b + c ∣ 2 * n + 3))) := by
  have hne := not_all_even hprim
  constructor
  · rintro ⟨k, hk, hm⟩
    have hNC := (wcoef_iff n _ _ _).mp hm
    rw [NC, ksum] at hNC
    rcases Nat.mod_two_eq_zero_or_one k with he | ho
    · -- `k = 2j`: only the all-even cases
      obtain ⟨j, rfl⟩ : ∃ j, k = 2 * j := ⟨k / 2, by omega⟩
      have e : 2 * j * (a + b + c) = 2 * (j * (a + b + c)) := by ring
      rw [e] at hNC
      have hO : ¬ odd1 (2 * j * a) (2 * j * b) (2 * j * c) := by
        unfold odd1
        rw [mod2_even he, mod2_even he, mod2_even he]
        omega
      rcases hNC with ⟨-, -, -, hs | hs⟩ | ⟨-, -, -, h2a, h2b, h2c, hs⟩ | ⟨hodd, -⟩
      · exact Or.inl ⟨j, by rw [mul_comm]; omega⟩
      · exact Or.inr (Or.inl ⟨j, by rw [mul_comm]; omega⟩)
      · refine Or.inr (Or.inr (Or.inl ⟨?_, ?_, ?_, ⟨j, by rw [mul_comm]; omega⟩⟩))
        · rcases Nat.eq_zero_or_pos a with rfl | h
          · simp at h2a
          · exact h
        · rcases Nat.eq_zero_or_pos b with rfl | h
          · simp at h2b
          · exact h
        · rcases Nat.eq_zero_or_pos c with rfl | h
          · simp at h2c
          · exact h
      · exact absurd hodd hO
    · -- `k` odd: the parities of `t`, so only the cases with one odd entry
      rw [mod2_odd ho, mod2_odd ho, mod2_odd ho] at hNC
      rcases hNC with ⟨ha, hb, hc, -⟩ | ⟨ha, hb, hc, -⟩ | ⟨hodd, hs⟩
      · exact absurd ⟨ha, hb, hc⟩ hne
      · exact absurd ⟨ha, hb, hc⟩ hne
      · refine Or.inr (Or.inr (Or.inr ⟨?_, ?_⟩))
        · unfold odd1 at hodd ⊢
          rw [mod2_odd ho, mod2_odd ho, mod2_odd ho] at hodd
          rcases hodd with ⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩
          · refine Or.inl ⟨h1, h2, h3, ?_⟩
            have : b + c ≠ 0 := by
              intro h
              have e1 : b = 0 := by omega
              have e2 : c = 0 := by omega
              subst e1 e2
              simp at h4
            omega
          · refine Or.inr (Or.inl ⟨h1, h2, h3, ?_⟩)
            have : a + c ≠ 0 := by
              intro h
              have e1 : a = 0 := by omega
              have e2 : c = 0 := by omega
              subst e1 e2
              simp at h4
            omega
          · refine Or.inr (Or.inr ⟨h1, h2, h3, ?_⟩)
            have : a + b ≠ 0 := by
              intro h
              have e1 : a = 0 := by omega
              have e2 : b = 0 := by omega
              subst e1 e2
              simp at h4
            omega
        · rcases hs with hs | hs
          · exact Or.inl ⟨k, by linarith⟩
          · exact Or.inr ⟨k, by linarith⟩
  · intro h
    rcases h with ⟨j, hj⟩ | ⟨j, hj⟩ | ⟨ha, hb, hc, j, hj⟩ | ⟨hodd, ⟨j, hj⟩ | ⟨j, hj⟩⟩
    · have hj0 : 0 < j := by
        rcases Nat.eq_zero_or_pos j with rfl | h
        · simp at hj; omega
        · exact h
      refine ⟨2 * j, by omega, (wcoef_iff n _ _ _).mpr ?_⟩
      rw [NC, ksum, mod2_even (by omega), mod2_even (by omega), mod2_even (by omega)]
      left
      refine ⟨rfl, rfl, rfl, Or.inl ?_⟩
      rw [hj]; ring
    · refine ⟨2 * j, ?_, (wcoef_iff n _ _ _).mpr ?_⟩
      · rcases Nat.eq_zero_or_pos j with rfl | h
        · simp at hj
        · omega
      rw [NC, ksum, mod2_even (by omega), mod2_even (by omega), mod2_even (by omega)]
      left
      refine ⟨rfl, rfl, rfl, Or.inr ?_⟩
      have : 2 * j * (a + b + c) = 2 * ((a + b + c) * j) := by ring
      rw [this, ← hj]; ring
    · have hj0 : 0 < j := by
        rcases Nat.eq_zero_or_pos j with rfl | h
        · simp at hj
        · exact h
      refine ⟨2 * j, by omega, (wcoef_iff n _ _ _).mpr ?_⟩
      rw [NC, ksum, mod2_even (by omega), mod2_even (by omega), mod2_even (by omega)]
      right; left
      refine ⟨rfl, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · nlinarith
      · nlinarith
      · nlinarith
      · have : 2 * j * (a + b + c) = 2 * ((a + b + c) * j) := by ring
        rw [this, ← hj]; ring
    · exact present_odd hodd hj (Or.inl rfl)
    · exact present_odd hodd hj (Or.inr rfl)

end DodAngles
