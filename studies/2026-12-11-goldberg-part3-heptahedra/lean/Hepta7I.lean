module

public import GoldbergRevisited.HexaQuad

@[expose] public section

/-!
# Goldberg's 7-I (the prism over a Kershner type-1 pentagon): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-I: the prism (right or inclined)
over a pentagon of Kershner's type 1 (`A + B + C = 2π`). Since the angles of a pentagon add up to `3π`, this is
`D + E = π`: the sides `CD` and `EA` are parallel. Conversely every convex pentagon with two parallel sides is of
type 1 (in a pentagon any two sides that do not meet have exactly one side between them).

**The hexagon.** Let `M` be the midpoint of the side `DE` between the two parallel sides. The pentagon and its half-turn
about `M` meet along `DE`; at `D` and at `E` the two angles add up to `π`, so together they form a convex hexagon,
centrally symmetric about `M`. In the coordinates of `hexPt` (centre `o = M`, consecutive edge vectors `f₁, f₂, f₃`,
corners `xᵢ = ±1/2`) the segment `DE` runs from the point `(s, -1/2, -1/2)` of the edge along `f₁` to the opposite point
`(-s, 1/2, 1/2)`, and the pentagon is the half
`(s, -1/2, -1/2)`, `(1/2, -1/2, -1/2)`, `(1/2, 1/2, -1/2)`, `(1/2, 1/2, 1/2)`, `(-s, 1/2, 1/2)` (`|s| ≤ 1/2`). Number
the hexagon's edges, starting at the edge through `E` and going round in the sense with `det(f₁, f₂, E) > 0`; the
hypotheses `h12 … h33` are the convexity of the hexagon (as for `hexOf`). If that sense runs from `E` away from the
pentagon, the half named here is the half-turned pentagon, whose prism is congruent to the prism over the pentagon. So
every prism over a type-1 pentagon is congruent to a `goldberg7I`.

**The prism.** `goldberg7I f₁ f₂ f₃ E o s` is the prism over that pentagon with lateral vector `E` (any vector out of
the plane: right or inclined). The point reflection in the centre `o + E/2` of its lateral face over `DE` carries it
onto the prism over the other half; the two lie on the two sides of the plane through `DE` and `E` and together fill
the hexagonal prism, which tiles space by its lattice (`HexData.fillsSpace`, as for 6-I in `HexaQuad.lean`). The
volume of the prism is at least half the covolume `det(f₁ + f₂, f₂ + f₃, E)`: three triangular prisms fanned from the
corner `(1/2, 1/2, -1/2)`, separated by the planes through their common edges.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section P7I

variable (f₁ f₂ f₃ E o : Space) (s : ℝ)

/-- **Goldberg's 7-I**: the prism, lateral vector `E`, over the type-1 pentagon cut from the centrally symmetric hexagon
`hexPt f₁ f₂ f₃ E o (±1/2) (±1/2) (±1/2) 0` by the segment from `(s, -1/2, -1/2)` to `(-s, 1/2, 1/2)` -/
def goldberg7I : Set Space :=
  convexHull ℝ {hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o (1/2) (-1/2) (-1/2) 0,
    hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o (1/2) (1/2) (1/2) 0,
    hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0,
    hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 1, hexPt f₁ f₂ f₃ E o (1/2) (-1/2) (-1/2) 1,
    hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 1, hexPt f₁ f₂ f₃ E o (1/2) (1/2) (1/2) 1,
    hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 1}

theorem hexPt_succ (x₁ x₂ x₃ : ℝ) :
    hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ 0 + E = hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ 1 := by
  simp only [hexPt, zero_smul, add_zero, one_smul]

/-- the plane through `o + a₁ f₁ + a₂ f₂ + a₃ f₃`-direction and `E`, read on the hexagon coordinates -/
theorem inner_cross_fv (a₁ a₂ a₃ x₁ x₂ x₃ t : ℝ) :
    inner ℝ (crossR E (a₁ • f₁ + a₂ • f₂ + a₃ • f₃)) (hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ t) =
      inner ℝ (crossR E (a₁ • f₁ + a₂ • f₂ + a₃ • f₃)) o +
      ((a₁ * x₂ - a₂ * x₁) * rdet f₁ f₂ E + (a₁ * x₃ - a₃ * x₁) * rdet f₁ f₃ E +
        (a₂ * x₃ - a₃ * x₂) * rdet f₂ f₃ E) := by
  simp only [inner_crossR, rdet, hexPt, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]; ring

/-- the triangle of three hexagon-coordinate points, read through `rdet` -/
theorem rdet_hexPt (x₁ x₂ x₃ y₁ y₂ y₃ z₁ z₂ z₃ : ℝ) :
    rdet (hexPt f₁ f₂ f₃ E o y₁ y₂ y₃ 0 - hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ 0)
      (hexPt f₁ f₂ f₃ E o z₁ z₂ z₃ 0 - hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ 0) E =
      ((y₁ - x₁) * (z₂ - x₂) - (y₂ - x₂) * (z₁ - x₁)) * rdet f₁ f₂ E +
      ((y₁ - x₁) * (z₃ - x₃) - (y₃ - x₃) * (z₁ - x₁)) * rdet f₁ f₃ E +
      ((y₂ - x₂) * (z₃ - x₃) - (y₃ - x₃) * (z₂ - x₂)) * rdet f₂ f₃ E := by
  simp only [rdet, hexPt, PiLp.add_apply, PiLp.sub_apply, PiLp.smul_apply, smul_eq_mul]; ring

theorem isCompact_g7I : IsCompact (goldberg7I f₁ f₂ f₃ E o s) :=
  (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_g7I : Convex ℝ (goldberg7I f₁ f₂ f₃ E o s) := convex_convexHull ℝ _

end P7I

theorem half_bound {a D : ℝ} (ha : |a| ≤ 1/2) (hD : 0 ≤ D) : -(D / 2) ≤ a * D ∧ a * D ≤ D / 2 := by
  obtain ⟨h0, h1⟩ := abs_le.mp ha
  constructor <;> nlinarith

section Box

variable {f₁ f₂ f₃ E : Space} (o : Space) (h12 : 0 < rdet f₁ f₂ E) (h13 : 0 ≤ rdet f₁ f₃ E)
  (h23 : 0 ≤ rdet f₂ f₃ E) (h33 : 0 < rdet f₁ f₃ E + rdet f₂ f₃ E) (hcop : rdet f₁ f₂ f₃ = 0)
include h12 h13 h23 h33 hcop

/-- every point of the hexagonal prism's coordinate cube `|xᵢ| ≤ 1/2`, `0 ≤ t ≤ 1` lies in the hexagonal prism -/
theorem hexPt_mem_cube {x₁ x₂ x₃ t : ℝ} (h₁ : |x₁| ≤ 1/2) (h₂ : |x₂| ≤ 1/2) (h₃ : |x₃| ≤ 1/2) (ht0 : 0 ≤ t)
    (ht1 : t ≤ 1) : hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ t ∈ (hexOf o h12 h13 h23 h33 hcop).box := by
  obtain ⟨u₁, w₁⟩ := half_bound h₁ h12.le
  obtain ⟨u₂, w₂⟩ := half_bound h₂ h12.le
  obtain ⟨u₃, w₃⟩ := half_bound h₁ h13
  obtain ⟨u₄, w₄⟩ := half_bound h₃ h13
  obtain ⟨u₅, w₅⟩ := half_bound h₂ h23
  obtain ⟨u₆, w₆⟩ := half_bound h₃ h23
  apply hexPt_mem o h12 h13 h23 h33 hcop x₁ x₂ x₃ t <;> rw [abs_le] <;> constructor <;> linarith

end Box

section Main

variable {f₁ f₂ f₃ E : Space} (o : Space) {s : ℝ} (h12 : 0 < rdet f₁ f₂ E) (h13 : 0 ≤ rdet f₁ f₃ E)
  (h23 : 0 ≤ rdet f₂ f₃ E) (h33 : 0 < rdet f₁ f₃ E + rdet f₂ f₃ E) (hs : |s| ≤ 1/2)
include h12 h13 h23 h33 hs

/-- **the volume of the pentagonal prism**: three triangular prisms fanned from the corner `(1/2, 1/2, -1/2)` -/
theorem g7I_volume :
    ENNReal.ofReal ((rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E) / 2) ≤ volume (goldberg7I f₁ f₂ f₃ E o s) := by
  obtain ⟨hs0, hs1⟩ := abs_le.mp hs
  have q1 := mul_nonneg (by linarith : (0:ℝ) ≤ s + 1/2) h12.le
  have q2 := mul_nonneg (by linarith : (0:ℝ) ≤ 1/2 - s) h12.le
  have q3 := mul_nonneg (by linarith : (0:ℝ) ≤ s + 1/2) h13
  have q4 := mul_nonneg (by linarith : (0:ℝ) ≤ 1/2 - s) h13
  have q5 := mul_nonneg (by linarith : (0:ℝ) ≤ s + 1/2) h23
  have q6 := mul_nonneg (by linarith : (0:ℝ) ≤ 1/2 - s) h23
  set T1 := tp ![hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o (1/2) (1/2) (1/2) 0,
    hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0] E (fun _ => 0) (fun i => (fun _ => (0 : ℝ)) i + 1) with hT1
  set T2 := tp ![hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0,
    hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0] E (fun _ => 0) (fun i => (fun _ => (0 : ℝ)) i + 1) with hT2
  set T3 := tp ![hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0,
    hexPt f₁ f₂ f₃ E o (1/2) (-1/2) (-1/2) 0] E (fun _ => 0) (fun i => (fun _ => (0 : ℝ)) i + 1) with hT3
  have hsub : T1 ∪ (T2 ∪ T3) ⊆ goldberg7I f₁ f₂ f₃ E o s := by
    apply union_subset _ (union_subset _ _) <;> apply convexHull_mono <;>
      rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [hexPt_succ]
  -- the plane through the corner `(1/2, 1/2, -1/2)`, the corner `(-s, 1/2, 1/2)` and `E`
  have key1 := inner_cross_fv f₁ f₂ f₃ E o (-s - 1/2) 0 1
  generalize crossR E ((-s - 1/2) • f₁ + (0 : ℝ) • f₂ + (1 : ℝ) • f₃) = N₁ at key1
  -- the plane through the corner `(1/2, 1/2, -1/2)`, the corner `(s, -1/2, -1/2)` and `E`
  have key2 := inner_cross_fv f₁ f₂ f₃ E o (s - 1/2) (-1) 0
  generalize crossR E ((s - 1/2) • f₁ + (-1 : ℝ) • f₂ + (0 : ℝ) • f₃) = N₂ at key2
  have hN₁ : N₁ ≠ 0 := by
    intro h
    have e1 := key1 s (-1/2) (-1/2) 0
    have e2 := key1 (1/2) (1/2) (-1/2) 0
    rw [h, inner_zero_left, inner_zero_left] at e1 e2
    nlinarith
  have hN₂ : N₂ ≠ 0 := by
    intro h
    have e1 := key2 (-s) (1/2) (1/2) 0
    have e2 := key2 (1/2) (1/2) (-1/2) 0
    rw [h, inner_zero_left, inner_zero_left] at e1 e2
    nlinarith
  have n1 : volume (T1 ∩ (T2 ∪ T3)) = 0 := by
    apply null_of_sides hN₁ (c := inner ℝ N₁ (hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0))
    · intro z hz; refine hull_inner_le ?_ z hz
      rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [hexPt_succ, key1] <;> nlinarith
    · rintro z (hz | hz) <;> refine hull_inner_ge ?_ z hz <;>
        rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [hexPt_succ, key1] <;> nlinarith
  have n2 : volume (T2 ∩ T3) = 0 := by
    apply null_of_sides hN₂ (c := inner ℝ N₂ (hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0))
    · intro z hz; refine hull_inner_le ?_ z hz
      rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [hexPt_succ, key2] <;> nlinarith
    · intro z hz; refine hull_inner_ge ?_ z hz
      rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [hexPt_succ, key2] <;> nlinarith
  have hU23 : volume (T2 ∪ T3) = volume T2 + volume T3 :=
    measure_union₀ (isCompact_tp _ _ _ _).isClosed.measurableSet.nullMeasurableSet n2
  have hU : volume (T1 ∪ (T2 ∪ T3)) = volume T1 + (volume T2 + volume T3) := by
    rw [← hU23]
    exact measure_union₀ ((isCompact_tp _ _ _ _).union (isCompact_tp _ _ _ _)).isClosed.measurableSet.nullMeasurableSet n1
  have v1 := volume_tp_par_ge ![hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o (1/2) (1/2) (1/2) 0,
    hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0] E (fun _ => 0) 1
  have v2 := volume_tp_par_ge ![hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0,
    hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0] E (fun _ => 0) 1
  have v3 := volume_tp_par_ge ![hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0, hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0,
    hexPt f₁ f₂ f₃ E o (1/2) (-1/2) (-1/2) 0] E (fun _ => 0) 1
  have r1 : rdet (hexPt f₁ f₂ f₃ E o (1/2) (1/2) (1/2) 0 - hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0)
      (hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0 - hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0) E =
      (s + 1/2) * rdet f₁ f₃ E := by rw [rdet_hexPt]; ring
  have r2 : rdet (hexPt f₁ f₂ f₃ E o (-s) (1/2) (1/2) 0 - hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0)
      (hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0 - hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0) E =
      (s + 1/2) * rdet f₁ f₂ E + (1/2 - s) * rdet f₁ f₃ E + rdet f₂ f₃ E := by rw [rdet_hexPt]; ring
  have r3 : rdet (hexPt f₁ f₂ f₃ E o s (-1/2) (-1/2) 0 - hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0)
      (hexPt f₁ f₂ f₃ E o (1/2) (-1/2) (-1/2) 0 - hexPt f₁ f₂ f₃ E o (1/2) (1/2) (-1/2) 0) E =
      (1/2 - s) * rdet f₁ f₂ E := by rw [rdet_hexPt]; ring
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, Matrix.cons_val_two,
    Matrix.tail_cons] at v1 v2 v3
  rw [r1, one_mul, abs_of_nonneg q3] at v1
  rw [r2, one_mul, abs_of_nonneg (by linarith)] at v2
  rw [r3, one_mul, abs_of_nonneg q2] at v3
  refine le_trans ?_ (measure_mono hsub)
  rw [hU, show (rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E) / 2 =
      (s + 1/2) * rdet f₁ f₃ E / 2 + (((s + 1/2) * rdet f₁ f₂ E + (1/2 - s) * rdet f₁ f₃ E + rdet f₂ f₃ E) / 2 +
        (1/2 - s) * rdet f₁ f₂ E / 2) by ring,
    ENNReal.ofReal_add (by positivity) (by linarith), ENNReal.ofReal_add (by linarith) (by positivity)]
  gcongr

theorem g7I_rho_volume (t : Space) :
    ENNReal.ofReal |rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E| ≤ ∑ k : Fin 2,
      volume (![AffineIsometryEquiv.refl ℝ Space, isoR negI negI_ortho t] k '' goldberg7I f₁ f₂ f₃ E o s) := by
  have hv := g7I_volume o h12 h13 h23 h33 hs
  rw [Fin.sum_univ_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons, AffineIsometryEquiv.coe_refl, image_id,
    volume_negI_image]
  rw [abs_of_pos (by positivity), show rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E =
    (rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E) / 2 + (rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E) / 2 by ring,
    ENNReal.ofReal_add (by positivity) (by positivity)]
  gcongr

/-- the prism and its point reflection in `o + E/2` lie on the two sides of the plane through `DE` and `E` -/
theorem g7I_null :
    volume (isoR negI negI_ortho ((2 : ℝ) • o + E) '' goldberg7I f₁ f₂ f₃ E o s ∩ goldberg7I f₁ f₂ f₃ E o s) = 0 := by
  obtain ⟨hs0, hs1⟩ := abs_le.mp hs
  have q1 := mul_nonneg (by linarith : (0:ℝ) ≤ s + 1/2) h12.le
  have q2 := mul_nonneg (by linarith : (0:ℝ) ≤ 1/2 - s) h12.le
  have q3 := mul_nonneg (by linarith : (0:ℝ) ≤ s + 1/2) h13
  have q4 := mul_nonneg (by linarith : (0:ℝ) ≤ 1/2 - s) h13
  have key := inner_cross_fv f₁ f₂ f₃ E o (-2 * s) 1 1
  generalize crossR E ((-2 * s) • f₁ + (1 : ℝ) • f₂ + (1 : ℝ) • f₃) = N at key
  have hN : N ≠ 0 := by
    intro h
    have e1 := key (1/2) (1/2) (1/2) 0
    have e2 := key (1/2) (-1/2) (-1/2) 0
    rw [h, inner_zero_left, inner_zero_left] at e1 e2
    nlinarith
  rw [inter_comm, goldberg7I, image_hull]
  apply null_of_sides hN (c := inner ℝ N o)
  · intro z hz; refine hull_inner_le ?_ z hz
    intro v hv
    simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [key] <;> nlinarith
  · intro z hz; refine hull_inner_ge ?_ z hz
    rintro _ ⟨v, hv, rfl⟩
    simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [negI_hexPt, key] <;> nlinarith

/-- **every member of Goldberg's 7-I fills space**: every prism (right or inclined) over a convex pentagon with two
parallel sides (Kershner's type 1), in the hexagon coordinates described in the module docstring -/
theorem goldberg7I_fillsSpace (hcop : rdet f₁ f₂ f₃ = 0) : FillsSpace (goldberg7I f₁ f₂ f₃ E o s) := by
  obtain ⟨hs0, hs1⟩ := abs_le.mp hs
  set H := hexOf o h12 h13 h23 h33 hcop
  have hdet : rdet (H.b 0) (H.b 1) (H.b 2) = rdet f₁ f₂ E + rdet f₁ f₃ E + rdet f₂ f₃ E := by
    show rdet (f₁ + f₂) (f₂ + f₃) E = _
    simp only [rdet, PiLp.add_apply]; ring
  have hm : ∀ {x₁ x₂ x₃ t : ℝ}, |x₁| ≤ 1/2 → |x₂| ≤ 1/2 → |x₃| ≤ 1/2 → 0 ≤ t → t ≤ 1 →
      hexPt f₁ f₂ f₃ E o x₁ x₂ x₃ t ∈ H.box := fun h₁ h₂ h₃ ht0 ht1 =>
    hexPt_mem_cube o h12 h13 h23 h33 hcop h₁ h₂ h₃ ht0 ht1
  refine H.fillsSpace (m := 2) (by rw [hdet]; positivity) (isCompact_g7I f₁ f₂ f₃ E o s) (convex_g7I f₁ f₂ f₃ E o s)
    ![AffineIsometryEquiv.refl ℝ Space, isoR negI negI_ortho ((2 : ℝ) • o + E)] ?_ ?_ ?_
  · intro k
    fin_cases k
    · show AffineIsometryEquiv.refl ℝ Space '' goldberg7I f₁ f₂ f₃ E o s ⊆ H.box
      rw [AffineIsometryEquiv.coe_refl, image_id, goldberg7I]
      apply convexHull_min _ (HexData.convex_box _)
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
        exact hm (by rw [abs_le]; constructor <;> linarith) (by rw [abs_le]; constructor <;> linarith)
          (by rw [abs_le]; constructor <;> linarith) (by norm_num) (by norm_num)
    · show isoR negI negI_ortho ((2 : ℝ) • o + E) '' goldberg7I f₁ f₂ f₃ E o s ⊆ H.box
      rw [goldberg7I, image_hull]
      apply convexHull_min _ (HexData.convex_box _)
      rintro _ ⟨v, hv, rfl⟩
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [negI_hexPt] <;>
        exact hm (by rw [abs_le]; constructor <;> linarith) (by rw [abs_le]; constructor <;> linarith)
          (by rw [abs_le]; constructor <;> linarith) (by norm_num) (by norm_num)
  · have key := g7I_null o h12 h13 h23 h33 hs
    intro k k' hkk
    fin_cases k <;> fin_cases k'
    · exact absurd rfl hkk
    · show volume (AffineIsometryEquiv.refl ℝ Space '' goldberg7I f₁ f₂ f₃ E o s ∩
        isoR negI negI_ortho ((2 : ℝ) • o + E) '' goldberg7I f₁ f₂ f₃ E o s) = 0
      rw [AffineIsometryEquiv.coe_refl, image_id, inter_comm]; exact key
    · show volume (isoR negI negI_ortho ((2 : ℝ) • o + E) '' goldberg7I f₁ f₂ f₃ E o s ∩
        AffineIsometryEquiv.refl ℝ Space '' goldberg7I f₁ f₂ f₃ E o s) = 0
      rw [AffineIsometryEquiv.coe_refl, image_id]; exact key
    · exact absurd rfl hkk
  · rw [hdet]
    exact g7I_rho_volume o h12 h13 h23 h33 hs _

end Main

end GoldbergRevisited
