import DodAngles.Thm141Eps
import DodAngles.FormulaMixed

/-! Theorem 14.2 of the study record (round 14) in abstract form. A link count `lk s s'` (links between rays of
levels `s`, `s'`) that obeys Theorem 14.1 on both sides and Lemma B on every relation `u s - v s' = d`, `|d| ≤ 6`,
gives `Σ_{n<N} I(n) = O(N^{71/36}) = o(N²)`, where `I(n)` counts, for every pair of presence forms `ℓ, ℓ'`, the
links with `s ∣ ℓ(n)`, `s' ∣ ℓ'(n)`, by their cofactors `e = ℓ(n)/s`, `e' = ℓ'(n)/s'`. Split at `E = N^{1/9}`:
`e > E` or `e' > E` by Theorem 14.1, `e, e' ≤ E` by Lemma B (`n` is fixed by `(e, e', s)`). -/

open Finset Filter Topology

namespace DodAngles.Thm142

/-- The five presence forms `n, n + 1, n + 2, 2n + 1, 2n + 3`. -/
def forms : Finset (ℕ × ℕ) := {(1, 0), (1, 1), (1, 2), (2, 1), (2, 3)}

def lf (f : ℕ × ℕ) (n : ℕ) : ℕ := f.1 * n + f.2

lemma forms_bound {f : ℕ × ℕ} (hf : f ∈ forms) : 1 ≤ f.1 ∧ f.1 ≤ 2 ∧ f.2 ≤ 3 := by
  simp only [forms, mem_insert, mem_singleton] at hf
  rcases hf with h | h | h | h | h <;> subst h <;> simp

lemma lf_le {f : ℕ × ℕ} (hf : f ∈ forms) {n N : ℕ} (hn : n < N) : lf f n ≤ 3 * N := by
  obtain ⟨h1, h2, h3⟩ := forms_bound hf
  unfold lf; nlinarith

lemma d_bound {f g : ℕ × ℕ} (hf : f ∈ forms) (hg : g ∈ forms) :
    |((g.1 : ℤ) * f.2 - f.1 * g.2)| ≤ 6 := by
  simp only [forms, mem_insert, mem_singleton] at hf hg
  rcases hf with h | h | h | h | h <;> rcases hg with h' | h' | h' | h' | h' <;> subst h h' <;> norm_num

/-- Links present at shell `n`, by cofactors. -/
noncomputable def Icount (lk : ℕ → ℕ → ℕ) (n : ℕ) : ℕ :=
  ∑ f ∈ forms, ∑ g ∈ forms, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors, lk (lf f n / e) (lf g n / e')

lemma small_of_rpow (u : ℕ → ℝ) (A δ : ℝ) (hδ : 0 < δ)
    (h : ∀ᶠ N : ℕ in atTop, |u N| ≤ A * (N : ℝ) ^ (2 - δ)) : FormulaMixed.Small u := by
  unfold FormulaMixed.Small
  have h1 : Tendsto (fun N : ℕ => |A| * (N : ℝ) ^ (-δ)) atTop (𝓝 0) := by
    have := (tendsto_rpow_neg_atTop hδ).comp tendsto_natCast_atTop_atTop
    simpa using this.const_mul |A|
  refine squeeze_zero_norm' ?_ h1
  filter_upwards [h, eventually_ge_atTop 1] with N hN hN1
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN1
  rw [Real.norm_eq_abs, abs_div, abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2), div_le_iff₀ (by positivity)]
  have e : (N : ℝ) ^ (2 - δ) = (N : ℝ) ^ (-δ) * (N : ℝ) ^ 2 := by
    rw [← Real.rpow_natCast (N : ℝ) 2, ← Real.rpow_add hN0]; congr 1; push_cast; ring
  have : A * (N : ℝ) ^ (2 - δ) ≤ |A| * (N : ℝ) ^ (2 - δ) :=
    mul_le_mul_of_nonneg_right (le_abs_self A) (by positivity)
  have h2 := hN.trans this
  rw [e] at h2
  calc |u N| ≤ _ := h2
    _ = _ := by ring

/-- For fixed forms and cofactors, `n ↦ (ℓ(n)/e, ℓ'(n)/e')` is injective into the solutions of one relation. -/
lemma partB (lk : ℕ → ℕ → ℕ) {f g : ℕ × ℕ} (hf : f ∈ forms) (hg : g ∈ forms) (e e' N : ℕ) :
    (∑ n ∈ (range N).filter (fun n => e ∈ (lf f n).divisors ∧ e' ∈ (lf g n).divisors),
        (lk (lf f n / e) (lf g n / e') : ℝ)) ≤
      ∑ p ∈ (Icc 1 (3 * N) ×ˢ Icc 1 (3 * N)).filter (fun p : ℕ × ℕ =>
          (((g.1 * e : ℕ)) : ℤ) * p.1 - ((f.1 * e' : ℕ) : ℤ) * p.2 = (g.1 : ℤ) * f.2 - f.1 * g.2),
        (lk p.1 p.2 : ℝ) := by
  classical
  obtain ⟨hf1, -, -⟩ := forms_bound hf
  rw [← Finset.sum_image (f := fun p : ℕ × ℕ => (lk p.1 p.2 : ℝ)) (g := fun n => (lf f n / e, lf g n / e'))]
  · apply Finset.sum_le_sum_of_subset_of_nonneg
    · intro p hp
      simp only [Finset.mem_image, Finset.mem_filter, Finset.mem_range, Nat.mem_divisors] at hp
      obtain ⟨n, ⟨hn, ⟨⟨k, hk⟩, h0⟩, ⟨⟨k', hk'⟩, h0'⟩⟩, rfl⟩ := hp
      have he : 0 < e := Nat.pos_of_ne_zero (by rintro rfl; simp at hk; exact h0 hk)
      have he' : 0 < e' := Nat.pos_of_ne_zero (by rintro rfl; simp at hk'; exact h0' hk')
      have hq : lf f n / e = k := by rw [hk]; exact Nat.mul_div_cancel_left k he
      have hq' : lf g n / e' = k' := by rw [hk']; exact Nat.mul_div_cancel_left k' he'
      rw [hq, hq']
      have hl := lf_le hf hn
      have hl' := lf_le hg hn
      have hk1 : 1 ≤ k := Nat.pos_of_ne_zero (by rintro rfl; simp at hk; exact h0 hk)
      have hk1' : 1 ≤ k' := Nat.pos_of_ne_zero (by rintro rfl; simp at hk'; exact h0' hk')
      simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_Icc]
      refine ⟨⟨⟨hk1, ?_⟩, hk1', ?_⟩, ?_⟩
      · nlinarith
      · nlinarith
      · unfold lf at hk hk'
        have hz : ((f.1 * n + f.2 : ℕ) : ℤ) = ((e * k : ℕ) : ℤ) := by rw [hk]
        have hz' : ((g.1 * n + g.2 : ℕ) : ℤ) = ((e' * k' : ℕ) : ℤ) := by rw [hk']
        push_cast at hz hz' ⊢
        linear_combination (g.1 : ℤ) * hz.symm - (f.1 : ℤ) * hz'.symm
    · intros; positivity
  · intro n hn m hm hnm
    simp only [Finset.coe_filter, Set.mem_setOf_eq, Finset.mem_range, Nat.mem_divisors] at hn hm
    have h1 : lf f n / e = lf f m / e := congrArg Prod.fst hnm
    rw [Nat.div_left_inj hn.2.1.1 hm.2.1.1] at h1
    unfold lf at h1
    have : f.1 * n = f.1 * m := by omega
    exact Nat.eq_of_mul_eq_mul_left hf1 this

lemma root_facts (N : ℕ) (hN : 1 ≤ N) :
    1 ≤ (N : ℝ) ^ ((1 : ℝ) / 36) ∧ ((N : ℝ) ^ ((1 : ℝ) / 36)) ^ 36 = N ∧
    ∀ m : ℕ, m ≤ 3 * N → (m : ℝ) ^ ((1 : ℝ) / 36) ≤ 3 * (N : ℝ) ^ ((1 : ℝ) / 36) := by
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  refine ⟨Real.one_le_rpow hN1 (by norm_num), ?_, fun m hm => ?_⟩
  · rw [← Real.rpow_natCast, ← Real.rpow_mul (by linarith)]; norm_num
  · have hm' : (m : ℝ) ≤ 3 * N := by exact_mod_cast hm
    calc (m : ℝ) ^ ((1 : ℝ) / 36) ≤ (3 * (N : ℝ)) ^ ((1 : ℝ) / 36) :=
          Real.rpow_le_rpow (by positivity) hm' (by norm_num)
      _ = (3 : ℝ) ^ ((1 : ℝ) / 36) * (N : ℝ) ^ ((1 : ℝ) / 36) := Real.mul_rpow (by norm_num) (by positivity)
      _ ≤ 3 * (N : ℝ) ^ ((1 : ℝ) / 36) := by
          apply mul_le_mul_of_nonneg_right _ (by positivity)
          calc (3 : ℝ) ^ ((1 : ℝ) / 36) ≤ (3 : ℝ) ^ (1 : ℝ) :=
                Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
            _ = 3 := Real.rpow_one 3

/-- A cofactor above `t⁴` leaves a level below `3t³²`, so Theorem 14.1 gives at most `9C t³³`. -/
lemma big_cof (Cm t : ℝ) (hCm : 0 ≤ Cm) (ht : 1 ≤ t) (N : ℕ) (hNt : (N : ℝ) = t ^ 36)
    (hroot : ∀ m : ℕ, m ≤ 3 * N → (m : ℝ) ^ ((1 : ℝ) / 36) ≤ 3 * t) {m k : ℕ} (hm : m ≤ 3 * N)
    (hk : k ∈ m.divisors) (hkt : t ^ 4 < k) :
    1 ≤ m / k ∧ Cm * ((m / k : ℕ) : ℝ) ^ (1 + (1 : ℝ) / 36) ≤ 9 * Cm * t ^ 33 := by
  obtain ⟨⟨q, hq⟩, hm0⟩ := Nat.mem_divisors.mp hk
  have hk0 : 0 < k := Nat.pos_of_mem_divisors hk
  have hqd : m / k = q := by rw [hq]; exact Nat.mul_div_cancel_left q hk0
  rw [hqd]
  have hq1 : 1 ≤ q := Nat.pos_of_ne_zero (by rintro rfl; simp at hq; exact hm0 hq)
  refine ⟨hq1, ?_⟩
  have hkqN : k * q ≤ 3 * N := hq ▸ hm
  have hqm : q ≤ 3 * N := (Nat.le_mul_of_pos_left q hk0).trans hkqN
  have hq0 : (0 : ℝ) < q := by exact_mod_cast hq1
  have hkq : (k : ℝ) * q ≤ 3 * t ^ 36 := by
    have : ((k * q : ℕ) : ℝ) ≤ ((3 * N : ℕ) : ℝ) := by exact_mod_cast hkqN
    push_cast at this; rw [hNt] at this; exact this
  have ht4 : 0 < t ^ 4 := by positivity
  have hqt : (q : ℝ) ≤ 3 * t ^ 32 := by
    have h1 : t ^ 4 * q ≤ (k : ℝ) * q := mul_le_mul_of_nonneg_right hkt.le hq0.le
    have h3 : t ^ 4 * (3 * t ^ 32) = 3 * t ^ 36 := by ring
    have h2 : t ^ 4 * q ≤ t ^ 4 * (3 * t ^ 32) := by linarith
    exact le_of_mul_le_mul_left h2 ht4
  have hsplit : (q : ℝ) ^ (1 + (1 : ℝ) / 36) = q * (q : ℝ) ^ ((1 : ℝ) / 36) := by
    rw [Real.rpow_add hq0, Real.rpow_one]
  rw [hsplit]
  have hr := hroot q hqm
  have : (q : ℝ) * (q : ℝ) ^ ((1 : ℝ) / 36) ≤ (3 * t ^ 32) * (3 * t) :=
    mul_le_mul hqt hr (by positivity) (by positivity)
  calc Cm * ((q : ℝ) * (q : ℝ) ^ ((1 : ℝ) / 36)) ≤ Cm * ((3 * t ^ 32) * (3 * t)) :=
        mul_le_mul_of_nonneg_left this hCm
    _ = 9 * Cm * t ^ 33 := by ring

lemma pointwise (lk : ℕ → ℕ → ℕ) (Cm t : ℝ) (hCm : 0 ≤ Cm) (ht : 1 ≤ t) (N E : ℕ) (hNt : (N : ℝ) = t ^ 36)
    (hroot : ∀ m : ℕ, m ≤ 3 * N → (m : ℝ) ^ ((1 : ℝ) / 36) ≤ 3 * t)
    (hE : ∀ e : ℕ, E < e → t ^ 4 < e)
    (hC : ∀ s s' : ℕ, 1 ≤ s → (lk s s' : ℝ) ≤ Cm * (s : ℝ) ^ (1 + (1 : ℝ) / 36))
    (hC' : ∀ s s' : ℕ, 1 ≤ s' → (lk s s' : ℝ) ≤ Cm * (s' : ℝ) ^ (1 + (1 : ℝ) / 36))
    {f g : ℕ × ℕ} (hf : f ∈ forms) (hg : g ∈ forms) {n : ℕ} (hn : n < N) {e e' : ℕ}
    (he : e ∈ (lf f n).divisors) (he' : e' ∈ (lf g n).divisors) :
    (lk (lf f n / e) (lf g n / e') : ℝ) ≤ 9 * Cm * t ^ 33 +
      (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0) := by
  have hB : 0 ≤ 9 * Cm * t ^ 33 := by positivity
  split_ifs with hc
  · linarith
  · rw [add_zero]
    by_cases h1 : e ≤ E
    · have h2 : E < e' := by
        by_contra h; exact hc ⟨h1, not_lt.mp h⟩
      obtain ⟨hs, hb⟩ := big_cof Cm t hCm ht N hNt hroot (lf_le hg hn) he' (hE e' h2)
      exact (hC' _ _ hs).trans hb
    · obtain ⟨hs, hb⟩ := big_cof Cm t hCm ht N hNt hroot (lf_le hf hn) he (hE e (not_le.mp h1))
      exact (hC _ _ hs).trans hb

lemma tau_t (Ct t : ℝ) (hCt0 : 0 ≤ Ct) (ht : 1 ≤ t) (N : ℕ)
    (hCt : ∀ m : ℕ, 0 < m → ((m.divisors.card : ℕ) : ℝ) ≤ Ct * (m : ℝ) ^ ((1 : ℝ) / 36))
    (hroot : ∀ m : ℕ, m ≤ 3 * N → (m : ℝ) ^ ((1 : ℝ) / 36) ≤ 3 * t) {m : ℕ} (hm : m ≤ 3 * N) :
    ((m.divisors.card : ℕ) : ℝ) ≤ 3 * Ct * t := by
  rcases Nat.eq_zero_or_pos m with h0 | h0
  · subst h0; simp; positivity
  · calc _ ≤ Ct * (m : ℝ) ^ ((1 : ℝ) / 36) := hCt m h0
      _ ≤ Ct * (3 * t) := mul_le_mul_of_nonneg_left (hroot m hm) hCt0
      _ = 3 * Ct * t := by ring

lemma swap_n (F : ℕ → ℕ → ℕ → ℝ) (f g : ℕ × ℕ) (N E : ℕ) :
    ∑ n ∈ range N, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
        (if e ≤ E ∧ e' ≤ E then F n e e' else 0) =
      ∑ e ∈ Icc 1 E, ∑ e' ∈ Icc 1 E,
        ∑ n ∈ (range N).filter (fun n => e ∈ (lf f n).divisors ∧ e' ∈ (lf g n).divisors), F n e e' := by
  classical
  have h1 : ∀ n, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
        (if e ≤ E ∧ e' ≤ E then F n e e' else 0) =
      ∑ e ∈ Icc 1 E, ∑ e' ∈ Icc 1 E,
        (if e ∈ (lf f n).divisors ∧ e' ∈ (lf g n).divisors then F n e e' else 0) := by
    intro n
    rw [← sum_product' (f := fun e e' => if e ≤ E ∧ e' ≤ E then F n e e' else 0),
      ← sum_product' (f := fun e e' => if e ∈ (lf f n).divisors ∧ e' ∈ (lf g n).divisors then F n e e' else 0),
      ← sum_filter, ← sum_filter]
    apply sum_congr _ (fun _ _ => rfl)
    ext ⟨a, b⟩
    simp only [mem_filter, mem_product, mem_Icc]
    constructor
    · rintro ⟨⟨ha, hb⟩, h1, h2⟩
      exact ⟨⟨⟨Nat.pos_of_mem_divisors ha, h1⟩, Nat.pos_of_mem_divisors hb, h2⟩, ha, hb⟩
    · rintro ⟨⟨⟨-, h1⟩, -, h2⟩, ha, hb⟩
      exact ⟨⟨ha, hb⟩, h1, h2⟩
  rw [sum_congr rfl (fun n _ => h1 n), sum_comm]
  refine sum_congr rfl fun e _ => ?_
  rw [sum_comm]
  refine sum_congr rfl fun e' _ => ?_
  rw [sum_filter]

lemma forms_card : forms.card = 5 := by decide

lemma per_n (lk : ℕ → ℕ → ℕ) (Cm Ct t : ℝ) (hCm : 0 ≤ Cm) (hCt0 : 0 ≤ Ct) (ht : 1 ≤ t) (N E : ℕ)
    (hNt : (N : ℝ) = t ^ 36) (hroot : ∀ m : ℕ, m ≤ 3 * N → (m : ℝ) ^ ((1 : ℝ) / 36) ≤ 3 * t)
    (hE : ∀ e : ℕ, E < e → t ^ 4 < e)
    (hC : ∀ s s' : ℕ, 1 ≤ s → (lk s s' : ℝ) ≤ Cm * (s : ℝ) ^ (1 + (1 : ℝ) / 36))
    (hC' : ∀ s s' : ℕ, 1 ≤ s' → (lk s s' : ℝ) ≤ Cm * (s' : ℝ) ^ (1 + (1 : ℝ) / 36))
    (hCt : ∀ m : ℕ, 0 < m → ((m.divisors.card : ℕ) : ℝ) ≤ Ct * (m : ℝ) ^ ((1 : ℝ) / 36))
    {n : ℕ} (hn : n < N) :
    (Icount lk n : ℝ) ≤ 25 * ((3 * Ct * t) ^ 2 * (9 * Cm * t ^ 33)) +
      ∑ f ∈ forms, ∑ g ∈ forms, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
        (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0) := by
  have hB : 0 ≤ 9 * Cm * t ^ 33 := by positivity
  have hfg : ∀ f ∈ forms, ∀ g ∈ forms,
      (∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors, (lk (lf f n / e) (lf g n / e') : ℝ)) ≤
        (3 * Ct * t) ^ 2 * (9 * Cm * t ^ 33) + ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
          (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0) := by
    intro f hf g hg
    have hsum : (∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors, (lk (lf f n / e) (lf g n / e') : ℝ)) ≤
        ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors, (9 * Cm * t ^ 33 +
          (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0)) :=
      sum_le_sum fun e he => sum_le_sum fun e' he' =>
        pointwise lk Cm t hCm ht N E hNt hroot hE hC hC' hf hg hn he he'
    have hsplit : (∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors, (9 * Cm * t ^ 33 +
          (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0))) =
        ((lf f n).divisors.card : ℝ) * (((lf g n).divisors.card : ℝ) * (9 * Cm * t ^ 33)) +
          ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
            (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0) := by
      simp only [sum_add_distrib, sum_const, nsmul_eq_mul]
    have h1 := tau_t Ct t hCt0 ht N hCt hroot (lf_le hf hn)
    have h2 := tau_t Ct t hCt0 ht N hCt hroot (lf_le hg hn)
    have h3 : ((lf f n).divisors.card : ℝ) * (((lf g n).divisors.card : ℝ) * (9 * Cm * t ^ 33)) ≤
        (3 * Ct * t) * ((3 * Ct * t) * (9 * Cm * t ^ 33)) :=
      mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hB) (by positivity) (by positivity)
    have h4 : (3 * Ct * t) * ((3 * Ct * t) * (9 * Cm * t ^ 33)) = (3 * Ct * t) ^ 2 * (9 * Cm * t ^ 33) := by ring
    linarith
  unfold Icount
  push_cast
  calc _ ≤ ∑ f ∈ forms, ∑ g ∈ forms, ((3 * Ct * t) ^ 2 * (9 * Cm * t ^ 33) +
        ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
          (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0)) :=
        sum_le_sum fun f hf => sum_le_sum fun g hg => hfg f hf g hg
    _ = _ := by
        simp only [sum_add_distrib, sum_const, nsmul_eq_mul, forms_card]
        push_cast; ring

lemma pow_bound (t : ℝ) (ht : 1 ≤ t) (N : ℕ) (hNt : (N : ℝ) = t ^ 36) :
    ((3 * N : ℕ) : ℝ) ^ ((5 : ℝ) / 3 + 1 / 36) ≤ 9 * t ^ 61 := by
  have ht0 : 0 ≤ t := by linarith
  push_cast
  rw [Real.mul_rpow (by norm_num) (by positivity)]
  have h1 : (3 : ℝ) ^ ((5 : ℝ) / 3 + 1 / 36) ≤ (3 : ℝ) ^ (2 : ℝ) :=
    Real.rpow_le_rpow_of_exponent_le (by norm_num) (by norm_num)
  have h2 : (N : ℝ) ^ ((5 : ℝ) / 3 + 1 / 36) = t ^ 61 := by
    rw [hNt, ← Real.rpow_natCast t 36, ← Real.rpow_mul ht0, ← Real.rpow_natCast t 61]; norm_num
  rw [h2]
  have h3 : (3 : ℝ) ^ (2 : ℝ) = 9 := by norm_num
  rw [h3] at h1
  exact mul_le_mul_of_nonneg_right h1 (by positivity)

/-- **Theorem 14.2 (abstract).** -/
theorem small_Icount (lk : ℕ → ℕ → ℕ)
    (h1 : ∀ ε : ℝ, 0 < ε → ∃ C : ℝ, ∀ s s' : ℕ, 1 ≤ s → (lk s s' : ℝ) ≤ C * (s : ℝ) ^ (1 + ε))
    (h1' : ∀ ε : ℝ, 0 < ε → ∃ C : ℝ, ∀ s s' : ℕ, 1 ≤ s' → (lk s s' : ℝ) ≤ C * (s' : ℝ) ^ (1 + ε))
    (h2 : ∀ ε : ℝ, 0 < ε → ∃ C : ℝ, ∀ X : ℕ, 1 ≤ X → ∀ u v : ℕ, 1 ≤ u → u ≤ X → 1 ≤ v → v ≤ X →
      ∀ d : ℤ, |d| ≤ 6 →
      (∑ p ∈ (Icc 1 X ×ˢ Icc 1 X).filter (fun p : ℕ × ℕ => (u : ℤ) * p.1 - v * p.2 = d), (lk p.1 p.2 : ℝ))
        ≤ C * (X : ℝ) ^ ((5 : ℝ) / 3 + ε)) :
    FormulaMixed.Small (fun N => ∑ n ∈ range N, (Icount lk n : ℝ)) := by
  obtain ⟨C1, hC1⟩ := h1 (1 / 36) (by norm_num)
  obtain ⟨C1', hC1'⟩ := h1' (1 / 36) (by norm_num)
  obtain ⟨C2, hC2⟩ := h2 (1 / 36) (by norm_num)
  obtain ⟨Ct, hCt0, hCt⟩ := Cusp.tau_le_rpow (ε := (1 : ℝ) / 36) (by norm_num)
  obtain ⟨Cm, hCm⟩ : ∃ Cm : ℝ, Cm = max (max C1 C1') 0 := ⟨_, rfl⟩
  obtain ⟨C3, hC3⟩ : ∃ C3 : ℝ, C3 = max C2 0 := ⟨_, rfl⟩
  have hCm0 : 0 ≤ Cm := hCm ▸ le_max_right _ _
  have hC30 : 0 ≤ C3 := hC3 ▸ le_max_right _ _
  have hA : ∀ s s' : ℕ, 1 ≤ s → (lk s s' : ℝ) ≤ Cm * (s : ℝ) ^ (1 + (1 : ℝ) / 36) := fun s s' hs =>
    (hC1 s s' hs).trans (mul_le_mul_of_nonneg_right
      (by rw [hCm]; exact (le_max_left _ _).trans (le_max_left _ _)) (by positivity))
  have hA' : ∀ s s' : ℕ, 1 ≤ s' → (lk s s' : ℝ) ≤ Cm * (s' : ℝ) ^ (1 + (1 : ℝ) / 36) := fun s s' hs =>
    (hC1' s s' hs).trans (mul_le_mul_of_nonneg_right
      (by rw [hCm]; exact (le_max_right _ _).trans (le_max_left _ _)) (by positivity))
  apply small_of_rpow _ (25 * ((3 * Ct) ^ 2 * (9 * Cm)) + 25 * (9 * C3)) (1 / 36) (by norm_num)
  filter_upwards [eventually_ge_atTop 1] with N hN
  obtain ⟨ht1, htN, hroot⟩ := root_facts N hN
  have hgoal : (N : ℝ) ^ ((2 : ℝ) - 1 / 36) = ((N : ℝ) ^ ((1 : ℝ) / 36)) ^ 71 := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by positivity)]; norm_num
  rw [hgoal]
  generalize (N : ℝ) ^ ((1 : ℝ) / 36) = t at ht1 htN hroot ⊢
  have hNt : (N : ℝ) = t ^ 36 := htN.symm
  have ht0 : 0 ≤ t := by linarith
  obtain ⟨E, hEdef⟩ : ∃ E : ℕ, E = ⌊t ^ 4⌋₊ := ⟨_, rfl⟩
  have hE : (E : ℝ) ≤ t ^ 4 := hEdef ▸ Nat.floor_le (by positivity)
  have hE' : ∀ e : ℕ, E < e → t ^ 4 < e := fun e he => Nat.lt_of_floor_lt (hEdef ▸ he)
  have hEN : E ≤ N := by
    have : t ^ 4 ≤ t ^ 36 := pow_le_pow_right₀ ht1 (by norm_num)
    have : (E : ℝ) ≤ N := by rw [hNt]; linarith
    exact_mod_cast this
  rw [abs_of_nonneg (sum_nonneg fun n _ => by positivity)]
  -- per shell
  have hstep1 : (∑ n ∈ range N, (Icount lk n : ℝ)) ≤ ∑ n ∈ range N, (25 * ((3 * Ct * t) ^ 2 * (9 * Cm * t ^ 33)) +
      ∑ f ∈ forms, ∑ g ∈ forms, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
        (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0)) :=
    sum_le_sum fun n hn => per_n lk Cm Ct t hCm0 hCt0 ht1 N E hNt hroot hE' hA hA' hCt (mem_range.mp hn)
  -- small cofactors
  have hB : ∀ f ∈ forms, ∀ g ∈ forms, (∑ n ∈ range N, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
        (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0)) ≤ (E : ℝ) * (E * (C3 * (9 * t ^ 61))) := by
    intro f hf g hg
    rw [swap_n (fun n e e' => (lk (lf f n / e) (lf g n / e') : ℝ)) f g N E]
    have hterm : ∀ e ∈ Icc 1 E, ∀ e' ∈ Icc 1 E,
        (∑ n ∈ (range N).filter (fun n => e ∈ (lf f n).divisors ∧ e' ∈ (lf g n).divisors),
          (lk (lf f n / e) (lf g n / e') : ℝ)) ≤ C3 * (9 * t ^ 61) := by
      intro e he e' he'
      obtain ⟨he1, he2⟩ := mem_Icc.mp he
      obtain ⟨he1', he2'⟩ := mem_Icc.mp he'
      obtain ⟨hf1, hf2, -⟩ := forms_bound hf
      obtain ⟨hg1, hg2, -⟩ := forms_bound hg
      have hX : 1 ≤ 3 * N := by omega
      have hu1 : 1 ≤ g.1 * e := Nat.one_le_iff_ne_zero.mpr (by positivity)
      have hv1 : 1 ≤ f.1 * e' := Nat.one_le_iff_ne_zero.mpr (by positivity)
      have hu2 : g.1 * e ≤ 3 * N := by nlinarith
      have hv2 : f.1 * e' ≤ 3 * N := by nlinarith
      have hL := hC2 (3 * N) hX (g.1 * e) (f.1 * e') hu1 hu2 hv1 hv2 _ (d_bound hf hg)
      have hP := pow_bound t ht1 N hNt
      calc _ ≤ _ := partB lk hf hg e e' N
        _ ≤ _ := hL
        _ ≤ C3 * ((3 * N : ℕ) : ℝ) ^ ((5 : ℝ) / 3 + 1 / 36) :=
            mul_le_mul_of_nonneg_right (hC3 ▸ le_max_left _ _) (by positivity)
        _ ≤ C3 * (9 * t ^ 61) := mul_le_mul_of_nonneg_left hP hC30
    calc _ ≤ ∑ e ∈ Icc 1 E, ∑ e' ∈ Icc 1 E, C3 * (9 * t ^ 61) :=
          sum_le_sum fun e he => sum_le_sum fun e' he' => hterm e he e' he'
      _ = _ := by simp [sum_const, Nat.card_Icc]
  have hstep2 : (∑ n ∈ range N, ∑ f ∈ forms, ∑ g ∈ forms, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
        (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0)) ≤
      25 * ((E : ℝ) * (E * (C3 * (9 * t ^ 61)))) := by
    rw [sum_comm]
    calc _ = ∑ f ∈ forms, ∑ g ∈ forms, ∑ n ∈ range N, ∑ e ∈ (lf f n).divisors, ∑ e' ∈ (lf g n).divisors,
          (if e ≤ E ∧ e' ≤ E then (lk (lf f n / e) (lf g n / e') : ℝ) else 0) :=
          sum_congr rfl fun f _ => sum_comm
      _ ≤ ∑ f ∈ forms, ∑ g ∈ forms, (E : ℝ) * (E * (C3 * (9 * t ^ 61))) :=
          sum_le_sum fun f hf => sum_le_sum fun g hg => hB f hf g hg
      _ = _ := by simp only [sum_const, forms_card, nsmul_eq_mul]; push_cast; ring
  rw [sum_add_distrib, sum_const, card_range, nsmul_eq_mul] at hstep1
  have hE2 : (E : ℝ) * E ≤ t ^ 8 := by
    have h0 : (0 : ℝ) ≤ E := by positivity
    have := mul_le_mul hE hE h0 (by positivity)
    calc (E : ℝ) * E ≤ t ^ 4 * t ^ 4 := this
      _ = t ^ 8 := by ring
  have h69 : t ^ 69 ≤ t ^ 71 := pow_le_pow_right₀ ht1 (by norm_num)
  have hlast : 25 * ((E : ℝ) * (E * (C3 * (9 * t ^ 61)))) ≤ 25 * (9 * C3) * t ^ 71 := by
    have h1 : (E : ℝ) * (E * (C3 * (9 * t ^ 61))) = (E * E) * (9 * C3 * t ^ 61) := by ring
    have h2 : ((E : ℝ) * E) * (9 * C3 * t ^ 61) ≤ t ^ 8 * (9 * C3 * t ^ 61) :=
      mul_le_mul_of_nonneg_right hE2 (by positivity)
    have h3 : t ^ 8 * (9 * C3 * t ^ 61) = 9 * C3 * t ^ 69 := by ring
    have h4 : 9 * C3 * t ^ 69 ≤ 9 * C3 * t ^ 71 := mul_le_mul_of_nonneg_left h69 (by positivity)
    nlinarith
  have hfirst : (N : ℝ) * (25 * ((3 * Ct * t) ^ 2 * (9 * Cm * t ^ 33))) = 25 * ((3 * Ct) ^ 2 * (9 * Cm)) * t ^ 71 := by
    rw [hNt]; ring
  have hfin : (25 * ((3 * Ct) ^ 2 * (9 * Cm)) + 25 * (9 * C3)) * t ^ 71 =
      25 * ((3 * Ct) ^ 2 * (9 * Cm)) * t ^ 71 + 25 * (9 * C3) * t ^ 71 := by ring
  rw [hfin]
  linarith

end DodAngles.Thm142
