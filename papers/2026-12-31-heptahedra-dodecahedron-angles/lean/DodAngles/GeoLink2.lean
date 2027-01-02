import DodAngles.GeoLink1

/-! Geometric link, part 2: integer multiples of a primitive positive triple, and their rays, levels and signs. -/

namespace DodAngles.Cusp

open HeptaAngles ZPhi QuadraticAlgebra

/-- Primitive: the three entries have gcd 1. -/
def Prim (t : ℕ × ℕ × ℕ) : Prop := Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1

/-- If `n y = K u` with `u` primitive and `n ≠ 0`, then `y` is an integer multiple of `u`. -/
lemma prim_mult {n K : ℤ} (hn : n ≠ 0) {u : ℕ × ℕ × ℕ} (hu : Prim u) {y0 y1 y2 : ℤ}
    (h0 : n * y0 = K * u.1) (h1 : n * y1 = K * u.2.1) (h2 : n * y2 = K * u.2.2) :
    ∃ l : ℤ, y0 = l * u.1 ∧ y1 = l * u.2.1 ∧ y2 = l * u.2.2 := by
  have hd : n ∣ K := by
    have e1 := Nat.gcd_eq_gcd_ab u.2.1 u.2.2
    have e2 := Nat.gcd_eq_gcd_ab u.1 (Nat.gcd u.2.1 u.2.2)
    unfold Prim at hu
    rw [hu] at e2
    generalize Nat.gcdA u.2.1 u.2.2 = x at e1
    generalize Nat.gcdB u.2.1 u.2.2 = y at e1
    generalize Nat.gcdA u.1 (Nat.gcd u.2.1 u.2.2) = A at e2
    generalize Nat.gcdB u.1 (Nat.gcd u.2.1 u.2.2) = B at e2
    push_cast at e1 e2
    refine ⟨y0 * A + (y1 * x + y2 * y) * B, ?_⟩
    linear_combination (-A) * h0 - B * x * h1 - B * y * h2 + B * K * e1 + K * e2
  obtain ⟨l, hl⟩ := hd
  refine ⟨l, ?_, ?_, ?_⟩
  · apply mul_left_cancel₀ hn; rw [h0, hl]; ring
  · apply mul_left_cancel₀ hn; rw [h1, hl]; ring
  · apply mul_left_cancel₀ hn; rw [h2, hl]; ring

/-- Rays, levels and signs of a nonzero multiple of a primitive positive triple. -/
lemma ray_facts {l : ℤ} (hl : l ≠ 0) {t : ℕ × ℕ × ℕ} (ht : pos3 t) (hp : Prim t) :
    Open3 (l * t.1) (l * t.2.1) (l * t.2.2) ∧
    ((Int.gcd (l * t.1) (Int.gcd (l * t.2.1) (l * t.2.2)) : ℕ) : ℤ) = |l| ∧
    |l * t.1 + l * t.2.1 + l * t.2.2| = |l| * ((t.1 + t.2.1 + t.2.2 : ℕ) : ℤ) ∧
    PairData.ray (l * t.1) (l * t.2.1) (l * t.2.2) = t := by
  obtain ⟨h1, h2, h3⟩ := ht
  unfold Prim at hp
  have hn : ∀ k : ℕ, (l * (k : ℤ)).natAbs = l.natAbs * k := fun k => by
    rw [Int.natAbs_mul, Int.natAbs_natCast]
  have hgN : Nat.gcd (l * (t.1 : ℤ)).natAbs (Nat.gcd (l * (t.2.1 : ℤ)).natAbs (l * (t.2.2 : ℤ)).natAbs) =
      l.natAbs := by
    rw [hn, hn, hn, Nat.gcd_mul_left, Nat.gcd_mul_left, hp, mul_one]
  have ha : 0 < l.natAbs := Int.natAbs_pos.mpr hl
  refine ⟨?_, ?_, ?_, ?_⟩
  · rcases lt_or_gt_of_ne hl with hl' | hl'
    · right; refine ⟨?_, ?_, ?_⟩ <;> exact mul_neg_of_neg_of_pos hl' (by exact_mod_cast (by omega))
    · left; refine ⟨?_, ?_, ?_⟩ <;> exact mul_pos hl' (by exact_mod_cast (by omega))
  · rw [Int.gcd_eq_natAbs, Int.gcd_eq_natAbs, Int.natAbs_natCast, hgN, Int.natCast_natAbs]
  · rw [show l * (t.1 : ℤ) + l * t.2.1 + l * t.2.2 = l * ((t.1 + t.2.1 + t.2.2 : ℕ) : ℤ) by push_cast; ring,
      abs_mul, abs_of_nonneg (by positivity : (0 : ℤ) ≤ ((t.1 + t.2.1 + t.2.2 : ℕ) : ℤ))]
  · simp only [PairData.ray]
    rw [hgN, hn, hn, hn, Nat.mul_div_cancel_left _ ha, Nat.mul_div_cancel_left _ ha,
      Nat.mul_div_cancel_left _ ha]

/-- A point of the plane `dA^⟂`. -/
def InPlane (w : V3 ZPhi) : Prop := w.2.2 = -(⟨1, 1⟩ * w.1)

lemma inPlane_lin {W : C3} (h : InPlane W.1 ∧ InPlane W.2.1 ∧ InPlane W.2.2) (a b c : ZPhi) :
    InPlane (add3 (add3 (smul3 a W.1) (smul3 b W.2.1)) (smul3 c W.2.2)) := by
  obtain ⟨h1, h2, h3⟩ := h
  unfold InPlane at *
  simp only [add3, smul3]
  rw [h1, h2, h3]; ring

lemma planeV_of {w : V3 ZPhi} (h : InPlane w) : w = planeV w.1 w.2.1 := by
  obtain ⟨a, b, c⟩ := w
  unfold InPlane at h
  simp only at h
  simp only [planeV, h]

lemma star_mul_self_eq (g : ZPhi) : star g * g = ((QuadraticAlgebra.norm g : ℤ) : ZPhi) := by
  ext <;> simp [re_mul, im_mul, norm_def, re_star, im_star] <;> ring

lemma xs_scale (d : PairData) (g A A' : ZPhi) (k : Fin 3) :
    d.xs (g * A) (g * A') k = QuadraticAlgebra.norm g * d.xs A A' k := by
  simp only [PairData.xs, Side.x]
  rw [map_mul, star_mul, show star A * star g * (g * A') = (star g * g) * (star A * A') by ring,
    star_mul_self_eq, show d.X.μ k * (((QuadraticAlgebra.norm g : ℤ) : ZPhi) * (star A * A')) =
      ((QuadraticAlgebra.norm g : ℤ) : ZPhi) * (d.X.μ k * (star A * A')) by ring, trace_intCast_mul]
  ring

lemma ys_scale (d : PairData) (g A A' : ZPhi) (k : Fin 3) :
    d.ys (g * A) (g * A') k = QuadraticAlgebra.norm g * d.ys A A' k := by
  simp only [PairData.ys, Side.x]
  rw [map_mul, star_mul, show star A' * star g * (g * A) = (star g * g) * (star A' * A) by ring,
    star_mul_self_eq, show d.Y.μ k * (((QuadraticAlgebra.norm g : ℤ) : ZPhi) * (star A' * A)) =
      ((QuadraticAlgebra.norm g : ℤ) : ZPhi) * (d.Y.μ k * (star A' * A)) by ring, trace_intCast_mul]
  ring

lemma xs_zero_left (d : PairData) (A' : ZPhi) (k : Fin 3) : d.xs 0 A' k = 0 := by
  simp [PairData.xs, Side.x]

lemma ys_zero_left (d : PairData) (A : ZPhi) (k : Fin 3) : d.ys A 0 k = 0 := by
  simp [PairData.ys, Side.x]

end DodAngles.Cusp
