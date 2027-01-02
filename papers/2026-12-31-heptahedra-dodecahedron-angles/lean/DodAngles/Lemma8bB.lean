import Mathlib
import DodAngles.Lemma8bDecompB
import DodAngles.Lemma8b

/-!
# Lemma 8(b) for `B`, two different forms

As `Lemma8b`, for `Z^B_{ij}` (`lemma8bB`): the condition `Φ_B` splits into an interval part in `n` (the affine
inequalities `5S + c + 1 ≤ gS′`, `gS′ + c + 1 ≤ 6S`) and a part of period `36ee′` (`phiB_iff`, `GamB_per`). Small
levels: `≤ 4p′ · 24 · 114 K³`; cofactor tuples: `≤ 4p′ · 864 · 108 · B · E`.

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.Lemma8bB

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7X DodAngles.Lemma7BX DodAngles.AnDef
  DodAngles.ZDiv DodAngles.NijEq DodAngles.BnDef DodAngles.NijEqB DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp
  DodAngles.Lemma8bDecompB DodAngles.Lemma8b DodAngles.FormulaTerm DodAngles.FormulaMixed DodAngles.PerSum

/-- The periodic part of the condition. -/
def GamB (i j : Fin 5) (e e' g c n : ℕ) : Prop :=
  e ∣ lf i n ∧ e' ∣ lf j n ∧
    QBX i j ((lf i n / e) % 36) (((g % 36) * ((lf j n / e') % 36) + 31 * ((lf i n / e) % 36)) % 36) g c

instance (i j : Fin 5) (e e' g c n : ℕ) : Decidable (GamB i j e e' g c n) := by unfold GamB; infer_instance

/-- The interval part of the condition. -/
def PinB (i j : Fin 5) (K e e' g c n : ℕ) : Prop :=
  1 ≤ n ∧ K < lf i n / e ∧ (c + 1 : ℝ) + 5 * ((lf i n : ℝ) / e) ≤ g * ((lf j n : ℝ) / e') ∧
    (c : ℝ) + 1 + g * ((lf j n : ℝ) / e') ≤ 6 * ((lf i n : ℝ) / e)

noncomputable instance (i j : Fin 5) (K e e' g c n : ℕ) : Decidable (PinB i j K e e' g c n) := by
  unfold PinB; exact Classical.dec _

lemma PinB_convex (i j : Fin 5) (K e e' g c : ℕ) :
    ∀ x y z, x ≤ y → y ≤ z → PinB i j K e e' g c x → PinB i j K e e' g c z → PinB i j K e e' g c y := by
  intro x y z hxy hyz hx hz
  obtain ⟨hx1, hx2, hx3, hx4⟩ := hx
  obtain ⟨hz1, hz2, hz3, hz4⟩ := hz
  refine ⟨by omega, lt_of_lt_of_le hx2 (Nat.div_le_div_right (lf_mono i hxy)), ?_, ?_⟩
  · have := aff_convex (fun n => g * ((lf j n : ℝ) / e') - ((c + 1 : ℝ) + 5 * ((lf i n : ℝ) / e)))
      (g * Aco j / e' - 5 * Aco i / e) (fun m n => by simp only [lf_real]; ring) x y z hxy hyz
      (by beta_reduce; linarith) (by beta_reduce; linarith)
    beta_reduce at this; linarith
  · have := aff_convex (fun n => 6 * ((lf i n : ℝ) / e) - ((c : ℝ) + 1 + g * ((lf j n : ℝ) / e')))
      (6 * Aco i / e - g * Aco j / e') (fun m n => by simp only [lf_real]; ring) x y z hxy hyz
      (by beta_reduce; linarith) (by beta_reduce; linarith)
    beta_reduce at this; linarith

lemma R_modB (g S S' : ℕ) (h : 5 * S ≤ g * S') :
    (g * S' - 5 * S) % 36 = ((g % 36) * (S' % 36) + 31 * (S % 36)) % 36 := by
  have h1 : (g * S' - 5 * S) % 36 = (g * S' + 31 * S) % 36 := by
    generalize g * S' = T at h ⊢; omega
  rw [h1]
  exact Nat.ModEq.add (Nat.ModEq.mul (Nat.mod_modEq g 36).symm (Nat.mod_modEq S' 36).symm)
    (Nat.ModEq.mul_left 31 (Nat.mod_modEq S 36).symm)

/-- **The condition splits.** -/
lemma phiB_iff (i j : Fin 5) (K e e' g c n : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (hc : 1 ≤ c) :
    (1 ≤ n ∧ PhiB i j K e e' g c n) ↔ (PinB i j K e e' g c n ∧ GamB i j e e' g c n) := by
  have hre : ((e : ℕ) : ℝ) ≠ 0 := by positivity
  have hre' : ((e' : ℕ) : ℝ) ≠ 0 := by positivity
  unfold PhiB PinB GamB
  constructor
  · rintro ⟨hn, hd, hK, hd', hm, hq⟩
    have c1 : (lf i n : ℝ) / e = ((lf i n / e : ℕ) : ℝ) := (Nat.cast_div hd hre).symm
    have c2 : (lf j n : ℝ) / e' = ((lf j n / e' : ℕ) : ℝ) := (Nat.cast_div hd' hre').symm
    rw [c1, c2]
    generalize lf i n / e = S at hK hm hq ⊢
    generalize lf j n / e' = S' at hm hq ⊢
    unfold mB at hm
    have hT : c + 1 + 5 * S ≤ g * S' ∧ c + 1 + g * S' ≤ 6 * S := by
      generalize g * S' = T at hm ⊢; omega
    refine ⟨⟨hn, hK, ?_, ?_⟩, hd, hd', ?_⟩
    · have : ((c + 1 + 5 * S : ℕ) : ℝ) ≤ ((g * S' : ℕ) : ℝ) := by exact_mod_cast hT.1
      push_cast at this; linarith
    · have : ((c + 1 + g * S' : ℕ) : ℝ) ≤ ((6 * S : ℕ) : ℝ) := by exact_mod_cast hT.2
      push_cast at this; linarith
    · rw [QBX_mod] at hq
      rwa [R_modB g S S' (by omega)] at hq
  · rintro ⟨⟨hn, hK, h3, h4⟩, hd, hd', hq⟩
    have c1 : (lf i n : ℝ) / e = ((lf i n / e : ℕ) : ℝ) := (Nat.cast_div hd hre).symm
    have c2 : (lf j n : ℝ) / e' = ((lf j n / e' : ℕ) : ℝ) := (Nat.cast_div hd' hre').symm
    rw [c1, c2] at h3 h4
    generalize lf i n / e = S at hK h3 h4 hq ⊢
    generalize lf j n / e' = S' at h3 h4 hq ⊢
    have hT1 : c + 1 + 5 * S ≤ g * S' := by
      have : ((c + 1 + 5 * S : ℕ) : ℝ) ≤ ((g * S' : ℕ) : ℝ) := by push_cast; linarith
      exact_mod_cast this
    have hT2 : c + 1 + g * S' ≤ 6 * S := by
      have : ((c + 1 + g * S' : ℕ) : ℝ) ≤ ((6 * S : ℕ) : ℝ) := by push_cast; linarith
      exact_mod_cast this
    refine ⟨hn, hd, hK, hd', ?_, ?_⟩
    · unfold mB; generalize g * S' = T at hT1 hT2 ⊢; omega
    · rw [QBX_mod, R_modB g S S' (by omega)]; exact hq

lemma GamB_per (i j : Fin 5) (e e' g c n : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') :
    GamB i j e e' g c (n + 36 * (e * e')) ↔ GamB i j e e' g c n := by
  unfold GamB
  obtain ⟨a, -, ha⟩ := lf_add i n (36 * (e * e'))
  obtain ⟨b, -, hb⟩ := lf_add j n (36 * (e * e'))
  have q1 : lf i (n + 36 * (e * e')) / e = lf i n / e + 36 * (a * e') := by
    rw [ha, show a * (36 * (e * e')) = e * (36 * (a * e')) by ring, Nat.add_mul_div_left _ _ (by omega)]
  have q2 : lf j (n + 36 * (e * e')) / e' = lf j n / e' + 36 * (b * e) := by
    rw [hb, show b * (36 * (e * e')) = e' * (36 * (b * e)) by ring, Nat.add_mul_div_left _ _ (by omega)]
  rw [dvd_shift i e n _ ⟨36 * e', by ring⟩, dvd_shift j e' n _ ⟨36 * e, by ring⟩, q1, q2,
    Nat.add_mul_mod_self_left, Nat.add_mul_mod_self_left]

/-- **A cofactor term.** -/
theorem part2B_term (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (hij : i ≠ j)
    (K e e' g c : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (N : ℕ) :
    |∑ n ∈ range N, (if PinB i j K e e' g c n then wt p r1 r2 n * (wt p' s1 s2 n *
      (if GamB i j e e' g c n then (1 : ℝ) else 0)) else 0)| ≤ 4 * p' * 864 := by
  have hM : 0 < 36 * (e * e') := by positivity
  have hper : ∀ n, (if GamB i j e e' g c (n + 36 * (e * e')) then (1 : ℝ) else 0) =
      (if GamB i j e e' g c n then (1 : ℝ) else 0) := by
    intro n; rw [if_congr (GamB_per i j e e' g c n he he') rfl rfl]
  have hcz : Nat.Coprime p (36 * (e * e')) ∨
      ∀ n, wt p r1 r2 n * (if GamB i j e e' g c n then (1 : ℝ) else 0) = 0 := by
    rcases coprime_or_zero p p' r1 r2 hP i j e e' 36 (fun n => GamB i j e e' g c n)
      (fun n h => ⟨h.1, h.2.1⟩) with h | h | h
    · exact Or.inl h
    · exfalso; apply h
      have h2 : Nat.Coprime p 2 := (Nat.coprime_primes hP.prime Nat.prime_two).2 (by have := hP.big; omega)
      have h3 : Nat.Coprime p 3 := (Nat.coprime_primes hP.prime Nat.prime_three).2 (by have := hP.big; omega)
      have : (36 : ℕ) = 2 * (2 * (3 * 3)) := by norm_num
      rw [this]
      exact Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h3 h3))
    · exact Or.inr h
  have := term_bound p p' r1 r2 s1 s2 hP _ (36 * (e * e')) hM hper (PinB i j K e e' g c)
    (PinB_convex i j K e e' g c) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (36 * (e * e'))).filter (fun z => GamB i j e e' g c z)).card ≤
      ((range (36 * (e * e'))).filter (fun z => e ∣ lf i z ∧ e' ∣ lf j z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, hz.2.1, hz.2.2.1⟩)
  have hc := support_count i j hij e e' 36 he he'
  have : (((range (36 * (e * e'))).filter (fun z => GamB i j e e' g c z)).card : ℝ) ≤ 864 := by
    exact_mod_cast (show _ ≤ 864 by omega)
  have hp' : (0 : ℝ) ≤ 4 * p' := by positivity
  nlinarith

/-! ### Assembly -/

lemma sumNijB_le (i j : Fin 5) (S B : ℕ) : ∑ S' ∈ Icc 1 B, (NijB i j S S' : ℝ) ≤ 114 * (S : ℝ) ^ 2 := by
  have h0 : ∀ S' ∈ Icc 1 B, (NijB i j S S' : ℝ) ≠ 0 → S' < 6 * S := by
    intro S' _ h
    have hNB : NB S S' ≠ 0 := fun h0 => h (by
      have := NijB_le_NB i j S S'; rw [h0] at this; simp [Nat.le_zero.1 this])
    exact (NB_ratio S S' hNB).2
  rw [← sum_filter_of_ne (p := fun S' => S' < 6 * S) h0]
  have hb : ∀ S' ∈ (Icc 1 B).filter (fun S' => S' < 6 * S), (NijB i j S S' : ℝ) ≤ 19 * S := by
    intro S' _
    exact_mod_cast le_trans (NijB_le_NB i j S S') (NB_le S S')
  refine le_trans (sum_le_sum hb) ?_
  rw [sum_const, nsmul_eq_mul]
  have hc : ((Icc 1 B).filter (fun S' => S' < 6 * S)).card ≤ 6 * S := by
    calc _ ≤ (range (6 * S)).card := card_le_card (fun S' h => by
            simp only [mem_filter] at h; exact mem_range.2 h.2)
      _ = 6 * S := card_range _
  have : (((Icc 1 B).filter (fun S' => S' < 6 * S)).card : ℝ) ≤ 6 * S := by exact_mod_cast hc
  have hS : (0 : ℝ) ≤ S := by positivity
  nlinarith

/-- The cofactor summand. -/
noncomputable def G2B (p p' r1 r2 s1 s2 : ℕ) (i j : Fin 5) (K e e' g c n : ℕ) : ℝ :=
  if PinB i j K e e' g c n then wt p r1 r2 n * (wt p' s1 s2 n * (if GamB i j e e' g c n then (1 : ℝ) else 0)) else 0

lemma G2B_bound (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (hij : i ≠ j) (K e e' g c : ℕ)
    (he : 1 ≤ e) (he' : 1 ≤ e') (N : ℕ) : |∑ n ∈ range N, G2B p p' r1 r2 s1 s2 i j K e e' g c n| ≤ 4 * p' * 864 := by
  unfold G2B; exact part2B_term p p' r1 r2 s1 s2 hP i j hij K e e' g c he he' N

set_option maxHeartbeats 1000000 in
/-- **Lemma 8(b)**, two different forms. -/
theorem lemma8bB (i j : Fin 5) (hij : i ≠ j) (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) :
    Small (mixD (fun n => (ZB i j n : ℝ)) p p' r1 r2 s1 s2) := by
  set C1 : ℝ := 4 * p' * 24 with hC1
  set C2 : ℝ := 4 * p' * 864 with hC2
  have hC1p : 0 ≤ C1 := by positivity
  have hC2p : 0 ≤ C2 := by positivity
  refine small_of_sqrt _ ((ZB i j 0 : ℝ) + 456 * C1 + 972 * C2) ?_
  filter_upwards [eventually_ge_atTop 1] with N hN
  set F : ℕ → ℝ := fun n => wt p r1 r2 n * (wt p' s1 s2 n * (ZB i j n : ℝ)) with hF
  rw [mixD_weight]
  -- the term `n = 0`
  have hsplit : ∑ n ∈ range N, F n = ∑ n ∈ range N, (if 1 ≤ n then F n else 0) + F 0 := by
    rw [← sum_filter_add_sum_filter_not (range N) (fun n => 1 ≤ n), sum_filter]
    congr 1
    have : (range N).filter (fun n => ¬ 1 ≤ n) = {0} := by
      ext n; simp only [mem_filter, mem_range, mem_singleton]; omega
    rw [this, sum_singleton]
  -- pointwise decomposition
  have hpt : ∀ n ∈ range N, (if 1 ≤ n then F n else 0) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) * G1 p p' r1 r2 s1 s2 i j S S' n) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n := by
    intro n hnN
    rw [mem_range] at hnN
    by_cases hn : 1 ≤ n
    · rw [if_pos hn, hF]
      simp only
      rw [ZB_decomp i j hij N n hn hnN, mul_add, mul_add]
      congr 1
      · simp only [mul_sum]
        refine sum_congr rfl (fun S _ => sum_congr rfl (fun S' _ => ?_))
        unfold G1; simp only [if_pos hn]
        split_ifs <;> ring
      · simp only [mul_sum]
        refine sum_congr rfl (fun e he => sum_congr rfl (fun e' he' => sum_congr rfl (fun g _ =>
          sum_congr rfl (fun c hc => ?_))))
        rw [mem_Icc] at he he' hc
        unfold G2B
        have hiff := phiB_iff i j (Kd N) e e' g c n he.1 he'.1 hc.1
        by_cases hph : PhiB i j (Kd N) e e' g c n
        · obtain ⟨h1, h2⟩ := hiff.1 ⟨hn, hph⟩
          rw [if_pos hph, if_pos h1, if_pos h2]
        · rw [if_neg hph]
          by_cases h1 : PinB i j (Kd N) e e' g c n
          · have h2 : ¬ GamB i j e e' g c n := fun h2 => hph (hiff.2 ⟨h1, h2⟩).2
            simp only [if_pos h1, if_neg h2, mul_zero]
          · rw [if_neg h1]; ring
    · rw [if_neg hn]
      have z1 : ∀ S S', G1 p p' r1 r2 s1 s2 i j S S' n = 0 := fun S S' => by unfold G1; simp only [if_neg hn]
      have z2 : ∀ e e' g c, G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n = 0 := fun e e' g c => by
        unfold G2B; rw [if_neg (fun h => hn h.1)]
      simp only [z1, z2, mul_zero, sum_const_zero, add_zero]
  rw [hsplit, sum_congr rfl hpt, sum_add_distrib]
  -- swap the sums
  have hs1 : ∑ n ∈ range N, ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) * G1 p p' r1 r2 s1 s2 i j S S' n =
      ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n := by
    rw [sum_comm]; refine sum_congr rfl (fun S _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun S' _ => ?_)
    rw [mul_sum]
  have hs2 : ∑ n ∈ range N, ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18,
      ∑ c ∈ Icc 1 (Bd N / e), G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n =
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        ∑ n ∈ range N, G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n := by
    rw [sum_comm]; refine sum_congr rfl (fun e _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun e' _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun g _ => ?_)
    rw [sum_comm]
  rw [hs1, hs2]
  -- bounds
  have hZ0 : (0 : ℝ) ≤ (ZB i j 0 : ℝ) := Nat.cast_nonneg _
  have b0 : |F 0| ≤ (ZB i j 0 : ℝ) := by
    show |wt p r1 r2 0 * (wt p' s1 s2 0 * (ZB i j 0 : ℝ))| ≤ _
    have h1 := wt_abs_le p r1 r2 0
    have h2 := wt_abs_le p' s1 s2 0
    generalize (ZB i j 0 : ℝ) = z at hZ0 ⊢
    rw [abs_mul, abs_mul, abs_of_nonneg hZ0]
    calc |wt p r1 r2 0| * (|wt p' s1 s2 0| * z) ≤ 1 * (1 * z) :=
          mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hZ0) (by positivity) zero_le_one
      _ = z := by ring
  have b1 : |∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤
      114 * C1 * (Kd N : ℝ) ^ 3 := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ S ∈ Icc 1 (Kd N), |∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤
        C1 * (114 * (Kd N : ℝ) ^ 2) := by
      intro S hS
      rw [mem_Icc] at hS
      refine le_trans (abs_sum_le_sum_abs _ _) ?_
      have h1 : ∀ S' ∈ Icc 1 (Bd N), |(NijB i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤
          C1 * (NijB i j S S' : ℝ) := by
        intro S' hS'
        rw [mem_Icc] at hS'
        rw [abs_mul, abs_of_nonneg (Nat.cast_nonneg _ : (0 : ℝ) ≤ NijB i j S S'), mul_comm]
        exact mul_le_mul_of_nonneg_right (G1_bound p p' r1 r2 s1 s2 hP i j hij S S' hS.1 hS'.1 N)
          (Nat.cast_nonneg _)
      refine le_trans (sum_le_sum h1) ?_
      rw [← mul_sum]
      have h2 := sumNijB_le i j S (Bd N)
      have h3 : (S : ℝ) ≤ Kd N := by exact_mod_cast hS.2
      have h4 : (0 : ℝ) ≤ S := Nat.cast_nonneg _
      have h5 : 114 * (S : ℝ) ^ 2 ≤ 114 * (Kd N : ℝ) ^ 2 := by nlinarith
      exact mul_le_mul_of_nonneg_left (le_trans h2 h5) hC1p
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  have b2 : |∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
      ∑ n ∈ range N, G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n| ≤ 108 * C2 * (Bd N : ℝ) * (Ed N : ℝ) := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ e ∈ Icc 1 (Ed N), |∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        ∑ n ∈ range N, G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n| ≤ 108 * C2 * (Bd N : ℝ) := by
      intro e he
      rw [mem_Icc] at he
      have hterm : ∀ e' ∈ Icc 1 (18 * e), ∀ g ∈ Nat.divisors 18, ∀ c ∈ Icc 1 (Bd N / e),
          |∑ n ∈ range N, G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n| ≤ C2 := by
        intro e' he' g _ c _
        rw [mem_Icc] at he'
        exact G2B_bound p p' r1 r2 s1 s2 hP i j hij (Kd N) e e' g c he.1 he'.1 N
      calc _ ≤ ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e), C2 := by
            refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun e' he' => ?_))
            refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun g hg => ?_))
            refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun c hc => hterm e' he' g hg c hc))
        _ = (18 * e : ℕ) * (6 * ((Bd N / e : ℕ) * C2)) := by
            simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
              show (Nat.divisors 18).card = 6 by decide]
            push_cast; ring
        _ ≤ 108 * C2 * (Bd N : ℝ) := by
            have h1 : e * (Bd N / e) ≤ Bd N := Nat.mul_div_le (Bd N) e
            have h2 : ((e * (Bd N / e) : ℕ) : ℝ) ≤ ((Bd N : ℕ) : ℝ) := by exact_mod_cast h1
            push_cast at h2 ⊢
            nlinarith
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
  have hKN : (Kd N : ℝ) ≤ (N : ℝ) + 1 := by nlinarith
  have hB : (Bd N : ℝ) = 2 * N + 3 := by unfold Bd; push_cast; ring
  have hE : (Ed N : ℝ) * Kd N ≤ Bd N := by
    unfold Ed; exact_mod_cast Nat.div_mul_le_self (Bd N) (Kd N)
  rw [← hKc, le_div_iff₀ hK0]
  have hEp : (0 : ℝ) ≤ Ed N := Nat.cast_nonneg _
  have hBp : (0 : ℝ) ≤ Bd N := Nat.cast_nonneg _
  have k4 : (Kd N : ℝ) ^ 4 ≤ 4 * ((N : ℝ) + 1) ^ 2 := by
    have := pow_le_pow_left₀ (sq_nonneg _) hK2 2
    nlinarith
  have bb : (Bd N : ℝ) * ((Ed N : ℝ) * Kd N) ≤ 9 * ((N : ℝ) + 1) ^ 2 := by
    have := mul_le_mul_of_nonneg_left hE hBp
    nlinarith
  have kk : (Kd N : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by nlinarith
  calc _ ≤ (114 * C1 * (Kd N : ℝ) ^ 3 + 108 * C2 * (Bd N : ℝ) * (Ed N : ℝ) + (ZB i j 0 : ℝ)) * Kd N :=
        mul_le_mul_of_nonneg_right (abs3 _ _ _ _ _ _ b1 b2 b0) hK0.le
    _ = 114 * C1 * (Kd N : ℝ) ^ 4 + 108 * C2 * ((Bd N : ℝ) * ((Ed N : ℝ) * Kd N)) + (ZB i j 0 : ℝ) * Kd N := by
        ring
    _ ≤ 114 * C1 * (4 * ((N : ℝ) + 1) ^ 2) + 108 * C2 * (9 * ((N : ℝ) + 1) ^ 2) +
          (ZB i j 0 : ℝ) * ((N : ℝ) + 1) ^ 2 := by
        refine add_le_add (add_le_add ?_ ?_) ?_
        · exact mul_le_mul_of_nonneg_left k4 (mul_nonneg (by norm_num) hC1p)
        · exact mul_le_mul_of_nonneg_left bb (mul_nonneg (by norm_num) hC2p)
        · exact mul_le_mul_of_nonneg_left kk hZ0
    _ = ((ZB i j 0 : ℝ) + 456 * C1 + 972 * C2) * ((N : ℝ) + 1) ^ 2 := by ring

end DodAngles.Lemma8bB
