import Mathlib
import DodAngles.BaseChoice

/-!
# `A(n)` on the base quadruple `𝒬₀`

For the pair of forms `(n, n + 1)` and the cofactors `e₀, e₀′` of `BaseChoice`, the survivor terms of Lemma 8(b)
add up to at least `c N²` (the construction of Section 7 at the `n` of one progression modulo `3e₀e₀′`), so
`Δ_{Z_{01}}(𝒬₀) ≥ c₀ N²` (`Z01_base`). With `lemma8b0_lower` (other pairs `≥ −o(N²)`), `lemma8c0` (one form) and
`A_split`, `Δ_A(𝒬₀) ≥ c₀ N²` (`A_base`).

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.BaseA

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma8b DodAngles.Lemma8Base DodAngles.Lemma8Base2
  DodAngles.Construction DodAngles.BaseCons DodAngles.BaseChoice DodAngles.AShift DodAngles.FormulaMixed

lemma small_le (u : ℕ → ℝ) (hu : FormulaMixed.Small u) (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ N : ℕ in atTop, u N ≤ ε * (N : ℝ) ^ 2 := by
  unfold FormulaMixed.Small at hu
  filter_upwards [hu.eventually (gt_mem_nhds hε), eventually_ge_atTop 1] with N h hN
  have hN2 : (0 : ℝ) < (N : ℝ) ^ 2 := by
    have h1 : (1 : ℝ) ≤ N := (by exact_mod_cast hN)
    positivity
  rw [div_lt_iff₀ hN2] at h; linarith

lemma small_ge (u : ℕ → ℝ) (hu : FormulaMixed.Small u) (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ N : ℕ in atTop, -(ε * (N : ℝ) ^ 2) ≤ u N := by
  unfold FormulaMixed.Small at hu
  filter_upwards [hu.eventually (lt_mem_nhds (neg_lt_zero.2 hε)), eventually_ge_atTop 1] with N h hN
  have hN2 : (0 : ℝ) < (N : ℝ) ^ 2 := by
    have h1 : (1 : ℝ) ≤ N := (by exact_mod_cast hN)
    positivity
  rw [lt_div_iff₀ hN2] at h; linarith

lemma sp_sum (E B e0 e0' : ℕ) (X : ℕ → ℕ → ℕ → ℕ → ℝ) (h1 : e0 ∈ Icc 1 E) (h2 : e0' ∈ Icc 1 (15 * e0)) :
    (∑ e ∈ Icc 1 E, ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * B / e),
      (if (e = e0 ∧ e' = e0' ∧ g = 1) then X e e' g c else 0)) = ∑ c ∈ Icc 1 (3 * B / e0), X e0 e0' 1 c := by
  rw [sum_eq_single e0]
  · rw [sum_eq_single e0']
    · rw [sum_eq_single 1]
      · exact sum_congr rfl (fun c _ => if_pos ⟨rfl, rfl, rfl⟩)
      · intro g _ hg; exact sum_eq_zero (fun c _ => if_neg (fun h => hg h.2.2))
      · intro h; exact absurd (by decide : (1 : ℕ) ∈ Nat.divisors 9) h
    · intro e' _ he'; exact sum_eq_zero (fun g _ => sum_eq_zero (fun c _ => if_neg (fun h => he' h.2.1)))
    · intro h; exact absurd h2 h
  · intro e _ he
    exact sum_eq_zero (fun e' _ => sum_eq_zero (fun g _ => sum_eq_zero (fun c _ => if_neg (fun h => he h.1))))
  · intro h; exact absurd h1 h

lemma G2_nonneg (p p' u u' : ℕ) (hQ : QSide p p' u u') (e0 e0' : ℕ) (hp : p ∣ e0) (hp' : p' ∣ e0')
    (K c n : ℕ) : 0 ≤ G2 p p' 0 u (p' - 1) u' 0 1 K e0 e0' 1 c n := by
  unfold G2
  split_ifs with h1 h2
  · rw [mul_one]; exact weight_nonneg p p' u u' hQ 0 1 e0 e0' n (Or.inl hp) (Or.inr hp') h2.1 h2.2.1
  · simp
  · exact le_refl _

/-- One good `n` of the progression. -/
lemma good_term (p p' u u' : ℕ) (hQ : QSide p p' u u') (e0 e0' : ℕ) (hp : p ∣ e0) (hp' : p' ∣ e0')
    (h17 : 17 * e0' < 5 * e0) (h28 : 5 * e0 < 28 * e0') (he0' : 1 ≤ e0') (N n : ℕ)
    (h0 : n % e0 = 0) (h1 : n % (3 * e0') = e0' - 1) (hn5 : 5 * e0 ≤ n) (hnN : n < N) (hK : Kd N < n / e0) :
    (n : ℝ) / e0 / 40 - 2 ≤ ∑ c ∈ Icc 1 (3 * Bd N / e0), G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e0 e0' 1 c n := by
  have he0 : 1 ≤ e0 := by omega
  obtain ⟨hS, hS', hdiv⟩ := prog_facts e0 e0' n he0' h0 h1
  obtain ⟨l1, l2⟩ := good_levels e0 e0' n (n / e0) ((n + 1) / e0') h17 h28 he0' hS (by rw [hdiv]; exact hS') hn5
  have h3S : 3 * (n / e0) ≤ (n + 1) / e0' := by omega
  have hR3 : ¬ 3 ∣ (n + 1) / e0' - 3 * (n / e0) := by omega
  have hg := good_count p p' u u' hQ (Kd N) (Bd N) e0 e0' n hp hp' ⟨n / e0, hS.symm⟩
    ⟨3 * (n / (3 * e0')) + 1, hS'.symm⟩ (by omega) (by unfold Bd; omega) hK h3S hR3
  have hc := card_cset (n / e0) ((n + 1) / e0' - 3 * (n / e0)) hR3 (by omega) (by omega)
  have hcR : ((n / e0 : ℕ) : ℝ) ≤ 40 * (((cset (n / e0) ((n + 1) / e0' - 3 * (n / e0))).card : ℝ) + 2) := by
    exact_mod_cast hc
  have hSr : ((n / e0 : ℕ) : ℝ) = (n : ℝ) / e0 := by
    rw [Nat.cast_div ⟨n / e0, hS.symm⟩ (by positivity)]
  rw [hSr] at hcR
  linarith

set_option maxHeartbeats 1000000 in
/-- **`Z_{01}` on `𝒬₀`.** -/
theorem Z01_base (p p' u u' : ℕ) (hQ : QSide p p' u u') (e0 e0' : ℕ) (hp : p ∣ e0) (hp' : p' ∣ e0')
    (hco : Nat.Coprime e0 (3 * e0')) (h17 : 17 * e0' < 5 * e0) (h28 : 5 * e0 < 28 * e0') (he0' : 1 ≤ e0') :
    ∃ c0 : ℝ, 0 < c0 ∧ ∀ᶠ N : ℕ in atTop, c0 * (N : ℝ) ^ 2 ≤ mixD (fun n => (Z 0 1 n : ℝ)) p p' 0 u (p' - 1) u' N := by
  have he0 : 1 ≤ e0 := by omega
  set M := e0 * (3 * e0') with hMdef
  have hM : 0 < M := by positivity
  set n0 : ℕ := (Nat.chineseRemainder hco 0 (e0' - 1) : ℕ) with hn0def
  have hn0 := (Nat.chineseRemainder hco 0 (e0' - 1)).2
  have hn0M : n0 < M := Nat.chineseRemainder_lt_mul hco 0 (e0' - 1) (by omega) (by omega)
  have hmod0 : ∀ k, (n0 + k * M) % e0 = 0 := by
    intro k
    rw [show n0 + k * M = n0 + e0 * (k * (3 * e0')) by rw [hMdef]; ring, Nat.add_mul_mod_self_left]
    exact hn0.1
  have hmod1 : ∀ k, (n0 + k * M) % (3 * e0') = e0' - 1 := by
    intro k
    rw [show n0 + k * M = n0 + 3 * e0' * (k * e0) by rw [hMdef]; ring, Nat.add_mul_mod_self_left]
    rw [hn0.2]; exact Nat.mod_eq_of_lt (by omega)
  set c1 : ℝ := 1 / (640 * M * e0) with hc1
  have hMr : (0 : ℝ) < M := by exact_mod_cast hM
  have he0r : (1 : ℝ) ≤ e0 := by exact_mod_cast he0
  have hc1p : 0 < c1 := by positivity
  -- the error of Lemma 8(b)
  set A0 : ℝ := (Z 0 1 0 : ℝ) + 240 * (4 * (p + p') * 24) + 1215 * (4 * (p + p') * 1296) with hA0
  have herr : FormulaMixed.Small (fun N => A0 * ((N : ℝ) + 1) ^ 2 / Kd N) := by
    refine small_of_sqrt _ A0 (Eventually.of_forall fun N => ?_)
    have hK : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
    rw [hK]
    have hA0p : 0 ≤ A0 := by positivity
    rw [abs_of_nonneg (by positivity)]
  refine ⟨c1 / 2, by positivity, ?_⟩
  set N0 := 16 * e0 ^ 2 + 12 * M + 320 * e0 + 10 with hN0
  filter_upwards [eventually_ge_atTop N0, small_le _ herr (c1 / 2) (by positivity)] with N hN hE
  have hN1 : 1 ≤ N := by omega
  have hx : (N0 : ℝ) ≤ N := by exact_mod_cast hN
  have hN0r : (N0 : ℝ) = 16 * (e0 : ℝ) ^ 2 + 12 * M + 320 * e0 + 10 := by rw [hN0]; push_cast; ring
  rw [hN0r] at hx
  -- Lemma 8(b) from below with the survivors `(e₀, e₀′, 1, c)`
  have hlow := lemma8b0_lower 0 1 (by decide) p p' u u' hQ (fun e e' g c => e = e0 ∧ e' = e0' ∧ g = 1)
    (fun e e' g c h => by rw [h.1, h.2.1]; exact ⟨Or.inl hp, Or.inr hp'⟩) N hN1
  have hEd : e0 ∈ Icc 1 (Ed N) := by
    rw [mem_Icc]; refine ⟨he0, ?_⟩
    unfold Ed Bd Kd
    rw [Nat.le_div_iff_mul_le (by omega)]
    have hs := Nat.sqrt_le' N
    have : Nat.sqrt N ≤ N := Nat.sqrt_le_self N
    nlinarith
  have he0'I : e0' ∈ Icc 1 (15 * e0) := by rw [mem_Icc]; omega
  rw [sp_sum (Ed N) (Bd N) e0 e0' (fun e e' g c => ∑ n ∈ range N, G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e e' g c n)
    hEd he0'I] at hlow
  -- the survivors along the progression
  set k1 := N / (2 * M) with hk1
  set k2 := N / M - 1 with hk2
  set β : ℝ := (N : ℝ) / (80 * e0) - M / (40 * e0) - 2 with hβ
  have hk1r : (k1 : ℝ) ≤ N / (2 * M) := by
    rw [hk1]; have := Nat.cast_div_le (m := N) (n := 2 * M) (α := ℝ); push_cast at this; exact this
  have hk2r : (N : ℝ) / M - 2 ≤ k2 := by
    have h1 : N < M * (N / M + 1) := Nat.lt_mul_div_succ N hM
    have h2 : 1 ≤ N / M := by rw [Nat.le_div_iff_mul_le hM]; omega
    have h3 : (N : ℝ) < M * ((N / M : ℕ) + 1) := by exact_mod_cast h1
    rw [hk2, Nat.cast_sub h2]
    have : (N : ℝ) / M < (N / M : ℕ) + 1 := by rw [div_lt_iff₀ hMr]; linarith
    push_cast; linarith
  have hterm : ∀ k ∈ Ico k1 k2, β ≤ ∑ c ∈ Icc 1 (3 * Bd N / e0),
      G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e0 e0' 1 c (n0 + k * M) := by
    intro k hk
    rw [mem_Ico] at hk
    have hkM : (N : ℝ) / 2 - M ≤ (k : ℝ) * M := by
      have h1 : N < 2 * M * (k1 + 1) := Nat.lt_mul_div_succ N (by omega)
      have h2 : (N : ℝ) < 2 * M * ((k1 : ℝ) + 1) := by exact_mod_cast h1
      have h3 : (k1 : ℝ) ≤ k := by exact_mod_cast hk.1
      nlinarith
    have hn : (N : ℝ) / 2 - M ≤ ((n0 + k * M : ℕ) : ℝ) := by push_cast; have : (0 : ℝ) ≤ n0 := Nat.cast_nonneg _; linarith
    have hnN : n0 + k * M < N := by
      have h1 : k + 2 ≤ N / M := by omega
      have h2 : (N / M) * M ≤ N := Nat.div_mul_le_self N M
      nlinarith
    have hn5 : 5 * e0 ≤ n0 + k * M := by
      have : (5 * e0 : ℝ) ≤ ((n0 + k * M : ℕ) : ℝ) := by nlinarith
      exact_mod_cast this
    -- `K < S`
    have hsq : (Nat.sqrt N : ℝ) ≤ (N : ℝ) / (4 * e0) := by
      have a1 : (Nat.sqrt N : ℝ) ≤ √(N : ℝ) := Real.nat_sqrt_le_real_sqrt
      have a2 : 4 * (e0 : ℝ) ≤ √(N : ℝ) := by
        rw [show 4 * (e0 : ℝ) = √((4 * (e0 : ℝ)) ^ 2) by rw [Real.sqrt_sq (by positivity)]]
        exact Real.sqrt_le_sqrt (by nlinarith)
      have a3 : √(N : ℝ) * √(N : ℝ) = N := Real.mul_self_sqrt (Nat.cast_nonneg _)
      rw [le_div_iff₀ (by positivity)]
      nlinarith [Real.sqrt_nonneg (N : ℝ)]
    have hK : Kd N < (n0 + k * M) / e0 := by
      have hS := (prog_facts e0 e0' (n0 + k * M) he0' (hmod0 k) (hmod1 k)).1
      have hSr : (((n0 + k * M) / e0 : ℕ) : ℝ) = ((n0 + k * M : ℕ) : ℝ) / e0 := by
        rw [Nat.cast_div ⟨_, hS.symm⟩ (by positivity)]
      have : (Kd N : ℝ) < (((n0 + k * M) / e0 : ℕ) : ℝ) := by
        rw [hSr]
        have hK : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
        rw [hK, lt_div_iff₀ (by positivity)]
        have hse : (Nat.sqrt N : ℝ) * e0 ≤ N / 4 := by
          have := mul_le_mul_of_nonneg_right hsq (by positivity : (0 : ℝ) ≤ e0)
          rwa [show (N : ℝ) / (4 * e0) * e0 = N / 4 by field_simp] at this
        nlinarith
      exact_mod_cast this
    have hg := good_term p p' u u' hQ e0 e0' hp hp' h17 h28 he0' N (n0 + k * M) (hmod0 k) (hmod1 k) hn5 hnN hK
    refine le_trans ?_ hg
    rw [hβ]
    have : ((n0 + k * M : ℕ) : ℝ) / e0 / 40 = ((n0 + k * M : ℕ) : ℝ) / (40 * e0) := by ring
    rw [this]
    have h40 : ((N : ℝ) / 2 - M) / (40 * e0) ≤ ((n0 + k * M : ℕ) : ℝ) / (40 * e0) :=
      div_le_div_of_nonneg_right hn (by positivity)
    have : ((N : ℝ) / 2 - M) / (40 * e0) = (N : ℝ) / (80 * e0) - M / (40 * e0) := by field_simp; ring
    linarith
  -- sum over the progression
  have hsub : ((Ico k1 k2).image (fun k => n0 + k * M)) ⊆ range N := by
    intro n hn
    rw [mem_image] at hn
    obtain ⟨k, hk, rfl⟩ := hn
    rw [mem_Ico] at hk; rw [mem_range]
    have h1 : k + 2 ≤ N / M := by omega
    have h2 : (N / M) * M ≤ N := Nat.div_mul_le_self N M
    nlinarith
  have hinj : Set.InjOn (fun k => n0 + k * M) (Ico k1 k2 : Set ℕ) := by
    intro a _ b _ h
    simp only at h
    exact Nat.eq_of_mul_eq_mul_right hM (by omega)
  have hprog : ∑ k ∈ Ico k1 k2, β ≤ ∑ c ∈ Icc 1 (3 * Bd N / e0), ∑ n ∈ range N,
      G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e0 e0' 1 c n := by
    rw [sum_comm]
    calc ∑ k ∈ Ico k1 k2, β ≤ ∑ k ∈ Ico k1 k2, ∑ c ∈ Icc 1 (3 * Bd N / e0),
          G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e0 e0' 1 c (n0 + k * M) := sum_le_sum hterm
      _ = ∑ n ∈ (Ico k1 k2).image (fun k => n0 + k * M), ∑ c ∈ Icc 1 (3 * Bd N / e0),
          G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e0 e0' 1 c n :=
          (sum_image (f := fun n => ∑ c ∈ Icc 1 (3 * Bd N / e0),
            G2 p p' 0 u (p' - 1) u' 0 1 (Kd N) e0 e0' 1 c n) hinj).symm
      _ ≤ _ := sum_le_sum_of_subset_of_nonneg hsub (fun n _ _ =>
          sum_nonneg (fun c _ => G2_nonneg p p' u u' hQ e0 e0' hp hp' (Kd N) c n))
  -- the size
  have hk12 : k1 ≤ k2 := by
    have : (k1 : ℝ) ≤ k2 := by
      have : (N : ℝ) / (2 * M) ≤ N / M - 2 := by
        rw [div_le_iff₀ (by positivity)]
        have : (N : ℝ) / M * (2 * M) = 2 * N := by field_simp
        nlinarith
      linarith
    exact_mod_cast this
  have hcard : (N : ℝ) / (2 * M) - 2 ≤ ((Ico k1 k2).card : ℝ) := by
    rw [Nat.card_Ico, Nat.cast_sub hk12]
    have : (N : ℝ) / M = N / (2 * M) + N / (2 * M) := by field_simp; ring
    linarith
  have hβ0 : (N : ℝ) / (160 * e0) ≤ β := by
    rw [hβ]
    have : (N : ℝ) / (80 * e0) - M / (40 * e0) - 2 - N / (160 * e0) = ((N : ℝ) - 4 * M - 320 * e0) / (160 * e0) := by
      field_simp; ring
    have : 0 ≤ ((N : ℝ) - 4 * M - 320 * e0) / (160 * e0) := div_nonneg (by nlinarith) (by positivity)
    linarith
  have hα0 : (N : ℝ) / (4 * M) ≤ (N : ℝ) / (2 * M) - 2 := by
    have : (N : ℝ) / (2 * M) - 2 - N / (4 * M) = ((N : ℝ) - 8 * M) / (4 * M) := by field_simp; ring
    have : 0 ≤ ((N : ℝ) - 8 * M) / (4 * M) := div_nonneg (by nlinarith) (by positivity)
    linarith
  have hprod : c1 * (N : ℝ) ^ 2 ≤ ∑ k ∈ Ico k1 k2, β := by
    rw [sum_const, nsmul_eq_mul]
    have hNp : (0 : ℝ) ≤ N := Nat.cast_nonneg _
    have e1 : c1 * (N : ℝ) ^ 2 = ((N : ℝ) / (4 * M)) * ((N : ℝ) / (160 * e0)) := by
      rw [hc1]; field_simp; ring
    rw [e1]
    exact mul_le_mul (le_trans hα0 hcard) hβ0 (by positivity) (Nat.cast_nonneg _)
  linarith

/-- The bounded difference `Σ Z − A` has small mixed differences on every quadruple. -/
lemma diff_small (p p' r1 r2 s1 s2 : ℕ) :
    FormulaMixed.Small (mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)) p p' r1 r2 s1 s2) := by
  refine Lemma8a.lemma8a _ (small_of_bound _ 6912 0 (Eventually.of_forall fun N => ?_)) _ _ _ _ _ _
  have hb : ∀ n, |∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)| ≤ 6912 := by
    intro n
    obtain ⟨h1, h2⟩ := A_split n
    have e1 : ((∑ i : Fin 5, ∑ j : Fin 5, Z i j n : ℕ) : ℝ) = ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) := by
      push_cast; rfl
    have h1' : (Acnt n : ℝ) ≤ ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) := by rw [← e1]; exact_mod_cast h1
    have h2' : ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) ≤ (Acnt n : ℝ) + 6912 := by rw [← e1]; exact_mod_cast h2
    rw [abs_le]; constructor <;> linarith
  have hs : 0 ≤ ∑ n ∈ range N, |∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)| :=
    sum_nonneg (fun _ _ => abs_nonneg _)
  rw [abs_of_nonneg hs]
  calc _ ≤ ∑ n ∈ range N, (6912 : ℝ) := sum_le_sum (fun n _ => hb n)
    _ = 6912 * N + 0 := by simp [mul_comm]

lemma five_le (p : ℕ) (hp : p.Prime) (h : 3 < p) : 5 ≤ p := by
  have : p ≠ 4 := fun h4 => by rw [h4] at hp; norm_num at hp
  omega

lemma err_small (z a b : ℝ) (hz : 0 ≤ z) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    FormulaMixed.Small (fun N => (z + a + b) * ((N : ℝ) + 1) ^ 2 / Kd N) := by
  refine small_of_sqrt _ (z + a + b) (Eventually.of_forall fun N => ?_)
  have hK : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
  rw [hK, abs_of_nonneg (div_nonneg (mul_nonneg (by linarith) (sq_nonneg _)) (by positivity))]

lemma lower_of (m s z a b ε N2 : ℝ) (h : s - (z + a + b) * N2 ≤ m) (hs : s = 0) (hE : (z + a + b) * N2 ≤ ε) :
    -ε ≤ m := by
  rw [hs] at h; linarith

/-- Two different forms on `𝒬₀`: `≥ −ε N²` eventually. -/
lemma pair_lower (i j : Fin 5) (hij : i ≠ j) (p p' u u' : ℕ) (hQ : QSide p p' u u') (ε : ℝ) (hε : 0 < ε) :
    ∀ᶠ N : ℕ in atTop, -(ε * (N : ℝ) ^ 2) ≤ mixD (fun n => (Z i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
  have herr := err_small (Z i j 0 : ℝ) (240 * (4 * (p + p') * 24)) (1215 * (4 * (p + p') * 1296))
    (Nat.cast_nonneg (Z i j 0)) (by positivity) (by positivity)
  filter_upwards [eventually_ge_atTop 1, small_le _ herr ε hε] with N hN hE
  have h := lemma8b0_lower i j hij p p' u u' hQ (fun _ _ _ _ => False) (fun _ _ _ _ h => h.elim) N hN
  rw [mul_div_assoc] at h hE
  exact lower_of _ _ _ _ _ _ _ h (by simp) hE

set_option maxHeartbeats 1000000 in
/-- **`A` on `𝒬₀`**: `Δ_A(N) ≥ c₀ N²` for large `N`. -/
theorem A_base (p p' u u' : ℕ) (hQ : QSide p p' u u') :
    ∃ c0 : ℝ, 0 < c0 ∧ ∀ᶠ N : ℕ in atTop, c0 * (N : ℝ) ^ 2 ≤ mixD (fun n => (Acnt n : ℝ)) p p' 0 u (p' - 1) u' N := by
  obtain ⟨e0, e0', hp, hp', hco, h17, h28, he0'⟩ := exists_e0 p p' hQ.prime hQ.prime'
    (five_le p hQ.prime hQ.big) (five_le p' hQ.prime' hQ.big') hQ.ne
  obtain ⟨c, hc, hZ⟩ := Z01_base p p' u u' hQ e0 e0' hp hp' hco h17 h28 he0'
  set ε : ℝ := c / 100 with hε
  have hεp : 0 < ε := by positivity
  -- every pair term
  have hpair : ∀ i j : Fin 5, ∀ᶠ N : ℕ in atTop,
      (if i = 0 ∧ j = 1 then c else -ε) * (N : ℝ) ^ 2 ≤ mixD (fun n => (Z i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
    intro i j
    by_cases h01 : i = 0 ∧ j = 1
    · rw [h01.1, h01.2] at *; simpa using hZ
    rw [if_neg h01]
    by_cases hij : i = j
    · subst hij
      filter_upwards [small_ge _ (lemma8c0 i p p' u u' hQ) ε hεp] with N h
      linarith
    · filter_upwards [pair_lower i j hij p p' u u' hQ ε hεp] with N h
      linarith
  have hall : ∀ᶠ N : ℕ in atTop, ∀ i j : Fin 5,
      (if i = 0 ∧ j = 1 then c else -ε) * (N : ℝ) ^ 2 ≤ mixD (fun n => (Z i j n : ℝ)) p p' 0 u (p' - 1) u' N :=
    Filter.eventually_all.2 (fun i => Filter.eventually_all.2 (fun j => hpair i j))
  have hsum : ∑ i : Fin 5, ∑ j : Fin 5, (if i = 0 ∧ j = 1 then c else -ε) = c - 24 * ε := by
    simp [Fin.sum_univ_five]; ring
  refine ⟨c / 2, by positivity, ?_⟩
  filter_upwards [hall, small_le _ (diff_small p p' 0 u (p' - 1) u') ε hεp] with N hN hD
  have hsplit : mixD (fun n => (Acnt n : ℝ)) p p' 0 u (p' - 1) u' N =
      ∑ i : Fin 5, ∑ j : Fin 5, mixD (fun n => (Z i j n : ℝ)) p p' 0 u (p' - 1) u' N -
        mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)) p p' 0 u (p' - 1) u' N := by
    rw [mixD_sub, mixD_sum]
    simp only [mixD_sum]
    ring
  have hlow : (c - 24 * ε) * (N : ℝ) ^ 2 ≤
      ∑ i : Fin 5, ∑ j : Fin 5, mixD (fun n => (Z i j n : ℝ)) p p' 0 u (p' - 1) u' N := by
    rw [← hsum, sum_mul]
    refine sum_le_sum (fun i _ => ?_)
    rw [sum_mul]
    exact sum_le_sum (fun j _ => hN i j)
  rw [hsplit]
  have hN2 : (0 : ℝ) ≤ (N : ℝ) ^ 2 := by positivity
  nlinarith

end DodAngles.BaseA
