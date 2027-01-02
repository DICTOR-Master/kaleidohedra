import DodAngles.LemmaB3
import DodAngles.Thm141Eps

/-! **Lemma B, `ε` form**: for every `ε > 0` there is `C` with: the good tuples of size `X ≥ 1` on one relation
`c′U − cW = D` with `|a₁|, |a₂| ≤ X` number at most `C(|D| + 1)X^{5/3+ε}`. From `lemmaB_explicit` with
`A = A₀X`, `T₀ = ⌈X^{2/3}⌉`, the divisor bounds `D(a) ≤ C|N a|^e`, `τ(m) ≤ C m^e` and `log x ≤ x^e/e`. -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra Real

namespace LBData

variable (L : LBData)

/-- `Y^e ≤ K^e X^{ke}` for `0 ≤ Y ≤ K X^k`. -/
lemma rpow_poly {e K Y x : ℝ} (k : ℕ) (he : 0 ≤ e) (hK : 0 ≤ K) (hx : 0 ≤ x) (hY0 : 0 ≤ Y) (hY : Y ≤ K * x ^ k) :
    Y ^ e ≤ K ^ e * x ^ (k * e) := by
  calc Y ^ e ≤ (K * x ^ k) ^ e := Real.rpow_le_rpow hY0 hY he
    _ = K ^ e * (x ^ k) ^ e := Real.mul_rpow hK (pow_nonneg hx _)
    _ = K ^ e * x ^ (k * e) := by rw [← Real.rpow_natCast, ← Real.rpow_mul hx]

/-- The data constant `A₀`. -/
def A0 : ℕ := (|L.E1| + |L.E2| + |L.μ.re| + |L.μ.im| + |L.μ'.re| + |L.μ'.im|).natAbs + 2 * L.ρ + 1

lemma le_A0 : |L.E1| ≤ L.A0 ∧ |L.E2| ≤ L.A0 ∧ |L.μ.re| ≤ L.A0 ∧ |L.μ.im| ≤ L.A0 ∧ |L.μ'.re| ≤ L.A0 ∧
    |L.μ'.im| ≤ L.A0 ∧ 2 * L.ρ ≤ L.A0 ∧ 1 ≤ L.A0 := by
  have h : ((|L.E1| + |L.E2| + |L.μ.re| + |L.μ.im| + |L.μ'.re| + |L.μ'.im|).natAbs : ℤ) =
      |L.E1| + |L.E2| + |L.μ.re| + |L.μ.im| + |L.μ'.re| + |L.μ'.im| := by
    rw [Int.natCast_natAbs, abs_of_nonneg (by positivity)]
  have hA : (L.A0 : ℤ) = |L.E1| + |L.E2| + |L.μ.re| + |L.μ.im| + |L.μ'.re| + |L.μ'.im| + 2 * L.ρ + 1 := by
    simp only [A0]; push_cast; rw [abs_of_nonneg (by positivity)]
  have := abs_nonneg L.E1; have := abs_nonneg L.E2; have := abs_nonneg L.μ.re; have := abs_nonneg L.μ.im
  have := abs_nonneg L.μ'.re; have := abs_nonneg L.μ'.im
  have hρ : (0 : ℤ) ≤ L.ρ := Nat.cast_nonneg _
  refine ⟨by omega, by omega, by omega, by omega, by omega, by omega, ?_, by simp [A0]⟩
  simp only [A0]; omega

lemma one_le_rpow_X {x e : ℝ} (hx : 1 ≤ x) (he : 0 ≤ e) : 1 ≤ x ^ e := Real.one_le_rpow hx he

lemma fin_aux (KD KL KH KT ρr d Y P c : ℝ) (hKD : 0 ≤ KD) (hKL : 0 ≤ KL) (hKH : 0 ≤ KH) (hKT : 0 ≤ KT)
    (hρ0 : 0 ≤ ρr) (hd : 0 ≤ d) (hY1 : 1 ≤ Y) (hP1 : 1 ≤ P)
    (hstep : c ≤ 2 * ((KD * P ^ 20 * (KL * P * 2) + 1) * (2 * Y ^ 2 * (KH * (Y ^ 3 * P)))) +
      4 * (d * (KH * (Y ^ 3 * P))) + Y ^ 3 * ((2 * (ρr * Y) + 1) ^ 2 * (2 * (KT * P ^ 2)))) :
    c ≤ (8 * (2 * KD * KL + 1) * KH + 4 * KH + 2 * (2 * ρr + 1) ^ 2 * KT) * (d + 1) * (Y ^ 5 * P ^ 22) := by
  have hP0 : 0 ≤ P := by linarith
  have hY0 : 0 ≤ Y := by linarith
  have hK2 : 0 ≤ 2 * Y ^ 2 * (KH * (Y ^ 3 * P)) :=
    mul_nonneg (mul_nonneg (by norm_num) (pow_nonneg hY0 2)) (mul_nonneg hKH (mul_nonneg (pow_nonneg hY0 3) hP0))
  have hP21 : (1 : ℝ) ≤ P ^ 21 := one_le_pow₀ hP1
  have hPle : ∀ k : ℕ, k ≤ 22 → P ^ k ≤ P ^ 22 := fun k hk => pow_le_pow_right₀ hP1 hk
  have hYle : ∀ k : ℕ, k ≤ 5 → Y ^ k ≤ Y ^ 5 := fun k hk => pow_le_pow_right₀ hY1 hk
  -- d ≥ 0 is a hypothesis
  have hY5P' : 0 ≤ Y ^ 5 * P ^ 22 := mul_nonneg (pow_nonneg (by linarith) _) (pow_nonneg (by linarith) _)
  have e1 : 2 * ((KD * P ^ 20 * (KL * P * 2) + 1) * (2 * Y ^ 2 * (KH * (Y ^ 3 * P)))) ≤
      8 * (2 * KD * KL + 1) * KH * (Y ^ 5 * P ^ 22) := by
    have h1 : KD * P ^ 20 * (KL * P * 2) + 1 ≤ (2 * KD * KL + 1) * P ^ 21 := by
      have : KD * P ^ 20 * (KL * P * 2) = 2 * KD * KL * P ^ 21 := by ring
      rw [this, add_mul, one_mul]; linarith
    calc _ ≤ 2 * ((2 * KD * KL + 1) * P ^ 21 * (2 * Y ^ 2 * (KH * (Y ^ 3 * P)))) := by
          have := mul_le_mul h1 (le_refl (2 * Y ^ 2 * (KH * (Y ^ 3 * P)))) hK2
            (mul_nonneg (by nlinarith [mul_nonneg hKD hKL]) (pow_nonneg hP0 21))
          linarith
      _ = 4 * (2 * KD * KL + 1) * KH * (Y ^ 5 * P ^ 22) := by ring
      _ ≤ _ := by
          have h0 : 0 ≤ (2 * KD * KL + 1) * KH * (Y ^ 5 * P ^ 22) :=
            mul_nonneg (mul_nonneg (by nlinarith [mul_nonneg hKD hKL]) hKH) hY5P'
          linarith
  have e2 : 4 * (d * (KH * (Y ^ 3 * P))) ≤ 4 * KH * d * (Y ^ 5 * P ^ 22) := by
    have : Y ^ 3 * P ≤ Y ^ 5 * P ^ 22 := by
      have := hYle 3 (by norm_num); have := hPle 1 (by norm_num)
      rw [pow_one] at this
      exact mul_le_mul (by assumption) this (by linarith) (by positivity)
    calc _ = 4 * KH * d * (Y ^ 3 * P) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left this (mul_nonneg (by linarith) hd)
  have hc3' : 0 ≤ 2 * (2 * ρr + 1) ^ 2 * KT := mul_nonneg (by positivity) hKT
  have e3 : Y ^ 3 * ((2 * (ρr * Y) + 1) ^ 2 * (2 * (KT * P ^ 2))) ≤ 2 * (2 * ρr + 1) ^ 2 * KT * (Y ^ 5 * P ^ 22) := by
    have h1 : 2 * (ρr * Y) + 1 ≤ (2 * ρr + 1) * Y := by nlinarith
    have h2 : (2 * (ρr * Y) + 1) ^ 2 ≤ (2 * ρr + 1) ^ 2 * Y ^ 2 := by
      rw [← mul_pow]; exact pow_le_pow_left₀ (by positivity) h1 2
    have h3 : P ^ 2 ≤ P ^ 22 := hPle 2 (by norm_num)
    calc _ ≤ Y ^ 3 * ((2 * ρr + 1) ^ 2 * Y ^ 2 * (2 * (KT * P ^ 2))) := by
          apply mul_le_mul_of_nonneg_left _ (pow_nonneg (by linarith) _)
          exact mul_le_mul_of_nonneg_right h2 (by nlinarith [pow_nonneg (by linarith : (0 : ℝ) ≤ P) 2])
      _ = 2 * (2 * ρr + 1) ^ 2 * KT * (Y ^ 5 * P ^ 2) := by ring
      _ ≤ _ := by
          apply mul_le_mul_of_nonneg_left _ hc3'
          exact mul_le_mul_of_nonneg_left h3 (pow_nonneg (by linarith) _)
  have hc1 : 0 ≤ 8 * (2 * KD * KL + 1) * KH := mul_nonneg (by nlinarith [mul_nonneg hKD hKL]) hKH
  have hc3 : 0 ≤ 2 * (2 * ρr + 1) ^ 2 * KT := mul_nonneg (by positivity) hKT
  have f1 := mul_nonneg (mul_nonneg hc1 hd) hY5P'
  have f2 := mul_nonneg (mul_nonneg (by linarith : (0 : ℝ) ≤ 4 * KH) (le_refl (0 : ℝ) |>.trans (le_refl 0))) hY5P'
  have f3 := mul_nonneg (mul_nonneg hc3 hd) hY5P'
  have f4 := mul_nonneg (by linarith : (0 : ℝ) ≤ 4 * KH) hY5P'
  have hexp : (8 * (2 * KD * KL + 1) * KH + 4 * KH + 2 * (2 * ρr + 1) ^ 2 * KT) * (d + 1) * (Y ^ 5 * P ^ 22) =
      8 * (2 * KD * KL + 1) * KH * (Y ^ 5 * P ^ 22) + 4 * KH * d * (Y ^ 5 * P ^ 22) +
        2 * (2 * ρr + 1) ^ 2 * KT * (Y ^ 5 * P ^ 22) +
      (8 * (2 * KD * KL + 1) * KH * d * (Y ^ 5 * P ^ 22) + 4 * KH * (Y ^ 5 * P ^ 22) +
        2 * (2 * ρr + 1) ^ 2 * KT * d * (Y ^ 5 * P ^ 22)) := by ring
  rw [hexp]
  linarith


/-- **Lemma B, `ε` form.** -/
theorem lemmaB_eps (h : L.Ok) (hE : L.E1 ≠ 0 ∨ L.E2 ≠ 0) {ε : ℝ} (hε : 0 < ε) :
    ∃ C : ℝ, ∀ X : ℕ, 1 ≤ X → ∀ a1 a2 D : ℤ, a1 ≠ 0 → a2 ≠ 0 → |a1| ≤ X → |a2| ≤ X →
      ∀ T : Finset Tup, (∀ t ∈ T, L.Good a1 a2 D X t) →
        (T.card : ℝ) ≤ C * (|(D : ℝ)| + 1) * (X : ℝ) ^ ((5 : ℝ) / 3 + ε) := by
  set e := ε / 22 with he_def
  have he : 0 < e := by positivity
  obtain ⟨Cd, hCd⟩ := ZPhi.D_le_rpow he
  obtain ⟨Ct, hCt0, hCt⟩ := tau_le_rpow he
  set Cd' := max Cd 0
  obtain ⟨hA1, hA2, hA3, hA4, hA5, hA6, hA7, hA8⟩ := L.le_A0
  obtain ⟨a0, ha0d⟩ : ∃ a0 : ℝ, a0 = (L.A0 : ℝ) := ⟨_, rfl⟩
  have ha0 : 1 ≤ a0 := by rw [ha0d]; exact_mod_cast hA8
  obtain ⟨ρr, hρd⟩ : ∃ ρr : ℝ, ρr = (L.ρ : ℝ) := ⟨_, rfl⟩
  have hρ0 : 0 ≤ ρr := by rw [hρd]; exact Nat.cast_nonneg _
  have hρa : ρr ≤ a0 := by
    have : L.ρ ≤ L.A0 := by omega
    rw [hρd, ha0d]; exact_mod_cast this
  have hlφ : 0 < Real.log goldenRatio := Real.log_pos one_lt_goldenRatio
  set KD := Cd' * (11664 * a0 ^ 12) ^ e + 1
  set KL := Real.log (324 * a0 ^ 6) / Real.log goldenRatio + 1 + 10 / (e * Real.log goldenRatio)
  set KH := 2 * (1 + 1 / e)
  set KT := Ct * (3 * a0 ^ 2) ^ e + 1
  have hKD : 0 ≤ KD := by positivity
  have hlog324 : 0 ≤ Real.log (324 * a0 ^ 6) := Real.log_nonneg (by nlinarith [pow_le_pow_left₀ zero_le_one ha0 6])
  have hKL : 0 ≤ KL := by positivity
  have hKH : 0 ≤ KH := by positivity
  have hKT : 0 ≤ KT := by positivity
  refine ⟨8 * (2 * KD * KL + 1) * KH + 4 * KH + 2 * (2 * ρr + 1) ^ 2 * KT,
    fun X hX a1 a2 D ha1 ha2 hb1 hb2 T hT => ?_⟩
  have hXr : (1 : ℝ) ≤ X := by exact_mod_cast hX
  have hX0 : (0 : ℝ) ≤ X := by linarith
  have hXe : ∀ k : ℝ, 0 ≤ k → (1 : ℝ) ≤ (X : ℝ) ^ k := fun k hk => Real.one_le_rpow hXr hk
  set A := L.A0 * X
  set T0 := ⌈(X : ℝ) ^ ((2 : ℝ) / 3)⌉₊
  have hT0 : 1 ≤ T0 := Nat.one_le_iff_ne_zero.mpr (by
    rw [Ne, Nat.ceil_eq_zero, not_le]; exact Real.rpow_pos_of_pos (by linarith) _)
  set Bη := 6 * A ^ 3 * X ^ 2
  have hBη : (Bη : ℝ) = 6 * a0 ^ 3 * (X : ℝ) ^ 5 := by simp only [Bη, A]; push_cast; rw [ha0d]; ring
  set Dm := ⌈Cd' * (11664 * a0 ^ 12) ^ e * (X : ℝ) ^ (20 * e)⌉₊
  set τQ := ⌈Ct * (3 * a0 ^ 2) ^ e * (X : ℝ) ^ (2 * e)⌉₊
  have hXA : ∀ z : ℤ, |z| ≤ L.A0 → |z| ≤ (A : ℤ) := fun z hz => by
    simp only [A]; push_cast
    exact hz.trans (le_mul_of_one_le_right (Nat.cast_nonneg _) (by exact_mod_cast hX))
  have hAX : ∀ z : ℤ, |z| ≤ X → |z| ≤ (A : ℤ) := fun z hz => by
    simp only [A]; push_cast
    exact hz.trans (le_mul_of_one_le_left (Nat.cast_nonneg _) (by exact_mod_cast hA8))
  have h2ρ : 2 * L.ρ ≤ A := le_trans hA7 (Nat.le_mul_of_pos_right _ hX)
  have hA1' : 1 ≤ A := Nat.one_le_iff_ne_zero.mpr (Nat.mul_ne_zero (by omega) (by omega))
  -- the divisor bound for D(R)
  have hDm : ∀ R : ℤ, R ≠ 0 → |R| ≤ 3 * ((Bη : ℕ) : ℤ) ^ 2 → ZPhi.D (R : ZPhi) ≤ Dm := by
    intro R hR hRb
    have hR0 : (R : ZPhi) ≠ 0 := by exact_mod_cast hR
    have h1 := hCd _ hR0
    rw [QuadraticAlgebra.norm_intCast] at h1
    have hRr : |((R ^ 2 : ℤ) : ℝ)| ≤ 11664 * a0 ^ 12 * (X : ℝ) ^ 20 := by
      have : |(R : ℝ)| ≤ 3 * (Bη : ℝ) ^ 2 := by rw [← Int.cast_abs]; exact_mod_cast hRb
      rw [hBη] at this
      push_cast; rw [abs_pow]
      calc |(R : ℝ)| ^ 2 ≤ (3 * (6 * a0 ^ 3 * (X : ℝ) ^ 5) ^ 2) ^ 2 :=
            pow_le_pow_left₀ (by positivity) this 2
        _ = _ := by ring
    have h2 := rpow_poly 20 he.le (by positivity) hX0 (abs_nonneg _) hRr
    have h3 : (ZPhi.D (R : ZPhi) : ℝ) ≤ Cd' * (11664 * a0 ^ 12) ^ e * (X : ℝ) ^ (20 * e) := by
      calc (ZPhi.D (R : ZPhi) : ℝ) ≤ Cd * |((R ^ 2 : ℤ) : ℝ)| ^ e := h1
        _ ≤ Cd' * |((R ^ 2 : ℤ) : ℝ)| ^ e := mul_le_mul_of_nonneg_right (le_max_left _ _) (by positivity)
        _ ≤ Cd' * ((11664 * a0 ^ 12) ^ e * (X : ℝ) ^ ((20 : ℕ) * e)) :=
            mul_le_mul_of_nonneg_left h2 (le_max_right _ _)
        _ = _ := by push_cast; ring
    exact_mod_cast h3.trans (Nat.le_ceil _)
  -- the divisor bound for τ(N Q)
  have hτ : ∀ Q ∈ box (L.ρ * (X / T0)), Q ≠ 0 → (QuadraticAlgebra.norm Q).natAbs.divisors.card ≤ τQ := by
    intro Q hQ hQ0
    have hN0 : QuadraticAlgebra.norm Q ≠ 0 := fun h0 => hQ0 (ZPhi.norm_eq_zero_iff.mp h0)
    have h1 := hCt _ (Int.natAbs_pos.mpr hN0)
    have hb := abs_norm_le_box hQ
    have hXT : L.ρ * (X / T0) ≤ L.ρ * X := Nat.mul_le_mul_left _ (Nat.div_le_self _ _)
    have hNr : (((QuadraticAlgebra.norm Q).natAbs : ℕ) : ℝ) ≤ 3 * a0 ^ 2 * (X : ℝ) ^ 2 := by
      generalize hY : L.ρ * (X / T0) = Y at hb hXT
      have hb' : ((QuadraticAlgebra.norm Q).natAbs : ℤ) ≤ 3 * (Y : ℤ) ^ 2 := by rw [Int.natCast_natAbs]; exact hb
      have hb'' : (((QuadraticAlgebra.norm Q).natAbs : ℕ) : ℝ) ≤ 3 * (Y : ℝ) ^ 2 := by exact_mod_cast hb'
      have h5 : (Y : ℝ) ≤ a0 * X := by
        have : (Y : ℝ) ≤ ρr * X := by rw [hρd]; exact_mod_cast hXT
        exact this.trans (mul_le_mul_of_nonneg_right hρa hX0)
      have hY0 : (0 : ℝ) ≤ Y := Nat.cast_nonneg _
      nlinarith
    have h2 := rpow_poly 2 he.le (by positivity) hX0 (Nat.cast_nonneg _) hNr
    have h3 : (((QuadraticAlgebra.norm Q).natAbs.divisors.card : ℕ) : ℝ) ≤
        Ct * (3 * a0 ^ 2) ^ e * (X : ℝ) ^ (2 * e) := by
      calc _ ≤ Ct * (((QuadraticAlgebra.norm Q).natAbs : ℕ) : ℝ) ^ e := h1
        _ ≤ Ct * ((3 * a0 ^ 2) ^ e * (X : ℝ) ^ ((2 : ℕ) * e)) := mul_le_mul_of_nonneg_left h2 hCt0
        _ = _ := by push_cast; ring
    exact_mod_cast h3.trans (Nat.le_ceil _)
  have hmain : T.card ≤ 2 * ((Dm * (2 * (ZPhi.L Bη + 1)) + 1) * (T0 * (Count141.H X).card)) +
      4 * (D.natAbs.divisors.card * (Count141.H X).card) + X * ((2 * (L.ρ * (X / T0)) + 1) ^ 2 * (2 * τQ)) :=
    L.lemmaB_explicit h hE ha1 ha2 hX hT0 A hA1' (hAX _ hb1) (hAX _ hb2) (hXA _ hA1) (hXA _ hA2)
      (hXA _ hA3) (hXA _ hA4) (hXA _ hA5) (hXA _ hA6) h2ρ Dm hDm τQ hτ T hT
  -- real bounds, with `Y = X^{1/3}` and `P = X^e`
  set x : ℝ := (X : ℝ) with hx
  set P := x ^ e with hPd
  set Y := x ^ ((1 : ℝ) / 3) with hYd
  have hP1 : 1 ≤ P := hXe e he.le
  have hY1 : 1 ≤ Y := hXe _ (by norm_num)
  have hPk : ∀ k : ℕ, x ^ ((k : ℝ) * e) = P ^ k := fun k => by
    rw [hPd, ← Real.rpow_natCast, ← Real.rpow_mul hX0, mul_comm]
  have hYk : ∀ k : ℕ, x ^ ((k : ℝ) / 3) = Y ^ k := fun k => by
    rw [hYd, ← Real.rpow_natCast, ← Real.rpow_mul hX0]; congr 1; ring
  have hY3 : Y ^ 3 = x := by rw [← hYk 3]; norm_num
  have hfin : x ^ ((5 : ℝ) / 3 + ε) = Y ^ 5 * P ^ 22 := by
    rw [← hYk 5, ← hPk 22, ← Real.rpow_add (by linarith)]; congr 1; rw [he_def]; push_cast; ring
  have hlogx : Real.log x ≤ P / e := by
    have := Real.log_le_rpow_div hX0 he; rw [hPd]; exact this
  -- Dm
  have hDmR : (Dm : ℝ) ≤ KD * P ^ 20 := by
    have h1 : (Dm : ℝ) ≤ Cd' * (11664 * a0 ^ 12) ^ e * x ^ (20 * e) + 1 :=
      (Nat.ceil_lt_add_one (by positivity : (0 : ℝ) ≤ Cd' * (11664 * a0 ^ 12) ^ e * x ^ (20 * e))).le
    have h20 : x ^ (20 * e) = P ^ 20 := by rw [← hPk 20]; norm_num
    have : (1 : ℝ) ≤ P ^ 20 := one_le_pow₀ hP1
    calc (Dm : ℝ) ≤ Cd' * (11664 * a0 ^ 12) ^ e * P ^ 20 + 1 := by rw [← h20]; exact h1
      _ ≤ Cd' * (11664 * a0 ^ 12) ^ e * P ^ 20 + P ^ 20 := by linarith
      _ = KD * P ^ 20 := by ring
  -- L
  have hLR : ((ZPhi.L Bη : ℕ) : ℝ) + 1 ≤ KL * P := by
    have hBr : (9 : ℝ) * (Bη : ℝ) ^ 2 = 324 * a0 ^ 6 * x ^ 10 := by rw [hBη]; ring
    have hlog : Real.log (9 * (Bη : ℝ) ^ 2) = Real.log (324 * a0 ^ 6) + 10 * Real.log x := by
      rw [hBr, Real.log_mul (by positivity) (by positivity), Real.log_pow]; push_cast; ring
    have hnn : 0 ≤ Real.log (9 * (Bη : ℝ) ^ 2) / Real.log goldenRatio := by
      rw [hlog]; have := Real.log_nonneg hXr; positivity
    have h1 : ((ZPhi.L Bη : ℕ) : ℝ) ≤ Real.log (9 * (Bη : ℝ) ^ 2) / Real.log goldenRatio := Nat.floor_le hnn
    rw [hlog, add_div] at h1
    have h2 : 10 * Real.log x / Real.log goldenRatio ≤ 10 / (e * Real.log goldenRatio) * P := by
      rw [div_le_iff₀ hlφ]
      have : 10 / (e * Real.log goldenRatio) * P * Real.log goldenRatio = 10 * (P / e) := by field_simp
      rw [this]; linarith
    have hc : 0 ≤ Real.log (324 * a0 ^ 6) / Real.log goldenRatio + 1 := by positivity
    calc ((ZPhi.L Bη : ℕ) : ℝ) + 1 ≤ (Real.log (324 * a0 ^ 6) / Real.log goldenRatio + 1) +
          10 / (e * Real.log goldenRatio) * P := by linarith
      _ ≤ (Real.log (324 * a0 ^ 6) / Real.log goldenRatio + 1) * P + 10 / (e * Real.log goldenRatio) * P := by
          have := mul_le_mul_of_nonneg_left hP1 hc; linarith
      _ = KL * P := by ring
  -- T0
  have hT0R : (T0 : ℝ) ≤ 2 * Y ^ 2 := by
    have h1 : (T0 : ℝ) ≤ x ^ ((2 : ℝ) / 3) + 1 := (Nat.ceil_lt_add_one (by positivity : (0 : ℝ) ≤ x ^ ((2 : ℝ) / 3))).le
    have h2 : x ^ ((2 : ℝ) / 3) = Y ^ 2 := by rw [← hYk 2]; norm_num
    rw [h2] at h1; have : (1 : ℝ) ≤ Y ^ 2 := one_le_pow₀ hY1; linarith
  have hT0ge : Y ^ 2 ≤ (T0 : ℝ) := by
    have h2 : x ^ ((2 : ℝ) / 3) = Y ^ 2 := by rw [← hYk 2]; norm_num
    rw [← h2]; exact Nat.le_ceil _
  -- H
  have hHR : ((Count141.H X).card : ℝ) ≤ KH * (Y ^ 3 * P) := by
    have h1 : ((Count141.H X).card : ℝ) ≤ 2 * x * (1 + Real.log x) := H_le_real X
    calc _ ≤ 2 * x * (1 + Real.log x) := h1
      _ ≤ 2 * x * (P + P / e) := by
          have : 0 ≤ 2 * x := by positivity
          exact mul_le_mul_of_nonneg_left (by linarith) this
      _ = KH * (Y ^ 3 * P) := by rw [hY3]; ring
  -- τ(D)
  have hτD : ((D.natAbs.divisors.card : ℕ) : ℝ) ≤ |(D : ℝ)| := by
    rcases eq_or_ne D 0 with hD | hD
    · rw [hD]; simp
    · have := Nat.card_divisors_le_self D.natAbs
      rw [← Int.cast_abs, ← Int.natCast_natAbs]; exact_mod_cast this
  -- X / T0
  have hXT : (((X / T0 : ℕ)) : ℝ) ≤ Y := by
    have h1 : (((X / T0 : ℕ)) : ℝ) ≤ x / T0 := Nat.cast_div_le
    have hT0p : (0 : ℝ) < T0 := by exact_mod_cast hT0
    refine h1.trans ?_
    rw [div_le_iff₀ hT0p, ← hY3]
    have : Y ^ 3 = Y * Y ^ 2 := by ring
    rw [this]; exact mul_le_mul_of_nonneg_left hT0ge (by linarith)
  -- τQ
  have hτQR : (τQ : ℝ) ≤ KT * P ^ 2 := by
    have h1 : (τQ : ℝ) ≤ Ct * (3 * a0 ^ 2) ^ e * x ^ (2 * e) + 1 :=
      (Nat.ceil_lt_add_one (by positivity : (0 : ℝ) ≤ Ct * (3 * a0 ^ 2) ^ e * x ^ (2 * e))).le
    have h2 : x ^ (2 * e) = P ^ 2 := by rw [← hPk 2]; norm_num
    have : (1 : ℝ) ≤ P ^ 2 := one_le_pow₀ hP1
    calc (τQ : ℝ) ≤ Ct * (3 * a0 ^ 2) ^ e * P ^ 2 + 1 := by rw [← h2]; exact h1
      _ ≤ Ct * (3 * a0 ^ 2) ^ e * P ^ 2 + P ^ 2 := by linarith
      _ = KT * P ^ 2 := by ring
  -- assemble
  clear_value KD KL KH KT P Y
  have hP0 : 0 ≤ P := by linarith
  have hY0 : 0 ≤ Y := by linarith
  have hK1 : 0 ≤ KD * P ^ 20 * (KL * P * 2) + 1 := by
    have := mul_nonneg (mul_nonneg hKD (pow_nonneg hP0 20)) (mul_nonneg (mul_nonneg hKL hP0) (by norm_num : (0:ℝ) ≤ 2)); linarith
  have hK2 : 0 ≤ 2 * Y ^ 2 * (KH * (Y ^ 3 * P)) :=
    mul_nonneg (mul_nonneg (by norm_num) (pow_nonneg hY0 2)) (mul_nonneg hKH (mul_nonneg (pow_nonneg hY0 3) hP0))
  have hR : (T.card : ℝ) ≤ ((2 * ((Dm * (2 * (ZPhi.L Bη + 1)) + 1) * (T0 * (Count141.H X).card)) +
      4 * (D.natAbs.divisors.card * (Count141.H X).card) + X * ((2 * (L.ρ * (X / T0)) + 1) ^ 2 * (2 * τQ)) : ℕ) : ℝ) := by
    exact_mod_cast hmain
  have hsplit : ((2 * ((Dm * (2 * (ZPhi.L Bη + 1)) + 1) * (T0 * (Count141.H X).card)) +
      4 * (D.natAbs.divisors.card * (Count141.H X).card) + X * ((2 * (L.ρ * (X / T0)) + 1) ^ 2 * (2 * τQ)) : ℕ) : ℝ) =
      2 * (((Dm : ℝ) * (2 * (((ZPhi.L Bη : ℕ) : ℝ) + 1)) + 1) * ((T0 : ℝ) * ((Count141.H X).card : ℝ))) +
      4 * (((D.natAbs.divisors.card : ℕ) : ℝ) * ((Count141.H X).card : ℝ)) +
      x * ((2 * (ρr * (((X / T0 : ℕ)) : ℝ)) + 1) ^ 2 * (2 * (τQ : ℝ))) := by
    rw [hρd]; push_cast; ring
  rw [hsplit] at hR
  have hDm0 : (0 : ℝ) ≤ Dm := Nat.cast_nonneg _
  have hL0 : (0 : ℝ) ≤ ((ZPhi.L Bη : ℕ) : ℝ) := Nat.cast_nonneg _
  have hT00 : (0 : ℝ) ≤ T0 := Nat.cast_nonneg _
  have hH0 : (0 : ℝ) ≤ ((Count141.H X).card : ℝ) := Nat.cast_nonneg _
  have hτD0 : (0 : ℝ) ≤ ((D.natAbs.divisors.card : ℕ) : ℝ) := Nat.cast_nonneg _
  have hXT0 : (0 : ℝ) ≤ (((X / T0 : ℕ)) : ℝ) := Nat.cast_nonneg _
  have hτQ0 : (0 : ℝ) ≤ τQ := Nat.cast_nonneg _
  have t1a : (Dm : ℝ) * (2 * (((ZPhi.L Bη : ℕ) : ℝ) + 1)) ≤ KD * P ^ 20 * (KL * P * 2) :=
    mul_le_mul hDmR (by linarith) (by positivity) (mul_nonneg hKD (pow_nonneg hP0 20))
  have t1b : (T0 : ℝ) * ((Count141.H X).card : ℝ) ≤ 2 * Y ^ 2 * (KH * (Y ^ 3 * P)) :=
    mul_le_mul hT0R hHR hH0 (mul_nonneg (by norm_num) (pow_nonneg hY0 2))
  have t1 : 2 * (((Dm : ℝ) * (2 * (((ZPhi.L Bη : ℕ) : ℝ) + 1)) + 1) * ((T0 : ℝ) * ((Count141.H X).card : ℝ))) ≤
      2 * ((KD * P ^ 20 * (KL * P * 2) + 1) * (2 * Y ^ 2 * (KH * (Y ^ 3 * P)))) := by
    have := mul_le_mul (by linarith : (Dm : ℝ) * (2 * (((ZPhi.L Bη : ℕ) : ℝ) + 1)) + 1 ≤
      KD * P ^ 20 * (KL * P * 2) + 1) t1b (by positivity) hK1
    linarith
  have t2 : 4 * (((D.natAbs.divisors.card : ℕ) : ℝ) * ((Count141.H X).card : ℝ)) ≤
      4 * (|(D : ℝ)| * (KH * (Y ^ 3 * P))) := by
    have := mul_le_mul hτD hHR hH0 (abs_nonneg _); linarith
  have t3 : x * ((2 * (ρr * (((X / T0 : ℕ)) : ℝ)) + 1) ^ 2 * (2 * (τQ : ℝ))) ≤
      Y ^ 3 * ((2 * (ρr * Y) + 1) ^ 2 * (2 * (KT * P ^ 2))) := by
    rw [← hY3]
    have h1 : 2 * (ρr * (((X / T0 : ℕ)) : ℝ)) + 1 ≤ 2 * (ρr * Y) + 1 := by
      have := mul_le_mul_of_nonneg_left hXT hρ0; linarith
    have h2 := pow_le_pow_left₀ (by positivity) h1 2
    have h3 := mul_le_mul h2 (by linarith : 2 * (τQ : ℝ) ≤ 2 * (KT * P ^ 2)) (by positivity)
      (pow_nonneg (by have := mul_nonneg hρ0 hY0; linarith) 2)
    exact mul_le_mul_of_nonneg_left h3 (pow_nonneg hY0 3)
  have hstep : (T.card : ℝ) ≤ 2 * ((KD * P ^ 20 * (KL * P * 2) + 1) * (2 * Y ^ 2 * (KH * (Y ^ 3 * P)))) +
      4 * (|(D : ℝ)| * (KH * (Y ^ 3 * P))) + Y ^ 3 * ((2 * (ρr * Y) + 1) ^ 2 * (2 * (KT * P ^ 2))) := by
    linarith
  rw [hfin]
  exact fin_aux KD KL KH KT ρr |(D : ℝ)| Y P _ hKD hKL hKH hKT hρ0 (abs_nonneg _) hY1 hP1 hstep

end LBData

end DodAngles.Cusp
