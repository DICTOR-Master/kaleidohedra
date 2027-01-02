import Mathlib
import DodAngles.Lemma8bDecompB
import DodAngles.Lemma7iiiBX
import DodAngles.Lemma8cDecomp

/-!
# Lemma 8(b) for `B`, one form: the decomposition of `Z^B_{ii}(n)`

As `Lemma8cDecomp`, with Lemma 7(iii) for `B` (`NijGB_moebius`): for `1 ≤ n < N`,
`Z^B_{ii}(n) = (small levels) + Σ_{e ≤ E} Σ_{e′ ≤ 18e} Σ_{g ∣ 18} Σ_{d ≤ B/e} μ′(d) Σ_{c ≤ B/(de)} [Ψ_B]`
(`ZB_decomp_same`).

With Claude (Anthropic).
-/

open Finset
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma8cDecompB

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7X DodAngles.Lemma7BX DodAngles.AnDef
  DodAngles.ZDiv DodAngles.NijEq DodAngles.BnDef DodAngles.NijEqB DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp
  DodAngles.Lemma8bDecompB DodAngles.Lemma7iiiBX DodAngles.Lemma8cDecomp

/-- The condition for one form. -/
def PsiB (i : Fin 5) (K e e' g d c n : ℕ) : Prop := K < lf i n / e ∧ PhiB i i 0 (d * e) (d * e') g c n

instance (i : Fin 5) (K e e' g d c n : ℕ) : Decidable (PsiB i K e e' g d c n) := by unfold PsiB; infer_instance

lemma cop_g18 (d g : ℕ) (hd : Nat.Coprime d 6) (hg : g ∣ 18) : Nat.Coprime d g :=
  Nat.Coprime.coprime_dvd_right (dvd_trans hg (by norm_num : (18 : ℕ) ∣ 6 ^ 2)) (Nat.Coprime.pow_right 2 hd)

/-- **`N_{ii}` by Möbius, as a sum of indicators.** -/
lemma NiiB_cnt (i : Fin 5) (n e e' B : ℕ) (hn : 1 ≤ n) (he : e ∣ lf i n) (he' : e' ∣ lf i n)
    (hB : lf i n ≤ B) :
    (NijB i i (lf i n / e) (lf i n / e') : ℝ) = ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (B / e),
      mu' d * ∑ c ∈ Icc 1 (B / (d * e)), (if PhiB i i 0 (d * e) (d * e') g c n then (1 : ℝ) else 0) := by
  have hl := lf_pos i n hn
  have he0 : 0 < e := Nat.pos_of_dvd_of_pos he hl
  have hS : 0 < lf i n / e := Nat.div_pos (Nat.le_of_dvd hl he) he0
  rw [NijB_split]; push_cast
  refine sum_congr rfl (fun g hg => ?_)
  have hg18 := Nat.dvd_of_mem_divisors hg
  rw [show (NijGB i i (lf i n / e) (g * (lf i n / e')) g : ℝ) =
    ((NijGB i i (lf i n / e) (g * (lf i n / e')) g : ℤ) : ℝ) by push_cast; rfl,
    NijGB_moebius i i _ _ g hS]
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
  · have hcg := cop_g18 d g h6 hg18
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
      unfold CBX
      congr 1
      have hpos : 0 < lf i n / (d * e) := Nat.div_pos (Nat.le_of_dvd hl hde) (Nat.pos_of_dvd_of_pos hde hl)
      have hm := mB_le (lf i n / (d * e)) (g * (lf i n / (d * e')) - 5 * (lf i n / (d * e)))
      have h3 : lf i n / (d * e) ≤ B / (d * e) := Nat.div_le_div_right hB
      ext c
      simp only [mem_filter, mem_Icc]
      unfold PhiB
      constructor
      · rintro ⟨⟨h1, h2⟩, h4⟩; exact ⟨⟨h1, by omega⟩, hde, hpos, hde', h2, h4⟩
      · rintro ⟨⟨h1, -⟩, -, -, -, h2, h4⟩; exact ⟨⟨h1, h2⟩, h4⟩
    · have hnd : ¬ d ∣ G := fun hdG => hdd ⟨dvd_trans hdG (Nat.gcd_dvd_left _ _),
        Nat.Coprime.dvd_of_dvd_mul_left hcg (dvd_trans hdG (Nat.gcd_dvd_right _ _))⟩
      rw [if_neg hnd, if_pos h6]
      have : ∑ c ∈ Icc 1 (B / (d * e)), (if PhiB i i 0 (d * e) (d * e') g c n then (1 : ℝ) else 0) = 0 := by
        refine sum_eq_zero (fun c _ => if_neg ?_)
        intro hph
        apply hdd
        refine ⟨(Nat.dvd_div_iff_mul_dvd he).2 ?_, (Nat.dvd_div_iff_mul_dvd he').2 ?_⟩
        · rw [mul_comm]; exact hph.1
        · rw [mul_comm]; exact hph.2.2.1
      rw [this, mul_zero]
  · simp only [h6, if_false, zero_mul, ite_self]

/-- **The decomposition for one form.** -/
theorem ZB_decomp_same (i : Fin 5) (N n : ℕ) (hn : 1 ≤ n) (hnN : n < N) :
    (ZB i i n : ℝ) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N),
        (if S ∣ lf i n ∧ S' ∣ lf i n then (NijB i i S S' : ℝ) else 0)) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), (if PsiB i (Kd N) e e' g d c n then (1 : ℝ) else 0) := by
  have hli := lf_pos i n hn
  have hBi : lf i n ≤ Bd N := le_trans (lf_le i n) (by unfold Bd; omega)
  have hK : 1 ≤ Kd N := by unfold Kd; omega
  rw [ZB_eq i i n hn]; push_cast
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
    calc ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (if S ∣ lf i n ∧ S' ∣ lf i n then (NijB i i S S' : ℝ) else 0)
        = ∑ S ∈ Icc 1 (Kd N), (if S ∣ lf i n then ∑ S' ∈ (lf i n).divisors, (NijB i i S S' : ℝ) else 0) := by
          refine sum_congr rfl (fun S _ => ?_)
          by_cases h : S ∣ lf i n
          · simp only [h, true_and, if_true]
            rw [← sum_filter, hdj]
          · simp only [h, false_and, if_false, sum_const_zero]
      _ = _ := by rw [← sum_filter, hdi]
  · -- large levels
    have hstep : ∀ e ∈ (lf i n).divisors, Kd N < lf i n / e →
        (∑ S' ∈ (lf i n).divisors, (NijB i i (lf i n / e) S' : ℝ)) =
          ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
            mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), (if PsiB i (Kd N) e e' g d c n then (1 : ℝ) else 0) := by
      intro e he hKe
      have hed := Nat.dvd_of_mem_divisors he
      rw [← Nat.sum_div_divisors (lf i n) (fun S' => (NijB i i (lf i n / e) S' : ℝ))]
      have hz : ∀ e' ∈ (lf i n).divisors, ¬ e' ≤ 18 * e → (NijB i i (lf i n / e) (lf i n / e') : ℝ) = 0 := by
        intro e' he' hb
        rw [NijB_zero_of_big i i n e e' hn hed (Nat.dvd_of_mem_divisors he') (by omega)]; simp
      rw [← sum_filter_of_ne (p := fun e' => e' ≤ 18 * e) (fun e' he' hne => by
        by_contra hb; exact hne (hz e' he' hb))]
      have hfe : (Icc 1 (18 * e)).filter (· ∣ lf i n) = (lf i n).divisors.filter (· ≤ 18 * e) := by
        ext e'
        simp only [mem_filter, mem_Icc, Nat.mem_divisors]
        constructor
        · rintro ⟨⟨-, h2⟩, h3⟩; exact ⟨⟨h3, hli.ne'⟩, h2⟩
        · rintro ⟨⟨h3, -⟩, h2⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hli, h2⟩, h3⟩
      rw [← hfe, sum_filter]
      refine sum_congr rfl (fun e' _ => ?_)
      by_cases h' : e' ∣ lf i n
      · rw [if_pos h', NiiB_cnt i n e e' (Bd N) hn hed h' hBi]
        unfold PsiB
        simp only [hKe, true_and]
      · rw [if_neg h']
        symm
        refine sum_eq_zero (fun g _ => sum_eq_zero (fun d _ => ?_))
        have : ∑ c ∈ Icc 1 (Bd N / (d * e)), (if PsiB i (Kd N) e e' g d c n then (1 : ℝ) else 0) = 0 :=
          sum_eq_zero (fun c _ => if_neg (fun hp => h' (dvd_trans (dvd_mul_left e' d) hp.2.2.2.1)))
        rw [this, mul_zero]
    rw [sum_filter]
    simp only [not_le]
    rw [← Nat.sum_div_divisors (lf i n) (fun S => if Kd N < S then ∑ S' ∈ (lf i n).divisors,
      (NijB i i S S' : ℝ) else 0)]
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
    have hR : ∀ e ∈ Icc 1 (Ed N), (∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), (if PsiB i (Kd N) e e' g d c n then (1 : ℝ) else 0)) =
        if e ∣ lf i n ∧ Kd N < lf i n / e then ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18,
          ∑ d ∈ Icc 1 (Bd N / e), mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)),
            (if PsiB i (Kd N) e e' g d c n then (1 : ℝ) else 0) else 0 := by
      intro e _
      by_cases h : e ∣ lf i n ∧ Kd N < lf i n / e
      · rw [if_pos h]
      · rw [if_neg h]
        refine sum_eq_zero (fun e' _ => sum_eq_zero (fun g _ => sum_eq_zero (fun d _ => ?_)))
        have : ∑ c ∈ Icc 1 (Bd N / (d * e)), (if PsiB i (Kd N) e e' g d c n then (1 : ℝ) else 0) = 0 :=
          sum_eq_zero (fun c _ => if_neg (fun hp => h ⟨dvd_trans (dvd_mul_left e d) hp.2.1, hp.1⟩))
        rw [this, mul_zero]
    rw [sum_congr rfl hR, ← sum_filter (s := Icc 1 (Ed N)), hfi, sum_filter]
    refine sum_congr rfl (fun e he => ?_)
    by_cases hK' : Kd N < lf i n / e
    · rw [if_pos hK', if_pos hK']
      exact hstep e he hK'
    · rw [if_neg hK', if_neg hK']

end DodAngles.Lemma8cDecompB
