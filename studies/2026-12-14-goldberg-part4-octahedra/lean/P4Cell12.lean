module

public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 12-II (the twelve-faced rectangular honeycomb cell) and its halves 8-IX fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335, Section 3: "The 12-faced rectangular
honeycomb can be divided into two congruent parts by a plane through four edges. These parts are designated by 8-IX"
(table: F54, 18 edges, 2060-(12)). The cell is Goldberg's 12-II (The dodecahedral space-fillers, 1981): layers of
rectangular prisms with corrugated interfaces, the corners of one layer over the centres of the next.

**The cell** `cell12 a b u w L` (`a, b, u, w > 0`, `L ≥ 0`): `|x| ≤ a`, `|y| ≤ b`, `±z + u|x|/a + w|y|/b ≤ L + u + w`,
the hull of eighteen corners: the corners `(±a, ±b, ±L)`, the edge midpoints `(±a, 0, ±(L + w))`, `(0, ±b, ±(L + u))` and
the apexes `(0, 0, ±(L + u + w))`; four hexagons and eight quadrilaterals. Equal caps above and below (the symmetric
members); `u = w` with `a`, `b` free is Part III's nine-faced cell joined to its point reflection.

* `cell12_isTiling`: the lattice `(2a, 0, 0)`, `(0, 2b, 0)`, `(a, b, 2L + u + w)` alone (`tiling_of_cells`). The cell lies in
  the six slabs `|x| ≤ a`, `|y| ≤ b`, `|z + s₁ u x/a + s₂ w y/b| ≤ L + u + w`, and every non-zero lattice vector moves one of
  them by its full width (as in Part III's `cell_gap`). The volume is at least the covolume `4ab(2L + u + w)`: the upper
  half (the box `0 ≤ z ≤ L` and six tetrahedra of the cap) and its point reflection.
* `cell12Half_fillsSpace`: the half-turn about the `z`-axis keeps the cell, so every plane through the axis halves it into
  space-fillers; Goldberg's 8-IX is the half by `x = 0` (or `y = 0`), each plane through four edges (`goldberg8IX`).
  Checked exactly in the Part IV study (`exact_ix_lean.py`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Cell12

variable (a b u w L : ℝ)

/-- the eighteen corners of the twelve-faced rectangular cell -/
def c12Pts : Set Space :=
  {!₂[a, b, L], !₂[a, -b, L], !₂[-a, b, L], !₂[-a, -b, L], !₂[a, b, -L], !₂[a, -b, -L], !₂[-a, b, -L], !₂[-a, -b, -L],
    !₂[a, 0, L + w], !₂[-a, 0, L + w], !₂[0, b, L + u], !₂[0, -b, L + u], !₂[0, 0, L + u + w],
    !₂[a, 0, -(L + w)], !₂[-a, 0, -(L + w)], !₂[0, b, -(L + u)], !₂[0, -b, -(L + u)], !₂[0, 0, -(L + u + w)]}

/-- **Goldberg's 12-II**, the twelve-faced rectangular honeycomb cell (equal caps) -/
def cell12 : Set Space := convexHull ℝ (c12Pts a b u w L)

theorem isCompact_cell12 : IsCompact (cell12 a b u w L) := by
  unfold cell12 c12Pts; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_cell12 : Convex ℝ (cell12 a b u w L) := convex_convexHull ℝ _

/-- the thirteen corners of the upper half -/
def c12UPts : Set Space :=
  {!₂[a, b, 0], !₂[a, -b, 0], !₂[-a, b, 0], !₂[-a, -b, 0], !₂[a, b, L], !₂[a, -b, L], !₂[-a, b, L], !₂[-a, -b, L],
    !₂[a, 0, L + w], !₂[-a, 0, L + w], !₂[0, b, L + u], !₂[0, -b, L + u], !₂[0, 0, L + u + w]}

/-- the upper half of the cell -/
def c12U : Set Space := convexHull ℝ (c12UPts a b u w L)

/-- the lattice of the honeycomb -/
def c12B : Fin 3 → Space := ![!₂[2 * a, 0, 0], !₂[0, 2 * b, 0], !₂[a, b, 2 * L + u + w]]

variable {a b u w L}

theorem latR_c12B (x : Fin 3 → ℤ) :
    latR (c12B a b u w L) x = !₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + u + w) * x 2] := by
  ext i; fin_cases i <;> simp [latR, c12B, Fin.sum_univ_three] <;> ring

/-! ### Slabs and the gap -/

theorem cell12_slabX (ha : 0 < a) : cell12 a b u w L ⊆ slab (nX a) 0 := by
  apply hull_sub_slab
  intro v hv
  rw [inner_nX, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 * a), div_le_iff₀ (by positivity), abs_le]
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> constructor <;> (try simp) <;> nlinarith

theorem cell12_slabY (hb : 0 < b) : cell12 a b u w L ⊆ slab (nY b) 0 := by
  apply hull_sub_slab
  intro v hv
  rw [inner_nY, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 * b), div_le_iff₀ (by positivity), abs_le]
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> constructor <;> (try simp) <;> nlinarith

variable (a b u w L) in
/-- the cap slab normals, `s₁, s₂ = ±1` -/
noncomputable def nS12 (s₁ s₂ : ℝ) : Space :=
  (1 / (2 * (a * b * (L + u + w)))) • !₂[s₁ * b * u, s₂ * a * w, a * b]

theorem inner_nS12 (s₁ s₂ : ℝ) (z : Space) :
    inner ℝ (nS12 a b u w L s₁ s₂) z = (s₁ * b * u * z 0 + s₂ * a * w * z 1 + a * b * z 2) / (2 * (a * b * (L + u + w))) := by
  rw [nS12, real_inner_smul_left, inner3]
  change 1 / (2 * (a * b * (L + u + w))) * (s₁ * b * u * z 0 + s₂ * a * w * z 1 + a * b * z 2) = _
  ring

set_option maxHeartbeats 4000000 in
theorem cell12_slabS (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) {s₁ s₂ : ℝ}
    (h₁ : s₁ = 1 ∨ s₁ = -1) (h₂ : s₂ = 1 ∨ s₂ = -1) : cell12 a b u w L ⊆ slab (nS12 a b u w L s₁ s₂) 0 := by
  have hC : 0 < 2 * (a * b * (L + u + w)) := by positivity
  have hab : 0 < a * b := mul_pos ha hb
  have habu : 0 < a * b * u := by positivity
  have habw : 0 < a * b * w := by positivity
  have habL : 0 ≤ a * b * L := by positivity
  apply hull_sub_slab
  intro v hv
  rw [inner_nS12, abs_div, abs_of_pos hC, div_le_iff₀ hC, abs_le]
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases h₁ with rfl | rfl <;> rcases h₂ with rfl | rfl <;>
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> constructor <;> (try simp) <;> nlinarith

theorem gap12_val (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) (x₀ x₁ x₂ : ℤ) (hx : x₂ ≠ 0) :
    ∃ s₁ s₂ : ℝ, (s₁ = 1 ∨ s₁ = -1) ∧ (s₂ = 1 ∨ s₂ = -1) ∧
      2 * L + 2 * u + 2 * w ≤ |s₁ * u * (2 * (x₀ : ℝ) + x₂) + s₂ * w * (2 * (x₁ : ℝ) + x₂) + x₂ * (2 * L + u + w)| := by
  obtain ⟨s₁, hs₁, e₁⟩ := exists_sign ((2 * (x₀ : ℝ) + x₂) * x₂)
  obtain ⟨s₂, hs₂, e₂⟩ := exists_sign ((2 * (x₁ : ℝ) + x₂) * x₂)
  refine ⟨s₁, s₂, hs₁, hs₂, ?_⟩
  have key : (s₁ * u * (2 * (x₀ : ℝ) + x₂) + s₂ * w * (2 * (x₁ : ℝ) + x₂) + x₂ * (2 * L + u + w)) * x₂ =
      u * |(2 * (x₀ : ℝ) + x₂) * x₂| + w * |(2 * (x₁ : ℝ) + x₂) * x₂| + (x₂ : ℝ) ^ 2 * (2 * L + u + w) := by
    rw [← e₁, ← e₂]; ring
  have hA0 := abs_nonneg ((2 * (x₀ : ℝ) + x₂) * x₂)
  have hB0 := abs_nonneg ((2 * (x₁ : ℝ) + x₂) * x₂)
  have hA0' := mul_nonneg hu.le hA0
  have hB0' := mul_nonneg hw.le hB0
  generalize s₁ * u * (2 * (x₀ : ℝ) + x₂) + s₂ * w * (2 * (x₁ : ℝ) + x₂) + x₂ * (2 * L + u + w) = V at key ⊢
  rcases (by omega : x₂ = 1 ∨ x₂ = -1 ∨ 2 ≤ x₂ ∨ x₂ ≤ -2) with h1 | h1 | h1 | h1
  rotate_left 2
  · have hX : (2 : ℝ) ≤ x₂ := by exact_mod_cast h1
    have h3 : (x₂ : ℝ) * (2 * L + u + w) ≤ V := by
      by_contra hc; push Not at hc
      have := mul_lt_mul_of_pos_right hc (by linarith : (0 : ℝ) < x₂)
      nlinarith
    nlinarith [le_abs_self V]
  · have hX : (x₂ : ℝ) ≤ -2 := by exact_mod_cast h1
    have h3 : V ≤ (x₂ : ℝ) * (2 * L + u + w) := by
      by_contra hc; push Not at hc
      have := mul_lt_mul_of_neg_right hc (by linarith : (x₂ : ℝ) < 0)
      nlinarith
    nlinarith [neg_le_abs V]
  all_goals
    have hX1 : |(x₂ : ℝ)| = 1 := by rw [h1]; simp
    have hX2 : (x₂ : ℝ) ^ 2 = 1 := by rw [← sq_abs, hX1]; norm_num
    have hA : 1 ≤ |(2 * (x₀ : ℝ) + x₂) * x₂| := by
      rw [abs_mul, hX1, mul_one]
      have := int_abs_ge_one (x := 2 * x₀ + x₂) (by omega); push_cast at this; exact this
    have hB : 1 ≤ |(2 * (x₁ : ℝ) + x₂) * x₂| := by
      rw [abs_mul, hX1, mul_one]
      have := int_abs_ge_one (x := 2 * x₁ + x₂) (by omega); push_cast at this; exact this
    have hV : |V| = |V * x₂| := by rw [abs_mul, hX1, mul_one]
    rw [hV]
    rw [hX2, one_mul] at key
    nlinarith [le_abs_self (V * x₂), mul_le_mul_of_nonneg_left hA hu.le, mul_le_mul_of_nonneg_left hB hw.le]

/-- for every non-zero lattice vector, a slab holding the cell that the vector moves by its full width -/
theorem cell12_gap (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) {x : Fin 3 → ℤ} (hx : x ≠ 0) :
    ∃ N : Space, N ≠ 0 ∧ cell12 a b u w L ⊆ slab N 0 ∧ 1 ≤ |inner ℝ N (latR (c12B a b u w L) x)| := by
  rw [latR_c12B]
  by_cases h2 : x 2 = 0
  · by_cases h0 : x 0 = 0
    · have h1 : x 1 ≠ 0 := by
        intro h1; apply hx; funext r; fin_cases r <;> simp [h0, h1, h2]
      refine ⟨nY b, ne_zero_of_coord 1 (by simp [nY, hb.ne']), cell12_slabY hb, ?_⟩
      rw [inner_nY]
      have e : (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + u + w) * x 2] : Space) 1 / (2 * b) =
          (x 1 : ℝ) := by simp [h2]; field_simp
      rw [e]; exact int_abs_ge_one h1
    · refine ⟨nX a, ne_zero_of_coord 0 (by simp [nX, ha.ne']), cell12_slabX ha, ?_⟩
      rw [inner_nX]
      have e : (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + u + w) * x 2] : Space) 0 / (2 * a) =
          (x 0 : ℝ) := by simp [h2]; field_simp
      rw [e]; exact int_abs_ge_one h0
  · obtain ⟨s₁, s₂, hs₁, hs₂, hv⟩ := gap12_val hu hw hL (x 0) (x 1) (x 2) h2
    have hC : 0 < 2 * (a * b * (L + u + w)) := by positivity
    have hab := mul_pos ha hb
    refine ⟨nS12 a b u w L s₁ s₂, ne_zero_of_coord 2 ?_, cell12_slabS ha hb hu hw hL hs₁ hs₂, ?_⟩
    · have e : (nS12 a b u w L s₁ s₂) 2 = (1 / (2 * (a * b * (L + u + w)))) * (a * b) := by simp [nS12]
      rw [e]; positivity
    · rw [inner_nS12]
      have e : s₁ * b * u * (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + u + w) * x 2] : Space) 0 +
          s₂ * a * w * (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + u + w) * x 2] : Space) 1 +
          a * b * (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + u + w) * x 2] : Space) 2 =
          (a * b) * (s₁ * u * (2 * (x 0 : ℝ) + x 2) + s₂ * w * (2 * (x 1 : ℝ) + x 2) + x 2 * (2 * L + u + w)) := by
        simp; ring
      rw [e, abs_div, abs_mul, abs_of_pos hC, abs_of_pos hab, le_div_iff₀ hC]
      nlinarith [mul_le_mul_of_nonneg_left hv hab.le]

/-! ### Volume -/

/-- the midpoint of two points of a convex set is in it -/
theorem mid_mem {S : Set Space} (hS : Convex ℝ S) {p q : Space} (hp : p ∈ S) (hq : q ∈ S) :
    (1 / 2 : ℝ) • p + (1 / 2 : ℝ) • q ∈ S := hS hp hq (by norm_num) (by norm_num) (by norm_num)

theorem neg3 (p q r : ℝ) : -(!₂[p, q, r] : Space) = !₂[-p, -q, -r] := by ext i; fin_cases i <;> simp

theorem c12_mid (s t : ℝ) (hp : (!₂[s, t, L] : Space) ∈ cell12 a b u w L) (hq : (!₂[s, t, -L] : Space) ∈ cell12 a b u w L) :
    (!₂[s, t, 0] : Space) ∈ cell12 a b u w L := by
  have e : (!₂[s, t, 0] : Space) = (1 / 2 : ℝ) • (!₂[s, t, L] : Space) + (1 / 2 : ℝ) • (!₂[s, t, -L] : Space) := by
    ext i; fin_cases i <;> simp <;> ring
  rw [e]; exact mid_mem (convex_cell12 a b u w L) hp hq

set_option maxHeartbeats 4000000 in
/-- the corners of the upper half lie in the cell -/
theorem c12U_corner {v : Space} (hv : v ∈ c12UPts a b u w L) : v ∈ cell12 a b u w L := by
  simp only [c12UPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first
    | exact c12_mid _ _ (subset_convexHull _ _ (by simp [c12Pts])) (subset_convexHull _ _ (by simp [c12Pts]))
    | exact subset_convexHull _ _ (by simp [c12Pts])

set_option maxHeartbeats 4000000 in
/-- the corners of the point reflection of the upper half lie in the cell -/
theorem c12U_neg_corner {v : Space} (hv : v ∈ c12UPts a b u w L) : -v ∈ cell12 a b u w L := by
  simp only [c12UPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [neg3] <;> (try simp only [neg_zero, neg_neg]) <;>
    first
    | exact c12_mid _ _ (subset_convexHull _ _ (by simp [c12Pts])) (subset_convexHull _ _ (by simp [c12Pts]))
    | exact subset_convexHull _ _ (by simp [c12Pts])

theorem c12U_sub : c12U a b u w L ⊆ cell12 a b u w L :=
  convexHull_min (fun v hv => c12U_corner hv) (convex_cell12 a b u w L)

theorem rho0_c12U_sub : rho0 '' c12U a b u w L ⊆ cell12 a b u w L := by
  rw [c12U, image_hull]
  apply convexHull_min _ (convex_cell12 a b u w L)
  rintro _ ⟨v, hv, rfl⟩
  rw [rho0_apply]; exact c12U_neg_corner hv

theorem c12Box_sub : cellBox a b L ⊆ c12U a b u w L := by
  apply box_sub (convex_convexHull ℝ _)
  intro i j k hi hj hk
  apply subset_convexHull
  have e : ∀ i j k : ℝ, (!₂[-a, -b, 0] : Space) + i • !₂[2 * a, 0, 0] + j • !₂[0, 2 * b, 0] + k • !₂[0, 0, L] =
      !₂[-a + 2 * a * i, -b + 2 * b * j, L * k] := by
    intro i j k; ext r; fin_cases r <;> simp <;> ring
  rw [e]
  simp only [c12UPts, mem_insert_iff, mem_singleton_iff]
  rcases hi with rfl | rfl <;> rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;>
  · repeat (first | (left; ext r; fin_cases r <;> simp <;> ring1) | right)
    all_goals (ext r; fin_cases r <;> simp <;> ring1)

variable (a b u w L)

/-- the six tetrahedra of the upper cap -/
def c12P1 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[-a, -b, L], !₂[a, -b, L], !₂[0, 0, L + u + w]}
def c12P2 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[-a, -b, L], !₂[-a, b, L], !₂[0, 0, L + u + w]}
def c12T1 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[a, -b, L], !₂[a, 0, L + w], !₂[0, 0, L + u + w]}
def c12T2 : Set Space := convexHull ℝ {!₂[-a, b, L], !₂[-a, -b, L], !₂[-a, 0, L + w], !₂[0, 0, L + u + w]}
def c12T3 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[-a, b, L], !₂[0, b, L + u], !₂[0, 0, L + u + w]}
def c12T4 : Set Space := convexHull ℝ {!₂[a, -b, L], !₂[-a, -b, L], !₂[0, -b, L + u], !₂[0, 0, L + u + w]}

variable {a b u w L}

section Pieces

variable (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L)
include ha hb hu hw hL

theorem bx12_null {S : Set Space} (hS : ∀ v ∈ S, L ≤ inner ℝ (!₂[0, 0, 1] : Space) v) :
    volume (cellBox a b L ∩ convexHull ℝ S) = 0 :=
  null_of_sides (ne_zero_of_coord 2 (by simp)) (cellBox_le hL) (fun z hz => hull_inner_ge hS z hz)

theorem c12_N1 : volume (cellBox a b L ∩ c12P1 a b u w L) = 0 := bx12_null ha hb hu hw hL (by corners)

theorem c12_N2 : volume ((cellBox a b L ∪ c12P1 a b u w L) ∩ c12P2 a b u w L) = 0 := by
  have hab := mul_pos ha hb
  exact null_union (bx12_null ha hb hu hw hL (by corners))
    (sep_null !₂[-b, a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners))

theorem c12_N3 : volume ((cellBox a b L ∪ c12P1 a b u w L ∪ c12P2 a b u w L) ∩ c12T1 a b u w L) = 0 := by
  have hau := mul_pos ha hu
  have haw := mul_pos ha hw
  have hn : (!₂[u + w, 0, a] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [ha.ne'])
  exact null_union (null_union (bx12_null ha hb hu hw hL (by corners))
    (sep_null _ hn (a * (L + u + w)) (by corners) (by corners)))
    (sep_null _ hn (a * (L + u + w)) (by corners) (by corners))

theorem c12_N4 : volume ((cellBox a b L ∪ c12P1 a b u w L ∪ c12P2 a b u w L ∪ c12T1 a b u w L) ∩
    c12T2 a b u w L) = 0 := by
  have hau := mul_pos ha hu
  have haw := mul_pos ha hw
  have hn : (!₂[-(u + w), 0, a] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [ha.ne'])
  exact null_union (null_union (null_union (bx12_null ha hb hu hw hL (by corners))
    (sep_null _ hn (a * (L + u + w)) (by corners) (by corners)))
    (sep_null _ hn (a * (L + u + w)) (by corners) (by corners)))
    (sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) 0 (by corners) (by corners))

theorem c12_N5 : volume ((cellBox a b L ∪ c12P1 a b u w L ∪ c12P2 a b u w L ∪ c12T1 a b u w L ∪
    c12T2 a b u w L) ∩ c12T3 a b u w L) = 0 := by
  have hab := mul_pos ha hb
  have hbu := mul_pos hb hu
  have hbw := mul_pos hb hw
  have hn : (!₂[0, u + w, b] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [hb.ne'])
  exact null_union (null_union (null_union (null_union (bx12_null ha hb hu hw hL (by corners))
    (sep_null _ hn (b * (L + u + w)) (by corners) (by corners)))
    (sep_null _ hn (b * (L + u + w)) (by corners) (by corners)))
    (sep_null !₂[-b, a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners)))
    (sep_null !₂[b, a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners))

theorem c12_N6 : volume ((cellBox a b L ∪ c12P1 a b u w L ∪ c12P2 a b u w L ∪ c12T1 a b u w L ∪
    c12T2 a b u w L ∪ c12T3 a b u w L) ∩ c12T4 a b u w L) = 0 := by
  have hab := mul_pos ha hb
  have hbu := mul_pos hb hu
  have hbw := mul_pos hb hw
  have hn : (!₂[0, -(u + w), b] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [hb.ne'])
  exact null_union (null_union (null_union (null_union (null_union (bx12_null ha hb hu hw hL (by corners))
    (sep_null _ hn (b * (L + u + w)) (by corners) (by corners)))
    (sep_null _ hn (b * (L + u + w)) (by corners) (by corners)))
    (sep_null !₂[-b, -a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners)))
    (sep_null !₂[b, -a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners)))
    (sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) 0 (by corners) (by corners))

theorem c12_vols : ENNReal.ofReal (2 * a * b * (u + w) / 3) ≤ volume (c12P1 a b u w L) ∧
    ENNReal.ofReal (2 * a * b * (u + w) / 3) ≤ volume (c12P2 a b u w L) ∧
    ENNReal.ofReal (a * b * w / 3) ≤ volume (c12T1 a b u w L) ∧ ENNReal.ofReal (a * b * w / 3) ≤ volume (c12T2 a b u w L) ∧
    ENNReal.ofReal (a * b * u / 3) ≤ volume (c12T3 a b u w L) ∧ ENNReal.ofReal (a * b * u / 3) ≤ volume (c12T4 a b u w L) := by
  have habu : 0 < a * b * u := by positivity
  have habw : 0 < a * b * w := by positivity
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · have r : rdet (!₂[-a, -b, L] - !₂[a, b, L]) (!₂[a, -b, L] - !₂[-a, -b, L]) (!₂[0, 0, L + u + w] - !₂[a, -b, L]) =
        4 * a * b * (u + w) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, -b, L] - !₂[a, b, L]) (!₂[-a, b, L] - !₂[-a, -b, L]) (!₂[0, 0, L + u + w] - !₂[-a, b, L]) =
        -(4 * a * b * (u + w)) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_neg, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[a, -b, L] - !₂[a, b, L]) (!₂[a, 0, L + w] - !₂[a, -b, L]) (!₂[0, 0, L + u + w] - !₂[a, 0, L + w]) =
        2 * a * b * w := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, -b, L] - !₂[-a, b, L]) (!₂[-a, 0, L + w] - !₂[-a, -b, L])
        (!₂[0, 0, L + u + w] - !₂[-a, 0, L + w]) = -(2 * a * b * w) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_neg, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, b, L] - !₂[a, b, L]) (!₂[0, b, L + u] - !₂[-a, b, L]) (!₂[0, 0, L + u + w] - !₂[0, b, L + u]) =
        -(2 * a * b * u) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_neg, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, -b, L] - !₂[a, -b, L]) (!₂[0, -b, L + u] - !₂[-a, -b, L])
        (!₂[0, 0, L + u + w] - !₂[0, -b, L + u]) = 2 * a * b * u := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_of_pos (by positivity)]; ring)

/-- **the upper half's volume is at least `2ab(2L + u + w)`** -/
theorem volume_c12U : ENNReal.ofReal (2 * a * b * (2 * L + u + w)) ≤ volume (c12U a b u w L) := by
  have hsub : cellBox a b L ∪ c12P1 a b u w L ∪ c12P2 a b u w L ∪ c12T1 a b u w L ∪ c12T2 a b u w L ∪
      c12T3 a b u w L ∪ c12T4 a b u w L ⊆ c12U a b u w L := by
    refine union_subset (union_subset (union_subset (union_subset (union_subset (union_subset c12Box_sub ?_) ?_)
      ?_) ?_) ?_) ?_ <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [c12UPts]
  obtain ⟨v₁, v₂, w₁, w₂, w₃, w₄⟩ := c12_vols ha hb hu hw hL
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (2 * a * b * (2 * L + u + w)) ≤ ENNReal.ofReal (4 * a * b * L) +
      ENNReal.ofReal (2 * a * b * (u + w) / 3) + ENNReal.ofReal (2 * a * b * (u + w) / 3) +
      ENNReal.ofReal (a * b * w / 3) + ENNReal.ofReal (a * b * w / 3) + ENNReal.ofReal (a * b * u / 3) +
      ENNReal.ofReal (a * b * u / 3) := by
    rw [show 2 * a * b * (2 * L + u + w) = 4 * a * b * L + 2 * a * b * (u + w) / 3 + 2 * a * b * (u + w) / 3 +
      a * b * w / 3 + a * b * w / 3 + a * b * u / 3 + a * b * u / 3 by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ le_rfl)))))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact union_ge (tet_meas _ _ _ _) (c12_N6 ha hb hu hw hL) (union_ge (tet_meas _ _ _ _) (c12_N5 ha hb hu hw hL)
    (union_ge (tet_meas _ _ _ _) (c12_N4 ha hb hu hw hL) (union_ge (tet_meas _ _ _ _) (c12_N3 ha hb hu hw hL)
      (union_ge (tet_meas _ _ _ _) (c12_N2 ha hb hu hw hL) (union_ge (tet_meas _ _ _ _) (c12_N1 ha hb hu hw hL)
        (volume_cellBox ha hb hL) v₁) v₂) w₁) w₂) w₃) w₄

theorem c12U_z_ge : ∀ z ∈ c12U a b u w L, 0 ≤ inner ℝ (!₂[0, 0, 1] : Space) z := by
  apply hull_inner_ge
  intro v hv
  simp only [c12UPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [inner3] <;> linarith

/-- **the cell's volume is at least the covolume `4ab(2L + u + w)`** -/
theorem volume_cell12 : ENNReal.ofReal (4 * a * b * (2 * L + u + w)) ≤ volume (cell12 a b u w L) := by
  have hz := c12U_z_ge ha hb hu hw hL
  have hz' : ∀ z ∈ rho0 '' c12U a b u w L, inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0 := by
    rintro _ ⟨z, hz0, rfl⟩; rw [rho0_apply, inner_neg_right]; linarith [hz z hz0]
  have hnull : volume (c12U a b u w L ∩ rho0 '' c12U a b u w L) = 0 := by
    rw [inter_comm]; exact null_of_sides (ne_zero_of_coord 2 (by simp)) hz' hz
  have hmeas : MeasurableSet (rho0 '' c12U a b u w L) := by
    unfold c12U c12UPts
    exact (((Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)).image rho0.continuous).isClosed.measurableSet
  have hv := volume_c12U ha hb hu hw hL
  have hv' : ENNReal.ofReal (2 * a * b * (2 * L + u + w)) ≤ volume (rho0 '' c12U a b u w L) := by
    rw [rho0, volume_negI_image]; exact hv
  calc ENNReal.ofReal (4 * a * b * (2 * L + u + w))
      ≤ ENNReal.ofReal (2 * a * b * (2 * L + u + w)) + ENNReal.ofReal (2 * a * b * (2 * L + u + w)) := by
        rw [show 4 * a * b * (2 * L + u + w) = 2 * a * b * (2 * L + u + w) + 2 * a * b * (2 * L + u + w) by ring]
        exact ENNReal.ofReal_add_le
    _ ≤ volume (c12U a b u w L ∪ rho0 '' c12U a b u w L) := union_ge hmeas hnull hv hv'
    _ ≤ _ := measure_mono (union_subset c12U_sub rho0_c12U_sub)

end Pieces

/-! ### The cell fills space; the halves -/

/-- **the tiling of Goldberg's 12-II by the lattice alone** -/
theorem cell12_isTiling (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) :
    IsTiling (cell12 a b u w L) (fun p : Fin 1 × (Fin 3 → ℤ) =>
      (AffineIsometryEquiv.refl ℝ Space).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (c12B a b u w L) p.2))) := by
  have hdet : rdet (c12B a b u w L 0) (c12B a b u w L 1) (c12B a b u w L 2) = 4 * a * b * (2 * L + u + w) := by
    simp [c12B, rdet]; ring
  have hpos : 0 < 4 * a * b * (2 * L + u + w) := by positivity
  refine tiling_of_cells (b := c12B a b u w L) (by rw [hdet]; exact hpos.ne') (isCompact_cell12 a b u w L)
    (convex_cell12 a b u w L) (fun _ : Fin 1 => AffineIsometryEquiv.refl ℝ Space) ?_ ?_
  · intro k k' x hkx
    have hx : x ≠ 0 := fun hx => hkx ⟨Subsingleton.elim _ _, hx⟩
    simp only [AffineIsometryEquiv.coe_refl, image_id]
    obtain ⟨N, hN, hS, hv⟩ := cell12_gap ha hb hu hw hL hx
    exact gap_null hN hS hS hv
  · simp only [AffineIsometryEquiv.coe_refl, image_id, Finset.univ_unique, Finset.sum_singleton]
    rw [hdet, abs_of_pos hpos]
    exact volume_cell12 ha hb hu hw hL

/-- **Goldberg's 12-II fills space** for all parameters -/
theorem cell12_fillsSpace (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) :
    FillsSpace (cell12 a b u w L) := ⟨_, _, cell12_isTiling ha hb hu hw hL⟩

set_option maxHeartbeats 4000000 in
theorem sigZ_cell12 : sigZ '' cell12 a b u w L ⊆ cell12 a b u w L := by
  rw [cell12, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [sigZ_apply, c12Pts]

/-- **every plane through the axis halves 12-II into space-fillers** -/
theorem cell12Half_fillsSpace (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) {n₀ n₁ : ℝ}
    (hn : ¬ (n₀ = 0 ∧ n₁ = 0)) :
    FillsSpace (cell12 a b u w L ∩ {z | inner ℝ (!₂[n₀, n₁, 0] : Space) z ≤ 0}) := by
  refine fillsSpace_half (cell12_fillsSpace ha hb hu hw hL) (isCompact_cell12 a b u w L) (convex_cell12 a b u w L) sigZ
    (image_eq_of_invol sigZ_sigZ sigZ_cell12) sigZ_sigZ ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩
  · intro z; rw [sigZ_apply]; simp [inner3]; ring

variable (a b u w L) in
/-- **Goldberg's 8-IX**: the half of 12-II by the plane `x = 0` through four of its edges -/
def goldberg8IX : Set Space := cell12 a b u w L ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}

theorem goldberg8IX_fillsSpace (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) :
    FillsSpace (goldberg8IX a b u w L) :=
  cell12Half_fillsSpace ha hb hu hw hL (fun h => one_ne_zero h.1)

end Cell12

end GoldbergRevisited
