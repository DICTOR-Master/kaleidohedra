/-
Debrunner's theorem: two solids that show the hypotheses and the conclusion are not empty conditions.

* **The cube tiles space** (`cube_isTiling`): the cube `cubeSet (1/2) = [-1/2, 1/2]³` of the Dehn Canon and its
  translates by the integer vectors (`intShift`, the translation of DICTO's Goldberg Revisited entries) form a
  tiling in the sense of `IsTiling`: a convex body, countably many copies, covering space (round each coordinate),
  with pairwise disjoint interiors (two different integer translates differ by at least 1 in some coordinate),
  locally finite (a bounded set meets the translates by integer vectors in a box only).
* **The regular tetrahedron does not** (`tetra_not_isTiling`): its Dehn invariant is not zero (the canon's
  `dehnSet_tetra_ne_zero`), so by `debrunner` no family of isometric copies of it tiles space.

No `sorry`, no new axioms.  With Claude (Anthropic).
-/
module

public import Debrunner.Main
public import DehnCanon.Dehn3Solids
public import DehnCanon.Dehn4Similar

@[expose] public section

open scoped RealInnerProductSpace
open Set Metric DehnCanon.Library

namespace Debrunner

/-- the translation of space by the integer vector `x` -/
noncomputable def intShift (x : Fin 3 → ℤ) : Space ≃ᵃⁱ[ℝ] Space :=
  AffineIsometryEquiv.constVAdd ℝ Space (WithLp.toLp 2 fun i => (x i : ℝ))

lemma intShift_apply (z : Fin 3 → ℤ) (y : Space) (i : Fin 3) : intShift z y i = (z i : ℝ) + y i := by
  simp [intShift]

lemma mem_cubeSet_iff {s : ℝ} {x : R3} : x ∈ cubeSet s ↔ ∀ i, |x i| ≤ s := by
  constructor
  · intro hx i
    have h1 : ⟪cubeN (i, true), x⟫ ≤ s := hx (i, true)
    have h2 : ⟪cubeN (i, false), x⟫ ≤ s := hx (i, false)
    rw [inner_cubeN] at h1 h2
    simp only [ite_true, Bool.false_eq_true, ite_false] at h1 h2
    exact abs_le.2 ⟨by linarith, h1⟩
  · intro hx p
    show ⟪cubeN p, x⟫ ≤ s
    rw [inner_cubeN]
    have h := abs_le.1 (hx p.1)
    split_ifs <;> linarith [h.1, h.2]

lemma mem_intShift_cube {s : ℝ} {z : Fin 3 → ℤ} {y : Space} :
    y ∈ intShift z '' cubeSet s ↔ ∀ i, |y i - z i| ≤ s := by
  constructor
  · rintro ⟨x, hx, rfl⟩ i
    rw [intShift_apply, add_sub_cancel_left]
    exact mem_cubeSet_iff.1 hx i
  · intro hy
    refine ⟨intShift (-z) y, mem_cubeSet_iff.2 fun i => ?_, ?_⟩
    · rw [intShift_apply, Pi.neg_apply, Int.cast_neg, neg_add_eq_sub]
      exact hy i
    · ext i
      rw [intShift_apply, intShift_apply, Pi.neg_apply, Int.cast_neg]
      ring

lemma isConvexBody_cube : IsConvexBody (cubeSet (1 / 2)) := by
  refine ⟨Metric.isCompact_of_isClosed_isBounded (isPoly_cube _).isClosed (isPoly_cube _).1,
    (isPoly_cube _).convex, ⟨0, mem_interior.2 ⟨ball 0 (1 / 2), fun x hx => ?_, isOpen_ball,
    mem_ball_self (by norm_num)⟩⟩⟩
  refine mem_cubeSet_iff.2 fun i => ?_
  have h1 : ‖x i‖ ≤ ‖x‖ := PiLp.norm_apply_le x i
  have h2 : ‖x‖ < 1 / 2 := mem_ball_zero_iff.1 hx
  rw [Real.norm_eq_abs] at h1
  linarith

lemma cube_cover : (⋃ z, intShift z '' cubeSet (1 / 2)) = univ := by
  refine eq_univ_of_forall fun y => mem_iUnion.2 ⟨fun i => round (y i), mem_intShift_cube.2 fun i => ?_⟩
  exact abs_sub_round (y i)

/-- A point of the interior of a translated cube is at distance less than `1/2` from the centre in every
coordinate. -/
lemma interior_intShift_cube {z : Fin 3 → ℤ} {y : Space} (hy : y ∈ interior (intShift z '' cubeSet (1 / 2)))
    (i : Fin 3) : |y i - z i| < 1 / 2 := by
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.1 (mem_interior_iff_mem_nhds.1 hy)
  set e : Space := PiLp.single 2 i (1 : ℝ) with he
  have hen : ‖(ε / 2) • e‖ = ε / 2 := by
    rw [norm_smul, he, PiLp.norm_single, norm_one, mul_one, Real.norm_eq_abs, abs_of_pos (by linarith)]
  have hp : y + (ε / 2) • e ∈ intShift z '' cubeSet (1 / 2) :=
    hball (by rw [mem_ball, dist_self_add_left, hen]; linarith)
  have hm : y + -((ε / 2) • e) ∈ intShift z '' cubeSet (1 / 2) :=
    hball (by rw [mem_ball, dist_self_add_left, norm_neg, hen]; linarith)
  have h1 := abs_le.1 (mem_intShift_cube.1 hp i)
  have h2 := abs_le.1 (mem_intShift_cube.1 hm i)
  have hei : e i = 1 := by simp [he]
  simp only [PiLp.add_apply, PiLp.smul_apply, PiLp.neg_apply, hei, smul_eq_mul, mul_one] at h1 h2
  exact abs_lt.2 ⟨by linarith, by linarith⟩

lemma cube_disjoint : Pairwise fun z w : Fin 3 → ℤ =>
    Disjoint (interior (intShift z '' cubeSet (1 / 2))) (interior (intShift w '' cubeSet (1 / 2))) := by
  intro z w hzw
  refine Set.disjoint_left.2 fun y hz hw => ?_
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hzw
  have h1 := abs_lt.1 (interior_intShift_cube hz i)
  have h2 := abs_lt.1 (interior_intShift_cube hw i)
  have h3 : (1 : ℝ) ≤ |(z i : ℝ) - w i| := by
    have := Int.one_le_abs (sub_ne_zero.2 hi)
    exact_mod_cast this
  rcases abs_cases ((z i : ℝ) - w i) with ⟨h, _⟩ | ⟨h, _⟩ <;> rw [h] at h3 <;> linarith

lemma cube_locallyFinite (B : Set Space) (hB : Bornology.IsBounded B) :
    {z : Fin 3 → ℤ | (intShift z '' cubeSet (1 / 2) ∩ B).Nonempty}.Finite := by
  obtain ⟨R, hR⟩ := hB.subset_closedBall 0
  refine (Set.Finite.pi (t := fun _ : Fin 3 => Icc (-(⌈R⌉ + 1)) (⌈R⌉ + 1)) fun _ => finite_Icc _ _).subset ?_
  rintro z ⟨y, hyC, hyB⟩ i _
  have h1 := abs_le.1 (mem_intShift_cube.1 hyC i)
  have h2 : ‖y i‖ ≤ ‖y‖ := PiLp.norm_apply_le y i
  have h3 : ‖y‖ ≤ R := mem_closedBall_zero_iff.1 (hR hyB)
  rw [Real.norm_eq_abs] at h2
  have h4 := abs_le.1 (h2.trans h3)
  have hc := Int.le_ceil R
  have hu : (z i : ℝ) ≤ ((⌈R⌉ + 1 : ℤ) : ℝ) := by push_cast; linarith
  have hl : ((-(⌈R⌉ + 1) : ℤ) : ℝ) ≤ (z i : ℝ) := by push_cast; linarith
  exact ⟨by exact_mod_cast hl, by exact_mod_cast hu⟩

/-- **The cube tiles space**: the translates of `[-1/2, 1/2]³` by the integer vectors form a tiling in the sense
of `IsTiling`. -/
theorem cube_isTiling : IsTiling (cubeSet (1 / 2)) intShift :=
  ⟨isConvexBody_cube, inferInstance, cube_cover, cube_disjoint, cube_locallyFinite⟩

/-- **The regular tetrahedron does not tile space**: no family of isometric copies of `tetraSet` is a tiling
(its Dehn invariant is not zero). -/
theorem tetra_not_isTiling {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) : ¬ IsTiling tetraSet g :=
  fun h => dehnSet_tetra_ne_zero (debrunner h isPoly_tetra)

end Debrunner
