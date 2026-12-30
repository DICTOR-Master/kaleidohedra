module

public import Mathlib
public import HeptahedraLadder.QSymm
public import HeptahedraLadder.FreeDiag
public import HeptahedraLadder.Volumes
public import HeptahedraLadder.Prop5
public import HeptahedraLadder.Theorem3Bodies

@[expose] public section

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

/-! ### Third pass: Proposition 5 (corner route) and Theorem 3 -/

set_option maxRecDepth 100000 in
/-- **Control for Proposition 5 (corner route), D**: the non-membership check rejects a point of the body (the
endpoint `midP` of the pitted midpoint lies on a piece), so it is not vacuous. -/
theorem control_chk7_rejects_body_point_D :
    ¬ ∀ p, chk7 (BodyDataD.tet5 p) BodyDataD.midP (BodyDataD.certN p) (BodyDataD.certK p) = true := by
  decide +kernel

set_option maxRecDepth 100000 in
/-- **The same for C**, also as a `fail_if_success` block. -/
theorem control_chk7_rejects_body_point_C :
    ¬ ∀ p, chk7 (BodyDataC.tet5 p) BodyDataC.midP (BodyDataC.certN p) (BodyDataC.certK p) = true := by
  decide +kernel

/-- The C non-membership check of `midP` fails (a `fail_if_success` block, built only if it is rejected). -/
def chkMidPC : Prop := ∀ p, chk7 (BodyDataC.tet5 p) BodyDataC.midP (BodyDataC.certN p) (BodyDataC.certK p) = true

set_option maxRecDepth 100000 in
example : True := by
  fail_if_success
    have : chkMidPC := by
      unfold chkMidPC; decide +kernel
  trivial

/-- **Control for Proposition 5 (corner route)**: the O body (the truncated octahedron, Proposition 1) is convex;
pitting is what separates C, I, D from O. -/
theorem control_TO_convex : Convex ℝ TO := by
  intro x ⟨hx1, hx2⟩ y ⟨hy1, hy2⟩ a b ha hb hab
  have t : ∀ i, |(a • x + b • y) i| ≤ a * |x i| + b * |y i| := fun i => by
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    calc _ ≤ |a * x i| + |b * y i| := abs_add_le _ _
      _ = _ := by rw [abs_mul, abs_mul, abs_of_nonneg ha, abs_of_nonneg hb]
  refine ⟨fun i => ?_, ?_⟩
  · have := t i; nlinarith [hx1 i, hy1 i, abs_nonneg (x i), abs_nonneg (y i)]
  · have := t 0; have := t 1; have := t 2; nlinarith

lemma interior_Q_lt {x : R3} (hx : x ∈ interior Q) : x 0 + x 1 + x 2 < 3 / 2 := by
  obtain ⟨ε, hε, hb⟩ := Metric.isOpen_iff.1 isOpen_interior x hx
  have hm : x + (ε / 2) • one3 ∈ Q := by
    apply interior_subset; apply hb
    rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs,
      abs_of_pos (by linarith), show one3 = fun _ : Fin 3 => (1 : ℝ) from rfl, pi_norm_const, norm_one]; linarith
  have := hm.2; simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, one3] at this; linarith

lemma interior_Qbar_gt {x : R3} (hx : x ∈ interior Qbar) : 3 / 2 < x 0 + x 1 + x 2 := by
  obtain ⟨ε, hε, hb⟩ := Metric.isOpen_iff.1 isOpen_interior x hx
  have hm : x - (ε / 2) • one3 ∈ Qbar := by
    apply interior_subset; apply hb
    rw [Metric.mem_ball, dist_eq_norm, sub_sub_cancel_left, norm_neg, norm_smul, Real.norm_eq_abs,
      abs_of_pos (by linarith), show one3 = fun _ : Fin 3 => (1 : ℝ) from rfl, pi_norm_const, norm_one]; linarith
  have := hm.2; simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul, one3] at this; linarith

/-- **Control for Lemma (i)**: its hypotheses are met (the lemma is not vacuous): `Qbar` is closed and convex, its
interior misses that of `Q`, and `Q ∪ Qbar` is a parallelepiped (the unit cube). -/
theorem control_half_lemma_hypotheses :
    IsClosed Qbar ∧ Convex ℝ Qbar ∧ Disjoint (interior Q) (interior Qbar) ∧ IsParallelepiped (Q ∪ Qbar) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [Qbar_eq]
    exact (Homeomorph.subLeft (fun _ => (1 : ℝ))).isClosedMap _ Q_closed
  · intro x ⟨hx, sx⟩ y ⟨hy, sy⟩ a b ha hb hab
    refine ⟨fun i => ?_, ?_⟩
    · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      constructor
      · nlinarith [mul_nonneg ha (hx i).1, mul_nonneg hb (hy i).1]
      · nlinarith [mul_nonneg ha (sub_nonneg.2 (hx i).2), mul_nonneg hb (sub_nonneg.2 (hy i).2)]
    · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
      nlinarith [mul_nonneg ha (sub_nonneg.2 sx), mul_nonneg hb (sub_nonneg.2 sy)]
  · exact Set.disjoint_left.2 fun x h1 h2 => by linarith [interior_Q_lt h1, interior_Qbar_gt h2]
  · refine ⟨1, by simp, 0, ?_⟩
    ext x
    simp only [Matrix.one_mulVec, add_zero, Set.image_id', Set.mem_union, unitCube, Set.mem_setOf_eq]
    constructor
    · rintro (⟨h, -⟩ | ⟨h, -⟩) <;> exact h
    · intro h
      by_cases hs : x 0 + x 1 + x 2 ≤ 3 / 2
      · exact Or.inl ⟨h, hs⟩
      · exact Or.inr ⟨h, by linarith⟩

end HeptahedraLadder
