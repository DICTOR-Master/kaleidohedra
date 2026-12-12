module

public import GoldbergRevisited.PolyLocal
public import GoldbergRevisited.HexaHouse

@[expose] public section

/-! Prisms over planar polygons (Goldberg Revisited Part III, Poincare route, milestone M2b; 12 Dec 2026).

The prism over a planar set `S` of corners, of height `H`, is the convex hull of the corners lifted to heights `0` and
`H`. Its points are exactly the points `(p, z)` with `p` in the convex hull of `S` and `0 ≤ z ≤ H`
(`prism_mem`, `prism_proj`). So a planar covering lifts to a covering of space by prisms. With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set

section PrismLift

/-- the plane `ℝ × ℝ` into space at height `0` -/
noncomputable def liftL : ℝ × ℝ →ₗ[ℝ] Space where
  toFun p := !₂[p.1, p.2, 0]
  map_add' p q := by ext i; fin_cases i <;> simp
  map_smul' c p := by ext i; fin_cases i <;> simp

/-- the projection of space onto `ℝ × ℝ` (the first two coordinates) -/
noncomputable def projL : Space →ₗ[ℝ] ℝ × ℝ where
  toFun w := (w 0, w 1)
  map_add' v w := by ext <;> simp
  map_smul' c w := by ext <;> simp

/-- the point of `ℝ × ℝ` lifted to height `c` -/
noncomputable def liftP (c : ℝ) (p : ℝ × ℝ) : Space := !₂[p.1, p.2, c]

theorem liftP_eq (c : ℝ) (p : ℝ × ℝ) : liftP c p = (!₂[0, 0, c] : Space) +ᵥ liftL p := by
  ext i; fin_cases i <;> simp [liftP, liftL, vadd_eq_add]

theorem liftP_image_hull (c : ℝ) (S : Set (ℝ × ℝ)) :
    liftP c '' convexHull ℝ S = convexHull ℝ (liftP c '' S) := by
  have e : liftP c = fun p => (!₂[0, 0, c] : Space) +ᵥ liftL p := funext (liftP_eq c)
  rw [e, ← image_image (fun w : Space => (!₂[0, 0, c] : Space) +ᵥ w) liftL, ← image_image _ liftL,
    LinearMap.image_convexHull, image_vadd, image_vadd, convexHull_vadd]

/-- **a point over the polygon at a height in `[0, H]` lies in the prism** -/
theorem prism_mem {S : Set (ℝ × ℝ)} {H : ℝ} (hH : 0 < H) {p : ℝ × ℝ} (hp : p ∈ convexHull ℝ S) {z : ℝ}
    (hz0 : 0 ≤ z) (hzH : z ≤ H) : !₂[p.1, p.2, z] ∈ convexHull ℝ (liftP 0 '' S ∪ liftP H '' S) := by
  have h0 : liftP 0 p ∈ convexHull ℝ (liftP 0 '' S ∪ liftP H '' S) :=
    convexHull_mono subset_union_left (by rw [← liftP_image_hull]; exact mem_image_of_mem _ hp)
  have hH' : liftP H p ∈ convexHull ℝ (liftP 0 '' S ∪ liftP H '' S) :=
    convexHull_mono subset_union_right (by rw [← liftP_image_hull]; exact mem_image_of_mem _ hp)
  have := convex_convexHull ℝ (liftP 0 '' S ∪ liftP H '' S) h0 hH' (sub_nonneg.mpr (div_le_one_of_le₀ hzH hH.le))
    (div_nonneg hz0 hH.le) (by ring)
  convert this using 1
  ext i; fin_cases i <;> simp [liftP] <;> field_simp <;> ring

/-- **a point of the prism lies over the polygon, at a height in `[0, H]`** -/
theorem prism_proj {S : Set (ℝ × ℝ)} {H : ℝ} (hH : 0 ≤ H) {w : Space}
    (hw : w ∈ convexHull ℝ (liftP 0 '' S ∪ liftP H '' S)) :
    (w 0, w 1) ∈ convexHull ℝ S ∧ 0 ≤ w 2 ∧ w 2 ≤ H := by
  refine ⟨?_, ?_, ?_⟩
  · have hS : projL '' (liftP 0 '' S ∪ liftP H '' S) = S := by
      rw [image_union, image_image, image_image]
      have : (fun p => projL (liftP 0 p)) = id := funext fun p => by simp [projL, liftP]
      have h' : (fun p => projL (liftP H p)) = id := funext fun p => by simp [projL, liftP]
      rw [this, h', image_id, union_self]
    have := mem_image_of_mem projL hw
    rw [LinearMap.image_convexHull, hS] at this
    simpa [projL] using this
  · have := hull_inner_le (N := (!₂[0, 0, -1] : Space)) (c := 0) (S := liftP 0 '' S ∪ liftP H '' S) (by
      rintro _ (⟨p, -, rfl⟩ | ⟨p, -, rfl⟩) <;> simp [inner3, liftP, hH]) w hw
    simp [inner3] at this; linarith
  · have := hull_inner_le (N := (!₂[0, 0, 1] : Space)) (c := H) (S := liftP 0 '' S ∪ liftP H '' S) (by
      rintro _ (⟨p, -, rfl⟩ | ⟨p, -, rfl⟩) <;> simp [inner3, liftP, hH]) w hw
    simpa [inner3] using this

end PrismLift

end GoldbergRevisited
