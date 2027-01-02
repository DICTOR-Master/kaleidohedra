import Mathlib
import DodAngles.ZPhi

/-!
# Cusp coordinates, the general identities (step 3c)

Vectors are triples over a commutative ring. For three vectors `W₁, W₂, W₃` in the plane `d^⟂`:
* `corner_rel`: `Σ_l κ_l W_l = 0` with `κ = ((W₂ × W₃)·d, (W₃ × W₁)·d, (W₁ × W₂)·d)` (over a domain, `d·d ≠ 0`);
* `beta_kappa`: `β(v)·κ = 0` for `β(v) = ((W_l × v)·d)_l`, every `v`;
* `cross_star`: in `ℤ[φ]`, `β × β̄ = (φ̄ − φ)(p × q)` for `β = p + qφ`: the partner triple `p × q` as a Hermitian
  expression.

With Claude (Anthropic).
-/

namespace DodAngles.Cusp

variable {R : Type*} [CommRing R]

/-- Triples. -/
abbrev V3 (R : Type*) := R × R × R

def dot (u v : V3 R) : R := u.1 * v.1 + u.2.1 * v.2.1 + u.2.2 * v.2.2

def cross (u v : V3 R) : V3 R :=
  (u.2.1 * v.2.2 - u.2.2 * v.2.1, u.2.2 * v.1 - u.1 * v.2.2, u.1 * v.2.1 - u.2.1 * v.1)

def smul3 (c : R) (u : V3 R) : V3 R := (c * u.1, c * u.2.1, c * u.2.2)

def add3 (u v : V3 R) : V3 R := (u.1 + v.1, u.2.1 + v.2.1, u.2.2 + v.2.2)

def det3 (u v w : V3 R) : R := dot (cross u v) w

/-- The relation vector of three corners, relative to the axis `d`. -/
def kappa (d W1 W2 W3 : V3 R) : V3 R := (dot (cross W2 W3) d, dot (cross W3 W1) d, dot (cross W1 W2) d)

/-- `β(v) = ((W_l × v)·d)_l`. -/
def beta (d W1 W2 W3 v : V3 R) : V3 R := (dot (cross W1 v) d, dot (cross W2 v) d, dot (cross W3 v) d)

/-- `Σ_l ((W_{l+1} × W_{l+2})·x) W_l = det(W) x`. -/
lemma gibbs (W1 W2 W3 x : V3 R) :
    add3 (add3 (smul3 (dot (cross W2 W3) x) W1) (smul3 (dot (cross W3 W1) x) W2)) (smul3 (dot (cross W1 W2) x) W3) =
      smul3 (det3 W1 W2 W3) x := by
  obtain ⟨a1, a2, a3⟩ := W1; obtain ⟨b1, b2, b3⟩ := W2; obtain ⟨c1, c2, c3⟩ := W3; obtain ⟨x1, x2, x3⟩ := x
  simp only [add3, smul3, dot, cross, det3, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_⟩ <;> ring

lemma det_mul_dot (d W1 W2 W3 : V3 R) (h1 : dot W1 d = 0) (h2 : dot W2 d = 0) (h3 : dot W3 d = 0) :
    det3 W1 W2 W3 * dot d d = 0 := by
  have h := congrArg (fun u => dot u d) (gibbs W1 W2 W3 d)
  obtain ⟨a1, a2, a3⟩ := W1; obtain ⟨b1, b2, b3⟩ := W2; obtain ⟨c1, c2, c3⟩ := W3; obtain ⟨d1, d2, d3⟩ := d
  simp only [add3, smul3, dot, cross, det3] at h h1 h2 h3 ⊢
  linear_combination -h + (b2 * c3 - b3 * c2) * d1 * 0 +
    ((b2 * c3 - b3 * c2) * d1 + (b3 * c1 - b1 * c3) * d2 + (b1 * c2 - b2 * c1) * d3) * h1 +
    ((c2 * a3 - c3 * a2) * d1 + (c3 * a1 - c1 * a3) * d2 + (c1 * a2 - c2 * a1) * d3) * h2 +
    ((a2 * b3 - a3 * b2) * d1 + (a3 * b1 - a1 * b3) * d2 + (a1 * b2 - a2 * b1) * d3) * h3

/-- **Three corners in a plane satisfy `Σ κ_l W_l = 0`.** -/
theorem corner_rel [IsDomain R] (d W1 W2 W3 : V3 R) (hd : dot d d ≠ 0)
    (h1 : dot W1 d = 0) (h2 : dot W2 d = 0) (h3 : dot W3 d = 0) :
    add3 (add3 (smul3 (kappa d W1 W2 W3).1 W1) (smul3 (kappa d W1 W2 W3).2.1 W2)) (smul3 (kappa d W1 W2 W3).2.2 W3) =
      (0, 0, 0) := by
  have hdet : det3 W1 W2 W3 = 0 := (mul_eq_zero.mp (det_mul_dot d W1 W2 W3 h1 h2 h3)).resolve_right hd
  have := gibbs W1 W2 W3 d
  rw [hdet] at this
  simp only [kappa]; rw [this]; simp [smul3]

/-- **`β(v) · κ = 0`** for every `v` (no plane condition on `v` needed once the corners are in the plane). -/
theorem beta_kappa [IsDomain R] (d W1 W2 W3 v : V3 R) (hd : dot d d ≠ 0)
    (h1 : dot W1 d = 0) (h2 : dot W2 d = 0) (h3 : dot W3 d = 0) :
    dot (beta d W1 W2 W3 v) (kappa d W1 W2 W3) = 0 := by
  have h := corner_rel d W1 W2 W3 hd h1 h2 h3
  have hv : dot (beta d W1 W2 W3 v) (kappa d W1 W2 W3) =
      dot (cross (add3 (add3 (smul3 (kappa d W1 W2 W3).1 W1) (smul3 (kappa d W1 W2 W3).2.1 W2))
        (smul3 (kappa d W1 W2 W3).2.2 W3)) v) d := by
    generalize kappa d W1 W2 W3 = k
    obtain ⟨a1, a2, a3⟩ := W1; obtain ⟨b1, b2, b3⟩ := W2; obtain ⟨c1, c2, c3⟩ := W3
    obtain ⟨x1, x2, x3⟩ := v; obtain ⟨d1, d2, d3⟩ := d; obtain ⟨k1, k2, k3⟩ := k
    simp only [beta, add3, smul3, dot, cross]; ring
  rw [hv, h]; simp [dot, cross]

open ZPhi QuadraticAlgebra

/-- Rational and `φ`-parts. -/
def re3 (b : V3 ZPhi) : V3 ℤ := (b.1.re, b.2.1.re, b.2.2.re)
def im3 (b : V3 ZPhi) : V3 ℤ := (b.1.im, b.2.1.im, b.2.2.im)
def cast3 (u : V3 ℤ) : V3 ZPhi := ((u.1 : ZPhi), (u.2.1 : ZPhi), (u.2.2 : ZPhi))
def star3 (b : V3 ZPhi) : V3 ZPhi := (star b.1, star b.2.1, star b.2.2)

/-- **The partner triple as a Hermitian expression**: `β × β̄ = (φ̄ − φ)(p × q)`, `φ̄ − φ = 1 − 2φ = −√5`. -/
theorem cross_star (b : V3 ZPhi) :
    cross b (star3 b) = smul3 (star (ω : ZPhi) - ω) (cast3 (cross (re3 b) (im3 b))) := by
  obtain ⟨⟨x1, y1⟩, ⟨x2, y2⟩, ⟨x3, y3⟩⟩ := b
  simp only [cross, star3, smul3, cast3, re3, im3, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_⟩ <;> ext <;> simp [star_mk] <;> ring

end DodAngles.Cusp
