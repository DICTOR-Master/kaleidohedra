import HeptaCounts.MeanTotient

/-!
# The growth constants of the heptahedra builds (Corollary 2 of the counts paper)

From `Σ_{m ≤ N} φ(m) / N² → 3 / π²` (`totSum_tendsto`) we prove the shares of the classes used by the formulas:
even `m` carry `1/3` of the sum, odd `m` `2/3`, `m ≡ 0 (mod 6)` `1/12`, `m ≡ 2` and `m ≡ 4 (mod 6)` `1/8` each, and
`Σ_{odd m ≤ N} q(m) / N² → 1 / (2π²)` (the quarter identity). Even and `6 ∣ m` by the recursions
`E(N) = Φ(N/2) + E(N/2)`, `U(N) = 2E(N/3) + U(N/3)` and dominated convergence; the split of `m ≡ 2, 4 (mod 6)` by the
character mod 3, whose twisted sum is `o(N²)` by the Möbius mean-value lemma. Then the limits of `a(n) / n²` for the
formulas of Theorem 1: `36/π²` (octahedron), `144/π²` (cube), `45 + 90/π²` (icosahedron), and for the tetrahedron
`261/(8π²)` along `n ≡ 0, 1 (mod 3)` and `135/(4π²)` along `n ≡ 2 (mod 3)`, so no single limit.
The formulas are those of the Lean entry (`octahedronFormula`, ...), word for word; the entry proves that they are the
direction counts (`octahedron_formula`, ...). With Claude (Anthropic).
-/

open Finset Filter Topology ArithmeticFunction
open scoped ArithmeticFunction.Moebius

namespace HeptaCounts.Growth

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

lemma F_g0_rec (N : ℕ) : F g0 N = 2 * F ev (N / 3) + F g0 (N / 3) := by
  have hg : ∀ M, F g0 M = ∑ j ∈ Ioc 0 (M / 6), ((6 * j).totient : ℝ) := by
    intro M
    have : ∀ m, (m % 6 = 0) = (6 ∣ m) := fun m => propext (Nat.dvd_iff_mod_eq_zero ..).symm
    simp only [F, S, g0, mul_ite, mul_one, mul_zero, this]
    rw [← Finset.sum_filter, sum_filter_dvd _ 6 M (by norm_num)]
  have he : ∀ M, F ev M = ∑ j ∈ Ioc 0 (M / 2), ((2 * j).totient : ℝ) := by
    intro M
    simp only [F, S, ev, mul_ite, mul_one, mul_zero, even_iff_two_dvd]
    rw [← Finset.sum_filter, sum_filter_dvd _ 2 M two_pos]
  have h3 : F g0 (N / 3) = ∑ j ∈ (Ioc 0 (N / 6)).filter (3 ∣ ·), ((2 * j).totient : ℝ) := by
    rw [hg, sum_filter_dvd (fun j => ((2 * j).totient : ℝ)) 3 (N / 6) (by norm_num),
      Nat.div_div_eq_div_mul, Nat.div_div_eq_div_mul]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [show 2 * (3 * j) = 6 * j by ring]
  rw [hg N, he (N / 3), h3, Nat.div_div_eq_div_mul, Finset.sum_filter, Finset.mul_sum,
    ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [show 6 * j = 3 * (2 * j) by ring]
  by_cases h : 3 ∣ j
  · rw [Nat.totient_mul_of_prime_of_dvd Nat.prime_three (Dvd.dvd.mul_left h 2), if_pos h]
    push_cast; ring
  · have h' : ¬ 3 ∣ 2 * j := by omega
    rw [Nat.totient_mul_of_prime_of_not_dvd Nat.prime_three h', if_neg h]
    norm_num

theorem F_g0_tendsto : Tendsto (fun N : ℕ => F g0 N / (N : ℝ) ^ 2) atTop (𝓝 (1 / (4 * Real.pi ^ 2))) := by
  have hrec := rec_sum (F g0) (fun M => 2 * F ev M) 3 (by norm_num) 1 (F_zero _) (by simp [F_zero])
    (fun N => by rw [F_g0_rec, one_mul])
  have hY : Tendsto (fun M : ℕ => 2 * F ev M / (M : ℝ) ^ 2) atTop (𝓝 (2 * (1 / Real.pi ^ 2))) :=
    (F_ev_tendsto.const_mul 2).congr fun M => by ring
  have ht := tannery_rec (fun M => 2 * F ev M) (2 * (1 / Real.pi ^ 2)) 2 3 (by norm_num) 1 (by simp) hY
    (fun M => by
      have := F_bound ev 1 (fun _ => abs_ind_le) M
      rw [abs_mul, abs_two]; linarith)
  have hlim : (∑' j : ℕ, (1 : ℝ) ^ j * (2 * (1 / Real.pi ^ 2) * (1 / ((3 : ℕ) : ℝ) ^ 2) ^ (j + 1)))
      = 1 / (4 * Real.pi ^ 2) := by
    rw [tsum_geom_one _ _ (by positivity) (by norm_num)]
    have := Real.pi_pos
    push_cast; field_simp; ring
  rw [← hlim]
  exact ht.congr fun N => by rw [hrec N]

/-- `φ(m) χ₃(m)` by Möbius inversion. -/
lemma tw_pointwise (m : ℕ) : (m.totient : ℝ) * w m
    = ∑ d ∈ m.divisors, ((μ d : ℝ) * w d) * ((m / d : ℕ) : ℝ) * w (m / d) := by
  rw [totient_real m, Finset.sum_mul]
  refine Finset.sum_congr rfl fun d hd => ?_
  have hdm : d ∣ m := Nat.dvd_of_mem_divisors hd
  have : w m = w d * w (m / d) := by rw [← w_mul, Nat.mul_div_cancel' hdm]
  rw [this]; ring

lemma sum_w_closed (y : ℕ) : ∑ e ∈ Ioc 0 y, (e : ℝ) * w e =
    if y % 3 = 0 then -((y / 3 : ℕ) : ℝ) else if y % 3 = 1 then 2 * ((y / 3 : ℕ) : ℝ) + 1
      else -((y / 3 : ℕ) : ℝ) - 1 := by
  induction y with
  | zero => simp
  | succ y ih =>
    rw [Finset.sum_Ioc_succ_top (Nat.zero_le y), ih]
    have h3 : (y : ℝ) = 3 * ((y / 3 : ℕ) : ℝ) + ((y % 3 : ℕ) : ℝ) := by
      exact_mod_cast (Nat.div_add_mod y 3).symm
    rcases (show y % 3 = 0 ∨ y % 3 = 1 ∨ y % 3 = 2 by omega) with h | h | h
    · have h1 : (y + 1) % 3 = 1 := by omega
      have h2 : (y + 1) / 3 = y / 3 := by omega
      simp only [w, h, h1, h2] at h3 ⊢; norm_num at h3 ⊢; linarith
    · have h1 : (y + 1) % 3 = 2 := by omega
      have h2 : (y + 1) / 3 = y / 3 := by omega
      simp only [w, h, h1, h2] at h3 ⊢; norm_num at h3 ⊢; linarith
    · have h1 : (y + 1) % 3 = 0 := by omega
      have h2 : (y + 1) / 3 = y / 3 + 1 := by omega
      simp only [w, h, h1, h2] at h3 ⊢; norm_num at h3 ⊢; linarith

lemma sum_w_bound (y : ℕ) : |(∑ e ∈ Ioc 0 y, (e : ℝ) * w e) - 0 * (y : ℝ) ^ 2 / 2| ≤ 1 * (y : ℝ) := by
  rw [sum_w_closed]
  have h3 : (y : ℝ) = 3 * ((y / 3 : ℕ) : ℝ) + ((y % 3 : ℕ) : ℝ) := by
    exact_mod_cast (Nat.div_add_mod y 3).symm
  have hq : (0 : ℝ) ≤ ((y / 3 : ℕ) : ℝ) := by positivity
  rcases (show y % 3 = 0 ∨ y % 3 = 1 ∨ y % 3 = 2 by omega) with h | h | h
  · simp only [h] at h3 ⊢; norm_num at h3 ⊢; exact Nat.div_le_self y 3
  · simp only [h] at h3 ⊢; norm_num at h3 ⊢; rw [abs_le]; constructor <;> linarith
  · simp only [h] at h3 ⊢; norm_num at h3 ⊢; rw [abs_le]; constructor <;> linarith

theorem F_w_tendsto : Tendsto (fun N : ℕ => F w N / (N : ℝ) ^ 2) atTop (𝓝 0) := by
  have h := moebius_asymptotic (fun d => (μ d : ℝ) * w d) w 0 1 zero_le_one
    (fun d => by
      rw [abs_mul]
      have h1 : |(μ d : ℝ)| ≤ 1 := by exact_mod_cast abs_moebius_le_one
      have h2 := abs_w_le d
      nlinarith [abs_nonneg (μ d : ℝ), abs_nonneg (w d)]) sum_w_bound
  simp only [zero_div, zero_mul] at h
  refine h.congr fun N => ?_
  simp only [F, S]
  rw [Finset.sum_congr rfl fun m _ => tw_pointwise m]

lemma F_evw_rec (N : ℕ) : F evw N = -F w (N / 2) + (-1) * F evw (N / 2) := by
  have h1 : ∀ M, F evw M = ∑ j ∈ Ioc 0 (M / 2), ((2 * j).totient : ℝ) * w (2 * j) := by
    intro M
    simp only [F, S, evw, ev, ite_mul, one_mul, zero_mul, mul_ite, mul_zero, even_iff_two_dvd]
    rw [← Finset.sum_filter, sum_filter_dvd _ 2 M two_pos]
  have h2 : ∀ M, F evw M = ∑ j ∈ Ioc 0 M, if 2 ∣ j then (j.totient : ℝ) * w j else 0 := by
    intro M
    simp only [F, S, evw, ev, ite_mul, one_mul, zero_mul, mul_ite, mul_zero, even_iff_two_dvd]
  rw [h1 N, h2 (N / 2)]
  simp only [F, S]
  rw [neg_one_mul, ← neg_add, ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [w_two_mul]
  rcases Nat.even_or_odd j with h | h
  · rw [Nat.totient_two_mul_of_even h, if_pos (even_iff_two_dvd.mp h)]; push_cast; ring
  · rw [Nat.totient_two_mul_of_odd h, if_neg (by rw [← even_iff_two_dvd]; exact Nat.not_even_iff_odd.mpr h)]
    ring

theorem F_evw_tendsto : Tendsto (fun N : ℕ => F evw N / (N : ℝ) ^ 2) atTop (𝓝 0) := by
  have hrec := rec_sum (F evw) (fun M => -F w M) 2 le_rfl (-1) (F_zero _) (by simp [F_zero])
    F_evw_rec
  have hY : Tendsto (fun M : ℕ => -F w M / (M : ℝ) ^ 2) atTop (𝓝 (-0)) :=
    F_w_tendsto.neg.congr fun M => by ring
  have ht := tannery_rec (fun M => -F w M) (-0) 1 2 le_rfl (-1) (by simp) hY
    (fun M => by rw [abs_neg]; exact F_bound w 1 abs_w_le M)
  simp only [neg_zero, zero_mul, mul_zero, tsum_zero] at ht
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

theorem F_g2_tendsto : Tendsto (fun N : ℕ => F g2 N / (N : ℝ) ^ 2) atTop (𝓝 (3 / (8 * Real.pi ^ 2))) := by
  have h := ((F_ev_tendsto.const_mul (1 / 2)).add (F_g0_tendsto.const_mul (-1 / 2))).add
    (F_evw_tendsto.const_mul (-1 / 2))
  have hv : 1 / 2 * (1 / Real.pi ^ 2) + -1 / 2 * (1 / (4 * Real.pi ^ 2)) + -1 / 2 * 0
      = 3 / (8 * Real.pi ^ 2) := by
    have := Real.pi_pos; field_simp; ring
  rw [hv] at h
  refine h.congr fun N => ?_
  have hc : ∀ m, g2 m = 1 / 2 * ev m + (-1 / 2) * g0 m + (-1 / 2) * evw m := by
    intro m; simp only [g2, g0, evw, ev, w, Nat.even_iff]; split_ifs <;> first | omega | norm_num
  rw [F_congr g2 _ hc, F_lin3]
  ring

theorem F_g4_tendsto : Tendsto (fun N : ℕ => F g4 N / (N : ℝ) ^ 2) atTop (𝓝 (3 / (8 * Real.pi ^ 2))) := by
  have h := ((F_ev_tendsto.const_mul (1 / 2)).add (F_g0_tendsto.const_mul (-1 / 2))).add
    (F_evw_tendsto.const_mul (1 / 2))
  have hv : 1 / 2 * (1 / Real.pi ^ 2) + -1 / 2 * (1 / (4 * Real.pi ^ 2)) + 1 / 2 * 0
      = 3 / (8 * Real.pi ^ 2) := by
    have := Real.pi_pos; field_simp; ring
  rw [hv] at h
  refine h.congr fun N => ?_
  have hc : ∀ m, g4 m = 1 / 2 * ev m + (-1 / 2) * g0 m + (1 / 2) * evw m := by
    intro m; simp only [g4, g0, evw, ev, w, Nat.even_iff]; split_ifs <;> first | omega | norm_num
  rw [F_congr g4 _ hc, F_lin3]
  ring

/-! ### The quarter sums -/

/-- `χ₄` as a real function. -/
def chi4 (e : ℕ) : ℝ := (ZMod.χ₄ (e : ZMod 4) : ℝ)

lemma chi4_eq (e : ℕ) : chi4 e = if e % 2 = 0 then 0 else if e % 4 = 1 then 1 else -1 := by
  unfold chi4; rw [ZMod.χ₄_nat_eq_if_mod_four]; split_ifs <;> simp

lemma sum_chi4_bound (y : ℕ) : |∑ e ∈ Ioc 0 y, chi4 e| ≤ 1 := by
  have h : ∀ y : ℕ, ∑ e ∈ Ioc 0 y, chi4 e = if y % 4 = 1 ∨ y % 4 = 2 then 1 else 0 := by
    intro y
    induction y with
    | zero => simp
    | succ y ih =>
      rw [Finset.sum_Ioc_succ_top (Nat.zero_le y), ih, chi4_eq]
      rcases (show y % 4 = 0 ∨ y % 4 = 1 ∨ y % 4 = 2 ∨ y % 4 = 3 by omega) with h | h | h | h
      · have h1 : (y + 1) % 4 = 1 := by omega
        have h2 : (y + 1) % 2 = 1 := by omega
        simp [h, h1, h2]
      · have h1 : (y + 1) % 4 = 2 := by omega
        have h2 : (y + 1) % 2 = 0 := by omega
        simp [h, h1, h2]
      · have h1 : (y + 1) % 4 = 3 := by omega
        have h2 : (y + 1) % 2 = 1 := by omega
        simp [h, h1, h2]
      · have h1 : (y + 1) % 4 = 0 := by omega
        have h2 : (y + 1) % 2 = 0 := by omega
        simp [h, h1, h2]
  rw [h]; split_ifs <;> simp

/-- `Σ_{odd m ≤ N} q(m)`. -/
def Qs (N : ℕ) : ℝ := S (fun m => (quarter m : ℝ) * od m) N

lemma quarter_real (m : ℕ) : (quarter m : ℝ) * od m = (1 / 4 : ℝ) * ((m.totient : ℝ) * od m)
    + (1 / 4 : ℝ) * (od m * (-2 * (if m = 1 then 1 else 0)
      + ∑ d ∈ m.divisors, (μ d : ℝ) * chi4 (m / d))) := by
  by_cases hm : Odd m
  · have h := HeptaCounts.quarter_identity m hm
    have h' := congrArg (fun z : ℤ => (z : ℝ)) h
    simp only [Int.cast_mul, Int.cast_add, Int.cast_sub, Int.cast_sum, Int.cast_natCast,
      Int.cast_ofNat, Int.cast_ite, Int.cast_one, Int.cast_zero] at h'
    simp only [od, if_pos hm, mul_one, one_mul, chi4]
    linarith
  · simp [od, hm]

lemma R_pointwise (m : ℕ) : od m * ∑ d ∈ m.divisors, (μ d : ℝ) * chi4 (m / d)
    = ∑ d ∈ m.divisors, (od d * (μ d : ℝ)) * chi4 (m / d) := by
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun d hd => ?_
  have hdm : d ∣ m := Nat.dvd_of_mem_divisors hd
  by_cases hm : Odd m
  · have hd' : Odd d := Odd.of_dvd_nat hm hdm
    simp [od, hm, hd']
  · by_cases hd' : Odd d
    · have he : ¬ Odd (m / d) := by
        intro he
        apply hm
        rw [← Nat.mul_div_cancel' hdm]; exact hd'.mul he
      have : chi4 (m / d) = 0 := by
        rw [chi4_eq, if_pos]; rw [← Nat.even_iff]; exact Nat.not_odd_iff_even.mp he
      simp [this]
    · simp [od, hm, hd']

lemma R_bound (N : ℕ) : |∑ m ∈ Ioc 0 N, od m * ∑ d ∈ m.divisors, (μ d : ℝ) * chi4 (m / d)| ≤ N := by
  rw [Finset.sum_congr rfl fun m _ => R_pointwise m,
    sum_divisors_swap (fun d e => (od d * (μ d : ℝ)) * chi4 e) N]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  have h : ∀ d ∈ Ioc 0 N, |∑ e ∈ Ioc 0 (N / d), (od d * (μ d : ℝ)) * chi4 e| ≤ 1 := by
    intro d _
    rw [← Finset.mul_sum, abs_mul]
    have h1 : |od d * (μ d : ℝ)| ≤ 1 := by
      rw [abs_mul]
      have := abs_ind_le (p := Odd d)
      have h2 : |(μ d : ℝ)| ≤ 1 := by exact_mod_cast abs_moebius_le_one
      unfold od
      nlinarith [abs_nonneg (μ d : ℝ), abs_nonneg (if Odd d then (1 : ℝ) else 0)]
    have h2 := sum_chi4_bound (N / d)
    nlinarith [abs_nonneg (od d * (μ d : ℝ)), abs_nonneg (∑ e ∈ Ioc 0 (N / d), chi4 e)]
  refine (Finset.sum_le_sum h).trans ?_
  simp

theorem Qs_tendsto : Tendsto (fun N : ℕ => Qs N / (N : ℝ) ^ 2) atTop (𝓝 (1 / (2 * Real.pi ^ 2))) := by
  have hrest : Tendsto (fun N : ℕ => (1 / 4 : ℝ) * (∑ m ∈ Ioc 0 N, od m * (-2 * (if m = 1 then 1 else 0)
      + ∑ d ∈ m.divisors, (μ d : ℝ) * chi4 (m / d))) / (N : ℝ) ^ 2) atTop (𝓝 0) := by
    have hlim : Tendsto (fun N : ℕ => (1 / 4 : ℝ) * (2 + N) / (N : ℝ) ^ 2) atTop (𝓝 0) := by
      have h1 := const_tendsto (1 / 2)
      have h2 : Tendsto (fun N : ℕ => (1 / 4 : ℝ) * (1 / (N : ℝ))) atTop (𝓝 ((1 / 4) * 0)) :=
        tendsto_one_div_atTop_nhds_zero_nat.const_mul _
      rw [mul_zero] at h2
      have := h1.add h2
      rw [add_zero] at this
      refine this.congr' ?_
      filter_upwards [eventually_gt_atTop 0] with N hN
      have : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
      field_simp; ring
    refine squeeze_zero_norm' ?_ hlim
    filter_upwards [eventually_gt_atTop 0] with N hN
    rw [Real.norm_eq_abs, abs_div, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2),
      abs_of_pos (by norm_num : (0 : ℝ) < 1 / 4)]
    apply div_le_div_of_nonneg_right _ (by positivity)
    apply mul_le_mul_of_nonneg_left _ (by norm_num)
    have hsplit : ∑ m ∈ Ioc 0 N, od m * (-2 * (if m = 1 then 1 else 0)
        + ∑ d ∈ m.divisors, (μ d : ℝ) * chi4 (m / d))
        = -2 * ∑ m ∈ Ioc 0 N, od m * (if m = 1 then 1 else 0)
          + ∑ m ∈ Ioc 0 N, od m * ∑ d ∈ m.divisors, (μ d : ℝ) * chi4 (m / d) := by
      rw [Finset.mul_sum, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun m _ => by ring
    rw [hsplit]
    have h1 : |∑ m ∈ Ioc 0 N, od m * (if m = 1 then (1 : ℝ) else 0)| ≤ 1 := by
      simp only [mul_ite, mul_one, mul_zero, Finset.sum_ite_eq']
      split_ifs
      · simp [od]
      · simp
    have h2 := R_bound N
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_neg, abs_two]; linarith
  have h := (F_od_tendsto.const_mul (1 / 4)).add hrest
  have hv : 1 / 4 * (2 / Real.pi ^ 2) + 0 = 1 / (2 * Real.pi ^ 2) := by
    have := Real.pi_pos; field_simp; ring
  rw [hv] at h
  refine h.congr fun N => ?_
  simp only [Qs, S, F]
  rw [Finset.sum_congr rfl fun m _ => quarter_real m, Finset.sum_add_distrib, ← Finset.mul_sum,
    ← Finset.mul_sum]
  ring

/-! ### The formulas of the Lean entry, word for word -/

/-- The octahedron formula. -/
def octahedronFormula (n : ℕ) : ℕ :=
  4 * (1 + (∑ m ∈ (Finset.Icc 2 (n + 1)).filter Even, m.totient) + ∑ m ∈ (Finset.Icc 3 (2 * n + 3)).filter Odd, m.totient)
/-- The tetrahedron formula. -/
def tetrahedronFormula (n : ℕ) : ℕ :=
  3 * (1 + (∑ m ∈ Finset.Icc 2 (n + 1), m.totient) + (∑ m ∈ (Finset.Icc (n + 2) (2 * n + 3)).filter Odd, m.totient)
    + ∑ m ∈ (Finset.Icc (n + 2) (2 * n)).filter (fun m => Even m ∧ (m % 6 = 2 * n % 6 ∨ m % 6 = (2 * n + 4) % 6)),
      m.totient)
/-- The cube formula. -/
def cubeFormula (n : ℕ) : ℕ :=
  6 * (1 + (∑ m ∈ Finset.Icc 2 (2 * n + 3), m.totient) + 2 * ∑ m ∈ (Finset.Icc (2 * n + 5) (4 * n + 5)).filter Odd, quarter m)
/-- The icosahedron formula. -/
def icosahedronFormula (n : ℕ) : ℕ :=
  if n = 0 then 50 else
    10 * (9 * n ^ 2 / 2 + 2 * n + 4 - (if 3 ∣ n then 2 else 0) + (∑ m ∈ Finset.Icc 3 (n + 1), m.totient)
      + ∑ m ∈ (Finset.Icc (n + 2) (2 * n + 3)).filter Odd, m.totient)

lemma filter_real {P : ℕ → Prop} [DecidablePred P] (s : Finset ℕ) (f : ℕ → ℝ) :
    ∑ m ∈ s.filter P, f m = ∑ m ∈ s, f m * (if P m then 1 else 0) := by
  rw [Finset.sum_filter]
  exact Finset.sum_congr rfl fun m _ => by split_ifs <;> simp

lemma tot_icc (g : ℕ → ℝ) (L : ℝ) (hg : Tendsto (fun N : ℕ => F g N / (N : ℝ) ^ 2) atTop (𝓝 L))
    (a b c e : ℕ) (hb : 1 ≤ b) (hle : ∀ᶠ n : ℕ in atTop, a * n + b ≤ c * n + e + 1) :
    Tendsto (fun n : ℕ => (∑ m ∈ Icc (a * n + b) (c * n + e), (m.totient : ℝ) * g m) / (n : ℝ) ^ 2)
      atTop (𝓝 (L * (c : ℝ) ^ 2 - L * (a : ℝ) ^ 2)) :=
  icc_tendsto (fun m => (m.totient : ℝ) * g m) L hg a b c e hb hle

/-- **Corollary 2, octahedron**: `a(n) / n² → 36 / π²`. -/
theorem octahedron_growth :
    Tendsto (fun n : ℕ => (octahedronFormula n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 (36 / Real.pi ^ 2)) := by
  have h1 := tot_icc ev _ F_ev_tendsto 0 2 1 1 (by norm_num) (Eventually.of_forall fun n => by omega)
  have h2 := tot_icc od _ F_od_tendsto 0 3 2 3 (by norm_num) (Eventually.of_forall fun n => by omega)
  have h := ((const_tendsto 1).add (h1.add h2)).const_mul 4
  have hv : (4 : ℝ) * (0 + (1 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2 - 1 / Real.pi ^ 2 * ((0 : ℕ) : ℝ) ^ 2
      + (2 / Real.pi ^ 2 * ((2 : ℕ) : ℝ) ^ 2 - 2 / Real.pi ^ 2 * ((0 : ℕ) : ℝ) ^ 2))) = 36 / Real.pi ^ 2 := by
    push_cast; ring
  rw [hv] at h
  refine h.congr fun n => ?_
  simp only [octahedronFormula, zero_mul, zero_add, one_mul]
  push_cast
  simp only [filter_real, ev, od]
  ring

/-- **Corollary 2, cube**: `a(n) / n² → 144 / π²`. -/
theorem cube_growth :
    Tendsto (fun n : ℕ => (cubeFormula n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 (144 / Real.pi ^ 2)) := by
  have h1 := tot_icc (fun _ => 1) _ F_one_tendsto 0 2 2 3 (by norm_num) (Eventually.of_forall fun n => by omega)
  have h2 := icc_tendsto (fun m => (quarter m : ℝ) * od m) _ Qs_tendsto 2 5 4 5 (by norm_num)
    (Eventually.of_forall fun n => by omega)
  have h := ((const_tendsto 1).add (h1.add (h2.const_mul 2))).const_mul 6
  have hv : (6 : ℝ) * (0 + (3 / Real.pi ^ 2 * ((2 : ℕ) : ℝ) ^ 2 - 3 / Real.pi ^ 2 * ((0 : ℕ) : ℝ) ^ 2
      + 2 * (1 / (2 * Real.pi ^ 2) * ((4 : ℕ) : ℝ) ^ 2 - 1 / (2 * Real.pi ^ 2) * ((2 : ℕ) : ℝ) ^ 2)))
      = 144 / Real.pi ^ 2 := by
    have := Real.pi_pos; push_cast; field_simp; ring
  rw [hv] at h
  refine h.congr fun n => ?_
  simp only [cubeFormula, zero_mul, zero_add]
  push_cast
  simp only [filter_real, od, mul_one]
  ring

lemma quad_tendsto : Tendsto (fun n : ℕ =>
    ((9 * n ^ 2 / 2 + 2 * n + 4 - (if 3 ∣ n then 2 else 0) : ℕ) : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 (9 / 2)) := by
  have hb : ∀ n : ℕ, 9 * n ^ 2 + 4 * n + 3 ≤ 2 * (9 * n ^ 2 / 2 + 2 * n + 4 - (if 3 ∣ n then 2 else 0)) ∧
      2 * (9 * n ^ 2 / 2 + 2 * n + 4 - (if 3 ∣ n then 2 else 0)) ≤ 9 * n ^ 2 + 4 * n + 8 := by
    intro n
    generalize n ^ 2 = s
    split_ifs <;> omega
  have hlim : ∀ c : ℝ, Tendsto (fun n : ℕ => (9 * (n : ℝ) ^ 2 + 4 * n + c) / (2 * (n : ℝ) ^ 2)) atTop
      (𝓝 (9 / 2)) := by
    intro c
    have h1 : Tendsto (fun n : ℕ => 9 / 2 + 2 * (1 / (n : ℝ)) + c / 2 / (n : ℝ) ^ 2) atTop
        (𝓝 (9 / 2 + 2 * 0 + 0)) :=
      (tendsto_const_nhds.add (tendsto_one_div_atTop_nhds_zero_nat.const_mul 2)).add (const_tendsto _)
    rw [mul_zero, add_zero, add_zero] at h1
    refine h1.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with n hn
    have : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
    field_simp; ring
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' (hlim 3) (hlim 8) ?_ ?_
  · filter_upwards [eventually_gt_atTop 0] with n hn
    have hn' : (0 : ℝ) < (n : ℝ) ^ 2 := by positivity
    rw [div_le_div_iff₀ (by positivity) hn']
    have := (hb n).1
    have h' : (9 * (n : ℝ) ^ 2 + 4 * n + 3) ≤ 2 * ((9 * n ^ 2 / 2 + 2 * n + 4 - (if 3 ∣ n then 2 else 0) : ℕ) : ℝ) := by
      exact_mod_cast this
    nlinarith
  · filter_upwards [eventually_gt_atTop 0] with n hn
    have hn' : (0 : ℝ) < (n : ℝ) ^ 2 := by positivity
    rw [div_le_div_iff₀ hn' (by positivity)]
    have := (hb n).2
    have h' : 2 * ((9 * n ^ 2 / 2 + 2 * n + 4 - (if 3 ∣ n then 2 else 0) : ℕ) : ℝ) ≤ (9 * (n : ℝ) ^ 2 + 4 * n + 8) := by
      exact_mod_cast this
    nlinarith

/-- **Corollary 2, icosahedron**: `a(n) / n² → 45 + 90 / π²`. -/
theorem icosahedron_growth :
    Tendsto (fun n : ℕ => (icosahedronFormula n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 (45 + 90 / Real.pi ^ 2)) := by
  have h1 := tot_icc (fun _ => 1) _ F_one_tendsto 0 3 1 1 (by norm_num)
    ((eventually_ge_atTop 1).mono fun n (hn : 1 ≤ n) => by omega)
  have h2 := tot_icc od _ F_od_tendsto 1 2 2 3 (by norm_num) (Eventually.of_forall fun n => by omega)
  have h := (quad_tendsto.add (h1.add h2)).const_mul 10
  have hv : (10 : ℝ) * (9 / 2 + (3 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2 - 3 / Real.pi ^ 2 * ((0 : ℕ) : ℝ) ^ 2
      + (2 / Real.pi ^ 2 * ((2 : ℕ) : ℝ) ^ 2 - 2 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2)))
      = 45 + 90 / Real.pi ^ 2 := by
    push_cast; ring
  rw [hv] at h
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop 0] with n hn
  simp only [icosahedronFormula, if_neg hn.ne', zero_mul, zero_add, one_mul]
  rw [Nat.cast_mul, Nat.cast_add, Nat.cast_add, Nat.cast_sum, Nat.cast_sum]
  simp only [filter_real, od, mul_one]
  push_cast
  ring

/-- The tetrahedron count with the extra class sum taken with a fixed indicator `g`. -/
lemma tetra_tendsto (g : ℕ → ℝ) (L : ℝ) (hg : Tendsto (fun N : ℕ => F g N / (N : ℝ) ^ 2) atTop (𝓝 L)) :
    Tendsto (fun n : ℕ => 3 * (1 + ∑ m ∈ Icc 2 (n + 1), (m.totient : ℝ)
        + ∑ m ∈ Icc (n + 2) (2 * n + 3), (m.totient : ℝ) * od m
        + ∑ m ∈ Icc (n + 2) (2 * n), (m.totient : ℝ) * g m) / (n : ℝ) ^ 2) atTop
      (𝓝 (3 * (9 / Real.pi ^ 2 + 3 * L))) := by
  have h1 := tot_icc (fun _ => 1) _ F_one_tendsto 0 2 1 1 (by norm_num) (Eventually.of_forall fun n => by omega)
  have h2 := tot_icc od _ F_od_tendsto 1 2 2 3 (by norm_num) (Eventually.of_forall fun n => by omega)
  have h3 := tot_icc g _ hg 1 2 2 0 (by norm_num) (eventually_ge_atTop 1 |>.mono fun n hn => by omega)
  have h := ((((const_tendsto 1).add h1).add h2).add h3).const_mul 3
  have hv : (3 : ℝ) * (0 + (3 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2 - 3 / Real.pi ^ 2 * ((0 : ℕ) : ℝ) ^ 2)
      + (2 / Real.pi ^ 2 * ((2 : ℕ) : ℝ) ^ 2 - 2 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2)
      + (L * ((2 : ℕ) : ℝ) ^ 2 - L * ((1 : ℕ) : ℝ) ^ 2)) = 3 * (9 / Real.pi ^ 2 + 3 * L) := by
    push_cast; ring
  rw [hv] at h
  refine h.congr fun n => ?_
  simp only [zero_mul, zero_add, one_mul, mul_one, add_zero]
  ring

lemma tetra_eq (g : ℕ → ℝ) (n : ℕ)
    (hg : ∀ m, (if Even m ∧ (m % 6 = 2 * n % 6 ∨ m % 6 = (2 * n + 4) % 6) then (1 : ℝ) else 0) = g m) :
    (tetrahedronFormula n : ℝ) = 3 * (1 + ∑ m ∈ Icc 2 (n + 1), (m.totient : ℝ)
        + ∑ m ∈ Icc (n + 2) (2 * n + 3), (m.totient : ℝ) * od m
        + ∑ m ∈ Icc (n + 2) (2 * n), (m.totient : ℝ) * g m) := by
  simp only [tetrahedronFormula]
  push_cast
  simp only [filter_real, od, hg]

lemma tendsto_three_mul_add (r : ℕ) : Tendsto (fun t : ℕ => 3 * t + r) atTop atTop :=
  tendsto_atTop_mono (fun t => by show t ≤ 3 * t + r; omega) tendsto_id

/-- **Corollary 2, tetrahedron**, `n ≡ 0 (mod 3)`: `a(n) / n² → 261 / (8π²)`. -/
theorem tetrahedron_growth_mod0 : Tendsto (fun t : ℕ => (tetrahedronFormula (3 * t + 0) : ℝ)
    / ((3 * t + 0 : ℕ) : ℝ) ^ 2) atTop (𝓝 (261 / (8 * Real.pi ^ 2))) := by
  have hg : Tendsto (fun N : ℕ => F (fun m => 1 * g0 m + 1 * g4 m + 0 * g4 m) N / (N : ℝ) ^ 2) atTop
      (𝓝 (1 / (4 * Real.pi ^ 2) + 3 / (8 * Real.pi ^ 2))) := by
    have := ((F_g0_tendsto.const_mul 1).add (F_g4_tendsto.const_mul 1)).add (F_g4_tendsto.const_mul 0)
    simp only [one_mul, zero_mul, add_zero] at this
    refine this.congr fun N => ?_
    rw [F_lin3]; ring
  have h := (tetra_tendsto _ _ hg).comp (tendsto_three_mul_add 0)
  have hv : 3 * (9 / Real.pi ^ 2 + 3 * (1 / (4 * Real.pi ^ 2) + 3 / (8 * Real.pi ^ 2)))
      = 261 / (8 * Real.pi ^ 2) := by
    have := Real.pi_pos; field_simp; ring
  rw [hv] at h
  refine h.congr fun t => ?_
  simp only [Function.comp]
  rw [tetra_eq _ (3 * t + 0)]
  intro m
  have e1 : 2 * (3 * t + 0) % 6 = 0 := by omega
  have e2 : (2 * (3 * t + 0) + 4) % 6 = 4 := by omega
  rw [e1, e2]
  simp only [g0, g4, Nat.even_iff]
  split_ifs <;> first | omega | norm_num

/-- **Corollary 2, tetrahedron**, `n ≡ 1 (mod 3)`: `a(n) / n² → 261 / (8π²)`. -/
theorem tetrahedron_growth_mod1 : Tendsto (fun t : ℕ => (tetrahedronFormula (3 * t + 1) : ℝ)
    / ((3 * t + 1 : ℕ) : ℝ) ^ 2) atTop (𝓝 (261 / (8 * Real.pi ^ 2))) := by
  have hg : Tendsto (fun N : ℕ => F (fun m => 1 * g2 m + 1 * g0 m + 0 * g0 m) N / (N : ℝ) ^ 2) atTop
      (𝓝 (3 / (8 * Real.pi ^ 2) + 1 / (4 * Real.pi ^ 2))) := by
    have := ((F_g2_tendsto.const_mul 1).add (F_g0_tendsto.const_mul 1)).add (F_g0_tendsto.const_mul 0)
    simp only [one_mul, zero_mul, add_zero] at this
    refine this.congr fun N => ?_
    rw [F_lin3]; ring
  have h := (tetra_tendsto _ _ hg).comp (tendsto_three_mul_add 1)
  have hv : 3 * (9 / Real.pi ^ 2 + 3 * (3 / (8 * Real.pi ^ 2) + 1 / (4 * Real.pi ^ 2)))
      = 261 / (8 * Real.pi ^ 2) := by
    have := Real.pi_pos; field_simp; ring
  rw [hv] at h
  refine h.congr fun t => ?_
  simp only [Function.comp]
  rw [tetra_eq _ (3 * t + 1)]
  intro m
  have e1 : 2 * (3 * t + 1) % 6 = 2 := by omega
  have e2 : (2 * (3 * t + 1) + 4) % 6 = 0 := by omega
  rw [e1, e2]
  simp only [g0, g2, Nat.even_iff]
  split_ifs <;> first | omega | norm_num

/-- **Corollary 2, tetrahedron**, `n ≡ 2 (mod 3)`: `a(n) / n² → 135 / (4π²)`. -/
theorem tetrahedron_growth_mod2 : Tendsto (fun t : ℕ => (tetrahedronFormula (3 * t + 2) : ℝ)
    / ((3 * t + 2 : ℕ) : ℝ) ^ 2) atTop (𝓝 (135 / (4 * Real.pi ^ 2))) := by
  have hg : Tendsto (fun N : ℕ => F (fun m => 1 * g4 m + 1 * g2 m + 0 * g2 m) N / (N : ℝ) ^ 2) atTop
      (𝓝 (3 / (8 * Real.pi ^ 2) + 3 / (8 * Real.pi ^ 2))) := by
    have := ((F_g4_tendsto.const_mul 1).add (F_g2_tendsto.const_mul 1)).add (F_g2_tendsto.const_mul 0)
    simp only [one_mul, zero_mul, add_zero] at this
    refine this.congr fun N => ?_
    rw [F_lin3]; ring
  have h := (tetra_tendsto _ _ hg).comp (tendsto_three_mul_add 2)
  have hv : 3 * (9 / Real.pi ^ 2 + 3 * (3 / (8 * Real.pi ^ 2) + 3 / (8 * Real.pi ^ 2)))
      = 135 / (4 * Real.pi ^ 2) := by
    have := Real.pi_pos; field_simp; ring
  rw [hv] at h
  refine h.congr fun t => ?_
  simp only [Function.comp]
  rw [tetra_eq _ (3 * t + 2)]
  intro m
  have e1 : 2 * (3 * t + 2) % 6 = 4 := by omega
  have e2 : (2 * (3 * t + 2) + 4) % 6 = 2 := by omega
  rw [e1, e2]
  simp only [g2, g4, Nat.even_iff]
  split_ifs <;> first | omega | norm_num

/-- **Corollary 2, tetrahedron**: `a(n) / n²` has no single limit. -/
theorem tetrahedron_no_limit :
    ¬ ∃ L : ℝ, Tendsto (fun n : ℕ => (tetrahedronFormula n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 L) := by
  rintro ⟨L, hL⟩
  have h0 := tendsto_nhds_unique (hL.comp (tendsto_three_mul_add 0)) tetrahedron_growth_mod0
  have h2 := tendsto_nhds_unique (hL.comp (tendsto_three_mul_add 2)) tetrahedron_growth_mod2
  have hpi := Real.pi_pos
  rw [h0] at h2
  field_simp at h2
  nlinarith [h2, sq_nonneg Real.pi, mul_pos hpi hpi]

end HeptaCounts.Growth
