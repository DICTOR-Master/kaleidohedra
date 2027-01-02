import Mathlib
import DodAngles.Lemma8bB
import DodAngles.Lemma8cDecompB
import DodAngles.Lemma8c

/-!
# Lemma 8(b) for `B`, both rays through the same form

As `Lemma8c`, for `Z^B_{ii}` (`lemma8cB`): a small level contributes `≤ 4p′ · 2 · N^B_{ii}(S, S′)`; a tuple
`(e, e′, g, d, c)` contributes `≤ 4p′ · 72` (period `36 lcm(de, de′)`); the tuples number `≤ 108 · B · E · H(B)`.

With Claude (Anthropic).
-/

open Finset Filter Topology
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma8cB

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7X DodAngles.Lemma7BX DodAngles.AnDef
  DodAngles.ZDiv DodAngles.NijEq DodAngles.BnDef DodAngles.NijEqB DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp
  DodAngles.Lemma8bDecompB DodAngles.Lemma8b DodAngles.Lemma8bB DodAngles.Lemma8cDecomp DodAngles.Lemma8cDecompB
  DodAngles.Lemma8c DodAngles.FormulaMixed DodAngles.PerSum

lemma GamB_per_gen (i j : Fin 5) (e e' g c n M : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (hM : e ∣ M) (hM' : e' ∣ M) :
    GamB i j e e' g c (n + 36 * M) ↔ GamB i j e e' g c n := by
  unfold GamB
  obtain ⟨a, -, ha⟩ := lf_add i n (36 * M)
  obtain ⟨b, -, hb⟩ := lf_add j n (36 * M)
  obtain ⟨u, hu⟩ := hM
  obtain ⟨v, hv⟩ := hM'
  have q1 : lf i (n + 36 * M) / e = lf i n / e + 36 * (a * u) := by
    rw [ha, show a * (36 * M) = e * (36 * (a * u)) by rw [hu]; ring, Nat.add_mul_div_left _ _ (by omega)]
  have q2 : lf j (n + 36 * M) / e' = lf j n / e' + 36 * (b * v) := by
    rw [hb, show b * (36 * M) = e' * (36 * (b * v)) by rw [hv]; ring, Nat.add_mul_div_left _ _ (by omega)]
  rw [dvd_shift i e n _ ⟨36 * u, by rw [hu]; ring⟩, dvd_shift j e' n _ ⟨36 * v, by rw [hv]; ring⟩, q1, q2,
    Nat.add_mul_mod_self_left, Nat.add_mul_mod_self_left]

/-- The interval part, one form. -/
def Pin2B (i : Fin 5) (K e e' g d c n : ℕ) : Prop := K < lf i n / e ∧ PinB i i 0 (d * e) (d * e') g c n

noncomputable instance (i : Fin 5) (K e e' g d c n : ℕ) : Decidable (Pin2B i K e e' g d c n) := by
  unfold Pin2B; exact Classical.dec _

lemma Pin2B_convex (i : Fin 5) (K e e' g d c : ℕ) :
    ∀ x y z, x ≤ y → y ≤ z → Pin2B i K e e' g d c x → Pin2B i K e e' g d c z → Pin2B i K e e' g d c y := by
  intro x y z hxy hyz hx hz
  exact ⟨lt_of_lt_of_le hx.1 (Nat.div_le_div_right (lf_mono i hxy)),
    PinB_convex i i 0 (d * e) (d * e') g c x y z hxy hyz hx.2 hz.2⟩

lemma psiB_iff (i : Fin 5) (K e e' g d c n : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (hd : 1 ≤ d) (hc : 1 ≤ c) :
    (1 ≤ n ∧ PsiB i K e e' g d c n) ↔ (Pin2B i K e e' g d c n ∧ GamB i i (d * e) (d * e') g c n) := by
  have h := phiB_iff i i 0 (d * e) (d * e') g c n (Nat.one_le_iff_ne_zero.2 (by positivity))
    (Nat.one_le_iff_ne_zero.2 (by positivity)) hc
  unfold PsiB Pin2B
  constructor
  · rintro ⟨hn, hK, hph⟩
    obtain ⟨h1, h2⟩ := h.1 ⟨hn, hph⟩
    exact ⟨⟨hK, h1⟩, h2⟩
  · rintro ⟨⟨hK, h1⟩, h2⟩
    obtain ⟨hn, hph⟩ := h.2 ⟨h1, h2⟩
    exact ⟨hn, hK, hph⟩

/-- The tuple summand, one form. -/
noncomputable def G3B (p p' r1 r2 s1 s2 : ℕ) (i : Fin 5) (K e e' g d c n : ℕ) : ℝ :=
  if Pin2B i K e e' g d c n then wt p r1 r2 n * (wt p' s1 s2 n *
    (if GamB i i (d * e) (d * e') g c n then (1 : ℝ) else 0)) else 0

/-- **A tuple term, one form.** -/
theorem part2B_same (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i : Fin 5) (K e e' g d c : ℕ)
    (he : 1 ≤ e) (he' : 1 ≤ e') (hd : 1 ≤ d) (N : ℕ) :
    |∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤ 4 * p' * 72 := by
  unfold G3B
  have hde : 1 ≤ d * e := Nat.one_le_iff_ne_zero.2 (by positivity)
  have hde' : 1 ≤ d * e' := Nat.one_le_iff_ne_zero.2 (by positivity)
  set L := Nat.lcm (d * e) (d * e') with hLdef
  have hL : 0 < L := Nat.lcm_pos (by omega) (by omega)
  have hM : 0 < 36 * L := by positivity
  have hper : ∀ n, (if GamB i i (d * e) (d * e') g c (n + 36 * L) then (1 : ℝ) else 0) =
      (if GamB i i (d * e) (d * e') g c n then (1 : ℝ) else 0) := by
    intro n
    rw [if_congr (GamB_per_gen i i (d * e) (d * e') g c n L hde hde' (Nat.dvd_lcm_left _ _)
      (Nat.dvd_lcm_right _ _)) rfl rfl]
  have h36 : Nat.Coprime p 36 := by
    have h2 : Nat.Coprime p 2 := (Nat.coprime_primes hP.prime Nat.prime_two).2 (by have := hP.big; omega)
    have h3 : Nat.Coprime p 3 := (Nat.coprime_primes hP.prime Nat.prime_three).2 (by have := hP.big; omega)
    have : (36 : ℕ) = 2 * (2 * (3 * 3)) := by norm_num
    rw [this]
    exact Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h3 h3))
  have hcz := cop_or_zero_lcm p p' r1 r2 hP i (d * e) (d * e') 36 h36 (fun n => GamB i i (d * e) (d * e') g c n)
    (fun n h => ⟨h.1, h.2.1⟩)
  have := term_bound p p' r1 r2 s1 s2 hP _ (36 * L) hM hper (Pin2B i K e e' g d c) (Pin2B_convex i K e e' g d c) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (36 * L)).filter (fun z => GamB i i (d * e) (d * e') g c z)).card ≤
      ((range (36 * L)).filter (fun z => L ∣ lf i z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, Nat.lcm_dvd hz.2.1 hz.2.2.1⟩)
  have hc := support_same i L 36 hL
  have : (((range (36 * L)).filter (fun z => GamB i i (d * e) (d * e') g c z)).card : ℝ) ≤ 72 := by
    exact_mod_cast (show _ ≤ 72 by omega)
  have hp' : (0 : ℝ) ≤ 4 * p' := by positivity
  nlinarith

/-- One cofactor `e`, from any bound `C3` on the tuple terms. -/
lemma tuple_boundB_gen (p p' r1 r2 s1 s2 : ℕ) (C3 : ℝ) (hC3p : 0 ≤ C3) (i : Fin 5) (K B N e : ℕ) (he1 : 1 ≤ e)
    (hB1 : 1 ≤ B) (h3 : ∀ e' g d c, 1 ≤ e' → 1 ≤ d → |∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤ C3) :
    |∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (B / e),
      mu' d * ∑ c ∈ Icc 1 (B / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤
      108 * C3 * (B : ℝ) * (1 + Real.log B) := by
  have he : 1 ≤ e ∧ True := ⟨he1, trivial⟩
  have he0 : (0 : ℝ) < e := by exact_mod_cast he.1
  -- one `d`
  have hd1 : ∀ e' ∈ Icc 1 (18 * e), ∀ g ∈ Nat.divisors 18, ∀ d ∈ Icc 1 (B / e),
      |mu' d * ∑ c ∈ Icc 1 (B / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤
      C3 * ((B : ℝ) / (d * e)) := by
    intro e' he' g _ d hd
    rw [mem_Icc] at he' hd
    have hmu : |mu' d| ≤ 1 := by
      unfold mu'; split_ifs
      · have := ArithmeticFunction.abs_moebius_le_one (n := d)
        exact_mod_cast this
      · simp
    rw [abs_mul]
    have hsum : |∑ c ∈ Icc 1 (B / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤
        (B / (d * e) : ℕ) * C3 := by
      refine le_trans (abs_sum_le_sum_abs _ _) ?_
      refine le_trans (sum_le_sum (fun c _ => h3 e' g d c he'.1 hd.1)) ?_
      rw [sum_const, Nat.card_Icc, nsmul_eq_mul, add_tsub_cancel_right]
    have hdiv : ((B / (d * e) : ℕ) : ℝ) ≤ (B : ℝ) / (d * e) := by
      have := Nat.cast_div_le (m := B) (n := d * e) (α := ℝ); push_cast at this; exact this
    calc |mu' d| * |∑ c ∈ Icc 1 (B / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n|
        ≤ 1 * ((B / (d * e) : ℕ) * C3) := mul_le_mul hmu hsum (abs_nonneg _) zero_le_one
      _ ≤ C3 * ((B : ℝ) / (d * e)) := by nlinarith
  calc _ ≤ ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (B / e),
        C3 * ((B : ℝ) / (d * e)) := by
        refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun e' he' => ?_))
        refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun g hg => ?_))
        refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun d hd => hd1 e' he' g hg d hd))
    _ = ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18,
        C3 * ((B : ℝ) / e) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d := by
        refine sum_congr rfl (fun _ _ => sum_congr rfl (fun _ _ => ?_))
        rw [mul_sum]
        refine sum_congr rfl (fun d hd => ?_)
        rw [mem_Icc] at hd
        have : (0 : ℝ) < d := by exact_mod_cast hd.1
        field_simp
    _ = (18 * e : ℕ) * (6 * (C3 * ((B : ℝ) / e) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d)) := by
        simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
          show (Nat.divisors 18).card = 6 by decide]
        push_cast; ring
    _ ≤ 108 * C3 * (B : ℝ) * (1 + Real.log (B)) := by
        have hh := harm_le (B / e) (B) (Nat.div_le_self _ _)
        have hsum0 : 0 ≤ ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d := sum_nonneg (fun _ _ => by positivity)
        push_cast
        have hBp : (0 : ℝ) ≤ B := Nat.cast_nonneg _
        have : (18 * (e : ℝ)) * (6 * (C3 * ((B : ℝ) / e) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d)) =
            108 * C3 * (B : ℝ) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d := by
          field_simp; ring
        rw [this]
        exact mul_le_mul_of_nonneg_left hh (mul_nonneg (mul_nonneg (by norm_num) hC3p) hBp)

/-- **One cofactor `e`.** -/
lemma tuple_boundB (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i : Fin 5) (K B N e : ℕ) (he1 : 1 ≤ e)
    (hB1 : 1 ≤ B) :
    |∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (B / e),
      mu' d * ∑ c ∈ Icc 1 (B / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤
      108 * (4 * p' * 72) * (B : ℝ) * (1 + Real.log B) :=
  tuple_boundB_gen p p' r1 r2 s1 s2 _ (by positivity) i K B N e he1 hB1
    (fun e' g d c he' hd => part2B_same p p' r1 r2 s1 s2 hP i K e e' g d c he1 he' hd N)

set_option maxHeartbeats 1000000 in
/-- Lemma 8(b) for one form, from any bounds `C1`, `C3` on the terms (`|wt| ≤ 1` for both weights). -/
theorem lemma8cB_core (i : Fin 5) (p p' r1 r2 s1 s2 : ℕ) (C1 C3 : ℝ) (hC1p : 0 ≤ C1) (hC3p : 0 ≤ C3)
    (h1 : ∀ N S S', 1 ≤ S → 1 ≤ S' → |∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ C1)
    (h3 : ∀ N K e e' g d c, 1 ≤ e → 1 ≤ e' → 1 ≤ d →
      |∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i K e e' g d c n| ≤ C3) :
    FormulaMixed.Small (mixD (fun n => (ZB i i n : ℝ)) p p' r1 r2 s1 s2) := by
  have hZ0 : (0 : ℝ) ≤ (ZB i i 0 : ℝ) := Nat.cast_nonneg _
  refine small_of_sqrt_log _ ((ZB i i 0 : ℝ) + 456 * C1 + 972 * C3) (by linarith) ?_
  filter_upwards [eventually_ge_atTop 1] with N hN
  set F : ℕ → ℝ := fun n => wt p r1 r2 n * (wt p' s1 s2 n * (ZB i i n : ℝ)) with hF
  rw [mixD_weight]
  have hsplit : ∑ n ∈ range N, F n = ∑ n ∈ range N, (if 1 ≤ n then F n else 0) + F 0 := by
    rw [← sum_filter_add_sum_filter_not (range N) (fun n => 1 ≤ n), sum_filter]
    congr 1
    have : (range N).filter (fun n => ¬ 1 ≤ n) = {0} := by
      ext n; simp only [mem_filter, mem_range, mem_singleton]; omega
    rw [this, sum_singleton]
  have hpt : ∀ n ∈ range N, (if 1 ≤ n then F n else 0) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i i S S' : ℝ) * G1 p p' r1 r2 s1 s2 i i S S' n) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), G3B p p' r1 r2 s1 s2 i (Kd N) e e' g d c n := by
    intro n hnN
    rw [mem_range] at hnN
    by_cases hn : 1 ≤ n
    · rw [if_pos hn, hF]
      simp only
      rw [ZB_decomp_same i N n hn hnN, mul_add, mul_add]
      congr 1
      · simp only [mul_sum]
        refine sum_congr rfl (fun S _ => sum_congr rfl (fun S' _ => ?_))
        unfold G1; simp only [if_pos hn]
        split_ifs <;> ring
      · simp only [mul_sum]
        refine sum_congr rfl (fun e he => sum_congr rfl (fun e' he' => sum_congr rfl (fun g _ =>
          sum_congr rfl (fun d hd => ?_))))
        rw [mem_Icc] at he he' hd
        refine sum_congr rfl (fun c hc => ?_)
        rw [mem_Icc] at hc
        unfold G3B
        have hiff := psiB_iff i (Kd N) e e' g d c n he.1 he'.1 hd.1 hc.1
        by_cases hph : PsiB i (Kd N) e e' g d c n
        · obtain ⟨h1, h2⟩ := hiff.1 ⟨hn, hph⟩
          rw [if_pos hph, if_pos h1, if_pos h2]; ring
        · rw [if_neg hph]
          by_cases h1 : Pin2B i (Kd N) e e' g d c n
          · have h2 : ¬ GamB i i (d * e) (d * e') g c n := fun h2 => hph (hiff.2 ⟨h1, h2⟩).2
            simp only [if_pos h1, if_neg h2, mul_zero]
          · rw [if_neg h1]; ring
    · rw [if_neg hn]
      have z1 : ∀ S S', G1 p p' r1 r2 s1 s2 i i S S' n = 0 := fun S S' => by unfold G1; simp only [if_neg hn]
      have z3 : ∀ e e' g d c, G3B p p' r1 r2 s1 s2 i (Kd N) e e' g d c n = 0 := fun e e' g d c => by
        unfold G3B; rw [if_neg (fun h => hn h.2.1)]
      simp only [z1, z3, mul_zero, sum_const_zero, add_zero]
  rw [hsplit, sum_congr rfl hpt, sum_add_distrib]
  have hs1 : ∑ n ∈ range N, ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N),
      (NijB i i S S' : ℝ) * G1 p p' r1 r2 s1 s2 i i S S' n =
      ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i i S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n := by
    rw [sum_comm]; refine sum_congr rfl (fun S _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun S' _ => ?_)
    rw [mul_sum]
  have hs2 : ∑ n ∈ range N, ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18,
      ∑ d ∈ Icc 1 (Bd N / e), mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)),
        G3B p p' r1 r2 s1 s2 i (Kd N) e e' g d c n =
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i (Kd N) e e' g d c n := by
    rw [sum_comm]; refine sum_congr rfl (fun e _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun e' _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun g _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun d _ => ?_)
    rw [← mul_sum, sum_comm]
  rw [hs1, hs2]
  have b0 : |F 0| ≤ (ZB i i 0 : ℝ) := by
    show |wt p r1 r2 0 * (wt p' s1 s2 0 * (ZB i i 0 : ℝ))| ≤ _
    have h1 := wt_abs_le p r1 r2 0
    have h2 := wt_abs_le p' s1 s2 0
    generalize (ZB i i 0 : ℝ) = z at hZ0 ⊢
    rw [abs_mul, abs_mul, abs_of_nonneg hZ0]
    calc |wt p r1 r2 0| * (|wt p' s1 s2 0| * z) ≤ 1 * (1 * z) :=
          mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hZ0) (mul_nonneg (abs_nonneg _) hZ0) zero_le_one
      _ = z := by ring
  have b1 : |∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i i S S' : ℝ) *
      ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ 114 * C1 * (Kd N : ℝ) ^ 3 := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ S ∈ Icc 1 (Kd N), |∑ S' ∈ Icc 1 (Bd N), (NijB i i S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ C1 * (114 * (Kd N : ℝ) ^ 2) := by
      intro S hS
      rw [mem_Icc] at hS
      refine le_trans (abs_sum_le_sum_abs _ _) ?_
      have h1 : ∀ S' ∈ Icc 1 (Bd N), |(NijB i i S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤
          C1 * (NijB i i S S' : ℝ) := by
        intro S' hS'
        rw [mem_Icc] at hS'
        rw [abs_mul, abs_of_nonneg (Nat.cast_nonneg _ : (0 : ℝ) ≤ NijB i i S S'), mul_comm]
        exact mul_le_mul_of_nonneg_right (h1 N S S' hS.1 hS'.1) (Nat.cast_nonneg _)
      refine le_trans (sum_le_sum h1) ?_
      rw [← mul_sum]
      have h2 := sumNijB_le i i S (Bd N)
      have h3 : (S : ℝ) ≤ Kd N := by exact_mod_cast hS.2
      have h4 : (0 : ℝ) ≤ S := Nat.cast_nonneg _
      have h5 : 114 * (S : ℝ) ^ 2 ≤ 114 * (Kd N : ℝ) ^ 2 := by nlinarith
      exact mul_le_mul_of_nonneg_left (le_trans h2 h5) hC1p
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  have hLB : (0 : ℝ) ≤ 1 + Real.log (Bd N) := by
    have : (1 : ℝ) ≤ Bd N := by unfold Bd; push_cast; linarith
    have := Real.log_nonneg this; linarith
  have b2 : |∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
      mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i (Kd N) e e' g d c n| ≤
      108 * C3 * (Bd N : ℝ) * (1 + Real.log (Bd N)) * (Ed N : ℝ) := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ e ∈ Icc 1 (Ed N), |∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (Bd N / (d * e)), ∑ n ∈ range N, G3B p p' r1 r2 s1 s2 i (Kd N) e e' g d c n| ≤
        108 * C3 * (Bd N : ℝ) * (1 + Real.log (Bd N)) := by
      intro e he
      rw [mem_Icc] at he
      exact tuple_boundB_gen p p' r1 r2 s1 s2 C3 hC3p i (Kd N) (Bd N) N e he.1 (by unfold Bd; omega)
        (fun e' g d c he' hd => h3 N (Kd N) e e' g d c he.1 he' hd)
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  -- the final inequality
  have hK0 : (0 : ℝ) < Kd N := by unfold Kd; positivity
  have hKc : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
  have hs := Nat.sqrt_le N
  have hsR : (Nat.sqrt N : ℝ) * Nat.sqrt N ≤ N := by exact_mod_cast hs
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have hK2 : (Kd N : ℝ) ^ 2 ≤ 2 * ((N : ℝ) + 1) := by
    rw [hKc]; nlinarith [sq_nonneg ((Nat.sqrt N : ℝ) - 1)]
  have hB : (Bd N : ℝ) = 2 * N + 3 := by unfold Bd; push_cast; ring
  have hE : (Ed N : ℝ) * Kd N ≤ Bd N := by
    unfold Ed; exact_mod_cast Nat.div_mul_le_self (Bd N) (Kd N)
  rw [← hB, ← hKc, le_div_iff₀ hK0]
  have hBp : (0 : ℝ) ≤ Bd N := Nat.cast_nonneg _
  have k4 : (Kd N : ℝ) ^ 4 ≤ 4 * ((N : ℝ) + 1) ^ 2 := by
    have := pow_le_pow_left₀ (sq_nonneg _) hK2 2
    nlinarith
  have bb : (Bd N : ℝ) * ((Ed N : ℝ) * Kd N) ≤ 9 * ((N : ℝ) + 1) ^ 2 := by
    have := mul_le_mul_of_nonneg_left hE hBp
    nlinarith
  have kk : (Kd N : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by nlinarith
  set LB := 1 + Real.log (Bd N) with hLBdef
  have hLB1 : 1 ≤ LB := by
    have : (1 : ℝ) ≤ Bd N := by rw [hB]; linarith
    have := Real.log_nonneg this; rw [hLBdef]; linarith
  have hN0 : (0 : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by positivity
  calc _ ≤ (114 * C1 * (Kd N : ℝ) ^ 3 + 108 * C3 * (Bd N : ℝ) * LB * (Ed N : ℝ) + (ZB i i 0 : ℝ)) * Kd N :=
        mul_le_mul_of_nonneg_right (abs3 _ _ _ _ _ _ b1 b2 b0) hK0.le
    _ = 114 * C1 * (Kd N : ℝ) ^ 4 + 108 * C3 * LB * ((Bd N : ℝ) * ((Ed N : ℝ) * Kd N)) +
          (ZB i i 0 : ℝ) * Kd N := by ring
    _ ≤ 114 * C1 * (4 * ((N : ℝ) + 1) ^ 2 * LB) + 108 * C3 * LB * (9 * ((N : ℝ) + 1) ^ 2) +
          (ZB i i 0 : ℝ) * (((N : ℝ) + 1) ^ 2 * LB) := by
        refine add_le_add (add_le_add ?_ ?_) ?_
        · exact mul_le_mul_of_nonneg_left (by nlinarith) (mul_nonneg (by norm_num) hC1p)
        · exact mul_le_mul_of_nonneg_left bb (mul_nonneg (mul_nonneg (by norm_num) hC3p) (by linarith))
        · exact mul_le_mul_of_nonneg_left (by nlinarith) hZ0
    _ = ((ZB i i 0 : ℝ) + 456 * C1 + 972 * C3) * ((N : ℝ) + 1) ^ 2 * LB := by ring

/-- **Lemma 8(b)**, both rays through one form. -/
theorem lemma8cB (i : Fin 5) (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) :
    FormulaMixed.Small (mixD (fun n => (ZB i i n : ℝ)) p p' r1 r2 s1 s2) :=
  lemma8cB_core i p p' r1 r2 s1 s2 (4 * p' * 2) (4 * p' * 72) (by positivity) (by positivity)
    (fun N S S' hS hS' => part1_same p p' r1 r2 s1 s2 hP i S S' hS hS' N)
    (fun N K e e' g d c he he' hd => part2B_same p p' r1 r2 s1 s2 hP i K e e' g d c he he' hd N)

end DodAngles.Lemma8cB
