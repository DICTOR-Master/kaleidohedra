import DodAngles.Thm141Link
import DodAngles.ZPhiDiv

/-! Theorem 14.1 in the `ε` form: for every `ε > 0`, the rays of one side of a carrying pair with levels `(s, s′)`
number `O(s^{1+ε})`. From `card_rays_le` with the divisor bound `τ(m) ≤ C m^ε` and `|H(X)| ≤ 2X(1 + log X)`. -/

namespace DodAngles.Cusp

open Real ZPhi QuadraticAlgebra

lemma H_le_real (X : ℕ) : ((Count141.H X).card : ℝ) ≤ 2 * X * (1 + Real.log X) := by
  have h1 : ((Count141.H X).card : ℝ) ≤ ∑ a ∈ Finset.Icc 1 X, (2 * ((X / a : ℕ) : ℝ)) := by
    have h' : ((Count141.H X).card : ℝ) ≤ ((∑ a ∈ Finset.Icc 1 X, 2 * (X / a) : ℕ) : ℝ) := by
      exact_mod_cast Count141.card_H X
    refine h'.trans (le_of_eq ?_)
    rw [Nat.cast_sum]
    exact Finset.sum_congr rfl (fun a _ => by rw [Nat.cast_mul]; norm_num)
  have h2 : ∑ a ∈ Finset.Icc 1 X, (2 * ((X / a : ℕ) : ℝ)) ≤ ∑ a ∈ Finset.Icc 1 X, (2 * X * (a : ℝ)⁻¹) := by
    apply Finset.sum_le_sum; intro a ha
    have : ((X / a : ℕ) : ℝ) ≤ (X : ℝ) / a := Nat.cast_div_le
    rw [mul_assoc]; gcongr; rwa [← div_eq_mul_inv]
  have h3 : ∑ a ∈ Finset.Icc 1 X, (2 * X * (a : ℝ)⁻¹) = 2 * X * (harmonic X : ℝ) := by
    rw [← Finset.mul_sum, harmonic_eq_sum_Icc]; push_cast; rfl
  have h4 : (harmonic X : ℝ) ≤ 1 + Real.log X := harmonic_le_one_add_log X
  calc _ ≤ _ := h1
    _ ≤ _ := h2
    _ = _ := h3
    _ ≤ _ := by gcongr

lemma tau_le_rpow {ε : ℝ} (hε : 0 < ε) : ∃ C : ℝ, 0 ≤ C ∧ ∀ m : ℕ, 0 < m → ((m.divisors.card : ℕ) : ℝ) ≤ C * (m : ℝ) ^ ε := by
  obtain ⟨C, hC0, hC⟩ := ZPhi.tau_sq hε
  refine ⟨C, hC0, fun m hm => ?_⟩
  have h1 : (1 : ℝ) ≤ (m.divisors.card : ℕ) := by
    exact_mod_cast Finset.card_pos.mpr ⟨1, Nat.one_mem_divisors.mpr hm.ne'⟩
  calc ((m.divisors.card : ℕ) : ℝ) ≤ ((m.divisors.card : ℕ) : ℝ) ^ 2 := by nlinarith
    _ ≤ _ := hC m hm

namespace PairData

/-- **Theorem 14.1, one side, `ε` form**: for every `ε > 0` there is `C` with: the rays of cone `j` of the links with
levels `(s, s′)` number at most `C s^{1+ε}`. -/
theorem card_rays_eps (d : PairData) (hd : d.Cert) {ε : ℝ} (hε : 0 < ε) : ∃ C : ℝ, ∀ s s' : ℕ, 1 ≤ s →
    ∀ T : Finset (ℕ × ℕ × ℕ), (∀ t ∈ T, ∃ A A' : ZPhi, IsCoprime A A' ∧ A ≠ 0 ∧ A' ≠ 0 ∧
      Open3 (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) ∧ Open3 (d.ys A A' 0) (d.ys A A' 1) (d.ys A A' 2) ∧
      (s : ℤ) * ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) =
        |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2| ∧
      (s' : ℤ) * ((Int.gcd (d.ys A A' 0) (Int.gcd (d.ys A A' 1) (d.ys A A' 2)) : ℕ) : ℤ) =
        |d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2| ∧
      ray (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) = t) →
    (T.card : ℝ) ≤ C * (s : ℝ) ^ (1 + ε) := by
  set e2 := ε / 2 with he2
  have he2p : 0 < e2 := by positivity
  obtain ⟨C1, hC10, hτ⟩ := tau_le_rpow he2p
  obtain ⟨B, hB⟩ : ∃ B : ℝ, B = 5 * |(d.X.K0 : ℝ)| + (d.Cst : ℝ) := ⟨_, rfl⟩
  have hB0 : 0 ≤ B := by rw [hB]; positivity
  obtain ⟨Cs, hCs⟩ : ∃ Cs : ℝ, Cs = (d.Cst : ℝ) := ⟨_, rfl⟩
  have hCs0 : 0 ≤ Cs := by rw [hCs]; positivity
  obtain ⟨P, hP⟩ : ∃ P : ℝ, P = (d.params.card : ℝ) := ⟨_, rfl⟩
  refine ⟨P * 3 * (C1 * B ^ e2 + 1) * (2 * Cs * (1 + Cs ^ e2 / e2)), fun s s' hs T hT => ?_⟩
  have hs1 : (1 : ℝ) ≤ s := by exact_mod_cast hs
  have hs0 : (0 : ℝ) ≤ s := by linarith
  have hspos : (0 : ℝ) < s := by linarith
  have hse : (1 : ℝ) ≤ (s : ℝ) ^ e2 := Real.one_le_rpow hs1 he2p.le
  have hτm : ∀ v : ℤ, v ≠ 0 → |v| ≤ (5 * |d.X.K0| + d.Cst) * s →
      v.natAbs.divisors.card ≤ ⌈C1 * (B * s) ^ e2⌉₊ := by
    intro v hv hvb
    have h1 := hτ v.natAbs (Int.natAbs_pos.mpr hv)
    have h2 : ((v.natAbs : ℕ) : ℝ) ≤ B * s := by
      have e1 : ((v.natAbs : ℕ) : ℝ) = |(v : ℝ)| := by rw [Nat.cast_natAbs, Int.cast_abs]
      have hvbR : ((|v| : ℤ) : ℝ) ≤ (((5 * |d.X.K0| + d.Cst) * s : ℤ) : ℝ) := by exact_mod_cast hvb
      push_cast at hvbR
      rw [e1, hB]; exact hvbR
    have h3 : ((v.natAbs.divisors.card : ℕ) : ℝ) ≤ C1 * (B * s) ^ e2 :=
      h1.trans (mul_le_mul_of_nonneg_left (Real.rpow_le_rpow (Nat.cast_nonneg _) h2 he2p.le) hC10)
    exact_mod_cast h3.trans (Nat.le_ceil _)
  have hcard := card_rays_le d hd s s' hs _ hτm T hT
  have hcardR : (T.card : ℝ) ≤ P * (3 * (⌈C1 * (B * s) ^ e2⌉₊ : ℝ) * ((Count141.H (d.Cst * s)).card : ℝ)) := by
    rw [hP]; exact_mod_cast hcard
  have hτR : ((⌈C1 * (B * s) ^ e2⌉₊ : ℕ) : ℝ) ≤ (C1 * B ^ e2 + 1) * (s : ℝ) ^ e2 := by
    have h := (Nat.ceil_lt_add_one (by positivity : (0 : ℝ) ≤ C1 * (B * s) ^ e2)).le
    have h2 : C1 * (B * s) ^ e2 = C1 * (B ^ e2 * (s : ℝ) ^ e2) := by rw [Real.mul_rpow hB0 hs0]
    have : C1 * (B ^ e2 * (s : ℝ) ^ e2) + 1 ≤ (C1 * B ^ e2 + 1) * (s : ℝ) ^ e2 := by
      have : C1 * (B ^ e2 * (s : ℝ) ^ e2) = C1 * B ^ e2 * (s : ℝ) ^ e2 := by ring
      rw [this, add_mul, one_mul]; linarith
    linarith
  have hHR : ((Count141.H (d.Cst * s)).card : ℝ) ≤ 2 * Cs * (1 + Cs ^ e2 / e2) * ((s : ℝ) * (s : ℝ) ^ e2) := by
    have h := H_le_real (d.Cst * s)
    push_cast at h
    rw [← hCs] at h
    have hlog : Real.log (Cs * s) ≤ Cs ^ e2 / e2 * (s : ℝ) ^ e2 := by
      have := Real.log_le_rpow_div (mul_nonneg hCs0 hs0) he2p
      rw [Real.mul_rpow hCs0 hs0] at this
      calc _ ≤ _ := this
        _ = _ := by ring
    have hl : 1 + Real.log (Cs * s) ≤ (1 + Cs ^ e2 / e2) * (s : ℝ) ^ e2 := by
      rw [add_mul, one_mul]; linarith
    calc _ ≤ 2 * (Cs * s) * (1 + Real.log (Cs * s)) := h
      _ ≤ 2 * (Cs * s) * ((1 + Cs ^ e2 / e2) * (s : ℝ) ^ e2) := by gcongr
      _ = _ := by ring
  have hpow : (s : ℝ) ^ e2 * ((s : ℝ) * (s : ℝ) ^ e2) = (s : ℝ) ^ (1 + ε) := by
    rw [show (1 : ℝ) + ε = e2 + (1 + e2) by rw [he2]; ring, Real.rpow_add hspos, Real.rpow_add hspos,
      Real.rpow_one]
  have hP0 : 0 ≤ P := by rw [hP]; positivity
  calc (T.card : ℝ) ≤ P * (3 * (⌈C1 * (B * s) ^ e2⌉₊ : ℝ) * ((Count141.H (d.Cst * s)).card : ℝ)) := hcardR
    _ ≤ P * (3 * ((C1 * B ^ e2 + 1) * (s : ℝ) ^ e2) *
          (2 * Cs * (1 + Cs ^ e2 / e2) * ((s : ℝ) * (s : ℝ) ^ e2))) := by gcongr
    _ = P * 3 * (C1 * B ^ e2 + 1) * (2 * Cs * (1 + Cs ^ e2 / e2)) *
          ((s : ℝ) ^ e2 * ((s : ℝ) * (s : ℝ) ^ e2)) := by ring
    _ = _ := by rw [hpow]

end PairData

end DodAngles.Cusp
