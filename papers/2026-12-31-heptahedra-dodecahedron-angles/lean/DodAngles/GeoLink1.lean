import DodAngles.CuspLink
import DodAngles.Thm141Link

/-! Geometric link, generic part (`GEOLINK-SPEC.md`): the bridge from `HeptaAngles` vectors to `ℤ[φ]`, the scaling of
the partner triple `TC W (μ v) = N(μ) TC W v`, same direction as a proportion in `ℤ[φ]`, and the reduction of
`(A, A′)` to a coprime pair. -/

namespace DodAngles.Cusp

open HeptaAngles ZPhi QuadraticAlgebra

lemma toZ_add (x y : ℤ × ℤ) : toZ (zpAdd x y) = toZ x + toZ y := by
  ext <;> simp [toZ, zpAdd]

lemma toZ_sub (x y : ℤ × ℤ) : toZ (zpSub x y) = toZ x - toZ y := by
  ext <;> simp [toZ, zpSub]

lemma toZ_mul (x y : ℤ × ℤ) : toZ (zpMul x y) = toZ x * toZ y := by
  ext <;> simp [toZ, zpMul, re_mul, im_mul] <;> ring

lemma toZ_zsmul (k : ℤ) (x : ℤ × ℤ) : toZ (zpZsmul k x) = (k : ZPhi) * toZ x := by
  ext <;> simp [toZ, zpZsmul]

lemma toZ_eq_zero {x : ℤ × ℤ} : toZ x = 0 ↔ x = (0, 0) := by
  constructor
  · intro h
    have h1 := congrArg QuadraticAlgebra.re h
    have h2 := congrArg QuadraticAlgebra.im h
    simp [toZ] at h1 h2
    exact Prod.ext h1 h2
  · rintro rfl; ext <;> simp [toZ]

lemma zv3_cross (u v : ZV) : zv3 (zvCross u v) = cross (zv3 u) (zv3 v) := by
  simp only [zv3, zvCross, cross, toZ_sub, toZ_mul]

lemma zv3_lin (T : Tet) (m : ℕ × ℕ × ℕ) :
    zv3 (lin3n T m) = add3 (add3 (smul3 (m.1 : ZPhi) (zv3 T.1)) (smul3 (m.2.1 : ZPhi) (zv3 T.2.1)))
      (smul3 (m.2.2 : ZPhi) (zv3 T.2.2)) := by
  simp only [lin3n, lin, zv3, zvAdd, zvZsmul, add3, smul3, toZ_add, toZ_zsmul]
  push_cast; rfl

lemma zv3_zero : zv3 zvZero = (0, 0, 0) := by
  simp only [zv3, zvZero]
  refine Prod.ext ?_ (Prod.ext ?_ ?_) <;> (ext <;> simp [toZ])

/-- Same direction gives a vanishing cross product in `ℤ[φ]`. -/
lemma cross_of_sameDir {p q : ZV} (h : sameDir p q) : cross (zv3 p) (zv3 q) = (0, 0, 0) := by
  rw [← zv3_cross, h.1, zv3_zero]

/-- **G3.** A vanishing cross product with `Q ≠ 0` gives `ν P = μ Q` with `ν ≠ 0`. -/
lemma prop_of_cross {P Q : V3 ZPhi} (h : cross P Q = (0, 0, 0)) (hQ : Q ≠ (0, 0, 0)) :
    ∃ μ ν : ZPhi, ν ≠ 0 ∧ smul3 ν P = smul3 μ Q := by
  obtain ⟨p1, p2, p3⟩ := P
  obtain ⟨q1, q2, q3⟩ := Q
  simp only [cross, Prod.mk.injEq] at h
  obtain ⟨h1, h2, h3⟩ := h
  by_cases e1 : q1 ≠ 0
  · refine ⟨p1, q1, e1, ?_⟩
    simp only [smul3, Prod.mk.injEq]
    refine ⟨by ring, by linear_combination -h3, by linear_combination h2⟩
  by_cases e2 : q2 ≠ 0
  · refine ⟨p2, q2, e2, ?_⟩
    simp only [smul3, Prod.mk.injEq]
    refine ⟨by linear_combination h3, by ring, by linear_combination -h1⟩
  by_cases e3 : q3 ≠ 0
  · refine ⟨p3, q3, e3, ?_⟩
    simp only [smul3, Prod.mk.injEq]
    refine ⟨by linear_combination -h2, by linear_combination h1, by ring⟩
  push_neg at e1 e2 e3
  exact absurd (by rw [e1, e2, e3]) hQ

lemma betaC_smul (W : C3) (μ : ZPhi) (v : V3 ZPhi) : betaC W (smul3 μ v) = smul3 μ (betaC W v) := by
  simp only [betaC, beta, smul3, dot, cross, Prod.mk.injEq]
  refine ⟨by ring, by ring, by ring⟩

/-- **G1.** The partner triple scales by the norm. -/
lemma TC_smul (W : C3) (μ : ZPhi) (v : V3 ZPhi) :
    TC W (smul3 μ v) = smul3 (QuadraticAlgebra.norm μ) (TC W v) := by
  simp only [TC, betaC_smul]
  generalize betaC W v = b
  obtain ⟨b1, b2, b3⟩ := b
  simp only [smul3, re3, im3, cross, norm_def, re_mul, im_mul, Prod.mk.injEq]
  refine ⟨by ring, by ring, by ring⟩

lemma thC_smul (W : C3) (μ : ZPhi) (v : V3 ZPhi) : thC W (smul3 μ v) = μ * thC W v := by
  simp only [thC, betaC_smul]
  obtain ⟨b1, b2, b3⟩ := betaC W v
  simp only [smul3, dot, cross, star3]
  ring

/-- **G4, reduction.** A pair with `A ≠ 0` is a common multiple of a coprime pair. -/
lemma coprime_reduce {A A' : ZPhi} (hA : A ≠ 0) :
    ∃ g A0 A0' : ZPhi, g ≠ 0 ∧ A = g * A0 ∧ A' = g * A0' ∧ IsCoprime A0 A0' := by
  obtain ⟨A0, hA0⟩ := EuclideanDomain.gcd_dvd_left A A'
  obtain ⟨A0', hA0'⟩ := EuclideanDomain.gcd_dvd_right A A'
  have hg : EuclideanDomain.gcd A A' ≠ 0 := fun h => hA (by rw [hA0, h, zero_mul])
  refine ⟨_, A0, A0', hg, hA0, hA0', ?_⟩
  have hb := EuclideanDomain.gcd_eq_gcd_ab A A'
  generalize EuclideanDomain.gcdA A A' = a at hb ⊢
  generalize EuclideanDomain.gcdB A A' = b at hb ⊢
  generalize EuclideanDomain.gcd A A' = g at hb hg hA0 hA0' ⊢
  refine ⟨a, b, mul_left_cancel₀ hg ?_⟩
  linear_combination (-1 : ZPhi) * hb - a * hA0 - b * hA0'

/-- `β` of a point of the cone's own span: `β(Σ t_l W_l) = t × κ`. -/
lemma betaC_lin (W : C3) (a b c : ZPhi) :
    betaC W (add3 (add3 (smul3 a W.1) (smul3 b W.2.1)) (smul3 c W.2.2)) = cross (a, b, c) (kapC W) := by
  obtain ⟨W1, W2, W3⟩ := W
  obtain ⟨x1, x2, x3⟩ := W1
  obtain ⟨y1, y2, y3⟩ := W2
  obtain ⟨z1, z2, z3⟩ := W3
  simp only [betaC, kapC, beta, kappa, dZ, add3, smul3, cross, dot, Prod.mk.injEq]
  refine ⟨by ring, by ring, by ring⟩

/-- The special linear form of a cone: `m′ = re κ × im κ`. -/
def mP (W : C3) : V3 ℤ := cross (re3 (kapC W)) (im3 (kapC W))

/-- **G2.** The partner triple of the point `Σ t_l W_l` is `(t · m′) t`. -/
lemma TC_lin (W : C3) (a b c : ℤ) :
    TC W (add3 (add3 (smul3 (a : ZPhi) W.1) (smul3 (b : ZPhi) W.2.1)) (smul3 (c : ZPhi) W.2.2)) =
      smul3 (dot (a, b, c) (mP W)) (a, b, c) := by
  rw [TC, betaC_lin, mP]
  generalize kapC W = k
  obtain ⟨k1, k2, k3⟩ := k
  simp only [re3, im3, cross, smul3, dot, re_mul, im_mul, re_sub, im_sub, re_intCast, im_intCast, Int.cast_id,
    Prod.mk.injEq]
  refine ⟨by ring, by ring, by ring⟩

end DodAngles.Cusp
