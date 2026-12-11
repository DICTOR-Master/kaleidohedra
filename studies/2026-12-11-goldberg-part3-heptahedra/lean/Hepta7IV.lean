module

public import GoldbergRevisited.HeptaCell
public import GoldbergRevisited.HexaHexagon

@[expose] public section

/-!
# Goldberg's 7-IV and 7-IV-s (prisms on Reinhardt's type-4 pentagon): every right prism fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-IV ("pentagonal prism (right or
inclined), type 4; A = C = pi/2, a = b, c = d") and 7-IV-s ("symmetric type 4, 1/2 of pentagonal prism").

**Normal form.** A rotation-dilation about `A` commutes with the quarter-turns, so a type-4 pentagon may be taken with
`A = 0`, `C = (1, 0)`, `B = (b1, b2)`; then `D = (1 + b2, 1 - b1)`, `E = (-b2, b1)` (right angles at `A` and `C`,
`|EA| = |AB|`, `|BC| = |CD|`), area `1/2`. It is convex exactly when `b2 <= 0`, `b1 + b2 >= 0`, `b1 - b2 <= 1`.

* `t4_isTiling`: the right prism of height `h` (`t4 b1 b2 h`), its quarter-turns about the `z`-axis and the lattice
  `(1, -1, 0)`, `(1, 1, 0)`, `(0, 0, h)`: every two pieces are separated by a plane (a layer plane, or the plane of a
  lateral face of one of them; generated and checked by `scripts/gen_t4.py`), and the volume `h/2` (three triangular
  prisms) is a quarter of the covolume `2h`.
* `t4C_fillsSpace`: every type-4 pentagon with `A = 0` and any `C != 0` (the rotation-dilation `C`, `tiles_map`).
* 7-IV-s: the symmetric pentagons are `b1 = 1/2` (mirror `x = 1/2` through `B` and the midpoint of `DE`); the half-turn
  about the line `x = 1/2`, `z = h/2` maps the prism to itself, so every plane through that line halves it
  (`goldberg7IVs_fillsSpace`).
* Inclined prisms are not covered (the quarter-turns do not lift to an inclined column).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TypeFour

variable (b1 b2 h : ℝ)

/-- the ten corners of the right prism on the type-4 pentagon -/
def t4Pts : Set Space :=
  {!₂[0, 0, 0], !₂[b1, b2, 0], !₂[1, 0, 0], !₂[b2 + 1, 1 - b1, 0], !₂[-b2, b1, 0],
    !₂[0, 0, h], !₂[b1, b2, h], !₂[1, 0, h], !₂[b2 + 1, 1 - b1, h], !₂[-b2, b1, h]}

/-- **the right prism on the type-4 pentagon** -/
def t4 : Set Space := convexHull ℝ (t4Pts b1 b2 h)

theorem t4Pts_finite : (t4Pts b1 b2 h).Finite := by unfold t4Pts; exact Set.toFinite _
theorem isCompact_t4 : IsCompact (t4 b1 b2 h) := (t4Pts_finite b1 b2 h).isCompact_convexHull (𝕜 := ℝ)
theorem convex_t4 : Convex ℝ (t4 b1 b2 h) := convex_convexHull ℝ _

/-- the lattice -/
def t4B : Fin 3 → Space := ![!₂[1, -1, 0], !₂[1, 1, 0], !₂[0, 0, h]]

variable {b1 b2 h}

def t4M0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
theorem t4M0_ortho : OrthoR t4M0 := by simp only [OrthoR, t4M0]; norm_num
noncomputable def tm0 : Space ≃ᵃⁱ[ℝ] Space := isoR t4M0 t4M0_ortho 0
theorem tm0_apply (z : Space) : tm0 z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [tm0, isoR_coord, t4M0]

def t4M1 : Fin 3 → Fin 3 → ℝ := ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]]
theorem t4M1_ortho : OrthoR t4M1 := by simp only [OrthoR, t4M1]; norm_num
noncomputable def tm1 : Space ≃ᵃⁱ[ℝ] Space := isoR t4M1 t4M1_ortho 0
theorem tm1_apply (z : Space) : tm1 z = !₂[-z 1, z 0, z 2] := by
  ext i; fin_cases i <;> simp [tm1, isoR_coord, t4M1]

def t4M2 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]]
theorem t4M2_ortho : OrthoR t4M2 := by simp only [OrthoR, t4M2]; norm_num
noncomputable def tm2 : Space ≃ᵃⁱ[ℝ] Space := isoR t4M2 t4M2_ortho 0
theorem tm2_apply (z : Space) : tm2 z = !₂[-z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [tm2, isoR_coord, t4M2]

def t4M3 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]]
theorem t4M3_ortho : OrthoR t4M3 := by simp only [OrthoR, t4M3]; norm_num
noncomputable def tm3 : Space ≃ᵃⁱ[ℝ] Space := isoR t4M3 t4M3_ortho 0
theorem tm3_apply (z : Space) : tm3 z = !₂[z 1, -z 0, z 2] := by
  ext i; fin_cases i <;> simp [tm3, isoR_coord, t4M3]

noncomputable def t4Fam : Fin 4 → Space ≃ᵃⁱ[ℝ] Space := ![tm0, tm1, tm2, tm3]

theorem latR_t4B (x : Fin 3 → ℤ) :
    latR (t4B h) x = !₂[(x 0 : ℝ) + (x 1 : ℝ), -(x 0 : ℝ) + (x 1 : ℝ), h * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, t4B, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 4000000 in
theorem t4_null_0_0 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (tm0 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm0 '' t4 b1 b2 h)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, 1 - b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_0_1 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm0 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm1 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, 1 - b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 - b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_0_2 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm0 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm2 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1 - 1, b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 + b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[2*b1 - 1, 2*b2 + 1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 + b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_0_3 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm0 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm3 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_1_0 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm1 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm0 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, 1 - b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_1_1 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (tm1 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm1 '' t4 b1 b2 h)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1 - 1, b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_1_2 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm1 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm2 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1 - 1, b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 - b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_1_3 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm1 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm3 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-2*b2 - 1, 2*b1 - 1, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 + b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 + b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_2_0 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm2 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm0 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 + b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - 2*b1, -2*b2 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 + b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_2_1 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm2 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm1 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1 - 1, b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_2_2 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (tm2 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm2 '' t4 b1 b2 h)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, 1 - b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_2_3 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm2 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm3 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 - b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, 1 - b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, -b1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_3_0 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm3 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm0 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 - b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1 - 1, b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm0_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_3_1 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm3 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm1 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[2*b2 + 1, 1 - 2*b1, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 + b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b2, 1 - b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b1 + b2 + 1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm1_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_3_2 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tm3 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm2 '' t4 b1 b2 h)) = 0 := by
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1 - 1, 0] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b2, b1, 0] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm2_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

set_option maxHeartbeats 4000000 in
theorem t4_null_3_3 (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) (x : Fin 3 → ℤ) (hx : x ≠ 0) :
    volume (tm3 '' t4 b1 b2 h ∩ (latR (t4B h) x +ᵥ tm3 '' t4 b1 b2 h)) = 0 := by
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])
  simp only [t4, image_hull, ← convexHull_vadd]
  rcases (by omega : 1 ≤ x 2 ∨
      x 2 ≤ -1 ∨
      2 ≤ x 0 + x 1 ∨
      x 0 + x 1 ≤ -2 ∨
      2 ≤ -x 0 + x 1 ∨
      -x 0 + x 1 ≤ -2 ∨
      (x 0 = 1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = -1 ∧ x 1 = 0 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = 1 ∧ x 2 = 0) ∨
      (x 0 = 0 ∧ x 1 = -1 ∧ x 2 = 0)) with hc | hc | hc | hc | hc | hc | hc | hc | hc | hc
  · have hr : (1 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 0, 1] (ne_zero_of_coord 2 (by simp)) (h) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (x 2 : ℝ) ≤ -1 := by exact_mod_cast hc
    refine sep_null !₂[0, 0, -1] (ne_zero_of_coord 2 (by simp)) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1, mul_le_mul_of_nonneg_left hr hh.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : (2 : ℝ) ≤ -(x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast hc
    refine sep_null !₂[0, 1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · have hr : -(x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast hc
    refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1, b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (b1 - b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[-b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (0) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[1 - b1, -b2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (1 - b1) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
  · obtain ⟨h0, h1, h2⟩ := hc
    have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
    have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
    have r2 : (x 2 : ℝ) = (0 : ℝ) := by exact_mod_cast h2
    refine sep_null !₂[b1 - 1, b2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]))) (-b2) ?_ ?_
    · rintro _ ⟨v, hv, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]
    · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
      simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tm3_apply, latR_t4B, vadd_eq_add, r0, r1, r2] <;> nlinarith [mul_nonneg hb2 hb12.le, mul_nonneg hb2 hb3.le, mul_nonneg hb12.le hb3.le, mul_nonneg hb2 hb2, mul_nonneg hb12.le hb12.le, mul_nonneg hb3.le hb3.le, sq_nonneg (b1 - 1/2), sq_nonneg b2, sq_nonneg b1]

/-! ### Volume: three triangular prisms fanned from `A` -/

section Vol

variable (b1 b2 h)

def t4O1 : Fin 3 → Space := ![!₂[0, 0, 0], !₂[b1, b2, 0], !₂[1, 0, 0]]
def t4O2 : Fin 3 → Space := ![!₂[0, 0, 0], !₂[1, 0, 0], !₂[1 + b2, 1 - b1, 0]]
def t4O3 : Fin 3 → Space := ![!₂[0, 0, 0], !₂[1 + b2, 1 - b1, 0], !₂[-b2, b1, 0]]
def t4T (O : Fin 3 → Space) : Set Space :=
  tp O !₂[0, 0, 1] (fun _ => 0) (fun i => (fun _ : Fin 3 => (0 : ℝ)) i + h)

variable {b1 b2 h}

set_option hygiene false in
macro "pick_t4" : tactic => `(tactic| (
  simp only [t4Pts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp <;> ring1)))

theorem t4T_sub {O : Fin 3 → Space} (hO : ∀ i, O i ∈ t4Pts b1 b2 h ∧ O i + h • (!₂[0, 0, 1] : Space) ∈ t4Pts b1 b2 h) :
    t4T h O ⊆ t4 b1 b2 h := by
  unfold t4T tp
  apply convexHull_min _ (convex_t4 b1 b2 h)
  rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩)
  · apply subset_convexHull; simpa using (hO i).1
  · apply subset_convexHull; simpa using (hO i).2

theorem t4T_meas (O : Fin 3 → Space) : MeasurableSet (t4T h O) :=
  ((Set.finite_range _).union (Set.finite_range _)).isCompact_convexHull (𝕜 := ℝ) |>.isClosed.measurableSet

theorem t4T_le {O : Fin 3 → Space} {N : Space} {c : ℝ} (hN : N 2 = 0) (h0 : ∀ i, inner ℝ N (O i) ≤ c) :
    ∀ z ∈ t4T h O, inner ℝ N z ≤ c := by
  unfold t4T tp
  apply hull_inner_le
  rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩)
  · simpa using h0 i
  · have := h0 i; simp only [inner_add_right, inner_smul_right] at *
    have e : inner ℝ N (!₂[0, 0, 1] : Space) = 0 := by simp [inner3, hN]
    rw [e]; simpa using this

theorem t4T_ge {O : Fin 3 → Space} {N : Space} {c : ℝ} (hN : N 2 = 0) (h0 : ∀ i, c ≤ inner ℝ N (O i)) :
    ∀ z ∈ t4T h O, c ≤ inner ℝ N z := by
  unfold t4T tp
  apply hull_inner_ge
  rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩)
  · simpa using h0 i
  · have := h0 i; simp only [inner_add_right, inner_smul_right] at *
    have e : inner ℝ N (!₂[0, 0, 1] : Space) = 0 := by simp [inner3, hN]
    rw [e]; simpa using this

theorem t4_volume (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) :
    ENNReal.ofReal (h / 2) ≤ volume (t4 b1 b2 h) := by
  have m1 : ∀ i, t4O1 b1 b2 i ∈ t4Pts b1 b2 h ∧ t4O1 b1 b2 i + h • (!₂[0, 0, 1] : Space) ∈ t4Pts b1 b2 h := by
    intro i; fin_cases i <;> constructor <;> simp [t4O1] <;> pick_t4
  have m2 : ∀ i, t4O2 b1 b2 i ∈ t4Pts b1 b2 h ∧ t4O2 b1 b2 i + h • (!₂[0, 0, 1] : Space) ∈ t4Pts b1 b2 h := by
    intro i; fin_cases i <;> constructor <;> simp [t4O2] <;> pick_t4
  have m3 : ∀ i, t4O3 b1 b2 i ∈ t4Pts b1 b2 h ∧ t4O3 b1 b2 i + h • (!₂[0, 0, 1] : Space) ∈ t4Pts b1 b2 h := by
    intro i; fin_cases i <;> constructor <;> simp [t4O3] <;> pick_t4
  have v1 : ENNReal.ofReal (h * -b2 / 2) ≤ volume (t4T h (t4O1 b1 b2)) := by
    have := volume_tp_par_ge (t4O1 b1 b2) !₂[0, 0, 1] (fun _ => 0) h
    rwa [show rdet (t4O1 b1 b2 1 - t4O1 b1 b2 0) (t4O1 b1 b2 2 - t4O1 b1 b2 0) !₂[0, 0, 1] = -b2 by
      simp [t4O1, rdet] <;> ring1, abs_of_nonneg (mul_nonneg hh.le hb2)] at this
  have v2 : ENNReal.ofReal (h * (1 - b1) / 2) ≤ volume (t4T h (t4O2 b1 b2)) := by
    have := volume_tp_par_ge (t4O2 b1 b2) !₂[0, 0, 1] (fun _ => 0) h
    rwa [show rdet (t4O2 b1 b2 1 - t4O2 b1 b2 0) (t4O2 b1 b2 2 - t4O2 b1 b2 0) !₂[0, 0, 1] = 1 - b1 by
      simp [t4O2, rdet] <;> ring1, abs_of_nonneg (mul_nonneg hh.le (by linarith))] at this
  have v3 : ENNReal.ofReal (h * (b1 + b2) / 2) ≤ volume (t4T h (t4O3 b1 b2)) := by
    have := volume_tp_par_ge (t4O3 b1 b2) !₂[0, 0, 1] (fun _ => 0) h
    rwa [show rdet (t4O3 b1 b2 1 - t4O3 b1 b2 0) (t4O3 b1 b2 2 - t4O3 b1 b2 0) !₂[0, 0, 1] = b1 + b2 by
      simp [t4O3, rdet] <;> ring1, abs_of_nonneg (mul_nonneg hh.le hb12.le)] at this
  have nz2 : (!₂[0, 1, 0] : Space) ≠ 0 := ne_zero_of_coord 1 (by simp)
  have n12 : volume (t4T h (t4O1 b1 b2) ∩ t4T h (t4O2 b1 b2)) = 0 :=
    null_of_sides (c := 0) nz2 (t4T_le (by simp) (by intro i; fin_cases i <;> simp [t4O1, inner3] <;> linarith))
      (t4T_ge (by simp) (by intro i; fin_cases i <;> simp [t4O2, inner3] <;> linarith))
  have nzD : (!₂[-(1 - b1), 1 + b2, 0] : Space) ≠ 0 := ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith))
  have n3 : volume ((t4T h (t4O1 b1 b2) ∪ t4T h (t4O2 b1 b2)) ∩ t4T h (t4O3 b1 b2)) = 0 := by
    apply null_union
    · exact null_of_sides (c := 0) nzD (t4T_le (by simp) (by intro i; fin_cases i <;> simp [t4O1, inner3] <;> nlinarith))
        (t4T_ge (by simp) (by intro i; fin_cases i <;> simp [t4O3, inner3] <;> nlinarith))
    · exact null_of_sides (c := 0) nzD (t4T_le (by simp) (by intro i; fin_cases i <;> simp [t4O2, inner3] <;> nlinarith))
        (t4T_ge (by simp) (by intro i; fin_cases i <;> simp [t4O3, inner3] <;> nlinarith))
  have hsub : t4T h (t4O1 b1 b2) ∪ t4T h (t4O2 b1 b2) ∪ t4T h (t4O3 b1 b2) ⊆ t4 b1 b2 h :=
    union_subset (union_subset (t4T_sub m1) (t4T_sub m2)) (t4T_sub m3)
  have hsum : ENNReal.ofReal (h / 2) ≤
      ENNReal.ofReal (h * -b2 / 2) + ENNReal.ofReal (h * (1 - b1) / 2) + ENNReal.ofReal (h * (b1 + b2) / 2) := by
    rw [show h / 2 = h * -b2 / 2 + h * (1 - b1) / 2 + h * (b1 + b2) / 2 by ring]
    exact ENNReal.ofReal_add_le.trans (add_le_add ENNReal.ofReal_add_le le_rfl)
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact union_ge (t4T_meas _) n3 (union_ge (t4T_meas _) n12 v1 v2) v3

end Vol

/-! ### The prism fills space -/

/-- **the tiling of the type-4 prism**: four quarter-turns and the lattice -/
theorem t4_isTiling (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) :
    IsTiling (t4 b1 b2 h) (fun p : Fin 4 × (Fin 3 → ℤ) =>
      (t4Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (t4B h) p.2))) := by
  have hdet : rdet (t4B h 0) (t4B h 1) (t4B h 2) = 2 * h := by simp [t4B, rdet]; ring
  have hpos : 0 < 2 * h := by positivity
  refine tiling_of_cells (b := t4B h) (by rw [hdet]; exact hpos.ne') (isCompact_t4 b1 b2 h) (convex_t4 b1 b2 h)
    t4Fam ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
    · exact t4_null_0_0 hb2 hb12 hb3 hh x (fun h => hkx ⟨rfl, h⟩)
    · exact t4_null_0_1 hb2 hb12 hb3 hh x
    · exact t4_null_0_2 hb2 hb12 hb3 hh x
    · exact t4_null_0_3 hb2 hb12 hb3 hh x
    · exact t4_null_1_0 hb2 hb12 hb3 hh x
    · exact t4_null_1_1 hb2 hb12 hb3 hh x (fun h => hkx ⟨rfl, h⟩)
    · exact t4_null_1_2 hb2 hb12 hb3 hh x
    · exact t4_null_1_3 hb2 hb12 hb3 hh x
    · exact t4_null_2_0 hb2 hb12 hb3 hh x
    · exact t4_null_2_1 hb2 hb12 hb3 hh x
    · exact t4_null_2_2 hb2 hb12 hb3 hh x (fun h => hkx ⟨rfl, h⟩)
    · exact t4_null_2_3 hb2 hb12 hb3 hh x
    · exact t4_null_3_0 hb2 hb12 hb3 hh x
    · exact t4_null_3_1 hb2 hb12 hb3 hh x
    · exact t4_null_3_2 hb2 hb12 hb3 hh x
    · exact t4_null_3_3 hb2 hb12 hb3 hh x (fun h => hkx ⟨rfl, h⟩)
  · rw [hdet, Fin.sum_univ_four, abs_of_pos hpos]
    simp only [volume_isometry_image]
    have hv := t4_volume hb2 hb12 hb3 hh
    calc ENNReal.ofReal (2 * h)
        ≤ ENNReal.ofReal (h / 2) + ENNReal.ofReal (h / 2) + ENNReal.ofReal (h / 2) + ENNReal.ofReal (h / 2) := by
          rw [show 2 * h = h / 2 + h / 2 + h / 2 + h / 2 by ring]
          exact ENNReal.ofReal_add_le.trans (add_le_add (ENNReal.ofReal_add_le.trans
            (add_le_add ENNReal.ofReal_add_le le_rfl)) le_rfl)
      _ ≤ _ := add_le_add (add_le_add (add_le_add hv hv) hv) hv

/-- **the right prism on the type-4 pentagon in normal form fills space** -/
theorem t4_fillsSpace (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) :
    FillsSpace (t4 b1 b2 h) := ⟨_, _, t4_isTiling hb2 hb12 hb3 hh⟩

/-! ### Every position of `C`: the rotation-dilation -/

noncomputable def cF (c1 c2 : ℝ) : Space →ₗ[ℝ] Space := colMap !₂[c1, c2, 0] !₂[-c2, c1, 0] !₂[0, 0, 1]

theorem cF_det {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) : LinearMap.det (cF c1 c2) ≠ 0 := by
  rw [cF, det_colMap]
  have e : rdet !₂[c1, c2, 0] !₂[-c2, c1, 0] !₂[0, 0, 1] = c1 ^ 2 + c2 ^ 2 := by simp [rdet] <;> ring1
  rw [e]
  rcases hc with hc | hc <;> positivity

noncomputable def cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero (cF c1 c2) (cF_det hc)).toContinuousLinearEquiv

theorem cE_apply {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) :
    cE hc z = !₂[c1 * z 0 - c2 * z 1, c2 * z 0 + c1 * z 1, z 2] := by
  show cF c1 c2 z = _
  ext i; fin_cases i <;> simp [cF, colMap] <;> ring

theorem cE_hull {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (S : Set Space) :
    cE hc '' convexHull ℝ S = convexHull ℝ (cE hc '' S) := by
  rw [← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap, LinearMap.image_convexHull]

theorem tm0_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tm0 (cE hc z) = cE hc (tm0 z) := by
  rw [tm0_apply, cE_apply, cE_apply, tm0_apply]; ext i; fin_cases i <;> simp <;> ring
theorem tm1_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tm1 (cE hc z) = cE hc (tm1 z) := by
  rw [tm1_apply, cE_apply, cE_apply, tm1_apply]; ext i; fin_cases i <;> simp <;> ring
theorem tm2_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tm2 (cE hc z) = cE hc (tm2 z) := by
  rw [tm2_apply, cE_apply, cE_apply, tm2_apply]; ext i; fin_cases i <;> simp <;> ring
theorem tm3_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (z : Space) : tm3 (cE hc z) = cE hc (tm3 z) := by
  rw [tm3_apply, cE_apply, cE_apply, tm3_apply]; ext i; fin_cases i <;> simp <;> ring

theorem t4Fam_cE {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (k : Fin 4) (z : Space) :
    t4Fam k (cE hc z) = cE hc (t4Fam k z) := by
  fin_cases k
  · exact tm0_cE hc z
  · exact tm1_cE hc z
  · exact tm2_cE hc z
  · exact tm3_cE hc z

variable (b1 b2 h) in
/-- the corners of the right prism on the type-4 pentagon with `A = 0`, `C = (c1, c2)`, `B = (c1 b1 - c2 b2, c2 b1 + c1 b2)`:
`D = C + R(-90)(B - C)`, `E = R(90) B` -/
def t4CPts (c1 c2 : ℝ) : Set Space :=
  {!₂[0, 0, 0], !₂[c1 * b1 - c2 * b2, c2 * b1 + c1 * b2, 0], !₂[c1, c2, 0],
    !₂[c1 + (c2 * b1 + c1 * b2 - c2), c2 - (c1 * b1 - c2 * b2 - c1), 0], !₂[-(c2 * b1 + c1 * b2), c1 * b1 - c2 * b2, 0],
    !₂[0, 0, h], !₂[c1 * b1 - c2 * b2, c2 * b1 + c1 * b2, h], !₂[c1, c2, h],
    !₂[c1 + (c2 * b1 + c1 * b2 - c2), c2 - (c1 * b1 - c2 * b2 - c1), h], !₂[-(c2 * b1 + c1 * b2), c1 * b1 - c2 * b2, h]}

theorem t4C_eq {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) : cE hc '' t4 b1 b2 h = convexHull ℝ (t4CPts b1 b2 h c1 c2) := by
  rw [t4, cE_hull]
  congr 1
  simp only [t4Pts, t4CPts, image_insert_eq, image_singleton]
  repeat' first | apply insert_eq_of | apply singleton_eq_of
  all_goals (rw [cE_apply]; ext i; fin_cases i <;> simp <;> ring)

/-- **Goldberg's 7-IV: the right prism on every type-4 pentagon fills space** (`A = 0`, `C = (c1, c2) ≠ 0`, the
normalised `B` strictly convex at `D` and `E`) -/
theorem t4C_fillsSpace {c1 c2 : ℝ} (hc : c1 ≠ 0 ∨ c2 ≠ 0) (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2)
    (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) : FillsSpace (convexHull ℝ (t4CPts b1 b2 h c1 c2)) := by
  rw [← t4C_eq hc]
  refine ⟨_, fun p : Fin 4 × (Fin 3 → ℤ) => (t4Fam p.1).trans
      (AffineIsometryEquiv.constVAdd ℝ Space (cE hc (latR (t4B h) p.2))),
    tiles_map (cE hc) ?_ (t4_isTiling hb2 hb12 hb3 hh)⟩
  rintro ⟨k, x⟩ z
  simp only [AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add,
    map_add, t4Fam_cE hc]

/-! ### 7-IV-s: the symmetric pentagons `b1 = 1/2` -/

variable (h) in
/-- the half-turn about the line `x = 1/2`, `z = h/2` -/
noncomputable def t4sig : Space ≃ᵃⁱ[ℝ] Space := isoR halfTurnY halfTurnY_ortho !₂[1, 0, h]

theorem t4sig_apply (z : Space) : t4sig h z = !₂[1 - z 0, z 1, h - z 2] := by
  ext i; fin_cases i <;> simp [t4sig, isoR_coord, halfTurnY] <;> ring

theorem t4sig_t4sig (z : Space) : t4sig h (t4sig h z) = z := by
  rw [t4sig_apply, t4sig_apply]; ext i; fin_cases i <;> simp

theorem t4sig_sub : t4sig h '' t4 (1 / 2) b2 h ⊆ t4 (1 / 2) b2 h := by
  rw [t4, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [t4Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [t4sig_apply] <;> pick_t4

/-- **every plane through the 2-fold axis halves the symmetric type-4 prism into space-fillers** -/
theorem t4Half_fillsSpace (hb2 : 0 ≤ -b2) (hb : 0 < 1 / 2 + b2) (hh : 0 < h) {n₀ n₂ d : ℝ}
    (hn : ¬ (n₀ = 0 ∧ n₂ = 0)) (hd : 2 * d = n₀ + n₂ * h) :
    FillsSpace (t4 (1 / 2) b2 h ∩ {z | inner ℝ (!₂[n₀, 0, n₂] : Space) z ≤ d}) := by
  refine fillsSpace_half (t4_fillsSpace hb2 (by linarith) (by linarith) hh) (isCompact_t4 _ _ _) (convex_t4 _ _ _)
    (t4sig h) (image_eq_of_invol t4sig_t4sig t4sig_sub) t4sig_t4sig ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; rw [t4sig_apply]; simp [inner3]; linear_combination (-1 : ℝ) * hd

variable (b1 b2 h) in
/-- **Goldberg's 7-IV** (right prism, normal form) -/
def goldberg7IV : Set Space := t4 b1 b2 h

variable (b2 h) in
/-- **Goldberg's 7-IV-s**: the half of the symmetric prism (`b1 = 1/2`) below the plane `z - h/2 = m (x - 1/2)` through
its 2-fold axis -/
def goldberg7IVs (m : ℝ) : Set Space :=
  t4 (1 / 2) b2 h ∩ {z | inner ℝ (!₂[-m, 0, 1] : Space) z ≤ h / 2 - m / 2}

theorem goldberg7IV_fillsSpace (hb2 : 0 ≤ -b2) (hb12 : 0 < b1 + b2) (hb3 : 0 < 1 - b1 + b2) (hh : 0 < h) :
    FillsSpace (goldberg7IV b1 b2 h) := t4_fillsSpace hb2 hb12 hb3 hh

theorem goldberg7IVs_fillsSpace (hb2 : 0 ≤ -b2) (hb : 0 < 1 / 2 + b2) (hh : 0 < h) (m : ℝ) :
    FillsSpace (goldberg7IVs b2 h m) :=
  t4Half_fillsSpace hb2 hb hh (fun h => one_ne_zero h.2) (by ring)

end TypeFour

end GoldbergRevisited
