module

public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XIV (augmented diamond-seven) and 7-XXVI: every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XIV ("1/4 of double rhombic
dodecahedron", F18, 13 edges) and 7-XXVI ("1/2 of 7-XIV"). The augmented diamond-seven `augDS g` (`g >= 0`) is the
diamond-seven of `Hepta7XIV0.lean` (corners `(±1, 0, 0)`, `(0, ±1/2, 0)`, `(0, ±1, 1)`) with its halves `y <= 0` and
`y >= 0` moved apart by `g` and the triangular prism of length `g` inserted between them: eight corners, seven faces.

* `augDS_isTiling`: four copies tile with the lattice `(-1, -1 - g, 1)`, `(-2, 0, 0)`, `(-1, -1 - g, -1)`. In the
  diamond-seven tiling (`Hepta7XIV0.lean`) every copy is cut by a plane `y = l` and every motion fixes the
  `y`-direction; inserting a slab of width `g` along every such plane moves copy `k` by `g l_k` and stretches the lattice
  along `y` by `1 + g`. Every two pieces are separated by a plane whose normal does not depend on `g` (a coordinate
  plane for far lattice vectors; for the near ones the plane is listed, generated and checked by
  `scripts/gen_aug.py`), and the volume `1 + g` (five tetrahedra) is a quarter of the covolume `4 (1 + g)`.
* `augHalf_fillsSpace`: the half-turn about the `z`-axis maps `augDS g` to itself, so every plane through the axis
  halves it into space-fillers: 7-XXVI (`goldberg7XXVI`, the planes `x + t y = 0`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Augmented

variable (g : ℝ)

/-- the eight corners of the augmented diamond-seven -/
def augPts : Set Space :=
  {!₂[-1, -(g / 2), 0], !₂[1, -(g / 2), 0], !₂[-1, g / 2, 0], !₂[1, g / 2, 0],
    !₂[0, (1 + g) / 2, 0], !₂[0, -((1 + g) / 2), 0], !₂[0, 1 + g / 2, 1], !₂[0, -(1 + g / 2), 1]}

/-- **the augmented diamond-seven** (Goldberg's 7-XIV; `g = 0` is the diamond-seven 7-XIV-0) -/
def augDS : Set Space := convexHull ℝ (augPts g)

theorem augPts_finite : (augPts g).Finite := by unfold augPts; exact Set.toFinite _

theorem isCompact_augDS : IsCompact (augDS g) := (augPts_finite g).isCompact_convexHull (𝕜 := ℝ)

theorem convex_augDS : Convex ℝ (augDS g) := convex_convexHull ℝ _

variable {g}

/-- **the seven half-spaces holding the augmented diamond-seven** -/
theorem augDS_ineq (hg : 0 ≤ g) : ∀ z ∈ augDS g,
    0 * z 0 + 0 * z 1 + -1 * z 2 ≤ (0 : ℝ) ∧
    -1 * z 0 + 0 * z 1 + 1 * z 2 ≤ (1 : ℝ) ∧
    -1 * z 0 + -2 * z 1 + -1 * z 2 ≤ ((1 : ℝ) + (1 : ℝ) * g) ∧
    1 * z 0 + 0 * z 1 + 1 * z 2 ≤ (1 : ℝ) ∧
    1 * z 0 + -2 * z 1 + -1 * z 2 ≤ ((1 : ℝ) + (1 : ℝ) * g) ∧
    -1 * z 0 + 2 * z 1 + -1 * z 2 ≤ ((1 : ℝ) + (1 : ℝ) * g) ∧
    1 * z 0 + 2 * z 1 + -1 * z 2 ≤ ((1 : ℝ) + (1 : ℝ) * g) := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ augPts g, inner ℝ N v ≤ c) → ∀ z ∈ augDS g, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), n₀ * (-1 : ℝ) + n₁ * (-(g / 2)) + n₂ * (0 : ℝ) ≤ c → n₀ * (1 : ℝ) + n₁ * (-(g / 2)) + n₂ * (0 : ℝ) ≤ c → n₀ * (-1 : ℝ) + n₁ * (g / 2) + n₂ * (0 : ℝ) ≤ c → n₀ * (1 : ℝ) + n₁ * (g / 2) + n₂ * (0 : ℝ) ≤ c → n₀ * (0 : ℝ) + n₁ * ((1 + g) / 2) + n₂ * (0 : ℝ) ≤ c → n₀ * (0 : ℝ) + n₁ * (-((1 + g) / 2)) + n₂ * (0 : ℝ) ≤ c → n₀ * (0 : ℝ) + n₁ * (1 + g / 2) + n₂ * (1 : ℝ) ≤ c → n₀ * (0 : ℝ) + n₁ * (-(1 + g / 2)) + n₂ * (1 : ℝ) ≤ c → ∀ z ∈ augDS g, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h1 h2 h3 h4 h5 h6 h7 h8 z hz
    have := key !₂[n₀, n₁, n₂] c ?_ z hz
    · simpa [inner3] using this
    intro v hv
    simp only [augPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [inner3] <;> linarith
  intro z hz
  have f1 := pts (0) (0) (-1) (0 : ℝ) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have f2 := pts (-1) (0) (1) (1 : ℝ) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have f3 := pts (-1) (-2) (-1) ((1 : ℝ) + (1 : ℝ) * g) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have f4 := pts (1) (0) (1) (1 : ℝ) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have f5 := pts (1) (-2) (-1) ((1 : ℝ) + (1 : ℝ) * g) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have f6 := pts (-1) (2) (-1) ((1 : ℝ) + (1 : ℝ) * g) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have f7 := pts (1) (2) (-1) ((1 : ℝ) + (1 : ℝ) * g) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  exact ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

def augM0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
theorem augM0_ortho : OrthoR augM0 := by simp only [OrthoR, augM0]; norm_num
/-- copy 0 of the augmented tiling -/
noncomputable def am0 (g : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR augM0 augM0_ortho !₂[0, 0 + 0 * g, 0]
theorem am0_apply (z : Space) : am0 g z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [am0, isoR_coord, augM0] <;> ring

def augM1 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, -1]]
theorem augM1_ortho : OrthoR augM1 := by simp only [OrthoR, augM1]; norm_num
/-- copy 1 of the augmented tiling -/
noncomputable def am1 (g : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR augM1 augM1_ortho !₂[1, 1 + 1 * g, 1]
theorem am1_apply (z : Space) : am1 g z = !₂[z 0 + 1, z 1 + 1 + 1 * g, -z 2 + 1] := by
  ext i; fin_cases i <;> simp [am1, isoR_coord, augM1] <;> ring

def augM2 : Fin 3 → Fin 3 → ℝ := ![![0, 0, -1], ![0, 1, 0], ![1, 0, 0]]
theorem augM2_ortho : OrthoR augM2 := by simp only [OrthoR, augM2]; norm_num
/-- copy 2 of the augmented tiling -/
noncomputable def am2 (g : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR augM2 augM2_ortho !₂[2, 1 + 1 * g, 0]
theorem am2_apply (z : Space) : am2 g z = !₂[-z 2 + 2, z 1 + 1 + 1 * g, z 0] := by
  ext i; fin_cases i <;> simp [am2, isoR_coord, augM2] <;> ring

def augM3 : Fin 3 → Fin 3 → ℝ := ![![0, 0, 1], ![0, 1, 0], ![-1, 0, 0]]
theorem augM3_ortho : OrthoR augM3 := by simp only [OrthoR, augM3]; norm_num
/-- copy 3 of the augmented tiling -/
noncomputable def am3 (g : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR augM3 augM3_ortho !₂[0, 1 + 1 * g, 0]
theorem am3_apply (z : Space) : am3 g z = !₂[z 2, z 1 + 1 + 1 * g, -z 0] := by
  ext i; fin_cases i <;> simp [am3, isoR_coord, augM3] <;> ring

variable (g)
/-- the lattice: the diamond-seven lattice stretched along `y` by `1 + g` -/
def augB : Fin 3 → Space := ![!₂[-1, -1 + -1 * g, 1], !₂[-2, 0 + 0 * g, 0], !₂[-1, -1 + -1 * g, -1]]
noncomputable def augFam : Fin 4 → Space ≃ᵃⁱ[ℝ] Space := ![am0 g, am1 g, am2 g, am3 g]
variable {g}

theorem latR_augB (x : Fin 3 → ℤ) :
    latR (augB g) x = !₂[-1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ), (1 + g) * (-1 * (x 0 : ℝ) - 1 * (x 2 : ℝ)), 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, augB, Fin.sum_univ_three] <;> ring

theorem nz3' {n₀ n₁ n₂ : ℝ} (h : n₀ ≠ 0 ∨ n₁ ≠ 0 ∨ n₂ ≠ 0) : (!₂[n₀, n₁, n₂] : Space) ≠ 0 := by
  rcases h with h | h | h
  · exact ne_zero_of_coord 0 (by simpa using h)
  · exact ne_zero_of_coord 1 (by simpa using h)
  · exact ne_zero_of_coord 2 (by simpa using h)

theorem aug_null_0_0 (hg : 0 ≤ g) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (am0 g '' augDS g ∩ (latR (augB g) x +ᵥ am0 g '' augDS g)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  rcases (by omega : 2 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -2 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1) with h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith

theorem aug_null_0_1 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am0 g '' augDS g ∩ (latR (augB g) x +ᵥ am1 g '' augDS g)) = 0 := by
  rcases (by omega : 1 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -3 ∨
      1 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -3 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 1) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = -1 ∧ x 2 = 1) ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-3 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-3 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_0_2 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am0 g '' augDS g ∩ (latR (augB g) x +ᵥ am2 g '' augDS g)) = 0 := by
  rcases (by omega : 0 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -3 ∨
      1 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -3 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 1) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h
  · have hr : (0 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-3 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-3 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, -2, -1]) (c := ((1 : ℝ) + (1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 2, -1]) (c := ((1 : ℝ) + (1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_0_3 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am0 g '' augDS g ∩ (latR (augB g) x +ᵥ am3 g '' augDS g)) = 0 := by
  rcases (by omega : 1 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -2 ∨
      1 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -3 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = -1 ∧ x 2 = 1) ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-3 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((1 : ℝ) + ((1 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, -2, -1]) (c := ((1 : ℝ) + (1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 2, -1]) (c := ((1 : ℝ) + (1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_1_0 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am1 g '' augDS g ∩ (latR (augB g) x +ᵥ am0 g '' augDS g)) = 0 := by
  rcases (by omega : 3 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -1 ∨
      3 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -1 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 1 ∧ x 2 = -1) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = -1)) with h | h | h | h | h | h | h | h | h | h
  · have hr : (3 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (3 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, -1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, -1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_1_1 (hg : 0 ≤ g) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (am1 g '' augDS g ∩ (latR (augB g) x +ᵥ am1 g '' augDS g)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  rcases (by omega : 2 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -2 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1) with h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith

theorem aug_null_1_2 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am1 g '' augDS g ∩ (latR (augB g) x +ᵥ am2 g '' augDS g)) = 0 := by
  rcases (by omega : 1 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -2 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = -1) ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, -2, 1]) (c := ((-1 : ℝ) + (-1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 2, 1]) (c := ((3 : ℝ) + (3 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_1_3 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am1 g '' augDS g ∩ (latR (augB g) x +ᵥ am3 g '' augDS g)) = 0 := by
  rcases (by omega : 2 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -1 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -1 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = -1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = -1)) with h | h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, -1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, -2, 1]) (c := ((1 : ℝ) + (-1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 2, 1]) (c := ((5 : ℝ) + (3 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_2_0 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am2 g '' augDS g ∩ (latR (augB g) x +ᵥ am0 g '' augDS g)) = 0 := by
  rcases (by omega : 3 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ 0 ∨
      3 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -1 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2 ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = -1)) with h | h | h | h | h | h | h | h | h
  · have hr : (3 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (0 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (3 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, -1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, -2, 1]) (c := ((1 : ℝ) + (-1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 2, 1]) (c := ((5 : ℝ) + (3 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_2_1 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am2 g '' augDS g ∩ (latR (augB g) x +ᵥ am1 g '' augDS g)) = 0 := by
  rcases (by omega : 2 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -1 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 1) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, 1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, -2, -1]) (c := ((1 : ℝ) + (-1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 2, -1]) (c := ((5 : ℝ) + (3 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_2_2 (hg : 0 ≤ g) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (am2 g '' augDS g ∩ (latR (augB g) x +ᵥ am2 g '' augDS g)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  rcases (by omega : 1 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -1 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2) with h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith

theorem aug_null_2_3 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am2 g '' augDS g ∩ (latR (augB g) x +ᵥ am3 g '' augDS g)) = 0 := by
  rcases (by omega : 2 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ 0 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 1) ∨
      (x 0 = 1 ∧ x 1 = -1 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = -1)) with h | h | h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (2 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (0 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, -1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, 1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, -1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 0, 1]) (c := (-1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_3_0 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am3 g '' augDS g ∩ (latR (augB g) x +ᵥ am0 g '' augDS g)) = 0 := by
  rcases (by omega : 2 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -1 ∨
      3 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -1 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 1 ∧ x 2 = -1) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (3 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, -2, 1]) (c := ((-1 : ℝ) + (-1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 2, 1]) (c := ((3 : ℝ) + (3 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am0_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_3_1 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am3 g '' augDS g ∩ (latR (augB g) x +ᵥ am1 g '' augDS g)) = 0 := by
  rcases (by omega : 1 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -2 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      1 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 1) ∨
      (x 0 = -1 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0)) with h | h | h | h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (1 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, -2, -1]) (c := ((-1 : ℝ) + (-1 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[-1, 2, -1]) (c := ((3 : ℝ) + (3 : ℝ) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am1_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_3_2 (hg : 0 ≤ g) (x : Fin 3 → ℤ) :
    volume (am3 g '' augDS g ∩ (latR (augB g) x +ᵥ am2 g '' augDS g)) = 0 := by
  rcases (by omega : 0 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -2 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 1) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = -1)) with h | h | h | h | h | h | h | h | h | h
  · have hr : (0 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith
  · obtain ⟨h0, h1, h2⟩ := h
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (-1 : ℝ) := by exact_mod_cast h2
    refine null_of_sides (N := !₂[1, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am2_apply, latR_augB, vadd_eq_add, r0, r1, r2] <;> linarith

theorem aug_null_3_3 (hg : 0 ≤ g) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (am3 g '' augDS g ∩ (latR (augB g) x +ᵥ am3 g '' augDS g)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  rcases (by omega : 1 ≤ -1 * x 0 - 2 * x 1 - 1 * x 2 ∨
      -1 * x 0 - 2 * x 1 - 1 * x 2 ≤ -1 ∨
      2 ≤ -1 * x 0 - 1 * x 2 ∨
      -1 * x 0 - 1 * x 2 ≤ -2 ∨
      2 ≤ 1 * x 0 - 1 * x 2 ∨
      1 * x 0 - 1 * x 2 ≤ -2) with h | h | h | h | h | h
  · have hr : (1 : ℝ) ≤ -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[1, 0, 0]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : -1 * (x 0 : ℝ) - 2 * (x 1 : ℝ) - 1 * (x 2 : ℝ) ≤ (-1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[-1, 0, 0]) (c := (0 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : (2 : ℝ) ≤ -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := ((2 : ℝ) + ((3 : ℝ) / 2) * g)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : -1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := ((-1 : ℝ) / 2) * g) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> nlinarith [mul_le_mul_of_nonneg_left hr hg]
  · have hr : (2 : ℝ) ≤ 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith
  · have hr : 1 * (x 0 : ℝ) - 1 * (x 2 : ℝ) ≤ (-2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := (1 : ℝ)) (nz3' (by norm_num)) ?_ ?_
    · rintro _ ⟨w, hw, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply] <;> linarith
    · rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨f1, f2, f3, f4, f5, f6, f7⟩ := augDS_ineq hg w hw
      simp [inner3, am3_apply, latR_augB, vadd_eq_add] <;> linarith

/-! ### Volume: five tetrahedra on the corners -/

theorem tet_le' {p q r s N : Space} {c : ℝ} (hp : inner ℝ N p ≤ c) (hq : inner ℝ N q ≤ c) (hr : inner ℝ N r ≤ c)
    (hs : inner ℝ N s ≤ c) : ∀ z ∈ convexHull ℝ {p, q, r, s}, inner ℝ N z ≤ c :=
  hull_inner_le (by
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> assumption)

theorem tet_ge' {p q r s N : Space} {c : ℝ} (hp : c ≤ inner ℝ N p) (hq : c ≤ inner ℝ N q) (hr : c ≤ inner ℝ N r)
    (hs : c ≤ inner ℝ N s) : ∀ z ∈ convexHull ℝ {p, q, r, s}, c ≤ inner ℝ N z :=
  hull_inner_ge (by
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> assumption)

section Vol

variable (g)

/-- the corners, named -/
noncomputable def aA1 : Space := !₂[-1, -(g / 2), 0]
noncomputable def aA2 : Space := !₂[1, -(g / 2), 0]
noncomputable def aA3 : Space := !₂[-1, g / 2, 0]
noncomputable def aA4 : Space := !₂[1, g / 2, 0]
noncomputable def aBp : Space := !₂[0, (1 + g) / 2, 0]
noncomputable def aBm : Space := !₂[0, -((1 + g) / 2), 0]
noncomputable def aCp : Space := !₂[0, 1 + g / 2, 1]
noncomputable def aCm : Space := !₂[0, -(1 + g / 2), 1]

def tT1 : Set Space := convexHull ℝ {aA1 g, aA2 g, aBm g, aCm g}
def tT2 : Set Space := convexHull ℝ {aA3 g, aA4 g, aBp g, aCp g}
def tK1 : Set Space := convexHull ℝ {aA1 g, aA2 g, aCm g, aCp g}
def tK2 : Set Space := convexHull ℝ {aA1 g, aA2 g, aA4 g, aCp g}
def tK3 : Set Space := convexHull ℝ {aA1 g, aA3 g, aA4 g, aCp g}

variable {g}

theorem corners_mem : aA1 g ∈ augPts g ∧ aA2 g ∈ augPts g ∧ aA3 g ∈ augPts g ∧ aA4 g ∈ augPts g ∧
    aBp g ∈ augPts g ∧ aBm g ∈ augPts g ∧ aCp g ∈ augPts g ∧ aCm g ∈ augPts g := by
  simp [augPts, aA1, aA2, aA3, aA4, aBp, aBm, aCp, aCm]

theorem tet_sub {p q r s : Space} (hp : p ∈ augPts g) (hq : q ∈ augPts g) (hr : r ∈ augPts g) (hs : s ∈ augPts g) :
    convexHull ℝ {p, q, r, s} ⊆ augDS g := by
  apply convexHull_min _ (convex_augDS g)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ ‹_›

macro "ipt" : tactic => `(tactic| (simp [inner3, aA1, aA2, aA3, aA4, aBp, aBm, aCp, aCm] <;> nlinarith))

theorem volume_augDS (hg : 0 ≤ g) : ENNReal.ofReal (1 + g) ≤ volume (augDS g) := by
  obtain ⟨m1, m2, m3, m4, m5, m6, m7, m8⟩ := corners_mem (g := g)
  have hsub : tK1 g ∪ tK2 g ∪ tK3 g ∪ tT1 g ∪ tT2 g ⊆ augDS g :=
    union_subset (union_subset (union_subset (union_subset (tet_sub m1 m2 m8 m7) (tet_sub m1 m2 m4 m7))
      (tet_sub m1 m3 m4 m7)) (tet_sub m1 m2 m6 m8)) (tet_sub m3 m4 m5 m7)
  have v1 : ENNReal.ofReal ((2 + g) / 3) ≤ volume (tK1 g) := tet_vol (by
    rw [show rdet (aA2 g - aA1 g) (aCm g - aA2 g) (aCp g - aCm g) = -(2 * (2 + g)) by
      simp [rdet, aA1, aA2, aCm, aCp] <;> first | ring1 | exact Or.inl (by norm_num), abs_neg, abs_of_nonneg (by positivity)]; ring)
  have v2 : ENNReal.ofReal (g / 3) ≤ volume (tK2 g) := tet_vol (by
    rw [show rdet (aA2 g - aA1 g) (aA4 g - aA2 g) (aCp g - aA4 g) = 2 * g by
      simp [rdet, aA1, aA2, aA4, aCp] <;> first | ring1 | exact Or.inl (by norm_num), abs_of_nonneg (by positivity)]; ring)
  have v3 : ENNReal.ofReal (g / 3) ≤ volume (tK3 g) := tet_vol (by
    rw [show rdet (aA3 g - aA1 g) (aA4 g - aA3 g) (aCp g - aA4 g) = -(2 * g) by
      simp [rdet, aA1, aA3, aA4, aCp] <;> first | ring1 | exact Or.inl (by norm_num), abs_neg, abs_of_nonneg (by positivity)]; ring)
  have v4 : ENNReal.ofReal (1 / 6) ≤ volume (tT1 g) := tet_vol (by
    rw [show rdet (aA2 g - aA1 g) (aBm g - aA2 g) (aCm g - aBm g) = -1 by
      simp [rdet, aA1, aA2, aBm, aCm] <;> first | ring1 | exact Or.inl (by norm_num)]; norm_num)
  have v5 : ENNReal.ofReal (1 / 6) ≤ volume (tT2 g) := tet_vol (by
    rw [show rdet (aA4 g - aA3 g) (aBp g - aA4 g) (aCp g - aBp g) = 1 by
      simp [rdet, aA3, aA4, aBp, aCp] <;> first | ring1 | exact Or.inl (by norm_num)]; norm_num)
  -- the separating planes
  have n12 : volume (tK1 g ∩ tK2 g) = 0 := by
    refine null_of_sides (N := !₂[0, 1, -(1 + g)]) (c := -(g / 2)) (ne_zero_of_coord 1 (by simp))
      (tet_le' (by ipt) (by ipt) (by ipt) (by ipt)) (tet_ge' (by ipt) (by ipt) (by ipt) (by ipt))
  have k3le : ∀ z ∈ tK3 g, inner ℝ (!₂[g, -2, 2 + g] : Space) z ≤ 0 :=
    tet_le' (by ipt) (by ipt) (by ipt) (by ipt)
  have k12ge : ∀ z ∈ tK1 g ∪ tK2 g, 0 ≤ inner ℝ (!₂[g, -2, 2 + g] : Space) z := by
    rintro z (hz | hz)
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
  have n3 : volume ((tK1 g ∪ tK2 g) ∩ tK3 g) = 0 := by
    rw [inter_comm]; exact null_of_sides (ne_zero_of_coord 1 (by simp)) k3le k12ge
  have midge1 : ∀ z ∈ tK1 g ∪ tK2 g ∪ tK3 g, -(g / 2) ≤ inner ℝ (!₂[0, 1, 1] : Space) z := by
    rintro z ((hz | hz) | hz)
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
  have n4 : volume ((tK1 g ∪ tK2 g ∪ tK3 g) ∩ tT1 g) = 0 := by
    rw [inter_comm]
    exact null_of_sides (ne_zero_of_coord 1 (by simp)) (tet_le' (by ipt) (by ipt) (by ipt) (by ipt)) midge1
  have midge2 : ∀ z ∈ tK1 g ∪ tK2 g ∪ tK3 g, -(g / 2) ≤ inner ℝ (!₂[0, -1, 1] : Space) z := by
    rintro z ((hz | hz) | hz)
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
    · exact tet_ge' (by ipt) (by ipt) (by ipt) (by ipt) z hz
  have n5 : volume ((tK1 g ∪ tK2 g ∪ tK3 g ∪ tT1 g) ∩ tT2 g) = 0 := by
    apply null_union
    · rw [inter_comm]
      exact null_of_sides (ne_zero_of_coord 1 (by simp)) (tet_le' (by ipt) (by ipt) (by ipt) (by ipt)) midge2
    · exact null_of_sides (N := !₂[0, 1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp))
        (tet_le' (by ipt) (by ipt) (by ipt) (by ipt)) (tet_ge' (by ipt) (by ipt) (by ipt) (by ipt))
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (1 + g) ≤ ENNReal.ofReal ((2 + g) / 3) + ENNReal.ofReal (g / 3) +
      ENNReal.ofReal (g / 3) + ENNReal.ofReal (1 / 6) + ENNReal.ofReal (1 / 6) := by
    rw [show 1 + g = (2 + g) / 3 + g / 3 + g / 3 + 1 / 6 + 1 / 6 by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ le_rfl)))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact union_ge (tet_meas _ _ _ _) n5 (union_ge (tet_meas _ _ _ _) n4 (union_ge (tet_meas _ _ _ _) n3
    (union_ge (tet_meas _ _ _ _) n12 v1 v2) v3) v4) v5

end Vol

/-! ### The augmented diamond-seven fills space -/

/-- **the tiling of the augmented diamond-seven**: four copies and the stretched lattice -/
theorem augDS_isTiling (hg : 0 ≤ g) :
    IsTiling (augDS g) (fun p : Fin 4 × (Fin 3 → ℤ) =>
      (augFam g p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (augB g) p.2))) := by
  have hdet : rdet (augB g 0) (augB g 1) (augB g 2) = 4 * (1 + g) := by simp [augB, rdet]; ring
  have hpos : 0 < 4 * (1 + g) := by positivity
  refine tiling_of_cells (b := augB g) (by rw [hdet]; exact hpos.ne') (isCompact_augDS g) (convex_augDS g)
    (augFam g) ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
    · exact aug_null_0_0 hg x (fun h => hkx ⟨rfl, h⟩)
    · exact aug_null_0_1 hg x
    · exact aug_null_0_2 hg x
    · exact aug_null_0_3 hg x
    · exact aug_null_1_0 hg x
    · exact aug_null_1_1 hg x (fun h => hkx ⟨rfl, h⟩)
    · exact aug_null_1_2 hg x
    · exact aug_null_1_3 hg x
    · exact aug_null_2_0 hg x
    · exact aug_null_2_1 hg x
    · exact aug_null_2_2 hg x (fun h => hkx ⟨rfl, h⟩)
    · exact aug_null_2_3 hg x
    · exact aug_null_3_0 hg x
    · exact aug_null_3_1 hg x
    · exact aug_null_3_2 hg x
    · exact aug_null_3_3 hg x (fun h => hkx ⟨rfl, h⟩)
  · rw [hdet, Fin.sum_univ_four, abs_of_pos hpos]
    simp only [volume_isometry_image]
    have hv := volume_augDS hg
    calc ENNReal.ofReal (4 * (1 + g))
        ≤ ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) + ENNReal.ofReal (1 + g) := by
          rw [show 4 * (1 + g) = (1 + g) + (1 + g) + (1 + g) + (1 + g) by ring]
          exact ENNReal.ofReal_add_le.trans (add_le_add (ENNReal.ofReal_add_le.trans
            (add_le_add ENNReal.ofReal_add_le le_rfl)) le_rfl)
      _ ≤ _ := add_le_add (add_le_add (add_le_add hv hv) hv) hv

/-- **Goldberg's 7-XIV: the augmented diamond-seven fills space** for every `g ≥ 0` -/
theorem augDS_fillsSpace (hg : 0 ≤ g) : FillsSpace (augDS g) := ⟨_, _, augDS_isTiling hg⟩

/-! ### The halves: 7-XXVI -/

macro "pick_aug" : tactic => `(tactic| (
  simp only [augPts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp <;> ring1)))

theorem sigZ_aug : sigZ '' augDS g ⊆ augDS g := by
  rw [augDS, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [augPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [sigZ_apply] <;> pick_aug

/-- **every plane through the axis halves the augmented diamond-seven into space-fillers** -/
theorem augHalf_fillsSpace (hg : 0 ≤ g) {n₀ n₁ : ℝ} (hn : ¬ (n₀ = 0 ∧ n₁ = 0)) :
    FillsSpace (augDS g ∩ {z | inner ℝ (!₂[n₀, n₁, 0] : Space) z ≤ 0}) := by
  refine fillsSpace_half (augDS_fillsSpace hg) (isCompact_augDS g) (convex_augDS g) sigZ
    (image_eq_of_invol sigZ_sigZ sigZ_aug) sigZ_sigZ ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩
  · intro z; rw [sigZ_apply]; simp [inner3]; ring

variable (g)

/-- **Goldberg's 7-XIV** -/
def goldberg7XIV : Set Space := augDS g

/-- **Goldberg's 7-XXVI**: the half of 7-XIV by the plane `x + t y = 0` through its axis -/
def goldberg7XXVI (t : ℝ) : Set Space := augDS g ∩ {z | inner ℝ (!₂[1, t, 0] : Space) z ≤ 0}

variable {g}

theorem goldberg7XIV_fillsSpace (hg : 0 ≤ g) : FillsSpace (goldberg7XIV g) := augDS_fillsSpace hg

theorem goldberg7XXVI_fillsSpace (hg : 0 ≤ g) (t : ℝ) : FillsSpace (goldberg7XXVI g t) :=
  augHalf_fillsSpace hg (fun h => one_ne_zero h.1)

end Augmented

end GoldbergRevisited
