import Mathlib

/-!
# Girard's theorem, step 1: the area of a sector of a disc

In the plane `ℝ × ℝ`, the sector of angle `α` (`0 < α < π`) between the positive `x`-axis and the ray at angle `α`
is cut out by two half-planes (`sector2 α`). Its part inside the disc `x² + y² < c` has area `α c / 2`
(`volume_sector2_disc2`), and the disc itself has area `π c` (`volume_disc2`). Both by polar coordinates
(Mathlib's `lintegral_comp_polarCoord_symm`).
-/

open MeasureTheory Set Real
open scoped ENNReal

namespace Girard

/-- the planar sector of angle `α` from the positive `x`-axis, cut out by two half-planes -/
def sector2 (α : ℝ) : Set (ℝ × ℝ) := {p | 0 ≤ p.2 ∧ 0 ≤ sin α * p.1 - cos α * p.2}

/-- the open disc `x² + y² < c` -/
def disc2 (c : ℝ) : Set (ℝ × ℝ) := {p | p.1 ^ 2 + p.2 ^ 2 < c}

theorem measurableSet_sector2 (α : ℝ) : MeasurableSet (sector2 α) := by
  show MeasurableSet ({p : ℝ × ℝ | 0 ≤ p.2} ∩ {p | 0 ≤ sin α * p.1 - cos α * p.2})
  exact (measurableSet_le measurable_const measurable_snd).inter
    (measurableSet_le measurable_const (by fun_prop))

theorem measurableSet_disc2 (c : ℝ) : MeasurableSet (disc2 c) :=
  measurableSet_lt (by fun_prop) measurable_const

/-- `∫ r dr` over `(0, √c)` is `c / 2` -/
theorem lintegral_Ioo_sqrt (c : ℝ) (hc : 0 < c) :
    ∫⁻ r in Ioo 0 √c, ENNReal.ofReal r = ENNReal.ofReal (c / 2) := by
  rw [← ofReal_integral_eq_lintegral_ofReal]
  · congr 1
    rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le (sqrt_nonneg c), integral_id,
      sq_sqrt hc.le]
    ring
  · exact (continuous_id.integrableOn_Icc (a := 0) (b := √c)).mono_set Ioo_subset_Icc_self
  · exact (ae_restrict_mem measurableSet_Ioo).mono fun x hx => hx.1.le

/-- **area in polar coordinates of a set that is a box in `(r, θ)`** -/
theorem volume_polar_box (c : ℝ) (hc : 0 < c) (Θ : Set ℝ) (hΘm : MeasurableSet Θ)
    (hΘ : Θ ⊆ Ioo (-π) π) (S : Set (ℝ × ℝ)) (hSm : MeasurableSet S)
    (hS : ∀ r θ : ℝ, 0 < r → θ ∈ Ioo (-π) π → ((r * cos θ, r * sin θ) ∈ S ↔ r < √c ∧ θ ∈ Θ)) :
    volume S = ENNReal.ofReal (c / 2) * volume Θ := by
  have hbox : Ioo 0 √c ×ˢ Θ ⊆ polarCoord.target := by
    intro p hp
    exact ⟨hp.1.1, hΘ hp.2⟩
  have hboxm : MeasurableSet (Ioo 0 √c ×ˢ Θ) := measurableSet_Ioo.prod hΘm
  calc volume S = ∫⁻ p, S.indicator 1 p := (lintegral_indicator_one hSm).symm
    _ = ∫⁻ p in polarCoord.target, ENNReal.ofReal p.1 • S.indicator 1 (polarCoord.symm p) :=
        (lintegral_comp_polarCoord_symm _).symm
    _ = ∫⁻ p in polarCoord.target, (Ioo 0 √c ×ˢ Θ).indicator (fun p => ENNReal.ofReal p.1) p := by
        refine setLIntegral_congr_fun polarCoord.open_target.measurableSet fun p hp => ?_
        obtain ⟨r, θ⟩ := p
        have hr : 0 < r := hp.1
        have hθ : θ ∈ Ioo (-π) π := hp.2
        have key := hS r θ hr hθ
        simp only [polarCoord_symm_apply, smul_eq_mul]
        by_cases h : r < √c ∧ θ ∈ Θ
        · have h1 : (r * cos θ, r * sin θ) ∈ S := key.2 h
          have h2 : (r, θ) ∈ Ioo 0 √c ×ˢ Θ := ⟨⟨hr, h.1⟩, h.2⟩
          rw [indicator_of_mem h1, indicator_of_mem h2]
          simp
        · have h1 : (r * cos θ, r * sin θ) ∉ S := fun h' => h (key.1 h')
          have h2 : (r, θ) ∉ Ioo 0 √c ×ˢ Θ := fun h' => h ⟨h'.1.2, h'.2⟩
          rw [indicator_of_notMem h1, indicator_of_notMem h2]
          simp
    _ = ∫⁻ p in Ioo 0 √c ×ˢ Θ, ENNReal.ofReal p.1 := by
        rw [lintegral_indicator hboxm, Measure.restrict_restrict hboxm, inter_eq_left.mpr hbox]
    _ = ∫⁻ p in Ioo 0 √c ×ˢ Θ, ENNReal.ofReal p.1 * 1 := by simp
    _ = (∫⁻ r in Ioo 0 √c, ENNReal.ofReal r) * ∫⁻ _ in Θ, (1 : ℝ≥0∞) := by
        rw [Measure.volume_eq_prod, ← Measure.prod_restrict]
        exact lintegral_prod_mul (f := fun r => ENNReal.ofReal r) (g := fun _ => (1 : ℝ≥0∞))
          (by fun_prop) aemeasurable_const
    _ = ENNReal.ofReal (c / 2) * volume Θ := by
        rw [lintegral_Ioo_sqrt c hc, setLIntegral_const, one_mul]

theorem sq_add_sq_polar (r θ : ℝ) : (r * cos θ) ^ 2 + (r * sin θ) ^ 2 = r ^ 2 := by
  rw [mul_pow, mul_pow, ← mul_add, cos_sq_add_sin_sq, mul_one]

theorem lt_sqrt_iff_sq (r c : ℝ) (hr : 0 < r) : r ^ 2 < c ↔ r < √c :=
  (lt_sqrt hr.le).symm

/-- **the area of a sector of a disc**: the sector of angle `α` inside `x² + y² < c` has area `α c / 2` -/
theorem volume_sector2_disc2 (α c : ℝ) (hα0 : 0 < α) (hαπ : α < π) :
    volume (sector2 α ∩ disc2 c) = ENNReal.ofReal (α * c / 2) := by
  rcases le_or_gt c 0 with hc | hc
  · have : sector2 α ∩ disc2 c = ∅ := by
      ext p
      simp only [sector2, disc2, mem_inter_iff, mem_ofPred_eq, mem_empty_iff_false, iff_false, not_and,
        not_lt]
      intro _
      nlinarith [sq_nonneg p.1, sq_nonneg p.2]
    rw [this, measure_empty, ENNReal.ofReal_of_nonpos]
    nlinarith
  · rw [volume_polar_box c hc (Icc 0 α) measurableSet_Icc
      (fun θ hθ => ⟨by linarith [hθ.1, pi_pos], by linarith [hθ.2]⟩) _
      ((measurableSet_sector2 α).inter (measurableSet_disc2 c)), Real.volume_Icc, ← ENNReal.ofReal_mul
      (by linarith)]
    · congr 1; ring
    · intro r θ hr hθ
      simp only [sector2, disc2, mem_inter_iff, mem_ofPred_eq, sq_add_sq_polar, lt_sqrt_iff_sq r c hr,
        mem_Icc]
      have hs : sin α * (r * cos θ) - cos α * (r * sin θ) = r * sin (α - θ) := by
        rw [sin_sub]; ring
      rw [hs]
      constructor
      · rintro ⟨⟨h1, h2⟩, h3⟩
        have hθ0 : 0 ≤ θ := by
          by_contra hneg
          have := sin_neg_of_neg_of_neg_pi_lt (lt_of_not_ge hneg) hθ.1
          nlinarith
        have hθα : θ ≤ α := by
          by_contra hgt
          have hgt := lt_of_not_ge hgt
          have := sin_neg_of_neg_of_neg_pi_lt (by linarith : α - θ < 0) (by linarith [hθ.2])
          nlinarith
        exact ⟨h3, hθ0, hθα⟩
      · rintro ⟨h3, hθ0, hθα⟩
        refine ⟨⟨?_, ?_⟩, h3⟩
        · exact mul_nonneg hr.le (sin_nonneg_of_nonneg_of_le_pi hθ0 (by linarith [hθ.2]))
        · exact mul_nonneg hr.le (sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith))

/-- **the area of a disc**: `x² + y² < c` has area `π c` -/
theorem volume_disc2 (c : ℝ) : volume (disc2 c) = ENNReal.ofReal (π * c) := by
  rcases le_or_gt c 0 with hc | hc
  · have : disc2 c = ∅ := by
      ext p
      simp only [disc2, mem_ofPred_eq, mem_empty_iff_false, iff_false, not_lt]
      nlinarith [sq_nonneg p.1, sq_nonneg p.2]
    rw [this, measure_empty, ENNReal.ofReal_of_nonpos]
    nlinarith [pi_pos]
  · rw [volume_polar_box c hc (Ioo (-π) π) measurableSet_Ioo subset_rfl _ (measurableSet_disc2 c),
      Real.volume_Ioo, ← ENNReal.ofReal_mul (by linarith)]
    · congr 1; ring
    · intro r θ hr hθ
      simp only [disc2, mem_ofPred_eq, sq_add_sq_polar, lt_sqrt_iff_sq r c hr]
      exact ⟨fun h => ⟨h, hθ⟩, fun h => h.1⟩

end Girard
