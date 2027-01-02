import DodAngles.Thm141Link
import DodAngles.NormBox

/-! **Lemma B, part 1** (`LEMMAB-SPEC.md`): the tuple data of a carrying pair, the swap of its two sides, the good
tuples on a relation `c′U − cW = D`, and Region I (`c′ ≤ T₀`, `E₂ ≠ 0`): for fixed `(c, c′, M)` the element
`η = αQ + ν̄` has a norm fixed by `(c, c′, M)`, so `NormBox` bounds the fibre. -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

/-- The data of Lemma B: sums `E₁, E₂`, `μ, μ′`, the recovery `δQ = r·p` and the form `δ²N(Q) = q(p)`. -/
structure LBData where
  E1 : ℤ
  E2 : ℤ
  μ : ZPhi
  μ' : ZPhi
  δ : ℤ
  r : Fin 2 → Fin 2 → ℤ
  q11 : ℤ
  q12 : ℤ
  q22 : ℤ

namespace LBData

variable (L : LBData)

def p1 (Q : ZPhi) : ℤ := trace (L.μ * Q)
def p2 (Q : ZPhi) : ℤ := trace (star L.μ' * Q)

structure Ok : Prop where
  hδ : L.δ ≠ 0
  h11 : L.q11 ≠ 0
  h22 : L.q22 ≠ 0
  hrec : ∀ Q : ZPhi, L.δ * Q.re = L.r 0 0 * L.p1 Q + L.r 0 1 * L.p2 Q ∧
    L.δ * Q.im = L.r 1 0 * L.p1 Q + L.r 1 1 * L.p2 Q
  qf : ∀ Q : ZPhi, L.δ ^ 2 * QuadraticAlgebra.norm Q = L.q11 * L.p1 Q ^ 2 + L.q12 * L.p1 Q * L.p2 Q + L.q22 * L.p2 Q ^ 2

/-- The two sides exchanged: `Q ↦ Q̄`, `(p₁, p₂) ↦ (p₂, p₁)`. -/
def swap : LBData where
  E1 := L.E2
  E2 := L.E1
  μ := L.μ'
  μ' := L.μ
  δ := L.δ
  r := ![![L.r 0 1 + L.r 1 1, L.r 0 0 + L.r 1 0], ![-L.r 1 1, -L.r 1 0]]
  q11 := L.q22
  q12 := L.q12
  q22 := L.q11

lemma trace_star' (z : ZPhi) : trace (star z) = trace z := by
  simp only [trace_def, re_star, im_star]; ring

lemma swap_p1 (Q : ZPhi) : L.swap.p1 (star Q) = L.p2 Q := by
  simp only [p1, p2, swap]
  rw [← trace_star' (star L.μ' * Q), star_mul, star_star, mul_comm]

lemma swap_p2 (Q : ZPhi) : L.swap.p2 (star Q) = L.p1 Q := by
  simp only [p1, p2, swap]
  rw [← star_mul, trace_star', mul_comm]

lemma swap_ok (h : L.Ok) : L.swap.Ok where
  hδ := h.hδ
  h11 := h.h22
  h22 := h.h11
  hrec Q := by
    have h1 := L.swap_p1 (star Q); have h2 := L.swap_p2 (star Q)
    rw [star_star] at h1 h2
    obtain ⟨r1, r2⟩ := h.hrec (star Q)
    simp only [re_star, im_star] at r1 r2
    refine ⟨?_, ?_⟩
    · show L.δ * Q.re = (L.r 0 1 + L.r 1 1) * L.swap.p1 Q + (L.r 0 0 + L.r 1 0) * L.swap.p2 Q
      rw [h1, h2]; linear_combination r1 + r2
    · show L.δ * Q.im = (-L.r 1 1) * L.swap.p1 Q + (-L.r 1 0) * L.swap.p2 Q
      rw [h1, h2]; linear_combination -r2
  qf Q := by
    have h1 := L.swap_p1 (star Q); have h2 := L.swap_p2 (star Q)
    rw [star_star] at h1 h2
    have := h.qf (star Q)
    rw [QuadraticAlgebra.norm_star] at this
    show L.δ ^ 2 * _ = L.q22 * L.swap.p1 Q ^ 2 + L.q12 * L.swap.p1 Q * L.swap.p2 Q + L.q11 * L.swap.p2 Q ^ 2
    rw [h1, h2, this]; ring

/-- A tuple `(c, c′, M, M′, Q)`. -/
abbrev Tup := ℤ × ℤ × ℤ × ℤ × ZPhi

/-- The relation `c′U − cW = D`. -/
def Rel (a1 a2 D : ℤ) (t : Tup) : Prop :=
  t.2.1 * (a1 * L.p1 t.2.2.2.2 - a2 * L.E2 * t.2.2.2.1) - t.1 * (a2 * L.p2 t.2.2.2.2 - a1 * L.E1 * t.2.2.1) = D

/-- The good tuples of size `X` (`= KS`) on the relation. -/
def Good (a1 a2 D : ℤ) (X : ℕ) (t : Tup) : Prop :=
  1 ≤ t.1 ∧ 1 ≤ t.2.1 ∧ IsCoprime t.1 t.2.1 ∧ t.2.2.1 ≠ 0 ∧ t.2.2.2.1 ≠ 0 ∧
  QuadraticAlgebra.norm t.2.2.2.2 = t.2.2.1 * t.2.2.2.1 ∧
  t.1 * |t.2.2.1| ≤ X ∧ t.2.1 * |t.2.2.2.1| ≤ X ∧
  t.1 * |L.p1 t.2.2.2.2| ≤ X ∧ t.1 * |L.p2 t.2.2.2.2| ≤ X ∧
  t.2.1 * |L.p1 t.2.2.2.2| ≤ X ∧ t.2.1 * |L.p2 t.2.2.2.2| ≤ X ∧
  L.p1 t.2.2.2.2 * L.p2 t.2.2.2.2 ≠ L.E1 * L.E2 * QuadraticAlgebra.norm t.2.2.2.2 ∧
  L.Rel a1 a2 D t

/-- The swap of a tuple. -/
def tswap (t : Tup) : Tup := (t.2.1, t.1, t.2.2.2.1, t.2.2.1, star t.2.2.2.2)

lemma tswap_tswap (t : Tup) : tswap (tswap t) = t := by simp [tswap]

lemma good_swap {a1 a2 D : ℤ} {X : ℕ} {t : Tup} (h : L.Good a1 a2 D X t) : L.swap.Good a2 a1 (-D) X (tswap t) := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14⟩ := h
  simp only [Good, Rel, tswap, swap_p1, swap_p2, QuadraticAlgebra.norm_star]
  simp only [Rel] at h14
  refine ⟨h2, h1, h3.symm, h5, h4, by rw [h6]; ring, h8, h7, h12, h11, h10, h9, ?_, ?_⟩
  · simp only [swap]; rw [mul_comm (L.p2 _)]; intro h; exact h13 (by rw [h]; ring)
  · simp only [swap]; linear_combination -h14

/-- The coordinates of `Q` are bounded by `ρX`, `ρ = Σ|r|`. -/
def ρ : ℕ := (L.r 0 0).natAbs + (L.r 0 1).natAbs + (L.r 1 0).natAbs + (L.r 1 1).natAbs

lemma Q_bound (h : L.Ok) {X : ℕ} {Q : ZPhi} {c : ℤ} (hc : 1 ≤ c) (h1 : c * |L.p1 Q| ≤ X) (h2 : c * |L.p2 Q| ≤ X) :
    |Q.re| ≤ L.ρ * X ∧ |Q.im| ≤ L.ρ * X := by
  have hp1 : |L.p1 Q| ≤ X := le_trans (le_mul_of_one_le_left (abs_nonneg _) hc) h1
  have hp2 : |L.p2 Q| ≤ X := le_trans (le_mul_of_one_le_left (abs_nonneg _) hc) h2
  obtain ⟨r1, r2⟩ := h.hrec Q
  have hδ : 1 ≤ |L.δ| := Int.one_le_abs h.hδ
  have hX : (0 : ℤ) ≤ X := Nat.cast_nonneg _
  have hρ : (L.ρ : ℤ) = |L.r 0 0| + |L.r 0 1| + |L.r 1 0| + |L.r 1 1| := by simp [ρ]
  have key : ∀ (x a b : ℤ), L.δ * x = a * L.p1 Q + b * L.p2 Q → |x| ≤ (|a| + |b|) * X := by
    intro x a b hx
    have : |L.δ| * |x| ≤ (|a| + |b|) * X := by
      rw [← abs_mul, hx]
      calc |a * L.p1 Q + b * L.p2 Q| ≤ |a| * |L.p1 Q| + |b| * |L.p2 Q| := by
            refine (abs_add_le _ _).trans ?_; rw [abs_mul, abs_mul]
        _ ≤ |a| * X + |b| * X := by gcongr
        _ = _ := by ring
    nlinarith [abs_nonneg x]
  have k1 := key _ _ _ r1; have k2 := key _ _ _ r2
  constructor
  · refine k1.trans (mul_le_mul_of_nonneg_right ?_ hX); rw [hρ]
    linarith [abs_nonneg (L.r 1 0), abs_nonneg (L.r 1 1)]
  · refine k2.trans (mul_le_mul_of_nonneg_right ?_ hX); rw [hρ]
    linarith [abs_nonneg (L.r 0 0), abs_nonneg (L.r 0 1)]

/-! ### Region I -/

def alpha (a2 c' : ℤ) : ℤ := -(c' * a2 * L.E2)
def nu (a1 a2 c c' M : ℤ) : ZPhi := ((M : ℤ) : ZPhi) * (((c' * a1 : ℤ) : ZPhi) * L.μ - ((c * a2 : ℤ) : ZPhi) * star L.μ')
def c0 (a1 D c M : ℤ) : ℤ := a1 * L.E1 * c * M ^ 2 - D * M
def eta (a1 a2 c c' M : ℤ) (Q : ZPhi) : ZPhi := ((L.alpha a2 c' : ℤ) : ZPhi) * Q + star (L.nu a1 a2 c c' M)

/-- **The norm of `η`** is fixed by `(c, c′, M)`: `N(η) = N(ν) − α c₀`. -/
lemma key_norm {a1 a2 D : ℤ} {X : ℕ} {t : Tup} (h : L.Good a1 a2 D X t) :
    QuadraticAlgebra.norm (L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2) =
      QuadraticAlgebra.norm (L.nu a1 a2 t.1 t.2.1 t.2.2.1) - L.alpha a2 t.2.1 * L.c0 a1 D t.1 t.2.2.1 := by
  obtain ⟨c, c', M, M', Q⟩ := t
  have hN := h.2.2.2.2.2.1
  have hrel := h.2.2.2.2.2.2.2.2.2.2.2.2.2
  simp only [Rel, p1, p2] at hN hrel ⊢
  simp only [eta, nu, alpha, c0]
  generalize L.μ = μ at hrel ⊢; generalize L.μ' = μ' at hrel ⊢
  obtain ⟨m0, m1⟩ := μ; obtain ⟨n0, n1⟩ := μ'; obtain ⟨x, y⟩ := Q
  simp only [norm_def, trace_def, re_mul, im_mul, re_add, im_add, re_sub, im_sub, re_star, im_star,
    re_intCast, im_intCast, Int.cast_id] at hN hrel ⊢
  linear_combination (-(c' * a2 * L.E2)) * (-(c' * a2 * L.E2)) * hN + (-(c' * a2 * L.E2)) * M * hrel

lemma abs_norm_le_box {B : ℕ} {z : ZPhi} (hz : z ∈ box B) : |QuadraticAlgebra.norm z| ≤ 3 * (B : ℤ) ^ 2 := by
  obtain ⟨h1, h2⟩ := mem_box hz
  obtain ⟨x, y⟩ := z
  simp only at h1 h2
  rw [norm_mk]
  have hx := abs_nonneg x; have hy := abs_nonneg y
  have e1 : |x * x + x * y - y * y| ≤ |x * x| + |x * y| + |y * y| := by
    have := abs_sub (x * x + x * y) (y * y); have := abs_add_le (x * x) (x * y); linarith
  rw [abs_mul, abs_mul, abs_mul] at e1
  calc |x * x + x * y - y * y| ≤ |x| * |x| + |x| * |y| + |y| * |y| := e1
    _ ≤ B * B + B * B + B * B := by gcongr
    _ = 3 * (B : ℤ) ^ 2 := by ring

open Classical in
/-- **Region I**: the good tuples with `c′ ≤ T₀` (when `E₂ ≠ 0`), given a box of side `Bη` for the `η`. -/
theorem regionI (hE2 : L.E2 ≠ 0) {a1 a2 D : ℤ} (ha2 : a2 ≠ 0) {X T0 Bη : ℕ} (hB : 1 ≤ Bη) (Dm : ℕ)
    (hDm : ∀ R : ℤ, R ≠ 0 → |R| ≤ 3 * (Bη : ℤ) ^ 2 → ZPhi.D (R : ZPhi) ≤ Dm)
    (T : Finset Tup) (hT : ∀ t ∈ T, L.Good a1 a2 D X t)
    (hη : ∀ t ∈ T, t.2.1 ≤ (T0 : ℤ) → L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2 ∈ box Bη) :
    (T.filter (fun t => t.2.1 ≤ (T0 : ℤ))).card ≤ (Dm * (2 * (ZPhi.L Bη + 1)) + 1) * (T0 * (Count141.H X).card) := by
  set s := T.filter (fun t => t.2.1 ≤ (T0 : ℤ))
  set f : Tup → ℤ × ℤ × ℤ := fun t => (t.2.1, t.1, t.2.2.1)
  have himg : s.image f ⊆ Finset.Icc (1 : ℤ) T0 ×ˢ Count141.H X := by
    intro a ha
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨htT, hc'⟩ := Finset.mem_filter.mp ht
    obtain ⟨h1, h2, -, h4, -, -, h7, -⟩ := hT t htT
    have hM1 : 1 ≤ |t.2.2.1| := Int.one_le_abs h4
    have hcX : t.1 ≤ X := le_trans (le_mul_of_one_le_right (by omega) hM1) h7
    have hMX : |t.2.2.1| ≤ X := le_trans (le_mul_of_one_le_left (abs_nonneg _) h1) h7
    refine Finset.mem_product.mpr ⟨Finset.mem_Icc.mpr ⟨h2, hc'⟩, ?_⟩
    exact Count141.mem_H h1 hcX (abs_le.mp hMX).1 (abs_le.mp hMX).2 h4 h7
  have hcard : (s.image f).card ≤ T0 * (Count141.H X).card := by
    refine (Finset.card_le_card himg).trans ?_
    rw [Finset.card_product, Int.card_Icc]; simp
  refine (Finset.card_le_mul_card_image s _ (fun a _ => ?_)).trans (Nat.mul_le_mul_left _ hcard)
  -- one fibre
  set F := s.filter (fun t => f t = a)
  have hF : ∀ t ∈ F, t ∈ T ∧ t.2.1 ≤ (T0 : ℤ) ∧ f t = a := fun t ht => by
    obtain ⟨h1, h2⟩ := Finset.mem_filter.mp ht; obtain ⟨h3, h4⟩ := Finset.mem_filter.mp h1; exact ⟨h3, h4, h2⟩
  set R := QuadraticAlgebra.norm (L.nu a1 a2 a.2.1 a.1 a.2.2) - L.alpha a2 a.1 * L.c0 a1 D a.2.1 a.2.2
  have hnormR : ∀ t ∈ F, QuadraticAlgebra.norm (L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2) = R := by
    intro t ht
    obtain ⟨htT, -, hfa⟩ := hF t ht
    rw [L.key_norm (hT t htT)]
    show _ = QuadraticAlgebra.norm (L.nu a1 a2 a.2.1 a.1 a.2.2) - L.alpha a2 a.1 * L.c0 a1 D a.2.1 a.2.2
    rw [← hfa]
  have hinj : Set.InjOn (fun t : Tup => L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2) F := by
    intro t ht u hu he
    obtain ⟨htT, -, hft⟩ := hF t ht; obtain ⟨huT, -, hfu⟩ := hF u hu
    have hfe : f t = f u := hft.trans hfu.symm
    simp only [f, Prod.mk.injEq] at hfe
    obtain ⟨e1, e2, e3⟩ := hfe
    simp only [eta] at he
    rw [e1, e2, e3, add_left_inj] at he
    have hα : ((L.alpha a2 u.2.1 : ℤ) : ZPhi) ≠ 0 := by
      have h2 := (hT u huT).2.1
      have : L.alpha a2 u.2.1 ≠ 0 := by
        simp only [alpha]; exact neg_ne_zero.mpr (mul_ne_zero (mul_ne_zero (by omega) ha2) hE2)
      exact_mod_cast this
    have hQ := mul_left_cancel₀ hα he
    have hNt := (hT t htT).2.2.2.2.2.1; have hNu := (hT u huT).2.2.2.2.2.1
    have hM0 := (hT u huT).2.2.2.1
    rw [hQ, e3, hNu] at hNt
    have hM' := mul_left_cancel₀ hM0 hNt.symm
    obtain ⟨t1, t2, t3, t4, t5⟩ := t; obtain ⟨u1, u2, u3, u4, u5⟩ := u
    simp only at e1 e2 e3 hQ hM' ⊢
    rw [e1, e2, e3, hQ, hM']
  rw [← Finset.card_image_of_injOn hinj]
  by_cases hR : R = 0
  · have hsub : F.image (fun t : Tup => L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2) ⊆ {0} := by
      intro z hz
      obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hz
      have := hnormR t ht; rw [hR] at this
      exact Finset.mem_singleton.mpr (ZPhi.norm_eq_zero_iff.mp this)
    exact (Finset.card_le_card hsub).trans (by simp)
  · have hsub : F.image (fun t : Tup => L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2) ⊆
        (box Bη).filter (fun z => QuadraticAlgebra.norm z = R) := by
      intro z hz
      obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hz
      obtain ⟨htT, hc', -⟩ := hF t ht
      exact Finset.mem_filter.mpr ⟨hη t htT hc', hnormR t ht⟩
    rcases F.eq_empty_or_nonempty with hE | ⟨t0, ht0⟩
    · simp [hE]
    refine (Finset.card_le_card hsub).trans ((ZPhi.card_norm_box hB R hR).trans ?_)
    have hRb : |R| ≤ 3 * (Bη : ℤ) ^ 2 := by
      obtain ⟨ht0T, hc0, -⟩ := hF t0 ht0
      rw [← hnormR t0 ht0]; exact abs_norm_le_box (hη t0 ht0T hc0)
    have := hDm R hR hRb
    calc ZPhi.D (R : ZPhi) * (2 * (ZPhi.L Bη + 1)) ≤ Dm * (2 * (ZPhi.L Bη + 1)) := Nat.mul_le_mul_right _ this
      _ ≤ _ := Nat.le_succ _

lemma abs_mul_le2 {x y a b : ℤ} (hx : |x| ≤ a) (hy : |y| ≤ b) : |x * y| ≤ a * b := by
  rw [abs_mul]; exact mul_le_mul hx hy (abs_nonneg _) ((abs_nonneg _).trans hx)

lemma eta_re (a1 a2 c c' M : ℤ) (Q : ZPhi) : (L.eta a1 a2 c c' M Q).re =
    L.alpha a2 c' * Q.re + (M * (c' * a1 * L.μ.re - c * a2 * (L.μ'.re + L.μ'.im)) +
      M * (c' * a1 * L.μ.im + c * a2 * L.μ'.im)) := by
  simp only [eta, nu, re_add, im_add, re_mul, im_mul, re_sub, im_sub, re_star, im_star, re_intCast, im_intCast,
    Int.cast_id]; ring

lemma eta_im (a1 a2 c c' M : ℤ) (Q : ZPhi) : (L.eta a1 a2 c c' M Q).im =
    L.alpha a2 c' * Q.im - M * (c' * a1 * L.μ.im + c * a2 * L.μ'.im) := by
  simp only [eta, nu, re_add, im_add, re_mul, im_mul, re_sub, im_sub, re_star, im_star, re_intCast, im_intCast,
    Int.cast_id]; ring

/-- **The box for `η`**: side `6A³X²`, `A` a bound for the data. -/
lemma eta_mem_box (h : L.Ok) {a1 a2 D : ℤ} {X : ℕ} (A : ℕ) (hA1 : |a1| ≤ A) (hA2 : |a2| ≤ A)
    (hE1 : |L.E2| ≤ A) (hm0 : |L.μ.re| ≤ A) (hm1 : |L.μ.im| ≤ A) (hn0 : |L.μ'.re| ≤ A) (hn1 : |L.μ'.im| ≤ A)
    (hρ : L.ρ ≤ A) (hA : 1 ≤ A) {t : Tup} (ht : L.Good a1 a2 D X t) :
    L.eta a1 a2 t.1 t.2.1 t.2.2.1 t.2.2.2.2 ∈ box (6 * A ^ 3 * X ^ 2) := by
  obtain ⟨c, c', M, M', Q⟩ := t
  obtain ⟨h1, h2, -, h4, h5, -, h7, h8, h9, h10, -, -, -, -⟩ := ht
  simp only at h1 h2 h4 h5 h7 h8 h9 h10 ⊢
  have hA' : (1 : ℤ) ≤ A := by exact_mod_cast hA
  have hX0 : (0 : ℤ) ≤ X := Nat.cast_nonneg _
  have hcX : |c| ≤ X := by
    rw [abs_of_pos (by omega)]; exact le_trans (le_mul_of_one_le_right (by omega) (Int.one_le_abs h4)) h7
  have hc'X : |c'| ≤ X := by
    rw [abs_of_pos (by omega)]; exact le_trans (le_mul_of_one_le_right (by omega) (Int.one_le_abs h5)) h8
  have hMX : |M| ≤ X := le_trans (le_mul_of_one_le_left (abs_nonneg _) h1) h7
  obtain ⟨hQ1, hQ2⟩ := L.Q_bound h h1 h9 h10
  have hQ1' : |Q.re| ≤ A * X := hQ1.trans (mul_le_mul_of_nonneg_right (by exact_mod_cast hρ) hX0)
  have hQ2' : |Q.im| ≤ A * X := hQ2.trans (mul_le_mul_of_nonneg_right (by exact_mod_cast hρ) hX0)
  have hα : |L.alpha a2 c'| ≤ X * A * A := by
    simp only [alpha, abs_neg]; exact abs_mul_le2 (abs_mul_le2 hc'X hA2) hE1
  have hv1 : |M * (c' * a1 * L.μ.re - c * a2 * (L.μ'.re + L.μ'.im))| ≤ X * (X * A * A + X * A * (A + A)) := by
    refine abs_mul_le2 hMX ((abs_sub _ _).trans (add_le_add (abs_mul_le2 (abs_mul_le2 hc'X hA1) hm0)
      (abs_mul_le2 (abs_mul_le2 hcX hA2) ((abs_add_le _ _).trans (add_le_add hn0 hn1)))))
  have hv2 : |M * (c' * a1 * L.μ.im + c * a2 * L.μ'.im)| ≤ X * (X * A * A + X * A * A) := by
    refine abs_mul_le2 hMX ((abs_add_le _ _).trans (add_le_add (abs_mul_le2 (abs_mul_le2 hc'X hA1) hm1)
      (abs_mul_le2 (abs_mul_le2 hcX hA2) hn1)))
  have hαQ1 := abs_mul_le2 hα hQ1'
  have hαQ2 := abs_mul_le2 hα hQ2'
  have hsq : (A : ℤ) ^ 2 * X ^ 2 ≤ (A : ℤ) ^ 3 * X ^ 2 := by
    have : (A : ℤ) ^ 3 * X ^ 2 - (A : ℤ) ^ 2 * X ^ 2 = (A : ℤ) ^ 2 * X ^ 2 * (A - 1) := by ring
    have : 0 ≤ (A : ℤ) ^ 2 * X ^ 2 * (A - 1) := mul_nonneg (by positivity) (by linarith)
    linarith
  have hB : ((6 * A ^ 3 * X ^ 2 : ℕ) : ℤ) = 6 * (A : ℤ) ^ 3 * (X : ℤ) ^ 2 := by push_cast; ring
  have bre : |(L.eta a1 a2 c c' M Q).re| ≤ 6 * (A : ℤ) ^ 3 * (X : ℤ) ^ 2 := by
    rw [eta_re]
    have e1 := abs_add_le (L.alpha a2 c' * Q.re) (M * (c' * a1 * L.μ.re - c * a2 * (L.μ'.re + L.μ'.im)) +
      M * (c' * a1 * L.μ.im + c * a2 * L.μ'.im))
    have e2 := abs_add_le (M * (c' * a1 * L.μ.re - c * a2 * (L.μ'.re + L.μ'.im)))
      (M * (c' * a1 * L.μ.im + c * a2 * L.μ'.im))
    have e3 : (X : ℤ) * A * A * (A * X) + (X * (X * A * A + X * A * (A + A)) + X * (X * A * A + X * A * A)) =
      (A : ℤ) ^ 3 * X ^ 2 + 5 * ((A : ℤ) ^ 2 * X ^ 2) := by ring
    linarith
  have bim : |(L.eta a1 a2 c c' M Q).im| ≤ 6 * (A : ℤ) ^ 3 * (X : ℤ) ^ 2 := by
    rw [eta_im]
    have e1 := abs_sub (L.alpha a2 c' * Q.im) (M * (c' * a1 * L.μ.im + c * a2 * L.μ'.im))
    have e3 : (X : ℤ) * A * A * (A * X) + X * (X * A * A + X * A * A) =
      (A : ℤ) ^ 3 * X ^ 2 + 2 * ((A : ℤ) ^ 2 * X ^ 2) := by ring
    linarith
  simp only [box, Finset.mem_image, Finset.mem_product, Finset.mem_Icc]
  rw [hB] at *
  exact ⟨((L.eta a1 a2 c c' M Q).re, (L.eta a1 a2 c c' M Q).im), ⟨abs_le.mp bre, abs_le.mp bim⟩, rfl⟩

end LBData

end DodAngles.Cusp
