import Girard.Polar

/-!
# Girard's theorem, step 2: the wedge (lune)

The part of the unit ball inside a wedge of dihedral angle `α` (two half-spaces whose planes meet in a line through
the centre) is the fraction `α / 2π` of the ball:

* `volume_wedgeStd_ball`: for the wedge `wedgeStd α` about the third coordinate axis, by slicing the ball
  across the axis (Fubini) and the area of a sector of a disc (`Girard.Polar`);
* `volume_wedge_ball`: for every wedge `ℝ u + {b p + c q : b, c ≥ 0}` with `p, q ⊥ u`, of angle `angle p q`,
  by an orthonormal frame that carries it onto `wedgeStd (angle p q)` (a linear isometry keeps volume).
-/

open MeasureTheory Set Real Metric InnerProductGeometry
open scoped ENNReal RealInnerProductSpace

namespace Girard

/-- Euclidean 3-space (the same type as `GoldbergRevisited.Space`) -/
abbrev E3 := EuclideanSpace ℝ (Fin 3)

/-- the wedge of angle `α` about the third coordinate axis: the first two coordinates lie in `sector2 α` -/
def wedgeStd (α : ℝ) : Set E3 := {y | 0 ≤ y 1 ∧ 0 ≤ sin α * y 0 - cos α * y 1}

/-- the coordinates `y ↦ (y 2, (y 0, y 1))` -/
def split3 (y : E3) : ℝ × (ℝ × ℝ) := (y 2, (y 0, y 1))

theorem measurePreserving_split3 : MeasurePreserving split3 volume volume := by
  have h1 := EuclideanSpace.volume_preserving_symm_measurableEquiv_toLp (Fin 3)
  have h2 := volume_preserving_piFinSuccAbove (fun _ : Fin 3 => ℝ) 2
  have h3 := (MeasurePreserving.id (volume : Measure ℝ)).prod (volume_preserving_finTwoArrow ℝ)
  have h := h3.comp (h2.comp h1)
  convert h using 1
  funext y
  rfl

theorem mem_ball_zero_one_iff (y : E3) : y ∈ ball (0 : E3) 1 ↔ y 0 ^ 2 + y 1 ^ 2 + y 2 ^ 2 < 1 := by
  rw [mem_ball_zero_iff, EuclideanSpace.norm_eq, Fin.sum_univ_three]
  simp only [Real.norm_eq_abs, sq_abs]
  rw [sqrt_lt' one_pos, one_pow]

theorem measurableSet_wedgeStd (α : ℝ) : MeasurableSet (wedgeStd α) := by
  show MeasurableSet ({y : E3 | 0 ≤ y 1} ∩ {y | 0 ≤ sin α * y 0 - cos α * y 1})
  exact (measurableSet_le measurable_const (by fun_prop)).inter
    (measurableSet_le measurable_const (by fun_prop))

/-- **the standard wedge**: the wedge of angle `α` about the third axis holds `α / 2π` of the unit ball -/
theorem volume_wedgeStd_ball (α : ℝ) (hα0 : 0 < α) (hαπ : α < π) :
    volume (wedgeStd α ∩ ball (0 : E3) 1) = ENNReal.ofReal (α / (2 * π)) * volume (ball (0 : E3) 1) := by
  set TB : Set (ℝ × (ℝ × ℝ)) := {q | q.2.1 ^ 2 + q.2.2 ^ 2 + q.1 ^ 2 < 1} with hTB
  set TW : Set (ℝ × (ℝ × ℝ)) := {q | q.2 ∈ sector2 α ∧ q.2.1 ^ 2 + q.2.2 ^ 2 + q.1 ^ 2 < 1} with hTW
  have hTBm : MeasurableSet TB :=
    measurableSet_lt (f := fun q : ℝ × (ℝ × ℝ) => q.2.1 ^ 2 + q.2.2 ^ 2 + q.1 ^ 2) (by fun_prop) measurable_const
  have hTWm : MeasurableSet TW :=
    ((measurableSet_sector2 α).preimage measurable_snd).inter (measurableSet_lt (f := fun q : ℝ × (ℝ × ℝ) => q.2.1 ^ 2 + q.2.2 ^ 2 + q.1 ^ 2) (by fun_prop)
      measurable_const)
  have hB : ball (0 : E3) 1 = split3 ⁻¹' TB := by
    ext y; simp only [mem_ball_zero_one_iff, hTB, split3, mem_preimage, mem_ofPred_eq]
  have hW : wedgeStd α ∩ ball (0 : E3) 1 = split3 ⁻¹' TW := by
    ext y; simp only [mem_inter_iff, mem_ball_zero_one_iff, hTW, split3, mem_preimage, mem_ofPred_eq,
      wedgeStd, sector2]
  have sB : ∀ t : ℝ, Prod.mk t ⁻¹' TB = disc2 (1 - t ^ 2) := by
    intro t; ext p; simp only [hTB, disc2, mem_preimage, mem_ofPred_eq]
    constructor <;> intro h <;> linarith
  have sW : ∀ t : ℝ, Prod.mk t ⁻¹' TW = sector2 α ∩ disc2 (1 - t ^ 2) := by
    intro t; ext p; simp only [hTW, disc2, mem_preimage, mem_ofPred_eq, mem_inter_iff]
    constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨h1, by linarith⟩
  rw [hW, hB, measurePreserving_split3.measure_preimage hTWm.nullMeasurableSet,
    measurePreserving_split3.measure_preimage hTBm.nullMeasurableSet, Measure.volume_eq_prod,
    Measure.prod_apply hTWm, Measure.prod_apply hTBm]
  simp_rw [sW, sB, volume_sector2_disc2 α _ hα0 hαπ, volume_disc2]
  rw [← lintegral_const_mul _ (by fun_prop)]
  congr 1
  funext t
  rw [← ENNReal.ofReal_mul (div_nonneg hα0.le (by positivity))]
  congr 1
  field_simp

/-- the wedge with edge `u` spanned by `p` and `q`: the points `a u + b p + c q` with `b, c ≥ 0` -/
def wedge (u p q : E3) : Set E3 := {x | ∃ a b c : ℝ, 0 ≤ b ∧ 0 ≤ c ∧ x = a • u + b • p + c • q}

set_option maxHeartbeats 1000000 in
/-- **every wedge**: if `p` and `q` are perpendicular to `u ≠ 0` and make an angle strictly between `0` and `π`,
the wedge `ℝ u + {b p + c q : b, c ≥ 0}` holds the fraction `angle p q / 2π` of the unit ball -/
theorem volume_wedge_ball (u p q : E3) (hu : u ≠ 0) (hp : p ≠ 0) (hq : q ≠ 0) (hup : ⟪u, p⟫ = 0)
    (huq : ⟪u, q⟫ = 0) (h0 : 0 < angle p q) (hπ : angle p q < π) :
    volume (wedge u p q ∩ ball (0 : E3) 1) =
      ENNReal.ofReal (angle p q / (2 * π)) * volume (ball (0 : E3) 1) := by
  obtain ⟨α, hα⟩ : ∃ α, α = angle p q := ⟨_, rfl⟩
  rw [← hα] at h0 hπ ⊢
  have hs : 0 < sin α := sin_pos_of_pos_of_lt_pi h0 hπ
  have hnu : 0 < ‖u‖ := norm_pos_iff.mpr hu
  have hnp : 0 < ‖p‖ := norm_pos_iff.mpr hp
  have hnq : 0 < ‖q‖ := norm_pos_iff.mpr hq
  have hsc : sin α ^ 2 + cos α ^ 2 = 1 := sin_sq_add_cos_sq α
  have hpq : ⟪p, q⟫ = ‖p‖ * ‖q‖ * cos α := by
    rw [hα, cos_angle]; field_simp
  have hqp : ⟪q, p⟫ = ‖p‖ * ‖q‖ * cos α := by rw [real_inner_comm]; exact hpq
  have hpu : ⟪p, u⟫ = 0 := by rw [real_inner_comm]; exact hup
  have hqu : ⟪q, u⟫ = 0 := by rw [real_inner_comm]; exact huq
  have huu : ⟪u, u⟫ = ‖u‖ ^ 2 := real_inner_self_eq_norm_sq u
  have hpp : ⟪p, p⟫ = ‖p‖ ^ 2 := real_inner_self_eq_norm_sq p
  have hqq : ⟪q, q⟫ = ‖q‖ ^ 2 := real_inner_self_eq_norm_sq q
  -- the orthonormal frame `f0, f1, f2`: `f0` along `p`, `f1` in the plane of `p, q`, `f2` along the edge `u`
  obtain ⟨f0, hf0⟩ : ∃ f : E3, f = ‖p‖⁻¹ • p := ⟨_, rfl⟩
  obtain ⟨f1, hf1⟩ : ∃ f : E3, f = (sin α)⁻¹ • (‖q‖⁻¹ • q - cos α • f0) := ⟨_, rfl⟩
  obtain ⟨f2, hf2⟩ : ∃ f : E3, f = ‖u‖⁻¹ • u := ⟨_, rfl⟩
  have l0 : ∀ x, ⟪f0, x⟫ = ‖p‖⁻¹ * ⟪p, x⟫ := fun x => by rw [hf0, real_inner_smul_left]
  have l2 : ∀ x, ⟪f2, x⟫ = ‖u‖⁻¹ * ⟪u, x⟫ := fun x => by rw [hf2, real_inner_smul_left]
  have l1 : ∀ x, ⟪f1, x⟫ = (sin α)⁻¹ * (‖q‖⁻¹ * ⟪q, x⟫ - cos α * ⟪f0, x⟫) := fun x => by
    rw [hf1, real_inner_smul_left, inner_sub_left, real_inner_smul_left, real_inner_smul_left]
  have r0 : ∀ x, ⟪x, f0⟫ = ‖p‖⁻¹ * ⟪x, p⟫ := fun x => by rw [real_inner_comm, l0, real_inner_comm]
  have r1 : ∀ x, ⟪x, f1⟫ = (sin α)⁻¹ * (‖q‖⁻¹ * ⟪x, q⟫ - cos α * ⟪x, f0⟫) := fun x => by
    rw [real_inner_comm, l1, real_inner_comm, real_inner_comm f0]
  have r2 : ∀ x, ⟪x, f2⟫ = ‖u‖⁻¹ * ⟪x, u⟫ := fun x => by rw [real_inner_comm, l2, real_inner_comm]
  have f0u : ⟪f0, u⟫ = 0 := by rw [l0, hpu, mul_zero]
  have f0p : ⟪f0, p⟫ = ‖p‖ := by rw [l0, hpp]; field_simp
  have f0q : ⟪f0, q⟫ = ‖q‖ * cos α := by rw [l0, hpq]; field_simp
  have f1u : ⟪f1, u⟫ = 0 := by rw [l1, hqu, f0u]; ring
  have f1p : ⟪f1, p⟫ = 0 := by rw [l1, hqp, f0p]; field_simp; ring
  have f1q : ⟪f1, q⟫ = ‖q‖ * sin α := by
    rw [l1, hqq, f0q]; field_simp; nlinarith [hsc]
  have f2u : ⟪f2, u⟫ = ‖u‖ := by rw [l2, huu]; field_simp
  have f2p : ⟪f2, p⟫ = 0 := by rw [l2, hup, mul_zero]
  have f2q : ⟪f2, q⟫ = 0 := by rw [l2, huq, mul_zero]
  have f00 : ⟪f0, f0⟫ = 1 := by rw [r0, f0p]; field_simp
  have f01 : ⟪f0, f1⟫ = 0 := by rw [r1, f0q, r0, f0p]; field_simp; ring
  have f02 : ⟪f0, f2⟫ = 0 := by rw [r2, f0u, mul_zero]
  have f10 : ⟪f1, f0⟫ = 0 := by rw [r0, f1p, mul_zero]
  have f11 : ⟪f1, f1⟫ = 1 := by rw [r1, f1q, r0, f1p]; field_simp; ring
  have f12 : ⟪f1, f2⟫ = 0 := by rw [r2, f1u, mul_zero]
  have f20 : ⟪f2, f0⟫ = 0 := by rw [r0, f2p, mul_zero]
  have f21 : ⟪f2, f1⟫ = 0 := by rw [r1, f2q, r0, f2p]; ring
  have f22 : ⟪f2, f2⟫ = 1 := by rw [r2, f2u]; field_simp
  have nrm : ∀ f : E3, ⟪f, f⟫ = 1 → ‖f‖ = 1 := fun f hf => by
    have h := real_inner_self_eq_norm_sq f
    rw [hf] at h
    nlinarith [norm_nonneg f]
  have n0 := nrm f0 f00
  have n1 := nrm f1 f11
  have n2 := nrm f2 f22
  set e : Fin 3 → E3 := ![f0, f1, f2] with he
  have hon : Orthonormal ℝ e := by
    rw [orthonormal_iff_ite]
    intro i j
    fin_cases i <;> fin_cases j <;> simp [he, f00, f01, f02, f10, f11, f12, f20, f21, f22, n0, n1, n2]
  have h3 : Fintype.card (Fin 3) = Module.finrank ℝ E3 := by simp
  let b : OrthonormalBasis (Fin 3) ℝ E3 := OrthonormalBasis.mk hon (by
    rw [← coe_basisOfOrthonormalOfCardEqFinrank hon h3, (basisOfOrthonormalOfCardEqFinrank hon h3).span_eq])
  have hb : ∀ i, b i = e i := fun i => by simp [b, OrthonormalBasis.coe_mk]
  have hT : ∀ x i, b.repr x i = ⟪e i, x⟫ := fun x i => by rw [b.repr_apply_apply, hb]
  have hset : wedge u p q ∩ ball (0 : E3) 1 = b.repr ⁻¹' (wedgeStd α ∩ ball 0 1) := by
    ext x
    simp only [mem_inter_iff, mem_preimage, mem_ball_zero_iff, LinearIsometryEquiv.norm_map]
    refine and_congr_left fun _ => ?_
    simp only [wedgeStd, mem_ofPred_eq, hT, he, Matrix.cons_val_zero, Matrix.cons_val_one]
    constructor
    · rintro ⟨a, b', c, hb', hc, rfl⟩
      simp only [inner_add_right, real_inner_smul_right, f0u, f0p, f0q, f1u, f1p, f1q]
      constructor
      · have : a * 0 + b' * 0 + c * (‖q‖ * sin α) = c * (‖q‖ * sin α) := by ring
        rw [this]; exact mul_nonneg hc (mul_nonneg hnq.le hs.le)
      · have : sin α * (a * 0 + b' * ‖p‖ + c * (‖q‖ * cos α)) - cos α * (a * 0 + b' * 0 + c * (‖q‖ * sin α))
            = b' * (‖p‖ * sin α) := by ring
        rw [this]; exact mul_nonneg hb' (mul_nonneg hnp.le hs.le)
    · rintro ⟨h1, h2⟩
      have hx : x = ⟪f0, x⟫ • f0 + ⟪f1, x⟫ • f1 + ⟪f2, x⟫ • f2 := by
        conv_lhs => rw [← b.sum_repr' x]
        simp [Fin.sum_univ_three, hb, he]
      generalize ⟪f0, x⟫ = y0 at hx h1 h2 ⊢
      generalize ⟪f1, x⟫ = y1 at hx h1 h2 ⊢
      generalize ⟪f2, x⟫ = y2 at hx h1 h2 ⊢
      refine ⟨‖u‖⁻¹ * y2, ‖p‖⁻¹ * y0 - ‖p‖⁻¹ * (sin α)⁻¹ * cos α * y1, (sin α)⁻¹ * ‖q‖⁻¹ * y1, ?_, ?_, ?_⟩
      · have : ‖p‖⁻¹ * y0 - ‖p‖⁻¹ * (sin α)⁻¹ * cos α * y1 = (sin α * y0 - cos α * y1) / (‖p‖ * sin α) := by
          field_simp
        rw [this]; exact div_nonneg h2 (mul_pos hnp hs).le
      · exact mul_nonneg (mul_nonneg (inv_nonneg.2 hs.le) (inv_nonneg.2 hnq.le)) h1
      · rw [hx, hf1, hf0, hf2]
        module
  rw [hset, b.measurePreserving_repr.measure_preimage
    ((measurableSet_wedgeStd α).inter measurableSet_ball).nullMeasurableSet, volume_wedgeStd_ball α h0 hπ]

end Girard
