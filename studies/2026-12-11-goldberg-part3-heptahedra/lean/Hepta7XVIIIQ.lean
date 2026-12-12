module

public import GoldbergRevisited.Hepta7XVIIIT
public import GoldbergRevisited.HeptaStretch
public import GoldbergRevisited.Hepta7XXII

@[expose] public section

/-!
# Goldberg's 7-XVIII and 7-XVIII-0: every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), sec. 5: "An unsymmetric rhombic dodecahedral
space-filler can be divided by two skew planes through the axis into four congruent heptahedra, shown as 7-XVIII and
7-XVIII-0" (table: 7-XVIII, F18, 13 edges; 7-XVIII-0, F44, 11 edges). The cell is a honeycomb cell of M. Goldberg,
"On the dodecahedral space-fillers", Geom. Dedicata 10 (1981): a rhombic prism whose ends are the corrugated
interfaces between layers, the two ends differing.

**The cell** `t18gen p q H a u` (`p, q, a > 0`, `H ≥ 0`, `0 < u < a`): the rhombus `|x|/p + |y|/q ≤ 1`, corners at
heights `0` and `H`; top apex `(0, 0, H + a)`, top side midpoints at `H + u` over `±(p/2, q/2)` and `H + a - u` over
`±(p/2, -q/2)`; bottom apex `(0, 0, -a)`, bottom midpoints `u - a` over `±(p/2, q/2)` and `-u` over `±(p/2, -q/2)`
(the top turned over by the half-turn about the x-axis at height `H/2`). For `u ≠ a/2` and `p ≠ q` its only
symmetries are the half-turns about the x-, y- and z-axes (scripts/t18_pilot.py): no plane of symmetry.
**7-XVIII**: its quarter `x ≥ 0, y ≥ 0`, cut by the planes through the axis and the lateral edges, which are not
planes of symmetry; the half-turns carry it onto the other three quarters. `H = 0` is 7-XVIII-0.

* `t18gen_fillsSpace`: the cell is the image of the normalised cell (`Hepta7XVIII`, `t18_isTiling`) under
  `diag(p, q, a)`, which commutes with all the motions of that tiling (`isTiling_conj`).
* `goldberg7XVIII_fillsSpace`: `fillsSpace_inter_of_cover` with the four half-turns.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section T18Gen

variable (p q H a u : ℝ)

/-- the corners of the unsymmetric rhombic dodecahedral cell -/
def t18gPts : Set Space :=
  {!₂[0, 0, H + a], !₂[0, 0, -a], !₂[p, 0, 0], !₂[p, 0, H], !₂[-p, 0, 0], !₂[-p, 0, H],
    !₂[0, q, 0], !₂[0, q, H], !₂[0, -q, 0], !₂[0, -q, H], !₂[p / 2, q / 2, H + u], !₂[p / 2, q / 2, u - a],
    !₂[-p / 2, -q / 2, H + u], !₂[-p / 2, -q / 2, u - a], !₂[p / 2, -q / 2, H + a - u], !₂[p / 2, -q / 2, -u],
    !₂[-p / 2, q / 2, H + a - u], !₂[-p / 2, q / 2, -u]}

/-- **the unsymmetric rhombic dodecahedral cell** -/
def t18gen : Set Space := convexHull ℝ (t18gPts p q H a u)

/-- the quadrant cut off by the planes through the axis and the lateral edges -/
def quad18 : Set Space := {z | 0 ≤ z 0 ∧ 0 ≤ z 1}

/-- **Goldberg's 7-XVIII**: a quarter of the unsymmetric rhombic dodecahedral cell -/
def goldberg7XVIII : Set Space := t18gen p q H a u ∩ quad18

/-- **Goldberg's 7-XVIII-0**: 7-XVIII with lateral edges of length `0` -/
def goldberg7XVIII0 (p q a u : ℝ) : Set Space := goldberg7XVIII p q 0 a u

/-- the columns of the stretch `diag(p, q, a)` -/
noncomputable def dB18 (p q a : ℝ) : Fin 3 → Space := ![!₂[p, 0, 0], !₂[0, q, 0], !₂[0, 0, a]]

theorem rdet_dB18 (p q a : ℝ) : rdet (dB18 p q a 0) (dB18 p q a 1) (dB18 p q a 2) = p * q * a := by
  simp [dB18, rdet]; ring

/-- the stretch `diag(p, q, a)` -/
noncomputable def t18D (p q a : ℝ) (h : p * q * a ≠ 0) : Space ≃L[ℝ] Space :=
  bE (b := dB18 p q a) (by rw [rdet_dB18]; exact h)

variable {p q H a u}

theorem t18D_apply {h : p * q * a ≠ 0} (z : Space) : t18D p q a h z = !₂[p * z 0, q * z 1, a * z 2] := by
  ext i; fin_cases i <;> simp [t18D, bE_apply, colMap_apply, dB18] <;> ring

theorem t18D_pt {h : p * q * a ≠ 0} (x y z : ℝ) : t18D p q a h !₂[x, y, z] = !₂[p * x, q * y, a * z] := by
  rw [t18D_apply]; simp

theorem t18gen_eq (hp : 0 < p) (hq : 0 < q) (ha : 0 < a) :
    t18gen p q H a u = t18D p q a (by positivity) '' t18cell (H / a) (u / a) := by
  have hD : (t18D p q a (by positivity) : Space → Space) =
      ((t18D p q a (by positivity) : Space →L[ℝ] Space) : Space →ₗ[ℝ] Space) := rfl
  rw [t18cell, hD, LinearMap.image_convexHull, ← hD, t18gen]
  congr 1
  simp only [t18Pts, image_insert_eq, image_singleton, t18D_pt]
  have e1 : a * (H / a + 1) = H + a := by field_simp; try ring
  have e2 : a * (H / a + u / a) = H + u := by field_simp; try ring
  have e3 : a * (u / a - 1) = u - a := by field_simp; try ring
  have e4 : a * (H / a - u / a + 1) = H + a - u := by field_simp; try ring
  have e5 : a * (-(u / a)) = -u := by field_simp; try ring
  have e6 : a * (H / a) = H := by field_simp; try ring
  have f1 : p * (1 / 2) = p / 2 := by ring
  have f2 : p * (-1 / 2) = -p / 2 := by ring
  have f3 : q * (1 / 2) = q / 2 := by ring
  have f4 : q * (-1 / 2) = -q / 2 := by ring
  have f5 : a * (-1) = -a := by ring
  have f6 : p * (-1) = -p := by ring
  have f7 : q * (-1) = -q := by ring
  simp only [e1, e2, e3, e4, e5, e6, f1, f2, f3, f4, f5, f6, f7, mul_zero, mul_one]
  rfl

/-- the motions of the stretched tiling: `diag(p, q, a)` carries the normalised motions to these -/
noncomputable def t18gFam (H a : ℝ) : Fin 2 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR t18M0 t18M0_ortho !₂[0, 0, 0 * H], isoR t18M1 t18M1_ortho !₂[p, 0, H + a]]

theorem t18_conj (hp : 0 < p) (hq : 0 < q) (ha : 0 < a) (k : Fin 2) (x : Fin 3 → ℤ) (z : Space) :
    t18D p q a (by positivity)
        (((t18Fam (H / a) k).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (t18B (H / a)) x))) z) =
      ((t18gFam (p := p) H a k).trans (AffineIsometryEquiv.constVAdd ℝ Space
        (t18D p q a (by positivity) (latR (t18B (H / a)) x)))) (t18D p q a (by positivity) z) := by
  simp only [AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add,
    map_add]
  rw [add_comm, add_comm _ (t18D p q a _ (latR _ x))]
  congr 1
  fin_cases k
  · simp only [t18Fam, t18gFam, Fin.zero_eta, Matrix.cons_val_zero, t18m0_apply]
    rw [t18D_apply]; ext i; fin_cases i <;> simp [isoR_coord, t18M0, t18D_apply]
  · simp only [t18Fam, t18gFam, Fin.mk_one, Matrix.cons_val_one, Matrix.cons_val_zero, t18m1_apply]
    rw [t18D_apply]; ext i; fin_cases i <;> simp [isoR_coord, t18M1, t18D_apply] <;> field_simp <;> ring

/-- **the unsymmetric rhombic dodecahedral cell fills space** -/
theorem t18gen_fillsSpace (hp : 0 < p) (hq : 0 < q) (ha : 0 < a) (hH : 0 ≤ H) (hu : 0 < u) (hua : u < a) :
    FillsSpace (t18gen p q H a u) := by
  rw [t18gen_eq hp hq ha]
  exact fillsSpace_conj _ (t18_isTiling (div_nonneg hH ha.le) (div_pos hu ha) ((div_lt_one ha).mpr hua))
    (fun i z => t18_conj hp hq ha i.1 i.2 z)

/-! ## The four quarters -/

variable (H) in
/-- the half-turns about the z-axis and about the x- and y-axes at height `H/2` -/
noncomputable def tau18 : Fin 4 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR t18M0 t18M0_ortho !₂[0, 0, 0 * H],
    isoR ![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp) !₂[0, 0, H],
    isoR ![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp) !₂[0, 0, H],
    isoR ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp) !₂[0, 0, 0 * H]]

theorem tau18_apply (j : Fin 4) (z : Space) :
    tau18 H j z = !₂[(if j = 2 ∨ j = 3 then -1 else 1) * z 0, (if j = 1 ∨ j = 3 then -1 else 1) * z 1,
      (if j = 1 ∨ j = 2 then H - z 2 else z 2)] := by
  fin_cases j <;> ext i <;> fin_cases i <;> simp [tau18, isoR_coord, t18M0] <;> ring

theorem tau18_invol (j : Fin 4) (z : Space) : tau18 H j (tau18 H j z) = z := by
  rw [tau18_apply, tau18_apply]; ext i; fin_cases i <;> fin_cases j <;> simp

set_option maxHeartbeats 8000000 in
theorem tau18_sub (j : Fin 4) : tau18 H j '' t18gen p q H a u ⊆ t18gen p q H a u := by
  rw [t18gen, image_hull]
  apply convexHull_mono
  rintro _ ⟨v, hv, rfl⟩
  simp only [t18gPts, mem_insert_iff, mem_singleton_iff] at hv
  fin_cases j <;> rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · refine (show ∀ w, w = !₂[0, 0, H + a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert _ _) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, -a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert _ _)) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_singleton _)))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, -a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert _ _)) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, H + a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert _ _) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_singleton _)))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, -a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert _ _)) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, H + a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert _ _) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_singleton _)))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, H + a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert _ _) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, 0, -a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert _ _)) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p, 0, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, -q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, 0] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[0, q, H] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, -q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, H + u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, q / 2, u - a] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[-p / 2, q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_singleton _)))))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, H + a - u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring
  · refine (show ∀ w, w = !₂[p / 2, -q / 2, -u] → w ∈ t18gPts p q H a u from fun w hw => hw ▸ mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert_of_mem _ (mem_insert _ _)))))))))))))))) _ ?_
    rw [tau18_apply]; ext k; fin_cases k <;> simp <;> ring

theorem tau18_cover : ∀ z ∈ t18gen p q H a u, ∃ j, ∃ c ∈ t18gen p q H a u ∩ quad18, tau18 H j c = z := by
  intro z hz
  have hmem : ∀ j, tau18 H j z ∈ t18gen p q H a u := fun j => tau18_sub j ⟨z, hz, rfl⟩
  rcases le_total 0 (z 0) with h0 | h0 <;> rcases le_total 0 (z 1) with h1 | h1
  · exact ⟨0, tau18 H 0 z, ⟨hmem 0, by simp only [quad18, mem_setOf_eq, tau18_apply]; simp; exact ⟨h0, h1⟩⟩,
      tau18_invol 0 z⟩
  · exact ⟨1, tau18 H 1 z, ⟨hmem 1, by simp only [quad18, mem_setOf_eq, tau18_apply]; simp; exact ⟨h0, h1⟩⟩,
      tau18_invol 1 z⟩
  · exact ⟨2, tau18 H 2 z, ⟨hmem 2, by simp only [quad18, mem_setOf_eq, tau18_apply]; simp; exact ⟨h0, h1⟩⟩,
      tau18_invol 2 z⟩
  · exact ⟨3, tau18 H 3 z, ⟨hmem 3, by simp only [quad18, mem_setOf_eq, tau18_apply]; simp; exact ⟨h0, h1⟩⟩,
      tau18_invol 3 z⟩

theorem tau18_quad (j : Fin 4) (z : Space) (hz : z ∈ tau18 H j '' quad18) :
    0 ≤ (if j = 2 ∨ j = 3 then -1 else 1) * z 0 ∧ 0 ≤ (if j = 1 ∨ j = 3 then -1 else 1) * z 1 := by
  obtain ⟨c, ⟨h0, h1⟩, rfl⟩ := hz
  rw [tau18_apply]
  fin_cases j <;> simp <;> exact ⟨h0, h1⟩

theorem tau18_disj : Pairwise fun j k => Disjoint (interior (tau18 H j '' quad18)) (interior (tau18 H k '' quad18)) := by
  intro j k hjk
  fin_cases j <;> fin_cases k <;> simp at hjk
  all_goals first
    | exact disjoint_interior_of_sides (N := !₂[-1, 0, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
    | exact disjoint_interior_of_sides (N := !₂[1, 0, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
    | exact disjoint_interior_of_sides (N := !₂[0, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
    | exact disjoint_interior_of_sides (N := !₂[0, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)
        (fun z hz => by have := tau18_quad _ z hz; simp [inner3] at this ⊢; linarith)

/-- **Goldberg's 7-XVIII fills space** (every `p, q, a > 0`, `H ≥ 0`, `0 < u < a`) -/
theorem goldberg7XVIII_fillsSpace (hp : 0 < p) (hq : 0 < q) (ha : 0 < a) (hH : 0 ≤ H) (hu : 0 < u) (hua : u < a) :
    FillsSpace (goldberg7XVIII p q H a u) :=
  fillsSpace_inter_of_cover (t18gen_fillsSpace hp hq ha hH hu hua)
    ((show (t18gPts p q H a u).Finite by unfold t18gPts; exact Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (convex_convexHull ℝ _)
    ((isClosed_le continuous_const (EuclideanSpace.proj (𝕜 := ℝ) (0 : Fin 3)).continuous).inter
      (isClosed_le continuous_const (EuclideanSpace.proj (𝕜 := ℝ) (1 : Fin 3)).continuous))
    (fun x hx y hy s t hs ht hst => ⟨by simp only [smul_eq_mul, PiLp.add_apply, PiLp.smul_apply]; nlinarith [hx.1, hy.1],
      by simp only [smul_eq_mul, PiLp.add_apply, PiLp.smul_apply]; nlinarith [hx.2, hy.2]⟩)
    (tau18 H) tau18_sub tau18_cover tau18_disj

/-- **Goldberg's 7-XVIII-0 fills space** -/
theorem goldberg7XVIII0_fillsSpace (hp : 0 < p) (hq : 0 < q) (ha : 0 < a) (hu : 0 < u) (hua : u < a) :
    FillsSpace (goldberg7XVIII0 p q a u) :=
  goldberg7XVIII_fillsSpace hp hq ha le_rfl hu hua

end T18Gen

end GoldbergRevisited
