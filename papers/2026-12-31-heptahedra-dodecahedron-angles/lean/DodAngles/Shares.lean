import DodAngles.MeanTot

/-!
# The share of the odd moduli in the mean value of the totient

From `Σ_{m ≤ N} φ(m) / N² → 3 / π²` (`totSum_tendsto`) the two shares that the dodecahedron bound `F(n)` needs:
`Σ_{m ≤ N} φ(m) / N² → 3 / π²` again in the weighted form `F_one_tendsto`, and `Σ_{m ≤ N, m even} φ(m) / N² → 1 / π²`
by the recursion `E(N) = Φ(N/2) + E(N/2)` with dominated convergence, hence `Σ_{m ≤ N, m odd} φ(m) / N² → 2 / π²`.
`tot_icc` turns a share into the limit of a sum over `[a n + b, c n + e]`.

This module is the part of the file `HeptaCounts/Growth.lean` of the heptahedra-counts entry that these two shares
need, word for word (lemmas `S` to `F_ev_tendsto`, `F_congr`, `F_od_tendsto`, `filter_real`, `tot_icc`), with the
namespace renamed to `DodAngles.Mean`. The classes mod 6, the character mod 3 and the quarter sum of that file are
not needed here and were left out. With Claude (Anthropic).
-/

open Finset Filter Topology ArithmeticFunction
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Mean

/-! ### Sums, scaling, recursions -/

/-- `Σ_{0 < m ≤ N} h(m)`. -/
def S (h : ℕ → ℝ) (N : ℕ) : ℝ := ∑ m ∈ Ioc 0 N, h m

/-- `Σ_{m ≤ N} φ(m) g(m)`. -/
def F (g : ℕ → ℝ) (N : ℕ) : ℝ := S (fun m => (m.totient : ℝ) * g m) N

lemma F_zero (g : ℕ → ℝ) : F g 0 = 0 := by simp [F, S]

lemma F_bound (g : ℕ → ℝ) (K : ℝ) (hg : ∀ m, |g m| ≤ K) (M : ℕ) : |F g M| ≤ K * (M : ℝ) ^ 2 := by
  unfold F S
  have hK : 0 ≤ K := (abs_nonneg _).trans (hg 0)
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  have h : ∀ m ∈ Ioc 0 M, |(m.totient : ℝ) * g m| ≤ K * M := by
    intro m hm
    have hmM : m ≤ M := (Finset.mem_Ioc.mp hm).2
    rw [abs_mul, Nat.abs_cast]
    have h1 : (m.totient : ℝ) ≤ M := by exact_mod_cast (Nat.totient_le m).trans hmM
    calc (m.totient : ℝ) * |g m| ≤ M * K := mul_le_mul h1 (hg m) (abs_nonneg _) (by positivity)
      _ = K * M := mul_comm _ _
  refine (Finset.sum_le_sum h).trans ?_
  rw [Finset.sum_const, Nat.card_Ioc, nsmul_eq_mul, Nat.sub_zero]
  apply le_of_eq; ring

lemma F_lin3 (a b c : ℝ) (g h k : ℕ → ℝ) (N : ℕ) :
    F (fun m => a * g m + b * h m + c * k m) N = a * F g N + b * F h N + c * F k N := by
  unfold F S
  rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun m _ => by ring

lemma sum_filter_dvd (f : ℕ → ℝ) (k N : ℕ) (hk : 0 < k) :
    ∑ m ∈ (Ioc 0 N).filter (k ∣ ·), f m = ∑ j ∈ Ioc 0 (N / k), f (k * j) := by
  refine Finset.sum_nbij' (fun m => m / k) (fun j => k * j) ?_ ?_ ?_ ?_ ?_
  · intro m hm
    simp only [Finset.mem_filter, Finset.mem_Ioc] at hm ⊢
    obtain ⟨⟨h0, hN⟩, j, rfl⟩ := hm
    rw [Nat.mul_div_cancel_left j hk]
    refine ⟨Nat.pos_of_ne_zero (by rintro rfl; simp at h0), ?_⟩
    rw [Nat.le_div_iff_mul_le hk]; linarith
  · intro j hj
    simp only [Finset.mem_filter, Finset.mem_Ioc] at hj ⊢
    obtain ⟨h0, hN⟩ := hj
    have := (Nat.le_div_iff_mul_le hk).mp hN
    exact ⟨⟨Nat.mul_pos hk h0, by linarith⟩, dvd_mul_right k j⟩
  · intro m hm
    simp only [Finset.mem_filter] at hm
    exact Nat.mul_div_cancel' hm.2
  · intro j _
    exact Nat.mul_div_cancel_left j hk
  · intro m hm
    simp only [Finset.mem_filter] at hm
    rw [Nat.mul_div_cancel' hm.2]

lemma ratio_div (k : ℕ) (hk : 0 < k) :
    Tendsto (fun N : ℕ => ((N / k : ℕ) : ℝ) / N) atTop (𝓝 (1 / (k : ℝ))) := by
  have hk' : (0 : ℝ) < k := by exact_mod_cast hk
  have hlow : Tendsto (fun N : ℕ => 1 / (k : ℝ) - 1 / N) atTop (𝓝 (1 / (k : ℝ))) := by
    have := (tendsto_const_nhds (x := 1 / (k : ℝ))).sub tendsto_one_div_atTop_nhds_zero_nat
    simpa using this
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' hlow tendsto_const_nhds ?_ ?_
  · filter_upwards [eventually_gt_atTop 0] with N hN
    have hN' : (0 : ℝ) < N := by exact_mod_cast hN
    have h1 : N < N / k * k + k := Nat.lt_div_mul_add hk
    have h2 : (N : ℝ) < ((N / k : ℕ) : ℝ) * k + k := by exact_mod_cast h1
    rw [div_sub_div _ _ hk'.ne' hN'.ne', div_le_div_iff₀ (by positivity) hN']
    nlinarith
  · filter_upwards [eventually_gt_atTop 0] with N hN
    have hN' : (0 : ℝ) < N := by exact_mod_cast hN
    rw [div_le_div_iff₀ hN' hk']
    have : ((N / k : ℕ) : ℝ) ≤ N / k := Nat.cast_div_le
    rw [le_div_iff₀ hk'] at this; linarith

lemma ratio_lin (p q : ℕ) : Tendsto (fun N : ℕ => ((p * N + q : ℕ) : ℝ) / N) atTop (𝓝 (p : ℝ)) := by
  have h : Tendsto (fun N : ℕ => (p : ℝ) + q * (1 / (N : ℝ))) atTop (𝓝 ((p : ℝ) + q * 0)) :=
    tendsto_const_nhds.add (tendsto_one_div_atTop_nhds_zero_nat.const_mul _)
  rw [mul_zero, add_zero] at h
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop 0] with N hN
  have : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
  push_cast
  field_simp

lemma scale (G : ℕ → ℝ) (L lam : ℝ) (M : ℕ → ℕ) (hlam : 0 < lam)
    (hG : Tendsto (fun m : ℕ => G m / (m : ℝ) ^ 2) atTop (𝓝 L))
    (hM : Tendsto (fun N : ℕ => (M N : ℝ) / N) atTop (𝓝 lam)) :
    Tendsto (fun N : ℕ => G (M N) / (N : ℝ) ^ 2) atTop (𝓝 (L * lam ^ 2)) := by
  have hMr : Tendsto (fun N : ℕ => (M N : ℝ)) atTop atTop := by
    have h := hM.pos_mul_atTop hlam tendsto_natCast_atTop_atTop
    refine h.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with N hN
    have : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
    field_simp
  have hMn : Tendsto M atTop atTop := tendsto_natCast_atTop_iff.mp hMr
  have h := (hG.comp hMn).mul (hM.pow 2)
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop 0, hMn.eventually_gt_atTop 0] with N hN hMN
  have h1 : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
  have h2 : (M N : ℝ) ≠ 0 := by exact_mod_cast hMN.ne'
  simp only [Function.comp]
  field_simp

lemma const_tendsto (c : ℝ) : Tendsto (fun N : ℕ => c / (N : ℝ) ^ 2) atTop (𝓝 0) := by
  have h : Tendsto (fun N : ℕ => (N : ℝ) ^ 2) atTop atTop :=
    (tendsto_pow_atTop two_ne_zero).comp tendsto_natCast_atTop_atTop
  exact tendsto_const_nhds.div_atTop h

lemma lin_tendsto (G : ℕ → ℝ) (L : ℝ) (hG : Tendsto (fun m : ℕ => G m / (m : ℝ) ^ 2) atTop (𝓝 L))
    (p q : ℕ) : Tendsto (fun N : ℕ => G (p * N + q) / (N : ℝ) ^ 2) atTop (𝓝 (L * (p : ℝ) ^ 2)) := by
  rcases Nat.eq_zero_or_pos p with rfl | hp
  · simpa using const_tendsto (G q)
  · exact scale G L p (fun N => p * N + q) (by exact_mod_cast hp) hG (ratio_lin p q)

lemma sum_Icc_sub (f : ℕ → ℝ) (lo hi : ℕ) (h1 : 1 ≤ lo) (h2 : lo ≤ hi + 1) :
    ∑ m ∈ Icc lo hi, f m = ∑ m ∈ Ioc 0 hi, f m - ∑ m ∈ Ioc 0 (lo - 1), f m := by
  have hI : Icc lo hi = Ioc (lo - 1) hi := by
    ext x; simp only [Finset.mem_Icc, Finset.mem_Ioc]; omega
  rw [hI, ← Finset.sum_Ioc_consecutive f (Nat.zero_le (lo - 1)) (by omega : lo - 1 ≤ hi)]
  ring

/-- A sum over `[a n + b, c n + e]`, divided by `n²`. -/
lemma icc_tendsto (h : ℕ → ℝ) (L : ℝ) (hS : Tendsto (fun N : ℕ => S h N / (N : ℝ) ^ 2) atTop (𝓝 L))
    (a b c e : ℕ) (hb : 1 ≤ b) (hle : ∀ᶠ n : ℕ in atTop, a * n + b ≤ c * n + e + 1) :
    Tendsto (fun n : ℕ => (∑ m ∈ Icc (a * n + b) (c * n + e), h m) / (n : ℝ) ^ 2) atTop
      (𝓝 (L * (c : ℝ) ^ 2 - L * (a : ℝ) ^ 2)) := by
  have H := (lin_tendsto (S h) L hS c e).sub (lin_tendsto (S h) L hS a (b - 1))
  refine H.congr' ?_
  filter_upwards [hle] with n hn
  rw [sum_Icc_sub _ _ _ (by omega) hn, sub_div]
  have : a * n + b - 1 = a * n + (b - 1) := by omega
  rw [this]; rfl

lemma rec_sum (X Y : ℕ → ℝ) (k : ℕ) (hk : 2 ≤ k) (ε : ℝ) (hX0 : X 0 = 0) (hY0 : Y 0 = 0)
    (h : ∀ N, X N = Y (N / k) + ε * X (N / k)) (N : ℕ) :
    X N = ∑ j ∈ range N, ε ^ j * Y (N / k ^ (j + 1)) := by
  suffices H : ∀ N K, N ≤ K → X N = ∑ j ∈ range K, ε ^ j * Y (N / k ^ (j + 1)) from H N N le_rfl
  intro N
  induction N using Nat.strong_induction_on with
  | _ N ih =>
    intro K hK
    rcases Nat.eq_zero_or_pos N with rfl | hN
    · simp [hX0, hY0]
    · obtain ⟨K', rfl⟩ : ∃ K', K = K' + 1 := ⟨K - 1, by omega⟩
      have hlt : N / k < N := Nat.div_lt_self hN (by omega)
      have hle : N / k ≤ K' := by omega
      rw [h N, ih (N / k) hlt K' hle, Finset.sum_range_succ', add_comm]
      congr 1
      · rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [Nat.div_div_eq_div_mul, ← pow_succ']
        ring
      · simp

lemma tannery_rec (Y : ℕ → ℝ) (L K0 : ℝ) (k : ℕ) (hk : 2 ≤ k) (ε : ℝ) (hε : |ε| ≤ 1)
    (hY : Tendsto (fun M : ℕ => Y M / (M : ℝ) ^ 2) atTop (𝓝 L))
    (hb : ∀ M : ℕ, |Y M| ≤ K0 * (M : ℝ) ^ 2) :
    Tendsto (fun N : ℕ => (∑ j ∈ range N, ε ^ j * Y (N / k ^ (j + 1))) / (N : ℝ) ^ 2) atTop
      (𝓝 (∑' j : ℕ, ε ^ j * (L * (1 / (k : ℝ) ^ 2) ^ (j + 1)))) := by
  have hk0 : (0 : ℝ) < k := by exact_mod_cast (by omega : 0 < k)
  have hk1 : (1 : ℝ) < k := by exact_mod_cast (by omega : 1 < k)
  have hkne : (k : ℝ) ≠ 0 := hk0.ne'
  have key : ∀ j : ℕ, (1 / (k : ℝ) ^ (j + 1)) ^ 2 = (1 / (k : ℝ) ^ 2) ^ (j + 1) := fun j => by
    rw [one_div_pow, one_div_pow, ← pow_mul, ← pow_mul, mul_comm]
  set f : ℕ → ℕ → ℝ := fun N j => if j < N then ε ^ j * Y (N / k ^ (j + 1)) / (N : ℝ) ^ 2 else 0
    with hf
  have hsumf : ∀ N, ∑' j, f N j = (∑ j ∈ range N, ε ^ j * Y (N / k ^ (j + 1))) / (N : ℝ) ^ 2 := by
    intro N
    rw [tsum_eq_sum (s := range N) (fun j hj => by
      simp only [hf]; rw [if_neg (by simpa using hj)]), Finset.sum_div]
    refine Finset.sum_congr rfl fun j hj => ?_
    simp only [hf]; rw [if_pos (Finset.mem_range.mp hj)]
  have hK0 : 0 ≤ K0 := by
    have := hb 1
    simp only [Nat.cast_one, one_pow, mul_one] at this
    exact (abs_nonneg _).trans this
  set r : ℝ := 1 / (k : ℝ) ^ 2 with hr
  have hr0 : 0 ≤ r := by positivity
  have hr1 : r < 1 := by
    rw [hr, div_lt_one (by positivity)]; nlinarith
  have hbound : ∀ N j, ‖f N j‖ ≤ K0 * r ^ j := by
    intro N j
    simp only [hf]
    split_ifs with hj
    · rw [Real.norm_eq_abs, abs_div, abs_mul, abs_pow]
      have hN : 0 < N := by omega
      have hN' : (0 : ℝ) < N := by exact_mod_cast hN
      have hq : ((N / k ^ (j + 1) : ℕ) : ℝ) ≤ N / (k : ℝ) ^ (j + 1) := by
        have := Nat.cast_div_le (α := ℝ) (m := N) (n := k ^ (j + 1))
        push_cast at this; exact this
      have hY' := hb (N / k ^ (j + 1))
      have he : |ε| ^ j ≤ 1 := pow_le_one₀ (abs_nonneg _) hε
      have hq0 : (0 : ℝ) ≤ ((N / k ^ (j + 1) : ℕ) : ℝ) := by positivity
      calc |ε| ^ j * |Y (N / k ^ (j + 1))| / |(N : ℝ) ^ 2|
          ≤ 1 * (K0 * (N / (k : ℝ) ^ (j + 1)) ^ 2) / (N : ℝ) ^ 2 := by
            rw [abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2)]
            apply div_le_div_of_nonneg_right _ (by positivity)
            apply mul_le_mul he _ (abs_nonneg _) zero_le_one
            refine hY'.trans ?_
            apply mul_le_mul_of_nonneg_left _ hK0
            exact pow_le_pow_left₀ hq0 hq 2
        _ = K0 * r ^ (j + 1) := by rw [hr, ← key]; field_simp
        _ ≤ K0 * r ^ j := mul_le_mul_of_nonneg_left (pow_le_pow_of_le_one hr0 hr1.le (by omega)) hK0
    · simp only [norm_zero]; positivity
  have hpt : ∀ j, Tendsto (fun N => f N j) atTop (𝓝 (ε ^ j * (L * r ^ (j + 1)))) := by
    intro j
    have hrat := ratio_div (k ^ (j + 1)) (by positivity)
    push_cast at hrat
    have hs := scale Y L (1 / (k : ℝ) ^ (j + 1)) (fun N => N / k ^ (j + 1)) (by positivity) hY hrat
    have hval : L * (1 / (k : ℝ) ^ (j + 1)) ^ 2 = L * r ^ (j + 1) := by rw [hr, key]
    rw [hval] at hs
    have := hs.const_mul (ε ^ j)
    refine this.congr' ?_
    filter_upwards [eventually_gt_atTop j] with N hN
    simp only [hf, if_pos hN]; ring
  have := tendsto_tsum_of_dominated_convergence (bound := fun j => K0 * r ^ j)
    ((summable_geometric_of_lt_one hr0 hr1).mul_left K0) hpt (Eventually.of_forall hbound)
  exact this.congr fun N => hsumf N

lemma tsum_geom_one (L r : ℝ) (h0 : 0 ≤ r) (h1 : r < 1) :
    ∑' j : ℕ, (1 : ℝ) ^ j * (L * r ^ (j + 1)) = L * r / (1 - r) := by
  have : ∀ j : ℕ, (1 : ℝ) ^ j * (L * r ^ (j + 1)) = (L * r) * r ^ j := fun j => by ring
  rw [tsum_congr this, tsum_mul_left, tsum_geometric_of_lt_one h0 h1, div_eq_mul_inv]

/-! ### The classes -/

/-- Indicator of even `m`. -/
def ev (m : ℕ) : ℝ := if Even m then 1 else 0
/-- Indicator of odd `m`. -/
def od (m : ℕ) : ℝ := if Odd m then 1 else 0
/-- Indicators of `m ≡ 0, 2, 4 (mod 6)`. -/
def g0 (m : ℕ) : ℝ := if m % 6 = 0 then 1 else 0
def g2 (m : ℕ) : ℝ := if m % 6 = 2 then 1 else 0
def g4 (m : ℕ) : ℝ := if m % 6 = 4 then 1 else 0
/-- The character mod 3. -/
def w (m : ℕ) : ℝ := if m % 3 = 1 then 1 else if m % 3 = 2 then -1 else 0
def evw (m : ℕ) : ℝ := ev m * w m

lemma abs_ind_le {p : Prop} [Decidable p] : |(if p then (1 : ℝ) else 0)| ≤ 1 := by
  split_ifs <;> simp

lemma abs_w_le (m : ℕ) : |w m| ≤ 1 := by unfold w; split_ifs <;> simp

lemma w_mul (a b : ℕ) : w (a * b) = w a * w b := by
  have h : (a * b) % 3 = (a % 3) * (b % 3) % 3 := Nat.mul_mod a b 3
  have ha : a % 3 < 3 := Nat.mod_lt _ (by norm_num)
  have hb : b % 3 < 3 := Nat.mod_lt _ (by norm_num)
  unfold w
  interval_cases hx : a % 3 <;> interval_cases hy : b % 3 <;> simp [h]

lemma w_two_mul (j : ℕ) : w (2 * j) = - w j := by
  unfold w
  rcases (show j % 3 = 0 ∨ j % 3 = 1 ∨ j % 3 = 2 by omega) with h | h | h
  · have h' : (2 * j) % 3 = 0 := by omega
    simp [h, h']
  · have h' : (2 * j) % 3 = 2 := by omega
    simp [h, h']
  · have h' : (2 * j) % 3 = 1 := by omega
    simp [h, h']

lemma F_one_eq (N : ℕ) : F (fun _ => 1) N = totSum N := by simp [F, S, totSum]

theorem F_one_tendsto :
    Tendsto (fun N : ℕ => F (fun _ => 1) N / (N : ℝ) ^ 2) atTop (𝓝 (3 / Real.pi ^ 2)) := by
  simp only [F_one_eq]; exact totSum_tendsto

lemma F_ev_rec (N : ℕ) : F ev N = F (fun _ => 1) (N / 2) + F ev (N / 2) := by
  have h1 : ∀ M, F ev M = ∑ j ∈ Ioc 0 (M / 2), ((2 * j).totient : ℝ) := by
    intro M
    simp only [F, S, ev, mul_ite, mul_one, mul_zero, even_iff_two_dvd]
    rw [← Finset.sum_filter, sum_filter_dvd _ 2 M two_pos]
  have h2 : ∀ M, F ev M = ∑ j ∈ Ioc 0 M, if 2 ∣ j then (j.totient : ℝ) else 0 := by
    intro M; simp only [F, S, ev, mul_ite, mul_one, mul_zero, even_iff_two_dvd]
  rw [h1 N, h2 (N / 2)]
  simp only [F, S, mul_one]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rcases Nat.even_or_odd j with h | h
  · rw [Nat.totient_two_mul_of_even h, if_pos (even_iff_two_dvd.mp h)]; push_cast; ring
  · rw [Nat.totient_two_mul_of_odd h, if_neg (by rw [← even_iff_two_dvd]; exact Nat.not_even_iff_odd.mpr h)]
    simp

theorem F_ev_tendsto : Tendsto (fun N : ℕ => F ev N / (N : ℝ) ^ 2) atTop (𝓝 (1 / Real.pi ^ 2)) := by
  have hrec := rec_sum (F ev) (F (fun _ => 1)) 2 le_rfl 1 (F_zero _) (F_zero _)
    (fun N => by rw [F_ev_rec, one_mul])
  have ht := tannery_rec (F (fun _ => 1)) (3 / Real.pi ^ 2) 1 2 le_rfl 1 (by simp) F_one_tendsto
    (fun M => F_bound _ 1 (fun _ => by simp) M)
  have hlim : (∑' j : ℕ, (1 : ℝ) ^ j * (3 / Real.pi ^ 2 * (1 / ((2 : ℕ) : ℝ) ^ 2) ^ (j + 1)))
      = 1 / Real.pi ^ 2 := by
    rw [tsum_geom_one _ _ (by positivity) (by norm_num)]
    have := Real.pi_pos
    push_cast; field_simp; ring
  rw [← hlim]
  exact ht.congr fun N => by rw [hrec N]

lemma F_congr (g h : ℕ → ℝ) (hgh : ∀ m, g m = h m) (N : ℕ) : F g N = F h N := by
  simp only [F, S, hgh]

theorem F_od_tendsto : Tendsto (fun N : ℕ => F od N / (N : ℝ) ^ 2) atTop (𝓝 (2 / Real.pi ^ 2)) := by
  have h := (F_one_tendsto.sub F_ev_tendsto)
  have hv : 3 / Real.pi ^ 2 - 1 / Real.pi ^ 2 = 2 / Real.pi ^ 2 := by ring
  rw [hv] at h
  refine h.congr fun N => ?_
  have hc : ∀ m, od m = 1 * 1 + (-1) * ev m + 0 * ev m := by
    intro m; simp only [od, ev, Nat.odd_iff, Nat.even_iff]; split_ifs <;> first | omega | norm_num
  rw [F_congr od _ hc, F_lin3 1 (-1) 0 (fun _ => 1) ev ev]
  ring

lemma filter_real {P : ℕ → Prop} [DecidablePred P] (s : Finset ℕ) (f : ℕ → ℝ) :
    ∑ m ∈ s.filter P, f m = ∑ m ∈ s, f m * (if P m then 1 else 0) := by
  rw [Finset.sum_filter]
  exact Finset.sum_congr rfl fun m _ => by split_ifs <;> simp

lemma tot_icc (g : ℕ → ℝ) (L : ℝ) (hg : Tendsto (fun N : ℕ => F g N / (N : ℝ) ^ 2) atTop (𝓝 L))
    (a b c e : ℕ) (hb : 1 ≤ b) (hle : ∀ᶠ n : ℕ in atTop, a * n + b ≤ c * n + e + 1) :
    Tendsto (fun n : ℕ => (∑ m ∈ Icc (a * n + b) (c * n + e), (m.totient : ℝ) * g m) / (n : ℝ) ^ 2)
      atTop (𝓝 (L * (c : ℝ) ^ 2 - L * (a : ℝ) ^ 2)) :=
  icc_tendsto (fun m => (m.totient : ℝ) * g m) L hg a b c e hb hle


end DodAngles.Mean
