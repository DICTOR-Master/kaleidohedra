module

public import GoldbergRevisited.HeptaCell
public import GoldbergRevisited.HexaHexagon

@[expose] public section

/-!
# Goldberg's 7-XIX (half of the crossed gabled square cell): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XIX: "1/2 of skewed square honeycomb"
(F13, 15 edges). The construction is the one of the 5 Dec study.

**The gabled cell** `gab a g₁ g₂` (`a > 0`, `g₁, g₂ ≥ 0`): the square prism `|x| ≤ 1`, `|y| ≤ 1`, `|z| ≤ a` with a gable of
height `g₁` on top, ridge along the `x`-axis (`(±1, 0, a + g₁)`), and a gable of height `g₂` below, ridge along the
`y`-axis (`(0, ±1, -a - g₂)`): the ridges cross. Three independent heights.

* `gab_fillsSpace`: the cell and its half-turn `gB : (x, y, z) ↦ (x, 1 - y, 2a + g₁ - z)` about the line `y = 1/2`,
  `z = a + g₁/2` tile space by the lattice `(2, 0, 0)`, `(0, 2, 0)`, `(1, 1, 4a + g₁ + g₂)` (`tiling_of_cells`). The layers
  of cells meet along sawtooth surfaces; every two pieces are separated by a plane: a coordinate plane, or the plane of
  a gable face (`gab_ineq` lists the eight half-spaces holding the cell). The cell's volume is at least `8a + 2g₁ + 2g₂`
  (the prism and the two gable prisms), half the covolume `4 (4a + g₁ + g₂)`.
* `gabHalf_fillsSpace`: the half-turn about the `z`-axis maps the cell to itself, so every plane through the axis halves
  it into space-fillers. Goldberg's 7-XIX is the half by the plane `x + y = 0` through two opposite lateral edges
  (`goldberg7XIX`).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Gable

variable (a g₁ g₂ : ℝ)

/-- the twelve corners of the crossed gabled cell -/
def gabPts : Set Space :=
  {!₂[1, 1, a], !₂[1, -1, a], !₂[-1, 1, a], !₂[-1, -1, a], !₂[1, 1, -a], !₂[1, -1, -a], !₂[-1, 1, -a],
    !₂[-1, -1, -a], !₂[1, 0, a + g₁], !₂[-1, 0, a + g₁], !₂[0, 1, -a - g₂], !₂[0, -1, -a - g₂]}

/-- **the crossed gabled square cell** -/
def gab : Set Space := convexHull ℝ (gabPts a g₁ g₂)

theorem gabPts_finite : (gabPts a g₁ g₂).Finite := by unfold gabPts; exact Set.toFinite _

theorem isCompact_gab : IsCompact (gab a g₁ g₂) := (gabPts_finite a g₁ g₂).isCompact_convexHull (𝕜 := ℝ)

theorem convex_gab : Convex ℝ (gab a g₁ g₂) := convex_convexHull ℝ _

/-- the lattice -/
def gabB : Fin 3 → Space := ![!₂[2, 0, 0], !₂[0, 2, 0], !₂[1, 1, 4 * a + g₁ + g₂]]

/-- the half-turn about the line `y = 1/2`, `z = a + g₁/2` -/
noncomputable def gB : Space ≃ᵃⁱ[ℝ] Space := isoR halfTurnX halfTurnX_ortho !₂[0, 1, 2 * a + g₁]

variable {a g₁ g₂}

theorem gB_apply (z : Space) : gB a g₁ z = !₂[z 0, 1 - z 1, 2 * a + g₁ - z 2] := by
  ext i; fin_cases i <;> simp [gB, isoR_coord, halfTurnX] <;> ring

theorem latR_gabB (x : Fin 3 → ℤ) :
    latR (gabB a g₁ g₂) x = !₂[2 * (x 0 : ℝ) + x 2, 2 * (x 1 : ℝ) + x 2, (4 * a + g₁ + g₂) * x 2] := by
  ext i; fin_cases i <;> simp [latR, gabB, Fin.sum_univ_three] <;> ring

/-- **the eight half-spaces holding the cell** -/
theorem gab_ineq (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂) : ∀ z ∈ gab a g₁ g₂,
    -1 ≤ z 0 ∧ z 0 ≤ 1 ∧ -1 ≤ z 1 ∧ z 1 ≤ 1 ∧ z 2 + g₁ * z 1 ≤ a + g₁ ∧ z 2 - g₁ * z 1 ≤ a + g₁ ∧
      -a - g₂ ≤ z 2 + g₂ * z 0 ∧ -a - g₂ ≤ z 2 - g₂ * z 0 := by
  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ gabPts a g₁ g₂, inner ℝ N v ≤ c) → ∀ z ∈ gab a g₁ g₂, inner ℝ N z ≤ c :=
    fun N c h => hull_inner_le h
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), n₀ + n₁ + n₂ * a ≤ c → n₀ - n₁ + n₂ * a ≤ c → -n₀ + n₁ + n₂ * a ≤ c →
      -n₀ - n₁ + n₂ * a ≤ c → n₀ + n₁ - n₂ * a ≤ c → n₀ - n₁ - n₂ * a ≤ c → -n₀ + n₁ - n₂ * a ≤ c →
      -n₀ - n₁ - n₂ * a ≤ c → n₀ + n₂ * (a + g₁) ≤ c → -n₀ + n₂ * (a + g₁) ≤ c → n₁ + n₂ * (-a - g₂) ≤ c →
      -n₁ + n₂ * (-a - g₂) ≤ c → ∀ z ∈ gab a g₁ g₂, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 z hz
    have := key !₂[n₀, n₁, n₂] c ?_ z hz
    · simpa [inner3] using this
    intro v hv
    simp only [gabPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [inner3] <;> linarith
  intro z hz
  have i1 := pts (-1) 0 0 1 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i2 := pts 1 0 0 1 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i3 := pts 0 (-1) 0 1 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i4 := pts 0 1 0 1 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i5 := pts 0 g₁ 1 (a + g₁) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i6 := pts 0 (-g₁) 1 (a + g₁) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i7 := pts (-g₂) 0 (-1) (a + g₂) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  have i8 := pts g₂ 0 (-1) (a + g₂) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) z hz
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

/-! ### Separation of the pieces -/

theorem nz3 {n₀ n₁ n₂ : ℝ} (h : n₀ ≠ 0 ∨ n₁ ≠ 0 ∨ n₂ ≠ 0) : (!₂[n₀, n₁, n₂] : Space) ≠ 0 := by
  rcases h with h | h | h
  · exact ne_zero_of_coord 0 (by simpa using h)
  · exact ne_zero_of_coord 1 (by simpa using h)
  · exact ne_zero_of_coord 2 (by simpa using h)

theorem zc3 (n : ℤ) : (1 : ℝ) ≤ n ∨ (n : ℝ) ≤ -1 ∨ (n : ℝ) = 0 := by
  rcases (by omega : 1 ≤ n ∨ n ≤ -1 ∨ n = 0) with h | h | h
  · left; exact_mod_cast h
  · right; left; exact_mod_cast h
  · right; right; exact_mod_cast h

theorem zc4a (n : ℤ) : (1 : ℝ) ≤ n ∨ (n : ℝ) ≤ -2 ∨ (n : ℝ) = 0 ∨ (n : ℝ) = -1 := by
  rcases (by omega : 1 ≤ n ∨ n ≤ -2 ∨ n = 0 ∨ n = -1) with h | h | h | h
  · left; exact_mod_cast h
  · right; left; exact_mod_cast h
  · right; right; left; exact_mod_cast h
  · right; right; right; exact_mod_cast h

theorem zc4b (n : ℤ) : (2 : ℝ) ≤ n ∨ (n : ℝ) ≤ -1 ∨ (n : ℝ) = 0 ∨ (n : ℝ) = 1 := by
  rcases (by omega : 2 ≤ n ∨ n ≤ -1 ∨ n = 0 ∨ n = 1) with h | h | h | h
  · left; exact_mod_cast h
  · right; left; exact_mod_cast h
  · right; right; left; exact_mod_cast h
  · right; right; right; exact_mod_cast h

theorem x_eq_zero {x : Fin 3 → ℤ} (h0 : (x 0 : ℝ) = 0) (h1 : (x 1 : ℝ) = 0) (h2 : (x 2 : ℝ) = 0) : x = 0 := by
  have e0 : x 0 = 0 := by exact_mod_cast h0
  have e1 : x 1 = 0 := by exact_mod_cast h1
  have e2 : x 2 = 0 := by exact_mod_cast h2
  funext r; fin_cases r <;> simp [e0, e1, e2]

set_option hygiene false in
/-- separate `S` and `T` by the plane `⟪(n₀, n₁, n₂), z⟫ = c`; both sides are closed by `nlinarith` from the cell's
half-spaces, after the points are written in coordinates -/
macro "sep " n₀:term:max n₁:term:max n₂:term:max c:term:max nz:term:max : tactic => `(tactic| (
  refine null_of_sides (N := !₂[$n₀, $n₁, $n₂]) (c := $c) (nz3 $nz) ?_ ?_ <;>
  · first
      | (rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩
         obtain ⟨i1, i2, i3, i4, i5, i6, i7, i8⟩ := gab_ineq ha hg₁ hg₂ w hw
         simp [inner3, latR_gabB, gB_apply, vadd_eq_add]
         try simp only [hK]
         try simp only [hX]
         try simp only [hY]
         nlinarith)
      | (rintro _ ⟨w, hw, rfl⟩
         obtain ⟨i1, i2, i3, i4, i5, i6, i7, i8⟩ := gab_ineq ha hg₁ hg₂ w hw
         simp [inner3, latR_gabB, gB_apply, vadd_eq_add]
         try simp only [hK]
         try simp only [hX]
         try simp only [hY]
         nlinarith)
      | (intro w hw
         obtain ⟨i1, i2, i3, i4, i5, i6, i7, i8⟩ := gab_ineq ha hg₁ hg₂ w hw
         simp [inner3]
         nlinarith)))

variable (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂)
include ha hg₁ hg₂

/-- the cell and its translates -/
theorem gab_null00 {x : Fin 3 → ℤ} (hx : x ≠ 0) :
    volume (gab a g₁ g₂ ∩ (latR (gabB a g₁ g₂) x +ᵥ gab a g₁ g₂)) = 0 := by
  rcases zc3 (x 2) with hK | hK | hK
  · sep 0 0 1 (a + g₁) (Or.inr (Or.inr one_ne_zero))
  · sep 0 0 (-1) (a + g₂) (Or.inr (Or.inr (by norm_num)))
  · rcases zc3 (x 0) with hX | hX | hX
    · sep 1 0 0 1 (Or.inl one_ne_zero)
    · sep (-1) 0 0 1 (Or.inl (by norm_num))
    · rcases zc3 (x 1) with hY | hY | hY
      · sep 0 1 0 1 (Or.inr (Or.inl one_ne_zero))
      · sep 0 (-1) 0 1 (Or.inr (Or.inl (by norm_num)))
      · exact absurd (x_eq_zero hX hY hK) hx

/-- the turned cell and its translates -/
theorem gab_null11 {x : Fin 3 → ℤ} (hx : x ≠ 0) :
    volume (gB a g₁ '' gab a g₁ g₂ ∩ (latR (gabB a g₁ g₂) x +ᵥ gB a g₁ '' gab a g₁ g₂)) = 0 := by
  rcases zc3 (x 2) with hK | hK | hK
  · sep 0 0 1 (3 * a + g₁ + g₂) (Or.inr (Or.inr one_ne_zero))
  · sep 0 0 (-1) (-a) (Or.inr (Or.inr (by norm_num)))
  · rcases zc3 (x 0) with hX | hX | hX
    · sep 1 0 0 1 (Or.inl one_ne_zero)
    · sep (-1) 0 0 1 (Or.inl (by norm_num))
    · rcases zc3 (x 1) with hY | hY | hY
      · sep 0 1 0 2 (Or.inr (Or.inl one_ne_zero))
      · sep 0 (-1) 0 0 (Or.inr (Or.inl (by norm_num)))
      · exact absurd (x_eq_zero hX hY hK) hx

/-- the cell and the translates of the turned cell: the sawtooth interfaces are the gable planes -/
theorem gab_null01 (x : Fin 3 → ℤ) :
    volume (gab a g₁ g₂ ∩ (latR (gabB a g₁ g₂) x +ᵥ gB a g₁ '' gab a g₁ g₂)) = 0 := by
  rcases zc4a (x 2) with hK | hK | hK | hK
  · sep 0 0 1 (a + g₁) (Or.inr (Or.inr one_ne_zero))
  · sep 0 0 (-1) (a + g₂) (Or.inr (Or.inr (by norm_num)))
  · rcases zc3 (x 0) with hX | hX | hX
    · sep 1 0 0 1 (Or.inl one_ne_zero)
    · sep (-1) 0 0 1 (Or.inl (by norm_num))
    · rcases zc4a (x 1) with hY | hY | hY | hY
      · sep 0 1 0 1 (Or.inr (Or.inl one_ne_zero))
      · sep 0 (-1) 0 1 (Or.inr (Or.inl (by norm_num)))
      · sep 0 g₁ 1 (a + g₁) (Or.inr (Or.inr one_ne_zero))
      · sep 0 (-g₁) 1 (a + g₁) (Or.inr (Or.inr one_ne_zero))
  · rcases zc4b (x 0) with hX | hX | hX | hX
    · sep 1 0 0 1 (Or.inl one_ne_zero)
    · sep (-1) 0 0 1 (Or.inl (by norm_num))
    · rcases zc3 (x 1) with hY | hY | hY
      · sep 0 1 0 1 (Or.inr (Or.inl one_ne_zero))
      · sep 0 (-1) 0 1 (Or.inr (Or.inl (by norm_num)))
      · sep (-g₂) 0 (-1) (a + g₂) (Or.inr (Or.inr (by norm_num)))
    · rcases zc3 (x 1) with hY | hY | hY
      · sep 0 1 0 1 (Or.inr (Or.inl one_ne_zero))
      · sep 0 (-1) 0 1 (Or.inr (Or.inl (by norm_num)))
      · sep g₂ 0 (-1) (a + g₂) (Or.inr (Or.inr (by norm_num)))

theorem gab_null10 (x : Fin 3 → ℤ) :
    volume (gB a g₁ '' gab a g₁ g₂ ∩ (latR (gabB a g₁ g₂) x +ᵥ gab a g₁ g₂)) = 0 := by
  have e : ∀ v : Space,
      gB a g₁ '' gab a g₁ g₂ ∩ (v +ᵥ gab a g₁ g₂) = v +ᵥ (gab a g₁ g₂ ∩ ((-v) +ᵥ gB a g₁ '' gab a g₁ g₂)) := by
    intro v
    rw [Set.vadd_set_inter, vadd_vadd, add_neg_cancel, zero_vadd, inter_comm]
  have hv : -latR (gabB a g₁ g₂) x = latR (gabB a g₁ g₂) (-x) := by
    simp [latR, Finset.sum_neg_distrib]
  rw [e, measure_vadd, hv]
  exact gab_null01 ha hg₁ hg₂ (-x)

omit ha hg₁ hg₂

/-! ### Volume -/

/-- the square prism `|x| ≤ 1`, `|y| ≤ 1`, `|z| ≤ a` -/
noncomputable def gBox (a : ℝ) : Set Space :=
  (!₂[-1, -1, -a] : Space) +ᵥ colMap !₂[2, 0, 0] !₂[0, 2, 0] !₂[0, 0, 2 * a] '' cube

def topO (a g₁ : ℝ) : Fin 3 → Space := ![!₂[-1, -1, a], !₂[-1, 1, a], !₂[-1, 0, a + g₁]]
def botO (a g₂ : ℝ) : Fin 3 → Space := ![!₂[-1, -1, -a], !₂[1, -1, -a], !₂[0, -1, -a - g₂]]

/-- the top gable prism -/
def gTop (a g₁ : ℝ) : Set Space :=
  tp (topO a g₁) !₂[1, 0, 0] (fun _ => 0) (fun i => (fun _ : Fin 3 => (0 : ℝ)) i + 2)
/-- the bottom gable prism -/
def gBot (a g₂ : ℝ) : Set Space :=
  tp (botO a g₂) !₂[0, 1, 0] (fun _ => 0) (fun i => (fun _ : Fin 3 => (0 : ℝ)) i + 2)

macro "pick_gab" : tactic => `(tactic| (
  simp only [gabPts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp <;> ring1)))

theorem gBox_sub : gBox a ⊆ gab a g₁ g₂ := by
  apply box_sub (convex_gab a g₁ g₂)
  intro i j k hi hj hk
  apply subset_convexHull
  have e : ∀ i j k : ℝ, (!₂[-1, -1, -a] : Space) + i • !₂[2, 0, 0] + j • !₂[0, 2, 0] + k • !₂[0, 0, 2 * a] =
      !₂[-1 + 2 * i, -1 + 2 * j, -a + 2 * a * k] := by
    intro i j k; ext r; fin_cases r <;> simp <;> ring
  rw [e]
  rcases hi with rfl | rfl <;> rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;> pick_gab

theorem gTop_sub : gTop a g₁ ⊆ gab a g₁ g₂ := by
  unfold gTop tp
  apply convexHull_min _ (convex_gab a g₁ g₂)
  rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> apply subset_convexHull <;> simp [topO] <;> pick_gab

theorem gBot_sub : gBot a g₂ ⊆ gab a g₁ g₂ := by
  unfold gBot tp
  apply convexHull_min _ (convex_gab a g₁ g₂)
  rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> apply subset_convexHull <;> simp [botO] <;> pick_gab

theorem tp_meas' (O : Fin 3 → Space) (d : Space) (u v : Fin 3 → ℝ) : MeasurableSet (tp O d u v) :=
  ((Set.finite_range _).union (Set.finite_range _)).isCompact_convexHull (𝕜 := ℝ) |>.isClosed.measurableSet

theorem volume_gab (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂) :
    ENNReal.ofReal (8 * a + 2 * g₁ + 2 * g₂) ≤ volume (gab a g₁ g₂) := by
  have vB : ENNReal.ofReal (8 * a) ≤ volume (gBox a) := by
    rw [gBox, measure_vadd, volume_colMap_image, volume_cube, mul_one]
    apply le_of_eq; congr 1
    rw [show rdet !₂[2, 0, 0] !₂[0, 2, 0] !₂[0, 0, 2 * a] = 8 * a by simp [rdet] <;> ring, abs_of_nonneg (by positivity)]
  have vT : ENNReal.ofReal (2 * g₁) ≤ volume (gTop a g₁) := by
    have := volume_tp_par_ge (topO a g₁) !₂[1, 0, 0] (fun _ => 0) 2
    rwa [show 2 * rdet (topO a g₁ 1 - topO a g₁ 0) (topO a g₁ 2 - topO a g₁ 0) !₂[1, 0, 0] = 4 * g₁ by
      simp [topO, rdet] <;> ring, abs_of_nonneg (by positivity), show 4 * g₁ / 2 = 2 * g₁ by ring] at this
  have vD : ENNReal.ofReal (2 * g₂) ≤ volume (gBot a g₂) := by
    have := volume_tp_par_ge (botO a g₂) !₂[0, 1, 0] (fun _ => 0) 2
    rwa [show 2 * rdet (botO a g₂ 1 - botO a g₂ 0) (botO a g₂ 2 - botO a g₂ 0) !₂[0, 1, 0] = 4 * g₂ by
      simp [botO, rdet] <;> ring, abs_of_nonneg (by positivity), show 4 * g₂ / 2 = 2 * g₂ by ring] at this
  have nz : (!₂[0, 0, 1] : Space) ≠ 0 := ne_zero_of_coord 2 (by simp)
  have box_le : ∀ z ∈ gBox a, inner ℝ (!₂[0, 0, 1] : Space) z ≤ a := by
    rintro _ ⟨_, ⟨z, hz, rfl⟩, rfl⟩
    have := (hz : ∀ i, 0 ≤ z i ∧ z i ≤ 1) 2
    simp [inner3, colMap_apply]; nlinarith
  have box_ge : ∀ z ∈ gBox a, -a ≤ inner ℝ (!₂[0, 0, 1] : Space) z := by
    rintro _ ⟨_, ⟨z, hz, rfl⟩, rfl⟩
    have := (hz : ∀ i, 0 ≤ z i ∧ z i ≤ 1) 2
    simp [inner3, colMap_apply]; nlinarith
  have top_ge : ∀ z ∈ gTop a g₁, a ≤ inner ℝ (!₂[0, 0, 1] : Space) z := by
    unfold gTop tp
    apply hull_inner_ge
    rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [topO, inner3] <;> linarith
  have bot_le : ∀ z ∈ gBot a g₂, inner ℝ (!₂[0, 0, 1] : Space) z ≤ -a := by
    unfold gBot tp
    apply hull_inner_le
    rintro _ (⟨i, rfl⟩ | ⟨i, rfl⟩) <;> fin_cases i <;> simp [botO, inner3] <;> linarith
  have n1 : volume (gBox a ∩ gTop a g₁) = 0 := null_of_sides nz box_le top_ge
  have n2 : volume ((gBox a ∪ gTop a g₁) ∩ gBot a g₂) = 0 := by
    apply null_union
    · rw [inter_comm]; exact null_of_sides nz bot_le box_ge
    · rw [inter_comm]
      exact null_of_sides nz (fun z hz => (bot_le z hz).trans (by linarith)) top_ge
  have hsub : gBox a ∪ gTop a g₁ ∪ gBot a g₂ ⊆ gab a g₁ g₂ :=
    union_subset (union_subset gBox_sub gTop_sub) gBot_sub
  have hsum : ENNReal.ofReal (8 * a + 2 * g₁ + 2 * g₂) ≤
      ENNReal.ofReal (8 * a) + ENNReal.ofReal (2 * g₁) + ENNReal.ofReal (2 * g₂) :=
    ENNReal.ofReal_add_le.trans (by gcongr; exact ENNReal.ofReal_add_le)
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact union_ge (tp_meas' _ _ _ _) n2 (union_ge (tp_meas' _ _ _ _) n1 vB vT) vD

/-! ### The cell fills space -/

/-- **the tiling of the crossed gabled cell**: the cell and its half-turn `gB`, followed by the lattice translations -/
theorem gab_isTiling (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂) :
    IsTiling (gab a g₁ g₂) (fun p : Fin 2 × (Fin 3 → ℤ) =>
      (![AffineIsometryEquiv.refl ℝ Space, gB a g₁] p.1).trans
        (AffineIsometryEquiv.constVAdd ℝ Space (latR (gabB a g₁ g₂) p.2))) := by
  have hdet : rdet (gabB a g₁ g₂ 0) (gabB a g₁ g₂ 1) (gabB a g₁ g₂ 2) = 4 * (4 * a + g₁ + g₂) := by
    simp [gabB, rdet]; ring
  have hpos : 0 < 4 * (4 * a + g₁ + g₂) := by positivity
  set g : Fin 2 → Space ≃ᵃⁱ[ℝ] Space := ![AffineIsometryEquiv.refl ℝ Space, gB a g₁] with hg
  have g0 : g 0 '' gab a g₁ g₂ = gab a g₁ g₂ := by simp [hg]
  have g1 : g 1 '' gab a g₁ g₂ = gB a g₁ '' gab a g₁ g₂ := by simp [hg]
  refine tiling_of_cells (b := gabB a g₁ g₂) (by rw [hdet]; exact hpos.ne') (isCompact_gab a g₁ g₂)
    (convex_gab a g₁ g₂) g ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
    · rw [show ((⟨0, by norm_num⟩ : Fin 2)) = 0 from rfl, g0]
      exact gab_null00 ha hg₁ hg₂ (fun h => hkx ⟨rfl, h⟩)
    · rw [show ((⟨0, by norm_num⟩ : Fin 2)) = 0 from rfl, show ((⟨1, by norm_num⟩ : Fin 2)) = 1 from rfl, g0, g1]
      exact gab_null01 ha hg₁ hg₂ x
    · rw [show ((⟨0, by norm_num⟩ : Fin 2)) = 0 from rfl, show ((⟨1, by norm_num⟩ : Fin 2)) = 1 from rfl, g0, g1]
      exact gab_null10 ha hg₁ hg₂ x
    · rw [show ((⟨1, by norm_num⟩ : Fin 2)) = 1 from rfl, g1]
      exact gab_null11 ha hg₁ hg₂ (fun h => hkx ⟨rfl, h⟩)
  · rw [hdet, Fin.sum_univ_two, g0, g1, abs_of_pos hpos, volume_isometry_image]
    have hv := volume_gab ha hg₁ hg₂
    calc ENNReal.ofReal (4 * (4 * a + g₁ + g₂))
        ≤ ENNReal.ofReal (8 * a + 2 * g₁ + 2 * g₂) + ENNReal.ofReal (8 * a + 2 * g₁ + 2 * g₂) := by
          rw [show 4 * (4 * a + g₁ + g₂) = (8 * a + 2 * g₁ + 2 * g₂) + (8 * a + 2 * g₁ + 2 * g₂) by ring]
          exact ENNReal.ofReal_add_le
      _ ≤ _ := add_le_add hv hv

/-- **the crossed gabled square cell fills space** for all three heights -/
theorem gab_fillsSpace (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂) : FillsSpace (gab a g₁ g₂) :=
  ⟨_, _, gab_isTiling ha hg₁ hg₂⟩

/-! ### The halves: 7-XIX -/

theorem sigZ_gab : sigZ '' gab a g₁ g₂ ⊆ gab a g₁ g₂ := by
  rw [gab, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [gabPts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rw [sigZ_apply] <;> pick_gab

/-- **every plane through the axis halves the cell into space-fillers** -/
theorem gabHalf_fillsSpace (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂) {n₀ n₁ : ℝ} (hn : ¬ (n₀ = 0 ∧ n₁ = 0)) :
    FillsSpace (gab a g₁ g₂ ∩ {z | inner ℝ (!₂[n₀, n₁, 0] : Space) z ≤ 0}) := by
  refine fillsSpace_half (gab_fillsSpace ha hg₁ hg₂) (isCompact_gab a g₁ g₂) (convex_gab a g₁ g₂) sigZ
    (image_eq_of_invol sigZ_sigZ sigZ_gab) sigZ_sigZ ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩
  · intro z; rw [sigZ_apply]; simp [inner3]; ring

variable (a g₁ g₂)

/-- **Goldberg's 7-XIX**: the half of the crossed gabled cell by the plane `x + y = 0` through the lateral edges at
`(1, -1)` and `(-1, 1)` -/
def goldberg7XIX : Set Space := gab a g₁ g₂ ∩ {z | inner ℝ (!₂[1, 1, 0] : Space) z ≤ 0}

variable {a g₁ g₂}

theorem goldberg7XIX_fillsSpace (ha : 0 < a) (hg₁ : 0 ≤ g₁) (hg₂ : 0 ≤ g₂) :
    FillsSpace (goldberg7XIX a g₁ g₂) :=
  gabHalf_fillsSpace ha hg₁ hg₂ (fun h => one_ne_zero h.1)

end Gable

end GoldbergRevisited
