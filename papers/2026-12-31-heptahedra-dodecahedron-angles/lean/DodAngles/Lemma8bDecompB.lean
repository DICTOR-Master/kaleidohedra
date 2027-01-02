import Mathlib
import DodAngles.NijEqB
import DodAngles.Lemma8bDecomp

/-!
# Lemma 8(b) for `B`: the decomposition of `Z^B_{ij}(n)` for two different forms

As `Lemma8bDecomp`: for `1 ≤ n < N`, `Z^B_{ij}(n)` = small levels `S ≤ K` plus
`Σ_{e ≤ E} Σ_{e′ ≤ 18e} Σ_{g ∣ 18} Σ_{c ≤ B/e} [Φ_B(e, e′, g, c, n)]` (`ZB_decomp`). A nonzero `N^B_{ij}(S, S′)` has
`5S < 18S′`, which bounds `e′ < 18e` (`NijB_zero_of_big`); `mB(S, R) ≤ S` bounds `c`.

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma8bDecompB

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7X DodAngles.Lemma7BX DodAngles.AnDef
  DodAngles.ZDiv DodAngles.NijEq DodAngles.BnDef DodAngles.NijEqB DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp

/-- The condition on a cofactor tuple. -/
def PhiB (i j : Fin 5) (K e e' g c n : ℕ) : Prop :=
  e ∣ lf i n ∧ K < lf i n / e ∧ e' ∣ lf j n ∧
    (c ≤ mB (lf i n / e) (g * (lf j n / e') - 5 * (lf i n / e)) ∧
      QBX i j (lf i n / e) (g * (lf j n / e') - 5 * (lf i n / e)) g c)

instance (i j : Fin 5) (K e e' g c n : ℕ) : Decidable (PhiB i j K e e' g c n) := by unfold PhiB; infer_instance

lemma NijB_le_NB (i j : Fin 5) (S S' : ℕ) : NijB i j S S' ≤ NB S S' := by
  unfold NijB NB
  refine card_le_card (fun t ht => ?_)
  simp only [mem_filter] at ht ⊢
  obtain ⟨hw, -, hl, -⟩ := ht
  obtain ⟨-, h1, h3, hcb, hp⟩ := mem_win.1 hw
  exact ⟨hw, (lev_pB_iff t ⟨h1, h3, hcb, hp⟩ S').1 hl⟩

lemma NijB_zero_of_big (i j : Fin 5) (n e e' : ℕ) (hn : 1 ≤ n) (he : e ∣ lf i n) (he' : e' ∣ lf j n)
    (hbig : 18 * e < e') : NijB i j (lf i n / e) (lf j n / e') = 0 := by
  by_contra h
  have hNB : NB (lf i n / e) (lf j n / e') ≠ 0 := fun h0 => h (Nat.eq_zero_of_le_zero (h0 ▸ NijB_le_NB i j _ _))
  have hr := (NB_ratio _ _ hNB).1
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
  have a1 : 18 * e * S' < e' * S' := Nat.mul_lt_mul_of_pos_right hbig hS'0
  have a2 : e * (5 * S) < e * (18 * S') := Nat.mul_lt_mul_of_pos_left hr he0
  nlinarith

lemma hST_ofB (i j : Fin 5) (hij : i ≠ j) (n S S' g : ℕ) (hS : S ∣ lf i n) (hS' : S' ∣ lf j n) (hg : g ∣ 18) :
    ∀ q, q.Prime → q ∣ S → q ∣ g * S' → q = 2 ∨ q = 3 := by
  intro q hq h1 h2
  rcases (Nat.Prime.dvd_mul hq).1 h2 with h | h
  · have h9 := dvd_trans h hg
    have : q ≤ 18 := Nat.le_of_dvd (by norm_num) h9
    interval_cases q <;> first | (left; rfl) | (right; rfl) | omega | (exfalso; norm_num at hq)
  · have hc := common_dvd i j hij (q : ℤ) n (Int.natCast_dvd_natCast.2 (dvd_trans h1 hS))
      (Int.natCast_dvd_natCast.2 (dvd_trans h hS'))
    have h12 : q ∣ 12 := by exact_mod_cast hc
    have : q ≤ 12 := Nat.le_of_dvd (by norm_num) h12
    interval_cases q <;> first | (left; rfl) | (right; rfl) | omega | (exfalso; norm_num at hq)

lemma mB_le (S R : ℕ) : mB S R ≤ S := by unfold mB; omega

/-- **`N_{ij}` as a sum of indicators.** -/
lemma NijB_cnt (i j : Fin 5) (hij : i ≠ j) (n e e' B : ℕ) (hn : 1 ≤ n) (he : e ∣ lf i n) (he' : e' ∣ lf j n)
    (hB : lf i n ≤ B) :
    (NijB i j (lf i n / e) (lf j n / e') : ℝ) = ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (B / e),
      (if c ≤ mB (lf i n / e) (g * (lf j n / e') - 5 * (lf i n / e)) ∧
        QBX i j (lf i n / e) (g * (lf j n / e') - 5 * (lf i n / e)) g c then (1 : ℝ) else 0) := by
  rw [NijB_split]; push_cast
  refine sum_congr rfl (fun g hg => ?_)
  rw [NijGB_eq i j _ _ g (hST_ofB i j hij n _ _ g (Nat.div_dvd_of_dvd he) (Nat.div_dvd_of_dvd he')
    (Nat.dvd_of_mem_divisors hg))]
  rw [← sum_filter, sum_const, nsmul_eq_mul, mul_one]
  congr 2
  ext c
  simp only [mem_filter, mem_Icc]
  have hm := mB_le (lf i n / e) (g * (lf j n / e') - 5 * (lf i n / e))
  have h3 : lf i n / e ≤ B / e := Nat.div_le_div_right hB
  constructor
  · rintro ⟨⟨h1, h2⟩, h4⟩; exact ⟨⟨h1, by omega⟩, h2, h4⟩
  · rintro ⟨⟨h1, -⟩, h2, h4⟩; exact ⟨⟨h1, h2⟩, h4⟩

/-- **The decomposition.** -/
theorem ZB_decomp (i j : Fin 5) (hij : i ≠ j) (N n : ℕ) (hn : 1 ≤ n) (hnN : n < N) :
    (ZB i j n : ℝ) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N),
        (if S ∣ lf i n ∧ S' ∣ lf j n then (NijB i j S S' : ℝ) else 0)) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        (if PhiB i j (Kd N) e e' g c n then (1 : ℝ) else 0) := by
  have hli := lf_pos i n hn
  have hlj := lf_pos j n hn
  have hBi : lf i n ≤ Bd N := le_trans (lf_le i n) (by unfold Bd; omega)
  have hBj : lf j n ≤ Bd N := le_trans (lf_le j n) (by unfold Bd; omega)
  have hK : 1 ≤ Kd N := by unfold Kd; omega
  rw [ZB_eq i j n hn]; push_cast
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
    calc ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (if S ∣ lf i n ∧ S' ∣ lf j n then (NijB i j S S' : ℝ) else 0)
        = ∑ S ∈ Icc 1 (Kd N), (if S ∣ lf i n then ∑ S' ∈ (lf j n).divisors, (NijB i j S S' : ℝ) else 0) := by
          refine sum_congr rfl (fun S _ => ?_)
          by_cases h : S ∣ lf i n
          · simp only [h, true_and, if_true]
            rw [← sum_filter, hdj]
          · simp only [h, false_and, if_false, sum_const_zero]
      _ = _ := by rw [← sum_filter, hdi]
  · -- large levels
    have hstep : ∀ e ∈ (lf i n).divisors, Kd N < lf i n / e →
        (∑ S' ∈ (lf j n).divisors, (NijB i j (lf i n / e) S' : ℝ)) =
          ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
            (if PhiB i j (Kd N) e e' g c n then (1 : ℝ) else 0) := by
      intro e he hKe
      have hed := Nat.dvd_of_mem_divisors he
      rw [← Nat.sum_div_divisors (lf j n) (fun S' => (NijB i j (lf i n / e) S' : ℝ))]
      have hz : ∀ e' ∈ (lf j n).divisors, ¬ e' ≤ 18 * e → (NijB i j (lf i n / e) (lf j n / e') : ℝ) = 0 := by
        intro e' he' hb
        rw [NijB_zero_of_big i j n e e' hn hed (Nat.dvd_of_mem_divisors he') (by omega)]; simp
      rw [← sum_filter_of_ne (p := fun e' => e' ≤ 18 * e) (fun e' he' hne => by
        by_contra hb; exact hne (hz e' he' hb))]
      have hfe : (Icc 1 (18 * e)).filter (· ∣ lf j n) = (lf j n).divisors.filter (· ≤ 18 * e) := by
        ext e'
        simp only [mem_filter, mem_Icc, Nat.mem_divisors]
        constructor
        · rintro ⟨⟨-, h2⟩, h3⟩; exact ⟨⟨h3, hlj.ne'⟩, h2⟩
        · rintro ⟨⟨h3, -⟩, h2⟩; exact ⟨⟨Nat.pos_of_dvd_of_pos h3 hlj, h2⟩, h3⟩
      rw [← hfe, sum_filter]
      refine sum_congr rfl (fun e' _ => ?_)
      by_cases h' : e' ∣ lf j n
      · simp only [h', if_true]
        rw [NijB_cnt i j hij n e e' (Bd N) hn hed h' hBi]
        unfold PhiB
        simp only [hed, hKe, h', true_and]
      · unfold PhiB
        simp only [h', if_false, false_and, and_false, sum_const_zero]
    rw [sum_filter]
    simp only [not_le]
    rw [← Nat.sum_div_divisors (lf i n) (fun S => if Kd N < S then ∑ S' ∈ (lf j n).divisors,
      (NijB i j S S' : ℝ) else 0)]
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
    have hR : ∀ e ∈ Icc 1 (Ed N), (∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        (if PhiB i j (Kd N) e e' g c n then (1 : ℝ) else 0)) =
        if e ∣ lf i n ∧ Kd N < lf i n / e then ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18,
          ∑ c ∈ Icc 1 (Bd N / e), (if PhiB i j (Kd N) e e' g c n then (1 : ℝ) else 0) else 0 := by
      intro e _
      by_cases h : e ∣ lf i n ∧ Kd N < lf i n / e
      · rw [if_pos h]
      · rw [if_neg h]
        refine sum_eq_zero (fun e' _ => sum_eq_zero (fun g _ => sum_eq_zero (fun c _ => ?_)))
        rw [if_neg]
        unfold PhiB
        exact fun hp => h ⟨hp.1, hp.2.1⟩
    rw [sum_congr rfl hR, ← sum_filter (s := Icc 1 (Ed N)), hfi, sum_filter]
    refine sum_congr rfl (fun e he => ?_)
    by_cases hK' : Kd N < lf i n / e
    · rw [if_pos hK', if_pos hK']
      exact hstep e he hK'
    · rw [if_neg hK', if_neg hK']

end DodAngles.Lemma8bDecompB
