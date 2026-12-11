module

public import GoldbergRevisited.HeptaHex
public import GoldbergRevisited.PentaCuts
public import GoldbergRevisited.Volume

@[expose] public section

/-!
# The rectangular honeycomb cell and its halves: Goldberg's 7-XX and 7-XX-0

M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) §5: "A cell of a rectangular honeycomb is a
nine-faced space-filler which is a rectangular prism capped by four rhombic faces which lie on a rectangular pyramid. A
skew plane through the axis of symmetry divides the cell into two congruent heptahedra, shown as 7-XX or 7-XX-0."

The cell (`a, b, h > 0`, `L ≥ 0`): the rectangular prism `|x| ≤ a`, `|y| ≤ b`, `0 ≤ z ≤ L`, capped by the four rhombi of the
pyramid `z + h (|x|/a + |y|/b) ≤ L + 2h`; thirteen corners, the apex `(0, 0, L + 2h)`.

* `cell_fillsSpace`: the cell and its point reflection in the origin (the other half of the elongated rhombic
  dodecahedron) tile space by the lattice `(2a, 0, 0)`, `(0, 2b, 0)`, `(a, b, 2L + 2h)` (`tiling_of_cells`). Both lie in
  the six slabs `|x| ≤ a`, `|y| ≤ b`, `|z/h ± x/a ± y/b| ≤ L/h + 2`, and for every non-zero lattice vector one slab is
  moved by its full width: by a lateral slab when the third coordinate `k` is `0`; by a cap slab otherwise (`|k| ≥ 2`,
  or `|k| = 1`, where `2i + k` and `2j + k` are odd). The cell's volume is at least `4ab(L + h)`, half the covolume
  (the prism `0 ≤ z ≤ L` and six tetrahedra of the cap).
* `cellHalf_fillsSpace`: the half-turn about the `z`-axis maps the cell to itself, so every plane through the axis halves
  it into space-fillers. Goldberg's 7-XX (`L > 0`) and 7-XX-0 (`L = 0`) are the halves by the plane `x = 0`, parallel to
  two lateral faces (`goldberg7XX`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Cell

variable (a b h L : ℝ)

/-- the thirteen corners of the cell -/
def cellPts : Set Space :=
  {!₂[a, b, 0], !₂[a, -b, 0], !₂[-a, b, 0], !₂[-a, -b, 0], !₂[a, b, L], !₂[a, -b, L], !₂[-a, b, L], !₂[-a, -b, L],
    !₂[a, 0, L + h], !₂[-a, 0, L + h], !₂[0, b, L + h], !₂[0, -b, L + h], !₂[0, 0, L + 2 * h]}

/-- **the rectangular honeycomb cell** -/
def cell : Set Space := convexHull ℝ (cellPts a b h L)

theorem cellPts_finite : (cellPts a b h L).Finite := by unfold cellPts; exact Set.toFinite _

theorem isCompact_cell : IsCompact (cell a b h L) := (cellPts_finite a b h L).isCompact_convexHull (𝕜 := ℝ)

theorem convex_cell : Convex ℝ (cell a b h L) := convex_convexHull ℝ _

/-- the lattice of the honeycomb -/
def cellB : Fin 3 → Space := ![!₂[2 * a, 0, 0], !₂[0, 2 * b, 0], !₂[a, b, 2 * L + 2 * h]]

/-- the point reflection in the origin -/
noncomputable def rho0 : Space ≃ᵃⁱ[ℝ] Space := isoR negI negI_ortho 0

theorem rho0_apply (z : Space) : rho0 z = -z := by
  ext i; fin_cases i <;> simp [rho0, isoR_coord, negI]

variable {a b h L}

/-! ### Slabs -/

theorem slab_neg {N : Space} {S : Set Space} (hS : S ⊆ slab N 0) : rho0 '' S ⊆ slab N 0 := by
  rintro _ ⟨z, hz, rfl⟩
  have h1 := hS hz
  rw [mem_slab] at h1 ⊢
  rw [rho0_apply, inner_neg_right, sub_zero, abs_neg]
  rwa [sub_zero] at h1

theorem hull_sub_slab {S : Set Space} {N : Space} (h : ∀ v ∈ S, |inner ℝ N v| ≤ 1 / 2) :
    convexHull ℝ S ⊆ slab N 0 := by
  apply convexHull_min _ (convex_slab N 0)
  intro v hv; rw [mem_slab, sub_zero]; exact h v hv

/-- the lateral slab normals -/
noncomputable def nX (a : ℝ) : Space := !₂[1 / (2 * a), 0, 0]
noncomputable def nY (b : ℝ) : Space := !₂[0, 1 / (2 * b), 0]

/-- the cap slab normals, `s₁, s₂ = ±1`: `⟪nS, z⟫ = (s₁ b h x + s₂ a h y + a b z) / (2 a b (L + 2h))` -/
noncomputable def nS (a b h L s₁ s₂ : ℝ) : Space :=
  (1 / (2 * (a * b * (L + 2 * h)))) • !₂[s₁ * b * h, s₂ * a * h, a * b]

theorem inner_nX (z : Space) : inner ℝ (nX a) z = z 0 / (2 * a) := by simp [nX, inner3]; ring
theorem inner_nY (z : Space) : inner ℝ (nY b) z = z 1 / (2 * b) := by simp [nY, inner3]; ring

theorem cell_slabX (ha : 0 < a) : cell a b h L ⊆ slab (nX a) 0 := by
  apply hull_sub_slab
  intro v hv
  rw [inner_nX, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 * a), div_le_iff₀ (by positivity), abs_le]
  simp only [cellPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    constructor <;> (try simp) <;> nlinarith

theorem cell_slabY (hb : 0 < b) : cell a b h L ⊆ slab (nY b) 0 := by
  apply hull_sub_slab
  intro v hv
  rw [inner_nY, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 * b), div_le_iff₀ (by positivity), abs_le]
  simp only [cellPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    constructor <;> (try simp) <;> nlinarith

theorem inner_nS (s₁ s₂ : ℝ) (z : Space) :
    inner ℝ (nS a b h L s₁ s₂) z = (s₁ * b * h * z 0 + s₂ * a * h * z 1 + a * b * z 2) / (2 * (a * b * (L + 2 * h))) := by
  rw [nS, real_inner_smul_left, inner3]
  change 1 / (2 * (a * b * (L + 2 * h))) * (s₁ * b * h * z 0 + s₂ * a * h * z 1 + a * b * z 2) = _
  ring

theorem cell_slabS (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L) {s₁ s₂ : ℝ} (h₁ : s₁ = 1 ∨ s₁ = -1)
    (h₂ : s₂ = 1 ∨ s₂ = -1) : cell a b h L ⊆ slab (nS a b h L s₁ s₂) 0 := by
  have hC : 0 < 2 * (a * b * (L + 2 * h)) := by positivity
  have hab : 0 < a * b := mul_pos ha hb
  have habh : 0 < a * b * h := by positivity
  have habL : 0 ≤ a * b * L := by positivity
  apply hull_sub_slab
  intro v hv
  rw [inner_nS, abs_div, abs_of_pos hC, div_le_iff₀ hC, abs_le]
  simp only [cellPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases h₁ with rfl | rfl <;> rcases h₂ with rfl | rfl <;>
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    constructor <;> (try simp) <;> nlinarith

/-! ### The gap: every non-zero lattice vector moves one slab by its width -/

theorem exists_sign (t : ℝ) : ∃ s : ℝ, (s = 1 ∨ s = -1) ∧ s * t = |t| := by
  rcases le_total 0 t with h | h
  · exact ⟨1, Or.inl rfl, by rw [one_mul, abs_of_nonneg h]⟩
  · exact ⟨-1, Or.inr rfl, by rw [abs_of_nonpos h]; ring⟩

theorem gap_val (hh : 0 < h) (hL : 0 ≤ L) (x₀ x₁ x₂ : ℤ) (hx : x₂ ≠ 0) :
    ∃ s₁ s₂ : ℝ, (s₁ = 1 ∨ s₁ = -1) ∧ (s₂ = 1 ∨ s₂ = -1) ∧
      2 * L + 4 * h ≤ |s₁ * h * (2 * (x₀ : ℝ) + x₂) + s₂ * h * (2 * (x₁ : ℝ) + x₂) + x₂ * (2 * L + 2 * h)| := by
  obtain ⟨s₁, hs₁, e₁⟩ := exists_sign ((2 * (x₀ : ℝ) + x₂) * x₂)
  obtain ⟨s₂, hs₂, e₂⟩ := exists_sign ((2 * (x₁ : ℝ) + x₂) * x₂)
  refine ⟨s₁, s₂, hs₁, hs₂, ?_⟩
  have key : (s₁ * h * (2 * (x₀ : ℝ) + x₂) + s₂ * h * (2 * (x₁ : ℝ) + x₂) + x₂ * (2 * L + 2 * h)) * x₂ =
      h * |(2 * (x₀ : ℝ) + x₂) * x₂| + h * |(2 * (x₁ : ℝ) + x₂) * x₂| + (x₂ : ℝ) ^ 2 * (2 * L + 2 * h) := by
    rw [← e₁, ← e₂]; ring
  have hA0 := abs_nonneg ((2 * (x₀ : ℝ) + x₂) * x₂)
  have hB0 := abs_nonneg ((2 * (x₁ : ℝ) + x₂) * x₂)
  generalize s₁ * h * (2 * (x₀ : ℝ) + x₂) + s₂ * h * (2 * (x₁ : ℝ) + x₂) + x₂ * (2 * L + 2 * h) = V at key ⊢
  rcases (by omega : x₂ = 1 ∨ x₂ = -1 ∨ 2 ≤ x₂ ∨ x₂ ≤ -2) with h1 | h1 | h1 | h1
  rotate_left 2
  · -- x₂ ≥ 2
    have hX : (2 : ℝ) ≤ x₂ := by exact_mod_cast h1
    have h3 : (x₂ : ℝ) * (2 * L + 2 * h) ≤ V := by
      by_contra hc; push_neg at hc
      have := mul_lt_mul_of_pos_right hc (by linarith : (0 : ℝ) < x₂)
      nlinarith
    nlinarith [le_abs_self V]
  · -- x₂ ≤ -2
    have hX : (x₂ : ℝ) ≤ -2 := by exact_mod_cast h1
    have h3 : V ≤ (x₂ : ℝ) * (2 * L + 2 * h) := by
      by_contra hc; push_neg at hc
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
    nlinarith [le_abs_self (V * x₂)]

theorem latR_cellB (x : Fin 3 → ℤ) :
    latR (cellB a b h L) x = !₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + 2 * h) * x 2] := by
  ext i; fin_cases i <;> simp [latR, cellB, Fin.sum_univ_three] <;> ring

theorem ne_zero_of_coord {z : Space} (i : Fin 3) (h : z i ≠ 0) : z ≠ 0 := by
  rintro rfl; exact h rfl

/-- for every non-zero lattice vector, a slab holding the cell that the vector moves by its full width -/
theorem cell_gap (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L) {x : Fin 3 → ℤ} (hx : x ≠ 0) :
    ∃ N : Space, N ≠ 0 ∧ cell a b h L ⊆ slab N 0 ∧ 1 ≤ |inner ℝ N (latR (cellB a b h L) x)| := by
  rw [latR_cellB]
  by_cases h2 : x 2 = 0
  · by_cases h0 : x 0 = 0
    · have h1 : x 1 ≠ 0 := by
        intro h1; apply hx; funext r; fin_cases r <;> simp [h0, h1, h2]
      refine ⟨nY b, ne_zero_of_coord 1 (by simp [nY, hb.ne']), cell_slabY hb, ?_⟩
      rw [inner_nY]
      have e : (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + 2 * h) * x 2] : Space) 1 / (2 * b) =
          (x 1 : ℝ) := by simp [h2]; field_simp
      rw [e]; exact int_abs_ge_one h1
    · refine ⟨nX a, ne_zero_of_coord 0 (by simp [nX, ha.ne']), cell_slabX ha, ?_⟩
      rw [inner_nX]
      have e : (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + 2 * h) * x 2] : Space) 0 / (2 * a) =
          (x 0 : ℝ) := by simp [h2]; field_simp
      rw [e]; exact int_abs_ge_one h0
  · obtain ⟨s₁, s₂, hs₁, hs₂, hv⟩ := gap_val hh hL (x 0) (x 1) (x 2) h2
    have hC : 0 < 2 * (a * b * (L + 2 * h)) := by positivity
    have hab := mul_pos ha hb
    refine ⟨nS a b h L s₁ s₂, ne_zero_of_coord 2 ?_, cell_slabS ha hb hh hL hs₁ hs₂, ?_⟩
    · have e : (nS a b h L s₁ s₂) 2 = (1 / (2 * (a * b * (L + 2 * h)))) * (a * b) := by simp [nS]
      rw [e]; positivity
    · rw [inner_nS]
      have e : s₁ * b * h * (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + 2 * h) * x 2] : Space) 0 +
          s₂ * a * h * (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + 2 * h) * x 2] : Space) 1 +
          a * b * (!₂[2 * a * x 0 + a * x 2, 2 * b * x 1 + b * x 2, (2 * L + 2 * h) * x 2] : Space) 2 =
          (a * b) * (s₁ * h * (2 * (x 0 : ℝ) + x 2) + s₂ * h * (2 * (x 1 : ℝ) + x 2) + x 2 * (2 * L + 2 * h)) := by
        simp; ring
      rw [e, abs_div, abs_mul, abs_of_pos hC, abs_of_pos hab, le_div_iff₀ hC]
      nlinarith [mul_le_mul_of_nonneg_left hv hab.le]

/-! ### Volume -/

/-- a box spanned at `o` by `e₀, e₁, e₂` lies in every convex set holding its eight corners -/
theorem box_sub {S : Set Space} (hS : Convex ℝ S) (o e₀ e₁ e₂ : Space)
    (hc : ∀ i j k : ℝ, (i = 0 ∨ i = 1) → (j = 0 ∨ j = 1) → (k = 0 ∨ k = 1) → o + i • e₀ + j • e₁ + k • e₂ ∈ S) :
    o +ᵥ colMap e₀ e₁ e₂ '' cube ⊆ S := by
  rintro _ ⟨_, ⟨z, hz, rfl⟩, rfl⟩
  have hz' : ∀ i, 0 ≤ z i ∧ z i ≤ 1 := hz
  have comb : ∀ p q : Space, p ∈ S → q ∈ S → ∀ t : ℝ, 0 ≤ t → t ≤ 1 → (1 - t) • p + t • q ∈ S :=
    fun p q hp hq t h0 h1 => hS hp hq (by linarith) h0 (by ring)
  have s1 : ∀ j k : ℝ, (j = 0 ∨ j = 1) → (k = 0 ∨ k = 1) → o + z 0 • e₀ + j • e₁ + k • e₂ ∈ S := by
    intro j k hj hk
    have := comb _ _ (hc 0 j k (Or.inl rfl) hj hk) (hc 1 j k (Or.inr rfl) hj hk) (z 0) (hz' 0).1 (hz' 0).2
    convert this using 1; module
  have s2 : ∀ k : ℝ, (k = 0 ∨ k = 1) → o + z 0 • e₀ + z 1 • e₁ + k • e₂ ∈ S := by
    intro k hk
    have := comb _ _ (s1 0 k (Or.inl rfl) hk) (s1 1 k (Or.inr rfl) hk) (z 1) (hz' 1).1 (hz' 1).2
    convert this using 1; module
  have := comb _ _ (s2 0 (Or.inl rfl)) (s2 1 (Or.inr rfl)) (z 2) (hz' 2).1 (hz' 2).2
  show o + colMap e₀ e₁ e₂ z ∈ S
  rw [colMap_apply]
  convert this using 1; module

/-- the prism part `|x| ≤ a, |y| ≤ b, 0 ≤ z ≤ L` -/
noncomputable def cellBox (a b L : ℝ) : Set Space :=
  (!₂[-a, -b, 0] : Space) +ᵥ colMap !₂[2 * a, 0, 0] !₂[0, 2 * b, 0] !₂[0, 0, L] '' cube

theorem cellBox_sub : cellBox a b L ⊆ cell a b h L := by
  apply box_sub (convex_cell a b h L)
  intro i j k hi hj hk
  apply subset_convexHull
  have e : ∀ i j k : ℝ, (!₂[-a, -b, 0] : Space) + i • !₂[2 * a, 0, 0] + j • !₂[0, 2 * b, 0] + k • !₂[0, 0, L] =
      !₂[-a + 2 * a * i, -b + 2 * b * j, L * k] := by
    intro i j k; ext r; fin_cases r <;> simp <;> ring
  rw [e]
  simp only [cellPts, mem_insert_iff, mem_singleton_iff]
  rcases hi with rfl | rfl <;> rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;>
  · repeat (first | (left; ext r; fin_cases r <;> simp <;> ring1) | right)
    all_goals (ext r; fin_cases r <;> simp <;> ring1)

theorem volume_cellBox (ha : 0 < a) (hb : 0 < b) (hL : 0 ≤ L) :
    ENNReal.ofReal (4 * a * b * L) ≤ volume (cellBox a b L) := by
  rw [cellBox, measure_vadd, volume_colMap_image, volume_cube, mul_one]
  apply le_of_eq; congr 1
  rw [show rdet !₂[2 * a, 0, 0] !₂[0, 2 * b, 0] !₂[0, 0, L] = 4 * a * b * L by simp [rdet]; ring,
    abs_of_nonneg (by positivity)]

theorem cellBox_le (hL : 0 ≤ L) : ∀ z ∈ cellBox a b L, inner ℝ (!₂[0, 0, 1] : Space) z ≤ L := by
  rintro _ ⟨_, ⟨z, hz, rfl⟩, rfl⟩
  have := (hz : ∀ i, 0 ≤ z i ∧ z i ≤ 1) 2
  simp [inner3, colMap_apply]; nlinarith

theorem tet_vol {p q r s : Space} {V : ℝ} (hV : |rdet (q - p) (r - q) (s - r)| / 6 = V) :
    ENNReal.ofReal V ≤ volume (convexHull ℝ {p, q, r, s}) := hV ▸ volume_tet_ge p q r s

theorem sep_null {S T : Set Space} (N : Space) (hN : N ≠ 0) (c : ℝ) (hS : ∀ v ∈ S, inner ℝ N v ≤ c)
    (hT : ∀ v ∈ T, c ≤ inner ℝ N v) : volume (convexHull ℝ S ∩ convexHull ℝ T) = 0 :=
  null_of_sides hN (fun z hz => hull_inner_le hS z hz) (fun z hz => hull_inner_ge hT z hz)

theorem union_ge {X Y : Set Space} (hY : MeasurableSet Y) (h : volume (X ∩ Y) = 0) {u v : ENNReal}
    (hu : u ≤ volume X) (hv : v ≤ volume Y) : u + v ≤ volume (X ∪ Y) := by
  rw [measure_union₀ hY.nullMeasurableSet h]; gcongr

theorem null_union {X₁ X₂ Y : Set Space} (h₁ : volume (X₁ ∩ Y) = 0) (h₂ : volume (X₂ ∩ Y) = 0) :
    volume ((X₁ ∪ X₂) ∩ Y) = 0 := by
  rw [union_inter_distrib_right]; exact measure_union_null h₁ h₂

theorem tet_meas (p q r s : Space) : MeasurableSet (convexHull ℝ {p, q, r, s}) :=
  (Set.toFinite {p, q, r, s}).isCompact_convexHull (𝕜 := ℝ) |>.isClosed.measurableSet

variable (a b h L)

/-- the six tetrahedra of the cap: two halves of the pyramid over the rectangle, four over its edges -/
def capP1 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[-a, -b, L], !₂[a, -b, L], !₂[0, 0, L + 2 * h]}
def capP2 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[-a, -b, L], !₂[-a, b, L], !₂[0, 0, L + 2 * h]}
def capT1 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[a, -b, L], !₂[a, 0, L + h], !₂[0, 0, L + 2 * h]}
def capT2 : Set Space := convexHull ℝ {!₂[-a, b, L], !₂[-a, -b, L], !₂[-a, 0, L + h], !₂[0, 0, L + 2 * h]}
def capT3 : Set Space := convexHull ℝ {!₂[a, b, L], !₂[-a, b, L], !₂[0, b, L + h], !₂[0, 0, L + 2 * h]}
def capT4 : Set Space := convexHull ℝ {!₂[a, -b, L], !₂[-a, -b, L], !₂[0, -b, L + h], !₂[0, 0, L + 2 * h]}

variable {a b h L}

/-- the corner checks of a separating plane -/
macro "corners" : tactic => `(tactic| (
  intro v hv
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with hv | hv | hv | hv <;> subst hv <;> (try simp [inner3]) <;> nlinarith))

section Pieces

variable (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L)
include ha hb hh hL

theorem bx_null {S : Set Space} (hS : ∀ v ∈ S, L ≤ inner ℝ (!₂[0, 0, 1] : Space) v) :
    volume (cellBox a b L ∩ convexHull ℝ S) = 0 :=
  null_of_sides (ne_zero_of_coord 2 (by simp)) (cellBox_le hL) (fun z hz => hull_inner_ge hS z hz)

theorem cap_N1 : volume (cellBox a b L ∩ capP1 a b h L) = 0 := bx_null ha hb hh hL (by corners)

theorem cap_N2 : volume ((cellBox a b L ∪ capP1 a b h L) ∩ capP2 a b h L) = 0 := by
  have hab := mul_pos ha hb
  exact null_union (bx_null ha hb hh hL (by corners))
    (sep_null !₂[-b, a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners))

theorem cap_N3 : volume ((cellBox a b L ∪ capP1 a b h L ∪ capP2 a b h L) ∩ capT1 a b h L) = 0 := by
  have hah := mul_pos ha hh
  have hn : (!₂[2 * h, 0, a] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [ha.ne'])
  exact null_union (null_union (bx_null ha hb hh hL (by corners))
    (sep_null _ hn (a * (L + 2 * h)) (by corners) (by corners)))
    (sep_null _ hn (a * (L + 2 * h)) (by corners) (by corners))

theorem cap_N4 : volume ((cellBox a b L ∪ capP1 a b h L ∪ capP2 a b h L ∪ capT1 a b h L) ∩ capT2 a b h L) = 0 := by
  have hah := mul_pos ha hh
  have hn : (!₂[-(2 * h), 0, a] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [ha.ne'])
  exact null_union (null_union (null_union (bx_null ha hb hh hL (by corners))
    (sep_null _ hn (a * (L + 2 * h)) (by corners) (by corners)))
    (sep_null _ hn (a * (L + 2 * h)) (by corners) (by corners)))
    (sep_null !₂[-1, 0, 0] (ne_zero_of_coord 0 (by simp)) 0 (by corners) (by corners))

theorem cap_N5 : volume ((cellBox a b L ∪ capP1 a b h L ∪ capP2 a b h L ∪ capT1 a b h L ∪ capT2 a b h L) ∩
    capT3 a b h L) = 0 := by
  have hab := mul_pos ha hb
  have hbh := mul_pos hb hh
  have hn : (!₂[0, 2 * h, b] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [hb.ne'])
  exact null_union (null_union (null_union (null_union (bx_null ha hb hh hL (by corners))
    (sep_null _ hn (b * (L + 2 * h)) (by corners) (by corners)))
    (sep_null _ hn (b * (L + 2 * h)) (by corners) (by corners)))
    (sep_null !₂[-b, a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners)))
    (sep_null !₂[b, a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners))

theorem cap_N6 : volume ((cellBox a b L ∪ capP1 a b h L ∪ capP2 a b h L ∪ capT1 a b h L ∪ capT2 a b h L ∪
    capT3 a b h L) ∩ capT4 a b h L) = 0 := by
  have hab := mul_pos ha hb
  have hbh := mul_pos hb hh
  have hn : (!₂[0, -(2 * h), b] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp [hb.ne'])
  exact null_union (null_union (null_union (null_union (null_union (bx_null ha hb hh hL (by corners))
    (sep_null _ hn (b * (L + 2 * h)) (by corners) (by corners)))
    (sep_null _ hn (b * (L + 2 * h)) (by corners) (by corners)))
    (sep_null !₂[-b, -a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners)))
    (sep_null !₂[b, -a, 0] (ne_zero_of_coord 0 (by simp [hb.ne'])) 0 (by corners) (by corners)))
    (sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) 0 (by corners) (by corners))

theorem cap_vols : ENNReal.ofReal (4 * a * b * h / 3) ≤ volume (capP1 a b h L) ∧
    ENNReal.ofReal (4 * a * b * h / 3) ≤ volume (capP2 a b h L) ∧
    ENNReal.ofReal (a * b * h / 3) ≤ volume (capT1 a b h L) ∧ ENNReal.ofReal (a * b * h / 3) ≤ volume (capT2 a b h L) ∧
    ENNReal.ofReal (a * b * h / 3) ≤ volume (capT3 a b h L) ∧ ENNReal.ofReal (a * b * h / 3) ≤ volume (capT4 a b h L) := by
  have habh : 0 < a * b * h := by positivity
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · have r : rdet (!₂[-a, -b, L] - !₂[a, b, L]) (!₂[a, -b, L] - !₂[-a, -b, L]) (!₂[0, 0, L + 2 * h] - !₂[a, -b, L]) =
        8 * a * b * h := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, -b, L] - !₂[a, b, L]) (!₂[-a, b, L] - !₂[-a, -b, L]) (!₂[0, 0, L + 2 * h] - !₂[-a, b, L]) =
        -(8 * a * b * h) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_neg, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[a, -b, L] - !₂[a, b, L]) (!₂[a, 0, L + h] - !₂[a, -b, L]) (!₂[0, 0, L + 2 * h] - !₂[a, 0, L + h]) =
        2 * a * b * h := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, -b, L] - !₂[-a, b, L]) (!₂[-a, 0, L + h] - !₂[-a, -b, L])
        (!₂[0, 0, L + 2 * h] - !₂[-a, 0, L + h]) = -(2 * a * b * h) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_neg, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, b, L] - !₂[a, b, L]) (!₂[0, b, L + h] - !₂[-a, b, L]) (!₂[0, 0, L + 2 * h] - !₂[0, b, L + h]) =
        -(2 * a * b * h) := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_neg, abs_of_pos (by positivity)]; ring)
  · have r : rdet (!₂[-a, -b, L] - !₂[a, -b, L]) (!₂[0, -b, L + h] - !₂[-a, -b, L])
        (!₂[0, 0, L + 2 * h] - !₂[0, -b, L + h]) = 2 * a * b * h := by simp [rdet]; ring
    exact tet_vol (by rw [r, abs_of_pos (by positivity)]; ring)

/-- **the cell's volume is at least `4ab(L + h)`** -/
theorem volume_cell : ENNReal.ofReal (4 * a * b * (L + h)) ≤ volume (cell a b h L) := by
  have hsub : cellBox a b L ∪ capP1 a b h L ∪ capP2 a b h L ∪ capT1 a b h L ∪ capT2 a b h L ∪ capT3 a b h L ∪
      capT4 a b h L ⊆ cell a b h L := by
    refine union_subset (union_subset (union_subset (union_subset (union_subset (union_subset cellBox_sub ?_) ?_)
      ?_) ?_) ?_) ?_ <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [cellPts]
  obtain ⟨v₁, v₂, w₁, w₂, w₃, w₄⟩ := cap_vols ha hb hh hL
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (4 * a * b * (L + h)) ≤ ENNReal.ofReal (4 * a * b * L) +
      ENNReal.ofReal (4 * a * b * h / 3) + ENNReal.ofReal (4 * a * b * h / 3) + ENNReal.ofReal (a * b * h / 3) +
      ENNReal.ofReal (a * b * h / 3) + ENNReal.ofReal (a * b * h / 3) + ENNReal.ofReal (a * b * h / 3) := by
    rw [show 4 * a * b * (L + h) = 4 * a * b * L + 4 * a * b * h / 3 + 4 * a * b * h / 3 + a * b * h / 3 +
      a * b * h / 3 + a * b * h / 3 + a * b * h / 3 by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ le_rfl)))))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact union_ge (tet_meas _ _ _ _) (cap_N6 ha hb hh hL) (union_ge (tet_meas _ _ _ _) (cap_N5 ha hb hh hL)
    (union_ge (tet_meas _ _ _ _) (cap_N4 ha hb hh hL) (union_ge (tet_meas _ _ _ _) (cap_N3 ha hb hh hL)
      (union_ge (tet_meas _ _ _ _) (cap_N2 ha hb hh hL) (union_ge (tet_meas _ _ _ _) (cap_N1 ha hb hh hL)
        (volume_cellBox ha hb hL) v₁) v₂) w₁) w₂) w₃) w₄

end Pieces

/-! ### The cell fills space -/

theorem cell_z_ge (hh : 0 < h) (hL : 0 ≤ L) : ∀ z ∈ cell a b h L, 0 ≤ inner ℝ (!₂[0, 0, 1] : Space) z := by
  apply hull_inner_ge
  intro v hv
  simp only [cellPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [inner3] <;> linarith

/-- **the tiling of the rectangular honeycomb cell**: the cell and its point reflection `-I`, followed by the lattice
translations (exposed so that it can be carried by any invertible linear map, `tiles_map`) -/
theorem cell_isTiling (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L) :
    IsTiling (cell a b h L) (fun p : Fin 2 × (Fin 3 → ℤ) =>
      (![AffineIsometryEquiv.refl ℝ Space, rho0] p.1).trans
        (AffineIsometryEquiv.constVAdd ℝ Space (latR (cellB a b h L) p.2))) := by
  have hdet : rdet (cellB a b h L 0) (cellB a b h L 1) (cellB a b h L 2) = 8 * a * b * (L + h) := by
    simp [cellB, rdet]; ring
  have hpos : 0 < 8 * a * b * (L + h) := by positivity
  set g : Fin 2 → Space ≃ᵃⁱ[ℝ] Space := ![AffineIsometryEquiv.refl ℝ Space, rho0] with hg
  have g0 : g 0 '' cell a b h L = cell a b h L := by simp [hg]
  have g1 : g 1 '' cell a b h L = rho0 '' cell a b h L := by simp [hg]
  have hslab : ∀ N, cell a b h L ⊆ slab N 0 → ∀ j : Fin 2, g j '' cell a b h L ⊆ slab N 0 := by
    intro N hN j; fin_cases j
    · rw [show ((⟨0, by norm_num⟩ : Fin 2)) = 0 from rfl, g0]; exact hN
    · rw [show ((⟨1, by norm_num⟩ : Fin 2)) = 1 from rfl, g1]; exact slab_neg hN
  have hz := cell_z_ge (a := a) (b := b) hh hL
  have hz' : ∀ z ∈ rho0 '' cell a b h L, inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0 := by
    rintro _ ⟨z, hz0, rfl⟩; rw [rho0_apply, inner_neg_right]; linarith [hz z hz0]
  have nz : (!₂[0, 0, 1] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp)
  refine tiling_of_cells (b := cellB a b h L) (by rw [hdet]; exact hpos.ne') (isCompact_cell a b h L)
    (convex_cell a b h L) g ?_ ?_
  · intro k k' x hkx
    by_cases hx : x = 0
    · subst hx
      have hk : k ≠ k' := fun h => hkx ⟨h, rfl⟩
      rw [latR_zero, zero_vadd]
      fin_cases k <;> fin_cases k'
      · exact absurd rfl hk
      · rw [show ((⟨0, by norm_num⟩ : Fin 2)) = 0 from rfl, show ((⟨1, by norm_num⟩ : Fin 2)) = 1 from rfl, g0, g1,
          inter_comm]
        exact null_of_sides nz hz' hz
      · rw [show ((⟨0, by norm_num⟩ : Fin 2)) = 0 from rfl, show ((⟨1, by norm_num⟩ : Fin 2)) = 1 from rfl, g0, g1]
        exact null_of_sides nz hz' hz
      · exact absurd rfl hk
    · obtain ⟨N, hN, hS, hv⟩ := cell_gap ha hb hh hL hx
      exact gap_null hN (hslab N hS k) (hslab N hS k') hv
  · rw [hdet, Fin.sum_univ_two, g0, g1, abs_of_pos hpos, rho0, volume_negI_image]
    have hv := volume_cell ha hb hh hL
    calc ENNReal.ofReal (8 * a * b * (L + h))
        ≤ ENNReal.ofReal (4 * a * b * (L + h)) + ENNReal.ofReal (4 * a * b * (L + h)) := by
          rw [show 8 * a * b * (L + h) = 4 * a * b * (L + h) + 4 * a * b * (L + h) by ring]
          exact ENNReal.ofReal_add_le
      _ ≤ _ := add_le_add hv hv

/-- **the rectangular honeycomb cell fills space** for all parameters -/
theorem cell_fillsSpace (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L) : FillsSpace (cell a b h L) :=
  ⟨_, _, cell_isTiling ha hb hh hL⟩

/-! ### The halves: 7-XX and 7-XX-0 -/

/-- the half-turn about the `z`-axis -/
noncomputable def sigZ : Space ≃ᵃⁱ[ℝ] Space := isoR halfTurnZ halfTurnZ_ortho 0

theorem sigZ_apply (z : Space) : sigZ z = !₂[-z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [sigZ, isoR_coord, halfTurnZ]

theorem sigZ_sigZ (z : Space) : sigZ (sigZ z) = z := by
  rw [sigZ_apply, sigZ_apply]; ext i; fin_cases i <;> simp

theorem sigZ_cell : sigZ '' cell a b h L ⊆ cell a b h L := by
  rw [cell, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [cellPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [sigZ_apply, cellPts]

/-- **every plane through the axis halves the cell into space-fillers** -/
theorem cellHalf_fillsSpace (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L) {n₀ n₁ : ℝ}
    (hn : ¬ (n₀ = 0 ∧ n₁ = 0)) :
    FillsSpace (cell a b h L ∩ {z | inner ℝ (!₂[n₀, n₁, 0] : Space) z ≤ 0}) := by
  refine fillsSpace_half (cell_fillsSpace ha hb hh hL) (isCompact_cell a b h L) (convex_cell a b h L) sigZ
    (image_eq_of_invol sigZ_sigZ sigZ_cell) sigZ_sigZ ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩
  · intro z; rw [sigZ_apply]; simp [inner3]; ring

variable (a b h L)

/-- **Goldberg's 7-XX** (`L > 0`) **and 7-XX-0** (`L = 0`): the half of the rectangular honeycomb cell by the plane
`x = 0` through its axis, parallel to the lateral faces `x = ±a` -/
def goldberg7XX : Set Space := cell a b h L ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}

variable {a b h L}

theorem goldberg7XX_fillsSpace (ha : 0 < a) (hb : 0 < b) (hh : 0 < h) (hL : 0 ≤ L) :
    FillsSpace (goldberg7XX a b h L) :=
  cellHalf_fillsSpace ha hb hh hL (fun h => one_ne_zero h.1)

end Cell

end GoldbergRevisited
