import Mathlib

/-!
# Seams of the heptahedra networks (DICTO, 14 Dec 2026)

In the network of a convex parent coned from its centre, each cone `(O, X, Y, Z)` carries the grid of points
`(2/3)(n₁ X + n₂ Y + n₃ Z)`. Across the wall shared with the cone `(O, X, Y, Z')`:
* `SameLattice X Y Z Z'`: `Z' = i X + j Y - Z` with whole `i, j`; then the two cones' lattices of points are equal;
* `Seam X Y Z Z'`: no whole `i, j, k` give `Z' = i X + j Y + k Z`; then the neighbour's lattice is not even inside this one.
One wall of each kind is checked; every wall of a kind is carried to every other by the parent's symmetry group (paper).
Fuller's jitterbug (corners `(0, ±1, ±t)` and cyclic shifts): `SameLattice` at `t = 1` (cuboctahedron), `Seam` at every wall
kind for every `t > 1`, so in particular at `t = φ` (icosahedron).

With Claude (Anthropic).
-/

namespace DictoHeptahedra.Seams

open Real

/-- The neighbour's lattice equals this one. -/
def SameLattice (X Y Z Z' : Fin 3 → ℝ) : Prop := ∃ i j : ℤ, Z' = (i : ℝ) • X + (j : ℝ) • Y - Z

/-- The neighbour's lattice is not inside this one. -/
def Seam (X Y Z Z' : Fin 3 → ℝ) : Prop := ¬ ∃ i j k : ℤ, Z' = (i : ℝ) • X + (j : ℝ) • Y + (k : ℝ) • Z

lemma comps {X Y Z Z' : Fin 3 → ℝ} {i j k : ℝ} (h : Z' = i • X + j • Y + k • Z) :
    Z' 0 = i * X 0 + j * Y 0 + k * Z 0 ∧ Z' 1 = i * X 1 + j * Y 1 + k * Z 1 ∧ Z' 2 = i * X 2 + j * Y 2 + k * Z 2 := by
  subst h; simp

/-! ## Walls where the lattice continues -/

theorem tetrahedron_same : SameLattice ![1, 1, 1] ![1, -1, -1] ![-1, 1, -1] ![-1, -1, 1] :=
  ⟨-1, -1, by ext a; fin_cases a <;> norm_num⟩

theorem octahedron_same : SameLattice ![1, 0, 0] ![0, 1, 0] ![0, 0, 1] ![0, 0, -1] :=
  ⟨0, 0, by ext a; fin_cases a <;> norm_num⟩

/-- Cube, wall inside a face: `X` the face centre, `Y` a corner, `Z, Z'` its two neighbours. -/
theorem cube_inface_same : SameLattice ![1, 0, 0] ![1, 1, 1] ![1, -1, 1] ![1, 1, -1] :=
  ⟨2, 0, by ext a; fin_cases a <;> norm_num⟩

/-- Cuboctahedron (jitterbug at `t = 1`), wall inside a square. -/
theorem cuboct_square_same : SameLattice ![0, 1, 1] ![0, -1, 1] ![1, 0, 1] ![-1, 0, 1] :=
  ⟨1, 1, by ext a; fin_cases a <;> norm_num⟩

/-- Cuboctahedron (jitterbug at `t = 1`), wall between a triangle and a square. -/
theorem cuboct_edge_same : SameLattice ![0, 1, 1] ![1, 0, 1] ![1, 1, 0] ![0, -1, 1] :=
  ⟨0, 1, by ext a; fin_cases a <;> norm_num⟩

/-! ## Seams -/

/-- Cube, wall across an edge: `X, Y` the edge ends, `Z, Z'` the two face centres. -/
theorem cube_edge_seam : Seam ![1, 1, 1] ![1, 1, -1] ![1, 0, 0] ![0, 1, 0] := by
  rintro ⟨i, j, k, h⟩
  obtain ⟨h0, h1, h2⟩ := comps h
  simp at h0 h1 h2
  have e1 : (i : ℝ) + j = 1 := by linarith
  have e2 : (i : ℝ) = j := by linarith
  have : (2 * i : ℤ) = 1 := by exact_mod_cast (by linarith : (2 * (i : ℝ)) = 1)
  omega

/-- Jitterbug, wall inside a former square, every stage `t > 1`. -/
theorem jitterbug_square_seam {t : ℝ} (ht : 1 < t) : Seam ![0, 1, t] ![0, -1, t] ![t, 0, 1] ![-t, 0, 1] := by
  rintro ⟨i, j, k, h⟩
  obtain ⟨h0, h1, h2⟩ := comps h
  simp at h0 h1 h2
  have hk : (k : ℝ) = -1 := by
    have : t * ((k : ℝ) + 1) = 0 := by linarith
    rcases mul_eq_zero.mp this with h | h
    · linarith
    · linarith
  have hij : (i : ℝ) = j := by linarith
  have hit : (i : ℝ) * t = 1 := by rw [hk] at h2; rw [← hij] at h2; linarith
  rcases le_or_gt i 0 with hi | hi
  · have : (i : ℝ) ≤ 0 := by exact_mod_cast hi
    nlinarith
  · have : (1 : ℝ) ≤ i := by exact_mod_cast hi
    nlinarith

/-- Jitterbug, wall between a triangle and a former square, every stage `t > 1`. -/
theorem jitterbug_edge_seam {t : ℝ} (ht : 1 < t) : Seam ![0, 1, t] ![t, 0, 1] ![1, t, 0] ![0, -1, t] := by
  rintro ⟨i, j, k, h⟩
  obtain ⟨h0, h1, h2⟩ := comps h
  simp at h0 h1 h2
  -- k = -j t, i = -1 + j t², hence j (t³ + 1) = 2 t
  have hk : (k : ℝ) = -(j * t) := by linarith
  have hi : (i : ℝ) = -1 + j * t ^ 2 := by rw [hk] at h1; nlinarith
  have key : (j : ℝ) * (t ^ 3 + 1) = 2 * t := by rw [hi] at h2; nlinarith
  have hpos : 0 < t ^ 3 + 1 := by positivity
  rcases le_or_gt j 0 with hj | hj
  · have hj' : (j : ℝ) ≤ 0 := by exact_mod_cast hj
    have := mul_nonpos_of_nonpos_of_nonneg hj' hpos.le
    linarith
  · have hj' : (1 : ℝ) ≤ j := by exact_mod_cast hj
    have ht3 : 2 * t < t ^ 3 + 1 := by nlinarith
    have := mul_le_mul_of_nonneg_right hj' hpos.le
    linarith

/-- The golden ratio exceeds one. -/
lemma one_lt_phi : (1 : ℝ) < (1 + √5) / 2 := by
  have : (1 : ℝ) < √5 := by
    rw [show (1 : ℝ) = √1 by simp]; exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  linarith

/-- Icosahedron: every wall is a seam (the jitterbug at `t = φ`). -/
theorem icosahedron_seam :
    Seam ![0, 1, (1 + √5) / 2] ![0, -1, (1 + √5) / 2] ![(1 + √5) / 2, 0, 1] ![-((1 + √5) / 2), 0, 1] :=
  jitterbug_square_seam one_lt_phi

/-- Whole numbers `a + b √5 = 0` force `a = b = 0`. -/
lemma int_sqrt5 {a b : ℤ} (h : (a : ℝ) + b * √5 = 0) : a = 0 ∧ b = 0 := by
  have hirr : Irrational √5 := Nat.Prime.irrational_sqrt (by norm_num)
  by_cases hb : b = 0
  · subst hb; simp at h; exact ⟨by exact_mod_cast h, rfl⟩
  · exfalso
    have hb' : (b : ℝ) ≠ 0 := by exact_mod_cast hb
    apply hirr
    refine ⟨((-a : ℤ) : ℚ) / (b : ℚ), ?_⟩
    push_cast
    field_simp
    linarith

/-- Dodecahedron, wall inside a face: `X` the face centre, `Y` a corner, `Z, Z'` its two neighbours. -/
theorem dodecahedron_inface_seam :
    Seam ![1 / 2 + √5 / 10, 0, 1 / 2 + 3 * √5 / 10] ![1, 1, 1] ![0, -1 / 2 + √5 / 2, 1 / 2 + √5 / 2]
      ![1 / 2 + √5 / 2, 0, -1 / 2 + √5 / 2] := by
  rintro ⟨i, j, k, h⟩
  obtain ⟨h0, h1, h2⟩ := comps h
  simp at h0 h1 h2
  -- second coordinate: (2j - k) + k √5 = 0
  obtain ⟨e1, e2⟩ := int_sqrt5 (a := 2 * j - k) (b := k) (by push_cast; linarith)
  have hj : j = 0 := by omega
  subst e2; subst hj
  -- first coordinate: (5 - 5i) + (5 - i) √5 = 0
  obtain ⟨e3, e4⟩ := int_sqrt5 (a := 5 - 5 * i) (b := 5 - i) (by push_cast; simp at h0; linarith)
  omega

/-- Dodecahedron, wall across an edge: `X, Y` the edge ends, `Z, Z'` the two face centres. -/
theorem dodecahedron_edge_seam :
    Seam ![0, -1 / 2 + √5 / 2, 1 / 2 + √5 / 2] ![1, 1, 1] ![1 / 2 + √5 / 10, 0, 1 / 2 + 3 * √5 / 10]
      ![0, 1 / 2 + 3 * √5 / 10, 1 / 2 + √5 / 10] := by
  rintro ⟨i, j, k, h⟩
  obtain ⟨h0, h1, h2⟩ := comps h
  simp at h0 h1 h2
  -- first coordinate: 0 = j + k (1/2 + √5/10), i.e. (10 j + 5 k) + k √5 = 0
  obtain ⟨e1, e2⟩ := int_sqrt5 (a := 10 * j + 5 * k) (b := k) (by push_cast; linarith)
  have hj : j = 0 := by omega
  subst e2; subst hj
  -- second coordinate: 1/2 + 3√5/10 = i (-1/2 + √5/2), i.e. (5 + 5 i) + (3 - 5 i) √5 = 0
  obtain ⟨e3, e4⟩ := int_sqrt5 (a := 5 + 5 * i) (b := 3 - 5 * i) (by push_cast; simp at h1; linarith)
  omega

end DictoHeptahedra.Seams
