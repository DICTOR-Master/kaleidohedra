import Mathlib
import DodAngles.Lemma8Base

/-!
# Lemma 8(b) on the base quadruple `𝒬₀`: two different forms

The mixed difference of `Z_{ij}` is a sum of the small-level terms, the cofactor terms and the term `n = 0`
(`mixZ_decomp`, an identity for any residues). On `𝒬₀` every term is at least `−C` (`part1_lower0`,
`part2_lower0`), and a survivor term (`p` and `p′` each divide a cofactor) is `≥ 0` (`survivor_nonneg`). Hence, for
any set of survivor tuples, `Δ_{Z_{ij}}(N) ≥ Σ (their terms) − A (N+1)² / (⌊√N⌋+1)` (`lemma8b0_lower`).

With Claude (Anthropic).
-/

open Finset Filter

namespace DodAngles.Lemma8Base2

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma8b DodAngles.Lemma8c
  DodAngles.FormulaMixed DodAngles.PerSum DodAngles.AShift DodAngles.Lemma8Base

/-- **The decomposition of the mixed difference**, any residues. -/
theorem mixZ_decomp (i j : Fin 5) (hij : i ≠ j) (p p' r1 r2 s1 s2 N : ℕ) (hN : 1 ≤ N) :
    mixD (fun n => (Z i j n : ℝ)) p p' r1 r2 s1 s2 N =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n) +
      (∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        ∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n) +
      wt p r1 r2 0 * (wt p' s1 s2 0 * (Z i j 0 : ℝ)) := by
  rw [mixD_weight]
  set F : ℕ → ℝ := fun n => wt p r1 r2 n * (wt p' s1 s2 n * (Z i j n : ℝ)) with hF
  -- the term `n = 0`
  have hsplit : ∑ n ∈ range N, F n = ∑ n ∈ range N, (if 1 ≤ n then F n else 0) + F 0 := by
    rw [← sum_filter_add_sum_filter_not (range N) (fun n => 1 ≤ n), sum_filter]
    congr 1
    have : (range N).filter (fun n => ¬ 1 ≤ n) = {0} := by
      ext n; simp only [mem_filter, mem_range, mem_singleton]; omega
    rw [this, sum_singleton]
  -- pointwise decomposition
  have hpt : ∀ n ∈ range N, (if 1 ≤ n then F n else 0) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * G1 p p' r1 r2 s1 s2 i j S S' n) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n := by
    intro n hnN
    rw [mem_range] at hnN
    by_cases hn : 1 ≤ n
    · rw [if_pos hn, hF]
      simp only
      rw [Z_decomp i j hij N n hn hnN, mul_add, mul_add]
      congr 1
      · simp only [mul_sum]
        refine sum_congr rfl (fun S _ => sum_congr rfl (fun S' _ => ?_))
        unfold G1; simp only [if_pos hn]
        split_ifs <;> ring
      · simp only [mul_sum]
        refine sum_congr rfl (fun e he => sum_congr rfl (fun e' he' => sum_congr rfl (fun g _ =>
          sum_congr rfl (fun c hc => ?_))))
        rw [mem_Icc] at he he' hc
        unfold G2
        have hiff := phi_iff i j (Kd N) e e' g c n he.1 he'.1 hc.1
        by_cases hph : Phi i j (Kd N) e e' g c n
        · obtain ⟨h1, h2⟩ := hiff.1 ⟨hn, hph⟩
          rw [if_pos hph, if_pos h1, if_pos h2]
        · rw [if_neg hph]
          by_cases h1 : Pin i j (Kd N) e e' g c n
          · have h2 : ¬ Gam i j e e' g c n := fun h2 => hph (hiff.2 ⟨h1, h2⟩).2
            simp only [if_pos h1, if_neg h2, mul_zero]
          · rw [if_neg h1]; ring
    · rw [if_neg hn]
      have z1 : ∀ S S', G1 p p' r1 r2 s1 s2 i j S S' n = 0 := fun S S' => by unfold G1; simp only [if_neg hn]
      have z2 : ∀ e e' g c, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n = 0 := fun e e' g c => by
        unfold G2; rw [if_neg (fun h => hn h.1)]
      simp only [z1, z2, mul_zero, sum_const_zero, add_zero]
  rw [hsplit, sum_congr rfl hpt, sum_add_distrib]
  -- swap the sums
  have hs1 : ∑ n ∈ range N, ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * G1 p p' r1 r2 s1 s2 i j S S' n =
      ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n := by
    rw [sum_comm]; refine sum_congr rfl (fun S _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun S' _ => ?_)
    rw [mul_sum]
  have hs2 : ∑ n ∈ range N, ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9,
      ∑ c ∈ Icc 1 (3 * Bd N / e), G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n =
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        ∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n := by
    rw [sum_comm]; refine sum_congr rfl (fun e _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun e' _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun g _ => ?_)
    rw [sum_comm]
  rw [hs1, hs2]

lemma cop_or_dvd_mul (q k a b : ℕ) (hq : q.Prime) (hk : Nat.Coprime q k) :
    Nat.Coprime q (k * (a * b)) ∨ q ∣ a ∨ q ∣ b := by
  by_cases hd : q ∣ a ∨ q ∣ b
  · right; exact hd
  · left
    push_neg at hd
    exact Nat.Coprime.mul_right hk (Nat.Coprime.mul_right ((Nat.Prime.coprime_iff_not_dvd hq).2 hd.1)
      ((Nat.Prime.coprime_iff_not_dvd hq).2 hd.2))

/-- A small-level term on `𝒬₀`, from below. -/
theorem part1_lower0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (i j : Fin 5) (hij : i ≠ j) (S S' : ℕ)
    (hS : 1 ≤ S) (hS' : 1 ≤ S') (N : ℕ) :
    -(4 * (p + p') * 24) ≤ ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
  unfold G1
  have hM : 0 < 1 * (S * S') := by positivity
  have hper : ∀ n, (if S ∣ lf i (n + 1 * (S * S')) ∧ S' ∣ lf j (n + 1 * (S * S')) then (1 : ℝ) else 0) =
      (if S ∣ lf i n ∧ S' ∣ lf j n then (1 : ℝ) else 0) := by
    intro n
    exact if_congr (and_congr (dvd_shift i S n _ ⟨S', by ring⟩) (dvd_shift j S' n _ ⟨S, by ring⟩)) rfl rfl
  have hcz : Nat.Coprime p (1 * (S * S')) ∨ Nat.Coprime p' (1 * (S * S')) ∨
      ∀ n, (if S ∣ lf i n ∧ S' ∣ lf j n then (1 : ℝ) else 0) ≠ 0 → 0 ≤ wt p 0 u n * wt p' (p' - 1) u' n := by
    rcases cop_or_dvd_mul p 1 S S' hQ.prime (Nat.coprime_one_right p) with h | hp
    · exact Or.inl h
    rcases cop_or_dvd_mul p' 1 S S' hQ.prime' (Nat.coprime_one_right p') with h | hp'
    · exact Or.inr (Or.inl h)
    right; right
    intro n hn
    have hg : S ∣ lf i n ∧ S' ∣ lf j n := by by_contra h; exact hn (if_neg h)
    exact weight_nonneg p p' u u' hQ i j S S' n hp hp' hg.1 hg.2
  have := term_lower0 p p' u u' hQ _ (1 * (S * S')) hM hper (fun n => by split_ifs <;> norm_num)
    (fun n => 1 ≤ n) (fun x y z h1 h2 h3 h4 => by omega) hcz N
  refine le_trans ?_ this
  rw [abs_boole_sum]
  have hc := support_count i j hij S S' 1 hS hS'
  have : (((range (1 * (S * S'))).filter (fun z => S ∣ lf i z ∧ S' ∣ lf j z)).card : ℝ) ≤ 24 := by
    exact_mod_cast (by simpa using hc)
  have hp' : (0 : ℝ) ≤ 4 * (p + p') := by positivity
  nlinarith

/-- A cofactor term on `𝒬₀`, from below. -/
theorem part2_lower0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (i j : Fin 5) (hij : i ≠ j)
    (K e e' g c : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (N : ℕ) :
    -(4 * (p + p') * 1296) ≤ ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j K e e' g c n := by
  unfold G2
  have hM : 0 < 54 * (e * e') := by positivity
  have hper : ∀ n, (if Gam i j e e' g c (n + 54 * (e * e')) then (1 : ℝ) else 0) =
      (if Gam i j e e' g c n then (1 : ℝ) else 0) := by
    intro n; rw [if_congr (Gam_per i j e e' g c n he he') rfl rfl]
  have hcz : Nat.Coprime p (54 * (e * e')) ∨ Nat.Coprime p' (54 * (e * e')) ∨
      ∀ n, (if Gam i j e e' g c n then (1 : ℝ) else 0) ≠ 0 → 0 ≤ wt p 0 u n * wt p' (p' - 1) u' n := by
    rcases cop_or_dvd_mul p 54 e e' hQ.prime (cop54 p hQ.prime hQ.big) with h | hp
    · exact Or.inl h
    rcases cop_or_dvd_mul p' 54 e e' hQ.prime' (cop54 p' hQ.prime' hQ.big') with h | hp'
    · exact Or.inr (Or.inl h)
    right; right
    intro n hn
    have hg : Gam i j e e' g c n := by by_contra h; exact hn (if_neg h)
    exact weight_nonneg p p' u u' hQ i j e e' n hp hp' hg.1 hg.2.1
  have := term_lower0 p p' u u' hQ _ (54 * (e * e')) hM hper (fun n => by split_ifs <;> norm_num)
    (Pin i j K e e' g c) (Pin_convex i j K e e' g c) hcz N
  refine le_trans ?_ this
  rw [abs_boole_sum]
  have hsub : ((range (54 * (e * e'))).filter (fun z => Gam i j e e' g c z)).card ≤
      ((range (54 * (e * e'))).filter (fun z => e ∣ lf i z ∧ e' ∣ lf j z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, hz.2.1, hz.2.2.1⟩)
  have hc := support_count i j hij e e' 54 he he'
  have : (((range (54 * (e * e'))).filter (fun z => Gam i j e e' g c z)).card : ℝ) ≤ 1296 := by
    exact_mod_cast (show _ ≤ 1296 by omega)
  have hp' : (0 : ℝ) ≤ 4 * (p + p') := by positivity
  nlinarith

/-- **A survivor term is `≥ 0`.** -/
lemma survivor_nonneg (p p' u u' : ℕ) (hQ : QSide p p' u u') (i j : Fin 5) (K e e' g c : ℕ)
    (hp : p ∣ e ∨ p ∣ e') (hp' : p' ∣ e ∨ p' ∣ e') (N : ℕ) :
    0 ≤ ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j K e e' g c n := by
  refine sum_nonneg (fun n _ => ?_)
  unfold G2
  split_ifs with h1 h2
  · rw [mul_one]; exact weight_nonneg p p' u u' hQ i j e e' n hp hp' h2.1 h2.2.1
  · simp
  · exact le_refl _

/-- The bound `(60 C₁ K³ + 135 C₂ B E + z) K ≤ (z + 240 C₁ + 1215 C₂)(N+1)²`. -/
lemma final_bound (N : ℕ) (hN : 1 ≤ N) (C1 C2 z : ℝ) (hC1 : 0 ≤ C1) (hC2 : 0 ≤ C2) (hz : 0 ≤ z) :
    (60 * C1 * (Kd N : ℝ) ^ 3 + 135 * C2 * (Bd N : ℝ) * (Ed N : ℝ) + z) * Kd N ≤
      (z + 240 * C1 + 1215 * C2) * ((N : ℝ) + 1) ^ 2 := by
  have hKc : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
  have hs := Nat.sqrt_le N
  have hsR : (Nat.sqrt N : ℝ) * Nat.sqrt N ≤ N := by exact_mod_cast hs
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have hK0 : (0 : ℝ) ≤ Nat.sqrt N := Nat.cast_nonneg _
  have hK2 : (Kd N : ℝ) ^ 2 ≤ 2 * ((N : ℝ) + 1) := by
    rw [hKc]; nlinarith [sq_nonneg ((Nat.sqrt N : ℝ) - 1)]
  have hB : (Bd N : ℝ) = 2 * N + 3 := by unfold Bd; push_cast; ring
  have hE : (Ed N : ℝ) * Kd N ≤ Bd N := by
    unfold Ed; exact_mod_cast Nat.div_mul_le_self (Bd N) (Kd N)
  have hBp : (0 : ℝ) ≤ Bd N := Nat.cast_nonneg _
  have k4 : (Kd N : ℝ) ^ 4 ≤ 4 * ((N : ℝ) + 1) ^ 2 := by
    have := pow_le_pow_left₀ (sq_nonneg _) hK2 2
    nlinarith
  have bb : (Bd N : ℝ) * ((Ed N : ℝ) * Kd N) ≤ 9 * ((N : ℝ) + 1) ^ 2 := by
    have := mul_le_mul_of_nonneg_left hE hBp
    nlinarith
  have kk : (Kd N : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by rw [hKc]; nlinarith
  calc _ = 60 * C1 * (Kd N : ℝ) ^ 4 + 135 * C2 * ((Bd N : ℝ) * ((Ed N : ℝ) * Kd N)) + z * Kd N := by ring
    _ ≤ 60 * C1 * (4 * ((N : ℝ) + 1) ^ 2) + 135 * C2 * (9 * ((N : ℝ) + 1) ^ 2) + z * ((N : ℝ) + 1) ^ 2 := by
        refine add_le_add (add_le_add ?_ ?_) ?_
        · exact mul_le_mul_of_nonneg_left k4 (mul_nonneg (by norm_num) hC1)
        · exact mul_le_mul_of_nonneg_left bb (mul_nonneg (by norm_num) hC2)
        · exact mul_le_mul_of_nonneg_left kk hz
    _ = (z + 240 * C1 + 1215 * C2) * ((N : ℝ) + 1) ^ 2 := by ring

set_option maxHeartbeats 1000000 in
/-- **Lemma 8(b) on `𝒬₀`, from below**: for any set `sp` of survivor tuples. -/
theorem lemma8b0_lower (i j : Fin 5) (hij : i ≠ j) (p p' u u' : ℕ) (hQ : QSide p p' u u')
    (sp : ℕ → ℕ → ℕ → ℕ → Prop) [∀ e e' g c, Decidable (sp e e' g c)]
    (hsp : ∀ e e' g c, sp e e' g c → (p ∣ e ∨ p ∣ e') ∧ (p' ∣ e ∨ p' ∣ e')) (N : ℕ) (hN : 1 ≤ N) :
    (∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        (if sp e e' g c then ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n else 0)) -
      ((Z i j 0 : ℝ) + 240 * (4 * (p + p') * 24) + 1215 * (4 * (p + p') * 1296)) * ((N : ℝ) + 1) ^ 2 / Kd N ≤
      mixD (fun n => (Z i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
  set C1 : ℝ := 4 * (p + p') * 24 with hC1
  set C2 : ℝ := 4 * (p + p') * 1296 with hC2
  have hC1p : 0 ≤ C1 := by positivity
  have hC2p : 0 ≤ C2 := by positivity
  have hZ0 : (0 : ℝ) ≤ (Z i j 0 : ℝ) := Nat.cast_nonneg _
  rw [mixZ_decomp i j hij p p' 0 u (p' - 1) u' N hN]
  -- the term `n = 0`
  have b0 : -(Z i j 0 : ℝ) ≤ wt p 0 u 0 * (wt p' (p' - 1) u' 0 * (Z i j 0 : ℝ)) := by
    have h1 := wt_abs_le p 0 u 0
    have h2 := wt_abs_le p' (p' - 1) u' 0
    have : |wt p 0 u 0 * (wt p' (p' - 1) u' 0 * (Z i j 0 : ℝ))| ≤ (Z i j 0 : ℝ) := by
      generalize (Z i j 0 : ℝ) = z at hZ0 ⊢
      rw [abs_mul, abs_mul, abs_of_nonneg hZ0]
      calc |wt p 0 u 0| * (|wt p' (p' - 1) u' 0| * z) ≤ 1 * (1 * z) :=
            mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hZ0) (mul_nonneg (abs_nonneg _) hZ0) zero_le_one
        _ = z := by ring
    exact neg_le_of_abs_le this
  -- small levels
  have b1 : -(60 * C1 * (Kd N : ℝ) ^ 3) ≤ ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) *
      ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
    have hS : ∀ S ∈ Icc 1 (Kd N), -(C1 * (60 * (Kd N : ℝ) ^ 2)) ≤ ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
      intro S hS
      rw [mem_Icc] at hS
      have h1 : ∀ S' ∈ Icc 1 (Bd N), -(C1 * (Nij i j S S' : ℝ)) ≤ (Nij i j S S' : ℝ) *
          ∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i j S S' n := by
        intro S' hS'
        rw [mem_Icc] at hS'
        have := part1_lower0 p p' u u' hQ i j hij S S' hS.1 hS'.1 N
        have hn : (0 : ℝ) ≤ Nij i j S S' := Nat.cast_nonneg _
        nlinarith
      refine le_trans ?_ (sum_le_sum h1)
      rw [sum_neg_distrib, ← mul_sum, neg_le_neg_iff]
      have h2 := sumNij_le i j S (Bd N)
      have h3 : (S : ℝ) ≤ Kd N := by exact_mod_cast hS.2
      have h4 : (0 : ℝ) ≤ S := Nat.cast_nonneg _
      have h5 : 60 * (S : ℝ) ^ 2 ≤ 60 * (Kd N : ℝ) ^ 2 := by nlinarith
      exact mul_le_mul_of_nonneg_left (le_trans h2 h5) hC1p
    refine le_trans ?_ (sum_le_sum hS)
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  -- cofactors
  have b2 : (∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        (if sp e e' g c then ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n else 0)) -
      135 * C2 * (Bd N : ℝ) * (Ed N : ℝ) ≤
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
    have he : ∀ e ∈ Icc 1 (Ed N), (∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        (if sp e e' g c then ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n else 0)) -
        135 * C2 * (Bd N : ℝ) ≤
        ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
          ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
      intro e he
      rw [mem_Icc] at he
      have hterm : ∀ e' ∈ Icc 1 (15 * e), ∀ g ∈ Nat.divisors 9, ∀ c ∈ Icc 1 (3 * Bd N / e),
          (if sp e e' g c then ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n else 0) - C2 ≤
          ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
        intro e' he' g _ c _
        rw [mem_Icc] at he'
        by_cases h : sp e e' g c
        · rw [if_pos h]; linarith
        · rw [if_neg h]
          have := part2_lower0 p p' u u' hQ i j hij (Kd N) e e' g c he.1 he'.1 N
          linarith
      have hcount : (∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e), C2) ≤
          135 * C2 * (Bd N : ℝ) := by
        calc _ = (15 * e : ℕ) * (3 * ((3 * Bd N / e : ℕ) * C2)) := by
              simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
                show (Nat.divisors 9).card = 3 by decide]
              push_cast; ring
          _ ≤ 135 * C2 * (Bd N : ℝ) := by
              have h1 : e * (3 * Bd N / e) ≤ 3 * Bd N := Nat.mul_div_le (3 * Bd N) e
              have h2 : ((e * (3 * Bd N / e) : ℕ) : ℝ) ≤ ((3 * Bd N : ℕ) : ℝ) := by exact_mod_cast h1
              push_cast at h2 ⊢
              nlinarith
      have hsum : (∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
          (if sp e e' g c then ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n else 0)) -
          (∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e), C2) ≤
          ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
            ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' i j (Kd N) e e' g c n := by
        simp only [← sum_sub_distrib]
        exact sum_le_sum (fun e' he' => sum_le_sum (fun g hg => sum_le_sum (fun c hc => hterm e' he' g hg c hc)))
      linarith
    have hs := sum_le_sum he
    rw [sum_sub_distrib, sum_const, Nat.card_Icc, nsmul_eq_mul] at hs
    simp only [add_tsub_cancel_right] at hs
    nlinarith
  -- conclusion
  have hK0 : (0 : ℝ) < Kd N := by unfold Kd; positivity
  have hfin := final_bound N hN C1 C2 (Z i j 0 : ℝ) hC1p hC2p hZ0
  have hdiv : (60 * C1 * (Kd N : ℝ) ^ 3 + 135 * C2 * (Bd N : ℝ) * (Ed N : ℝ) + (Z i j 0 : ℝ)) ≤
      ((Z i j 0 : ℝ) + 240 * C1 + 1215 * C2) * ((N : ℝ) + 1) ^ 2 / Kd N := by
    rw [le_div_iff₀ hK0]; exact hfin
  linarith

end DodAngles.Lemma8Base2
