module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-XXX and 7-XXXI (screw tetrahedra in the regular hexagonal column): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XXX ("1/3 of inclined prism of
regular hexagonal section", F11, 15 edges) and 7-XXXI ("1/2 of 7-XXX"). Construction of the 5 Dec study: Goldberg's
screw tetrahedron `(0,0,0), (1,0,a), (0,1,2a), (0,0,3a)` (in the frame `e1, e2` at 60 degrees) cut by the regular
hexagonal column (the corners of the triangle `(0,0), (1,0), (0,1)` cut at 1/3). Here in Euclidean coordinates
(frame point `(x, y)` is `(x + y/2, sq3 y/2)`), `sq3 = Real.sqrt 3` exact, for every `a > 0`.

* `xxx_isTiling`: the screw `S` (120 degrees about the column axis, up `a`) gives 3 pieces per period; the lattice
  `(0, -sq3/3, 0)`, `(1/2, -sq3/6, 0)`, `(0, 0, 3a)` (`S^3` is the third vector). Far translates by the slabs of the
  hexagon and by height (`xxx_far`); the translates by `(0, 0, +-3a)` and the pairs in one period by planes (generated
  by `scripts/gen_xxx.py`); the volume by cones from a corner.
* `xxxi_isTiling`: 7-XXXI, the half of 7-XXX cut by the plane through its 2-fold axis and the opposite edge; 6 pieces
  per period (`S^k` and `S^k` after the half-turn about that axis).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section ScrewHex

variable (a : ℝ)

/-- the regular hexagonal column (side 1/3), heights `[a/3, 8a/3]` -/
def InCol0 (a : ℝ) (z : Space) : Prop :=
  0 ≤ z 1 ∧ z 1 ≤ sq3 / 3 ∧ 0 ≤ sq3 * z 0 - z 1 ∧ sq3 * z 0 - z 1 ≤ 2 * sq3 / 3 ∧ sq3 / 3 ≤ sq3 * z 0 + z 1 ∧
    sq3 * z 0 + z 1 ≤ sq3 ∧ a / 3 ≤ z 2 ∧ z 2 ≤ 8 * a / 3

/-- the regular hexagonal column (side 1/3), heights `[a/3, 14a/3]` -/
def InCol (a : ℝ) (z : Space) : Prop :=
  0 ≤ z 1 ∧ z 1 ≤ sq3 / 3 ∧ 0 ≤ sq3 * z 0 - z 1 ∧ sq3 * z 0 - z 1 ≤ 2 * sq3 / 3 ∧ sq3 / 3 ≤ sq3 * z 0 + z 1 ∧
    sq3 * z 0 + z 1 ≤ sq3 ∧ a / 3 ≤ z 2 ∧ z 2 ≤ 14 * a / 3

/-- the lattice of the hexagonal columns, one screw period high -/
noncomputable def xxxB : Fin 3 → Space := ![!₂[0, -(sq3 / 3), 0], !₂[1 / 2, -(sq3 / 6), 0], !₂[0, 0, 3 * a]]

variable {a}

theorem latR_xxxB (x : Fin 3 → ℤ) :
    latR (xxxB a) x = !₂[(x 1 : ℝ) / 2, -(sq3 / 3) * (x 0 : ℝ) - sq3 / 6 * (x 1 : ℝ), 3 * a * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, xxxB, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 2000000 in
/-- **translates of the column by the lattice, other than `(0, 0, +-3a)`, are separated** -/
theorem xxx_far (ha : 0 < a) {A B : Set Space} (hA : ∀ z ∈ A, InCol a z) (hB : ∀ z ∈ B, InCol a z)
    {x : Fin 3 → ℤ} (hx : x ≠ 0) (hu : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 1)) (hd : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = -1)) :
    volume (A ∩ (latR (xxxB a) x +ᵥ B)) = 0 := by
  have hc : (0 : ℝ) ≤ 3 * a := by linarith
  have hs := sq3_pos
  have hx' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨p, q, r⟩ => hx (funext fun i => by fin_cases i <;> simp [p, q, r])
  rcases (by omega : 2 ≤ x 2 ∨ x 2 ≤ -2 ∨ 2 ≤ 2 * x 0 + x 1 ∨ 2 * x 0 + x 1 ≤ -2 ∨ 2 ≤ x 0 + 2 * x 1 ∨
      x 0 + 2 * x 1 ≤ -2 ∨ 2 ≤ x 1 - x 0 ∨ x 1 - x 0 ≤ -2) with h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := 14 * a / 3) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (x 2 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := -(a / 3)) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (2 : ℝ) ≤ 2 * (x 0 : ℝ) + (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : 2 * (x 0 : ℝ) + (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := sq3 / 3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + 2 * (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, -1, 0]) (c := 2 * sq3 / 3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 0 : ℝ) + 2 * (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, 1, 0]) (c := 0) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (2 : ℝ) ≤ (x 1 : ℝ) - (x 0 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, 1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 1 : ℝ) - (x 0 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, -1, 0]) (c := -(sq3 / 3)) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hB w hw
      simp [inner3, latR_xxxB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]

variable (a)

/-- the corners of the screw heptahedron 7-XXX -/
def xxxPts : Set Space :=
  {!₂[1/3, 0, a/3], !₂[1/6, sq3/6, 2*a/3], !₂[2/3, 0, 2*a/3], !₂[1/3, sq3/3, 4*a/3],
    !₂[5/6, sq3/6, 4*a/3], !₂[2/3, 0, 5*a/3], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, 0, 7*a/3],
    !₂[1/3, sq3/3, 7*a/3], !₂[1/6, sq3/6, 8*a/3]}
/-- **the screw heptahedron 7-XXX** -/
def xxx : Set Space := convexHull ℝ (xxxPts a)
theorem isCompact_xxx : IsCompact (xxx a) := by
  have h : (xxxPts a).Finite := by unfold xxxPts; exact Set.toFinite _
  exact h.isCompact_convexHull (𝕜 := ℝ)
theorem convex_xxx : Convex ℝ (xxx a) := convex_convexHull ℝ _

noncomputable def xxxm0M : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
theorem xxxm0M_ortho : OrthoR xxxm0M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxm0M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxm0 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxm0M xxxm0M_ortho !₂[0, 0, 0 + 0 * a]

noncomputable def xxxm1M : Fin 3 → Fin 3 → ℝ := ![![-1/2, -sq3/2, 0], ![sq3/2, -1/2, 0], ![0, 0, 1]]
theorem xxxm1M_ortho : OrthoR xxxm1M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxm1M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxm1 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxm1M xxxm1M_ortho !₂[1, 0, a]

noncomputable def xxxm2M : Fin 3 → Fin 3 → ℝ := ![![-1/2, sq3/2, 0], ![-sq3/2, -1/2, 0], ![0, 0, 1]]
theorem xxxm2M_ortho : OrthoR xxxm2M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxm2M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxm2 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxm2M xxxm2M_ortho !₂[1/2, sq3/2, 2*a]

noncomputable def xxxFam : Fin 3 → Space ≃ᵃⁱ[ℝ] Space := ![xxxm0 a, xxxm1 a, xxxm2 a]

variable {a}

theorem xxxm0_apply (z : Space) : xxxm0 a z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [xxxm0, isoR_coord, xxxm0M] <;> ring

theorem xxxm1_apply (z : Space) : xxxm1 a z = !₂[-z 0/2 - sq3*z 1/2 + 1, sq3*z 0/2 - z 1/2, a + z 2] := by
  ext i; fin_cases i <;> simp [xxxm1, isoR_coord, xxxm1M] <;> ring

theorem xxxm2_apply (z : Space) : xxxm2 a z = !₂[-z 0/2 + sq3*z 1/2 + 1/2, -sq3*z 0/2 - z 1/2 + sq3/2, 2*a + z 2] := by
  ext i; fin_cases i <;> simp [xxxm2, isoR_coord, xxxm2M] <;> ring

set_option maxHeartbeats 4000000 in
theorem xxx_box (ha : 0 < a) : ∀ w ∈ xxx a, InCol0 a w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ xxxPts a, inner ℝ N v ≤ c) → ∀ z ∈ xxx a, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ xxxPts a, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ xxx a, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ xxxPts a, InCol0 a v := by
    intro v hv
    simp only [xxxPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [InCol0] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  intro z hz
  have b1 := pts 0 (-1) 0 0 (fun v hv => by obtain ⟨h, _, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 0 1 0 (sq3 / 3) (fun v hv => by obtain ⟨_, h, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts (-sq3) 1 0 0 (fun v hv => by obtain ⟨_, _, h, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts sq3 (-1) 0 (2 * sq3 / 3) (fun v hv => by obtain ⟨_, _, _, h, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts (-sq3) (-1) 0 (-(sq3 / 3)) (fun v hv => by obtain ⟨_, _, _, _, h, _, _, _⟩ := corners v hv; linarith) z hz
  have b6 := pts sq3 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, _, h, _, _⟩ := corners v hv; linarith) z hz
  have b7 := pts 0 0 (-1) (-(a / 3)) (fun v hv => by obtain ⟨_, _, _, _, _, _, h, _⟩ := corners v hv; linarith) z hz
  have b8 := pts 0 0 1 (8 * a / 3) (fun v hv => by obtain ⟨_, _, _, _, _, _, _, h⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

set_option maxHeartbeats 2000000 in
theorem xxxm0_box (ha : 0 < a) : ∀ z ∈ xxxm0 a '' xxx a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxx_box ha w hw
  simp only [InCol, xxxm0_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxm1_box (ha : 0 < a) : ∀ z ∈ xxxm1 a '' xxx a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxx_box ha w hw
  simp only [InCol, xxxm1_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxm2_box (ha : 0 < a) : ∀ z ∈ xxxm2 a '' xxx a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxx_box ha w hw
  simp only [InCol, xxxm2_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]

theorem xxxFam_box (ha : 0 < a) (k : Fin 3) : ∀ z ∈ xxxFam a k '' xxx a, InCol a z := by
  fin_cases k
  · exact xxxm0_box ha
  · exact xxxm1_box ha
  · exact xxxm2_box ha

set_option hygiene false in
macro "xxx_cases" : tactic => `(tactic| (
  rintro _ ⟨v, hv, rfl⟩
  simp only [xxxPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl))
set_option hygiene false in
macro "xxx_vcases" : tactic => `(tactic| (
  rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
  simp only [xxxPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl))

set_option maxHeartbeats 4000000 in
theorem xxx_int_0_1 (ha : 0 < a) : volume (xxxm0 a '' xxx a ∩ xxxm1 a '' xxx a) = 0 := by
  simp only [xxx, image_hull]
  refine sep_null !₂[sq3*a/9, 0, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply, xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_int_0_2 (ha : 0 < a) : volume (xxxm0 a '' xxx a ∩ xxxm2 a '' xxx a) = 0 := by
  simp only [xxx, image_hull]
  refine sep_null !₂[sq3*a/9, 0, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply, xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_int_1_2 (ha : 0 < a) : volume (xxxm1 a '' xxx a ∩ xxxm2 a '' xxx a) = 0 := by
  simp only [xxx, image_hull]
  refine sep_null !₂[-sq3*a/18, a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply, xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_0_0 (ha : 0 < a) :
    volume (xxxm0 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm0 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_0_1 (ha : 0 < a) :
    volume (xxxm0 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm1 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_0_2 (ha : 0 < a) :
    volume (xxxm0 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm2 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_1_0 (ha : 0 < a) :
    volume (xxxm1 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm0 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_1_1 (ha : 0 < a) :
    volume (xxxm1 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm1 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_1_2 (ha : 0 < a) :
    volume (xxxm1 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm2 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_2_0 (ha : 0 < a) :
    volume (xxxm2 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm0 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_2_1 (ha : 0 < a) :
    volume (xxxm2 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm1 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_up_2_2 (ha : 0 < a) :
    volume (xxxm2 a '' xxx a ∩ (!₂[0, 0, 3*a] +ᵥ xxxm2 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_0_0 (ha : 0 < a) :
    volume (xxxm0 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm0 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_0_1 (ha : 0 < a) :
    volume (xxxm0 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm1 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_0_2 (ha : 0 < a) :
    volume (xxxm0 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm2 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_1_0 (ha : 0 < a) :
    volume (xxxm1 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm0 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_1_1 (ha : 0 < a) :
    volume (xxxm1 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm1 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_1_2 (ha : 0 < a) :
    volume (xxxm1 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm2 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_2_0 (ha : 0 < a) :
    volume (xxxm2 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm0 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_2_1 (ha : 0 < a) :
    volume (xxxm2 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm1 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxx_dn_2_2 (ha : 0 < a) :
    volume (xxxm2 a '' xxx a ∩ (!₂[0, 0, -3*a] +ᵥ xxxm2 a '' xxx a)) = 0 := by
  simp only [xxx, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxx_cases <;> rw [inner3] <;> simp [xxxm2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxx_vcases <;> rw [inner3] <;> simp [xxxm2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

def xxxT0 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, 0, 2*a/3], !₂[2/3, 0, 5*a/3], !₂[5/6, sq3/6, 4*a/3]}
def xxxT1 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, sq3/3, 7*a/3], !₂[1/3, sq3/3, 4*a/3]}
def xxxT2 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[1/3, sq3/3, 7*a/3], !₂[1/3, sq3/3, 4*a/3], !₂[1/6, sq3/6, 2*a/3]}
def xxxT3 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[1/3, sq3/3, 7*a/3], !₂[1/6, sq3/6, 8*a/3], !₂[1/6, sq3/6, 2*a/3]}
def xxxT4 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, 0, 7*a/3], !₂[1/6, sq3/6, 8*a/3]}
def xxxT5 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, sq3/3, 5*a/3], !₂[2/3, 0, 5*a/3], !₂[5/6, sq3/6, 4*a/3]}
def xxxT6 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, sq3/3, 7*a/3], !₂[1/6, sq3/6, 8*a/3]}
def xxxT7 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, 0, 7*a/3], !₂[2/3, 0, 5*a/3]}

set_option maxHeartbeats 8000000 in
theorem xxx_volume (ha : 0 < a) : ENNReal.ofReal (sq3*a/6) ≤ volume (xxx a) := by
  have tsub0 : xxxT0 a ⊆ xxx a := by
    unfold xxxT0; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub1 : xxxT1 a ⊆ xxx a := by
    unfold xxxT1; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub2 : xxxT2 a ⊆ xxx a := by
    unfold xxxT2; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub3 : xxxT3 a ⊆ xxx a := by
    unfold xxxT3; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub4 : xxxT4 a ⊆ xxx a := by
    unfold xxxT4; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub5 : xxxT5 a ⊆ xxx a := by
    unfold xxxT5; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub6 : xxxT6 a ⊆ xxx a := by
    unfold xxxT6; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have tsub7 : xxxT7 a ⊆ xxx a := by
    unfold xxxT7; apply convexHull_min _ (convex_xxx a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxPts])
  have hsub : xxxT0 a ∪ xxxT1 a ∪ xxxT2 a ∪ xxxT3 a ∪ xxxT4 a ∪ xxxT5 a ∪ xxxT6 a ∪ xxxT7 a ⊆ xxx a :=
    union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (tsub0) tsub1) tsub2) tsub3) tsub4) tsub5) tsub6) tsub7
  have v0 : ENNReal.ofReal (sq3*a/108) ≤ volume (xxxT0 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v1 : ENNReal.ofReal (sq3*a/54) ≤ volume (xxxT1 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v2 : ENNReal.ofReal (sq3*a/108) ≤ volume (xxxT2 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v3 : ENNReal.ofReal (sq3*a/54) ≤ volume (xxxT3 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v4 : ENNReal.ofReal (sq3*a/27) ≤ volume (xxxT4 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v5 : ENNReal.ofReal (sq3*a/54) ≤ volume (xxxT5 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v6 : ENNReal.ofReal (sq3*a/54) ≤ volume (xxxT6 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v7 : ENNReal.ofReal (sq3*a/27) ≤ volume (xxxT7 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have n1 : volume ((xxxT0 a) ∩ xxxT1 a) = 0 := (sep_null !₂[-2*sq3*a/9, a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))
  have n2 : volume ((xxxT0 a ∪ xxxT1 a) ∩ xxxT2 a) = 0 := (null_union (sep_null !₂[-4*sq3*a/9, -a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-2*sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-2*sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n3 : volume ((xxxT0 a ∪ xxxT1 a ∪ xxxT2 a) ∩ xxxT3 a) = 0 := (null_union (null_union (sep_null !₂[-2*sq3*a/9, -a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-2*sq3*a/9, -a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-2*sq3*a/9, -a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n4 : volume ((xxxT0 a ∪ xxxT1 a ∪ xxxT2 a ∪ xxxT3 a) ∩ xxxT4 a) = 0 := (null_union (null_union (null_union (sep_null !₂[-2*sq3*a/9, a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[2*sq3*a/9, -2*a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3*a/9, -2*a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/9, -a, sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n5 : volume ((xxxT0 a ∪ xxxT1 a ∪ xxxT2 a ∪ xxxT3 a ∪ xxxT4 a) ∩ xxxT5 a) = 0 := (null_union (null_union (null_union (null_union (sep_null !₂[-2*sq3*a/9, a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[4*sq3*a/9, 0, -sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[4*sq3*a/9, a/3, -sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3*a/9, a/3, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[4*sq3*a/9, 0, -sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n6 : volume ((xxxT0 a ∪ xxxT1 a ∪ xxxT2 a ∪ xxxT3 a ∪ xxxT4 a ∪ xxxT5 a) ∩ xxxT6 a) = 0 := (null_union (null_union (null_union (null_union (null_union (sep_null !₂[-2*sq3*a/9, a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[2*sq3*a/9, -2*a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3*a/9, -2*a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[4*sq3*a/9, -a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-5*sq3*a/9, a, -sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-2*sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-4*sq3*a/9, 0, sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n7 : volume ((xxxT0 a ∪ xxxT1 a ∪ xxxT2 a ∪ xxxT3 a ∪ xxxT4 a ∪ xxxT5 a ∪ xxxT6 a) ∩ xxxT7 a) = 0 := (null_union (null_union (null_union (null_union (null_union (null_union (sep_null !₂[-2*sq3*a/9, a/3, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[2*sq3/3, -2/3, 0] (ne_zero_of_coord 1 (by simp)) (2*sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3/3, -2/3, 0] (ne_zero_of_coord 1 (by simp)) (2*sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-4*sq3*a/9, 0, sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[2*sq3/3, -2/3, 0] (ne_zero_of_coord 1 (by simp)) (2*sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (sq3*a/6) ≤ ENNReal.ofReal (sq3*a/108) + ENNReal.ofReal (sq3*a/54) + ENNReal.ofReal (sq3*a/108) + ENNReal.ofReal (sq3*a/54) + ENNReal.ofReal (sq3*a/27) + ENNReal.ofReal (sq3*a/54) + ENNReal.ofReal (sq3*a/54) + ENNReal.ofReal (sq3*a/27) := by
    rw [show (sq3*a/6) = (sq3*a/108) + (sq3*a/54) + (sq3*a/108) + (sq3*a/54) + (sq3*a/27) + (sq3*a/54) + (sq3*a/54) + (sq3*a/27) by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (le_rfl)))))))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact (union_ge (tet_meas _ _ _ _) n7 (union_ge (tet_meas _ _ _ _) n6 (union_ge (tet_meas _ _ _ _) n5 (union_ge (tet_meas _ _ _ _) n4 (union_ge (tet_meas _ _ _ _) n3 (union_ge (tet_meas _ _ _ _) n2 (union_ge (tet_meas _ _ _ _) n1 v0 v1) v2) v3) v4) v5) v6) v7)

/-- **the tiling of the screw heptahedron 7-XXX**: 3 copies per period of the hexagonal column, columns by the lattice -/
theorem xxx_isTiling (ha : 0 < a) :
    IsTiling (xxx a) (fun p : Fin 3 × (Fin 3 → ℤ) =>
      (xxxFam a p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (xxxB a) p.2))) := by
  have hdet : rdet (xxxB a 0) (xxxB a 1) (xxxB a 2) = 3 * (sq3*a/6) := by
    simp [xxxB, rdet]; ring
  have hpos : 0 < 3 * (sq3*a/6) := by nlinarith [sq3_pos, mul_pos ha sq3_pos]
  refine tiling_of_cells (b := xxxB a) (by rw [hdet]; exact hpos.ne') (isCompact_xxx a) (convex_xxx a) (xxxFam a) ?_ ?_
  · intro k k' x hkx
    by_cases hx : x = 0
    · subst hx
      rw [latR_zero, zero_vadd]
      fin_cases k <;> fin_cases k'
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxx_int_0_1 ha
      · exact xxx_int_0_2 ha
      · rw [inter_comm]; exact xxx_int_0_1 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxx_int_1_2 ha
      · rw [inter_comm]; exact xxx_int_0_2 ha
      · rw [inter_comm]; exact xxx_int_1_2 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
    by_cases hu : x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 1
    · obtain ⟨h0, h1, h2⟩ := hu
      rw [show latR (xxxB a) x = !₂[0, 0, 3*a] by rw [latR_xxxB, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]
      fin_cases k <;> fin_cases k'
      · exact xxx_up_0_0 ha
      · exact xxx_up_0_1 ha
      · exact xxx_up_0_2 ha
      · exact xxx_up_1_0 ha
      · exact xxx_up_1_1 ha
      · exact xxx_up_1_2 ha
      · exact xxx_up_2_0 ha
      · exact xxx_up_2_1 ha
      · exact xxx_up_2_2 ha
    by_cases hd : x 0 = 0 ∧ x 1 = 0 ∧ x 2 = -1
    · obtain ⟨h0, h1, h2⟩ := hd
      rw [show latR (xxxB a) x = !₂[0, 0, -3*a] by rw [latR_xxxB, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]
      fin_cases k <;> fin_cases k'
      · exact xxx_dn_0_0 ha
      · exact xxx_dn_0_1 ha
      · exact xxx_dn_0_2 ha
      · exact xxx_dn_1_0 ha
      · exact xxx_dn_1_1 ha
      · exact xxx_dn_1_2 ha
      · exact xxx_dn_2_0 ha
      · exact xxx_dn_2_1 ha
      · exact xxx_dn_2_2 ha
    · exact xxx_far ha (xxxFam_box ha k) (xxxFam_box ha k') hx hu hd
  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := xxx_volume ha
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 3 * (sq3*a/6) = (sq3*a/6) + ((sq3*a/6) + ((sq3*a/6) + (0))) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0))

/-- **the screw heptahedron 7-XXX fills space** -/
theorem xxx_fillsSpace (ha : 0 < a) : FillsSpace (xxx a) := ⟨_, _, xxx_isTiling ha⟩

variable (a)

/-- the corners of the half screw heptahedron 7-XXXI -/
def xxxiPts : Set Space :=
  {!₂[1/3, 0, a/3], !₂[1/6, sq3/6, 2*a/3], !₂[2/3, 0, 2*a/3], !₂[2/3, 0, 7*a/6],
    !₂[1/3, 0, 4*a/3], !₂[1/3, sq3/3, 4*a/3], !₂[5/6, sq3/6, 4*a/3], !₂[1/6, sq3/6, 5*a/3],
    !₂[2/3, sq3/3, 5*a/3], !₂[1/3, sq3/3, 11*a/6]}
/-- **the half screw heptahedron 7-XXXI** -/
def xxxi : Set Space := convexHull ℝ (xxxiPts a)
theorem isCompact_xxxi : IsCompact (xxxi a) := by
  have h : (xxxiPts a).Finite := by unfold xxxiPts; exact Set.toFinite _
  exact h.isCompact_convexHull (𝕜 := ℝ)
theorem convex_xxxi : Convex ℝ (xxxi a) := convex_convexHull ℝ _

noncomputable def xxxim0M : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
theorem xxxim0M_ortho : OrthoR xxxim0M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxim0M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxim0 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxim0M xxxim0M_ortho !₂[0, 0, 0 + 0 * a]

noncomputable def xxxim1M : Fin 3 → Fin 3 → ℝ := ![![-1/2, -sq3/2, 0], ![sq3/2, -1/2, 0], ![0, 0, 1]]
theorem xxxim1M_ortho : OrthoR xxxim1M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxim1M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxim1 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxim1M xxxim1M_ortho !₂[1, 0, a]

noncomputable def xxxim2M : Fin 3 → Fin 3 → ℝ := ![![-1/2, sq3/2, 0], ![-sq3/2, -1/2, 0], ![0, 0, 1]]
theorem xxxim2M_ortho : OrthoR xxxim2M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxim2M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxim2 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxim2M xxxim2M_ortho !₂[1/2, sq3/2, 2*a]

noncomputable def xxxim3M : Fin 3 → Fin 3 → ℝ := ![![1/2, sq3/2, 0], ![sq3/2, -1/2, 0], ![0, 0, -1]]
theorem xxxim3M_ortho : OrthoR xxxim3M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxim3M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxim3 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxim3M xxxim3M_ortho !₂[0, 0, 3*a]

noncomputable def xxxim4M : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]]
theorem xxxim4M_ortho : OrthoR xxxim4M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxim4M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxim4 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxim4M xxxim4M_ortho !₂[1, 0, 4*a]

noncomputable def xxxim5M : Fin 3 → Fin 3 → ℝ := ![![1/2, -sq3/2, 0], ![-sq3/2, -1/2, 0], ![0, 0, -1]]
theorem xxxim5M_ortho : OrthoR xxxim5M := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xxxim5M] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def xxxim5 : Space ≃ᵃⁱ[ℝ] Space := isoR xxxim5M xxxim5M_ortho !₂[1/2, sq3/2, 5*a]

noncomputable def xxxiFam : Fin 6 → Space ≃ᵃⁱ[ℝ] Space := ![xxxim0 a, xxxim1 a, xxxim2 a, xxxim3 a, xxxim4 a, xxxim5 a]

variable {a}

theorem xxxim0_apply (z : Space) : xxxim0 a z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [xxxim0, isoR_coord, xxxim0M] <;> ring

theorem xxxim1_apply (z : Space) : xxxim1 a z = !₂[-z 0/2 - sq3*z 1/2 + 1, sq3*z 0/2 - z 1/2, a + z 2] := by
  ext i; fin_cases i <;> simp [xxxim1, isoR_coord, xxxim1M] <;> ring

theorem xxxim2_apply (z : Space) : xxxim2 a z = !₂[-z 0/2 + sq3*z 1/2 + 1/2, -sq3*z 0/2 - z 1/2 + sq3/2, 2*a + z 2] := by
  ext i; fin_cases i <;> simp [xxxim2, isoR_coord, xxxim2M] <;> ring

theorem xxxim3_apply (z : Space) : xxxim3 a z = !₂[z 0/2 + sq3*z 1/2, sq3*z 0/2 - z 1/2, 3*a - z 2] := by
  ext i; fin_cases i <;> simp [xxxim3, isoR_coord, xxxim3M] <;> ring

theorem xxxim4_apply (z : Space) : xxxim4 a z = !₂[1 - z 0, z 1, 4*a - z 2] := by
  ext i; fin_cases i <;> simp [xxxim4, isoR_coord, xxxim4M] <;> ring

theorem xxxim5_apply (z : Space) : xxxim5 a z = !₂[z 0/2 - sq3*z 1/2 + 1/2, -sq3*z 0/2 - z 1/2 + sq3/2, 5*a - z 2] := by
  ext i; fin_cases i <;> simp [xxxim5, isoR_coord, xxxim5M] <;> ring

set_option maxHeartbeats 4000000 in
theorem xxxi_box (ha : 0 < a) : ∀ w ∈ xxxi a, InCol0 a w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ xxxiPts a, inner ℝ N v ≤ c) → ∀ z ∈ xxxi a, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ xxxiPts a, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ xxxi a, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ xxxiPts a, InCol0 a v := by
    intro v hv
    simp only [xxxiPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [InCol0] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  intro z hz
  have b1 := pts 0 (-1) 0 0 (fun v hv => by obtain ⟨h, _, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 0 1 0 (sq3 / 3) (fun v hv => by obtain ⟨_, h, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts (-sq3) 1 0 0 (fun v hv => by obtain ⟨_, _, h, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts sq3 (-1) 0 (2 * sq3 / 3) (fun v hv => by obtain ⟨_, _, _, h, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts (-sq3) (-1) 0 (-(sq3 / 3)) (fun v hv => by obtain ⟨_, _, _, _, h, _, _, _⟩ := corners v hv; linarith) z hz
  have b6 := pts sq3 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, _, h, _, _⟩ := corners v hv; linarith) z hz
  have b7 := pts 0 0 (-1) (-(a / 3)) (fun v hv => by obtain ⟨_, _, _, _, _, _, h, _⟩ := corners v hv; linarith) z hz
  have b8 := pts 0 0 1 (8 * a / 3) (fun v hv => by obtain ⟨_, _, _, _, _, _, _, h⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

set_option maxHeartbeats 2000000 in
theorem xxxim0_box (ha : 0 < a) : ∀ z ∈ xxxim0 a '' xxxi a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxxi_box ha w hw
  simp only [InCol, xxxim0_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxim1_box (ha : 0 < a) : ∀ z ∈ xxxim1 a '' xxxi a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxxi_box ha w hw
  simp only [InCol, xxxim1_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxim2_box (ha : 0 < a) : ∀ z ∈ xxxim2 a '' xxxi a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxxi_box ha w hw
  simp only [InCol, xxxim2_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxim3_box (ha : 0 < a) : ∀ z ∈ xxxim3 a '' xxxi a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxxi_box ha w hw
  simp only [InCol, xxxim3_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxim4_box (ha : 0 < a) : ∀ z ∈ xxxim4 a '' xxxi a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxxi_box ha w hw
  simp only [InCol, xxxim4_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem xxxim5_box (ha : 0 < a) : ∀ z ∈ xxxim5 a '' xxxi a, InCol a z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := xxxi_box ha w hw
  simp only [InCol, xxxim5_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le]

theorem xxxiFam_box (ha : 0 < a) (k : Fin 6) : ∀ z ∈ xxxiFam a k '' xxxi a, InCol a z := by
  fin_cases k
  · exact xxxim0_box ha
  · exact xxxim1_box ha
  · exact xxxim2_box ha
  · exact xxxim3_box ha
  · exact xxxim4_box ha
  · exact xxxim5_box ha

set_option hygiene false in
macro "xxxi_cases" : tactic => `(tactic| (
  rintro _ ⟨v, hv, rfl⟩
  simp only [xxxiPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl))
set_option hygiene false in
macro "xxxi_vcases" : tactic => `(tactic| (
  rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
  simp only [xxxiPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl))

set_option maxHeartbeats 4000000 in
theorem xxxi_int_0_1 (ha : 0 < a) : volume (xxxim0 a '' xxxi a ∩ xxxim1 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/36, -a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/12) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply, xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_0_2 (ha : 0 < a) : volume (xxxim0 a '' xxxi a ∩ xxxim2 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply, xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_0_3 (ha : 0 < a) : volume (xxxim0 a '' xxxi a ∩ xxxim3 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/36, -a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/12) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply, xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_0_4 (ha : 0 < a) : volume (xxxim0 a '' xxxi a ∩ xxxim4 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/36, -a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/12) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply, xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_0_5 (ha : 0 < a) : volume (xxxim0 a '' xxxi a ∩ xxxim5 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply, xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_1_2 (ha : 0 < a) : volume (xxxim1 a '' xxxi a ∩ xxxim2 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/36, a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply, xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_1_3 (ha : 0 < a) : volume (xxxim1 a '' xxxi a ∩ xxxim3 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/9, 0, -sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply, xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_1_4 (ha : 0 < a) : volume (xxxim1 a '' xxxi a ∩ xxxim4 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/36, a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply, xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_1_5 (ha : 0 < a) : volume (xxxim1 a '' xxxi a ∩ xxxim5 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/36, -a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply, xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_2_3 (ha : 0 < a) : volume (xxxim2 a '' xxxi a ∩ xxxim3 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/9, 0, -sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply, xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_2_4 (ha : 0 < a) : volume (xxxim2 a '' xxxi a ∩ xxxim4 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/18, -a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply, xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_2_5 (ha : 0 < a) : volume (xxxim2 a '' xxxi a ∩ xxxim5 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/18, 0, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply, xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_3_4 (ha : 0 < a) : volume (xxxim3 a '' xxxi a ∩ xxxim4 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[sq3*a/9, 0, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply, xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_3_5 (ha : 0 < a) : volume (xxxim3 a '' xxxi a ∩ xxxim5 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply, xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_int_4_5 (ha : 0 < a) : volume (xxxim4 a '' xxxi a ∩ xxxim5 a '' xxxi a) = 0 := by
  simp only [xxxi, image_hull]
  refine sep_null !₂[-sq3*a/18, a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_ <;>
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply, xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_0_0 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_0_1 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_0_2 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_0_3 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_0_4 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (7*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_0_5 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_1_0 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_1_1 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_1_2 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_1_3 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_1_4 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_1_5 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_2_0 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_2_1 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_2_2 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_2_3 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_2_4 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (7*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_2_5 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_3_0 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_3_1 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_3_2 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_3_3 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_3_4 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (7*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_3_5 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_4_0 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_4_1 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_4_2 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_4_3 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_4_4 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (7*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_4_5 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_5_0 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_5_1 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_5_2 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (2*sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_5_3 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/6) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_5_4 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (7*sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_up_5_5 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, 3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (5*sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_0_0 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_0_1 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_0_2 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_0_3 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_0_4 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_0_5 (ha : 0 < a) :
    volume (xxxim0 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim0_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_1_0 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_1_1 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_1_2 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_1_3 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_1_4 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_1_5 (ha : 0 < a) :
    volume (xxxim1 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim1_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_2_0 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_2_1 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_2_2 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_2_3 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_2_4 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_2_5 (ha : 0 < a) :
    volume (xxxim2 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim2_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_3_0 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_3_1 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_3_2 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_3_3 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_3_4 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_3_5 (ha : 0 < a) :
    volume (xxxim3 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim3_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_4_0 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_4_1 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_4_2 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_4_3 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_4_4 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_4_5 (ha : 0 < a) :
    volume (xxxim4 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim4_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_5_0 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim0 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim0_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_5_1 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim1 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim1_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_5_2 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim2 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim2_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_5_3 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim3 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim3_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_5_4 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim4 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim4_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

set_option maxHeartbeats 4000000 in
theorem xxxi_dn_5_5 (ha : 0 < a) :
    volume (xxxim5 a '' xxxi a ∩ (!₂[0, 0, -3*a] +ᵥ xxxim5 a '' xxxi a)) = 0 := by
  simp only [xxxi, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*a/18, a/6, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/9) ?_ ?_
  · xxxi_cases <;> rw [inner3] <;> simp [xxxim5_apply] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]
  · xxxi_vcases <;> rw [inner3] <;> simp [xxxim5_apply, vadd_eq_add] <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]

def xxxiT0 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, sq3/3, 4*a/3], !₂[1/3, sq3/3, 11*a/6]}
def xxxiT1 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, 0, 7*a/6], !₂[2/3, 0, 2*a/3], !₂[5/6, sq3/6, 4*a/3]}
def xxxiT2 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[1/6, sq3/6, 5*a/3], !₂[1/3, sq3/3, 4*a/3], !₂[1/6, sq3/6, 2*a/3]}
def xxxiT3 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[1/6, sq3/6, 5*a/3], !₂[1/3, sq3/3, 4*a/3], !₂[1/3, sq3/3, 11*a/6]}
def xxxiT4 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, 0, 7*a/6], !₂[1/6, sq3/6, 5*a/3], !₂[1/3, 0, 4*a/3]}
def xxxiT5 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, 0, 7*a/6], !₂[1/6, sq3/6, 5*a/3], !₂[1/3, sq3/3, 11*a/6]}
def xxxiT6 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, 0, 7*a/6], !₂[2/3, sq3/3, 5*a/3], !₂[5/6, sq3/6, 4*a/3]}
def xxxiT7 (a : ℝ) : Set Space := convexHull ℝ {!₂[1/3, 0, a/3], !₂[2/3, 0, 7*a/6], !₂[2/3, sq3/3, 5*a/3], !₂[1/3, sq3/3, 11*a/6]}

set_option maxHeartbeats 8000000 in
theorem xxxi_volume (ha : 0 < a) : ENNReal.ofReal (sq3*a/12) ≤ volume (xxxi a) := by
  have tsub0 : xxxiT0 a ⊆ xxxi a := by
    unfold xxxiT0; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub1 : xxxiT1 a ⊆ xxxi a := by
    unfold xxxiT1; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub2 : xxxiT2 a ⊆ xxxi a := by
    unfold xxxiT2; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub3 : xxxiT3 a ⊆ xxxi a := by
    unfold xxxiT3; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub4 : xxxiT4 a ⊆ xxxi a := by
    unfold xxxiT4; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub5 : xxxiT5 a ⊆ xxxi a := by
    unfold xxxiT5; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub6 : xxxiT6 a ⊆ xxxi a := by
    unfold xxxiT6; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have tsub7 : xxxiT7 a ⊆ xxxi a := by
    unfold xxxiT7; apply convexHull_min _ (convex_xxxi a)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xxxiPts])
  have hsub : xxxiT0 a ∪ xxxiT1 a ∪ xxxiT2 a ∪ xxxiT3 a ∪ xxxiT4 a ∪ xxxiT5 a ∪ xxxiT6 a ∪ xxxiT7 a ⊆ xxxi a :=
    union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (tsub0) tsub1) tsub2) tsub3) tsub4) tsub5) tsub6) tsub7
  have v0 : ENNReal.ofReal (sq3*a/108) ≤ volume (xxxiT0 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v1 : ENNReal.ofReal (sq3*a/216) ≤ volume (xxxiT1 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v2 : ENNReal.ofReal (sq3*a/108) ≤ volume (xxxiT2 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v3 : ENNReal.ofReal (sq3*a/216) ≤ volume (xxxiT3 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v4 : ENNReal.ofReal (sq3*a/108) ≤ volume (xxxiT4 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v5 : ENNReal.ofReal (sq3*a/54) ≤ volume (xxxiT5 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v6 : ENNReal.ofReal (sq3*a/108) ≤ volume (xxxiT6 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have v7 : ENNReal.ofReal (sq3*a/54) ≤ volume (xxxiT7 a) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])]; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])
  have n1 : volume ((xxxiT0 a) ∩ xxxiT1 a) = 0 := (sep_null !₂[5*sq3*a/36, -a/12, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))
  have n2 : volume ((xxxiT0 a ∪ xxxiT1 a) ∩ xxxiT2 a) = 0 := (null_union (sep_null !₂[-sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-5*sq3*a/18, -a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n3 : volume ((xxxiT0 a ∪ xxxiT1 a ∪ xxxiT2 a) ∩ xxxiT3 a) = 0 := (null_union (null_union (sep_null !₂[-sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-5*sq3*a/18, -a/3, sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n4 : volume ((xxxiT0 a ∪ xxxiT1 a ∪ xxxiT2 a ∪ xxxiT3 a) ∩ xxxiT4 a) = 0 := (null_union (null_union (null_union (sep_null !₂[-5*sq3*a/36, -a/4, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-5*sq3*a/36, -a/4, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-sq3*a/18, -a/2, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-sq3*a/18, -a/2, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n5 : volume ((xxxiT0 a ∪ xxxiT1 a ∪ xxxiT2 a ∪ xxxiT3 a ∪ xxxiT4 a) ∩ xxxiT5 a) = 0 := (null_union (null_union (null_union (null_union (sep_null !₂[-5*sq3*a/36, -a/4, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-5*sq3*a/36, -a/4, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/18, -a/6, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[7*sq3*a/36, -a/4, sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/12) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/36, 7*a/12, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n6 : volume ((xxxiT0 a ∪ xxxiT1 a ∪ xxxiT2 a ∪ xxxiT3 a ∪ xxxiT4 a ∪ xxxiT5 a) ∩ xxxiT6 a) = 0 := (null_union (null_union (null_union (null_union (null_union (sep_null !₂[5*sq3*a/18, a/6, -sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-5*sq3*a/36, a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/18, a/3, -sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/18, a/3, -sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/36, a/4, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/36, a/4, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have n7 : volume ((xxxiT0 a ∪ xxxiT1 a ∪ xxxiT2 a ∪ xxxiT3 a ∪ xxxiT4 a ∪ xxxiT5 a ∪ xxxiT6 a) ∩ xxxiT7 a) = 0 := (null_union (null_union (null_union (null_union (null_union (null_union (sep_null !₂[sq3*a/18, -a/2, sq3/9] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])) (sep_null !₂[-5*sq3*a/36, a/12, sq3/18] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[sq3/3, 0, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3/9) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/36, a/4, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[5*sq3*a/36, a/4, -sq3/18] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sq3*a/36) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (sep_null !₂[-5*sq3*a/18, -a/6, sq3/9] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]))) (-sq3*a/18) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> nlinarith [ha.le, mul_pos ha ha, mul_pos ha sq3_pos, mul_pos (mul_pos ha ha) sq3_pos, sq3_mul, sq3_pos, sq3_lo, sq3_hi, congrArg (· * a) sq3_mul, congrArg (· * (a * a)) sq3_mul])))
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (sq3*a/12) ≤ ENNReal.ofReal (sq3*a/108) + ENNReal.ofReal (sq3*a/216) + ENNReal.ofReal (sq3*a/108) + ENNReal.ofReal (sq3*a/216) + ENNReal.ofReal (sq3*a/108) + ENNReal.ofReal (sq3*a/54) + ENNReal.ofReal (sq3*a/108) + ENNReal.ofReal (sq3*a/54) := by
    rw [show (sq3*a/12) = (sq3*a/108) + (sq3*a/216) + (sq3*a/108) + (sq3*a/216) + (sq3*a/108) + (sq3*a/54) + (sq3*a/108) + (sq3*a/54) by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (le_rfl)))))))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact (union_ge (tet_meas _ _ _ _) n7 (union_ge (tet_meas _ _ _ _) n6 (union_ge (tet_meas _ _ _ _) n5 (union_ge (tet_meas _ _ _ _) n4 (union_ge (tet_meas _ _ _ _) n3 (union_ge (tet_meas _ _ _ _) n2 (union_ge (tet_meas _ _ _ _) n1 v0 v1) v2) v3) v4) v5) v6) v7)

/-- **the tiling of the half screw heptahedron 7-XXXI**: 6 copies per period of the hexagonal column, columns by the lattice -/
theorem xxxi_isTiling (ha : 0 < a) :
    IsTiling (xxxi a) (fun p : Fin 6 × (Fin 3 → ℤ) =>
      (xxxiFam a p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (xxxB a) p.2))) := by
  have hdet : rdet (xxxB a 0) (xxxB a 1) (xxxB a 2) = 6 * (sq3*a/12) := by
    simp [xxxB, rdet]; ring
  have hpos : 0 < 6 * (sq3*a/12) := by nlinarith [sq3_pos, mul_pos ha sq3_pos]
  refine tiling_of_cells (b := xxxB a) (by rw [hdet]; exact hpos.ne') (isCompact_xxxi a) (convex_xxxi a) (xxxiFam a) ?_ ?_
  · intro k k' x hkx
    by_cases hx : x = 0
    · subst hx
      rw [latR_zero, zero_vadd]
      fin_cases k <;> fin_cases k'
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxxi_int_0_1 ha
      · exact xxxi_int_0_2 ha
      · exact xxxi_int_0_3 ha
      · exact xxxi_int_0_4 ha
      · exact xxxi_int_0_5 ha
      · rw [inter_comm]; exact xxxi_int_0_1 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxxi_int_1_2 ha
      · exact xxxi_int_1_3 ha
      · exact xxxi_int_1_4 ha
      · exact xxxi_int_1_5 ha
      · rw [inter_comm]; exact xxxi_int_0_2 ha
      · rw [inter_comm]; exact xxxi_int_1_2 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxxi_int_2_3 ha
      · exact xxxi_int_2_4 ha
      · exact xxxi_int_2_5 ha
      · rw [inter_comm]; exact xxxi_int_0_3 ha
      · rw [inter_comm]; exact xxxi_int_1_3 ha
      · rw [inter_comm]; exact xxxi_int_2_3 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxxi_int_3_4 ha
      · exact xxxi_int_3_5 ha
      · rw [inter_comm]; exact xxxi_int_0_4 ha
      · rw [inter_comm]; exact xxxi_int_1_4 ha
      · rw [inter_comm]; exact xxxi_int_2_4 ha
      · rw [inter_comm]; exact xxxi_int_3_4 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
      · exact xxxi_int_4_5 ha
      · rw [inter_comm]; exact xxxi_int_0_5 ha
      · rw [inter_comm]; exact xxxi_int_1_5 ha
      · rw [inter_comm]; exact xxxi_int_2_5 ha
      · rw [inter_comm]; exact xxxi_int_3_5 ha
      · rw [inter_comm]; exact xxxi_int_4_5 ha
      · exact absurd ⟨rfl, rfl⟩ hkx
    by_cases hu : x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 1
    · obtain ⟨h0, h1, h2⟩ := hu
      rw [show latR (xxxB a) x = !₂[0, 0, 3*a] by rw [latR_xxxB, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]
      fin_cases k <;> fin_cases k'
      · exact xxxi_up_0_0 ha
      · exact xxxi_up_0_1 ha
      · exact xxxi_up_0_2 ha
      · exact xxxi_up_0_3 ha
      · exact xxxi_up_0_4 ha
      · exact xxxi_up_0_5 ha
      · exact xxxi_up_1_0 ha
      · exact xxxi_up_1_1 ha
      · exact xxxi_up_1_2 ha
      · exact xxxi_up_1_3 ha
      · exact xxxi_up_1_4 ha
      · exact xxxi_up_1_5 ha
      · exact xxxi_up_2_0 ha
      · exact xxxi_up_2_1 ha
      · exact xxxi_up_2_2 ha
      · exact xxxi_up_2_3 ha
      · exact xxxi_up_2_4 ha
      · exact xxxi_up_2_5 ha
      · exact xxxi_up_3_0 ha
      · exact xxxi_up_3_1 ha
      · exact xxxi_up_3_2 ha
      · exact xxxi_up_3_3 ha
      · exact xxxi_up_3_4 ha
      · exact xxxi_up_3_5 ha
      · exact xxxi_up_4_0 ha
      · exact xxxi_up_4_1 ha
      · exact xxxi_up_4_2 ha
      · exact xxxi_up_4_3 ha
      · exact xxxi_up_4_4 ha
      · exact xxxi_up_4_5 ha
      · exact xxxi_up_5_0 ha
      · exact xxxi_up_5_1 ha
      · exact xxxi_up_5_2 ha
      · exact xxxi_up_5_3 ha
      · exact xxxi_up_5_4 ha
      · exact xxxi_up_5_5 ha
    by_cases hd : x 0 = 0 ∧ x 1 = 0 ∧ x 2 = -1
    · obtain ⟨h0, h1, h2⟩ := hd
      rw [show latR (xxxB a) x = !₂[0, 0, -3*a] by rw [latR_xxxB, h0, h1, h2]; ext i; fin_cases i <;> simp <;> ring]
      fin_cases k <;> fin_cases k'
      · exact xxxi_dn_0_0 ha
      · exact xxxi_dn_0_1 ha
      · exact xxxi_dn_0_2 ha
      · exact xxxi_dn_0_3 ha
      · exact xxxi_dn_0_4 ha
      · exact xxxi_dn_0_5 ha
      · exact xxxi_dn_1_0 ha
      · exact xxxi_dn_1_1 ha
      · exact xxxi_dn_1_2 ha
      · exact xxxi_dn_1_3 ha
      · exact xxxi_dn_1_4 ha
      · exact xxxi_dn_1_5 ha
      · exact xxxi_dn_2_0 ha
      · exact xxxi_dn_2_1 ha
      · exact xxxi_dn_2_2 ha
      · exact xxxi_dn_2_3 ha
      · exact xxxi_dn_2_4 ha
      · exact xxxi_dn_2_5 ha
      · exact xxxi_dn_3_0 ha
      · exact xxxi_dn_3_1 ha
      · exact xxxi_dn_3_2 ha
      · exact xxxi_dn_3_3 ha
      · exact xxxi_dn_3_4 ha
      · exact xxxi_dn_3_5 ha
      · exact xxxi_dn_4_0 ha
      · exact xxxi_dn_4_1 ha
      · exact xxxi_dn_4_2 ha
      · exact xxxi_dn_4_3 ha
      · exact xxxi_dn_4_4 ha
      · exact xxxi_dn_4_5 ha
      · exact xxxi_dn_5_0 ha
      · exact xxxi_dn_5_1 ha
      · exact xxxi_dn_5_2 ha
      · exact xxxi_dn_5_3 ha
      · exact xxxi_dn_5_4 ha
      · exact xxxi_dn_5_5 ha
    · exact xxx_far ha (xxxiFam_box ha k) (xxxiFam_box ha k') hx hu hd
  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := xxxi_volume ha
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 6 * (sq3*a/12) = (sq3*a/12) + ((sq3*a/12) + ((sq3*a/12) + ((sq3*a/12) + ((sq3*a/12) + ((sq3*a/12) + (0)))))) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0)))))

/-- **the half screw heptahedron 7-XXXI fills space** -/
theorem xxxi_fillsSpace (ha : 0 < a) : FillsSpace (xxxi a) := ⟨_, _, xxxi_isTiling ha⟩

variable (a) in
/-- **Goldberg's 7-XXX**: a third of the inclined prism of regular hexagonal section (screw rise `a` per third) -/
def goldberg7XXX : Set Space := xxx a

variable (a) in
/-- **Goldberg's 7-XXXI**: half of 7-XXX -/
def goldberg7XXXI : Set Space := xxxi a

theorem goldberg7XXX_fillsSpace (ha : 0 < a) : FillsSpace (goldberg7XXX a) := xxx_fillsSpace ha
theorem goldberg7XXXI_fillsSpace (ha : 0 < a) : FillsSpace (goldberg7XXXI a) := xxxi_fillsSpace ha

end ScrewHex

end GoldbergRevisited
