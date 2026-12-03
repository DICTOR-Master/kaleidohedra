module

public import Mathlib
public import DictoHeptahedra.Glue

@[expose] public section

/-!
# The octahedron body is the truncated octahedron (M4)

The octahedron with vertices `±3 e_i`, cut from its centre into 8 tetrahedra, one per face (signs `ε`); the steps of the
cone over face `ε` are `±2 e_i` (`octStep`). Each piece (the half `∑ tᵢ ≤ 3/2` of the cube with these edges: a half cube) is
the image of `piece 0`. The 8 pieces together are exactly the truncated octahedron `|xᵢ| ≤ 2`, `|x₀| + |x₁| + |x₂| ≤ 3`
(squares on `|xᵢ| = 2`, hexagons on `±x₀ ± x₁ ± x₂ = 3`; vertices the permutations of `(0, ±1, ±2)`), and two of them meet
only on a coordinate plane.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- The steps of the cone over the face of the octahedron with signs `ε` (`true`: negative). -/
noncomputable def octStep (ε : Fin 3 → Bool) (i : Fin 3) : Fin 3 → ℝ := Pi.single i (if ε i then -2 else 2)

/-- The truncated octahedron. -/
def truncOct : Set (Fin 3 → ℝ) := {x | (∀ i, |x i| ≤ 2) ∧ |x 0| + |x 1| + |x 2| ≤ 3}

lemma cmap_octStep (ε : Fin 3 → Bool) (y : Pt3) (i : Fin 3) :
    cmap (octStep ε) y i = (if ε i then -2 else 2) * y i := by
  rw [cmap_eq_sum, Fin.sum_univ_three]
  rcases fin3_cases i with rfl | rfl | rfl <;> simp [octStep] <;> ring

lemma piece0_bounds {y : Pt3} (hy : y ∈ piece 0) : (∀ i, 0 ≤ y i ∧ y i ≤ 1) ∧ y 0 + y 1 + y 2 ≤ 3 / 2 := by
  obtain ⟨hc, ht⟩ := hy
  have hb := fun i => cell_bounds hc i
  simp only [tsum, Pi.zero_apply, Int.cast_zero, sub_zero] at ht hb
  exact ⟨fun i => ⟨by simpa using (hb i).1, by simpa using (hb i).2⟩, ht⟩

lemma abs_sign_mul (b : Bool) {y : ℝ} (hy : 0 ≤ y) : |(if b then (-2 : ℝ) else 2) * y| = 2 * y := by
  cases b <;> simp [abs_mul, abs_of_nonneg hy]

/-- **The octahedron body is the truncated octahedron**: the union of the 8 half cubes. -/
theorem octBody : (⋃ ε : Fin 3 → Bool, cmap (octStep ε) '' piece 0) = truncOct := by
  ext x
  simp only [Set.mem_iUnion, Set.mem_image]
  constructor
  · rintro ⟨ε, y, hy, rfl⟩
    obtain ⟨hb, hs⟩ := piece0_bounds hy
    have h : ∀ i, |cmap (octStep ε) y i| = 2 * y i := fun i => by
      rw [cmap_octStep]; exact abs_sign_mul (ε i) (hb i).1
    refine ⟨fun i => ?_, ?_⟩
    · rw [h]; linarith [(hb i).2]
    · rw [h, h, h]; linarith
  · rintro ⟨hb, hs⟩
    refine ⟨fun i => decide (x i < 0), fun i => |x i| / 2, ⟨⟨?_, ?_, ?_⟩, ?_⟩, ?_⟩
    · have := hb 0; have := abs_nonneg (x 0); simp only [Pi.zero_apply, Int.cast_zero, zero_add]; constructor <;> linarith
    · have := hb 1; have := abs_nonneg (x 1); simp only [Pi.zero_apply, Int.cast_zero, zero_add]; constructor <;> linarith
    · have := hb 2; have := abs_nonneg (x 2); simp only [Pi.zero_apply, Int.cast_zero, zero_add]; constructor <;> linarith
    · simp only [tsum, Pi.zero_apply, Int.cast_zero, sub_zero]; linarith
    · funext i
      rw [cmap_octStep]
      beta_reduce
      by_cases h : x i < 0
      · rw [if_pos (by simpa using h), abs_of_neg h]; ring
      · rw [if_neg (by simpa using h), abs_of_nonneg (not_lt.mp h)]; ring

/-- Two different half cubes of the body meet only on a coordinate plane. -/
theorem octBody_disjoint {ε ε' : Fin 3 → Bool} (h : ε ≠ ε') {x : Fin 3 → ℝ}
    (hx : x ∈ cmap (octStep ε) '' piece 0) (hx' : x ∈ cmap (octStep ε') '' piece 0) : ∃ i, x i = 0 := by
  obtain ⟨i, hi⟩ := Function.ne_iff.mp h
  obtain ⟨y, hy, rfl⟩ := hx
  obtain ⟨y', hy', hyy⟩ := hx'
  have a := ((piece0_bounds hy).1 i).1
  have b := ((piece0_bounds hy').1 i).1
  have e := congrFun hyy i
  rw [cmap_octStep, cmap_octStep] at e
  refine ⟨i, ?_⟩
  rw [cmap_octStep]
  cases hε : ε i <;> cases hε' : ε' i
  · exact absurd (hε.trans hε'.symm) hi
  · rw [hε, hε'] at e; norm_num at e; norm_num; linarith
  · rw [hε, hε'] at e; norm_num at e; norm_num; linarith
  · exact absurd (hε.trans hε'.symm) hi

end DictoHeptahedraProof
