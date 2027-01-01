import Mathlib.NumberTheory.ArithmeticFunction.Misc
import Mathlib.Data.Nat.Sqrt
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Tactic

/-!
# Theorem 3, Half 2, the number theory: values of a quadratic form divisible by `m` on a level plane

* `card_dvd_le` (Lemma A): for `a ≠ 0`, `|a| ≤ A`, at most `τ(m) (A s / ⌊√m⌋ + 1)` of the integers `0, ..., s` satisfy
  `m ∣ a v² + b v + c`;
* `card_level_dvd` (Lemma B): a quadratic form `q` with `q(e) ≠ 0`, `|q(e)| ≤ A` for one of the three edge directions
  `e` of the level planes has at most `(s + 1) τ(m) (A s / ⌊√m⌋ + 1)` triples of sum `s` with `m ∣ q(t)`;
* `card_level_zero`: at most `2 (s + 1)` of them have `q(t) = 0`;
* `divisor_bound`: for every `k` there is a `C` with `τ(m)^k ≤ C m` for all `m ≥ 1`.

No geometry here. With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Cnt

/-- Integers `≤ s` whose differences times `a` are divisible by `D`. -/
lemma card_prog (V : Finset ℕ) {s A D : ℕ} {a : ℤ} (ha : a ≠ 0) (hA : a.natAbs ≤ A) (hD : 0 < D)
    (hs : ∀ v ∈ V, v ≤ s) (h : ∀ v ∈ V, ∀ w ∈ V, (D : ℤ) ∣ a * ((v : ℤ) - w)) : V.card ≤ A * s / D + 1 := by
  have ha0 : 0 < a.natAbs := Int.natAbs_pos.mpr ha
  have key : ∀ v ∈ V, ∀ w ∈ V, v < w → a.natAbs * v / D < a.natAbs * w / D := by
    intro v hv w hw hvw
    have h1 := Int.natAbs_dvd_natAbs.mpr (h w hw v hv)
    rw [Int.natAbs_mul, Int.natAbs_natCast] at h1
    have h2 : ((w : ℤ) - v).natAbs = w - v := by omega
    rw [h2] at h1
    obtain ⟨k, hk⟩ := h1
    have hk0 : 0 < k := by
      rcases Nat.eq_zero_or_pos k with rfl | h
      · have : 0 < a.natAbs * (w - v) := Nat.mul_pos ha0 (by omega)
        omega
      · exact h
    have h3 : a.natAbs * w = a.natAbs * v + D * k := by
      rw [← hk, ← Nat.mul_add]; congr 1; omega
    rw [h3, Nat.add_mul_div_left _ _ hD]
    omega
  have hc : V.card ≤ (range (A * s / D + 1)).card := by
    refine Finset.card_le_card_of_injOn (fun v => a.natAbs * v / D) ?_ ?_
    · intro v hv
      simp only [coe_range, Set.mem_Iio]
      exact Nat.lt_succ_of_le (Nat.div_le_div_right (Nat.mul_le_mul hA (hs v hv)))
    · intro v hv w hw e
      simp only at e
      rcases Nat.lt_trichotomy v w with h | h | h
      · have := key v hv w hw h; omega
      · exact h
      · have := key w hw v hv h; omega
  simpa using hc

/-- **Lemma A.** -/
theorem card_dvd_le (s : ℕ) {m A : ℕ} (hm : 0 < m) {a : ℤ} (ha : a ≠ 0) (hA : a.natAbs ≤ A) (b c : ℤ) :
    ((range (s + 1)).filter (fun v : ℕ => (m : ℤ) ∣ a * (v : ℤ) ^ 2 + b * v + c)).card ≤
      m.divisors.card * (A * s / Nat.sqrt m + 1) := by
  set V := (range (s + 1)).filter (fun v : ℕ => (m : ℤ) ∣ a * (v : ℤ) ^ 2 + b * v + c) with hV
  rcases V.eq_empty_or_nonempty with h0 | ⟨v1, hv1⟩
  · rw [h0]; simp
  have hVs : ∀ v ∈ V, v ≤ s := fun v hv => by
    have := (mem_filter.mp hv).1; rw [mem_range] at this; omega
  have hVd : ∀ v ∈ V, (m : ℤ) ∣ a * (v : ℤ) ^ 2 + b * v + c := fun v hv => (mem_filter.mp hv).2
  have hr : 0 < Nat.sqrt m := Nat.sqrt_pos.mpr hm
  rw [mul_comm]
  refine Finset.card_le_mul_card_image_of_maps_to (f := fun v : ℕ => Int.gcd (m : ℤ) ((v : ℤ) - v1)) ?_ _ ?_
  · intro v _
    rw [Nat.mem_divisors]
    refine ⟨?_, by omega⟩
    have := Int.gcd_dvd_left (m : ℤ) ((v : ℤ) - v1)
    exact_mod_cast this
  intro d hd
  obtain ⟨⟨m', hm'⟩, -⟩ := Nat.mem_divisors.mp hd
  have hd0 : 0 < d := Nat.pos_of_ne_zero (by rintro rfl; omega)
  have hm0 : 0 < m' := Nat.pos_of_ne_zero (by rintro rfl; omega)
  set F := V.filter (fun v : ℕ => Int.gcd (m : ℤ) ((v : ℤ) - v1) = d) with hF
  have f1 : ∀ v ∈ F, (d : ℤ) ∣ (v : ℤ) - v1 := by
    intro v hv
    have := Int.gcd_dvd_right (m : ℤ) ((v : ℤ) - v1)
    rwa [(mem_filter.mp hv).2] at this
  have f2 : ∀ v ∈ F, (m' : ℤ) ∣ a * ((v : ℤ) + v1) + b := by
    intro v hv
    obtain ⟨hvV, hvd⟩ := mem_filter.mp hv
    have hbz := Int.gcd_eq_gcd_ab (m : ℤ) ((v : ℤ) - v1)
    rw [hvd] at hbz
    obtain ⟨k, hk⟩ := dvd_sub (hVd v hvV) (hVd v1 hv1)
    refine ⟨Int.gcdA m ((v : ℤ) - v1) * (a * ((v : ℤ) + v1) + b) + Int.gcdB m ((v : ℤ) - v1) * k, ?_⟩
    have hdz : (d : ℤ) ≠ 0 := by exact_mod_cast hd0.ne'
    apply mul_left_cancel₀ hdz
    have hmz : (m : ℤ) = d * m' := by exact_mod_cast hm'
    generalize Int.gcdA (m : ℤ) ((v : ℤ) - v1) = x at *
    generalize Int.gcdB (m : ℤ) ((v : ℤ) - v1) = y at *
    linear_combination (a * ((v : ℤ) + v1) + b) * hbz + y * hk +
      (x * (a * ((v : ℤ) + v1) + b) + y * k) * hmz
  have hsz : Nat.sqrt m ≤ d ∨ Nat.sqrt m ≤ m' := by
    by_contra hcon
    push Not at hcon
    have h1 := Nat.sqrt_le m
    have h2 : d * m' < Nat.sqrt m * Nat.sqrt m := Nat.mul_lt_mul'' hcon.1 hcon.2
    omega
  have hFs : ∀ v ∈ F, v ≤ s := fun v hv => hVs v (mem_filter.mp hv).1
  rcases hsz with h | h
  · have h1 : F.card ≤ A * s / d + 1 := by
      refine card_prog F (a := 1) one_ne_zero ?_ hd0 hFs ?_
      · have := Int.natAbs_pos.mpr ha; simp; omega
      · intro v hv w hw
        have := dvd_sub (f1 v hv) (f1 w hw)
        rw [one_mul]; convert this using 1; ring
    exact h1.trans (Nat.add_le_add_right (Nat.div_le_div_left h hr) 1)
  · have h1 : F.card ≤ A * s / m' + 1 := by
      refine card_prog F ha hA hm0 hFs ?_
      intro v hv w hw
      have := dvd_sub (f2 v hv) (f2 w hw)
      convert this using 1; ring
    exact h1.trans (Nat.add_le_add_right (Nat.div_le_div_left h hr) 1)

/-- At most two roots. -/
lemma card_zero_le (s : ℕ) {a : ℤ} (ha : a ≠ 0) (b c : ℤ) :
    ((range (s + 1)).filter (fun v : ℕ => a * (v : ℤ) ^ 2 + b * v + c = 0)).card ≤ 2 := by
  by_contra hcon
  push Not at hcon
  obtain ⟨x, y, z, hx, hy, hz, hxy, hxz, hyz⟩ := Finset.two_lt_card_iff.mp hcon
  have ex := (mem_filter.mp hx).2
  have ey := (mem_filter.mp hy).2
  have ez := (mem_filter.mp hz).2
  have h1 : ((x : ℤ) - y) * (a * ((x : ℤ) + y) + b) = 0 := by linear_combination ex - ey
  have h2 : ((x : ℤ) - z) * (a * ((x : ℤ) + z) + b) = 0 := by linear_combination ex - ez
  have h1' := (mul_eq_zero.mp h1).resolve_left (by omega)
  have h2' := (mul_eq_zero.mp h2).resolve_left (by omega)
  have h3 : a * ((y : ℤ) - z) = 0 := by linear_combination h1' - h2'
  exact (mul_ne_zero ha (by omega)) h3

/-! ## Level planes -/

/-- A quadratic form on integer triples: its values along a line `t + v e`. -/
def Quad (q : ℤ × ℤ × ℤ → ℤ) : Prop := ∀ (t e : ℤ × ℤ × ℤ) (v : ℤ),
  q (t.1 + v * e.1, t.2.1 + v * e.2.1, t.2.2 + v * e.2.2) =
    q e * v ^ 2 + (q (t.1 + e.1, t.2.1 + e.2.1, t.2.2 + e.2.2) - q t - q e) * v + q t

/-- The three edge directions of a level plane. -/
def edges : List (ℤ × ℤ × ℤ) := [(1, -1, 0), (0, 1, -1), (1, 0, -1)]

/-- The triple over the integers. -/
def toZ (t : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ := ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ))

/-- The triples of sum `s` lie on `s + 1` lines of direction `e`. -/
lemma card_level {s N : ℕ} (F : Finset (ℕ × ℕ × ℕ)) (hF : ∀ t ∈ F, t.1 + t.2.1 + t.2.2 = s) {q : ℤ × ℤ × ℤ → ℤ}
    (hq : Quad q) {e : ℤ × ℤ × ℤ} (he : e ∈ edges) (P : ℤ → Prop) [DecidablePred P]
    (hN : ∀ b c : ℤ, ((range (s + 1)).filter (fun v : ℕ => P (q e * (v : ℤ) ^ 2 + b * v + c))).card ≤ N)
    (hP : ∀ t ∈ F, P (q (toZ t))) : F.card ≤ (s + 1) * N := by
  rw [mul_comm]
  have gen : ∀ (f v : ℕ × ℕ × ℕ → ℕ) (base : ℕ → ℤ × ℤ × ℤ), (∀ t ∈ F, f t ≤ s ∧ v t ≤ s) →
      (∀ t ∈ F, ∀ t' ∈ F, f t = f t' → v t = v t' → t = t') →
      (∀ t ∈ F, toZ t = ((base (f t)).1 + (v t : ℤ) * e.1, (base (f t)).2.1 + (v t : ℤ) * e.2.1,
        (base (f t)).2.2 + (v t : ℤ) * e.2.2)) → F.card ≤ N * (s + 1) := by
    intro f v base h1 h2 h3
    have hc : N * (s + 1) = N * (range (s + 1)).card := by rw [card_range]
    rw [hc]
    refine Finset.card_le_mul_card_image_of_maps_to (f := f) ?_ _ ?_
    · intro t ht
      have := (h1 t ht).1
      simp only [mem_range]; omega
    · intro l _
      refine le_trans ?_ (hN (q ((base l).1 + e.1, (base l).2.1 + e.2.1, (base l).2.2 + e.2.2) - q (base l) - q e)
        (q (base l)))
      refine Finset.card_le_card_of_injOn v ?_ ?_
      · intro t ht
        obtain ⟨htF, htl⟩ := mem_filter.mp ht
        refine mem_coe.mpr (mem_filter.mpr ⟨mem_range.mpr (by have := (h1 t htF).2; omega), ?_⟩)
        have hp := hP t htF
        rw [h3 t htF, htl, hq] at hp
        exact hp
      · intro t ht t' ht' hv
        obtain ⟨htF, htl⟩ := mem_filter.mp ht
        obtain ⟨htF', htl'⟩ := mem_filter.mp ht'
        exact h2 t htF t' htF' (by rw [htl, htl']) hv
  simp only [edges, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · refine gen (fun t => t.2.2) (fun t => t.1) (fun l => (0, (s : ℤ) - l, l)) ?_ ?_ ?_
    · intro t ht; have := hF t ht; omega
    · rintro ⟨x, y, z⟩ ht ⟨x', y', z'⟩ ht' h h'
      have := hF _ ht; have := hF _ ht'; simp only [Prod.mk.injEq] at *; omega
    · rintro ⟨x, y, z⟩ ht
      have := hF _ ht; simp only [toZ, Prod.mk.injEq] at *; omega
  · refine gen (fun t => t.1) (fun t => t.2.1) (fun l => (l, 0, (s : ℤ) - l)) ?_ ?_ ?_
    · intro t ht; have := hF t ht; omega
    · rintro ⟨x, y, z⟩ ht ⟨x', y', z'⟩ ht' h h'
      have := hF _ ht; have := hF _ ht'; simp only [Prod.mk.injEq] at *; omega
    · rintro ⟨x, y, z⟩ ht
      have := hF _ ht; simp only [toZ, Prod.mk.injEq] at *; omega
  · refine gen (fun t => t.2.1) (fun t => t.1) (fun l => (0, l, (s : ℤ) - l)) ?_ ?_ ?_
    · intro t ht; have := hF t ht; omega
    · rintro ⟨x, y, z⟩ ht ⟨x', y', z'⟩ ht' h h'
      have := hF _ ht; have := hF _ ht'; simp only [Prod.mk.injEq] at *; omega
    · rintro ⟨x, y, z⟩ ht
      have := hF _ ht; simp only [toZ, Prod.mk.injEq] at *; omega

/-- **Lemma B.** -/
theorem card_level_dvd {s m A : ℕ} (hm : 0 < m) (F : Finset (ℕ × ℕ × ℕ)) (hF : ∀ t ∈ F, t.1 + t.2.1 + t.2.2 = s)
    {q : ℤ × ℤ × ℤ → ℤ} (hq : Quad q) {e : ℤ × ℤ × ℤ} (he : e ∈ edges) (h0 : q e ≠ 0) (hA : (q e).natAbs ≤ A)
    (hP : ∀ t ∈ F, (m : ℤ) ∣ q (toZ t)) : F.card ≤ (s + 1) * (m.divisors.card * (A * s / Nat.sqrt m + 1)) :=
  card_level F hF hq he (fun x => (m : ℤ) ∣ x) (fun b c => card_dvd_le s hm h0 hA b c) hP

/-- The zeros of `q` on a level plane. -/
theorem card_level_zero {s : ℕ} (F : Finset (ℕ × ℕ × ℕ)) (hF : ∀ t ∈ F, t.1 + t.2.1 + t.2.2 = s)
    {q : ℤ × ℤ × ℤ → ℤ} (hq : Quad q) {e : ℤ × ℤ × ℤ} (he : e ∈ edges) (h0 : q e ≠ 0)
    (hP : ∀ t ∈ F, q (toZ t) = 0) : F.card ≤ (s + 1) * 2 :=
  card_level F hF hq he (fun x => x = 0) (fun b c => card_zero_le s h0 b c) hP

/-! ## The divisor bound -/

lemma pow_le_two_pow (k : ℕ) : ∃ K : ℕ, 1 ≤ K ∧ ∀ a : ℕ, (a + 1) ^ k ≤ K * 2 ^ a := by
  have h := tendsto_pow_const_div_const_pow_of_one_lt k (one_lt_two : (1 : ℝ) < 2)
  obtain ⟨B, hB⟩ := h.bddAbove_range
  obtain ⟨K, hK⟩ := exists_nat_gt (2 * max B 1)
  refine ⟨K, ?_, fun a => ?_⟩
  · have : (1 : ℝ) ≤ K := by have := le_max_right B 1; linarith
    exact_mod_cast this
  · have h1 : (((a + 1 : ℕ) : ℝ)) ^ k / 2 ^ (a + 1) ≤ B := hB ⟨a + 1, rfl⟩
    have hp : (0 : ℝ) < 2 ^ (a + 1) := by positivity
    rw [div_le_iff₀ hp] at h1
    have h2 : (((a + 1 : ℕ) : ℝ)) ^ k ≤ K * 2 ^ a := by
      have h3 := le_max_left B 1
      have hp' : (0 : ℝ) < 2 ^ a := by positivity
      calc (((a + 1 : ℕ) : ℝ)) ^ k ≤ B * 2 ^ (a + 1) := h1
        _ = (2 * B) * 2 ^ a := by ring
        _ ≤ K * 2 ^ a := by gcongr; linarith
    exact_mod_cast h2

/-- **The divisor bound**: `τ(m)^k ≤ C m`. -/
theorem divisor_bound (k : ℕ) : ∃ C : ℕ, 1 ≤ C ∧ ∀ m : ℕ, 0 < m → m.divisors.card ^ k ≤ C * m := by
  obtain ⟨K, hK1, hK⟩ := pow_le_two_pow k
  refine ⟨K ^ 2 ^ k, Nat.one_le_pow _ _ hK1, fun m hm => ?_⟩
  have hpt : ∀ p ∈ m.primeFactors, (m.factorization p + 1) ^ k ≤
      (if p < 2 ^ k then K else 1) * p ^ m.factorization p := by
    intro p hp
    have hp2 := (Nat.prime_of_mem_primeFactors hp).two_le
    split_ifs with h
    · exact (hK _).trans (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hp2 _))
    · push Not at h
      have h1 : m.factorization p + 1 ≤ 2 ^ m.factorization p := Nat.lt_two_pow_self
      calc (m.factorization p + 1) ^ k ≤ (2 ^ m.factorization p) ^ k := Nat.pow_le_pow_left h1 k
        _ = (2 ^ k) ^ m.factorization p := by rw [← pow_mul, ← pow_mul, mul_comm]
        _ ≤ 1 * p ^ m.factorization p := by rw [one_mul]; exact Nat.pow_le_pow_left h _
  have hprod : ∏ p ∈ m.primeFactors, p ^ m.factorization p = m := Nat.prod_factorization_pow_eq_self hm.ne'
  rw [Nat.card_divisors hm.ne', ← Finset.prod_pow]
  calc ∏ p ∈ m.primeFactors, (m.factorization p + 1) ^ k
      ≤ ∏ p ∈ m.primeFactors, ((if p < 2 ^ k then K else 1) * p ^ m.factorization p) := Finset.prod_le_prod hpt
    _ = (∏ p ∈ m.primeFactors, (if p < 2 ^ k then K else 1)) * m := by rw [Finset.prod_mul_distrib, hprod]
    _ ≤ K ^ 2 ^ k * m := by
      refine Nat.mul_le_mul_right _ ?_
      rw [← Finset.prod_filter, Finset.prod_const]
      refine Nat.pow_le_pow_right hK1 ?_
      calc (m.primeFactors.filter (fun p => p < 2 ^ k)).card ≤ (range (2 ^ k)).card :=
            Finset.card_le_card (fun p hp => mem_range.mpr (mem_filter.mp hp).2)
        _ = 2 ^ k := card_range _

end DodAngles.Cnt

#print axioms DodAngles.Cnt.card_level_dvd
#print axioms DodAngles.Cnt.card_level_zero
#print axioms DodAngles.Cnt.divisor_bound
