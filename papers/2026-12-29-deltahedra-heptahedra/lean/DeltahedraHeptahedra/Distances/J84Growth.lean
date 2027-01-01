/-
README 3.4, J84 (snub disphenoid): the growth of I(n) = |K ∩ K'| and dist_J84 not a quasi-polynomial.
* Lower bound: for any set S of primes p with p ∣ n and 2p ≤ n, n·|S| ≤ 16·I(n) (`I_lower`); in particular
  n·ω(n) ≤ 16·I(n) when ω(n) = |primeFactors n| ≥ 2 (`I_lower_omega`).
* Upper bound: I(n) ≤ 5(2n + 5) + Σ_{s=2n}^{2n+4} s·d(s) (`I_upper`), d(s)² ≤ 4s (`card_divisors_sq_le`), hence
  I(n)² ≤ 15000 (n + 1)³, i.e. I(n) = O(n^(3/2)) (`I_sq_le`).
* Quasi-polynomial (`IsQuasiPoly`): f is a quasi-polynomial if there are a period p ≥ 1, polynomials P_0, ..., P_(p−1)
  over ℚ and N with f(n) = P_(n mod p)(n) for all n ≥ N. I(n) is not one (`I_not_quasiPoly`), and so dist_J84 is not
  one (`distJ84_not_quasiPoly`; with Field.lean also for the real count).
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).
-/
import DeltahedraHeptahedra.Distances.J13
open Finset HeptaPyr DeltaHepta Polynomial Filter

namespace DeltaDist

/-- I(n) = |K ∩ K'| -/
def I84 (n : ℕ) : ℕ := (K84 n ∩ K84' n).card

abbrev Q4 := ℕ × ℕ × ℕ × ℕ

/-! ### Lower bound -/

/-- quadruples a, b, c, d ≥ 1, a + b + c + d = n, ab = cd -/
def Quad (n : ℕ) : Finset Q4 :=
  (range (n + 1) ×ˢ range (n + 1) ×ˢ range (n + 1) ×ˢ range (n + 1)).filter (fun q =>
    1 ≤ q.1 ∧ 1 ≤ q.2.1 ∧ 1 ≤ q.2.2.1 ∧ 1 ≤ q.2.2.2 ∧ q.1 + q.2.1 + q.2.2.1 + q.2.2.2 = n ∧
      q.1 * q.2.1 = q.2.2.1 * q.2.2.2)

theorem mem_Quad {n a b c d : ℕ} : (a, b, c, d) ∈ Quad n ↔
    1 ≤ a ∧ 1 ≤ b ∧ 1 ≤ c ∧ 1 ≤ d ∧ a + b + c + d = n ∧ a * b = c * d := by
  simp only [Quad, mem_filter, mem_product, mem_range]
  constructor
  · intro h; exact h.2
  · intro h; exact ⟨⟨by omega, by omega, by omega, by omega⟩, h⟩

def Norm4 (n : ℕ) : Finset Q4 := (Quad n).filter (fun q => q.1 ≤ q.2.1 ∧ q.2.2.1 ≤ q.2.2.2)

/-- the element (Q, s, t) of K ∩ K' on level 2n given by a quadruple (halved coordinates) -/
def elt (q : Q4) : ℕ × ℕ × ℕ :=
  (4 * (q.1 ^ 2 + q.2.1 ^ 2 + (q.2.2.1 + q.2.2.2) ^ 2), 2 * (q.1 + q.2.1 + q.2.2.1 + q.2.2.2), 2 * (q.2.2.1 + q.2.2.2))

theorem elt_mem {n : ℕ} {q : Q4} (hq : q ∈ Quad n) : elt q ∈ K84 n ∩ K84' n := by
  obtain ⟨a, b, c, d⟩ := q
  rw [mem_Quad] at hq
  obtain ⟨-, -, -, -, hs, hab⟩ := hq
  rw [mem_inter, K84, K84', mem_image, mem_image]
  constructor
  · refine ⟨(2 * a, 2 * b, 2 * (c + d)), ?_, ?_⟩
    · rw [mem_shellCorners, mem_evenS]; exact Or.inl (by omega)
    · simp only [elt, qf, lev, Prod.mk.injEq]; refine ⟨?_, ?_, ?_⟩ <;> first | trivial | ring
  · refine ⟨(2 * c, 2 * d, 2 * (a + b)), ?_, ?_⟩
    · rw [mem_shellCorners, mem_evenS]; exact Or.inl (by omega)
    · simp only [elt, qf, lev, Prod.mk.injEq]
      refine ⟨?_, ?_, ?_⟩ <;> first | trivial | omega | nlinarith [hab]

theorem pair_eq {a b a' b' : ℕ} (h1 : a ≤ b) (h2 : a' ≤ b') (hs : a + b = a' + b') (hp : a * b = a' * b') :
    a = a' ∧ b = b' := by
  have hsZ : (a : ℤ) + b = a' + b' := by exact_mod_cast hs
  have hpZ : (a : ℤ) * b = a' * b' := by exact_mod_cast hp
  have hZ : ((b - a : ℕ) : ℤ) ^ 2 = ((b' - a' : ℕ) : ℤ) ^ 2 := by
    push_cast [Nat.cast_sub h1, Nat.cast_sub h2]
    linear_combination ((a : ℤ) + b + a' + b') * hsZ - 4 * hpZ
  have hN : (b - a) ^ 2 = (b' - a') ^ 2 := by exact_mod_cast hZ
  have := Nat.pow_left_injective (by norm_num) hN
  omega

theorem elt_injOn (n : ℕ) : Set.InjOn elt (Norm4 n) := by
  rintro ⟨a, b, c, d⟩ h1 ⟨a', b', c', d'⟩ h2 he
  rw [mem_coe, Norm4, mem_filter, mem_Quad] at h1 h2
  simp only [elt, Prod.mk.injEq] at he
  obtain ⟨e1, e2, e3⟩ := he
  have hcd : c + d = c' + d' := by omega
  have hab : a + b = a' + b' := by omega
  rw [hcd] at e1
  have hsq : a ^ 2 + b ^ 2 = a' ^ 2 + b' ^ 2 := by omega
  have x1 : (a + b) ^ 2 = a ^ 2 + b ^ 2 + 2 * (a * b) := by ring
  have x2 : (a' + b') ^ 2 = a' ^ 2 + b' ^ 2 + 2 * (a' * b') := by ring
  rw [hab] at x1
  have hp : a * b = a' * b' := by omega
  obtain ⟨rfl, rfl⟩ := pair_eq h1.2.1 h2.2.1 hab hp
  have hp' : c * d = c' * d' := by rw [← h1.1.2.2.2.2.2, ← h2.1.2.2.2.2.2]
  obtain ⟨rfl, rfl⟩ := pair_eq h1.2.2 h2.2.2 hcd hp'
  rfl

theorem card_Norm4_le (n : ℕ) : (Norm4 n).card ≤ I84 n :=
  card_le_card_of_injOn elt (fun q hq => elt_mem (mem_filter.1 hq).1) (elt_injOn n)

def flip4 (x : Q4 × Bool × Bool) : Q4 :=
  ((if x.2.1 then x.1.2.1 else x.1.1), (if x.2.1 then x.1.1 else x.1.2.1),
   (if x.2.2 then x.1.2.2.2 else x.1.2.2.1), (if x.2.2 then x.1.2.2.1 else x.1.2.2.2))

theorem card_Quad_le (n : ℕ) : (Quad n).card ≤ 4 * (Norm4 n).card := by
  have hsub : Quad n ⊆ (Norm4 n ×ˢ (univ : Finset (Bool × Bool))).image flip4 := by
    rintro ⟨a, b, c, d⟩ hq
    have hq' := mem_Quad.1 hq
    rw [mem_image]
    rcases le_total a b with hab | hab <;> rcases le_total c d with hcd | hcd
    · refine ⟨((a, b, c, d), (false, false)), ?_, rfl⟩
      simp only [Norm4, mem_product, mem_filter, mem_univ, and_true]; exact ⟨hq, hab, hcd⟩
    · refine ⟨((a, b, d, c), (false, true)), ?_, rfl⟩
      simp only [Norm4, mem_product, mem_filter, mem_univ, and_true, mem_Quad]
      refine ⟨⟨by omega, by omega, by omega, by omega, by omega, by rw [hq'.2.2.2.2.2, Nat.mul_comm]⟩, hab, hcd⟩
    · refine ⟨((b, a, c, d), (true, false)), ?_, rfl⟩
      simp only [Norm4, mem_product, mem_filter, mem_univ, and_true, mem_Quad]
      refine ⟨⟨by omega, by omega, by omega, by omega, by omega, by rw [Nat.mul_comm, hq'.2.2.2.2.2]⟩, hab, hcd⟩
    · refine ⟨((b, a, d, c), (true, true)), ?_, rfl⟩
      simp only [Norm4, mem_product, mem_filter, mem_univ, and_true, mem_Quad]
      refine ⟨⟨by omega, by omega, by omega, by omega, by omega, by rw [Nat.mul_comm, hq'.2.2.2.2.2, Nat.mul_comm]⟩,
        hab, hcd⟩
  calc (Quad n).card ≤ ((Norm4 n ×ˢ (univ : Finset (Bool × Bool))).image flip4).card := card_le_card hsub
    _ ≤ (Norm4 n ×ˢ (univ : Finset (Bool × Bool))).card := card_image_le
    _ = 4 * (Norm4 n).card := by rw [card_product]; simp [Nat.mul_comm]

/-- the quadruples (xy, zw, xz, yw), y + z = p, x + w = n/p -/
def fam (n p : ℕ) : Finset Q4 :=
  ((Icc 1 (n / p - 1)) ×ˢ (Icc 1 (p - 1))).image
    (fun xy => (xy.1 * xy.2, (p - xy.2) * (n / p - xy.1), xy.1 * (p - xy.2), xy.2 * (n / p - xy.1)))

theorem fam_sub {n p : ℕ} (hp : p.Prime) (hdvd : p ∣ n) : fam n p ⊆ Quad n := by
  intro q hq
  rw [fam, mem_image] at hq
  obtain ⟨⟨x, y⟩, hxy, rfl⟩ := hq
  rw [mem_product, mem_Icc, mem_Icc] at hxy
  obtain ⟨m, rfl⟩ := hdvd
  have hp0 := hp.pos
  have hm : p * m / p = m := Nat.mul_div_cancel_left m hp0
  simp only [hm] at hxy ⊢
  obtain ⟨z, hz⟩ : ∃ z, p = y + z := ⟨p - y, by omega⟩
  obtain ⟨w, hw⟩ : ∃ w, m = x + w := ⟨m - x, by omega⟩
  have e1 : p - y = z := by omega
  have e2 : m - x = w := by omega
  rw [e1, e2, mem_Quad]
  refine ⟨Nat.mul_pos (by omega) (by omega), Nat.mul_pos (by omega) (by omega), Nat.mul_pos (by omega) (by omega),
    Nat.mul_pos (by omega) (by omega), ?_, by ring⟩
  rw [hz, hw]; ring

theorem card_fam {n p : ℕ} (hp : p.Prime) : (fam n p).card = (n / p - 1) * (p - 1) := by
  rw [fam, card_image_of_injOn, card_product, Nat.card_Icc, Nat.card_Icc]
  · congr 1 <;> omega
  rintro ⟨x, y⟩ h1 ⟨x', y'⟩ h2 he
  rw [mem_coe, mem_product, mem_Icc, mem_Icc] at h1 h2
  simp only [Prod.mk.injEq] at he
  obtain ⟨e1, -, e3, -⟩ := he
  have s1 : x * y + x * (p - y) = x * p := by rw [← Nat.mul_add, Nat.add_sub_cancel' (by omega)]
  have s2 : x' * y' + x' * (p - y') = x' * p := by rw [← Nat.mul_add, Nat.add_sub_cancel' (by omega)]
  have hx : x = x' := Nat.eq_of_mul_eq_mul_right hp.pos (by omega)
  subst hx
  have hy : y = y' := Nat.eq_of_mul_eq_mul_left (by omega) e1
  rw [hy]

theorem fam_key {n p : ℕ} (hp : p.Prime) {q : Q4} (hq : q ∈ fam n p) :
    Nat.gcd q.1 q.2.2.1 * p = q.1 + q.2.2.1 ∧ 1 ≤ q.1 := by
  rw [fam, mem_image] at hq
  obtain ⟨⟨x, y⟩, hxy, rfl⟩ := hq
  rw [mem_product, mem_Icc, mem_Icc] at hxy
  simp only
  have hcop : Nat.Coprime y (p - y) := by
    rw [Nat.coprime_sub_self_right (by omega)]
    exact Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd hp).2 (fun h => by
      have := Nat.le_of_dvd (by omega) h; omega))
  rw [Nat.gcd_mul_left, Nat.Coprime.gcd_eq_one hcop, Nat.mul_one, ← Nat.mul_add, Nat.add_sub_cancel' (by omega)]
  exact ⟨rfl, Nat.mul_pos (by omega) (by omega)⟩

theorem fam_disj {n p p' : ℕ} (hp : p.Prime) (hp' : p'.Prime) (hne : p ≠ p') : Disjoint (fam n p) (fam n p') := by
  rw [Finset.disjoint_left]
  intro q h1 h2
  obtain ⟨k1, hq1⟩ := fam_key hp h1
  obtain ⟨k2, -⟩ := fam_key hp' h2
  have hg : 0 < Nat.gcd q.1 q.2.2.1 := Nat.gcd_pos_of_pos_left _ (by omega)
  exact hne (Nat.eq_of_mul_eq_mul_left hg (by rw [k1, k2]))

/-- **Lower bound: n·|S| ≤ 16·I(n) for any set S of primes p ∣ n with 2p ≤ n.** -/
theorem I_lower {n : ℕ} (S : Finset ℕ) (hS : ∀ p ∈ S, p.Prime ∧ p ∣ n ∧ 2 * p ≤ n) : n * S.card ≤ 16 * I84 n := by
  have hU : (S.biUnion (fam n)).card = ∑ p ∈ S, (fam n p).card := by
    apply card_biUnion
    intro p hp p' hp' hne
    exact fam_disj (hS p hp).1 (hS p' hp').1 hne
  have hsub : S.biUnion (fam n) ⊆ Quad n := by
    intro q hq
    rw [mem_biUnion] at hq
    obtain ⟨p, hp, hq⟩ := hq
    exact fam_sub (hS p hp).1 (hS p hp).2.1 hq
  have hterm : ∀ p ∈ S, n ≤ 4 * (fam n p).card := by
    intro p hp
    obtain ⟨hpr, ⟨m, rfl⟩, h2⟩ := hS p hp
    rw [card_fam hpr, Nat.mul_div_cancel_left m hpr.pos]
    have hp2 := hpr.two_le
    have hm2 : 2 ≤ m := by
      by_contra hc
      interval_cases m <;> omega
    obtain ⟨m', rfl⟩ : ∃ m', m = m' + 1 := ⟨m - 1, by omega⟩
    obtain ⟨p', rfl⟩ : ∃ p', p = p' + 1 := ⟨p - 1, by omega⟩
    simp only [Nat.add_sub_cancel]
    nlinarith
  have hsum : n * S.card ≤ 4 * ∑ p ∈ S, (fam n p).card := by
    calc n * S.card = ∑ p ∈ S, n := by rw [sum_const, smul_eq_mul, Nat.mul_comm]
      _ ≤ ∑ p ∈ S, 4 * (fam n p).card := Finset.sum_le_sum hterm
      _ = 4 * ∑ p ∈ S, (fam n p).card := by rw [Finset.mul_sum]
  have h1 := card_le_card hsub
  have h2 := card_Quad_le n
  have h3 := card_Norm4_le n
  omega

/-- **README 3.4: n·ω(n) ≤ 16·I(n) when ω(n) ≥ 2** (ω(n) = |primeFactors n|). -/
theorem I_lower_omega {n : ℕ} (h : 2 ≤ n.primeFactors.card) : n * n.primeFactors.card ≤ 16 * I84 n := by
  apply I_lower
  intro p hp
  have hpr := Nat.prime_of_mem_primeFactors hp
  have hpd := Nat.dvd_of_mem_primeFactors hp
  have hn0 : n ≠ 0 := by rintro rfl; simp at hp
  refine ⟨hpr, hpd, ?_⟩
  obtain ⟨p', hp', hne⟩ : ∃ p' ∈ n.primeFactors, p' ≠ p := by
    by_contra hc
    push_neg at hc
    have : n.primeFactors ⊆ {p} := fun x hx => mem_singleton.2 (hc x hx)
    have := card_le_card this
    simp at this; omega
  have hpr' := Nat.prime_of_mem_primeFactors hp'
  have hcop : Nat.Coprime p p' := (Nat.coprime_primes hpr hpr').2 hne.symm
  have hdvd : p * p' ∣ n := Nat.Coprime.mul_dvd_of_dvd_of_dvd hcop hpd (Nat.dvd_of_mem_primeFactors hp')
  have := Nat.le_of_dvd (Nat.pos_of_ne_zero hn0) hdvd
  have := hpr'.two_le
  nlinarith

/-! ### Upper bound -/

theorem decomp {a b c d : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) (h : a * b = c * d) :
    ∃ x y z w, 1 ≤ x ∧ 1 ≤ y ∧ 1 ≤ z ∧ 1 ≤ w ∧ a = x * y ∧ b = z * w ∧ c = x * z ∧ d = y * w := by
  set x := Nat.gcd a c with hxdef
  have hx : 0 < x := Nat.gcd_pos_of_pos_left _ (by omega)
  have hay : x * (a / x) = a := Nat.mul_div_cancel' (Nat.gcd_dvd_left a c)
  have hcz : x * (c / x) = c := Nat.mul_div_cancel' (Nat.gcd_dvd_right a c)
  set y := a / x
  set z := c / x
  have hcop : Nat.Coprime y z := Nat.coprime_div_gcd_div_gcd hx
  have hyb : y * b = z * d := by
    apply Nat.eq_of_mul_eq_mul_left hx
    rw [← Nat.mul_assoc, ← Nat.mul_assoc, hay, hcz, h]
  have hz0 : 0 < z := by
    rcases Nat.eq_zero_or_pos z with h0 | h0
    · rw [h0] at hcz; omega
    · exact h0
  have hzb : z ∣ b := by
    have : z ∣ y * b := ⟨d, hyb⟩
    exact Nat.Coprime.dvd_of_dvd_mul_left hcop.symm this
  obtain ⟨w, hw⟩ := hzb
  have hd : d = y * w := by
    apply Nat.eq_of_mul_eq_mul_left hz0
    rw [← hyb, hw]; ring
  have hy0 : 1 ≤ y := by
    rcases Nat.eq_zero_or_pos y with h0 | h0
    · rw [h0] at hay; omega
    · exact h0
  have hw0 : 1 ≤ w := by
    rcases Nat.eq_zero_or_pos w with h0 | h0
    · rw [h0] at hw; omega
    · exact h0
  exact ⟨x, y, z, w, hx, hy0, hz0, hw0, hay.symm, hw, hcz.symm, hd⟩

/-- quadruples a, b, c, d ≥ 1 on level s with ab = cd -/
def QS (s : ℕ) : Finset Q4 := Quad s

/-- (e, x, y) with e ∣ s, x < e, y < s/e -/
def Dv (s : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (Nat.divisors s).biUnion (fun e => (range e ×ˢ range (s / e)).image (fun xy => (e, xy.1, xy.2)))

def phiq (s : ℕ) (t : ℕ × ℕ × ℕ) : Q4 :=
  (t.2.1 * t.2.2, (s / t.1 - t.2.2) * (t.1 - t.2.1), t.2.1 * (s / t.1 - t.2.2), t.2.2 * (t.1 - t.2.1))

theorem QS_sub (s : ℕ) : QS s ⊆ (Dv s).image (phiq s) := by
  rintro ⟨a, b, c, d⟩ hq
  rw [QS, mem_Quad] at hq
  obtain ⟨ha, hb, hc, hd, hs, hab⟩ := hq
  obtain ⟨x, y, z, w, hx, hy, hz, hw, rfl, rfl, rfl, rfl⟩ := decomp ha hb hc hab
  have hse : s = (x + w) * (y + z) := by rw [← hs]; ring
  have he : 0 < x + w := by omega
  have hdiv : s / (x + w) = y + z := by rw [hse]; exact Nat.mul_div_cancel_left _ he
  rw [mem_image]
  refine ⟨(x + w, x, y), ?_, ?_⟩
  · rw [Dv, mem_biUnion]
    refine ⟨x + w, Nat.mem_divisors.2 ⟨⟨y + z, hse⟩, by rw [hse]; exact Nat.mul_ne_zero (by omega) (by omega)⟩, ?_⟩
    rw [mem_image]
    exact ⟨(x, y), by rw [mem_product, mem_range, mem_range, hdiv]; omega, rfl⟩
  · simp only [phiq, hdiv, Nat.add_sub_cancel_left]

theorem card_QS (s : ℕ) : (QS s).card ≤ s * (Nat.divisors s).card := by
  calc (QS s).card ≤ ((Dv s).image (phiq s)).card := card_le_card (QS_sub s)
    _ ≤ (Dv s).card := card_image_le
    _ ≤ ∑ e ∈ Nat.divisors s, ((range e ×ˢ range (s / e)).image (fun xy => (e, xy.1, xy.2))).card :=
        card_biUnion_le
    _ ≤ ∑ e ∈ Nat.divisors s, s := by
        apply Finset.sum_le_sum
        intro e he
        calc _ ≤ (range e ×ˢ range (s / e)).card := card_image_le
          _ = s := by rw [card_product, card_range, card_range, Nat.mul_div_cancel' (Nat.dvd_of_mem_divisors he)]
    _ = s * (Nat.divisors s).card := by rw [sum_const, smul_eq_mul, Nat.mul_comm]

/-- **d(s) ≤ 2 ⌊√s⌋** -/
theorem card_divisors_le_two_sqrt (s : ℕ) : (Nat.divisors s).card ≤ 2 * Nat.sqrt s := by
  have hAB := Finset.card_filter_add_card_filter_not (s := Nat.divisors s) (fun e => e * e ≤ s)
  have hA : ((Nat.divisors s).filter (fun e => e * e ≤ s)).card ≤ Nat.sqrt s := by
    have : (Nat.divisors s).filter (fun e => e * e ≤ s) ⊆ Icc 1 (Nat.sqrt s) := by
      intro e he
      rw [mem_filter, Nat.mem_divisors] at he
      rw [mem_Icc]
      refine ⟨Nat.pos_of_ne_zero ?_, Nat.le_sqrt.2 he.2⟩
      rintro rfl; exact he.1.2 (Nat.eq_zero_of_zero_dvd he.1.1)
    calc _ ≤ (Icc 1 (Nat.sqrt s)).card := card_le_card this
      _ = Nat.sqrt s := by simp
  have hB : ((Nat.divisors s).filter (fun e => ¬ e * e ≤ s)).card ≤
      ((Nat.divisors s).filter (fun e => e * e ≤ s)).card := by
    apply card_le_card_of_injOn (fun e => s / e)
    · intro e he
      rw [mem_coe, mem_filter, Nat.mem_divisors] at he
      obtain ⟨⟨⟨k, hk⟩, hs0⟩, hlt⟩ := he
      rw [mem_coe, mem_filter, Nat.mem_divisors]
      have he0 : 0 < e := Nat.pos_of_ne_zero (by rintro rfl; rw [Nat.zero_mul] at hk; exact hs0 hk)
      have hq : s / e = k := by rw [hk]; exact Nat.mul_div_cancel_left k he0
      simp only
      rw [hq]
      have hke : k < e := by
        by_contra hc; push_neg at hc
        exact hlt (by rw [hk]; exact Nat.mul_le_mul_left e hc)
      refine ⟨⟨⟨e, by rw [hk, Nat.mul_comm]⟩, hs0⟩, ?_⟩
      rw [hk]; exact Nat.mul_le_mul_right k hke.le
    · intro e he e' he' h
      rw [mem_coe, mem_filter, Nat.mem_divisors] at he he'
      simp only at h
      rw [← Nat.div_div_self he.1.1 he.1.2, h, Nat.div_div_self he'.1.1 he'.1.2]
  omega

theorem card_divisors_sq_le (s : ℕ) : (Nat.divisors s).card ^ 2 ≤ 4 * s := by
  have h := card_divisors_le_two_sqrt s
  have h2 := Nat.sqrt_le' s
  calc (Nat.divisors s).card ^ 2 ≤ (2 * Nat.sqrt s) ^ 2 := Nat.pow_le_pow_left h 2
    _ = 4 * Nat.sqrt s ^ 2 := by ring
    _ ≤ 4 * s := Nat.mul_le_mul_left 4 h2

/-- the values (Q, s, t) for corners with a zero coordinate -/
def Zset (n : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  ((Icc (2 * n) (2 * n + 4)) ×ˢ range (2 * n + 5)).image (fun st => ((st.1 - st.2) ^ 2 + st.2 ^ 2, st.1, st.2))

def QU (n : ℕ) : Finset Q4 := (Icc (2 * n) (2 * n + 4)).biUnion QS

def gq (q : Q4) : ℕ × ℕ × ℕ :=
  (q.1 ^ 2 + q.2.1 ^ 2 + (q.2.2.1 + q.2.2.2) ^ 2, q.1 + q.2.1 + q.2.2.1 + q.2.2.2, q.2.2.1 + q.2.2.2)

theorem inter_sub (n : ℕ) : K84 n ∩ K84' n ⊆ Zset n ∪ (QU n).image gq := by
  intro k hk
  rw [mem_inter, K84, K84', mem_image, mem_image] at hk
  obtain ⟨⟨⟨a, b, t⟩, hu, rfl⟩, ⟨⟨c, d, e⟩, hv, he⟩⟩ := hk
  obtain ⟨hl1, hl2⟩ := lev_range hu
  simp only [qf, lev, Prod.mk.injEq] at he hl1 hl2 ⊢
  obtain ⟨e1, e2, e3⟩ := he
  have hcd : c + d = t := by omega
  have hee : e = a + b := by omega
  subst hcd hee
  have x1 : (a + b) ^ 2 = a ^ 2 + b ^ 2 + 2 * (a * b) := by ring
  have x2 : (c + d) ^ 2 = c ^ 2 + d ^ 2 + 2 * (c * d) := by ring
  have hab : a * b = c * d := by omega
  rw [mem_union]
  by_cases h0 : a * b = 0
  · left
    rw [Zset, mem_image]
    refine ⟨(a + b + (c + d), c + d), ?_, ?_⟩
    · rw [mem_product, mem_Icc, mem_range]; omega
    · have : a + b + (c + d) - (c + d) = a + b := by omega
      rw [this]
      simp only [Prod.mk.injEq, and_true, true_and] <;> omega
  · right
    have ha : 1 ≤ a := Nat.pos_of_ne_zero (fun h => h0 (by rw [h, Nat.zero_mul]))
    have hb : 1 ≤ b := Nat.pos_of_ne_zero (fun h => h0 (by rw [h, Nat.mul_zero]))
    have hc : 1 ≤ c := Nat.pos_of_ne_zero (fun h => h0 (by rw [hab, h, Nat.zero_mul]))
    have hd : 1 ≤ d := Nat.pos_of_ne_zero (fun h => h0 (by rw [hab, h, Nat.mul_zero]))
    rw [mem_image]
    refine ⟨(a, b, c, d), ?_, ?_⟩
    · rw [QU, mem_biUnion]
      exact ⟨a + b + c + d, by rw [mem_Icc]; omega, by rw [QS, mem_Quad]; omega⟩
    · simp only [gq, Prod.mk.injEq, and_true, true_and] <;> omega

/-- **Upper bound: I(n) ≤ 5(2n + 5) + Σ_{s = 2n}^{2n+4} s·d(s).** -/
theorem I_upper (n : ℕ) : I84 n ≤ 5 * (2 * n + 5) + ∑ s ∈ Icc (2 * n) (2 * n + 4), s * (Nat.divisors s).card := by
  calc I84 n ≤ (Zset n ∪ (QU n).image gq).card := card_le_card (inter_sub n)
    _ ≤ (Zset n).card + ((QU n).image gq).card := card_union_le _ _
    _ ≤ 5 * (2 * n + 5) + ∑ s ∈ Icc (2 * n) (2 * n + 4), s * (Nat.divisors s).card := by
        apply Nat.add_le_add
        · calc (Zset n).card ≤ ((Icc (2 * n) (2 * n + 4)) ×ˢ range (2 * n + 5)).card := card_image_le
            _ = 5 * (2 * n + 5) := by rw [card_product, Nat.card_Icc, card_range]; congr 1; omega
        · calc ((QU n).image gq).card ≤ (QU n).card := card_image_le
            _ ≤ ∑ s ∈ Icc (2 * n) (2 * n + 4), (QS s).card := card_biUnion_le
            _ ≤ _ := Finset.sum_le_sum (fun s _ => card_QS s)

/-- **I(n)² ≤ 15000 (n + 1)³, i.e. I(n) = O(n^(3/2)).** -/
theorem I_sq_le (n : ℕ) : I84 n ^ 2 ≤ 15000 * (n + 1) ^ 3 := by
  set r := Nat.sqrt (2 * n + 4)
  have hr : r * r ≤ 2 * n + 4 := Nat.sqrt_le _
  have hterm : ∀ s ∈ Icc (2 * n) (2 * n + 4), s * (Nat.divisors s).card ≤ (2 * n + 4) * (2 * r) := by
    intro s hs
    rw [mem_Icc] at hs
    have h1 := card_divisors_le_two_sqrt s
    have h2 : Nat.sqrt s ≤ r := Nat.sqrt_le_sqrt hs.2
    exact Nat.mul_le_mul hs.2 (by omega)
  have hsum : ∑ s ∈ Icc (2 * n) (2 * n + 4), s * (Nat.divisors s).card ≤ 5 * ((2 * n + 4) * (2 * r)) := by
    have := Finset.sum_le_card_nsmul _ _ _ hterm
    rw [Nat.card_Icc, smul_eq_mul] at this
    have h5 : 2 * n + 4 + 1 - 2 * n = 5 := by omega
    rw [h5] at this; exact this
  have hI : I84 n ≤ 5 * (2 * n + 5) + 10 * (2 * n + 4) * r := by
    have := I_upper n; linarith
  have hsq : (I84 n : ℤ) ^ 2 ≤ (5 * (2 * n + 5) + 10 * (2 * n + 4) * r : ℤ) ^ 2 := by
    have h0 : (0 : ℤ) ≤ I84 n := by positivity
    have : (I84 n : ℤ) ≤ 5 * (2 * n + 5) + 10 * (2 * n + 4) * r := by exact_mod_cast hI
    nlinarith
  have hrZ : (r : ℤ) * r ≤ 2 * n + 4 := by exact_mod_cast hr
  have hn0 : (0 : ℤ) ≤ n := by positivity
  have hr0 : (0 : ℤ) ≤ r := by positivity
  have key : (5 * (2 * n + 5) + 10 * (2 * n + 4) * r : ℤ) ^ 2 ≤ 15000 * ((n : ℤ) + 1) ^ 3 := by
    have hA : (5 * (2 * n + 5) + 10 * (2 * n + 4) * r : ℤ) ^ 2 ≤
        2 * (5 * (2 * n + 5) : ℤ) ^ 2 + 2 * (10 * (2 * n + 4) * r : ℤ) ^ 2 := by
      nlinarith [sq_nonneg ((5 * (2 * n + 5) : ℤ) - 10 * (2 * n + 4) * r)]
    have hB : (10 * (2 * n + 4) * r : ℤ) ^ 2 ≤ 100 * (2 * n + 4) ^ 3 := by
      have : (10 * (2 * n + 4) * r : ℤ) ^ 2 = 100 * (2 * n + 4) ^ 2 * (r * r) := by ring
      rw [this]
      have h4 : (0 : ℤ) ≤ 100 * (2 * n + 4) ^ 2 := by positivity
      calc (100 * (2 * n + 4) ^ 2 * (r * r) : ℤ) ≤ 100 * (2 * n + 4) ^ 2 * (2 * n + 4) :=
            mul_le_mul_of_nonneg_left hrZ h4
        _ = 100 * (2 * n + 4) ^ 3 := by ring
    nlinarith [hA, hB, hn0, sq_nonneg (n : ℤ), mul_nonneg hn0 (sq_nonneg (n : ℤ))]
  have : (I84 n : ℤ) ^ 2 ≤ 15000 * ((n : ℤ) + 1) ^ 3 := le_trans hsq key
  exact_mod_cast this

/-! ### Not a quasi-polynomial -/

/-- **Quasi-polynomial**: there are a period p ≥ 1, polynomials P_0, ..., P_(p−1) over ℚ and N such that
f(n) = P_(n mod p)(n) for every n ≥ N. -/
def IsQuasiPoly (f : ℕ → ℚ) : Prop :=
  ∃ p : ℕ, 0 < p ∧ ∃ P : ℕ → ℚ[X], ∃ N : ℕ, ∀ n, N ≤ n → f n = (P (n % p)).eval (n : ℚ)

/-- k distinct primes -/
theorem exists_primes (k : ℕ) : ∃ S : Finset ℕ, S.card = k ∧ ∀ q ∈ S, q.Prime := by
  refine ⟨(range k).image (Nat.nth Nat.Prime), ?_, ?_⟩
  · rw [card_image_of_injective _ (Nat.nth_injective Nat.infinite_setOfPred_prime), card_range]
  · intro q hq
    rw [mem_image] at hq
    obtain ⟨i, -, rfl⟩ := hq
    exact Nat.prime_nth_prime i

/-- for every p ≥ 1, N, k: a multiple n ≥ N of p with n·k ≤ 16·I(n), n ≥ 1 -/
theorem exists_big_I (p N k : ℕ) (hp : 0 < p) : ∃ n, N ≤ n ∧ 1 ≤ n ∧ n % p = 0 ∧ n * k ≤ 16 * I84 n := by
  obtain ⟨S, hS, hpr⟩ := exists_primes k
  have hP : 0 < ∏ q ∈ S, q := Finset.prod_pos (fun q hq => (hpr q hq).pos)
  set P := ∏ q ∈ S, q with hPdef
  have h1 : 1 ≤ p * (N + 1) := Nat.mul_pos hp (Nat.succ_pos N)
  have hnP : P ≤ p * (N + 1) * P := by nlinarith
  refine ⟨2 * (p * (N + 1) * P), ?_, ?_, ?_, ?_⟩
  · nlinarith
  · nlinarith
  · have : 2 * (p * (N + 1) * P) = p * (2 * (N + 1) * P) := by ring
    rw [this, Nat.mul_mod_right]
  · rw [← hS]
    apply I_lower
    intro q hq
    have hqd : q ∣ P := Finset.dvd_prod_of_mem _ hq
    refine ⟨hpr q hq, Dvd.dvd.mul_left (Dvd.dvd.mul_left hqd _) _, ?_⟩
    have hqP : q ≤ P := Nat.le_of_dvd hP hqd
    omega

/-- **I(n) is not a quasi-polynomial.** -/
theorem I_not_quasiPoly : ¬ IsQuasiPoly (fun n => (I84 n : ℚ)) := by
  rintro ⟨p, hp, P, N, hP⟩
  set F := P 0 with hFdef
  have hF : ∀ n, N ≤ n → n % p = 0 → (I84 n : ℚ) = F.eval (n : ℚ) := by
    intro n hn hr; have := hP n hn; simp only at this; rw [this, hr]
  by_cases hdeg : F.natDegree ≤ 1
  · -- F = a X + b: contradicts the lower bound
    have hFe := eq_X_add_C_of_natDegree_le_one hdeg
    set a := F.coeff 1
    set b := F.coeff 0
    obtain ⟨n, hN, hn1, hr, hI⟩ := exists_big_I p N (⌈16 * (|a| + |b|)⌉₊ + 1) hp
    have h1 := hF n hN hr
    rw [hFe] at h1
    simp only [eval_add, eval_mul, eval_C, eval_X] at h1
    have hIq : ((n * (⌈16 * (|a| + |b|)⌉₊ + 1) : ℕ) : ℚ) ≤ ((16 * I84 n : ℕ) : ℚ) := by exact_mod_cast hI
    push_cast at hIq
    rw [h1] at hIq
    have hn0 : (0 : ℚ) ≤ n := by positivity
    have hc' := mul_le_mul_of_nonneg_left (Nat.le_ceil (16 * (|a| + |b|))) hn0
    have hn : (1 : ℚ) ≤ n := by exact_mod_cast hn1
    have ha : a * n ≤ |a| * n := mul_le_mul_of_nonneg_right (le_abs_self a) hn0
    have hb : b ≤ |b| * n := le_trans (le_abs_self b) (le_mul_of_one_le_right (abs_nonneg b) hn)
    nlinarith [abs_nonneg a, abs_nonneg b]
  · -- deg F ≥ 2: F² − 15000 (X + 1)³ → ∞ contradicts the upper bound
    push_neg at hdeg
    have hF0 : F ≠ 0 := by rintro h; rw [h] at hdeg; simp at hdeg
    set H : ℚ[X] := C 15000 * (X + C 1) ^ 3 with hHdef
    have hHnat : H.natDegree ≤ 3 := by
      calc H.natDegree ≤ ((X + C (1 : ℚ)) ^ 3).natDegree := natDegree_C_mul_le _ _
        _ ≤ 3 * (X + C (1 : ℚ)).natDegree := natDegree_pow_le
        _ = 3 := by rw [natDegree_X_add_C]
    have hHdeg : H.degree ≤ 3 := degree_le_of_natDegree_le hHnat
    have hF2deg : (F ^ 2).natDegree = 2 * F.natDegree := natDegree_pow F 2
    have hlt : H.degree < (F ^ 2).degree := by
      rw [degree_eq_natDegree (pow_ne_zero 2 hF0), hF2deg]
      exact lt_of_le_of_lt hHdeg (by exact_mod_cast (by omega : 3 < 2 * F.natDegree))
    set G := F ^ 2 - H with hGdef
    have hGdeg : 0 < G.degree := by
      rw [hGdef, degree_sub_eq_left_of_degree_lt hlt, degree_eq_natDegree (pow_ne_zero 2 hF0), hF2deg]
      exact_mod_cast (by omega : 0 < 2 * F.natDegree)
    have hGlc : 0 ≤ G.leadingCoeff := by
      rw [hGdef, leadingCoeff_sub_of_degree_lt hlt, leadingCoeff_pow]
      exact sq_nonneg _
    have hT := tendsto_atTop_of_leadingCoeff_nonneg G hGdeg hGlc
    obtain ⟨X0, hX0⟩ := Filter.eventually_atTop.1 (hT.eventually_gt_atTop 0)
    have hj : N ≤ p * (N + ⌈X0⌉₊ + 1) := by nlinarith
    have hj2 : ⌈X0⌉₊ ≤ p * (N + ⌈X0⌉₊ + 1) := by nlinarith
    have hjr : p * (N + ⌈X0⌉₊ + 1) % p = 0 := Nat.mul_mod_right _ _
    generalize p * (N + ⌈X0⌉₊ + 1) = m at hj hj2 hjr
    have hx : X0 ≤ (m : ℚ) := le_trans (Nat.le_ceil X0) (by exact_mod_cast hj2)
    have hpos := hX0 _ hx
    have h1 := hF m hj hjr
    have hupQ : ((I84 m : ℚ)) ^ 2 ≤ 15000 * ((m : ℚ) + 1) ^ 3 := by exact_mod_cast I_sq_le m
    rw [h1] at hupQ
    rw [hGdef, hHdef] at hpos
    simp only [eval_sub, eval_pow, eval_mul, eval_C, eval_add, eval_X] at hpos
    linarith

/-- **dist_J84 is not a quasi-polynomial.** -/
theorem distJ84_not_quasiPoly : ¬ IsQuasiPoly (fun n => (distJ84 n : ℚ)) := by
  rintro ⟨p, hp, P, N, hP⟩
  apply I_not_quasiPoly
  refine ⟨2 * p, by omega, fun r => C (1 / 2 : ℚ) * (C 9 * X ^ 2 + C 38 * X + C 24 + C ((r % 2 : ℕ) : ℚ)) - P (r % p),
    N, fun n hn => ?_⟩
  have h1 : n % (2 * p) % p = n % p := Nat.mod_mod_of_dvd n (Dvd.intro_left 2 rfl)
  have h2 : n % (2 * p) % 2 = n % 2 := Nat.mod_mod_of_dvd n (Dvd.intro p rfl)
  simp only [h1, h2, eval_sub, eval_mul, eval_C, eval_add, eval_pow, eval_X]
  rw [← hP n hn]
  have := two_distJ84_add_inter n
  have hq : (2 * ((distJ84 n : ℚ) + (I84 n : ℚ))) = 9 * (n : ℚ) ^ 2 + 38 * n + 24 + ((n % 2 : ℕ) : ℚ) := by
    have : ((2 * (distJ84 n + I84 n) : ℕ) : ℚ) = ((9 * n ^ 2 + 38 * n + 24 + n % 2 : ℕ) : ℚ) := by
      rw [I84]; exact_mod_cast this
    push_cast at this ⊢; linarith
  linarith

end DeltaDist
