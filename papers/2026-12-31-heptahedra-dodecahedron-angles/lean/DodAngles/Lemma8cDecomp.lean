import Mathlib
import DodAngles.Lemma8bDecomp
import DodAngles.Lemma7iiiX

/-!
# Lemma 8(b) for one form: the decomposition of `Z_{ii}(n)`

When both rays use the same form `ℓᵢ`, the levels `S`, `S′` may share primes `≥ 5`, and Lemma 7(iii) (Möbius over
`d` prime to 6, with the side conditions, `NijG_moebius`) replaces Lemma 7(ii). For `1 ≤ n < N`:

`Z_{ii}(n) = (small levels) + Σ_{e ≤ E} Σ_{e′ ≤ 15e} Σ_{g ∣ 9} Σ_{d ≤ B/e} μ′(d) Σ_{c ≤ 3B/(de)} [Ψ]`, with
`μ′(d) = μ(d)` for `gcd(d, 6) = 1` and `0` otherwise, and `Ψ` = `ℓᵢ(n)/e > K` and the condition `Phi` at the
cofactors `de`, `de′` (`Z_decomp_same`).

With Claude (Anthropic).
-/

open Finset
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma8cDecomp

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma7iiiX

/-- The weight `μ′`. -/
noncomputable def mu' (d : ℕ) : ℝ := if Nat.Coprime d 6 then (μ d : ℝ) else 0

/-- The condition for one form. -/
def Psi (i : Fin 5) (K e e' g d c n : ℕ) : Prop := K < lf i n / e ∧ Phi i i 0 (d * e) (d * e') g c n

instance (i : Fin 5) (K e e' g d c n : ℕ) : Decidable (Psi i K e e' g d c n) := by unfold Psi; infer_instance

lemma cop_g (d g : ℕ) (hd : Nat.Coprime d 6) (hg : g ∣ 9) : Nat.Coprime d g := by
  have h3 : Nat.Coprime d 3 := Nat.Coprime.coprime_dvd_right (by norm_num) hd
  exact Nat.Coprime.coprime_dvd_right hg (by simpa using Nat.Coprime.pow_right 2 h3)

/-- **`N_{ii}` by Möbius, as a sum of indicators.** -/
lemma Nii_cnt (i : Fin 5) (n e e' B : ℕ) (hn : 1 ≤ n) (he : e ∣ lf i n) (he' : e' ∣ lf i n)
    (hB : lf i n ≤ B) :
    (Nij i i (lf i n / e) (lf i n / e') : ℝ) = ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (B / e),
      mu' d * ∑ c ∈ Icc 1 (3 * B / (d * e)), (if Phi i i 0 (d * e) (d * e') g c n then (1 : ℝ) else 0) := by
  have hl := lf_pos i n hn
  have he0 : 0 < e := Nat.pos_of_dvd_of_pos he hl
  have hS : 0 < lf i n / e := Nat.div_pos (Nat.le_of_dvd hl he) he0
  rw [Nij_split]; push_cast
  refine sum_congr rfl (fun g hg => ?_)
  have hg9 := Nat.dvd_of_mem_divisors hg
  rw [show (NijG i i (lf i n / e) (g * (lf i n / e')) g : ℝ) =
    ((NijG i i (lf i n / e) (g * (lf i n / e')) g : ℤ) : ℝ) by push_cast; rfl,
    NijG_moebius i i _ _ g hS]
  push_cast
  set G := Nat.gcd (lf i n / e) (g * (lf i n / e')) with hGdef
  have hG0 : 0 < G := Nat.gcd_pos_of_pos_left _ hS
  have hGB : G ≤ B / e := le_trans (Nat.gcd_le_left _ hS) (Nat.div_le_div_right hB)
  have hdiv : (Icc 1 (B / e)).filter (· ∣ G) = G.divisors := by
    ext d
    simp only [mem_filter, mem_Icc, Nat.mem_divisors]
    constructor
    · rintro ⟨-, h3⟩; exact ⟨h3, hG0.ne'⟩
    · rintro ⟨h3, -⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hG0, le_trans (Nat.le_of_dvd hG0 h3) hGB⟩, h3⟩
  rw [← hdiv, sum_filter]
  refine sum_congr rfl (fun d hd => ?_)
  rw [mem_Icc] at hd
  unfold mu'
  by_cases h6 : Nat.Coprime d 6
  · have hcg := cop_g d g h6 hg9
    by_cases hdd : d ∣ lf i n / e ∧ d ∣ lf i n / e'
    · have hdG : d ∣ G := Nat.dvd_gcd hdd.1 (dvd_mul_of_dvd_right hdd.2 g)
      rw [if_pos hdG, if_pos h6, if_pos h6]
      congr 1
      have hde : d * e ∣ lf i n := by rw [mul_comm]; exact (Nat.dvd_div_iff_mul_dvd he).1 hdd.1
      have hde' : d * e' ∣ lf i n := by rw [mul_comm]; exact (Nat.dvd_div_iff_mul_dvd he').1 hdd.2
      have e1 : lf i n / e / d = lf i n / (d * e) := by rw [Nat.div_div_eq_div_mul, mul_comm e d]
      have e2 : g * (lf i n / e') / d = g * (lf i n / (d * e')) := by
        rw [Nat.mul_div_assoc _ hdd.2, Nat.div_div_eq_div_mul, mul_comm e' d]
      rw [e1, e2, sum_boole]
      congr 1
      unfold CX
      congr 1
      have hpos : 0 < lf i n / (d * e) := Nat.div_pos (Nat.le_of_dvd hl hde) (Nat.pos_of_dvd_of_pos hde hl)
      have hm := mA_le (lf i n / (d * e)) (g * (lf i n / (d * e')) - 3 * (lf i n / (d * e)))
      have h3 : 3 * (lf i n / (d * e)) ≤ 3 * B / (d * e) := by
        calc 3 * (lf i n / (d * e)) ≤ 3 * (B / (d * e)) := Nat.mul_le_mul_left 3 (Nat.div_le_div_right hB)
          _ ≤ 3 * B / (d * e) := Nat.mul_div_le_mul_div_assoc 3 B (d * e)
      ext c
      simp only [mem_filter, mem_Icc]
      unfold Phi
      constructor
      · rintro ⟨⟨h1, h2⟩, h4⟩; exact ⟨⟨h1, by omega⟩, hde, hpos, hde', h2, h4⟩
      · rintro ⟨⟨h1, -⟩, -, -, -, h2, h4⟩; exact ⟨⟨h1, h2⟩, h4⟩
    · have hnd : ¬ d ∣ G := fun hdG => hdd ⟨dvd_trans hdG (Nat.gcd_dvd_left _ _),
        Nat.Coprime.dvd_of_dvd_mul_left hcg (dvd_trans hdG (Nat.gcd_dvd_right _ _))⟩
      rw [if_neg hnd, if_pos h6]
      have : ∑ c ∈ Icc 1 (3 * B / (d * e)), (if Phi i i 0 (d * e) (d * e') g c n then (1 : ℝ) else 0) = 0 := by
        refine sum_eq_zero (fun c _ => if_neg ?_)
        intro hph
        apply hdd
        refine ⟨(Nat.dvd_div_iff_mul_dvd he).2 ?_, (Nat.dvd_div_iff_mul_dvd he').2 ?_⟩
        · rw [mul_comm]; exact hph.1
        · rw [mul_comm]; exact hph.2.2.1
      rw [this, mul_zero]
  · simp only [h6, if_false, zero_mul, ite_self]

/-- **The decomposition for one form.** -/
theorem Z_decomp_same (i : Fin 5) (N n : ℕ) (hn : 1 ≤ n) (hnN : n < N) :
    (Z i i n : ℝ) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N),
        (if S ∣ lf i n ∧ S' ∣ lf i n then (Nij i i S S' : ℝ) else 0)) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), (if Psi i (Kd N) e e' g d c n then (1 : ℝ) else 0) := by
  have hli := lf_pos i n hn
  have hBi : lf i n ≤ Bd N := le_trans (lf_le i n) (by unfold Bd; omega)
  have hK : 1 ≤ Kd N := by unfold Kd; omega
  rw [Z_eq i i n hn]; push_cast
  rw [← sum_filter_add_sum_filter_not (lf i n).divisors (· ≤ Kd N)]
  have hdj : (Icc 1 (Bd N)).filter (· ∣ lf i n) = (lf i n).divisors := by
    ext S'
    simp only [mem_filter, mem_Icc, Nat.mem_divisors]
    constructor
    · rintro ⟨-, h3⟩; exact ⟨h3, hli.ne'⟩
    · rintro ⟨h3, -⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hli, le_trans (Nat.le_of_dvd hli h3) hBi⟩, h3⟩
  congr 1
  · -- small levels
    have hdi : (Icc 1 (Kd N)).filter (· ∣ lf i n) = (lf i n).divisors.filter (· ≤ Kd N) := by
      ext S
      simp only [mem_filter, mem_Icc, Nat.mem_divisors]
      constructor
      · rintro ⟨⟨-, h2⟩, h3⟩; exact ⟨⟨h3, hli.ne'⟩, h2⟩
      · rintro ⟨⟨h3, -⟩, h2⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hli, h2⟩, h3⟩
    symm
    calc ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (if S ∣ lf i n ∧ S' ∣ lf i n then (Nij i i S S' : ℝ) else 0)
        = ∑ S ∈ Icc 1 (Kd N), (if S ∣ lf i n then ∑ S' ∈ (lf i n).divisors, (Nij i i S S' : ℝ) else 0) := by
          refine sum_congr rfl (fun S _ => ?_)
          by_cases h : S ∣ lf i n
          · simp only [h, true_and, if_true]
            rw [← sum_filter, hdj]
          · simp only [h, false_and, if_false, sum_const_zero]
      _ = _ := by rw [← sum_filter, hdi]
  · -- large levels
    have hstep : ∀ e ∈ (lf i n).divisors, Kd N < lf i n / e →
        (∑ S' ∈ (lf i n).divisors, (Nij i i (lf i n / e) S' : ℝ)) =
          ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
            mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), (if Psi i (Kd N) e e' g d c n then (1 : ℝ) else 0) := by
      intro e he hKe
      have hed := Nat.dvd_of_mem_divisors he
      rw [← Nat.sum_div_divisors (lf i n) (fun S' => (Nij i i (lf i n / e) S' : ℝ))]
      have hz : ∀ e' ∈ (lf i n).divisors, ¬ e' ≤ 15 * e → (Nij i i (lf i n / e) (lf i n / e') : ℝ) = 0 := by
        intro e' he' hb
        rw [Nij_zero_of_big i i n e e' hn hed (Nat.dvd_of_mem_divisors he') (by omega)]; simp
      rw [← sum_filter_of_ne (p := fun e' => e' ≤ 15 * e) (fun e' he' hne => by
        by_contra hb; exact hne (hz e' he' hb))]
      have hfe : (Icc 1 (15 * e)).filter (· ∣ lf i n) = (lf i n).divisors.filter (· ≤ 15 * e) := by
        ext e'
        simp only [mem_filter, mem_Icc, Nat.mem_divisors]
        constructor
        · rintro ⟨⟨-, h2⟩, h3⟩; exact ⟨⟨h3, hli.ne'⟩, h2⟩
        · rintro ⟨⟨h3, -⟩, h2⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hli, h2⟩, h3⟩
      rw [← hfe, sum_filter]
      refine sum_congr rfl (fun e' _ => ?_)
      by_cases h' : e' ∣ lf i n
      · rw [if_pos h', Nii_cnt i n e e' (Bd N) hn hed h' hBi]
        unfold Psi
        simp only [hKe, true_and]
      · rw [if_neg h']
        symm
        refine sum_eq_zero (fun g _ => sum_eq_zero (fun d _ => ?_))
        have : ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), (if Psi i (Kd N) e e' g d c n then (1 : ℝ) else 0) = 0 :=
          sum_eq_zero (fun c _ => if_neg (fun hp => h' (dvd_trans (dvd_mul_left e' d) hp.2.2.2.1)))
        rw [this, mul_zero]
    rw [sum_filter]
    simp only [not_le]
    rw [← Nat.sum_div_divisors (lf i n) (fun S => if Kd N < S then ∑ S' ∈ (lf i n).divisors,
      (Nij i i S S' : ℝ) else 0)]
    have hfi : (Icc 1 (Ed N)).filter (fun e => e ∣ lf i n ∧ Kd N < lf i n / e) =
        (lf i n).divisors.filter (fun e => Kd N < lf i n / e) := by
      ext e
      simp only [mem_filter, mem_Icc, Nat.mem_divisors]
      constructor
      · rintro ⟨-, h3, h4⟩; exact ⟨⟨h3, hli.ne'⟩, h4⟩
      · rintro ⟨⟨h3, -⟩, h4⟩
        refine ⟨⟨Nat.pos_of_dvd_of_pos h3 hli, ?_⟩, h3, h4⟩
        unfold Ed
        rw [Nat.le_div_iff_mul_le (by omega)]
        have h5 : Kd N * e < lf i n / e * e := Nat.mul_lt_mul_of_pos_right h4 (Nat.pos_of_dvd_of_pos h3 hli)
        have h6 := Nat.div_mul_le_self (lf i n) e
        nlinarith
    have hR : ∀ e ∈ Icc 1 (Ed N), (∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), (if Psi i (Kd N) e e' g d c n then (1 : ℝ) else 0)) =
        if e ∣ lf i n ∧ Kd N < lf i n / e then ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9,
          ∑ d ∈ Icc 1 (Bd N / e), mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)),
            (if Psi i (Kd N) e e' g d c n then (1 : ℝ) else 0) else 0 := by
      intro e _
      by_cases h : e ∣ lf i n ∧ Kd N < lf i n / e
      · rw [if_pos h]
      · rw [if_neg h]
        refine sum_eq_zero (fun e' _ => sum_eq_zero (fun g _ => sum_eq_zero (fun d _ => ?_)))
        have : ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), (if Psi i (Kd N) e e' g d c n then (1 : ℝ) else 0) = 0 :=
          sum_eq_zero (fun c _ => if_neg (fun hp => h ⟨dvd_trans (dvd_mul_left e d) hp.2.1, hp.1⟩))
        rw [this, mul_zero]
    rw [sum_congr rfl hR, ← sum_filter (s := Icc 1 (Ed N)), hfi, sum_filter]
    refine sum_congr rfl (fun e he => ?_)
    by_cases hK' : Kd N < lf i n / e
    · rw [if_pos hK', if_pos hK']
      exact hstep e he hK'
    · rw [if_neg hK', if_neg hK']

end DodAngles.Lemma8cDecomp
