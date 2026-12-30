module

-- From DICTO's #126 entry (heptahedra-carbon-cages-lean, PALOMAR-2026-12-04-000069), module DictoHeptahedra/Halves.lean:
-- the same definitions and proofs, here in the namespace DictoHeptahedra. Reused for Proposition 1.
public import Mathlib

@[expose] public section

/-!
# Every parallelepiped splits into two heptahedra

For a corner `o` and edges `a, b, c`, the parallelepiped is `o + s a + t b + r c` with `s, t, r ∈ [0, 1]`. Its plane
`s + t + r = 3/2` through the centre splits it into two halves; each half is the tetrahedron `o, o + 3/2 a, o + 3/2 b, o + 3/2 c`
with its three far corners cut a third of the way along its edges (`s, t, r ≤ 1`), and the second half is the point reflection
of the first through the centre. With independent edges the halves do not overlap inside. Applied to the golden rhombohedra, every
3D Penrose tiling becomes a tiling by two heptahedra.

With Claude (Anthropic).
-/

namespace DictoHeptahedra

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The point with parameters `s, t, r`. -/
def pt (o a b c : V) (s t r : ℝ) : V := o + s • a + t • b + r • c

def par (o a b c : V) : Set V := {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ x = pt o a b c s t r}

/-- The first half, as a tetrahedron with its three far corners cut: `s, t, r ≥ 0`, `s + t + r ≤ 3/2` (the tetrahedron
`o, o + 3/2 a, o + 3/2 b, o + 3/2 c`) and `s, t, r ≤ 1` (the cuts at a third of its edges). -/
def half1 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ r ∧ s + t + r ≤ 3 / 2 ∧ s ≤ 1 ∧ t ≤ 1 ∧ r ≤ 1 ∧ x = pt o a b c s t r}

def half2 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ 3 / 2 ≤ s + t + r ∧ x = pt o a b c s t r}

/-- The point reflection through the centre `o + (a + b + c) / 2`. -/
noncomputable def refl (o a b c : V) (x : V) : V := (2 : ℝ) • (o + (1 / 2 : ℝ) • (a + b + c)) - x

theorem par_eq_union (o a b c : V) : par o a b c = half1 o a b c ∪ half2 o a b c := by
  ext x; constructor
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, rfl⟩
    by_cases h : s + t + r ≤ 3 / 2
    · exact Or.inl ⟨s, t, r, h1, h3, h5, h, h2, h4, h6, rfl⟩
    · exact Or.inr ⟨s, t, r, h1, h2, h3, h4, h5, h6, by linarith, rfl⟩
  · rintro (⟨s, t, r, h1, h3, h5, -, h2, h4, h6, rfl⟩ | ⟨s, t, r, h1, h2, h3, h4, h5, h6, -, rfl⟩)
    · exact ⟨s, t, r, h1, h2, h3, h4, h5, h6, rfl⟩
    · exact ⟨s, t, r, h1, h2, h3, h4, h5, h6, rfl⟩

theorem refl_pt (o a b c : V) (s t r : ℝ) : refl o a b c (pt o a b c s t r) = pt o a b c (1 - s) (1 - t) (1 - r) := by
  simp only [refl, pt]; module

/-- **The second half is the point reflection of the first** (so the two are congruent). -/
theorem half2_eq_refl (o a b c : V) : half2 o a b c = refl o a b c '' half1 o a b c := by
  ext x; constructor
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    refine ⟨pt o a b c (1 - s) (1 - t) (1 - r), ⟨1 - s, 1 - t, 1 - r, by linarith, by linarith, by linarith, by linarith,
      by linarith, by linarith, by linarith, rfl⟩, ?_⟩
    rw [refl_pt]; simp only [sub_sub_cancel]
  · rintro ⟨y, ⟨s, t, r, h1, h3, h5, h7, h2, h4, h6, rfl⟩, rfl⟩
    rw [refl_pt]
    exact ⟨1 - s, 1 - t, 1 - r, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, rfl⟩

/-- **The halves do not overlap inside**: with independent edges, no point has parameters strictly on both sides of the cut. -/
theorem halves_disjoint (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {s t r s' t' r' : ℝ} (h : pt o a b c s t r = pt o a b c s' t' r') (h1 : s + t + r < 3 / 2) (h2 : 3 / 2 < s' + t' + r') :
    False := by
  have h0 : pt o a b c s t r - pt o a b c s' t' r' = 0 := sub_eq_zero.mpr h
  have : (s - s') • a + (t - t') • b + (r - r') • c = 0 := by rw [← h0]; simp only [pt]; module
  obtain ⟨e1, e2, e3⟩ := hind _ _ _ this
  linarith

end DictoHeptahedra
