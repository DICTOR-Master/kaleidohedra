import Mathlib
import DodAngles.ZPhi
import DodAngles.LevelCount

/-!
# Divisors in `ℤ[φ]` and the divisor bound

`D x` is the number of divisors of `x` up to associates, `Nat.card {d : Associates ZPhi // d ∣ Associates.mk x}`.

* `divSet_finite`: for `x ≠ 0` the divisors of `x` up to associates form a finite set;
* `D_le_tau_sq`: `D x ≤ τ(|N x|)²`;
* `D_le_rpow`: for every `ε > 0` there is `C` with `D a ≤ C |N a|^ε` for all `a ≠ 0`;
* `norm_classes_le`: for `m ≠ 0`, the associate classes of the `z` with `|N z| = |m|` are finite in number and at
  most `D m`.

Route: `D (b c) ≤ D b · D c` (every divisor of `b c` is a product of divisors of `b` and `c`); `D (π^k) ≤ k + 1`
for a prime `π`; for a rational prime `p`, either `p` stays prime, or `p ∣ π π̄` with `|N π| = p`, so
`D (p^k) ≤ (k + 1)²`; multiplicativity of `τ` over coprime numbers gives `D m ≤ τ(m)²`; and `x ∣ x x̄ = ±N x`.
The last step uses the divisor bound `τ(m)^k ≤ C m` of `DodAngles.LevelCount`.

With Claude (Anthropic).
-/

open QuadraticAlgebra

namespace DodAngles.ZPhi

/-! ## Norm and units -/

lemma isUnit_of_natAbs_norm {z : ZPhi} (h : (QuadraticAlgebra.norm z).natAbs = 1) : IsUnit z := by
  rcases Int.natAbs_eq_iff.mp h with h1 | h1
  · have h : z * star z = 1 := by rw [mul_star_eq, h1]; simp
    exact ⟨⟨z, star z, h, by rw [mul_comm]; exact h⟩, rfl⟩
  · have h : z * -star z = 1 := by rw [mul_neg, mul_star_eq, h1]; simp
    exact ⟨⟨z, -star z, h, by rw [mul_comm]; exact h⟩, rfl⟩

lemma natAbs_norm_of_isUnit {z : ZPhi} (h : IsUnit z) : (QuadraticAlgebra.norm z).natAbs = 1 :=
  Int.isUnit_iff_natAbs_eq.mp (h.map QuadraticAlgebra.norm)

lemma irreducible_of_norm_prime {z : ZPhi} (h : (QuadraticAlgebra.norm z).natAbs.Prime) : Irreducible z where
  not_isUnit hu := by rw [natAbs_norm_of_isUnit hu] at h; exact Nat.not_prime_one h
  isUnit_or_isUnit {a b} hab := by
    rw [hab, map_mul, Int.natAbs_mul] at h
    rcases Nat.prime_mul_iff.mp h with ⟨_, hb⟩ | ⟨_, ha⟩
    · exact Or.inr (isUnit_of_natAbs_norm hb)
    · exact Or.inl (isUnit_of_natAbs_norm ha)

lemma dvd_natAbs_norm (x : ZPhi) : x ∣ (((QuadraticAlgebra.norm x).natAbs : ℕ) : ZPhi) := by
  have h1 : x ∣ ((QuadraticAlgebra.norm x : ℤ) : ZPhi) := ⟨star x, (mul_star_eq x).symm⟩
  refine h1.trans ?_
  have h2 : (QuadraticAlgebra.norm x : ℤ) ∣ ((QuadraticAlgebra.norm x).natAbs : ℤ) := Int.dvd_natAbs.mpr dvd_rfl
  have := map_dvd (Int.castRingHom ZPhi) h2
  simpa using this

/-! ## Divisor sets -/

/-- The divisors of `x` up to associates. -/
def divSet (x : ZPhi) : Set (Associates ZPhi) := {d | d ∣ Associates.mk x}

/-- **`D x`**: the number of divisors of `x` up to associates. -/
noncomputable def D (x : ZPhi) : ℕ := Nat.card {d : Associates ZPhi // d ∣ Associates.mk x}

lemma D_eq (x : ZPhi) : D x = (divSet x).ncard := by
  rw [D, ← Nat.card_coe_set_eq]; rfl

lemma divSet_mono {x y : ZPhi} (h : x ∣ y) : divSet x ⊆ divSet y :=
  fun _ hd => dvd_trans hd (Associates.mk_dvd_mk.mpr h)

lemma divSet_mul (b c : ZPhi) : divSet (b * c) ⊆ Set.image2 (· * ·) (divSet b) (divSet c) := by
  intro d hd
  obtain ⟨d0, rfl⟩ := Associates.mk_surjective d
  have h : d0 ∣ b * c := Associates.mk_dvd_mk.mp hd
  obtain ⟨d1, d2, h1, h2, rfl⟩ := exists_dvd_and_dvd_of_dvd_mul h
  exact ⟨Associates.mk d1, Associates.mk_dvd_mk.mpr h1, Associates.mk d2, Associates.mk_dvd_mk.mpr h2,
    Associates.mk_mul_mk⟩

/-- Finitely many divisors, at most `B`. -/
def Good (x : ZPhi) (B : ℕ) : Prop := (divSet x).Finite ∧ (divSet x).ncard ≤ B

lemma Good.mono {x y : ZPhi} {B : ℕ} (hg : Good y B) (h : x ∣ y) : Good x B :=
  ⟨hg.1.subset (divSet_mono h), (Set.ncard_le_ncard (divSet_mono h) hg.1).trans hg.2⟩

lemma Good.le {x : ZPhi} {B B' : ℕ} (hg : Good x B) (h : B ≤ B') : Good x B' := ⟨hg.1, hg.2.trans h⟩

lemma Good.mul {b c : ZPhi} {B C : ℕ} (hb : Good b B) (hc : Good c C) : Good (b * c) (B * C) := by
  have himg : Set.image2 (· * ·) (divSet b) (divSet c) =
      (fun p : Associates ZPhi × Associates ZPhi => p.1 * p.2) '' (divSet b ×ˢ divSet c) :=
    (Set.image_prod _).symm
  have hfin : (divSet b ×ˢ divSet c).Finite := hb.1.prod hc.1
  have hf2 : (Set.image2 (· * ·) (divSet b) (divSet c)).Finite := by rw [himg]; exact hfin.image _
  refine ⟨hf2.subset (divSet_mul b c), ?_⟩
  calc (divSet (b * c)).ncard ≤ (Set.image2 (· * ·) (divSet b) (divSet c)).ncard :=
        Set.ncard_le_ncard (divSet_mul b c) hf2
    _ ≤ (divSet b ×ˢ divSet c).ncard := by rw [himg]; exact Set.ncard_image_le hfin
    _ = (divSet b).ncard * (divSet c).ncard := Set.ncard_prod
    _ ≤ B * C := Nat.mul_le_mul hb.2 hc.2

lemma good_one : Good 1 1 := by
  have h : divSet 1 ⊆ {1} := by
    intro d hd
    have : d ∣ 1 := by simpa [divSet] using hd
    exact Set.mem_singleton_iff.mpr (Associates.isUnit_iff_eq_one _ |>.mp (isUnit_of_dvd_one this))
  exact ⟨(Set.finite_singleton _).subset h, (Set.ncard_le_ncard h (Set.finite_singleton _)).trans
    (by rw [Set.ncard_singleton])⟩

lemma good_prime_pow {π : ZPhi} (hπ : Prime π) (k : ℕ) : Good (π ^ k) (k + 1) := by
  classical
  have h : divSet (π ^ k) ⊆ ↑((Finset.range (k + 1)).image (fun i => Associates.mk (π ^ i))) := by
    intro d hd
    obtain ⟨d0, rfl⟩ := Associates.mk_surjective d
    obtain ⟨i, hi, ha⟩ := (dvd_prime_pow hπ k).mp (Associates.mk_dvd_mk.mp hd)
    simp only [Finset.coe_image, Finset.coe_range, Set.mem_image, Set.mem_Iio]
    exact ⟨i, by omega, (Associates.mk_eq_mk_iff_associated.mpr ha).symm⟩
  refine ⟨(Finset.finite_toSet _).subset h, (Set.ncard_le_ncard h (Finset.finite_toSet _)).trans ?_⟩
  rw [Set.ncard_coe_finset]
  exact Finset.card_image_le.trans (by simp)

lemma natAbs_eq_of_mul {p a b : ℕ} (hp : p.Prime) (h : a * b = p ^ 2) (ha : a ≠ 1) (hb : b ≠ 1) : a = p := by
  obtain ⟨i, hi, rfl⟩ := (Nat.dvd_prime_pow hp).mp (Dvd.intro b h)
  interval_cases i
  · simp at ha
  · simp
  · exfalso; apply hb
    have hp0 : 0 < p ^ 2 := pow_pos hp.pos 2
    have : p ^ 2 * b = p ^ 2 * 1 := by rw [h, mul_one]
    exact Nat.eq_of_mul_eq_mul_left hp0 this

/-- A rational prime power: `D (p^k) ≤ (k + 1)²`. -/
lemma good_rat_prime_pow {p : ℕ} (hp : p.Prime) (k : ℕ) : Good ((p : ZPhi) ^ k) ((k + 1) ^ 2) := by
  have hN : QuadraticAlgebra.norm (p : ZPhi) = (p : ℤ) ^ 2 := norm_natCast p
  have hp0 : (p : ZPhi) ≠ 0 := by
    intro h; rw [h, QuadraticAlgebra.norm_zero] at hN
    have : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
    exact this (pow_eq_zero_iff (n := 2) (by norm_num) |>.mp hN.symm)
  have hpu : ¬ IsUnit (p : ZPhi) := by
    intro hu
    have h1 := natAbs_norm_of_isUnit hu
    rw [hN, Int.natAbs_pow, Int.natAbs_natCast] at h1
    have : p ≤ p ^ 2 := Nat.le_self_pow (by norm_num) p
    have := hp.two_le; nlinarith
  obtain ⟨π, hπ, c, hc⟩ := WfDvdMonoid.exists_irreducible_factor hpu hp0
  by_cases hcu : IsUnit c
  · -- `p` is associated to the prime `π`
    have hπp : Prime π := UniqueFactorizationMonoid.irreducible_iff_prime.mp hπ
    have hass : Associated π (p : ZPhi) := by
      obtain ⟨u, rfl⟩ := hcu; exact ⟨u, hc.symm⟩
    refine ((good_prime_pow hπp k).mono (hass.symm.pow_pow.dvd)).le ?_
    nlinarith
  · -- `|N π| = p`, and `p ∣ π π̄`
    have hmul : (QuadraticAlgebra.norm π).natAbs * (QuadraticAlgebra.norm c).natAbs = p ^ 2 := by
      rw [← Int.natAbs_mul, ← map_mul, ← hc, hN, Int.natAbs_pow, Int.natAbs_natCast]
    have hπN : (QuadraticAlgebra.norm π).natAbs = p :=
      natAbs_eq_of_mul hp hmul (fun h => hπ.not_isUnit (isUnit_of_natAbs_norm h))
        (fun h => hcu (isUnit_of_natAbs_norm h))
    have hsN : (QuadraticAlgebra.norm (star π)).natAbs = p := by rw [QuadraticAlgebra.norm_star, hπN]
    have hπp : Prime π := UniqueFactorizationMonoid.irreducible_iff_prime.mp hπ
    have hsp : Prime (star π) := UniqueFactorizationMonoid.irreducible_iff_prime.mp
      (irreducible_of_norm_prime (by rw [hsN]; exact hp))
    have hdvd : (p : ZPhi) ∣ π * star π := by
      rw [mul_star_eq]
      have h2 : (p : ℤ) ∣ QuadraticAlgebra.norm π := Int.natCast_dvd.mpr (by rw [hπN])
      have := map_dvd (Int.castRingHom ZPhi) h2
      simpa using this
    have hdk : (p : ZPhi) ^ k ∣ π ^ k * (star π) ^ k := by rw [← mul_pow]; exact pow_dvd_pow_of_dvd hdvd k
    refine (((good_prime_pow hπp k).mul (good_prime_pow hsp k)).mono hdk).le ?_
    rw [sq]

/-- `D m ≤ τ(m)²` for a positive integer `m`. -/
lemma good_nat (m : ℕ) (hm : 0 < m) : Good (m : ZPhi) (m.divisors.card ^ 2) := by
  induction m using Nat.recOnPosPrimePosCoprime with
  | prime_pow p n hp hn =>
    rw [Nat.cast_pow, Nat.divisors_prime_pow hp, Finset.card_map, Finset.card_range]
    exact good_rat_prime_pow hp n
  | zero => omega
  | one => simpa using good_one
  | coprime a b ha hb hab iha ihb =>
    rw [Nat.cast_mul, Nat.Coprime.card_divisors_mul hab, mul_pow]
    exact (iha (by omega)).mul (ihb (by omega))

lemma natAbs_norm_pos {x : ZPhi} (hx : x ≠ 0) : 0 < (QuadraticAlgebra.norm x).natAbs :=
  Int.natAbs_pos.mpr (fun h => hx (norm_eq_zero_iff.mp h))

lemma good_tau (x : ZPhi) (hx : x ≠ 0) : Good x ((QuadraticAlgebra.norm x).natAbs.divisors.card ^ 2) :=
  (good_nat _ (natAbs_norm_pos hx)).mono (dvd_natAbs_norm x)

/-! ## `τ² ≤ C m^ε` -/

lemma tau_sq {ε : ℝ} (hε : 0 < ε) : ∃ C : ℝ, 0 ≤ C ∧ ∀ m : ℕ, 0 < m →
    ((m.divisors.card : ℕ) : ℝ) ^ 2 ≤ C * (m : ℝ) ^ ε := by
  obtain ⟨k, hk⟩ := exists_nat_gt (2 / ε)
  have hk0 : (0 : ℝ) < k := lt_trans (by positivity) hk
  obtain ⟨C, hC1, hC⟩ := Cnt.divisor_bound k
  refine ⟨(C : ℝ) ^ ε, by positivity, fun m hm => ?_⟩
  have hm' : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have hC' : (1 : ℝ) ≤ C := by exact_mod_cast hC1
  have h1 : ((m.divisors.card : ℕ) : ℝ) ^ k ≤ C * m := by exact_mod_cast hC m hm
  have hT : (0 : ℝ) ≤ (m.divisors.card : ℕ) := Nat.cast_nonneg _
  have hB : (1 : ℝ) ≤ C * m := by nlinarith
  have h3 : ((m.divisors.card : ℕ) : ℝ) ^ 2 = (((m.divisors.card : ℕ) : ℝ) ^ k) ^ (2 / (k : ℝ)) := by
    rw [← Real.rpow_natCast _ k, ← Real.rpow_mul hT, mul_div_cancel₀ _ hk0.ne']
    exact (Real.rpow_ofNat _ 2).symm
  have h4 : 2 / (k : ℝ) ≤ ε := by
    rw [div_le_iff₀ hk0]
    rw [div_lt_iff₀ hε] at hk
    linarith
  rw [h3, ← Real.mul_rpow (by positivity) (by positivity)]
  exact (Real.rpow_le_rpow (by positivity) h1 (by positivity)).trans (Real.rpow_le_rpow_of_exponent_le hB h4)

/-! ## Final statements -/

/-- **Finiteness**: a nonzero element has finitely many divisors up to associates. -/
theorem divSet_finite (x : ZPhi) (hx : x ≠ 0) : {d : Associates ZPhi | d ∣ Associates.mk x}.Finite :=
  (good_tau x hx).1

/-- **Finiteness**, as a `Finite` instance statement for the subtype. -/
theorem finite_divisors (x : ZPhi) (hx : x ≠ 0) : Finite {d : Associates ZPhi // d ∣ Associates.mk x} :=
  (divSet_finite x hx).to_subtype

/-- **`D x ≤ τ(|N x|)²`** for `x ≠ 0`. -/
theorem D_le_tau_sq (x : ZPhi) (hx : x ≠ 0) : D x ≤ (QuadraticAlgebra.norm x).natAbs.divisors.card ^ 2 := by
  rw [D_eq]; exact (good_tau x hx).2

/-- **The divisor bound in `ℤ[φ]`**: for every `ε > 0` there is `C` with `D a ≤ C |N a|^ε` for all `a ≠ 0`. -/
theorem D_le_rpow {ε : ℝ} (hε : 0 < ε) :
    ∃ C : ℝ, ∀ a : ZPhi, a ≠ 0 → (D a : ℝ) ≤ C * |((QuadraticAlgebra.norm a : ℤ) : ℝ)| ^ ε := by
  obtain ⟨C, _, hC⟩ := tau_sq hε
  refine ⟨C, fun a ha => ?_⟩
  have h1 : (D a : ℝ) ≤ (((QuadraticAlgebra.norm a).natAbs.divisors.card : ℕ) : ℝ) ^ 2 := by
    exact_mod_cast D_le_tau_sq a ha
  have h2 : (((QuadraticAlgebra.norm a).natAbs : ℕ) : ℝ) = |((QuadraticAlgebra.norm a : ℤ) : ℝ)| := by
    rw [Nat.cast_natAbs, Int.cast_abs]
  rw [← h2]
  exact h1.trans (hC _ (natAbs_norm_pos ha))

/-- **Elements of a given norm**: for `m ≠ 0`, the associate classes of the `z` with `|N z| = |m|` form a finite
set of at most `D m` elements (each such `z` divides `z z̄ = ±m`). -/
theorem norm_classes_le (m : ℤ) (hm : m ≠ 0) :
    {c : Associates ZPhi | ∃ z : ZPhi, c = Associates.mk z ∧ |QuadraticAlgebra.norm z| = |m|}.Finite ∧
    {c : Associates ZPhi | ∃ z : ZPhi, c = Associates.mk z ∧ |QuadraticAlgebra.norm z| = |m|}.ncard ≤
      D (m : ZPhi) := by
  have hm0 : (m : ZPhi) ≠ 0 := by
    intro h
    have := congrArg QuadraticAlgebra.norm h
    rw [norm_intCast, QuadraticAlgebra.norm_zero] at this
    exact hm (pow_eq_zero_iff (n := 2) (by norm_num) |>.mp this)
  have hsub : {c : Associates ZPhi | ∃ z : ZPhi, c = Associates.mk z ∧ |QuadraticAlgebra.norm z| = |m|} ⊆
      divSet (m : ZPhi) := by
    rintro c ⟨z, rfl, hz⟩
    apply Associates.mk_dvd_mk.mpr
    have h1 : z ∣ ((QuadraticAlgebra.norm z : ℤ) : ZPhi) := ⟨star z, (mul_star_eq z).symm⟩
    refine h1.trans ?_
    have h2 : QuadraticAlgebra.norm z ∣ m := (abs_dvd_abs _ _).mp (by rw [hz])
    exact map_dvd (Int.castRingHom ZPhi) h2
  have hg := good_tau (m : ZPhi) hm0
  refine ⟨hg.1.subset hsub, ?_⟩
  rw [D_eq]
  exact Set.ncard_le_ncard hsub hg.1

end DodAngles.ZPhi
