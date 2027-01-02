import Mathlib
import DodAngles.NijEq
import DodAngles.Lemma8Tools

/-!
# Lemma 8(b): the decomposition of `Z_{ij}(n)` for two different forms

For `1 ≤ n < N`, with `B = 2N + 3`, `K = ⌊√N⌋ + 1`, `E = B / K`, `Z_{ij}(n)` splits into

* small levels: `Σ_{1 ≤ S ≤ K} Σ_{1 ≤ S′ ≤ B} [S ∣ ℓᵢ(n), S′ ∣ ℓⱼ(n)] N_{ij}(S, S′)`;
* large levels, by cofactors: `Σ_{1 ≤ e ≤ E} Σ_{1 ≤ e′ ≤ 15e} Σ_{g ∣ 9} Σ_{1 ≤ c ≤ 3B/e} [Φ(e, e′, g, c, n)]`, where `Φ` says
  `e ∣ ℓᵢ(n)`, `ℓᵢ(n)/e > K`, `e′ ∣ ℓⱼ(n)`, and `c` is admitted by Lemma 7(ii) (exact form, `NijG_eq`) at
  `S = ℓᵢ(n)/e`, `S′ = ℓⱼ(n)/e′` (`Z_decomp`).

Two different forms share only the primes 2 and 3, so the exact count of Lemma 7(ii) applies to every term; and a
nonzero `N_{ij}(S, S′)` has `S < 3S′`, which bounds `e′ < 15e` (`Nij_zero_of_big`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma8bDecomp

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools

def Bd (N : ℕ) : ℕ := 2 * N + 3
def Kd (N : ℕ) : ℕ := Nat.sqrt N + 1
def Ed (N : ℕ) : ℕ := Bd N / Kd N

/-- The condition on a cofactor tuple. -/
def Phi (i j : Fin 5) (K e e' g c n : ℕ) : Prop :=
  e ∣ lf i n ∧ K < lf i n / e ∧ e' ∣ lf j n ∧
    (c ≤ mA (lf i n / e) (g * (lf j n / e') - 3 * (lf i n / e)) ∧
      QX i j (lf i n / e) (g * (lf j n / e') - 3 * (lf i n / e)) g c)

instance (i j : Fin 5) (K e e' g c n : ℕ) : Decidable (Phi i j K e e' g c n) := by unfold Phi; infer_instance

lemma Nij_le_NA (i j : Fin 5) (S S' : ℕ) : Nij i j S S' ≤ NA S S' := by
  unfold Nij NA
  refine card_le_card (fun t ht => ?_)
  simp only [mem_filter] at ht ⊢
  obtain ⟨hw, -, hl, -⟩ := ht
  obtain ⟨-, h1, h3, hcb, hp⟩ := mem_win.1 hw
  exact ⟨hw, (lev_pA_iff t ⟨h1, h3, hcb, hp⟩ S').1 hl⟩

lemma lf_le5 (i j : Fin 5) (n : ℕ) (hn : 1 ≤ n) : lf j n ≤ 5 * lf i n := by
  fin_cases i <;> fin_cases j <;> simp [lf] <;> omega

lemma Nij_zero_of_big (i j : Fin 5) (n e e' : ℕ) (hn : 1 ≤ n) (he : e ∣ lf i n) (he' : e' ∣ lf j n)
    (hbig : 15 * e < e') : Nij i j (lf i n / e) (lf j n / e') = 0 := by
  by_contra h
  have hNA : NA (lf i n / e) (lf j n / e') ≠ 0 := fun h0 => h (Nat.eq_zero_of_le_zero (h0 ▸ Nij_le_NA i j _ _))
  have hr := (NA_ratio _ _ hNA).1
  obtain ⟨S, hS⟩ := he
  obtain ⟨S', hS'⟩ := he'
  have hlj := lf_pos j n hn
  have he0 : 0 < e := by rcases Nat.eq_zero_or_pos e with rfl | h; · simp at hS; have := lf_pos i n hn; omega
                         · exact h
  have he'0 : 0 < e' := by omega
  rw [hS, hS', Nat.mul_div_cancel_left _ he0, Nat.mul_div_cancel_left _ he'0] at hr
  have h5 := lf_le5 i j n hn
  rw [hS, hS'] at h5
  have hS'0 : 0 < S' := by rcases Nat.eq_zero_or_pos S' with rfl | h; · simp at hS'; omega
                           · exact h
  nlinarith

lemma hST_of (i j : Fin 5) (hij : i ≠ j) (n S S' g : ℕ) (hS : S ∣ lf i n) (hS' : S' ∣ lf j n) (hg : g ∣ 9) :
    ∀ q, q.Prime → q ∣ S → q ∣ g * S' → q = 2 ∨ q = 3 := by
  intro q hq h1 h2
  rcases (Nat.Prime.dvd_mul hq).1 h2 with h | h
  · have h9 := dvd_trans h hg
    have : q ≤ 9 := Nat.le_of_dvd (by norm_num) h9
    interval_cases q <;> first | (left; rfl) | (right; rfl) | omega | (exfalso; norm_num at hq)
  · have hc := common_dvd i j hij (q : ℤ) n (Int.natCast_dvd_natCast.2 (dvd_trans h1 hS))
      (Int.natCast_dvd_natCast.2 (dvd_trans h hS'))
    have h12 : q ∣ 12 := by exact_mod_cast hc
    have : q ≤ 12 := Nat.le_of_dvd (by norm_num) h12
    interval_cases q <;> first | (left; rfl) | (right; rfl) | omega | (exfalso; norm_num at hq)

lemma mA_le (S R : ℕ) : mA S R ≤ 3 * S := by unfold mA; omega

/-- **`N_{ij}` as a sum of indicators.** -/
lemma Nij_cnt (i j : Fin 5) (hij : i ≠ j) (n e e' B : ℕ) (hn : 1 ≤ n) (he : e ∣ lf i n) (he' : e' ∣ lf j n)
    (hB : lf i n ≤ B) :
    (Nij i j (lf i n / e) (lf j n / e') : ℝ) = ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * B / e),
      (if c ≤ mA (lf i n / e) (g * (lf j n / e') - 3 * (lf i n / e)) ∧
        QX i j (lf i n / e) (g * (lf j n / e') - 3 * (lf i n / e)) g c then (1 : ℝ) else 0) := by
  rw [Nij_split]; push_cast
  refine sum_congr rfl (fun g hg => ?_)
  rw [NijG_eq i j _ _ g (hST_of i j hij n _ _ g (Nat.div_dvd_of_dvd he) (Nat.div_dvd_of_dvd he')
    (Nat.dvd_of_mem_divisors hg))]
  rw [← sum_filter, sum_const, nsmul_eq_mul, mul_one]
  congr 2
  ext c
  simp only [mem_filter, mem_Icc]
  have hm := mA_le (lf i n / e) (g * (lf j n / e') - 3 * (lf i n / e))
  have h3 : 3 * (lf i n / e) ≤ 3 * B / e := by
    calc 3 * (lf i n / e) ≤ 3 * (B / e) := Nat.mul_le_mul_left 3 (Nat.div_le_div_right hB)
      _ ≤ 3 * B / e := Nat.mul_div_le_mul_div_assoc 3 B e
  constructor
  · rintro ⟨⟨h1, h2⟩, h4⟩; exact ⟨⟨h1, by omega⟩, h2, h4⟩
  · rintro ⟨⟨h1, -⟩, h2, h4⟩; exact ⟨⟨h1, h2⟩, h4⟩

/-- **The decomposition.** -/
theorem Z_decomp (i j : Fin 5) (hij : i ≠ j) (N n : ℕ) (hn : 1 ≤ n) (hnN : n < N) :
    (Z i j n : ℝ) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N),
        (if S ∣ lf i n ∧ S' ∣ lf j n then (Nij i j S S' : ℝ) else 0)) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        (if Phi i j (Kd N) e e' g c n then (1 : ℝ) else 0) := by
  have hli := lf_pos i n hn
  have hlj := lf_pos j n hn
  have hBi : lf i n ≤ Bd N := le_trans (lf_le i n) (by unfold Bd; omega)
  have hBj : lf j n ≤ Bd N := le_trans (lf_le j n) (by unfold Bd; omega)
  have hK : 1 ≤ Kd N := by unfold Kd; omega
  rw [Z_eq i j n hn]; push_cast
  rw [← sum_filter_add_sum_filter_not (lf i n).divisors (· ≤ Kd N)]
  have hdj : (Icc 1 (Bd N)).filter (· ∣ lf j n) = (lf j n).divisors := by
    ext S'
    simp only [mem_filter, mem_Icc, Nat.mem_divisors]
    constructor
    · rintro ⟨-, h3⟩; exact ⟨h3, hlj.ne'⟩
    · rintro ⟨h3, -⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hlj, le_trans (Nat.le_of_dvd hlj h3) hBj⟩, h3⟩
  congr 1
  · -- small levels
    have hdi : (Icc 1 (Kd N)).filter (· ∣ lf i n) = (lf i n).divisors.filter (· ≤ Kd N) := by
      ext S
      simp only [mem_filter, mem_Icc, Nat.mem_divisors]
      constructor
      · rintro ⟨⟨-, h2⟩, h3⟩; exact ⟨⟨h3, hli.ne'⟩, h2⟩
      · rintro ⟨⟨h3, -⟩, h2⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hli, h2⟩, h3⟩
    symm
    calc ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (if S ∣ lf i n ∧ S' ∣ lf j n then (Nij i j S S' : ℝ) else 0)
        = ∑ S ∈ Icc 1 (Kd N), (if S ∣ lf i n then ∑ S' ∈ (lf j n).divisors, (Nij i j S S' : ℝ) else 0) := by
          refine sum_congr rfl (fun S _ => ?_)
          by_cases h : S ∣ lf i n
          · simp only [h, true_and, if_true]
            rw [← sum_filter, hdj]
          · simp only [h, false_and, if_false, sum_const_zero]
      _ = _ := by rw [← sum_filter, hdi]
  · -- large levels
    have hstep : ∀ e ∈ (lf i n).divisors, Kd N < lf i n / e →
        (∑ S' ∈ (lf j n).divisors, (Nij i j (lf i n / e) S' : ℝ)) =
          ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
            (if Phi i j (Kd N) e e' g c n then (1 : ℝ) else 0) := by
      intro e he hKe
      have hed := Nat.dvd_of_mem_divisors he
      rw [← Nat.sum_div_divisors (lf j n) (fun S' => (Nij i j (lf i n / e) S' : ℝ))]
      have hz : ∀ e' ∈ (lf j n).divisors, ¬ e' ≤ 15 * e → (Nij i j (lf i n / e) (lf j n / e') : ℝ) = 0 := by
        intro e' he' hb
        rw [Nij_zero_of_big i j n e e' hn hed (Nat.dvd_of_mem_divisors he') (by omega)]; simp
      rw [← sum_filter_of_ne (p := fun e' => e' ≤ 15 * e) (fun e' he' hne => by
        by_contra hb; exact hne (hz e' he' hb))]
      have hfe : (Icc 1 (15 * e)).filter (· ∣ lf j n) = (lf j n).divisors.filter (· ≤ 15 * e) := by
        ext e'
        simp only [mem_filter, mem_Icc, Nat.mem_divisors]
        constructor
        · rintro ⟨⟨-, h2⟩, h3⟩; exact ⟨⟨h3, hlj.ne'⟩, h2⟩
        · rintro ⟨⟨h3, -⟩, h2⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hlj, h2⟩, h3⟩
      rw [← hfe, sum_filter]
      refine sum_congr rfl (fun e' _ => ?_)
      by_cases h' : e' ∣ lf j n
      · simp only [h', if_true]
        rw [Nij_cnt i j hij n e e' (Bd N) hn hed h' hBi]
        unfold Phi
        simp only [hed, hKe, h', true_and]
      · unfold Phi
        simp only [h', if_false, false_and, and_false, sum_const_zero]
    rw [sum_filter]
    simp only [not_le]
    rw [← Nat.sum_div_divisors (lf i n) (fun S => if Kd N < S then ∑ S' ∈ (lf j n).divisors,
      (Nij i j S S' : ℝ) else 0)]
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
    have hR : ∀ e ∈ Icc 1 (Ed N), (∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        (if Phi i j (Kd N) e e' g c n then (1 : ℝ) else 0)) =
        if e ∣ lf i n ∧ Kd N < lf i n / e then ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9,
          ∑ c ∈ Icc 1 (3 * Bd N / e), (if Phi i j (Kd N) e e' g c n then (1 : ℝ) else 0) else 0 := by
      intro e _
      by_cases h : e ∣ lf i n ∧ Kd N < lf i n / e
      · rw [if_pos h]
      · rw [if_neg h]
        refine sum_eq_zero (fun e' _ => sum_eq_zero (fun g _ => sum_eq_zero (fun c _ => ?_)))
        rw [if_neg]
        unfold Phi
        exact fun hp => h ⟨hp.1, hp.2.1⟩
    rw [sum_congr rfl hR, ← sum_filter (s := Icc 1 (Ed N)), hfi, sum_filter]
    refine sum_congr rfl (fun e he => ?_)
    by_cases hK' : Kd N < lf i n / e
    · rw [if_pos hK', if_pos hK']
      exact hstep e he hK'
    · rw [if_neg hK', if_neg hK']

end DodAngles.Lemma8bDecomp
