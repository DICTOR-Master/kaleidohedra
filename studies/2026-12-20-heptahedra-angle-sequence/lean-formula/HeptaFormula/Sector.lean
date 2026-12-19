import HeptaFormula.Farey
import HeptaFormula.Defs

/-!
# Heptahedra angle formula: directions of integer vectors, and the count of reduced pairs

* `key2 y z`: the signs of `y`, `z` and the pair `|y| : |z|` in lowest terms. For nonzero integer vectors,
  `key2 y z = key2 y' z'` exactly when `(y', z')` is a positive multiple of `(y, z)` (cross product zero, dot product
  positive): `key2_eq_iff`.
* `sector B P`: the reduced pairs `(p, q)`, `p, q ≥ 1`, with `P (p + q)`; their number is the sum of `φ(m)` over the `m ≥ 2`
  with `P m` (`card_sector`).
* `phiSum_eq`: the list sum `phiSum` of the formulas as a sum over a `Finset`.

With Claude (Anthropic).
-/

namespace HeptaFormula

/-- Signs and reduced pair of absolute values. -/
def key2 (y z : ℤ) : ℤ × ℤ × ℕ × ℕ := (Int.sign y, Int.sign z, red (y.natAbs, z.natAbs))

lemma same_sign_mul (y y' : ℤ) (h : Int.sign y = Int.sign y') : 0 ≤ y * y' ∧ (y ≠ 0 → 0 < y * y') := by
  rcases lt_trichotomy y 0 with hy | hy | hy
  · rw [Int.sign_eq_neg_one_of_neg hy] at h
    have hy' : y' < 0 := Int.sign_eq_neg_one_iff_neg.mp h.symm
    have := mul_pos_of_neg_of_neg hy hy'
    exact ⟨this.le, fun _ => this⟩
  · subst hy
    simp
  · rw [Int.sign_eq_one_of_pos hy] at h
    have hy' : 0 < y' := Int.sign_eq_one_iff_pos.mp h.symm
    have := mul_pos hy hy'
    exact ⟨this.le, fun _ => this⟩

/-- Two nonzero integer vectors have the same key exactly when they have the same direction. -/
theorem key2_eq_iff (y z y' z' : ℤ) (h : ¬ (y = 0 ∧ z = 0)) (h' : ¬ (y' = 0 ∧ z' = 0)) :
    key2 y z = key2 y' z' ↔ (y * z' = z * y' ∧ 0 < y * y' + z * z') := by
  have hn : ¬ (y.natAbs = 0 ∧ z.natAbs = 0) := by simpa [Int.natAbs_eq_zero] using h
  have hn' : ¬ (y'.natAbs = 0 ∧ z'.natAbs = 0) := by simpa [Int.natAbs_eq_zero] using h'
  unfold key2
  rw [Prod.mk.injEq, Prod.mk.injEq, red_eq_iff _ _ _ _ hn hn']
  constructor
  · rintro ⟨hs, ht, hr⟩
    have hrZ : (y.natAbs : ℤ) * z'.natAbs = y'.natAbs * z.natAbs := by exact_mod_cast hr
    have ey := (Int.sign_mul_natAbs y).symm
    have ez := (Int.sign_mul_natAbs z).symm
    have ey' := (Int.sign_mul_natAbs y').symm
    have ez' := (Int.sign_mul_natAbs z').symm
    rw [← hs] at ey'
    rw [← ht] at ez'
    refine ⟨?_, ?_⟩
    · calc y * z' = (Int.sign y * y.natAbs) * (Int.sign z * z'.natAbs) := by rw [← ey, ← ez']
        _ = (Int.sign z * z.natAbs) * (Int.sign y * y'.natAbs) := by
          linear_combination (Int.sign y * Int.sign z) * hrZ
        _ = z * y' := by rw [← ez, ← ey']
    · have a := same_sign_mul y y' hs
      have b := same_sign_mul z z' ht
      rcases not_and_or.mp h with hy | hz
      · linarith [a.2 hy, b.1]
      · linarith [a.1, b.2 hz]
  · rintro ⟨hc, hd⟩
    have N : 0 < y * y + z * z := by
      rcases not_and_or.mp h with hy | hz
      · linarith [mul_self_pos.mpr hy, mul_self_nonneg z]
      · linarith [mul_self_pos.mpr hz, mul_self_nonneg y]
    have e1 : y * (y * y' + z * z') = y' * (y * y + z * z) := by linear_combination z * hc
    have e2 : z * (y * y' + z * z') = z' * (y * y + z * z) := by linear_combination (-y) * hc
    have hs : Int.sign y = Int.sign y' := by
      have := congrArg Int.sign e1
      rwa [Int.sign_mul, Int.sign_mul, Int.sign_eq_one_of_pos hd, Int.sign_eq_one_of_pos N, mul_one, mul_one] at this
    have ht : Int.sign z = Int.sign z' := by
      have := congrArg Int.sign e2
      rwa [Int.sign_mul, Int.sign_mul, Int.sign_eq_one_of_pos hd, Int.sign_eq_one_of_pos N, mul_one, mul_one] at this
    refine ⟨hs, ht, ?_⟩
    have := congrArg Int.natAbs hc
    rw [Int.natAbs_mul, Int.natAbs_mul] at this
    rw [this, mul_comm]

/-- The reduced pair of a multiple of a reduced pair. -/
lemma red_mul (g p q : ℕ) (hg : 0 < g) (hc : Nat.Coprime p q) : red (g * p, g * q) = (p, q) := by
  show ((g * p) / Nat.gcd (g * p) (g * q), (g * q) / Nat.gcd (g * p) (g * q)) = (p, q)
  rw [Nat.gcd_mul_left, hc.gcd_eq_one, mul_one, Nat.mul_div_cancel_left _ hg, Nat.mul_div_cancel_left _ hg]

/-- Every nonzero pair is a positive multiple of its reduced pair, which is coprime. -/
lemma red_spec (a b : ℕ) (h : ¬ (a = 0 ∧ b = 0)) :
    ∃ g, 0 < g ∧ Nat.Coprime (red (a, b)).1 (red (a, b)).2 ∧ a = g * (red (a, b)).1 ∧ b = g * (red (a, b)).2 := by
  have hd : 0 < Nat.gcd a b := Nat.pos_of_ne_zero (fun e => h (Nat.gcd_eq_zero_iff.mp e))
  refine ⟨Nat.gcd a b, hd, Nat.coprime_div_gcd_div_gcd hd, ?_, ?_⟩
  · exact (Nat.mul_div_cancel' (Nat.gcd_dvd_left a b)).symm
  · exact (Nat.mul_div_cancel' (Nat.gcd_dvd_right a b)).symm

/-! ## Counting reduced pairs by their sum -/

/-- The reduced pairs `(p, q)`, `p, q ≥ 1`, below `B`, with `P (p + q)`. -/
def sector (B : ℕ) (P : ℕ → Prop) [DecidablePred P] : Finset (ℕ × ℕ) :=
  ((Finset.range B) ×ˢ (Finset.range B)).filter
    (fun pq => 1 ≤ pq.1 ∧ 1 ≤ pq.2 ∧ Nat.Coprime pq.1 pq.2 ∧ P (pq.1 + pq.2))

lemma mem_sector (B : ℕ) (P : ℕ → Prop) [DecidablePred P] (hP : ∀ m, P m → m ≤ B) (p q : ℕ) :
    (p, q) ∈ sector B P ↔ 1 ≤ p ∧ 1 ≤ q ∧ Nat.Coprime p q ∧ P (p + q) := by
  simp only [sector, Finset.mem_filter, Finset.mem_product, Finset.mem_range]
  constructor
  · rintro ⟨-, h⟩; exact h
  · rintro ⟨h1, h2, h3, h4⟩
    have := hP _ h4
    exact ⟨⟨by omega, by omega⟩, h1, h2, h3, h4⟩

/-- The number of reduced pairs with `P (p + q)` is the sum of `φ(m)` over the `m ≥ 2` with `P m`. -/
theorem card_sector (B : ℕ) (P : ℕ → Prop) [DecidablePred P] (hP : ∀ m, P m → m ≤ B) :
    (sector B P).card = ∑ m ∈ (Finset.range (B + 1)).filter (fun m => 2 ≤ m ∧ P m), Nat.totient m := by
  have hmaps : ∀ x ∈ sector B P, x.1 + x.2 ∈ Finset.range (B + 1) := by
    rintro ⟨p, q⟩ hx
    have := ((mem_sector B P hP p q).mp hx).2.2.2
    have := hP _ this
    exact Finset.mem_range.mpr (by omega)
  rw [Finset.card_eq_sum_card_fiberwise hmaps, Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro m _
  split_ifs with hm
  · rw [← card_coprime_pairs m hm.1]
    symm
    apply Finset.card_bij (fun p _ => (p, m - p))
    · intro p hp
      simp only [Finset.mem_filter, Finset.mem_range] at hp
      obtain ⟨h1, h2, h3⟩ := hp
      rw [Finset.mem_filter, mem_sector B P hP]
      refine ⟨⟨h2, by omega, h3, ?_⟩, by omega⟩
      rw [Nat.add_sub_cancel' h1.le]; exact hm.2
    · intro p _ p' _ e
      exact (Prod.mk.inj e).1
    · rintro ⟨p, q⟩ hx
      rw [Finset.mem_filter, mem_sector B P hP] at hx
      obtain ⟨⟨h1, h2, h3, -⟩, h5⟩ := hx
      simp only at h5
      have hq : m - p = q := by omega
      refine ⟨p, ?_, by rw [hq]⟩
      simp only [Finset.mem_filter, Finset.mem_range]
      exact ⟨by omega, h1, by rw [hq]; exact h3⟩
  · rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    rintro ⟨p, q⟩ hx e
    obtain ⟨h1, h2, -, h4⟩ := (mem_sector B P hP p q).mp hx
    simp only at e
    apply hm
    rw [← e]
    exact ⟨by omega, h4⟩

/-- `phiSum` as a sum over a `Finset`. -/
theorem phiSum_eq (lo hi : ℕ) (c : ℕ → Bool) :
    phiSum lo hi c = ∑ m ∈ (Finset.range (hi + 1)).filter (fun m => lo ≤ m ∧ c m = true), Nat.totient m := by
  unfold phiSum
  rw [← List.sum_toFinset _ ((List.nodup_range).filter _)]
  apply Finset.sum_congr _ (fun _ _ => rfl)
  ext m
  simp

end HeptaFormula
