module

public import GoldbergRevisited.P4SqHoneycomb

@[expose] public section

/-!
# Tilings found in a linear frame

Some of Goldberg's octahedra (13-III and its third 8-XIV, the joins 8-XXII and 8-XXIII, the sliced column 8-I) have corners
with `√3` in ordinary coordinates, but rational corners in the frame of the triangular lattice, where their motions (the
rotations of the triangular lattice and the half-turns about its axes) are rational matrices too. This module moves a tiling
found in a frame `E` into space: if the cell `P` of the frame is placed by invertible affine maps `h k` with rational
entries, and `g k` are isometries of space with `g k ∘ E = E ∘ h k`, then the frame conditions of `tiling_of_cells`
(near pairs null, lattice covolume at most the sum of the volumes) give the tiling of space by the isometric copies
`g k '' (E '' P)`, moved by the lattice `E b`.

* `affR`: the affine map `z ↦ t + A z` with inverse matrix `B`; `affR_coord`, `image_hullA`, `volume_affR_image`.
* `tiling_of_frame`.
* `hexF`: the triangular frame `(u, v, z) ↦ (u + v/2, √3/2 · v, z)`.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

/-- the invertible affine map `z ↦ t + A z`, `B` the inverse matrix -/
noncomputable def affR (A B : Fin 3 → Fin 3 → ℝ) (h1 : ∀ z, matL A (matL B z) = z) (h2 : ∀ z, matL B (matL A z) = z)
    (t : Space) : Space ≃ᵃ[ℝ] Space :=
  (LinearEquiv.ofLinear (matL A) (matL B) (LinearMap.ext h1) (LinearMap.ext h2)).toAffineEquiv.trans
    (AffineEquiv.constVAdd ℝ Space t)

theorem affR_apply (A B : Fin 3 → Fin 3 → ℝ) (h1 h2) (t z : Space) : affR A B h1 h2 t z = t + matL A z := by
  simp [affR, add_comm]

theorem affR_coord (A B : Fin 3 → Fin 3 → ℝ) (h1 h2) (t z : Space) (i : Fin 3) :
    affR A B h1 h2 t z i = t i + (A i 0 * z 0 + A i 1 * z 1 + A i 2 * z 2) := by
  rw [affR_apply]; rfl

theorem image_hullA (g : Space ≃ᵃ[ℝ] Space) (S : Set Space) : g '' convexHull ℝ S = convexHull ℝ (g '' S) :=
  g.toAffineMap.image_convexHull S

theorem matL_eq_colMap (A : Fin 3 → Fin 3 → ℝ) :
    matL A = colMap !₂[A 0 0, A 1 0, A 2 0] !₂[A 0 1, A 1 1, A 2 1] !₂[A 0 2, A 1 2, A 2 2] := by
  apply LinearMap.ext; intro z; ext i; fin_cases i <;> simp [matL_apply, colMap_apply] <;> ring

theorem volume_affR_image (A B : Fin 3 → Fin 3 → ℝ) (h1 h2) (t : Space)
    (hd : |rdet !₂[A 0 0, A 1 0, A 2 0] !₂[A 0 1, A 1 1, A 2 1] !₂[A 0 2, A 1 2, A 2 2]| = 1) (S : Set Space) :
    volume (affR A B h1 h2 t '' S) = volume S := by
  have e : affR A B h1 h2 t '' S = t +ᵥ (matL A '' S) := by
    rw [← Set.image_vadd, Set.image_image]; congr 1
  rw [e, measure_vadd, matL_eq_colMap, volume_colMap_image, hd, ENNReal.ofReal_one, one_mul]

theorem latR_mapE (E : Space ≃ₗ[ℝ] Space) (b : Fin 3 → Space) (x : Fin 3 → ℤ) :
    latR (fun i => E (b i)) x = E (latR b x) := by
  simp [latR, map_sum, map_smul]

theorem latR_map (E : Space →ₗ[ℝ] Space) (b : Fin 3 → Space) (x : Fin 3 → ℤ) :
    latR (fun i => E (b i)) x = E (latR b x) := by
  simp [latR, map_sum, map_smul]

theorem rdet_map (E : Space →ₗ[ℝ] Space) (u v w : Space) :
    rdet (E u) (E v) (E w) = LinearMap.det E * rdet u v w := by
  have e : colMap (E u) (E v) (E w) = E ∘ₗ colMap u v w := by
    apply LinearMap.ext; intro z; simp [colMap_apply, map_add, map_smul]
  rw [← det_colMap, ← det_colMap, e, LinearMap.det_comp]

/-- **a tiling found in the frame `E`** -/
theorem tiling_of_frame {ι : Type} [Fintype ι] (E : Space ≃ₗ[ℝ] Space) {b : Fin 3 → Space}
    (hb : rdet (b 0) (b 1) (b 2) ≠ 0) {P : Set Space} (hPc : IsCompact P) (hPv : Convex ℝ P)
    (h : ι → Space ≃ᵃ[ℝ] Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) (hconj : ∀ k z, g k (E z) = E (h k z))
    (hnull : ∀ k k' (x : Fin 3 → ℤ), ¬ (k = k' ∧ x = 0) → volume (h k '' P ∩ (latR b x +ᵥ h k' '' P)) = 0)
    (hvol : ENNReal.ofReal |rdet (b 0) (b 1) (b 2)| ≤ ∑ k, volume (h k '' P)) :
    IsTiling (E '' P) (fun p : ι × (Fin 3 → ℤ) =>
      (g p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (fun i => E (b i)) p.2))) := by
  have hE : LinearMap.det (E : Space →ₗ[ℝ] Space) ≠ 0 := (LinearEquiv.isUnit_det' E).ne_zero
  have hvolE : ∀ S : Set Space, volume (E '' S) = ENNReal.ofReal |LinearMap.det (E : Space →ₗ[ℝ] Space)| * volume S :=
    fun S => Measure.addHaar_image_linearMap volume (E : Space →ₗ[ℝ] Space) S
  have himg : ∀ k, g k '' (E '' P) = E '' (h k '' P) := by
    intro k; rw [Set.image_image, Set.image_image]; congr 1; funext z; exact hconj k z
  have hvadd : ∀ (w : Space) (S : Set Space), E w +ᵥ E '' S = E '' (w +ᵥ S) := by
    intro w S; rw [← Set.image_vadd, ← Set.image_vadd, Set.image_image, Set.image_image]
    congr 1; funext z; simp [map_add]
  have hEc : Continuous (E : Space → Space) := (E : Space →ₗ[ℝ] Space).continuous_of_finiteDimensional
  refine tiling_of_cells (b := fun i => E (b i)) ?_ (hPc.image hEc) (hPv.linear_image (E : Space →ₗ[ℝ] Space)) g ?_ ?_
  · show rdet ((E : Space →ₗ[ℝ] Space) (b 0)) ((E : Space →ₗ[ℝ] Space) (b 1)) ((E : Space →ₗ[ℝ] Space) (b 2)) ≠ 0
    rw [rdet_map]; exact mul_ne_zero hE hb
  · intro k k' x hkx
    have := hnull k k' x hkx
    rw [himg, himg, latR_mapE, hvadd, ← Set.image_inter E.injective, hvolE, this, mul_zero]
  · have e1 : rdet ((fun i => E (b i)) 0) ((fun i => E (b i)) 1) ((fun i => E (b i)) 2) =
        LinearMap.det (E : Space →ₗ[ℝ] Space) * rdet (b 0) (b 1) (b 2) := rdet_map (E : Space →ₗ[ℝ] Space) _ _ _
    rw [e1, abs_mul, ENNReal.ofReal_mul (abs_nonneg _)]
    simp only [himg, hvolE, ← Finset.mul_sum]
    gcongr

/-- the triangular frame `(u, v, z) ↦ (u + v/2, √3/2 · v, z)` -/
noncomputable def hexL : Space →ₗ[ℝ] Space := colMap !₂[1, 0, 0] !₂[1 / 2, √3 / 2, 0] !₂[0, 0, 1]

theorem hexL_det : LinearMap.det hexL ≠ 0 := by
  rw [hexL, det_colMap]; simp [rdet]

noncomputable def hexF : Space ≃ₗ[ℝ] Space := LinearMap.equivOfDetNeZero hexL hexL_det

theorem hexF_apply (z : Space) : hexF z = !₂[z 0 + z 1 / 2, √3 / 2 * z 1, z 2] := by
  show hexL z = _
  ext i; fin_cases i <;> simp [hexL, colMap_apply] <;> ring

end GoldbergRevisited
