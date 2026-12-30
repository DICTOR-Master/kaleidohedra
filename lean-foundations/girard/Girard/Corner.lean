import Girard.Cone
import GoldbergRevisited.TetraValues

/-!
# Girard's theorem at a corner of a tetrahedron, and Sommerville's fractions

* `spaceFraction K`: the fraction of space in a cone `K` with apex `0`, the volume of `K ∩ B(0,1)` over the
  volume of `B(0,1)`; `solidAngle K = 3 vol(K ∩ B(0,1))`, which for a measurable cone is the area that `K` cuts out
  of the unit sphere under Mathlib's surface measure `Measure.toSphere` (`solidAngle_eq_sphere`); the whole
  sphere is `4π` (`solidAngle_univ`).
* `girard`: for a tetrahedron `A B C D` whose three edges at `A` are linearly independent, the corner cone at `A`
  holds the fraction `cornerExcess A B C D / 4π` of space; `girard_solidAngle`: its solid angle is the spherical
  excess `cornerExcess A B C D` (the sum of the three dihedral angles at `A` minus `π`), with `cornerExcess` and
  `dihedral` the definitions of the tetrahedra paper (`GoldbergRevisited.Statement`, imported, not copied).
  `girard_sphere`: the same as an area on the unit sphere.
* Controls: the octant has excess `π/2` and fraction `1/8` (`octant_excess`, `octant_spaceFraction`); with the
  excess taken wrongly as the sum minus `π/2` the formula fails (`octant_wrongExcess_fails`).
* The bridge: Sommerville's solid angles of No. 1 (`1/24` at each corner) and of No. 2 (`1/48, 1/24, 1/8, 1/48`),
  proved in the tetrahedra library for the excess (`GoldbergRevisited.so1_excess`, `so2_excess`), are the
  fractions of space of the corner cones (`sommerville1_spaceFractions`, `sommerville2_spaceFractions`).
-/

open MeasureTheory Set Real Metric InnerProductGeometry
open scoped ENNReal RealInnerProductSpace Pointwise

namespace Girard

open GoldbergRevisited (Space edgePerp dihedral cornerExcess)

/-- the corner cone of the tetrahedron `A B C D` at `A`, moved to the origin: the non-negative combinations of
the three edge vectors `B - A`, `C - A`, `D - A` -/
def cornerCone (A B C D : Space) : Set Space := cone3 (B - A) (C - A) (D - A)

/-- **the fraction of space** in a cone `K` with apex `0`: the volume of `K ∩ B(0,1)` over that of `B(0,1)` -/
noncomputable def spaceFraction (K : Set Space) : ℝ :=
  (volume (K ∩ ball (0 : Space) 1)).toReal / (volume (ball (0 : Space) 1)).toReal

/-- **the solid angle** of a cone `K` with apex `0`: three times the volume of `K ∩ B(0,1)` -/
noncomputable def solidAngle (K : Set Space) : ℝ := 3 * (volume (K ∩ ball (0 : Space) 1)).toReal

theorem volume_ball_toReal : (volume (ball (0 : Space) 1)).toReal = 4 * π / 3 := by
  rw [EuclideanSpace.volume_ball_fin_three, ENNReal.toReal_mul, ENNReal.toReal_pow,
    ENNReal.toReal_ofReal zero_le_one, ENNReal.toReal_ofReal (by positivity)]
  ring

/-- the whole of space has solid angle `4π` and fraction `1` -/
theorem solidAngle_univ : solidAngle univ = 4 * π ∧ spaceFraction univ = 1 := by
  unfold solidAngle spaceFraction
  rw [univ_inter, volume_ball_toReal]
  constructor
  · ring
  · have : (0 : ℝ) < π := pi_pos
    field_simp

/-- the solid angle is `4π` times the fraction of space -/
theorem solidAngle_eq (K : Set Space) : solidAngle K = 4 * π * spaceFraction K := by
  unfold solidAngle spaceFraction
  rw [volume_ball_toReal]
  have : (0 : ℝ) < π := pi_pos
  field_simp

/-- **Girard's theorem at a corner of a tetrahedron**: the corner cone at `A` holds the fraction
`cornerExcess A B C D / 4π` of space -/
theorem girard (A B C D : Space) (h : LinearIndependent ℝ ![B - A, C - A, D - A]) :
    spaceFraction (cornerCone A B C D) = cornerExcess A B C D / (4 * π) := by
  have hg := girard_cone _ _ _ h
  unfold ballVol at hg
  unfold spaceFraction cornerCone cornerExcess dihedral
  rw [hg]
  have hV : (volume (ball (0 : Space) 1)).toReal ≠ 0 := by rw [volume_ball_toReal]; positivity
  field_simp

/-- **Girard's theorem, as a solid angle**: the solid angle of the corner at `A` is the spherical excess -/
theorem girard_solidAngle (A B C D : Space) (h : LinearIndependent ℝ ![B - A, C - A, D - A]) :
    solidAngle (cornerCone A B C D) = cornerExcess A B C D := by
  rw [solidAngle_eq, girard A B C D h]
  have : (0 : ℝ) < π := pi_pos
  field_simp

/-- three vectors with non-zero determinant are linearly independent -/
theorem linIndep_of_det (u v w : Space)
    (hd : u 0 * (v 1 * w 2 - v 2 * w 1) - u 1 * (v 0 * w 2 - v 2 * w 0) + u 2 * (v 0 * w 1 - v 1 * w 0) ≠ 0) :
    LinearIndependent ℝ ![u, v, w] := by
  rw [Fintype.linearIndependent_iff]
  intro g hg
  have e : ∀ j : Fin 3, g 0 * u j + g 1 * v j + g 2 * w j = 0 := by
    intro j
    have := congrArg (fun z : Space => z j) hg
    simpa [Fin.sum_univ_three] using this
  have e0 := e 0
  have e1 := e 1
  have e2 := e 2
  have h0 : g 0 * (u 0 * (v 1 * w 2 - v 2 * w 1) - u 1 * (v 0 * w 2 - v 2 * w 0) +
      u 2 * (v 0 * w 1 - v 1 * w 0)) = 0 := by
    linear_combination (v 1 * w 2 - v 2 * w 1) * e0 + (v 2 * w 0 - v 0 * w 2) * e1 +
      (v 0 * w 1 - v 1 * w 0) * e2
  have h1 : g 1 * (u 0 * (v 1 * w 2 - v 2 * w 1) - u 1 * (v 0 * w 2 - v 2 * w 0) +
      u 2 * (v 0 * w 1 - v 1 * w 0)) = 0 := by
    linear_combination (w 1 * u 2 - w 2 * u 1) * e0 + (w 2 * u 0 - w 0 * u 2) * e1 +
      (w 0 * u 1 - w 1 * u 0) * e2
  have h2 : g 2 * (u 0 * (v 1 * w 2 - v 2 * w 1) - u 1 * (v 0 * w 2 - v 2 * w 0) +
      u 2 * (v 0 * w 1 - v 1 * w 0)) = 0 := by
    linear_combination (u 1 * v 2 - u 2 * v 1) * e0 + (u 2 * v 0 - u 0 * v 2) * e1 +
      (u 0 * v 1 - u 1 * v 0) * e2
  intro i
  fin_cases i
  · exact (mul_eq_zero.mp h0).resolve_right hd
  · exact (mul_eq_zero.mp h1).resolve_right hd
  · exact (mul_eq_zero.mp h2).resolve_right hd



/-! ### The solid angle is the area cut out of the unit sphere -/

/-- **the solid angle is an area on the sphere**: for a measurable cone `K` with apex `0`, `3 vol(K ∩ B(0,1))`
is the measure of `K ∩ S²` under Mathlib's surface measure on the unit sphere (`Measure.toSphere`) -/
theorem solidAngle_eq_sphere (K : Set Space) (hK : MeasurableSet K)
    (hcone : ∀ t : ℝ, 0 < t → ∀ x ∈ K, t • x ∈ K) :
    solidAngle K = (volume.toSphere {y : sphere (0 : Space) 1 | (y : Space) ∈ K}).toReal := by
  have hs : MeasurableSet {y : sphere (0 : Space) 1 | (y : Space) ∈ K} := measurable_subtype_coe hK
  rw [Measure.toSphere_apply' volume hs, finrank_euclideanSpace_fin]
  have hset : Ioo (0 : ℝ) 1 • (Subtype.val '' {y : sphere (0 : Space) 1 | (y : Space) ∈ K}) =
      (K ∩ ball (0 : Space) 1) \ {0} := by
    ext x
    simp only [Set.mem_smul, mem_image, mem_ofPred_eq, mem_diff, mem_inter_iff, mem_ball_zero_iff,
      mem_singleton_iff, mem_Ioo]
    constructor
    · rintro ⟨r, ⟨hr0, hr1⟩, _, ⟨y, hy, rfl⟩, rfl⟩
      have hy1 : ‖(y : Space)‖ = 1 := by simp
      refine ⟨⟨hcone r hr0 _ hy, ?_⟩, ?_⟩
      · rw [norm_smul, hy1, Real.norm_eq_abs, abs_of_pos hr0, mul_one]; exact hr1
      · intro h0
        have := congrArg norm h0
        rw [norm_smul, hy1, Real.norm_eq_abs, abs_of_pos hr0, mul_one, norm_zero] at this
        linarith
    · rintro ⟨⟨hxK, hx1⟩, hx0⟩
      have hn : 0 < ‖x‖ := norm_pos_iff.mpr hx0
      refine ⟨‖x‖, ⟨hn, hx1⟩, ‖x‖⁻¹ • x, ⟨⟨‖x‖⁻¹ • x, ?_⟩, hcone _ (inv_pos.mpr hn) x hxK, rfl⟩, ?_⟩
      · rw [mem_sphere_zero_iff_norm, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hn),
          inv_mul_cancel₀ hn.ne']
      · rw [smul_smul, mul_inv_cancel₀ hn.ne', one_smul]
  rw [hset, measure_diff_null (measure_singleton 0), solidAngle, ENNReal.toReal_mul]
  norm_num

/-- the corner cone is closed under positive scaling -/
theorem cornerCone_smul (A B C D : Space) (t : ℝ) (ht : 0 < t) (x : Space) (hx : x ∈ cornerCone A B C D) :
    t • x ∈ cornerCone A B C D := by
  obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := hx
  exact ⟨t * a, t * b, t * c, mul_nonneg ht.le ha, mul_nonneg ht.le hb, mul_nonneg ht.le hc, by module⟩

/-- the corner cone of three linearly independent edges is measurable (it is cut out by three half-spaces) -/
theorem measurableSet_cornerCone (A B C D : Space) (h : LinearIndependent ℝ ![B - A, C - A, D - A]) :
    MeasurableSet (cornerCone A B C D) := by
  set u := B - A
  set v := C - A
  set w := D - A
  set Bs := basisOfLinearIndependentOfCardEqFinrank h (by simp)
  have hB : ⇑Bs = ![u, v, w] := coe_basisOfLinearIndependentOfCardEqFinrank h _
  have hB0 : Bs 0 = u := by rw [hB]; rfl
  have hB1 : Bs 1 = v := by rw [hB]; rfl
  have hB2 : Bs 2 = w := by rw [hB]; rfl
  have comb : ∀ a b c : ℝ, Bs.coord 0 (a • u + b • v + c • w) = a ∧ Bs.coord 1 (a • u + b • v + c • w) = b ∧
      Bs.coord 2 (a • u + b • v + c • w) = c := by
    intro a b c
    rw [← hB0, ← hB1, ← hB2]
    simp [Module.Basis.coord_apply, Finsupp.single_apply]
  have dec : ∀ x, x = Bs.coord 0 x • u + Bs.coord 1 x • v + Bs.coord 2 x • w := by
    intro x
    have hs := Bs.sum_repr x
    rw [Fin.sum_univ_three, hB0, hB1, hB2] at hs
    simp only [Module.Basis.coord_apply]
    exact hs.symm
  have e : cornerCone A B C D = posSide (Bs.coord 0) ∩ posSide (Bs.coord 1) ∩ posSide (Bs.coord 2) := by
    ext x
    simp only [cornerCone, cone3, posSide, mem_inter_iff, mem_ofPred_eq]
    constructor
    · rintro ⟨a, b, c, ha, hb, hc, rfl⟩
      obtain ⟨e0, e1, e2⟩ := comb a b c
      rw [e0, e1, e2]; exact ⟨⟨ha, hb⟩, hc⟩
    · rintro ⟨⟨ha, hb⟩, hc⟩
      exact ⟨_, _, _, ha, hb, hc, dec x⟩
  rw [e]
  exact ((measurableSet_posSide _).inter (measurableSet_posSide _)).inter (measurableSet_posSide _)

/-- **Girard's theorem on the sphere**: the area that the corner at `A` cuts out of the unit sphere (Mathlib's
surface measure `Measure.toSphere`) is the spherical excess `cornerExcess A B C D` -/
theorem girard_sphere (A B C D : Space) (h : LinearIndependent ℝ ![B - A, C - A, D - A]) :
    (volume.toSphere {y : sphere (0 : Space) 1 | (y : Space) ∈ cornerCone A B C D}).toReal =
      cornerExcess A B C D := by
  rw [← solidAngle_eq_sphere _ (measurableSet_cornerCone A B C D h) (cornerCone_smul A B C D),
    girard_solidAngle A B C D h]

/-! ### Controls: the octant -/

/-- a dihedral angle whose two perpendicular components are orthogonal is a right angle -/
theorem dihedral_eq_pi_div_two (p q r s : Space)
    (h : ⟪edgePerp (q - p) (r - p), edgePerp (q - p) (s - p)⟫ = 0) : dihedral p q r s = π / 2 :=
  (inner_eq_zero_iff_angle_eq_pi_div_two _ _).mp h

/-- **positive control**: the corner of the unit cube at the origin has excess `π/2` -/
theorem octant_excess :
    cornerExcess (!₂[0, 0, 0] : Space) !₂[1, 0, 0] !₂[0, 1, 0] !₂[0, 0, 1] = π / 2 := by
  unfold cornerExcess
  rw [dihedral_eq_pi_div_two, dihedral_eq_pi_div_two, dihedral_eq_pi_div_two]
  · ring
  all_goals simp [edgePerp, PiLp.inner_apply, Fin.sum_univ_three]

theorem octant_linIndep :
    LinearIndependent ℝ ![(!₂[1, 0, 0] : Space) - !₂[0, 0, 0], (!₂[0, 1, 0] : Space) - !₂[0, 0, 0],
      (!₂[0, 0, 1] : Space) - !₂[0, 0, 0]] := by
  apply linIndep_of_det
  simp

/-- **positive control**: the octant holds `1/8` of space -/
theorem octant_spaceFraction :
    spaceFraction (cornerCone (!₂[0, 0, 0] : Space) !₂[1, 0, 0] !₂[0, 1, 0] !₂[0, 0, 1]) = 1 / 8 := by
  rw [girard _ _ _ _ octant_linIndep, octant_excess]
  have : (0 : ℝ) < π := pi_pos
  field_simp
  ring

/-- **negative control**: with the excess taken wrongly as the sum of the three dihedral angles minus `π/2`, the
formula fails at the octant (it would give `1/4`) -/
theorem octant_wrongExcess_fails :
    spaceFraction (cornerCone (!₂[0, 0, 0] : Space) !₂[1, 0, 0] !₂[0, 1, 0] !₂[0, 0, 1]) ≠
      (cornerExcess (!₂[0, 0, 0] : Space) !₂[1, 0, 0] !₂[0, 1, 0] !₂[0, 0, 1] + π / 2) / (4 * π) := by
  rw [octant_spaceFraction, octant_excess]
  have : (0 : ℝ) < π := pi_pos
  intro h
  field_simp at h
  linarith

/-! ### The bridge: Sommerville's fractions are fractions of space -/

/-- **Sommerville's No. 1**: each of the four corner cones holds `1/24` of space (corners in the lettering of
`GoldbergRevisited.so1_excess`) -/
theorem sommerville1_spaceFractions :
    spaceFraction (cornerCone (!₂[0, 0, 0] : Space) !₂[1, 1, 1] !₂[1, -1, 1] !₂[0, 0, 2]) = 1 / 24 ∧
      spaceFraction (cornerCone (!₂[1, 1, 1] : Space) !₂[0, 0, 0] !₂[1, -1, 1] !₂[0, 0, 2]) = 1 / 24 ∧
      spaceFraction (cornerCone (!₂[1, -1, 1] : Space) !₂[0, 0, 0] !₂[1, 1, 1] !₂[0, 0, 2]) = 1 / 24 ∧
      spaceFraction (cornerCone (!₂[0, 0, 2] : Space) !₂[0, 0, 0] !₂[1, 1, 1] !₂[1, -1, 1]) = 1 / 24 := by
  obtain ⟨h1, h2, h3, h4⟩ := GoldbergRevisited.so1_excess
  have : (0 : ℝ) < π := pi_pos
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h1]; field_simp
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h2]; field_simp
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h3]; field_simp
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h4]; field_simp

/-- **Sommerville's No. 2**: the corner cones hold `1/48, 1/24, 1/8, 1/48` of space (corners in the lettering of
`GoldbergRevisited.so2_excess`) -/
theorem sommerville2_spaceFractions :
    spaceFraction (cornerCone (!₂[1, 1, 1] : Space) !₂[0, 0, 0] !₂[0, 0, 1] !₂[1, -1, 1]) = 1 / 48 ∧
      spaceFraction (cornerCone (!₂[0, 0, 0] : Space) !₂[1, 1, 1] !₂[0, 0, 1] !₂[1, -1, 1]) = 1 / 24 ∧
      spaceFraction (cornerCone (!₂[0, 0, 1] : Space) !₂[1, 1, 1] !₂[0, 0, 0] !₂[1, -1, 1]) = 1 / 8 ∧
      spaceFraction (cornerCone (!₂[1, -1, 1] : Space) !₂[1, 1, 1] !₂[0, 0, 0] !₂[0, 0, 1]) = 1 / 48 := by
  obtain ⟨h1, h2, h3, h4⟩ := GoldbergRevisited.so2_excess
  have : (0 : ℝ) < π := pi_pos
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h1]; field_simp
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h2]; field_simp
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h3]; field_simp
  · rw [girard _ _ _ _ (linIndep_of_det _ _ _ (by norm_num)), h4]; field_simp

end Girard
