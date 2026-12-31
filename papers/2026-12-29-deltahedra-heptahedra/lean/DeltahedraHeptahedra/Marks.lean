/-
The heptahedra of the deltahedra: the combinatorial part of Proposition 4 (1 January 2027).

Proposition 4 of the paper: if all the pieces from an inner point `Q` are congruent, the distances from `Q` mark the
vertices in one of three ways: (i) one mark; (ii) two marks, with exactly one vertex of the odd mark in every face;
(iii) three marks, all three in every face. For the snub disphenoid J84, the triaugmented triangular prism J51 and
the gyroelongated square bipyramid J17, this module proves on their face lists that (ii) and (iii) are impossible:

* `j84_no_odd_marking`, `j51_no_odd_marking`, `j17_no_odd_marking`: no set of vertices meets every face in exactly
  one vertex (all 2^V markings, by `decide`);
* `j84_no_three_marking`, `j51_no_three_marking`, `j17_no_three_marking`: no marking with three values has all
  three in every face (round a vertex in five faces the neighbours would alternate between two values on a cycle of
  length five).

Not here (by hand in the paper): that the face lists are those of the solids (they are the face lists of the
study's exact coordinates, `results/geometry.json`), Lemma 3 (a) which gives the three ways, and case (i).
With Claude (Anthropic).
-/
import Mathlib

namespace DeltaHepta.Marks

/-- A face, as its three vertices. -/
abbrev Face (V : ℕ) := Fin V × Fin V × Fin V

/-- Exactly one vertex of the face is marked. -/
def oneMarked {V : ℕ} (s : Fin V → Bool) (f : Face V) : Prop :=
  [s f.1, s f.2.1, s f.2.2].count true = 1

instance {V : ℕ} (s : Fin V → Bool) (f : Face V) : Decidable (oneMarked s f) := by
  unfold oneMarked; infer_instance

/-- The three vertices of the face carry three different values. -/
def rainbow {V : ℕ} (c : Fin V → Fin 3) (f : Face V) : Prop :=
  c f.1 ≠ c f.2.1 ∧ c f.1 ≠ c f.2.2 ∧ c f.2.1 ≠ c f.2.2

/-- The snub disphenoid J84: 8 vertices, 12 faces. -/
def j84Faces : List (Face 8) :=
  [(0, 2, 4), (0, 2, 6), (0, 3, 4), (0, 3, 7), (0, 6, 7), (1, 2, 5), (1, 2, 6), (1, 3, 5), (1, 3, 7), (1, 6, 7),
   (2, 4, 5), (3, 4, 5)]

/-- The triaugmented triangular prism J51: 9 vertices, 14 faces. -/
def j51Faces : List (Face 9) :=
  [(0, 1, 2), (0, 1, 6), (0, 2, 8), (0, 3, 6), (0, 3, 8), (1, 2, 7), (1, 4, 6), (1, 4, 7), (2, 5, 7), (2, 5, 8),
   (3, 4, 5), (3, 4, 6), (3, 5, 8), (4, 5, 7)]

/-- The gyroelongated square bipyramid J17: 10 vertices, 16 faces. -/
def j17Faces : List (Face 10) :=
  [(0, 1, 4), (0, 1, 8), (0, 2, 6), (0, 2, 8), (0, 4, 6), (1, 3, 7), (1, 3, 8), (1, 4, 7), (2, 3, 5), (2, 3, 8),
   (2, 5, 6), (3, 5, 7), (4, 6, 9), (4, 7, 9), (5, 6, 9), (5, 7, 9)]

/-- **J84 has no marking (ii)**: no set of vertices meets every face in exactly one vertex. -/
theorem j84_no_odd_marking : ∀ s : Fin 8 → Bool, ¬ ∀ f ∈ j84Faces, oneMarked s f := by decide +kernel

/-- **J51 has no marking (ii).** -/
theorem j51_no_odd_marking : ∀ s : Fin 9 → Bool, ¬ ∀ f ∈ j51Faces, oneMarked s f := by decide +kernel

/-- **J17 has no marking (ii).** -/
theorem j17_no_odd_marking : ∀ s : Fin 10 → Bool, ¬ ∀ f ∈ j17Faces, oneMarked s f := by decide +kernel

/-- **J84 has no marking (iii)**: vertex 0 lies in five faces, 024, 026, 034, 037, 067; round it the neighbours would alternate between
two values on a cycle of five. -/
theorem j84_no_three_marking (c : Fin 8 → Fin 3) : ¬ ∀ f ∈ j84Faces, rainbow c f := by
  intro h
  have h1 := h (0, 2, 4) (by decide); have h2 := h (0, 2, 6) (by decide); have h3 := h (0, 3, 4) (by decide)
  have h4 := h (0, 3, 7) (by decide); have h5 := h (0, 6, 7) (by decide)
  simp only [rainbow] at h1 h2 h3 h4 h5
  revert h1 h2 h3 h4 h5
  generalize c 0 = a; generalize c 2 = b₀; generalize c 3 = b₁; generalize c 4 = b₂
  generalize c 6 = b₃; generalize c 7 = b₄
  revert a b₀ b₁ b₂ b₃ b₄
  decide

/-- **J51 has no marking (iii)**: vertex 0 lies in five faces, 012, 016, 028, 036, 038; round it the neighbours would alternate between
two values on a cycle of five. -/
theorem j51_no_three_marking (c : Fin 9 → Fin 3) : ¬ ∀ f ∈ j51Faces, rainbow c f := by
  intro h
  have h1 := h (0, 1, 2) (by decide); have h2 := h (0, 1, 6) (by decide); have h3 := h (0, 2, 8) (by decide)
  have h4 := h (0, 3, 6) (by decide); have h5 := h (0, 3, 8) (by decide)
  simp only [rainbow] at h1 h2 h3 h4 h5
  revert h1 h2 h3 h4 h5
  generalize c 0 = a; generalize c 1 = b₀; generalize c 2 = b₁; generalize c 3 = b₂
  generalize c 6 = b₃; generalize c 8 = b₄
  revert a b₀ b₁ b₂ b₃ b₄
  decide

/-- **J17 has no marking (iii)**: vertex 0 lies in five faces, 014, 018, 026, 028, 046; round it the neighbours would alternate between
two values on a cycle of five. -/
theorem j17_no_three_marking (c : Fin 10 → Fin 3) : ¬ ∀ f ∈ j17Faces, rainbow c f := by
  intro h
  have h1 := h (0, 1, 4) (by decide); have h2 := h (0, 1, 8) (by decide); have h3 := h (0, 2, 6) (by decide)
  have h4 := h (0, 2, 8) (by decide); have h5 := h (0, 4, 6) (by decide)
  simp only [rainbow] at h1 h2 h3 h4 h5
  revert h1 h2 h3 h4 h5
  generalize c 0 = a; generalize c 1 = b₀; generalize c 2 = b₁; generalize c 4 = b₂
  generalize c 6 = b₃; generalize c 8 = b₄
  revert a b₀ b₁ b₂ b₃ b₄
  decide

end DeltaHepta.Marks
