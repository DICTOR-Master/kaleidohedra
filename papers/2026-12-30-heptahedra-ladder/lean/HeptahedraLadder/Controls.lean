import Mathlib
import HeptahedraLadder.QSymm
import HeptahedraLadder.FreeDiag
import HeptahedraLadder.Volumes
import HeptahedraLadder.Prop5

/-!
# Negative controls for the second Lean pass of "From Cube to C60"

Each control is a statement that must fail, checked two ways: as a proved negation, and (where a tactic could be
fooled) as a `fail_if_success` block, which builds only if the wrong statement is rejected.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set MeasureTheory Matrix

/-- **Control for `symm_Q_eq_perm`**: the point reflection `x ↦ (1,1,1) − x`, an isometry of the unit cube, is
not a symmetry of `Q` (it takes `Q` to the other half). -/
theorem control_reflection_not_symm_Q :
    (fun x => (-1 : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ x + (fun _ => 1)) '' Q ≠ Q := by
  rw [← Qc_eq_image]
  intro h
  have : (fun _ => 1 : R3) ∈ Qc := ⟨fun _ => ⟨by norm_num, le_refl _⟩, by norm_num⟩
  rw [h] at this
  have := this.2; norm_num at this

/-- **Control for the volumes**: `Q` does not have volume `1` (nor does any half have the volume of its cube). -/
theorem control_volume_Q_ne_one : volume Q ≠ ENNReal.ofReal 1 := by
  rw [volume_Q]; intro h
  have := (ENNReal.ofReal_eq_ofReal_iff (by norm_num) (by norm_num)).mp h
  norm_num at this

/-- **Control for `outer_one_eighth`**: an outer half is not one quarter of its truncated octahedron. -/
theorem control_not_one_quarter (s : Fin 3 → Bool) :
    4 * volume (halfZ (mS s) (vS s)) ≠ volume (TOat (vS s)) := by
  rw [volume_halfZ (vS_corner s), volume_TOat, ← ENNReal.ofReal_ofNat, ← ENNReal.ofReal_mul (by norm_num)]
  intro h
  have := (ENNReal.ofReal_eq_ofReal_iff (by norm_num) (by norm_num)).mp h
  norm_num at this

/-- **Control for Proposition 5**: the T parallelepiped has a fourth vector (`fourth_T`), so the norm test of
`no_fourth_of_norms` cannot apply to it: its three edge norms are equal. -/
theorem control_T_norms_equal : dotR (tPar 0) (tPar 0) = dotR (tPar 1) (tPar 1) := by
  norm_num [tPar, dotR]

theorem control_T_not_excluded : ¬ ∀ w, ¬ FourthVector tPar w := fun h => h _ fourth_T

example : True := by
  fail_if_success (have : dotR (tPar 0) (tPar 0) ≠ dotR (tPar 1) (tPar 1) := by norm_num [tPar, dotR])
  trivial

/-- **Control for Proposition 5, I**: the norm test alone does not exclude the I parallelepiped (all its edges
have length `√(φ + 2)`): the proof of `no_fourth_I` needs the dot products. -/
example : True := by
  fail_if_success (have : dotR (iPar 0) (iPar 0) ≠ dotR (iPar 1) (iPar 1) := by norm_num [iPar, dotR])
  trivial

/-- **Control for Proposition 3**: the box family is not closed under every lattice translation: the box at the
origin moved by `(1,1,0)` (not in `B`) is no box. -/
theorem control_box_shift_not_box (i j k : ℤ) :
    box i j k ≠ (fun x => x + castZ ![1, 1, 0]) '' box 0 0 0 := by
  intro h
  have hp : (![1, 1, 1 / 2] : R3) ∈ box i j k := by
    rw [h]; refine ⟨![0, 0, 1 / 2], ?_, ?_⟩
    · refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num
    · funext l; fin_cases l <;> simp [castZ]
  have hq : (![3, 3, 1 / 2] : R3) ∈ box i j k := by
    rw [h]; refine ⟨![2, 2, 1 / 2], ?_, ?_⟩
    · refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num
    · funext l; fin_cases l <;> norm_num [castZ]
  obtain ⟨a1, -, -, -, a5, a6⟩ := hp
  obtain ⟨-, b2, -, -, -, -⟩ := hq
  norm_num at a1 a5 a6 b2
  have e2 : ((k : ℤ) : ℝ) < 1 := by linarith
  have e3 : ((-1 : ℤ) : ℝ) < k := by push_cast; linarith
  have f2 : k < 1 := by exact_mod_cast e2
  have f3 : -1 < k := by exact_mod_cast e3
  have e1 : ((2 * i + k : ℤ) : ℝ) ≤ ((1 : ℤ) : ℝ) := by push_cast; linarith
  have e4 : ((3 : ℤ) : ℝ) ≤ ((2 * i + k + 2 : ℤ) : ℝ) := by push_cast; linarith
  have f1 : 2 * i + k ≤ 1 := by exact_mod_cast e1
  have f4 : 3 ≤ 2 * i + k + 2 := by exact_mod_cast e4
  omega

/-- **Control for Theorem 2 (T part)**: the T pieces of `R4` are pieces of the pair-hull tiling (the
regrouping test of `rd_not_regrouping` is passed by `R4`'s own halves). -/
theorem control_R4_halves_in_hull (b : Bool) : tHalf 3 b ∈ hullPieces :=
  ⟨0, B.zero_mem, b, by
    have h0 : castZ 0 = 0 := by funext l; simp [castZ]
    ext x; simp [h0]⟩

end HeptahedraLadder
