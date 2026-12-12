module

public import GoldbergRevisited.PlaneChart

@[expose] public section

/-! Upper bounds for the volumes of prisms over convex polygons (Goldberg Revisited Part III, Poincare route, milestone
M2d; 13 Dec 2026).

The standard triangular prism (`0 ≤ x, y`, `x + y ≤ 1`, `0 ≤ z ≤ 1`) and its half-turn about the vertical line through
`(1/2, 1/2)` lie in the unit cube and meet only in the plane `x + y = 1`, so its volume is at most `1/2`
(`volume_stdTP_le`). Every right prism over a triangle lies in an affine image of it (`triPrism_volume_le`), and the
prism over a convex pentagon lies in the three prisms over the triangles fanned from one corner
(`prism5_volume_le`). These are the volume bounds `tiling_of_local_cover` asks for. With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section PrismVolume

/-- the unit cube -/
def unitCube : Set Space := {v | ∀ i, 0 ≤ v i ∧ v i ≤ 1}

theorem volume_unitCube_le : volume unitCube ≤ 1 := by
  have hmp := PiLp.volume_preserving_ofLp (Fin 3)
  have e : unitCube = (WithLp.ofLp : Space → (Fin 3 → ℝ)) ⁻¹' Icc 0 1 := by
    ext v
    simp only [unitCube, mem_setOf_eq, mem_preimage, mem_Icc, Pi.le_def, Pi.zero_apply, Pi.one_apply]
    exact ⟨fun h => ⟨fun i => (h i).1, fun i => (h i).2⟩, fun h i => ⟨h.1 i, h.2 i⟩⟩
  rw [e, hmp.measure_preimage measurableSet_Icc.nullMeasurableSet, Real.volume_Icc_pi]
  simp

/-- the standard triangular prism -/
def stdTP : Set Space := {v | 0 ≤ v 0 ∧ 0 ≤ v 1 ∧ v 0 + v 1 ≤ 1 ∧ 0 ≤ v 2 ∧ v 2 ≤ 1}

theorem convex_stdTP : Convex ℝ stdTP := by
  intro x hx y hy a b ha hb hab
  obtain ⟨h1, h2, h3, h4, h5⟩ := hx
  obtain ⟨k1, k2, k3, k4, k5⟩ := hy
  simp only [stdTP, mem_setOf_eq, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
  refine ⟨by positivity, by positivity, ?_, by positivity, ?_⟩
  · nlinarith [mul_le_mul_of_nonneg_left h3 ha, mul_le_mul_of_nonneg_left k3 hb]
  · nlinarith [mul_le_mul_of_nonneg_left h5 ha, mul_le_mul_of_nonneg_left k5 hb]

/-- the half-turn about the vertical line through `(1/2, 1/2)` -/
noncomputable def rhoTP : Space ≃ᵃⁱ[ℝ] Space :=
  isoR ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp) !₂[1, 1, 0]

theorem rhoTP_apply (v : Space) (i : Fin 3) :
    rhoTP v i = ![1 - v 0, 1 - v 1, v 2] i := by
  fin_cases i <;> simp [rhoTP, isoR_coord] <;> ring

theorem volume_stdTP_le : volume stdTP ≤ ENNReal.ofReal (1 / 2) := by
  have hsub : stdTP ∪ rhoTP '' stdTP ⊆ unitCube := by
    rintro v (⟨h1, h2, h3, h4, h5⟩ | ⟨w, ⟨h1, h2, h3, h4, h5⟩, rfl⟩) i
    · fin_cases i <;> simp <;> constructor <;> linarith
    · fin_cases i <;> simp [rhoTP_apply] <;> constructor <;> linarith
  have hint : stdTP ∩ rhoTP '' stdTP ⊆ plane !₂[1, 1, 0] 1 := by
    rintro v ⟨⟨h1, h2, h3, h4, h5⟩, ⟨w, ⟨k1, k2, k3, k4, k5⟩, rfl⟩⟩
    simp only [rhoTP_apply] at h1 h2 h3
    simp only [plane, mem_setOf_eq, inner3, rhoTP_apply]
    simp at h1 h2 h3 ⊢
    linarith
  have hnull : volume (stdTP ∩ rhoTP '' stdTP) = 0 :=
    measure_mono_null hint (volume_plane (by
      intro h; have := congrArg (fun z : Space => z 0) h; simp at this) 1)
  have hv : volume (rhoTP '' stdTP) = volume stdTP := volume_isometry_image _ _
  have hnm : NullMeasurableSet (rhoTP '' stdTP) volume :=
    (convex_stdTP.affine_image rhoTP.toAffineEquiv.toAffineMap).nullMeasurableSet (μ := volume)
  have hsum : volume stdTP + volume stdTP ≤ 1 := by
    calc volume stdTP + volume stdTP = volume stdTP + volume (rhoTP '' stdTP) := by rw [hv]
      _ = volume (stdTP ∪ rhoTP '' stdTP) := (measure_union₀ hnm hnull).symm
      _ ≤ volume unitCube := measure_mono hsub
      _ ≤ 1 := volume_unitCube_le
  by_contra hlt
  push Not at hlt
  have := ENNReal.add_lt_add hlt hlt
  rw [← ENNReal.ofReal_add (by norm_num) (by norm_num)] at this
  norm_num at this
  exact absurd hsum (not_le.mpr this)

/-- the plane `ℝ × ℝ` into space at height `0`, as a point of space -/
noncomputable def lift0 (p : ℝ × ℝ) : Space := !₂[p.1, p.2, 0]

/-- **barycentric weights** of a point of a triangle -/
theorem hull3_weights {A B C y : ℝ × ℝ} (hy : y ∈ convexHull ℝ ({A, B, C} : Set (ℝ × ℝ))) :
    ∃ w0 w1 w2 : ℝ, 0 ≤ w0 ∧ 0 ≤ w1 ∧ 0 ≤ w2 ∧ w0 + w1 + w2 = 1 ∧ y = w0 • A + w1 • B + w2 • C := by
  have key : convexHull ℝ ({A, B, C} : Set (ℝ × ℝ)) ⊆ {y | ∃ w0 w1 w2 : ℝ, 0 ≤ w0 ∧ 0 ≤ w1 ∧ 0 ≤ w2 ∧
      w0 + w1 + w2 = 1 ∧ y = w0 • A + w1 • B + w2 • C} := by
    apply convexHull_min
    · intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl
      · exact ⟨1, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
      · exact ⟨0, 1, 0, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
      · exact ⟨0, 0, 1, by norm_num, by norm_num, by norm_num, by norm_num, by simp⟩
    · rintro _ ⟨w0, w1, w2, h0, h1, h2, hs, rfl⟩ _ ⟨v0, v1, v2, k0, k1, k2, ks, rfl⟩ a b ha hb hab
      refine ⟨a * w0 + b * v0, a * w1 + b * v1, a * w2 + b * v2, by positivity, by positivity, by positivity,
        by linear_combination a * hs + b * ks + hab, ?_⟩
      ext <;> simp [smul_eq_mul] <;> ring
  exact key hy

/-- the right prism of height `H` over the triangle `A B C` -/
def triPrism (A B C : ℝ × ℝ) (H : ℝ) : Set Space :=
  {v | (v 0, v 1) ∈ convexHull ℝ ({A, B, C} : Set (ℝ × ℝ)) ∧ 0 ≤ v 2 ∧ v 2 ≤ H}

/-- **the volume of a triangular prism is at most half the base parallelogram times the height** -/
theorem triPrism_volume_le (A B C : ℝ × ℝ) {H : ℝ} (hH : 0 < H) :
    volume (triPrism A B C H) ≤ ENNReal.ofReal (|cr2 (B - A) (C - A)| * H / 2) := by
  have hsub : triPrism A B C H ⊆ lift0 A +ᵥ (colMap (lift0 (B - A)) (lift0 (C - A)) !₂[0, 0, H] '' stdTP) := by
    rintro v ⟨hv, hv0, hvH⟩
    obtain ⟨w0, w1, w2, h0, h1, h2, hs, he⟩ := hull3_weights hv
    refine ⟨colMap (lift0 (B - A)) (lift0 (C - A)) !₂[0, 0, H] !₂[w1, w2, v 2 / H],
      ⟨!₂[w1, w2, v 2 / H], ⟨by simpa using h1, by simpa using h2, by simp; linarith, by simp; positivity,
        by simp; exact (div_le_one hH).mpr hvH⟩, rfl⟩, ?_⟩
    have e0 := congrArg Prod.fst he
    have e1 := congrArg Prod.snd he
    simp only [Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul] at e0 e1
    ext i; fin_cases i
    · simp [colMap_apply, lift0, vadd_eq_add]; linear_combination -e0 - A.1 * hs
    · simp [colMap_apply, lift0, vadd_eq_add]; linear_combination -e1 - A.2 * hs
    · simp [colMap_apply, lift0, vadd_eq_add, hH.ne']
  calc volume (triPrism A B C H)
      ≤ volume (lift0 A +ᵥ (colMap (lift0 (B - A)) (lift0 (C - A)) !₂[0, 0, H] '' stdTP)) := measure_mono hsub
    _ = ENNReal.ofReal |rdet (lift0 (B - A)) (lift0 (C - A)) !₂[0, 0, H]| * volume stdTP := by
        rw [measure_vadd, volume_colMap_image]
    _ ≤ ENNReal.ofReal |rdet (lift0 (B - A)) (lift0 (C - A)) !₂[0, 0, H]| * ENNReal.ofReal (1 / 2) := by
        gcongr; exact volume_stdTP_le
    _ = ENNReal.ofReal (|cr2 (B - A) (C - A)| * H / 2) := by
        rw [← ENNReal.ofReal_mul (abs_nonneg _)]
        congr 1
        have : rdet (lift0 (B - A)) (lift0 (C - A)) !₂[0, 0, H] = H * cr2 (B - A) (C - A) := by
          simp [rdet, lift0, cr2]; ring
        rw [this, abs_mul, abs_of_pos hH]; ring

/-- **strictly convex position** of five points, counter-clockwise: each point lies strictly to the left of every
side it is not on -/
def ConvexPos5 (A B C D E : ℝ × ℝ) : Prop :=
  0 < cr2 (B - A) (C - A) ∧ 0 < cr2 (B - A) (D - A) ∧ 0 < cr2 (B - A) (E - A) ∧
  0 < cr2 (C - B) (D - B) ∧ 0 < cr2 (C - B) (E - B) ∧ 0 < cr2 (C - B) (A - B) ∧
  0 < cr2 (D - C) (E - C) ∧ 0 < cr2 (D - C) (A - C) ∧ 0 < cr2 (D - C) (B - C) ∧
  0 < cr2 (E - D) (A - D) ∧ 0 < cr2 (E - D) (B - D) ∧ 0 < cr2 (E - D) (C - D) ∧
  0 < cr2 (A - E) (B - E) ∧ 0 < cr2 (A - E) (C - E) ∧ 0 < cr2 (A - E) (D - E)

/-- **the fan**: a point of a convex pentagon lies in one of the three triangles fanned from its first corner -/
theorem fan5 {A B C D E p : ℝ × ℝ} (hc : ConvexPos5 A B C D E)
    (hp : p ∈ convexHull ℝ ({A, B, C, D, E} : Set (ℝ × ℝ))) :
    p ∈ convexHull ℝ ({A, B, C} : Set (ℝ × ℝ)) ∨ p ∈ convexHull ℝ ({A, C, D} : Set (ℝ × ℝ)) ∨
      p ∈ convexHull ℝ ({A, D, E} : Set (ℝ × ℝ)) := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  obtain ⟨w0, w1, w2, w3, w4, h0, h1, h2, h3, h4, hs, rfl⟩ := hull5_weights hp
  set p := w0 • A + w1 • B + w2 • C + w3 • D + w4 • E with hpdef
  -- the side half-planes, as sums of the convexity quantities
  have sAB : 0 ≤ cr2 (B - A) (p - A) := by
    have : cr2 (B - A) (p - A) = w2 * cr2 (B - A) (C - A) + w3 * cr2 (B - A) (D - A) + w4 * cr2 (B - A) (E - A) := by
      simp only [hpdef, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]
      linear_combination ((B.1 - A.1) * A.2 - (B.2 - A.2) * A.1) * hs
    rw [this]; positivity
  have sBC : 0 ≤ cr2 (C - B) (p - B) := by
    have : cr2 (C - B) (p - B) = w3 * cr2 (C - B) (D - B) + w4 * cr2 (C - B) (E - B) + w0 * cr2 (C - B) (A - B) := by
      simp only [hpdef, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]
      linear_combination ((C.1 - B.1) * B.2 - (C.2 - B.2) * B.1) * hs
    rw [this]; positivity
  have sCD : 0 ≤ cr2 (D - C) (p - C) := by
    have : cr2 (D - C) (p - C) = w4 * cr2 (D - C) (E - C) + w0 * cr2 (D - C) (A - C) + w1 * cr2 (D - C) (B - C) := by
      simp only [hpdef, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]
      linear_combination ((D.1 - C.1) * C.2 - (D.2 - C.2) * C.1) * hs
    rw [this]; positivity
  have sDE : 0 ≤ cr2 (E - D) (p - D) := by
    have : cr2 (E - D) (p - D) = w0 * cr2 (E - D) (A - D) + w1 * cr2 (E - D) (B - D) + w2 * cr2 (E - D) (C - D) := by
      simp only [hpdef, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]
      linear_combination ((E.1 - D.1) * D.2 - (E.2 - D.2) * D.1) * hs
    rw [this]; positivity
  have sEA : 0 ≤ cr2 (A - E) (p - E) := by
    have : cr2 (A - E) (p - E) = w1 * cr2 (A - E) (B - E) + w2 * cr2 (A - E) (C - E) + w3 * cr2 (A - E) (D - E) := by
      simp only [hpdef, cr2, Prod.fst_sub, Prod.snd_sub, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
        smul_eq_mul]
      linear_combination ((A.1 - E.1) * E.2 - (A.2 - E.2) * E.1) * hs
    rw [this]; positivity
  -- Cramer in a triangle `X Y Z` with `0 < cr2 (Y - X) (Z - X)`
  have tri : ∀ X Y Z : ℝ × ℝ, 0 < cr2 (Y - X) (Z - X) → 0 ≤ cr2 (p - X) (Z - X) → 0 ≤ cr2 (Y - X) (p - X) →
      0 ≤ cr2 (Z - Y) (p - Y) → p ∈ convexHull ℝ ({X, Y, Z} : Set (ℝ × ℝ)) := by
    intro X Y Z hT hb hg ha
    set T := cr2 (Y - X) (Z - X)
    have hne : T ≠ 0 := hT.ne'
    have hsum : cr2 (Z - Y) (p - Y) / T + cr2 (p - X) (Z - X) / T + cr2 (Y - X) (p - X) / T = 1 := by
      rw [← add_div, ← add_div, div_eq_one_iff_eq hne]
      simp only [T, cr2, Prod.fst_sub, Prod.snd_sub]; ring
    have := mem_hull3 X Y Z (div_nonneg ha hT.le) (div_nonneg hb hT.le) (div_nonneg hg hT.le) hsum
    convert this using 1
    ext <;> simp only [Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul] <;> field_simp <;>
      simp only [T, cr2, Prod.fst_sub, Prod.snd_sub] <;> ring
  by_cases k1 : cr2 (C - A) (p - A) ≤ 0
  · left
    refine tri A B C t1 ?_ sAB sBC
    have : cr2 (p - A) (C - A) = -cr2 (C - A) (p - A) := by simp only [cr2]; ring
    linarith
  · push Not at k1
    by_cases k2 : cr2 (D - A) (p - A) ≤ 0
    · right; left
      have hT : 0 < cr2 (C - A) (D - A) := by
        have : cr2 (C - A) (D - A) = cr2 (D - C) (A - C) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
        rw [this]; exact t8
      refine tri A C D hT ?_ k1.le sCD
      have : cr2 (p - A) (D - A) = -cr2 (D - A) (p - A) := by simp only [cr2]; ring
      linarith
    · push Not at k2
      right; right
      have hT : 0 < cr2 (D - A) (E - A) := by
        have : cr2 (D - A) (E - A) = cr2 (E - D) (A - D) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
        rw [this]; exact t10
      refine tri A D E hT ?_ k2.le sDE
      have : cr2 (p - A) (E - A) = cr2 (A - E) (p - E) := by
        simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      linarith

/-- **the volume of a right prism over a convex pentagon**: at most its height times the pentagon's area (half the
fan's three cross products) -/
theorem prism5_volume_le {A B C D E : ℝ × ℝ} (hc : ConvexPos5 A B C D E) {H : ℝ} (hH : 0 < H) :
    volume (convexHull ℝ (liftP 0 '' ({A, B, C, D, E} : Set (ℝ × ℝ)) ∪ liftP H '' {A, B, C, D, E})) ≤
      ENNReal.ofReal ((cr2 (B - A) (C - A) + cr2 (C - A) (D - A) + cr2 (D - A) (E - A)) * H / 2) := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  have hT1 : 0 < cr2 (B - A) (C - A) := t1
  have hT2 : 0 < cr2 (C - A) (D - A) := by
    have : cr2 (C - A) (D - A) = cr2 (D - C) (A - C) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
    rw [this]; exact t8
  have hT3 : 0 < cr2 (D - A) (E - A) := by
    have : cr2 (D - A) (E - A) = cr2 (E - D) (A - D) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
    rw [this]; exact t10
  have hsub : convexHull ℝ (liftP 0 '' ({A, B, C, D, E} : Set (ℝ × ℝ)) ∪ liftP H '' {A, B, C, D, E}) ⊆
      triPrism A B C H ∪ triPrism A C D H ∪ triPrism A D E H := by
    intro v hv
    obtain ⟨hp, h0, h1⟩ := prism_proj hH.le hv
    rcases fan5 ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ hp with h | h | h
    · exact Or.inl (Or.inl ⟨h, h0, h1⟩)
    · exact Or.inl (Or.inr ⟨h, h0, h1⟩)
    · exact Or.inr ⟨h, h0, h1⟩
  calc _ ≤ volume (triPrism A B C H ∪ triPrism A C D H ∪ triPrism A D E H) := measure_mono hsub
    _ ≤ volume (triPrism A B C H) + volume (triPrism A C D H) + volume (triPrism A D E H) :=
        (measure_union_le _ _).trans (by gcongr; exact measure_union_le _ _)
    _ ≤ ENNReal.ofReal (|cr2 (B - A) (C - A)| * H / 2) + ENNReal.ofReal (|cr2 (C - A) (D - A)| * H / 2) +
          ENNReal.ofReal (|cr2 (D - A) (E - A)| * H / 2) := by
        gcongr <;> exact triPrism_volume_le _ _ _ hH
    _ = _ := by
        rw [abs_of_pos hT1, abs_of_pos hT2, abs_of_pos hT3, ← ENNReal.ofReal_add (by positivity) (by positivity),
          ← ENNReal.ofReal_add (by positivity) (by positivity)]
        congr 1; ring

end PrismVolume

end GoldbergRevisited
