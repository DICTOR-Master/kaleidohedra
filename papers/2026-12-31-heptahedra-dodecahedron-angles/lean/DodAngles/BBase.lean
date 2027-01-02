import Mathlib
import DodAngles.BShift
import DodAngles.BaseA

/-!
# `B(n)` on the base quadruple `𝒬₀`: a lower bound

As `Lemma8Base`, `Lemma8Base2`, `BaseA` for the map `B`: on `𝒬₀` the same-form counts `Z^B_{ii}` have small mixed
differences (`lemma8cB0`; no survivors for one form), the pairs of different forms are `≥ −o(N²)`
(`lemma8bB0_lower`, terms `≥ −C` with periods `36ee′`), and `Σ Z^B − B` is bounded (`B_split`). Hence
`Δ_B(𝒬₀) ≥ −ε N²` for large `N`, every `ε > 0` (`B_base_lower`).

With Claude (Anthropic).
-/

open Finset Filter

namespace DodAngles.BBase

open DodAngles.Lemma7 DodAngles.AnDef DodAngles.ZDiv DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma8b
  DodAngles.Lemma8c DodAngles.BnDef DodAngles.Lemma8bDecompB DodAngles.Lemma8bB DodAngles.Lemma8cB DodAngles.FormulaMixed
  DodAngles.PerSum DodAngles.AShift DodAngles.Lemma8Base DodAngles.Lemma8Base2 DodAngles.BaseA

lemma cop36 (p : ℕ) (hp : p.Prime) (hb : 3 < p) : Nat.Coprime p 36 := by
  have h2 : Nat.Coprime p 2 := (Nat.coprime_primes hp Nat.prime_two).2 (by omega)
  have h3 : Nat.Coprime p 3 := (Nat.coprime_primes hp Nat.prime_three).2 (by omega)
  have : (36 : ℕ) = 2 * (2 * (3 * 3)) := by norm_num
  rw [this]
  exact Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h3 h3))

/-! ### One form -/

theorem part2B_same0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (i : Fin 5) (K e e' g d c : ℕ)
    (he : 1 ≤ e) (he' : 1 ≤ e') (hd : 1 ≤ d) (N : ℕ) :
    |∑ n ∈ range N, G3B p p' 0 u (p' - 1) u' i K e e' g d c n| ≤ 4 * (p + p') * 72 := by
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
  have hcz : Nat.Coprime p (36 * L) ∨ Nat.Coprime p' (36 * L) ∨
      ∀ n, wt p 0 u n * (wt p' (p' - 1) u' n * (if GamB i i (d * e) (d * e') g c n then (1 : ℝ) else 0)) = 0 := by
    rcases cop_or_dvd p 36 (d * e) (d * e') hQ.prime (cop36 p hQ.prime hQ.big) with h | hp
    · exact Or.inl h
    rcases cop_or_dvd p' 36 (d * e) (d * e') hQ.prime' (cop36 p' hQ.prime' hQ.big') with h | hp'
    · exact Or.inr (Or.inl h)
    right; right
    intro n
    by_cases hg : GamB i i (d * e) (d * e') g c n
    · rw [← mul_assoc, weight_zero_same p p' u u' hQ i n
        (by rcases hp with h | h; exact dvd_trans h hg.1; exact dvd_trans h hg.2.1)
        (by rcases hp' with h | h; exact dvd_trans h hg.1; exact dvd_trans h hg.2.1), zero_mul]
    · simp [hg]
  have := term_abs0 p p' u u' hQ _ (36 * L) hM hper (Pin2B i K e e' g d c) (Pin2B_convex i K e e' g d c) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (36 * L)).filter (fun z => GamB i i (d * e) (d * e') g c z)).card ≤
      ((range (36 * L)).filter (fun z => L ∣ lf i z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, Nat.lcm_dvd hz.2.1 hz.2.2.1⟩)
  have hc := support_same i L 36 hL
  have : (((range (36 * L)).filter (fun z => GamB i i (d * e) (d * e') g c z)).card : ℝ) ≤ 72 := by
    exact_mod_cast (show _ ≤ 72 by omega)
  have hp' : (0 : ℝ) ≤ 4 * (p + p') := by positivity
  nlinarith

/-- **Lemma 8(c) for `B` on `𝒬₀`**: one form. -/
theorem lemma8cB0 (i : Fin 5) (p p' u u' : ℕ) (hQ : QSide p p' u u') :
    FormulaMixed.Small (mixD (fun n => (ZB i i n : ℝ)) p p' 0 u (p' - 1) u') :=
  lemma8cB_core i p p' 0 u (p' - 1) u' (4 * (p + p') * 2) (4 * (p + p') * 72) (by positivity) (by positivity)
    (fun N S S' hS hS' => part1_same0 p p' u u' hQ i S S' hS hS' N)
    (fun N K e e' g d c he he' hd => part2B_same0 p p' u u' hQ i K e e' g d c he he' hd N)

/-! ### Two different forms -/

/-- **The decomposition of the mixed difference**, any residues. -/
theorem mixZB_decomp (i j : Fin 5) (hij : i ≠ j) (p p' r1 r2 s1 s2 N : ℕ) (hN : 1 ≤ N) :
    mixD (fun n => (ZB i j n : ℝ)) p p' r1 r2 s1 s2 N =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n) +
      (∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        ∑ n ∈ range N, G2B p p' r1 r2 s1 s2 i j (Kd N) e e' g c n) +
      wt p r1 r2 0 * (wt p' s1 s2 0 * (ZB i j 0 : ℝ)) := by
  rw [mixD_weight]
  set F : ℕ → ℝ := fun n => wt p r1 r2 n * (wt p' s1 s2 n * (ZB i j n : ℝ)) with hF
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

/-- A cofactor term on `𝒬₀`, from below. -/
theorem part2B_lower0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (i j : Fin 5) (hij : i ≠ j)
    (K e e' g c : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (N : ℕ) :
    -(4 * (p + p') * 864) ≤ ∑ n ∈ range N, G2B p p' 0 u (p' - 1) u' i j K e e' g c n := by
  unfold G2B
  have hM : 0 < 36 * (e * e') := by positivity
  have hper : ∀ n, (if GamB i j e e' g c (n + 36 * (e * e')) then (1 : ℝ) else 0) =
      (if GamB i j e e' g c n then (1 : ℝ) else 0) := by
    intro n; rw [if_congr (GamB_per i j e e' g c n he he') rfl rfl]
  have hcz : Nat.Coprime p (36 * (e * e')) ∨ Nat.Coprime p' (36 * (e * e')) ∨
      ∀ n, (if GamB i j e e' g c n then (1 : ℝ) else 0) ≠ 0 → 0 ≤ wt p 0 u n * wt p' (p' - 1) u' n := by
    rcases cop_or_dvd_mul p 36 e e' hQ.prime (cop36 p hQ.prime hQ.big) with h | hp
    · exact Or.inl h
    rcases cop_or_dvd_mul p' 36 e e' hQ.prime' (cop36 p' hQ.prime' hQ.big') with h | hp'
    · exact Or.inr (Or.inl h)
    right; right
    intro n hn
    have hg : GamB i j e e' g c n := by by_contra h; exact hn (if_neg h)
    exact weight_nonneg p p' u u' hQ i j e e' n hp hp' hg.1 hg.2.1
  have := term_lower0 p p' u u' hQ _ (36 * (e * e')) hM hper (fun n => by split_ifs <;> norm_num)
    (PinB i j K e e' g c) (PinB_convex i j K e e' g c) hcz N
  refine le_trans ?_ this
  rw [abs_boole_sum]
  have hsub : ((range (36 * (e * e'))).filter (fun z => GamB i j e e' g c z)).card ≤
      ((range (36 * (e * e'))).filter (fun z => e ∣ lf i z ∧ e' ∣ lf j z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, hz.2.1, hz.2.2.1⟩)
  have hc := support_count i j hij e e' 36 he he'
  have : (((range (36 * (e * e'))).filter (fun z => GamB i j e e' g c z)).card : ℝ) ≤ 864 := by
    exact_mod_cast (show _ ≤ 864 by omega)
  have hp' : (0 : ℝ) ≤ 4 * (p + p') := by positivity
  nlinarith

/-- The bound `(114 C₁ K³ + 108 C₂ B E + z) K ≤ (z + 456 C₁ + 972 C₂)(N+1)²`. -/
lemma final_boundB (N : ℕ) (hN : 1 ≤ N) (C1 C2 z : ℝ) (hC1 : 0 ≤ C1) (hC2 : 0 ≤ C2) (hz : 0 ≤ z) :
    (114 * C1 * (Kd N : ℝ) ^ 3 + 108 * C2 * (Bd N : ℝ) * (Ed N : ℝ) + z) * Kd N ≤
      (z + 456 * C1 + 972 * C2) * ((N : ℝ) + 1) ^ 2 := by
  have hKc : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
  have hs := Nat.sqrt_le N
  have hsR : (Nat.sqrt N : ℝ) * Nat.sqrt N ≤ N := by exact_mod_cast hs
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have hK0 : (0 : ℝ) ≤ Nat.sqrt N := Nat.cast_nonneg _
  have hK2 : (Kd N : ℝ) ^ 2 ≤ 2 * ((N : ℝ) + 1) := by
    rw [hKc]; nlinarith [sq_nonneg ((Nat.sqrt N : ℝ) - 1)]
  have hE : (Ed N : ℝ) * Kd N ≤ Bd N := by
    unfold Ed; exact_mod_cast Nat.div_mul_le_self (Bd N) (Kd N)
  have hB : (Bd N : ℝ) = 2 * N + 3 := by unfold Bd; push_cast; ring
  have hBp : (0 : ℝ) ≤ Bd N := Nat.cast_nonneg _
  have k4 : (Kd N : ℝ) ^ 4 ≤ 4 * ((N : ℝ) + 1) ^ 2 := by
    have := pow_le_pow_left₀ (sq_nonneg _) hK2 2
    nlinarith
  have bb : (Bd N : ℝ) * ((Ed N : ℝ) * Kd N) ≤ 9 * ((N : ℝ) + 1) ^ 2 := by
    have := mul_le_mul_of_nonneg_left hE hBp
    nlinarith
  have kk : (Kd N : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by rw [hKc]; nlinarith
  calc _ = 114 * C1 * (Kd N : ℝ) ^ 4 + 108 * C2 * ((Bd N : ℝ) * ((Ed N : ℝ) * Kd N)) + z * Kd N := by ring
    _ ≤ 114 * C1 * (4 * ((N : ℝ) + 1) ^ 2) + 108 * C2 * (9 * ((N : ℝ) + 1) ^ 2) + z * ((N : ℝ) + 1) ^ 2 := by
        refine add_le_add (add_le_add ?_ ?_) ?_
        · exact mul_le_mul_of_nonneg_left k4 (mul_nonneg (by norm_num) hC1)
        · exact mul_le_mul_of_nonneg_left bb (mul_nonneg (by norm_num) hC2)
        · exact mul_le_mul_of_nonneg_left kk hz
    _ = (z + 456 * C1 + 972 * C2) * ((N : ℝ) + 1) ^ 2 := by ring

set_option maxHeartbeats 1000000 in
/-- **Lemma 8(b) for `B` on `𝒬₀`, from below**, two different forms. -/
theorem lemma8bB0_lower (i j : Fin 5) (hij : i ≠ j) (p p' u u' : ℕ) (hQ : QSide p p' u u') (N : ℕ) (hN : 1 ≤ N) :
    -(((ZB i j 0 : ℝ) + 456 * (4 * (p + p') * 24) + 972 * (4 * (p + p') * 864)) * ((N : ℝ) + 1) ^ 2 / Kd N) ≤
      mixD (fun n => (ZB i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
  set C1 : ℝ := 4 * (p + p') * 24 with hC1
  set C2 : ℝ := 4 * (p + p') * 864 with hC2
  have hC1p : 0 ≤ C1 := by positivity
  have hC2p : 0 ≤ C2 := by positivity
  have hZ0 : (0 : ℝ) ≤ (ZB i j 0 : ℝ) := Nat.cast_nonneg _
  rw [mixZB_decomp i j hij p p' 0 u (p' - 1) u' N hN]
  -- the term `n = 0`
  have b0 : -(ZB i j 0 : ℝ) ≤ wt p 0 u 0 * (wt p' (p' - 1) u' 0 * (ZB i j 0 : ℝ)) := by
    have h1 := wt_abs_le p 0 u 0
    have h2 := wt_abs_le p' (p' - 1) u' 0
    have : |wt p 0 u 0 * (wt p' (p' - 1) u' 0 * (ZB i j 0 : ℝ))| ≤ (ZB i j 0 : ℝ) := by
      generalize (ZB i j 0 : ℝ) = z at hZ0 ⊢
      rw [abs_mul, abs_mul, abs_of_nonneg hZ0]
      calc |wt p 0 u 0| * (|wt p' (p' - 1) u' 0| * z) ≤ 1 * (1 * z) :=
            mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hZ0) (mul_nonneg (abs_nonneg _) hZ0) zero_le_one
        _ = z := by ring
    exact neg_le_of_abs_le this
  -- small levels
  have b1 : -(114 * C1 * (Kd N : ℝ) ^ 3) ≤ ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) *
      ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
    have hS : ∀ S ∈ Icc 1 (Kd N), -(C1 * (114 * (Kd N : ℝ) ^ 2)) ≤ ∑ S' ∈ Icc 1 (Bd N), (NijB i j S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
      intro S hS
      rw [mem_Icc] at hS
      have h1 : ∀ S' ∈ Icc 1 (Bd N), -(C1 * (NijB i j S S' : ℝ)) ≤ (NijB i j S S' : ℝ) *
          ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
        intro S' hS'
        rw [mem_Icc] at hS'
        have := part1_lower0 p p' u u' hQ i j hij S S' hS.1 hS'.1 N
        have hn : (0 : ℝ) ≤ NijB i j S S' := Nat.cast_nonneg _
        nlinarith
      refine le_trans ?_ (sum_le_sum h1)
      rw [sum_neg_distrib, ← mul_sum, neg_le_neg_iff]
      have h2 := sumNijB_le i j S (Bd N)
      have h3 : (S : ℝ) ≤ Kd N := by exact_mod_cast hS.2
      have h4 : (0 : ℝ) ≤ S := Nat.cast_nonneg _
      have h5 : 114 * (S : ℝ) ^ 2 ≤ 114 * (Kd N : ℝ) ^ 2 := by nlinarith
      exact mul_le_mul_of_nonneg_left (le_trans h2 h5) hC1p
    refine le_trans ?_ (sum_le_sum hS)
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  -- cofactors
  have b2 : -(108 * C2 * (Bd N : ℝ) * (Ed N : ℝ)) ≤
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
        ∑ n ∈ range N, G2B p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
    have he : ∀ e ∈ Icc 1 (Ed N), -(108 * C2 * (Bd N : ℝ)) ≤
        ∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e),
          ∑ n ∈ range N, G2B p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
      intro e he
      rw [mem_Icc] at he
      have hterm : ∀ e' ∈ Icc 1 (18 * e), ∀ g ∈ Nat.divisors 18, ∀ c ∈ Icc 1 (Bd N / e),
          -C2 ≤ ∑ n ∈ range N, G2B p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
        intro e' he' g _ c _
        rw [mem_Icc] at he'
        exact part2B_lower0 p p' u u' hQ i j hij (Kd N) e e' g c he.1 he'.1 N
      have hcount : (∑ e' ∈ Icc 1 (18 * e), ∑ g ∈ Nat.divisors 18, ∑ c ∈ Icc 1 (Bd N / e), C2) ≤
          108 * C2 * (Bd N : ℝ) := by
        calc _ = (18 * e : ℕ) * (6 * ((Bd N / e : ℕ) * C2)) := by
              simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
                show (Nat.divisors 18).card = 6 by decide]
              push_cast; ring
          _ ≤ 108 * C2 * (Bd N : ℝ) := by
              have h1 : e * (Bd N / e) ≤ Bd N := Nat.mul_div_le (Bd N) e
              have h2 : ((e * (Bd N / e) : ℕ) : ℝ) ≤ ((Bd N : ℕ) : ℝ) := by exact_mod_cast h1
              push_cast at h2 ⊢
              nlinarith
      have hsum := sum_le_sum (fun e' he' => sum_le_sum (fun g hg => sum_le_sum (fun c hc => hterm e' he' g hg c hc)))
      simp only [sum_neg_distrib] at hsum
      linarith
    have hs := sum_le_sum he
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul] at hs
    simp only [add_tsub_cancel_right] at hs
    linarith [show (Ed N : ℝ) * -(108 * C2 * (Bd N : ℝ)) = -(108 * C2 * (Bd N : ℝ) * (Ed N : ℝ)) by ring]
  -- conclusion
  have hK0 : (0 : ℝ) < Kd N := by unfold Kd; positivity
  have hfin := final_boundB N hN C1 C2 (ZB i j 0 : ℝ) hC1p hC2p hZ0
  have hdiv : (114 * C1 * (Kd N : ℝ) ^ 3 + 108 * C2 * (Bd N : ℝ) * (Ed N : ℝ) + (ZB i j 0 : ℝ)) ≤
      ((ZB i j 0 : ℝ) + 456 * C1 + 972 * C2) * ((N : ℝ) + 1) ^ 2 / Kd N := by
    rw [le_div_iff₀ hK0]; exact hfin
  linarith

/-- Two different forms on `𝒬₀`, map `B`: `≥ −ε N²` eventually. -/
lemma pairB_lower (i j : Fin 5) (hij : i ≠ j) (p p' u u' : ℕ) (hQ : QSide p p' u u') (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ N : ℕ in atTop, -(ε * (N : ℝ) ^ 2) ≤ mixD (fun n => (ZB i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
  have herr := err_small (ZB i j 0 : ℝ) (456 * (4 * (p + p') * 24)) (972 * (4 * (p + p') * 864))
    (Nat.cast_nonneg (ZB i j 0)) (by positivity) (by positivity)
  filter_upwards [eventually_ge_atTop 1, small_le _ herr ε hε] with N hN hE
  have h := lemma8bB0_lower i j hij p p' u u' hQ N hN
  beta_reduce at hE
  linarith

/-- The bounded difference `Σ Z^B − B` has small mixed differences on every quadruple. -/
lemma diffB_small (p p' r1 r2 s1 s2 : ℕ) :
    FormulaMixed.Small (mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)) p p' r1 r2 s1 s2) := by
  refine Lemma8a.lemma8a _ (small_of_bound _ 13500 0 (Eventually.of_forall fun N => ?_)) _ _ _ _ _ _
  have hb : ∀ n, |∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)| ≤ 13500 := by
    intro n
    obtain ⟨h1, h2⟩ := B_split n
    have e1 : ((∑ i : Fin 5, ∑ j : Fin 5, ZB i j n : ℕ) : ℝ) = ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) := by
      push_cast; rfl
    have h1' : (Bcnt n : ℝ) ≤ ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) := by rw [← e1]; exact_mod_cast h1
    have h2' : ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) ≤ (Bcnt n : ℝ) + 13500 := by rw [← e1]; exact_mod_cast h2
    rw [abs_le]; constructor <;> linarith
  have hs : 0 ≤ ∑ n ∈ range N, |∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)| :=
    sum_nonneg (fun _ _ => abs_nonneg _)
  rw [abs_of_nonneg hs]
  calc _ ≤ ∑ n ∈ range N, (13500 : ℝ) := sum_le_sum (fun n _ => hb n)
    _ = 13500 * N + 0 := by simp [mul_comm]

set_option maxHeartbeats 1000000 in
/-- **`B` on `𝒬₀`**: `Δ_B(N) ≥ −ε N²` for large `N`, every `ε > 0`. -/
theorem B_base_lower (p p' u u' : ℕ) (hQ : Lemma8Base.QSide p p' u u') (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ N : ℕ in atTop, -(ε * (N : ℝ) ^ 2) ≤ mixD (fun n => (Bcnt n : ℝ)) p p' 0 u (p' - 1) u' N := by
  set ε' : ℝ := ε / 26 with hε'
  have hεp : 0 < ε' := by positivity
  have hpair : ∀ i j : Fin 5, ∀ᶠ N : ℕ in atTop,
      -(ε' * (N : ℝ) ^ 2) ≤ mixD (fun n => (ZB i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
    intro i j
    by_cases hij : i = j
    · subst hij; exact small_ge _ (lemma8cB0 i p p' u u' hQ) ε' hεp
    · exact pairB_lower i j hij p p' u u' hQ ε' hεp
  have hall : ∀ᶠ N : ℕ in atTop, ∀ i j : Fin 5,
      -(ε' * (N : ℝ) ^ 2) ≤ mixD (fun n => (ZB i j n : ℝ)) p p' 0 u (p' - 1) u' N :=
    Filter.eventually_all.2 (fun i => Filter.eventually_all.2 (fun j => hpair i j))
  filter_upwards [hall, small_le _ (diffB_small p p' 0 u (p' - 1) u') ε' hεp] with N hN hD
  have hsplit : mixD (fun n => (Bcnt n : ℝ)) p p' 0 u (p' - 1) u' N =
      ∑ i : Fin 5, ∑ j : Fin 5, mixD (fun n => (ZB i j n : ℝ)) p p' 0 u (p' - 1) u' N -
        mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)) p p' 0 u (p' - 1) u' N := by
    rw [mixD_sub, mixD_sum]
    simp only [mixD_sum]
    ring
  have hlow : ∑ i : Fin 5, ∑ j : Fin 5, (-(ε' * (N : ℝ) ^ 2)) ≤
      ∑ i : Fin 5, ∑ j : Fin 5, mixD (fun n => (ZB i j n : ℝ)) p p' 0 u (p' - 1) u' N :=
    sum_le_sum (fun i _ => sum_le_sum (fun j _ => hN i j))
  have hc : ∑ i : Fin 5, ∑ j : Fin 5, (-(ε' * (N : ℝ) ^ 2)) = -(25 * (ε' * (N : ℝ) ^ 2)) := by
    simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]; push_cast; ring
  have he : ε * (N : ℝ) ^ 2 = 26 * (ε' * (N : ℝ) ^ 2) := by rw [hε']; ring
  rw [hsplit]
  linarith

end DodAngles.BBase
