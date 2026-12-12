module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-XIII and 7-XIII-0 (a third of the skewed double bee-cell): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XIII ("1/3 of skewed double
bee-cell", F36, 13 edges) and 7-XIII-0 ("1/3 of skewed double bee-cell, 1/2 of space-filling octahedron", F44,
11 edges). Construction of the 5 Dec study, in Euclidean coordinates with `sq3 = Real.sqrt 3` exact.

**The cell**: the regular hexagonal prism of circumradius 1 with a bee cap of slope `u` on top (apex `(0, 0, H + u)`,
odd vertices at height `H`, even vertices at `H - u`) and one of slope `t` below, turned by 60 degrees (apex
`(0, 0, -t)`, odd vertices at `t`, even at `0`); `0 < u <= H`, `0 < t <= H`. **The piece** `bee H u t`: the third of
the cell between the half-planes through the axis and the vertices `v1`, `v3`. `t = H` is 7-XIII-0 (the lateral edges
at `v1` and `v3` shrink to points).

* `bee_isTiling`: six pieces per lattice cell (the rotations by 120 degrees about the axis, and their images under the
  half-turn about the line `x = 1/2`, `z = H`, which turns the cell over into the next layer, where the caps of equal
  slope interlock); lattice `(3/2, sq3/2, 0)`, `(0, sq3, 0)`, `(2, 0, 2H)`. Far translates by the slabs of the box of the
  two cells (`bee_far`); the near ones by generated planes (`scripts/gen_bee.py`); the volume by cones from the apex.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section BeeCell

variable (H u t : ℝ)

/-- the corners of the third of the skewed double bee-cell -/
def beePts : Set Space :=
  {!₂[0, 0, H + u], !₂[0, 0, -t], !₂[1/2, sq3/2, H], !₂[1/2, sq3/2, t],
    !₂[-1/2, sq3/2, H - u], !₂[-1/2, sq3/2, 0], !₂[-1, 0, H], !₂[-1, 0, t]}
/-- **the third of the skewed double bee-cell** -/
def bee : Set Space := convexHull ℝ (beePts H u t)
theorem isCompact_bee : IsCompact (bee H u t) := by
  have h : (beePts H u t).Finite := by unfold beePts; exact Set.toFinite _
  exact h.isCompact_convexHull (𝕜 := ℝ)
theorem convex_bee : Convex ℝ (bee H u t) := convex_convexHull ℝ _

noncomputable def beeM0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
theorem beeM0_ortho : OrthoR beeM0 := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM0] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def bm0 : Space ≃ᵃⁱ[ℝ] Space := isoR beeM0 beeM0_ortho !₂[0, 0, 0 + 0 * H]
noncomputable def beeM1 : Fin 3 → Fin 3 → ℝ := ![![-1/2, -sq3/2, 0], ![sq3/2, -1/2, 0], ![0, 0, 1]]
theorem beeM1_ortho : OrthoR beeM1 := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM1] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def bm1 : Space ≃ᵃⁱ[ℝ] Space := isoR beeM1 beeM1_ortho !₂[0, 0, 0 + 0 * H]
noncomputable def beeM2 : Fin 3 → Fin 3 → ℝ := ![![-1/2, sq3/2, 0], ![-sq3/2, -1/2, 0], ![0, 0, 1]]
theorem beeM2_ortho : OrthoR beeM2 := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM2] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def bm2 : Space ≃ᵃⁱ[ℝ] Space := isoR beeM2 beeM2_ortho !₂[0, 0, 0 + 0 * H]
noncomputable def beeM3 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]]
theorem beeM3_ortho : OrthoR beeM3 := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM3] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def bm3 : Space ≃ᵃⁱ[ℝ] Space := isoR beeM3 beeM3_ortho !₂[1, 0, 2*H]
noncomputable def beeM4 : Fin 3 → Fin 3 → ℝ := ![![1/2, sq3/2, 0], ![sq3/2, -1/2, 0], ![0, 0, -1]]
theorem beeM4_ortho : OrthoR beeM4 := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM4] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def bm4 : Space ≃ᵃⁱ[ℝ] Space := isoR beeM4 beeM4_ortho !₂[1, 0, 2*H]
noncomputable def beeM5 : Fin 3 → Fin 3 → ℝ := ![![1/2, -sq3/2, 0], ![-sq3/2, -1/2, 0], ![0, 0, -1]]
theorem beeM5_ortho : OrthoR beeM5 := by
  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [beeM5] <;> ring_nf <;> nlinarith [sq3_mul]
noncomputable def bm5 : Space ≃ᵃⁱ[ℝ] Space := isoR beeM5 beeM5_ortho !₂[1, 0, 2*H]
noncomputable def beeFam : Fin 6 → Space ≃ᵃⁱ[ℝ] Space := ![bm0 H, bm1 H, bm2 H, bm3 H, bm4 H, bm5 H]

/-- the lattice of the two-layer bee comb -/
noncomputable def beeB : Fin 3 → Space := ![!₂[3 / 2, sq3 / 2, 0], !₂[0, sq3, 0], !₂[2, 0, 2 * H]]

/-- the cell's hexagonal prism -/
def InBee0 (z : Space) : Prop :=
  -(sq3 / 2) ≤ z 1 ∧ z 1 ≤ sq3 / 2 ∧ -sq3 ≤ sq3 * z 0 + z 1 ∧ sq3 * z 0 + z 1 ≤ sq3 ∧ -sq3 ≤ sq3 * z 0 - z 1 ∧
    sq3 * z 0 - z 1 ≤ sq3 ∧ -t ≤ z 2 ∧ z 2 ≤ H + u

/-- the box of the two cells of one lattice cell -/
def InBee (z : Space) : Prop :=
  -(sq3 / 2) ≤ z 1 ∧ z 1 ≤ sq3 / 2 ∧ -sq3 ≤ sq3 * z 0 + z 1 ∧ sq3 * z 0 + z 1 ≤ 2 * sq3 ∧ -sq3 ≤ sq3 * z 0 - z 1 ∧
    sq3 * z 0 - z 1 ≤ 2 * sq3 ∧ -t ≤ z 2 ∧ z 2 ≤ 2 * H + t

variable {H u t}

theorem bm0_apply (z : Space) : bm0 H z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [bm0, isoR_coord, beeM0] <;> ring
theorem bm1_apply (z : Space) : bm1 H z = !₂[-z 0/2 - sq3*z 1/2, sq3*z 0/2 - z 1/2, z 2] := by
  ext i; fin_cases i <;> simp [bm1, isoR_coord, beeM1] <;> ring
theorem bm2_apply (z : Space) : bm2 H z = !₂[-z 0/2 + sq3*z 1/2, -sq3*z 0/2 - z 1/2, z 2] := by
  ext i; fin_cases i <;> simp [bm2, isoR_coord, beeM2] <;> ring
theorem bm3_apply (z : Space) : bm3 H z = !₂[1 - z 0, z 1, 2*H - z 2] := by
  ext i; fin_cases i <;> simp [bm3, isoR_coord, beeM3] <;> ring
theorem bm4_apply (z : Space) : bm4 H z = !₂[z 0/2 + sq3*z 1/2 + 1, sq3*z 0/2 - z 1/2, 2*H - z 2] := by
  ext i; fin_cases i <;> simp [bm4, isoR_coord, beeM4] <;> ring
theorem bm5_apply (z : Space) : bm5 H z = !₂[z 0/2 - sq3*z 1/2 + 1, -sq3*z 0/2 - z 1/2, 2*H - z 2] := by
  ext i; fin_cases i <;> simp [bm5, isoR_coord, beeM5] <;> ring

theorem latR_beeB (x : Fin 3 → ℤ) :
    latR (beeB H) x = !₂[3 / 2 * (x 0 : ℝ) + 2 * (x 2 : ℝ), sq3 / 2 * (x 0 : ℝ) + sq3 * (x 1 : ℝ), 2 * H * (x 2 : ℝ)] := by
  ext i; fin_cases i <;> simp [latR, beeB, Fin.sum_univ_three] <;> ring

set_option maxHeartbeats 4000000 in
theorem bee_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ w ∈ bee H u t, InBee0 H u t w := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ beePts H u t, inner ℝ N v ≤ c) → ∀ z ∈ bee H u t, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ beePts H u t, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ bee H u t, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using h v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ beePts H u t, InBee0 H u t v := by
    intro v hv
    simp only [beePts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [InBee0] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]
  intro z hz
  have b1 := pts 0 (-1) 0 (sq3 / 2) (fun v hv => by obtain ⟨h, _, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b2 := pts 0 1 0 (sq3 / 2) (fun v hv => by obtain ⟨_, h, _, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b3 := pts (-sq3) (-1) 0 sq3 (fun v hv => by obtain ⟨_, _, h, _, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b4 := pts sq3 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, h, _, _, _, _⟩ := corners v hv; linarith) z hz
  have b5 := pts (-sq3) 1 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, h, _, _, _⟩ := corners v hv; linarith) z hz
  have b6 := pts sq3 (-1) 0 sq3 (fun v hv => by obtain ⟨_, _, _, _, _, h, _, _⟩ := corners v hv; linarith) z hz
  have b7 := pts 0 0 (-1) t (fun v hv => by obtain ⟨_, _, _, _, _, _, h, _⟩ := corners v hv; linarith) z hz
  have b8 := pts 0 0 1 (H + u) (fun v hv => by obtain ⟨_, _, _, _, _, _, _, h⟩ := corners v hv; linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

set_option maxHeartbeats 2000000 in
theorem bm0_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ z ∈ bm0 H '' bee H u t, InBee H t z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box hu ht huH htH w hw
  simp only [InBee, bm0_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem bm1_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ z ∈ bm1 H '' bee H u t, InBee H t z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box hu ht huH htH w hw
  simp only [InBee, bm1_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem bm2_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ z ∈ bm2 H '' bee H u t, InBee H t z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box hu ht huH htH w hw
  simp only [InBee, bm2_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem bm3_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ z ∈ bm3 H '' bee H u t, InBee H t z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box hu ht huH htH w hw
  simp only [InBee, bm3_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem bm4_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ z ∈ bm4 H '' bee H u t, InBee H t z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box hu ht huH htH w hw
  simp only [InBee, bm4_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]
set_option maxHeartbeats 2000000 in
theorem bm5_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ∀ z ∈ bm5 H '' bee H u t, InBee H t z := by
  rintro _ ⟨w, hw, rfl⟩
  obtain ⟨b1, b2, b3, b4, b5, b6, b7, b8⟩ := bee_box hu ht huH htH w hw
  simp only [InBee, bm5_apply]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;>
    nlinarith [sq3_mul, sq3_pos, hu, ht, huH, htH, congrArg (· * w 0) sq3_mul, congrArg (· * w 1) sq3_mul,
      mul_le_mul_of_nonneg_left b1 sq3_pos.le, mul_le_mul_of_nonneg_left b2 sq3_pos.le,
      mul_le_mul_of_nonneg_left b3 sq3_pos.le, mul_le_mul_of_nonneg_left b4 sq3_pos.le,
      mul_le_mul_of_nonneg_left b5 sq3_pos.le, mul_le_mul_of_nonneg_left b6 sq3_pos.le]

theorem beeFam_box (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) (k : Fin 6) : ∀ z ∈ beeFam H k '' bee H u t, InBee H t z := by
  fin_cases k
  · exact bm0_box hu ht huH htH
  · exact bm1_box hu ht huH htH
  · exact bm2_box hu ht huH htH
  · exact bm3_box hu ht huH htH
  · exact bm4_box hu ht huH htH
  · exact bm5_box hu ht huH htH

set_option maxHeartbeats 2000000 in
/-- **far translates of the box of the two cells are separated** -/
theorem bee_far (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) {A B : Set Space} (hA : ∀ z ∈ A, InBee H t z) (hB : ∀ z ∈ B, InBee H t z)
    {x : Fin 3 → ℤ} (hfar : 2 ≤ x 2 ∨ x 2 ≤ -2 ∨ 2 ≤ x 0 + 2 * x 1 ∨ x 0 + 2 * x 1 ≤ -2 ∨ 3 ≤ 2 * x 0 + x 1 + 2 * x 2 ∨ 2 * x 0 + x 1 + 2 * x 2 ≤ -3 ∨ 3 ≤ x 0 - x 1 + 2 * x 2 ∨ x 0 - x 1 + 2 * x 2 ≤ -3) : volume (A ∩ (latR (beeB H) x +ᵥ B)) = 0 := by
  have hc : (0 : ℝ) ≤ 2 * H := by linarith
  have hs := sq3_pos
  rcases hfar with h | h | h | h | h | h | h | h
  · have hr : (2 : ℝ) ≤ (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, 1]) (c := 2 * H + t) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (x 2 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 0, -1]) (c := t) (ne_zero_of_coord 2 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, _, h7, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, _, _, h8⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hc]
  · have hr : (2 : ℝ) ≤ (x 0 : ℝ) + 2 * (x 1 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, 1, 0]) (c := sq3 / 2) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : (x 0 : ℝ) + 2 * (x 1 : ℝ) ≤ -2 := by exact_mod_cast h
    refine null_of_sides (N := !₂[0, -1, 0]) (c := sq3 / 2) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨h1, _, _, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, h2, _, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le]
  · have hr : (3 : ℝ) ≤ 2 * (x 0 : ℝ) + (x 1 : ℝ) + 2 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, 1, 0]) (c := 2 * sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : 2 * (x 0 : ℝ) + (x 1 : ℝ) + 2 * (x 2 : ℝ) ≤ -3 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, -1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, h3, _, _, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, h4, _, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (3 : ℝ) ≤ (x 0 : ℝ) - (x 1 : ℝ) + 2 * (x 2 : ℝ) := by exact_mod_cast h
    refine null_of_sides (N := !₂[sq3, -1, 0]) (c := 2 * sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]
  · have hr : (x 0 : ℝ) - (x 1 : ℝ) + 2 * (x 2 : ℝ) ≤ -3 := by exact_mod_cast h
    refine null_of_sides (N := !₂[-sq3, 1, 0]) (c := sq3) (ne_zero_of_coord 1 (by simp)) ?_ ?_
    · intro z hz; obtain ⟨_, _, _, _, h5, _, _, _⟩ := hA z hz; simp [inner3]; linarith
    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h6, _, _⟩ := hB w hw
      simp [inner3, latR_beeB, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hs.le, sq3_mul]

def beeT0 (H u t : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, H + u], !₂[-1, 0, t], !₂[-1/2, sq3/2, 0], !₂[0, 0, -t]}
def beeT1 (H u t : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, H + u], !₂[1/2, sq3/2, t], !₂[-1/2, sq3/2, 0], !₂[0, 0, -t]}
def beeT2 (H u t : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, H + u], !₂[-1, 0, t], !₂[-1/2, sq3/2, H - u], !₂[-1, 0, H]}
def beeT3 (H u t : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, H + u], !₂[-1, 0, t], !₂[-1/2, sq3/2, H - u], !₂[-1/2, sq3/2, 0]}
def beeT4 (H u t : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, H + u], !₂[1/2, sq3/2, t], !₂[-1/2, sq3/2, H - u], !₂[1/2, sq3/2, H]}
def beeT5 (H u t : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, H + u], !₂[1/2, sq3/2, t], !₂[-1/2, sq3/2, H - u], !₂[-1/2, sq3/2, 0]}

set_option maxHeartbeats 8000000 in
theorem bee_volume (hu : 0 < u) (ht : 0 < t) (huH : u ≤ H) (htH : t ≤ H) : ENNReal.ofReal (sq3*H/2) ≤ volume (bee H u t) := by
  have tsub0 : beeT0 H u t ⊆ bee H u t := by
    unfold beeT0; apply convexHull_min _ (convex_bee H u t)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])
  have tsub1 : beeT1 H u t ⊆ bee H u t := by
    unfold beeT1; apply convexHull_min _ (convex_bee H u t)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])
  have tsub2 : beeT2 H u t ⊆ bee H u t := by
    unfold beeT2; apply convexHull_min _ (convex_bee H u t)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])
  have tsub3 : beeT3 H u t ⊆ bee H u t := by
    unfold beeT3; apply convexHull_min _ (convex_bee H u t)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])
  have tsub4 : beeT4 H u t ⊆ bee H u t := by
    unfold beeT4; apply convexHull_min _ (convex_bee H u t)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])
  have tsub5 : beeT5 H u t ⊆ bee H u t := by
    unfold beeT5; apply convexHull_min _ (convex_bee H u t)
    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [beePts])
  have hsub : beeT0 H u t ∪ beeT1 H u t ∪ beeT2 H u t ∪ beeT3 H u t ∪ beeT4 H u t ∪ beeT5 H u t ⊆ bee H u t :=
    union_subset (union_subset (union_subset (union_subset (union_subset (tsub0) tsub1) tsub2) tsub3) tsub4) tsub5
  have v0 : ENNReal.ofReal (sq3*H/12 + sq3*t/12 + sq3*u/12) ≤ volume (beeT0 H u t) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])]; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])
  have v1 : ENNReal.ofReal (sq3*H/12 + sq3*t/12 + sq3*u/12) ≤ volume (beeT1 H u t) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])]; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])
  have v2 : ENNReal.ofReal (sq3*H/12 - sq3*t/12) ≤ volume (beeT2 H u t) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])]; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])
  have v3 : ENNReal.ofReal (sq3*H/12 - sq3*u/12) ≤ volume (beeT3 H u t) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])]; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])
  have v4 : ENNReal.ofReal (sq3*H/12 - sq3*t/12) ≤ volume (beeT4 H u t) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])]; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])
  have v5 : ENNReal.ofReal (sq3*H/12 - sq3*u/12) ≤ volume (beeT5 H u t) := tet_vol (by
    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])]; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])
  have n1 : volume ((beeT0 H u t) ∩ beeT1 H u t) = 0 := (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))
  have n2 : volume ((beeT0 H u t ∪ beeT1 H u t) ∩ beeT2 H u t) = 0 := (null_union (sep_null !₂[-sq3*H/2 + sq3*t/2 - sq3*u/2, -H/2 + t/2 + 3*u/2, sq3/2] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sq3*H/2 + sq3*u/2) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])) (sep_null !₂[-sq3*H/2 - sq3*t/2 - sq3*u/2, -H/2 - t/2 - u/2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])))
  have n3 : volume ((beeT0 H u t ∪ beeT1 H u t ∪ beeT2 H u t) ∩ beeT3 H u t) = 0 := (null_union (null_union (sep_null !₂[-sq3*H/2 + sq3*t/2 - sq3*u/2, H/2 + t/2 + u/2, sq3/2] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sq3*H/2 + sq3*u/2) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])) (sep_null !₂[-sq3*H/2 - sq3*t/2 - sq3*u/2, -H/2 - t/2 - u/2, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sep_null !₂[sq3*H/2 - sq3*t/2 + sq3*u/2, H/2 - t/2 - 3*u/2, -sq3/2] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (-sq3*H/2 - sq3*u/2) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])))
  have n4 : volume ((beeT0 H u t ∪ beeT1 H u t ∪ beeT2 H u t ∪ beeT3 H u t) ∩ beeT4 H u t) = 0 := (null_union (null_union (null_union (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])) (sep_null !₂[sq3*H/2 - sq3*t/2 - sq3*u/2, H/2 - t/2 + 3*u/2, sq3/2] (ne_zero_of_coord 1 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sq3*H/2 + sq3*u/2) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])))
  have n5 : volume ((beeT0 H u t ∪ beeT1 H u t ∪ beeT2 H u t ∪ beeT3 H u t ∪ beeT4 H u t) ∩ beeT5 H u t) = 0 := (null_union (null_union (null_union (null_union (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])) (sep_null !₂[-sq3*t/2, H - t/2 + u, sq3/2] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sq3*H/2 + sq3*u/2) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sep_null !₂[sq3*H/2 + sq3*t/2 + sq3*u/2, H/2 + t/2 + u/2, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (0) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (sep_null !₂[-sq3*H/2 + sq3*t/2 + sq3*u/2, -H/2 + t/2 - 3*u/2, -sq3/2] (ne_zero_of_coord 1 (ne_of_lt (by simp; nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]))) (-sq3*H/2 - sq3*u/2) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul]) (by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> first | linarith [sq3_pos, hu, ht, huH, htH] | nlinarith [hu.le, ht.le, sub_nonneg.2 huH, sub_nonneg.2 htH, mul_pos hu ht, mul_nonneg hu.le (sub_nonneg.2 huH), mul_nonneg ht.le (sub_nonneg.2 htH), mul_nonneg hu.le (sub_nonneg.2 htH), mul_nonneg ht.le (sub_nonneg.2 huH), mul_nonneg (sub_nonneg.2 huH) (sub_nonneg.2 htH), sq3_mul, sq3_pos, mul_pos hu sq3_pos, mul_pos ht sq3_pos, congrArg (· * H) sq3_mul, congrArg (· * u) sq3_mul, congrArg (· * t) sq3_mul])))
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (sq3*H/2) ≤ ENNReal.ofReal (sq3*H/12 + sq3*t/12 + sq3*u/12) + ENNReal.ofReal (sq3*H/12 + sq3*t/12 + sq3*u/12) + ENNReal.ofReal (sq3*H/12 - sq3*t/12) + ENNReal.ofReal (sq3*H/12 - sq3*u/12) + ENNReal.ofReal (sq3*H/12 - sq3*t/12) + ENNReal.ofReal (sq3*H/12 - sq3*u/12) := by
    rw [show (sq3*H/2) = (sq3*H/12 + sq3*t/12 + sq3*u/12) + (sq3*H/12 + sq3*t/12 + sq3*u/12) + (sq3*H/12 - sq3*t/12) + (sq3*H/12 - sq3*u/12) + (sq3*H/12 - sq3*t/12) + (sq3*H/12 - sq3*u/12) by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (le_rfl)))))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact (union_ge (tet_meas _ _ _ _) n5 (union_ge (tet_meas _ _ _ _) n4 (union_ge (tet_meas _ _ _ _) n3 (union_ge (tet_meas _ _ _ _) n2 (union_ge (tet_meas _ _ _ _) n1 v0 v1) v2) v3) v4) v5)


end BeeCell

end GoldbergRevisited
