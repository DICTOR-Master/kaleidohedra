import Girard.Wedge
import GoldbergRevisited.Statement

/-!
# Girard's theorem, step 3: the trihedral cone by inclusion and exclusion

Three linearly independent vectors `u, v, w` cut space by the three planes through two of them into eight cells;
the cell of the non-negative combinations is the cone `K`, the opposite cell is `-K`. With `m(S)` the volume of the
part of the unit ball in `S` and `V` the volume of the ball:

* each of the three wedges at the edges `u`, `v`, `w` (`ℝ u + {b v + c w : b, c ≥ 0}` and so on) is the union of `K`
  and one neighbouring cell, and holds `α / 2π` of the ball, `α` its dihedral angle (`Girard.Wedge`);
* a half-space through the centre holds `V / 2` (central symmetry), and is the union of four cells;
* a cell and its opposite have the same volume (central symmetry).

The cells meet only in the three planes, which have volume zero. Adding the three wedges and taking away the
half-space leaves `2 m(K) = (α + β + γ) V / 2π - V / 2`, so `m(K) / V = (α + β + γ - π) / 4π`
(`girard_cone`). The dihedral angles are those of `GoldbergRevisited.dihedral`: the angle between the parts of the
other two edges perpendicular to the edge.
-/

open MeasureTheory Set Real Metric InnerProductGeometry
open scoped ENNReal RealInnerProductSpace

namespace Girard

open GoldbergRevisited (edgePerp)

/-- the volume of the part of the unit ball in `S` -/
noncomputable def ballVol (S : Set E3) : ℝ≥0∞ := volume (S ∩ ball (0 : E3) 1)

theorem ballVol_le (S : Set E3) : ballVol S ≤ volume (ball (0 : E3) 1) :=
  measure_mono inter_subset_right

theorem ballVol_ne_top (S : Set E3) : ballVol S ≠ ⊤ :=
  ne_top_of_le_ne_top measure_ball_lt_top.ne (ballVol_le S)

theorem ballVol_union (S T : Set E3) (hT : MeasurableSet T) (hnull : volume (S ∩ T) = 0) :
    ballVol (S ∪ T) = ballVol S + ballVol T := by
  unfold ballVol
  rw [union_inter_distrib_right]
  exact measure_union₀ (hT.inter measurableSet_ball).nullMeasurableSet
    (measure_mono_null (inter_subset_inter inter_subset_left inter_subset_left) hnull)

theorem ballVol_neg (S : Set E3) (hS : MeasurableSet S) : ballVol (Neg.neg ⁻¹' S) = ballVol S := by
  unfold ballVol
  have h := (LinearIsometryEquiv.neg ℝ (E := E3)).measurePreserving
  have e : Neg.neg ⁻¹' S ∩ ball (0 : E3) 1 = (LinearIsometryEquiv.neg ℝ (E := E3)) ⁻¹' (S ∩ ball 0 1) := by
    ext x
    simp [mem_ball_zero_iff, norm_neg]
  rw [e, h.measure_preimage (hS.inter measurableSet_ball).nullMeasurableSet]

theorem ballVol_univ : ballVol univ = volume (ball (0 : E3) 1) := by
  rw [ballVol, univ_inter]

/-- the closed half-space `f ≥ 0` -/
def posSide (f : E3 →ₗ[ℝ] ℝ) : Set E3 := {x | 0 ≤ f x}

/-- the closed half-space `f ≤ 0` -/
def negSide (f : E3 →ₗ[ℝ] ℝ) : Set E3 := {x | f x ≤ 0}

theorem measurableSet_posSide (f : E3 →ₗ[ℝ] ℝ) : MeasurableSet (posSide f) :=
  measurableSet_le measurable_const f.continuous_of_finiteDimensional.measurable

theorem measurableSet_negSide (f : E3 →ₗ[ℝ] ℝ) : MeasurableSet (negSide f) :=
  measurableSet_le f.continuous_of_finiteDimensional.measurable measurable_const

theorem neg_preimage_posSide (f : E3 →ₗ[ℝ] ℝ) : Neg.neg ⁻¹' posSide f = negSide f := by
  ext x; simp [posSide, negSide]

theorem neg_preimage_negSide (f : E3 →ₗ[ℝ] ℝ) : Neg.neg ⁻¹' negSide f = posSide f := by
  ext x; simp [posSide, negSide]

/-- the plane `f = 0` of a non-zero functional has volume zero -/
theorem volume_null_of_subset (f : E3 →ₗ[ℝ] ℝ) (y : E3) (hy : f y ≠ 0) (S : Set E3)
    (hS : S ⊆ {x | f x = 0}) : volume S = 0 := by
  have hne : LinearMap.ker f ≠ ⊤ := by
    intro htop
    have : y ∈ LinearMap.ker f := htop ▸ Submodule.mem_top
    exact hy (LinearMap.mem_ker.mp this)
  exact measure_mono_null hS (Measure.addHaar_submodule volume _ hne)

/-- the component of `v` perpendicular to `u` is perpendicular to `u` -/
theorem inner_edgePerp (u v : E3) (hu : u ≠ 0) : ⟪u, edgePerp u v⟫ = 0 := by
  have huu : ⟪u, u⟫ ≠ 0 := by
    rw [real_inner_self_eq_norm_sq]; exact pow_ne_zero 2 (norm_ne_zero_iff.mpr hu)
  simp only [edgePerp, inner_sub_right, real_inner_smul_right]
  field_simp
  ring

/-- **the data of a wedge** at the edge `u` of three linearly independent vectors -/
theorem wedge_data (u v w : E3) (h : LinearIndependent ℝ ![u, v, w]) :
    u ≠ 0 ∧ edgePerp u v ≠ 0 ∧ edgePerp u w ≠ 0 ∧ ⟪u, edgePerp u v⟫ = 0 ∧ ⟪u, edgePerp u w⟫ = 0 ∧
      0 < angle (edgePerp u v) (edgePerp u w) ∧ angle (edgePerp u v) (edgePerp u w) < π := by
  rw [Fintype.linearIndependent_iff] at h
  have key : ∀ a b c : ℝ, a • u + b • v + c • w = 0 → a = 0 ∧ b = 0 ∧ c = 0 := by
    intro a b c habc
    have := h ![a, b, c] (by simpa [Fin.sum_univ_three] using habc)
    exact ⟨this 0, this 1, this 2⟩
  have hu : u ≠ 0 := by
    intro hu
    have := key 1 0 0 (by simp [hu])
    norm_num at this
  set kv := ⟪u, v⟫ / ⟪u, u⟫
  set kw := ⟪u, w⟫ / ⟪u, u⟫
  have epv : edgePerp u v = v - kv • u := rfl
  have epw : edgePerp u w = w - kw • u := rfl
  have hpv : edgePerp u v ≠ 0 := by
    intro h0
    have := key (-kv) 1 0 (by rw [epv] at h0; rw [← h0]; module)
    norm_num at this
  have hpw : edgePerp u w ≠ 0 := by
    intro h0
    have := key (-kw) 0 1 (by rw [epw] at h0; rw [← h0]; module)
    norm_num at this
  have hpar : ∀ r : ℝ, edgePerp u w ≠ r • edgePerp u v := by
    intro r hr
    have := key (r * kv - kw) (-r) 1 (by
      rw [epv, epw] at hr
      have : w - kw • u - r • (v - kv • u) = 0 := by rw [hr]; simp
      rw [← this]; module)
    norm_num at this
  refine ⟨hu, hpv, hpw, inner_edgePerp u v hu, inner_edgePerp u w hu, ?_, ?_⟩
  · refine lt_of_le_of_ne (angle_nonneg _ _) (fun h0 => ?_)
    obtain ⟨-, r, -, hr⟩ := angle_eq_zero_iff.mp h0.symm
    exact hpar r hr
  · refine lt_of_le_of_ne (angle_le_pi _ _) (fun h0 => ?_)
    obtain ⟨-, r, -, hr⟩ := angle_eq_pi_iff.mp h0
    exact hpar r hr

/-- the wedge at the edge `u` of `u, v, w`, written with `v` and `w`, is `wedge u (edgePerp u v) (edgePerp u w)` -/
theorem wedge_edgePerp (u v w : E3) :
    {x : E3 | ∃ a b c : ℝ, 0 ≤ b ∧ 0 ≤ c ∧ x = a • u + b • v + c • w} =
      wedge u (edgePerp u v) (edgePerp u w) := by
  ext x
  simp only [wedge, mem_ofPred_eq, edgePerp]
  constructor
  · rintro ⟨a, b, c, hb, hc, rfl⟩
    exact ⟨a + b * (⟪u, v⟫ / ⟪u, u⟫) + c * (⟪u, w⟫ / ⟪u, u⟫), b, c, hb, hc, by module⟩
  · rintro ⟨a, b, c, hb, hc, rfl⟩
    exact ⟨a - b * (⟪u, v⟫ / ⟪u, u⟫) - c * (⟪u, w⟫ / ⟪u, u⟫), b, c, hb, hc, by module⟩

/-- the wedge at the edge `u` of three linearly independent vectors holds `angle / 2π` of the ball -/
theorem ballVol_wedge (u v w : E3) (h : LinearIndependent ℝ ![u, v, w]) :
    ballVol {x : E3 | ∃ a b c : ℝ, 0 ≤ b ∧ 0 ≤ c ∧ x = a • u + b • v + c • w} =
      ENNReal.ofReal (angle (edgePerp u v) (edgePerp u w) / (2 * π)) * volume (ball (0 : E3) 1) := by
  obtain ⟨hu, hp, hq, hup, huq, h0, hπ⟩ := wedge_data u v w h
  rw [ballVol, wedge_edgePerp]
  exact volume_wedge_ball u _ _ hu hp hq hup huq h0 hπ

end Girard
