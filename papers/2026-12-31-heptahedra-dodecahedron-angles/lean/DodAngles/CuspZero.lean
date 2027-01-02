import DodAngles.CuspContent

/-! Zero lines of `G` for the carrying pairs (step 3d of THEOREM1-SCOPE): the generic part. A triple is in an open cone
when its three entries have one strict sign (`Open3`). If `P = Ā A′` is an integer multiple of a fixed `P₀ ≠ 0`, and the
six entries of the two partner triples are Hermitian in `(A, A′)` with no `N(A′)` (resp. `N(A)`) term, then the two
triples are both in open cones only if a linear system in two integer unknowns has a solution (`excl_core`). -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

/-- Three integers of one strict sign. -/
def Open3 (a b c : ℤ) : Prop := (0 < a ∧ 0 < b ∧ 0 < c) ∨ (a < 0 ∧ b < 0 ∧ c < 0)

lemma open3_mul_iff {k : ℤ} (hk : k ≠ 0) (a b c : ℤ) : Open3 (k * a) (k * b) (k * c) ↔ Open3 a b c := by
  unfold Open3
  simp only [mul_pos_iff, mul_neg_iff]
  omega

lemma open3_ne {a b c : ℤ} (h : Open3 a b c) : a ≠ 0 := by unfold Open3 at h; omega

/-- Integer points of a rational line through `0`. -/
lemma line_param {a b p q : ℤ} (hab : IsCoprime a b) (h : a * p + b * q = 0) : ∃ t : ℤ, p = t * b ∧ q = -(t * a) := by
  obtain ⟨r, s, hrs⟩ := hab
  refine ⟨s * p - r * q, ?_, ?_⟩
  · linear_combination (-p) * hrs + r * h
  · linear_combination (-q) * hrs + s * h

/-- The core exclusion on one line `Ā A′ = t P₀`. -/
theorem excl_core (A A' P0 : ZPhi) (t : ℤ) (hP : star A * A' = (t : ZPhi) * P0) (hN0 : QuadraticAlgebra.norm P0 ≠ 0)
    (Dj Di : ℤ) (hDj : Dj ≠ 0) (hDi : Di ≠ 0) (T1 T2 T3 S1 S2 S3 e1 e2 e3 f1 f2 f3 : ℤ) (m1 m2 m3 n1 n2 n3 : ZPhi)
    (hT1 : Dj * T1 = e1 * QuadraticAlgebra.norm A + trace (m1 * star A * A'))
    (hT2 : Dj * T2 = e2 * QuadraticAlgebra.norm A + trace (m2 * star A * A'))
    (hT3 : Dj * T3 = e3 * QuadraticAlgebra.norm A + trace (m3 * star A * A'))
    (hS1 : Di * S1 = f1 * QuadraticAlgebra.norm A' + trace (n1 * star A' * A))
    (hS2 : Di * S2 = f2 * QuadraticAlgebra.norm A' + trace (n2 * star A' * A))
    (hS3 : Di * S3 = f3 * QuadraticAlgebra.norm A' + trace (n3 * star A' * A))
    (hlin : ∀ u w : ℤ, ¬ (Open3 (e1 * u + trace (m1 * P0) * w) (e2 * u + trace (m2 * P0) * w)
        (e3 * u + trace (m3 * P0) * w) ∧
      Open3 (f1 * QuadraticAlgebra.norm P0 * w + trace (n1 * star P0) * u)
        (f2 * QuadraticAlgebra.norm P0 * w + trace (n2 * star P0) * u)
        (f3 * QuadraticAlgebra.norm P0 * w + trace (n3 * star P0) * u))) :
    ¬ (Open3 T1 T2 T3 ∧ Open3 S1 S2 S3) := by
  rintro ⟨hT, hS⟩
  have hsA : star A' * A = (t : ZPhi) * star P0 := by
    have := congrArg star hP
    rw [star_mul, star_star, star_mul, show star (t : ZPhi) = (t : ZPhi) from star_intCast t] at this
    rw [this, mul_comm]
  have trm : ∀ m : ZPhi, trace (m * star A * A') = t * trace (m * P0) := fun m => by
    rw [mul_assoc, hP, mul_left_comm, trace_intCast_mul]
  have trn : ∀ m : ZPhi, trace (m * star A' * A) = t * trace (m * star P0) := fun m => by
    rw [mul_assoc, hsA, mul_left_comm, trace_intCast_mul]
  have hn : QuadraticAlgebra.norm A * QuadraticAlgebra.norm A' = t ^ 2 * QuadraticAlgebra.norm P0 := by
    have := congrArg QuadraticAlgebra.norm hP
    rw [map_mul, map_mul, QuadraticAlgebra.norm_star, QuadraticAlgebra.norm_intCast] at this
    rw [this]; push_cast; ring
  rw [trm] at hT1 hT2 hT3; rw [trn] at hS1 hS2 hS3
  set u := QuadraticAlgebra.norm A
  set v := QuadraticAlgebra.norm A'
  by_cases hu : u = 0
  · apply open3_ne hT
    have : Dj * T1 = 0 := by
      have ht : t = 0 := by
        rw [hu, zero_mul] at hn
        rcases mul_eq_zero.mp hn.symm with h | h
        · exact pow_eq_zero_iff (two_ne_zero) |>.mp h
        · exact absurd h hN0
      rw [hT1, hu, ht]; ring
    rcases mul_eq_zero.mp this with h | h
    · exact absurd h hDj
    · exact h
  by_cases ht : t = 0
  · apply open3_ne hS
    have hv : v = 0 := by
      rw [ht] at hn
      have : u * v = 0 := by rw [hn]; ring
      exact (mul_eq_zero.mp this).resolve_left hu
    have : Di * S1 = 0 := by rw [hS1, hv, ht]; ring
    rcases mul_eq_zero.mp this with h | h
    · exact absurd h hDi
    · exact h
  apply hlin u t
  constructor
  · have := (open3_mul_iff hDj T1 T2 T3).mpr hT
    rw [hT1, hT2, hT3] at this
    convert this using 1 <;> ring
  · have h1 := (open3_mul_iff (mul_ne_zero hu hDi) S1 S2 S3).mpr hS
    have key : ∀ (f s : ℤ) (c : ℤ), Di * s = f * v + t * c →
        u * Di * s = t * (f * QuadraticAlgebra.norm P0 * t + c * u) := by
      intro f s c hs
      rw [mul_assoc, hs]; linear_combination f * hn
    rw [key f1 S1 _ hS1, key f2 S2 _ hS2, key f3 S3 _ hS3] at h1
    exact (open3_mul_iff ht _ _ _).mp h1

/-- If `Ā A′ = 0`, the two triples are not both in open cones. -/
theorem excl_zero (A A' : ZPhi) (hP : star A * A' = 0)
    (Dj Di : ℤ) (hDj : Dj ≠ 0) (hDi : Di ≠ 0) (T1 T2 T3 S1 S2 S3 e1 f1 : ℤ) (m1 n1 : ZPhi)
    (hT1 : Dj * T1 = e1 * QuadraticAlgebra.norm A + trace (m1 * star A * A'))
    (hS1 : Di * S1 = f1 * QuadraticAlgebra.norm A' + trace (n1 * star A' * A)) :
    ¬ (Open3 T1 T2 T3 ∧ Open3 S1 S2 S3) := by
  rintro ⟨hT, hS⟩
  rcases mul_eq_zero.mp hP with h | h
  · have hA : A = 0 := by simpa using h
    rw [hA] at hT1; simp at hT1
    exact open3_ne hT (hT1.resolve_left hDj)
  · rw [h] at hS1; simp at hS1
    exact open3_ne hS (hS1.resolve_left hDi)

lemma eq_zero_of_sq_eq {x y d : ℤ} (hd : ¬ IsSquare d) (h : x ^ 2 = d * y ^ 2) : y = 0 := by
  by_contra hy
  apply hd
  rw [← Rat.isSquare_intCast_iff]
  have hy' : (y : ℚ) ≠ 0 := by exact_mod_cast hy
  refine ⟨(x : ℚ) / y, ?_⟩
  rw [div_mul_div_comm, eq_div_iff (mul_ne_zero hy' hy')]
  have : ((x : ℤ) : ℚ) ^ 2 = (d : ℚ) * (y : ℚ) ^ 2 := by exact_mod_cast h
  linear_combination -this

/-- A binary form with a non-square discriminant has only the zero root. -/
lemma binform_zero {g0 g1 g2 p q : ℤ} (hg0 : g0 ≠ 0) (hd : ¬ IsSquare (g1 ^ 2 - 4 * g0 * g2))
    (h : g0 * p ^ 2 + g1 * p * q + g2 * q ^ 2 = 0) : p = 0 ∧ q = 0 := by
  have hq : q = 0 := eq_zero_of_sq_eq hd (x := 2 * g0 * p + g1 * q) (by linear_combination 4 * g0 * h)
  subst hq
  refine ⟨?_, rfl⟩
  have : g0 * p ^ 2 = 0 := by linear_combination h
  exact pow_eq_zero_iff two_ne_zero |>.mp ((mul_eq_zero.mp this).resolve_left hg0)

/-- The form `G(P) = e₁e₂N(P) − Tr(μP)·Tr(μ′*P)` of a carrying pair. -/
def Gz (e1 e2 : ℤ) (mu mu' P : ZPhi) : ℤ :=
  e1 * e2 * QuadraticAlgebra.norm P - trace (mu * P) * trace (star mu' * P)

/-- A residue certificate for a non-square. -/
lemma not_isSquare_of_mod {d : ℤ} (m : ℕ) (hm : 0 < m) (h : ∀ r < m, ((r : ℤ) * r - d) % (m : ℤ) ≠ 0) : ¬ IsSquare d := by
  rintro ⟨r, rfl⟩
  have hm' : (0 : ℤ) < m := by exact_mod_cast hm
  have h0 := Int.emod_nonneg r hm'.ne'
  have h1 := Int.emod_lt_of_pos r hm'
  apply h (r % (m : ℤ)).toNat (by omega)
  rw [Int.toNat_of_nonneg h0, Int.sub_emod, Int.mul_emod, Int.emod_emod_of_dvd _ (dvd_refl _),
    ← Int.mul_emod, Int.sub_self, Int.zero_emod]

example : ¬ IsSquare (173 : ℤ) := not_isSquare_of_mod 3 (by norm_num) (by decide)

end DodAngles.Cusp
