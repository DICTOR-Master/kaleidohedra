module

public import GoldbergRevisited.Hepta7II
public import GoldbergRevisited.HeptaStretch

@[expose] public section

/-! Goldberg's 7-II as an inclined prism (Goldberg Revisited Part III, 13 Dec 2026).

Goldberg lists 7-I to 7-IX as "right or inclined" prisms. The inclined prism over the type-2 pentagon in the normal form
of `Hepta7II` (glide `(x, y) ↦ (x + 1, -y)`) with lateral vector `(κ₁ H, κ₂ H, H)` is the image of the right prism under
the shear `(x, y, z) ↦ (x + κ₁ z, y + κ₂ z, z)`. The type-2 tiling uses the identity, the glide `g`, the half-turn `s` and
the glide `s g`, with linear parts `diag(±1, ±1)`. Composing each motion that reverses `x` (for `κ₂ = 0`) or `y` (for
`κ₁ = 0`) with the flip `z ↦ H - z`, which maps the right prism to itself, gives the same copies with linear parts
`diag(e₁, e₂, σ)` that commute with the shear; conjugating by the shear (`isTiling_conj`) tiles space by the inclined
prism. So every inclined 7-II prism whose lateral edges lean along the glide axis or across it fills space
(`goldberg7IIi_along`, `goldberg7IIi_across`). With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section P7IIi

/-- the shear `(x, y, z) ↦ (x + κ₁ z, y + κ₂ z, z)` -/
def shM (κ₁ κ₂ : ℝ) : Fin 3 → Fin 3 → ℝ := ![![1, 0, κ₁], ![0, 1, κ₂], ![0, 0, 1]]

noncomputable def shearL (κ₁ κ₂ : ℝ) : Space ≃L[ℝ] Space :=
  (LinearEquiv.ofLinear (matL (shM κ₁ κ₂)) (matL (shM (-κ₁) (-κ₂)))
    (by apply LinearMap.ext; intro z; ext i; fin_cases i <;> simp [matL_apply, shM])
    (by apply LinearMap.ext; intro z; ext i; fin_cases i <;> simp [matL_apply, shM])).toContinuousLinearEquiv

theorem shearL_coord (κ₁ κ₂ : ℝ) (z : Space) :
    shearL κ₁ κ₂ z = !₂[z 0 + κ₁ * z 2, z 1 + κ₂ * z 2, z 2] := by
  ext i; fin_cases i <;> simp [shearL, matL_apply, shM]

/-- **the inclined 7-II prism**: bottom the pentagon at height 0, top the pentagon moved by `(κ₁ H, κ₂ H, H)` -/
def goldberg7IIi (a2 b1 b2 l H κ₁ κ₂ : ℝ) : Set Space :=
  convexHull ℝ (liftP 0 '' t2S a2 b1 b2 l ∪ (fun p : ℝ × ℝ => !₂[p.1 + κ₁ * H, p.2 + κ₂ * H, H]) '' t2S a2 b1 b2 l)

/-- the diagonal matrix -/
def dg (a b c : ℝ) : Fin 3 → Fin 3 → ℝ := ![![a, 0, 0], ![0, b, 0], ![0, 0, c]]

theorem orthoR_dg {a b c : ℝ} (ha : a * a = 1) (hb : b * b = 1) (hc : c * c = 1) : OrthoR (dg a b c) := by
  unfold OrthoR dg; simp [ha, hb, hc]

theorem sq_one_of {x : ℝ} (h : x = 1 ∨ x = -1) : x * x = 1 := by rcases h with h | h <;> rw [h] <;> norm_num

theorem t2e1_sq (k : Fin 4) : t2e1 k * t2e1 k = 1 := by fin_cases k <;> simp [t2e1]
theorem t2e2_sq (k : Fin 4) : t2e2 k * t2e2 k = 1 := by fin_cases k <;> simp [t2e2]

variable {a2 b1 b2 l H : ℝ} {σ : Fin 4 → ℝ} (hσ : ∀ k, σ k = 1 ∨ σ k = -1)

/-- the four motions with the height reversed where `σ k = -1` -/
noncomputable def t2cellS (a2 b1 b2 H : ℝ) (σ : Fin 4 → ℝ) (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (k : Fin 4) :
    Space ≃ᵃⁱ[ℝ] Space :=
  isoR (dg (t2e1 k) (t2e2 k) (σ k)) (orthoR_dg (t2e1_sq k) (t2e2_sq k) (sq_one_of (hσ k)))
    !₂[t2c1 b1 k, t2c2 a2 b2 k, H * (1 - σ k) / 2]

/-- the same motions after the shear -/
noncomputable def t2cellT (a2 b1 b2 H κ₁ κ₂ : ℝ) (σ : Fin 4 → ℝ) (hσ : ∀ k, σ k = 1 ∨ σ k = -1) (k : Fin 4) :
    Space ≃ᵃⁱ[ℝ] Space :=
  isoR (dg (t2e1 k) (t2e2 k) (σ k)) (orthoR_dg (t2e1_sq k) (t2e2_sq k) (sq_one_of (hσ k)))
    (shearL κ₁ κ₂ !₂[t2c1 b1 k, t2c2 a2 b2 k, H * (1 - σ k) / 2])

include hσ in
/-- the reversed motions give the same copies of the right prism -/
theorem t2cellS_image (k : Fin 4) :
    t2cellS a2 b1 b2 H σ hσ k '' goldberg7II a2 b1 b2 l H = t2cell a2 b1 b2 k '' goldberg7II a2 b1 b2 l H := by
  have hA := (t2cellS a2 b1 b2 H σ hσ k).toAffineEquiv.toAffineMap.image_convexHull
    (liftP 0 '' t2S a2 b1 b2 l ∪ liftP H '' t2S a2 b1 b2 l)
  have hB := (t2cell a2 b1 b2 k).toAffineEquiv.toAffineMap.image_convexHull
    (liftP 0 '' t2S a2 b1 b2 l ∪ liftP H '' t2S a2 b1 b2 l)
  simp only [AffineEquiv.coe_toAffineMap, AffineIsometryEquiv.coe_toAffineEquiv] at hA hB
  unfold goldberg7II
  rw [hA, hB]
  congr 1
  simp only [image_union, image_image]
  rcases hσ k with h | h
  · congr 1 <;> refine image_congr fun p _ => ?_ <;> ext i <;> fin_cases i <;>
      simp [t2cellS, isoR_coord, t2cell_apply, dg, liftP, h] <;> ring
  · rw [union_comm]
    congr 1 <;> refine image_congr fun p _ => ?_ <;> ext i <;> fin_cases i <;>
      simp [t2cellS, isoR_coord, t2cell_apply, dg, liftP, h] <;> ring

/-- the shear carries the right prism to the inclined prism -/
theorem shear_goldberg7II (κ₁ κ₂ : ℝ) :
    shearL κ₁ κ₂ '' goldberg7II a2 b1 b2 l H = goldberg7IIi a2 b1 b2 l H κ₁ κ₂ := by
  unfold goldberg7II goldberg7IIi
  rw [show (shearL κ₁ κ₂ : Space → Space) = ((shearL κ₁ κ₂ : Space →L[ℝ] Space) : Space →ₗ[ℝ] Space) from rfl,
    LinearMap.image_convexHull]
  congr 1
  simp only [image_union, image_image]
  congr 1 <;> refine image_congr fun p _ => ?_ <;> ext i <;> fin_cases i <;>
    simp [shearL_coord, liftP]

variable (hl0 : 0 < l) (hl1 : l < 1) (hH : 0 < H) (hc : ConvexPos5 (t2A a2 b1 b2 l) (t2B a2 b1 b2 l) (t2C a2 b1 b2 l)
  (t2D a2 b1 b2 l) (t2E a2 b1 b2 l))

include hσ hl0 hl1 hH hc in
/-- the right prism tiles by the reversed motions and the lattice -/
theorem t2_tilingS : IsTiling (goldberg7II a2 b1 b2 l H)
    (fun p : Fin 4 × (Fin 3 → ℤ) => (t2cellS a2 b1 b2 H σ hσ p.1).trans
      (AffineIsometryEquiv.constVAdd ℝ Space (latR (t2b a2 b2 H) p.2))) := by
  have hb : rdet (t2b a2 b2 H 0) (t2b a2 b2 H 1) (t2b a2 b2 H 2) ≠ 0 := by
    rw [t2_rdet]
    obtain ⟨t1, -, -, -, -, -, -, t8, -, t10, -⟩ := hc
    have h2 : 0 < cr2 (t2C a2 b1 b2 l - t2A a2 b1 b2 l) (t2D a2 b1 b2 l - t2A a2 b1 b2 l) := by
      have e : cr2 (t2C a2 b1 b2 l - t2A a2 b1 b2 l) (t2D a2 b1 b2 l - t2A a2 b1 b2 l) =
          cr2 (t2D a2 b1 b2 l - t2C a2 b1 b2 l) (t2A a2 b1 b2 l - t2C a2 b1 b2 l) := by
        simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e]; exact t8
    have h3 : 0 < cr2 (t2D a2 b1 b2 l - t2A a2 b1 b2 l) (t2E a2 b1 b2 l - t2A a2 b1 b2 l) := by
      have e : cr2 (t2D a2 b1 b2 l - t2A a2 b1 b2 l) (t2E a2 b1 b2 l - t2A a2 b1 b2 l) =
          cr2 (t2E a2 b1 b2 l - t2D a2 b1 b2 l) (t2A a2 b1 b2 l - t2D a2 b1 b2 l) := by
        simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e]; exact t10
    have := t2_area (a2 := a2) (b1 := b1) (b2 := b2) (l := l)
    have : 0 < a2 + b2 := by linarith
    positivity
  have hS : (t2S a2 b1 b2 l).Finite := by simp [t2S]
  have hfin : (liftP 0 '' t2S a2 b1 b2 l ∪ liftP H '' t2S a2 b1 b2 l).Finite := (hS.image _).union (hS.image _)
  refine tiling_of_local_cover (b := t2b a2 b2 H) (P := goldberg7II a2 b1 b2 l H) hb (hfin.isCompact_convexHull (𝕜 := ℝ)) (convex_convexHull ℝ _)
    ⟨_, subset_convexHull ℝ _ (Or.inl (mem_image_of_mem _ t2SA))⟩ (t2cellS a2 b1 b2 H σ hσ) ?_ ?_
  · simp only [t2cellS_image hσ]
    exact t2_open hl0 hl1 hH hc
  · simp only [t2cellS_image hσ]
    exact t2_vol hl0 hl1 hH hc

include hσ hl0 hl1 hH hc in
/-- **inclined 7-II fills space** whenever the shear commutes with every reversed motion -/
theorem goldberg7IIi_fillsSpace {κ₁ κ₂ : ℝ} (hκ : ∀ k, κ₁ * σ k = t2e1 k * κ₁ ∧ κ₂ * σ k = t2e2 k * κ₂) :
    FillsSpace (goldberg7IIi a2 b1 b2 l H κ₁ κ₂) := by
  rw [← shear_goldberg7II]
  refine fillsSpace_conj (shearL κ₁ κ₂) (t2_tilingS hσ hl0 hl1 hH hc)
    (g' := fun p : Fin 4 × (Fin 3 → ℤ) => (t2cellT a2 b1 b2 H κ₁ κ₂ σ hσ p.1).trans
      (AffineIsometryEquiv.constVAdd ℝ Space (shearL κ₁ κ₂ (latR (t2b a2 b2 H) p.2)))) ?_
  intro p z
  obtain ⟨h1, h2⟩ := hκ p.1
  simp only [AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add, map_add]
  ext i; fin_cases i <;> simp [t2cellS, t2cellT, isoR_coord, shearL_coord, dg] <;>
    first | linear_combination (z 2) * h1 | linear_combination (z 2) * h2 | ring

include hl0 hl1 hH hc in
/-- **the lateral edges lean along the glide axis**: every inclined 7-II prism `(κ H, 0, H)` fills space -/
theorem goldberg7IIi_along (κ : ℝ) : FillsSpace (goldberg7IIi a2 b1 b2 l H κ 0) :=
  goldberg7IIi_fillsSpace (σ := t2e1) (fun k => by fin_cases k <;> simp [t2e1]) hl0 hl1 hH hc
    (fun k => ⟨mul_comm _ _, by simp⟩)

include hl0 hl1 hH hc in
/-- **the lateral edges lean across the glide axis**: every inclined 7-II prism `(0, κ H, H)` fills space -/
theorem goldberg7IIi_across (κ : ℝ) : FillsSpace (goldberg7IIi a2 b1 b2 l H 0 κ) :=
  goldberg7IIi_fillsSpace (σ := t2e2) (fun k => by fin_cases k <;> simp [t2e2]) hl0 hl1 hH hc
    (fun k => ⟨by simp, mul_comm _ _⟩)

end P7IIi

example : FillsSpace (goldberg7IIi 1 (-1/2) 3 (1/2) 1 (2/3) 0) :=
  goldberg7IIi_along (by norm_num) (by norm_num) one_pos t2_member _

end GoldbergRevisited
