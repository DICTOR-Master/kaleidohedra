module

public import GoldbergRevisited.Hepta7III
public import GoldbergRevisited.Hepta7IV

@[expose] public section

/-!
# Goldberg's 7-III for every type-3 pentagon: the rotation-dilation about `A`

The rotations about the `z`-axis commute with the rotation-dilation `cE` (`z ↦ (c1 z0 − c2 z1, c2 z0 + c1 z1, z2)`, from
Hepta7IV), so the tiling of the normal form (`t3_isTiling`) carries over (`tiles_map`) to the pentagon turned and scaled
about `A`: every type-3 pentagon is one of these (fix `A = 0`; `C` gives the turn and the scale, `e = DE/CD`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TypeThreeC

variable {e h : ℝ}

theorem tt0_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tt0 (cE hc z) = cE hc (tt0 z) := by
  rw [tt0_apply, cE_apply, cE_apply, tt0_apply]; ext i; fin_cases i <;> simp <;> ring
theorem tt1_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tt1 (cE hc z) = cE hc (tt1 z) := by
  rw [tt1_apply, cE_apply, cE_apply, tt1_apply]; ext i; fin_cases i <;> simp <;> ring
theorem tt2_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tt2 (cE hc z) = cE hc (tt2 z) := by
  rw [tt2_apply, cE_apply, cE_apply, tt2_apply]; ext i; fin_cases i <;> simp <;> ring

theorem t3Fam_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (k : Fin 3) (z : Space) : t3Fam k (cE hc z) = cE hc (t3Fam k z) := by
  fin_cases k
  · exact tt0_cE hc z
  · exact tt1_cE hc z
  · exact tt2_cE hc z

variable (e h) in
/-- the corners of the right prism on the type-3 pentagon with `A = 0`, turned and scaled by `(c1, c2)` -/
def t3CPts (c1 c2 : ℝ) : Set Space :=
  {!₂[0, 0, 0], !₂[c1*e/2 - c1 + sq3*c2*e/2, -sq3*c1*e/2 + c2*e/2 - c2, 0], !₂[-c1/2 + sq3*c2/2, -sq3*c1/2 - c2/2, 0], !₂[c1/2 + sq3*c2/2, -sq3*c1/2 + c2/2, 0], !₂[c1*e/2 + c1/2 - sq3*c2*e/2 + sq3*c2/2, sq3*c1*e/2 - sq3*c1/2 + c2*e/2 + c2/2, 0],
    !₂[0, 0, h], !₂[c1*e/2 - c1 + sq3*c2*e/2, -sq3*c1*e/2 + c2*e/2 - c2, h], !₂[-c1/2 + sq3*c2/2, -sq3*c1/2 - c2/2, h], !₂[c1/2 + sq3*c2/2, -sq3*c1/2 + c2/2, h], !₂[c1*e/2 + c1/2 - sq3*c2*e/2 + sq3*c2/2, sq3*c1*e/2 - sq3*c1/2 + c2*e/2 + c2/2, h]}

theorem t3C_eq {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) : cE hc '' t3 e h = convexHull ℝ (t3CPts e h c1 c2) := by
  rw [t3, cE_hull]
  congr 1
  simp only [t3Pts, t3CPts, image_insert_eq, image_singleton]
  repeat' first | apply insert_eq_of | apply singleton_eq_of
  all_goals (rw [cE_apply]; ext i; fin_cases i <;> simp <;> ring)

/-- **Goldberg's 7-III: the right prism on every type-3 pentagon fills space** (`A = 0`, turned and scaled by
`(c1, c2) ≠ 0`, `0 < e < 1`, every height) -/
theorem t3C_fillsSpace {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (he0 : 0 < e) (he1 : 0 < 1 - e) (hh : 0 < h) :
    FillsSpace (convexHull ℝ (t3CPts e h c1 c2)) := by
  rw [← t3C_eq hc]
  refine ⟨_, fun p : Fin 3 × (Fin 3 → ℤ) => (t3Fam p.1).trans
      (AffineIsometryEquiv.constVAdd ℝ Space (cE hc (latR (t3B h) p.2))),
    tiles_map (cE hc) ?_ (t3_isTiling he0 he1 hh)⟩
  rintro ⟨k, x⟩ z
  simp only [AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add,
    map_add, t3Fam_cE hc]

end TypeThreeC

end GoldbergRevisited
