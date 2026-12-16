module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch

@[expose] public section

/-!
# The neighbour rule, step 1: the far field

Every point of space is within squared distance `41/4` of an atom of the stacking (`cover`; unit: a third of the bond
length, as in `StackingGeometry`). So a point equally far from two atoms `a`, `a'` and strictly farther from every other atom
is within squared distance `41/4` of `a`, the two atoms are at squared distance at most `41`, and every atom at squared
distance `42` or more from `a` is farther from the point than `a` (`far_lt`). Whether the cells of `a` and `a'` touch is
therefore a statement about the atoms at squared distance at most `41` from `a` alone (`touch_iff`, `TouchN`).

* `pt X Y Z`: the point `(√2 X, √6 Y, Z)`; `ptrel a X Y Z`: the same, measured from the atom `a`.
* `rel a b`: the place of `b` seen from `a`: the differences of the two sideways coordinates and of the heights.
* `Lf r X Y Z`: squared distance to the atom at `r` minus squared distance to the atom at the origin, a linear function of
  the point `(X, Y, Z)`.
* `cover`: every point is within squared distance `41/4` of an atom (`8` in the layer, `9/4` in height).
* `TouchN P r0`: the local form of touching, for a set `P` of places.
* `touch_iff`: `CellsTouch e a a'` if and only if `TouchN` holds for the places of the atoms seen from `a`.

With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

/-- The point `(√2 X, √6 Y, Z)`. -/
noncomputable def pt (X Y Z : ℝ) : EuclideanSpace ℝ (Fin 3) :=
  !₂[Real.sqrt 2 * X, Real.sqrt 6 * Y, Z]

theorem dist_pt_sq (X Y Z X' Y' Z' : ℝ) :
    dist (pt X Y Z) (pt X' Y' Z') ^ 2 = 2 * (X - X') ^ 2 + 6 * (Y - Y') ^ 2 + (Z - Z') ^ 2 := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h6 : Real.sqrt 6 ^ 2 = 6 := Real.sq_sqrt (by norm_num)
  rw [EuclideanSpace.dist_eq, Real.sq_sqrt (Finset.sum_nonneg (fun i _ => sq_nonneg _))]
  simp only [Fin.sum_univ_three, Real.dist_eq, sq_abs, pt]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons]
  linear_combination (X - X') ^ 2 * h2 + (Y - Y') ^ 2 * h6

theorem pos_eq_pt (a : ℤ × ℤ × ℤ) : pos a = pt (2 * (a.2.1 : ℝ) - a.2.2) a.2.2 (height a.1) := rfl

/-- Every point of space is a `pt`. -/
theorem exists_pt (p : EuclideanSpace ℝ (Fin 3)) : ∃ X Y Z : ℝ, p = pt X Y Z := by
  have h2 : Real.sqrt 2 ≠ 0 := Real.sqrt_ne_zero'.mpr (by norm_num)
  have h6 : Real.sqrt 6 ≠ 0 := Real.sqrt_ne_zero'.mpr (by norm_num)
  refine ⟨p 0 / Real.sqrt 2, p 1 / Real.sqrt 6, p 2, ?_⟩
  ext i
  fin_cases i
  · simp [pt]
    field_simp
  · simp [pt]
    field_simp
  · simp [pt]

/-- The point at `(X, Y, Z)` measured from the atom `a`. -/
noncomputable def ptrel (a : ℤ × ℤ × ℤ) (X Y Z : ℝ) : EuclideanSpace ℝ (Fin 3) :=
  pt (X + (2 * (a.2.1 : ℝ) - a.2.2)) (Y + a.2.2) (Z + height a.1)

theorem pt_eq_ptrel (a : ℤ × ℤ × ℤ) (X Y Z : ℝ) :
    pt X Y Z = ptrel a (X - (2 * (a.2.1 : ℝ) - a.2.2)) (Y - a.2.2) (Z - height a.1) := by
  simp only [ptrel, sub_add_cancel]

/-- The place of `b` seen from `a`: the differences of the sideways coordinates and of the heights. -/
def rel (a b : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ := (b.2.1 - a.2.1, b.2.2 - a.2.2, height b.1 - height a.1)

/-- The squared distance from the origin of the place `r`. -/
def Qf (r : ℤ × ℤ × ℤ) : ℤ := 8 * (r.1 ^ 2 - r.1 * r.2.1 + r.2.1 ^ 2) + r.2.2 ^ 2

theorem Qf_mk (x y C : ℤ) : Qf (x, y, C) = 8 * (x ^ 2 - x * y + y ^ 2) + C ^ 2 := rfl

theorem Q_eq_Qf (a b : ℤ × ℤ × ℤ) : Q a b = Qf (rel a b) := rfl

/-- Squared distance from the point `(X, Y, Z)` to the atom at the place `r`, minus its squared distance to the atom at the
origin. -/
def Lf (r : ℤ × ℤ × ℤ) (X Y Z : ℝ) : ℝ :=
  8 * ((r.1 : ℝ) ^ 2 - r.1 * r.2.1 + (r.2.1 : ℝ) ^ 2) + (r.2.2 : ℝ) ^ 2 - 4 * (2 * (r.1 : ℝ) - r.2.1) * X -
    12 * (r.2.1 : ℝ) * Y - 2 * (r.2.2 : ℝ) * Z

theorem Lf_mk (x y C : ℤ) (X Y Z : ℝ) :
    Lf (x, y, C) X Y Z = 8 * ((x : ℝ) ^ 2 - x * y + (y : ℝ) ^ 2) + (C : ℝ) ^ 2 - 4 * (2 * (x : ℝ) - y) * X -
      12 * (y : ℝ) * Y - 2 * (C : ℝ) * Z := rfl

theorem dist_ptrel_self (a : ℤ × ℤ × ℤ) (X Y Z : ℝ) :
    dist (ptrel a X Y Z) (pos a) ^ 2 = 2 * X ^ 2 + 6 * Y ^ 2 + Z ^ 2 := by
  rw [pos_eq_pt, ptrel, dist_pt_sq]
  ring

theorem dist_ptrel (a b : ℤ × ℤ × ℤ) (X Y Z : ℝ) :
    dist (ptrel a X Y Z) (pos b) ^ 2 = 2 * X ^ 2 + 6 * Y ^ 2 + Z ^ 2 + Lf (rel a b) X Y Z := by
  rw [pos_eq_pt, ptrel, dist_pt_sq]
  simp only [Lf, rel]
  push_cast
  ring

theorem height_inj {t t' : ℤ} (h : height t = height t') : t = t' := by
  unfold height at h
  omega

theorem rel_inj {a b b' : ℤ × ℤ × ℤ} (h : rel a b = rel a b') : b = b' := by
  obtain ⟨t, u, v⟩ := a
  obtain ⟨t1, u1, v1⟩ := b
  obtain ⟨t2, u2, v2⟩ := b'
  simp only [rel, Prod.mk.injEq] at h
  obtain ⟨h1, h2, h3⟩ := h
  have ht : t1 = t2 := height_inj (by omega)
  have hu : u1 = u2 := by omega
  have hv : v1 = v2 := by omega
  rw [ht, hu, hv]

theorem rel_self (a : ℤ × ℤ × ℤ) : rel a a = (0, 0, 0) := by
  simp [rel]

theorem sq_lt_of_lt {x y : ℝ} (hx : 0 ≤ x) (h : x < y) : x ^ 2 < y ^ 2 := by
  nlinarith [mul_pos (sub_pos.mpr h) (by linarith : 0 < y + x)]

theorem lt_of_sq_lt {x y : ℝ} (hy : 0 ≤ y) (h : x ^ 2 < y ^ 2) : x < y := by
  by_contra hc
  rw [not_lt] at hc
  nlinarith [mul_nonneg (sub_nonneg.mpr hc) (by linarith : 0 ≤ x + y)]

/-! ## Every point is near an atom -/

theorem tri_bound {g f : ℝ} (hg : 0 ≤ g) (hf : 0 ≤ f) (hf1 : f ≤ 1) (h : g + f ≤ 2) :
    2 * g ^ 2 + 6 * f ^ 2 ≤ 8 := by
  nlinarith [mul_nonneg hg (sub_nonneg.mpr h), mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr hf1),
    mul_nonneg hf (sub_nonneg.mpr hf1)]

/-- In every layer, every point of the plane is within squared distance `8` of an atom of the layer (the atoms of a layer
are a triangular lattice of edge `√24`). -/
theorem cover_layer (W : ℤ) (X Y : ℝ) :
    ∃ u v : ℤ, (3 : ℤ) ∣ u + v - W ∧ 2 * (X - (2 * (u : ℝ) - (v : ℝ))) ^ 2 + 6 * (Y - (v : ℝ)) ^ 2 ≤ 8 := by
  obtain ⟨v0, hv0, hv1⟩ : ∃ v0 : ℤ, (v0 : ℝ) ≤ Y ∧ Y < v0 + 1 := ⟨⌊Y⌋, Int.floor_le Y, Int.lt_floor_add_one Y⟩
  obtain ⟨m, hm0, hm1⟩ : ∃ m : ℤ, (m : ℝ) ≤ (X - (2 * (W : ℝ) - 3 * v0)) / 6 ∧
      (X - (2 * (W : ℝ) - 3 * v0)) / 6 < m + 1 := ⟨⌊_⌋, Int.floor_le _, Int.lt_floor_add_one _⟩
  by_cases hg3 : X - (2 * (W : ℝ) - 3 * v0) - 6 * m ≤ 3
  · by_cases hs : (X - (2 * (W : ℝ) - 3 * v0) - 6 * m) + (Y - v0) ≤ 2
    · refine ⟨W - v0 + 3 * m, v0, by omega, ?_⟩
      have key := tri_bound (g := X - (2 * (W : ℝ) - 3 * v0) - 6 * m) (f := Y - v0) (by linarith) (by linarith)
        (by linarith) hs
      refine le_of_eq_of_le ?_ key
      push_cast
      ring
    · refine ⟨W - v0 + 3 * m + 2, v0 + 1, by omega, ?_⟩
      have key := tri_bound (g := 3 - (X - (2 * (W : ℝ) - 3 * v0) - 6 * m)) (f := 1 - (Y - v0)) (by linarith)
        (by linarith) (by linarith) (by linarith)
      refine le_of_eq_of_le ?_ key
      push_cast
      ring
  · by_cases hs : (6 - (X - (2 * (W : ℝ) - 3 * v0) - 6 * m)) + (Y - v0) ≤ 2
    · refine ⟨W - v0 + 3 * m + 3, v0, by omega, ?_⟩
      have key := tri_bound (g := 6 - (X - (2 * (W : ℝ) - 3 * v0) - 6 * m)) (f := Y - v0) (by linarith)
        (by linarith) (by linarith) hs
      refine le_of_eq_of_le ?_ key
      push_cast
      ring
    · refine ⟨W - v0 + 3 * m + 2, v0 + 1, by omega, ?_⟩
      have key := tri_bound (g := (X - (2 * (W : ℝ) - 3 * v0) - 6 * m) - 3) (f := 1 - (Y - v0)) (by linarith)
        (by linarith) (by linarith) (by linarith)
      refine le_of_eq_of_le ?_ key
      push_cast
      ring

theorem cover_height (Z : ℝ) : ∃ t : ℤ, (Z - (height t : ℝ)) ^ 2 ≤ 9 / 4 := by
  obtain ⟨k, hk0, hk1⟩ : ∃ k : ℤ, (k : ℝ) ≤ Z / 4 ∧ Z / 4 < k + 1 := ⟨⌊_⌋, Int.floor_le _, Int.lt_floor_add_one _⟩
  by_cases h : Z - 4 * k ≤ 3 / 2
  · refine ⟨2 * k, ?_⟩
    have hh : height (2 * k) = 4 * k := by
      unfold height
      omega
    rw [hh]
    push_cast
    have := sq_le_sq' (by linarith : -(3 / 2) ≤ Z - 4 * (k : ℝ)) h
    linarith
  · refine ⟨2 * k + 1, ?_⟩
    have hh : height (2 * k + 1) = 4 * k + 3 := by
      unfold height
      omega
    rw [hh]
    push_cast
    have := sq_le_sq' (by linarith : -(3 / 2) ≤ Z - (4 * (k : ℝ) + 3)) (by linarith : Z - (4 * (k : ℝ) + 3) ≤ 3 / 2)
    linarith

/-- **Every point of space is within squared distance `41/4` of an atom**, in every stacking. -/
theorem cover (e : ℤ → Bool) (p : EuclideanSpace ℝ (Fin 3)) :
    ∃ b, IsAtom e b ∧ dist p (pos b) ^ 2 ≤ 41 / 4 := by
  obtain ⟨X, Y, Z, rfl⟩ := exists_pt p
  obtain ⟨t, ht⟩ := cover_height Z
  obtain ⟨u, v, hd, hb⟩ := cover_layer (CellContact.w e t) X Y
  refine ⟨(t, u, v), hd, ?_⟩
  rw [pos_eq_pt, dist_pt_sq]
  linarith

/-- An atom at squared distance `42` or more from `a` is farther than `a` from every point within squared distance `41/4`
of `a`. -/
theorem far_lt (a b : ℤ × ℤ × ℤ) (p : EuclideanSpace ℝ (Fin 3)) (hQ : 42 ≤ Q a b)
    (hp : dist p (pos a) ^ 2 ≤ 41 / 4) : dist p (pos a) < dist p (pos b) := by
  by_contra hlt
  rw [not_lt] at hlt
  have h1 : dist (pos a) (pos b) ≤ dist p (pos a) + dist p (pos b) := by
    have := dist_triangle (pos a) p (pos b)
    rwa [dist_comm (pos a) p] at this
  have h2 : dist (pos a) (pos b) ^ 2 = Q a b := dist_sq a b
  have h3 : (42 : ℝ) ≤ Q a b := by exact_mod_cast hQ
  have h4 : dist (pos a) (pos b) ≤ 2 * dist p (pos a) := by linarith
  have h5 : dist (pos a) (pos b) ^ 2 ≤ (2 * dist p (pos a)) ^ 2 := by
    have h6 : (0 : ℝ) ≤ dist (pos a) (pos b) := dist_nonneg
    nlinarith [mul_nonneg (sub_nonneg.mpr h4) (by linarith : 0 ≤ 2 * dist p (pos a) + dist (pos a) (pos b))]
  nlinarith

/-! ## The local form of touching -/

/-- The local form of touching, for a set `P` of places (the places of the atoms seen from one of them): the place `r0` is
not the origin, is in `P`, is at squared distance at most `41`, and some point within squared distance `41/4` of the origin
is equally far from the origin and `r0` and strictly farther from every other place of `P` at squared distance at most `41`. -/
def TouchN (P : ℤ × ℤ × ℤ → Prop) (r0 : ℤ × ℤ × ℤ) : Prop :=
  r0 ≠ (0, 0, 0) ∧ P r0 ∧ Qf r0 ≤ 41 ∧
    ∃ X Y Z : ℝ, Lf r0 X Y Z = 0 ∧ 2 * X ^ 2 + 6 * Y ^ 2 + Z ^ 2 ≤ 41 / 4 ∧
      ∀ r, P r → Qf r ≤ 41 → r ≠ (0, 0, 0) → r ≠ r0 → 0 < Lf r X Y Z

theorem TouchN_congr {P P' : ℤ × ℤ × ℤ → Prop} (h : ∀ r, Qf r ≤ 41 → (P r ↔ P' r)) (r0 : ℤ × ℤ × ℤ) :
    TouchN P r0 ↔ TouchN P' r0 := by
  constructor
  · rintro ⟨h0, hP, hQ, X, Y, Z, h1, h2, h3⟩
    exact ⟨h0, (h r0 hQ).mp hP, hQ, X, Y, Z, h1, h2, fun r hr hQr => h3 r ((h r hQr).mpr hr) hQr⟩
  · rintro ⟨h0, hP, hQ, X, Y, Z, h1, h2, h3⟩
    exact ⟨h0, (h r0 hQ).mpr hP, hQ, X, Y, Z, h1, h2, fun r hr hQr => h3 r ((h r hQr).mp hr) hQr⟩

/-- **Touching is local**: the cells of the atoms `a`, `a'` touch if and only if the local form holds for the places of the
atoms of the stacking seen from `a`. -/
theorem touch_iff (e : ℤ → Bool) (a a' : ℤ × ℤ × ℤ) (ha : IsAtom e a) :
    CellsTouch e a a' ↔ TouchN (fun r => ∃ b, IsAtom e b ∧ rel a b = r) (rel a a') := by
  constructor
  · rintro ⟨-, ha', hne, p, heq, hall⟩
    obtain ⟨X0, Y0, Z0, rfl⟩ := exists_pt p
    rw [pt_eq_ptrel a X0 Y0 Z0] at heq hall
    generalize X0 - (2 * (a.2.1 : ℝ) - a.2.2) = X at heq hall
    generalize Y0 - (a.2.2 : ℝ) = Y at heq hall
    generalize Z0 - (height a.1 : ℝ) = Z at heq hall
    have hs := dist_ptrel_self a X Y Z
    have hρ : 2 * X ^ 2 + 6 * Y ^ 2 + Z ^ 2 ≤ 41 / 4 := by
      obtain ⟨b, hb, hbd⟩ := cover e (ptrel a X Y Z)
      by_cases h1 : b = a
      · rw [h1] at hbd
        linarith
      by_cases h2 : b = a'
      · rw [h2, ← heq] at hbd
        linarith
      have h3 := sq_lt_of_lt dist_nonneg (hall b hb h1 h2)
      linarith
    have hQ : Q a a' ≤ 41 := by
      have ht := dist_triangle (pos a) (ptrel a X Y Z) (pos a')
      rw [dist_comm (pos a) (ptrel a X Y Z), ← heq] at ht
      have h0 : (0 : ℝ) ≤ dist (pos a) (pos a') := dist_nonneg
      have h5 : dist (pos a) (pos a') ^ 2 ≤ (2 * dist (ptrel a X Y Z) (pos a)) ^ 2 := by
        nlinarith [mul_nonneg (sub_nonneg.mpr (by linarith : dist (pos a) (pos a') ≤ 2 * dist (ptrel a X Y Z) (pos a)))
          (by linarith : 0 ≤ 2 * dist (ptrel a X Y Z) (pos a) + dist (pos a) (pos a'))]
      rw [dist_sq] at h5
      have h6 : (Q a a' : ℝ) ≤ 41 := by nlinarith
      exact_mod_cast h6
    refine ⟨?_, ⟨a', ha', rfl⟩, hQ, X, Y, Z, ?_, hρ, ?_⟩
    · intro h0
      exact hne (rel_inj (h0.trans (rel_self a).symm)).symm
    · have h1 := dist_ptrel a a' X Y Z
      rw [← heq] at h1
      linarith
    · rintro r ⟨b, hb, rfl⟩ - h0 hne'
      have hba : b ≠ a := by
        rintro rfl
        exact h0 (rel_self _)
      have hba' : b ≠ a' := by
        rintro rfl
        exact hne' rfl
      have h3 := sq_lt_of_lt dist_nonneg (hall b hb hba hba')
      rw [dist_ptrel_self, dist_ptrel] at h3
      linarith
  · rintro ⟨hr0, ⟨b, hb, hrel⟩, -, X, Y, Z, h0, hρ, hall⟩
    have hba' : b = a' := rel_inj hrel
    rw [hba'] at hb
    have h1 := dist_ptrel a a' X Y Z
    have h2 := dist_ptrel_self a X Y Z
    refine ⟨ha, hb, ?_, ptrel a X Y Z, ?_, ?_⟩
    · rintro rfl
      exact hr0 (rel_self _)
    · rcases lt_trichotomy (dist (ptrel a X Y Z) (pos a)) (dist (ptrel a X Y Z) (pos a')) with h | h | h
      · have := sq_lt_of_lt dist_nonneg h
        linarith
      · exact h
      · have := sq_lt_of_lt dist_nonneg h
        linarith
    · intro c hc hca hcb
      by_cases hQc : Q a c ≤ 41
      · have h3 := hall (rel a c) ⟨c, hc, rfl⟩ hQc (fun h => hca (rel_inj (h.trans (rel_self a).symm)))
          (fun h => hcb (rel_inj h))
        apply lt_of_sq_lt dist_nonneg
        rw [dist_ptrel_self, dist_ptrel]
        linarith
      · exact far_lt a c _ (by omega) (by rw [dist_ptrel_self]; exact hρ)

end StackingGeometry
