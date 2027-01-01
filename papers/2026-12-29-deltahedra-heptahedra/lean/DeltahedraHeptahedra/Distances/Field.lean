/-
README 4.2, the field step: equal squared distances ⇔ equal integer invariant vectors, by the linear independence over ℚ
of each basis, and the distance counts restated as counts of real squared distances (the squared distance 9|X − O|² is
c times the basis combination of the vector, one non-zero real constant c per solid; distinct squared distances are
distinct distances).
* {1, √5} (J13), {1, √6} (J51: only the 1- and √6-coordinates are non-zero) and {1, √2}: `int_indep_irrational`;
  the full basis {1, √2, √3, √6} of J51: `indep_J51_basis`.
* {1, g, g², g³}, g = 2^(1/4) (J17): `indep_J17_basis`.
* {1, q, q²}, q a real root of 2x³ + 11x² + 4x − 1 (J84): the cubic has no rational root (`no_rat_root`), hence
  `indep_J84_basis`; such a positive q exists (`exists_q`).
* J12: the form is rational (README 2), so its real count is the integer count for any c ≠ 0.
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).
The Gram reduction itself (coordinates → the vectors of Terms.lean) is README Section 2 and the study's field.py.
-/
import DeltahedraHeptahedra.Distances.Orbits
import DeltahedraHeptahedra.Distances.J51Full
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

/-! ### Linear independence -/

/-- {1, x} is linearly independent over ℤ (so over ℚ) for x irrational -/
theorem int_indep_irrational {x : ℝ} (hx : Irrational x) {a b : ℤ} (h : (a : ℝ) + b * x = 0) : a = 0 ∧ b = 0 := by
  by_cases hb : b = 0
  · subst hb; simp only [Int.cast_zero, zero_mul, add_zero, Int.cast_eq_zero] at h; exact ⟨h, rfl⟩
  · exfalso
    have hi : Irrational (x * b + a) := (hx.mul_intCast hb).add_intCast a
    exact hi.ne_zero (by linarith)

theorem int_pair_eq {x : ℝ} (hx : Irrational x) {a b a' b' : ℤ} :
    (a : ℝ) + b * x = a' + b' * x ↔ a = a' ∧ b = b' := by
  constructor
  · intro h
    have := int_indep_irrational hx (a := a - a') (b := b - b') (by push_cast; linarith)
    omega
  · rintro ⟨rfl, rfl⟩; rfl

theorem irr_sqrt2 : Irrational (√2) := irrational_sqrt_two
theorem irr_sqrt3 : Irrational (√3) := by simpa using Nat.prime_three.irrational_sqrt
theorem irr_sqrt5 : Irrational (√5) := by simpa using Nat.prime_five.irrational_sqrt
theorem irr_sqrt6 : Irrational (√6) := by
  have : ¬ IsSquare (6 : ℕ) := by
    rintro ⟨r, hr⟩
    have : r ≤ 3 := by nlinarith
    interval_cases r <;> omega
  simpa using irrational_sqrt_natCast_iff.2 this

/-- a² = d c² in ℤ with √d irrational forces a = c = 0 -/
theorem sq_eq_mul_sq {d : ℕ} (hd : Irrational (√(d : ℝ))) {a c : ℤ} (h : a ^ 2 = d * c ^ 2) : a = 0 ∧ c = 0 := by
  by_cases hc : c = 0
  · subst hc; simp at h; exact ⟨h, rfl⟩
  · exfalso
    have hcR : (c : ℝ) ≠ 0 := by exact_mod_cast hc
    have hsq : (d : ℝ) = (|(a : ℝ)| / |(c : ℝ)|) ^ 2 := by
      rw [div_pow, sq_abs, sq_abs, eq_div_iff (pow_ne_zero 2 hcR)]
      exact_mod_cast h.symm
    have hs : √(d : ℝ) = ((|(a : ℚ)| / |(c : ℚ)| : ℚ) : ℝ) := by
      rw [hsq, Real.sqrt_sq (by positivity)]; push_cast; rfl
    exact hd.ne_rat _ hs

/-- **{1, √2, √3, √6} is linearly independent over ℤ (J51's field basis).** -/
theorem indep_J51_basis {a b c d : ℤ} (h : (a : ℝ) + b * √2 + c * √3 + d * √6 = 0) :
    a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 := by
  have h6 : √6 = √2 * √3 := by rw [← Real.sqrt_mul (by norm_num)]; norm_num
  have s2 : √2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have s3 : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  -- a + b√2 = −√3 (c + d√2); square
  have e : ((a : ℝ) + b * √2) ^ 2 = 3 * ((c : ℝ) + d * √2) ^ 2 := by
    have : (a : ℝ) + b * √2 = -(√3 * (c + d * √2)) := by rw [h6] at h; linear_combination h
    rw [this, neg_sq, mul_pow, s3]
  have e' : ((a ^ 2 + 2 * b ^ 2 - 3 * c ^ 2 - 6 * d ^ 2 : ℤ) : ℝ) + ((2 * a * b - 6 * c * d : ℤ) : ℝ) * √2 = 0 := by
    push_cast; linear_combination e - ((b : ℝ) ^ 2 - 3 * (d : ℝ) ^ 2) * s2
  obtain ⟨E1, E2⟩ := int_indep_irrational irr_sqrt2 e'
  -- (a² − 2b²)² = 9 (c² − 2d²)²
  have E3 : (a ^ 2 - 2 * b ^ 2 - 3 * (c ^ 2 - 2 * d ^ 2)) * (a ^ 2 - 2 * b ^ 2 + 3 * (c ^ 2 - 2 * d ^ 2)) = 0 := by
    linear_combination (a ^ 2 + 2 * b ^ 2 + 3 * c ^ 2 + 6 * d ^ 2) * E1 - 4 * (a * b + 3 * c * d) * E2
  rcases mul_eq_zero.1 E3 with E | E
  · -- a² = 3c², b² = 3d²
    have ha : a ^ 2 = (3 : ℕ) * c ^ 2 := by push_cast; linarith
    have hb : b ^ 2 = (3 : ℕ) * d ^ 2 := by push_cast; linarith
    have i3 : Irrational (√((3 : ℕ) : ℝ)) := by simpa using irr_sqrt3
    obtain ⟨rfl, rfl⟩ := sq_eq_mul_sq i3 ha
    obtain ⟨rfl, rfl⟩ := sq_eq_mul_sq i3 hb
    exact ⟨rfl, rfl, rfl, rfl⟩
  · -- a² = 6d², (2b)² = 6c²
    have ha : a ^ 2 = (6 : ℕ) * d ^ 2 := by push_cast; linarith
    have hb : (2 * b) ^ 2 = (6 : ℕ) * c ^ 2 := by push_cast; linarith
    have i6 : Irrational (√((6 : ℕ) : ℝ)) := by simpa using irr_sqrt6
    obtain ⟨rfl, rfl⟩ := sq_eq_mul_sq i6 ha
    obtain ⟨hb0, rfl⟩ := sq_eq_mul_sq i6 hb
    exact ⟨rfl, by omega, rfl, rfl⟩

/-- g = 2^(1/4) = √√2 -/
noncomputable def g4 : ℝ := √(√2)

theorem g4_sq : g4 ^ 2 = √2 := Real.sq_sqrt (Real.sqrt_nonneg 2)

/-- **{1, g, g², g³}, g⁴ = 2, is linearly independent over ℤ (J17's field basis).** -/
theorem indep_J17_basis {a b c d : ℤ} (h : (a : ℝ) + b * g4 + c * g4 ^ 2 + d * g4 ^ 3 = 0) :
    a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 := by
  have s2 : √2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  -- (a + c√2) = −g (b + d√2); square: (a + c√2)² = √2 (b + d√2)²
  have e : ((a : ℝ) + c * √2) ^ 2 = √2 * ((b : ℝ) + d * √2) ^ 2 := by
    have h1 : (a : ℝ) + c * √2 = -(g4 * (b + d * √2)) := by
      rw [← g4_sq]; linear_combination h
    rw [h1, neg_sq, mul_pow, g4_sq]
  have e' : ((a ^ 2 + 2 * c ^ 2 - 4 * b * d : ℤ) : ℝ) + ((2 * a * c - b ^ 2 - 2 * d ^ 2 : ℤ) : ℝ) * √2 = 0 := by
    push_cast; linear_combination e + ((d : ℝ) ^ 2 * √2 - (c : ℝ) ^ 2 + 2 * b * d) * s2
  obtain ⟨E1, E2⟩ := int_indep_irrational irr_sqrt2 e'
  -- (a² − 2c²)² + 2 (b² − 2d²)² = 0
  have E3 : (a ^ 2 - 2 * c ^ 2) ^ 2 + 2 * (b ^ 2 - 2 * d ^ 2) ^ 2 = 0 := by
    linear_combination (a ^ 2 + 2 * c ^ 2 + 4 * b * d) * E1 - 2 * (b ^ 2 + 2 * d ^ 2 + 2 * a * c) * E2
  have F1 : a ^ 2 = (2 : ℕ) * c ^ 2 := by push_cast; nlinarith [sq_nonneg (a ^ 2 - 2 * c ^ 2), sq_nonneg (b ^ 2 - 2 * d ^ 2)]
  have F2 : b ^ 2 = (2 : ℕ) * d ^ 2 := by push_cast; nlinarith [sq_nonneg (a ^ 2 - 2 * c ^ 2), sq_nonneg (b ^ 2 - 2 * d ^ 2)]
  have i2 : Irrational (√((2 : ℕ) : ℝ)) := by simpa using irr_sqrt2
  obtain ⟨rfl, rfl⟩ := sq_eq_mul_sq i2 F1
  obtain ⟨rfl, rfl⟩ := sq_eq_mul_sq i2 F2
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- **The J84 cubic 2x³ + 11x² + 4x − 1 has no rational root** (so it is irreducible over ℚ). -/
theorem no_rat_root (x : ℚ) : 2 * x ^ 3 + 11 * x ^ 2 + 4 * x - 1 ≠ 0 := by
  intro h
  set y : ℚ := 2 * x with hyx
  have hy : y ^ 3 + 11 * y ^ 2 + 8 * y - 4 = 0 := by rw [hyx]; linear_combination 4 * h
  have hD0 : (y.den : ℚ) ≠ 0 := by exact_mod_cast y.den_nz
  have hN : (y.num : ℚ) = y * y.den := by
    have := Rat.num_div_den y
    rw [div_eq_iff hD0] at this; linarith
  have key : (y.num : ℚ) ^ 3 + 11 * y.num ^ 2 * y.den + 8 * y.num * y.den ^ 2 - 4 * y.den ^ 3 = 0 := by
    rw [hN]; linear_combination (y.den : ℚ) ^ 3 * hy
  have keyZ : y.num ^ 3 + 11 * y.num ^ 2 * y.den + 8 * y.num * y.den ^ 2 - 4 * y.den ^ 3 = 0 := by
    exact_mod_cast key
  have hdvd : (y.den : ℤ) ∣ y.num ^ 3 :=
    ⟨-(11 * y.num ^ 2 + 8 * y.num * y.den - 4 * y.den ^ 2), by linear_combination keyZ⟩
  have hdvd' : y.den ∣ y.num.natAbs ^ 3 := by
    have := Int.natAbs_dvd_natAbs.2 hdvd
    simpa [Int.natAbs_pow] using this
  have hcop : Nat.Coprime y.den (y.num.natAbs ^ 3) := (Nat.Coprime.pow_left 3 y.reduced).symm
  have hD1 : y.den = 1 := Nat.Coprime.eq_one_of_dvd hcop hdvd'
  rw [hD1] at keyZ
  push_cast at keyZ
  have h4 : y.num.natAbs ∣ 4 := by
    have : y.num ∣ 4 := ⟨y.num ^ 2 + 11 * y.num + 8, by linear_combination -keyZ⟩
    simpa using Int.natAbs_dvd_natAbs.2 this
  have hle : y.num.natAbs ≤ 4 := Nat.le_of_dvd (by norm_num) h4
  have hb : -4 ≤ y.num ∧ y.num ≤ 4 := by omega
  obtain ⟨hb1, hb2⟩ := hb
  generalize y.num = m at keyZ hb1 hb2
  interval_cases m <;> norm_num at keyZ

/-- **{1, q, q²} is linearly independent over ℤ for q a real root of 2x³ + 11x² + 4x − 1 (J84).** -/
theorem indep_J84_basis {q : ℝ} (hq : 2 * q ^ 3 + 11 * q ^ 2 + 4 * q - 1 = 0) {a b c : ℤ}
    (h : (a : ℝ) + b * q + c * q ^ 2 = 0) : a = 0 ∧ b = 0 ∧ c = 0 := by
  have notRat : ∀ r : ℚ, (r : ℝ) ≠ q := by
    intro r hr
    apply no_rat_root r
    have : ((2 * r ^ 3 + 11 * r ^ 2 + 4 * r - 1 : ℚ) : ℝ) = 0 := by push_cast; rw [hr]; exact hq
    exact_mod_cast this
  by_cases hc : c = 0
  · subst hc
    simp only [Int.cast_zero, zero_mul, add_zero] at h
    by_cases hb : b = 0
    · subst hb; simp at h; exact ⟨h, rfl, rfl⟩
    · exfalso
      apply notRat ((-a / b : ℚ))
      have hbR : (b : ℝ) ≠ 0 := by exact_mod_cast hb
      push_cast; field_simp; linarith
  · exfalso
    set α : ℤ := 2 * b ^ 2 - 2 * a * c - 11 * b * c + 4 * c ^ 2 with hα
    set β : ℤ := 2 * a * b - 11 * a * c - c ^ 2 with hβ
    have lin : (α : ℝ) * q + β = 0 := by
      rw [hα, hβ]; push_cast
      linear_combination (c : ℝ) ^ 2 * hq - (2 * c * q + 11 * c - 2 * b) * h
    by_cases hα0 : α = 0
    · have hβ0 : β = 0 := by
        rw [hα0] at lin; simp at lin; exact_mod_cast lin
      -- the rational root x0 = (2b − 11c)/(2c)
      have hcQ : (c : ℚ) ≠ 0 := by exact_mod_cast hc
      have hαQ : (2 * b ^ 2 - 2 * a * c - 11 * b * c + 4 * c ^ 2 : ℚ) = 0 := by
        have : ((α : ℤ) : ℚ) = 0 := by rw [hα0]; simp
        rw [hα] at this; push_cast at this; exact this
      have hβQ : (2 * a * b - 11 * a * c - c ^ 2 : ℚ) = 0 := by
        have : ((β : ℤ) : ℚ) = 0 := by rw [hβ0]; simp
        rw [hβ] at this; push_cast at this; exact this
      set x0 : ℚ := (2 * b - 11 * c) / (2 * c) with hx0def
      have hx0 : 2 * (c : ℚ) * x0 + 11 * c - 2 * b = 0 := by rw [hx0def]; field_simp; ring
      apply no_rat_root x0
      have hc2 : (c : ℚ) ^ 2 ≠ 0 := pow_ne_zero 2 hcQ
      apply mul_left_cancel₀ hc2
      rw [mul_zero]
      linear_combination x0 * hαQ + hβQ + ((c : ℚ) * x0 ^ 2 + b * x0 + a) * hx0
    · apply notRat ((-β / α : ℚ))
      have hαR : (α : ℝ) ≠ 0 := by exact_mod_cast hα0
      push_cast; field_simp; linarith

/-- a positive real root of the J84 cubic exists (the q of the snub disphenoid's coordinates) -/
theorem exists_q : ∃ q : ℝ, 0 < q ∧ 2 * q ^ 3 + 11 * q ^ 2 + 4 * q - 1 = 0 := by
  set f : ℝ → ℝ := fun x => 2 * x ^ 3 + 11 * x ^ 2 + 4 * x - 1 with hf
  have hc : ContinuousOn f (Set.Icc 0 1) := by rw [hf]; fun_prop
  have h0 : (0 : ℝ) ∈ Set.Icc (f 0) (f 1) := by rw [hf]; norm_num
  obtain ⟨q, ⟨hq0, -⟩, hq⟩ := intermediate_value_Icc zero_le_one hc h0
  rw [hf] at hq; simp only at hq
  refine ⟨q, lt_of_le_of_ne hq0 ?_, hq⟩
  rintro rfl; norm_num at hq

/-! ### The real counts -/

theorem card_image_comp {α β γ : Type*} [DecidableEq β] [DecidableEq γ] (S : Finset α) (v : α → β) (φ : β → γ)
    (hφ : Function.Injective φ) : (S.image (fun u => φ (v u))).card = (S.image v).card := by
  show (S.image (φ ∘ v)).card = _
  rw [← image_image, card_image_of_injective _ hφ]

theorem card_union_image_comp {α β γ : Type*} [DecidableEq β] [DecidableEq γ] (S : Finset α) (v w : α → β)
    (φ : β → γ) (hφ : Function.Injective φ) :
    (S.image (fun u => φ (v u)) ∪ S.image (fun u => φ (w u))).card = (S.image v ∪ S.image w).card := by
  show (S.image (φ ∘ v) ∪ S.image (φ ∘ w)).card = _
  rw [← image_image, ← image_image, ← image_union, card_image_of_injective _ hφ]

/-- the value of an integer vector in the basis 1, x -/
noncomputable def ev2 (x : ℝ) (v : ℤ × ℤ) : ℝ := v.1 + v.2 * x
/-- the value in the basis 1, x, x² -/
noncomputable def ev3 (x : ℝ) (v : ℤ × ℤ × ℤ) : ℝ := v.1 + v.2.1 * x + v.2.2 * x ^ 2

theorem ev2_inj {x c : ℝ} (hx : Irrational x) (hc : c ≠ 0) : Function.Injective (fun v => c * ev2 x v) := by
  rintro ⟨a, b⟩ ⟨a', b'⟩ h
  have h' := mul_left_cancel₀ hc h
  simp only [ev2] at h'
  obtain ⟨rfl, rfl⟩ := (int_pair_eq hx).1 h'
  rfl

theorem ev3_inj {x c : ℝ} (hx : ∀ a b c : ℤ, (a : ℝ) + b * x + c * x ^ 2 = 0 → a = 0 ∧ b = 0 ∧ c = 0)
    (hc : c ≠ 0) : Function.Injective (fun v => c * ev3 x v) := by
  rintro ⟨a, b, d⟩ ⟨a', b', d'⟩ h
  have h' := mul_left_cancel₀ hc h
  simp only [ev3] at h'
  have := hx (a - a') (b - b') (d - d') (by push_cast; linarith)
  simp only [Prod.mk.injEq]; omega

/-- J12: squared distances c · (2u1² + u2² − u2u3 + u3²) -/
noncomputable def rdistJ12 (c : ℝ) (n : ℕ) : ℕ := ((shellCorners n).image (fun u => c * (vJ12 u : ℝ))).card
/-- J13: squared distances c (A + B√5) -/
noncomputable def rdistJ13 (c : ℝ) (n : ℕ) : ℕ := ((shellCorners n).image (fun u => c * ev2 √5 (vJ13 u))).card
/-- J51: squared distances c (a + b√6) over both cone classes -/
noncomputable def rdistJ51 (c : ℝ) (n : ℕ) : ℕ :=
  ((shellCorners n).image (fun u => c * ev2 √6 (vJ51a u)) ∪ (shellCorners n).image (fun u => c * ev2 √6 (vJ51b u))).card
/-- J17: squared distances c (a + b g + c' g²) over both cone classes -/
noncomputable def rdistJ17 (c : ℝ) (n : ℕ) : ℕ :=
  ((shellCorners n).image (fun u => c * ev3 g4 (vJ17a u)) ∪ (shellCorners n).image (fun u => c * ev3 g4 (vJ17b u))).card
/-- J84: squared distances c (a + b q + c' q²) over both cone classes -/
noncomputable def rdistJ84 (c q : ℝ) (n : ℕ) : ℕ :=
  ((shellCorners n).image (fun u => c * ev3 q (vJ84a u)) ∪ (shellCorners n).image (fun u => c * ev3 q (vJ84b u))).card

theorem rdistJ12_eq {c : ℝ} (hc : c ≠ 0) (n : ℕ) : rdistJ12 c n = distJ12 n := by
  apply card_image_comp (shellCorners n) vJ12 (fun z : ℤ => c * (z : ℝ))
  intro z z' h; exact_mod_cast mul_left_cancel₀ hc h

theorem rdistJ13_eq {c : ℝ} (hc : c ≠ 0) (n : ℕ) : rdistJ13 c n = distJ13 n :=
  card_image_comp _ _ _ (ev2_inj irr_sqrt5 hc)

theorem rdistJ51_eq {c : ℝ} (hc : c ≠ 0) (n : ℕ) : rdistJ51 c n = distJ51 n :=
  card_union_image_comp _ _ _ _ (ev2_inj irr_sqrt6 hc)

theorem g4_indep (a b d : ℤ) (h : (a : ℝ) + b * g4 + d * g4 ^ 2 = 0) : a = 0 ∧ b = 0 ∧ d = 0 := by
  obtain ⟨h1, h2, h3, -⟩ := indep_J17_basis (a := a) (b := b) (c := d) (d := 0) (by simpa using h)
  exact ⟨h1, h2, h3⟩

theorem rdistJ17_eq {c : ℝ} (hc : c ≠ 0) (n : ℕ) : rdistJ17 c n = distJ17 n :=
  card_union_image_comp _ _ _ _ (ev3_inj g4_indep hc)

theorem rdistJ84_eq {c q : ℝ} (hc : c ≠ 0) (hq : 2 * q ^ 3 + 11 * q ^ 2 + 4 * q - 1 = 0) (n : ℕ) :
    rdistJ84 c q n = distJ84 n :=
  card_union_image_comp _ _ _ _ (ev3_inj (fun a b d h => indep_J84_basis hq h) hc)

/-! ### The proved formulas, as counts of real squared distances -/

/-- **J17: dist(n) = N(n) + A(n), A(n) = (9n² + 26n + 12 + [n odd])/4.** -/
theorem real_J17 {c : ℝ} (hc : c ≠ 0) (n : ℕ) :
    4 * rdistJ17 c n = 4 * Npairs n + (9 * n ^ 2 + 26 * n + 12 + n % 2) := by
  rw [rdistJ17_eq hc, four_distJ17]

/-- **J51: dist = dist_J17 for n ≢ 2 (mod 3).** -/
theorem real_J51_eq {c c' : ℝ} (hc : c ≠ 0) (hc' : c' ≠ 0) {n : ℕ} (hn : n % 3 ≠ 2) : rdistJ51 c n = rdistJ17 c' n := by
  rw [rdistJ51_eq hc, rdistJ17_eq hc', distJ51_eq_distJ17 hn]

/-- **J51: dist < dist_J17 for n ≡ 2 (mod 3), n ≥ 5.** -/
theorem real_J51_lt {c c' : ℝ} (hc : c ≠ 0) (hc' : c' ≠ 0) {n : ℕ} (hn : n % 3 = 2) (h5 : 5 ≤ n) :
    rdistJ51 c n < rdistJ17 c' n := by
  rw [rdistJ51_eq hc, rdistJ17_eq hc']; exact distJ51_lt_distJ17 hn h5

/-- **J84: 2·(dist(n) + I(n)) = 9n² + 38n + 24 + [n odd], i.e. dist = 2M − I.** -/
theorem real_J84 {c q : ℝ} (hc : c ≠ 0) (hq : 2 * q ^ 3 + 11 * q ^ 2 + 4 * q - 1 = 0) (n : ℕ) :
    2 * (rdistJ84 c q n + (K84 n ∩ K84' n).card) = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [rdistJ84_eq hc hq, two_distJ84_add_inter]

end DeltaDist
