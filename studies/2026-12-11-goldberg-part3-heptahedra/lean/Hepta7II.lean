module

public import GoldbergRevisited.PentaChart

@[expose] public section

/-!
# Goldberg's 7-II (the right prism over a Kershner type-2 pentagon): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-II: the prism over a pentagon of
Kershner's type 2 (`C + E = π`, `EA = CD`). Its plane tiling is not edge-to-edge: a corner `C` and a corner `E` meet on
the straight side of a third tile.

**Normal form.** The tile across `AB` is the half-turn `s` about the midpoint of `AB`; the tile across `EA` is the glide
reflection `g` with `g D = A`, `g C = E`. Coordinates: `g (x, y) = (x + 1, -y)`, `A = (0, a₂)`, `B = (b₁, b₂)`,
`D = (-1, -a₂)`, `C = B + l (D' - B)` with `D' = (-2, a₂) = g⁻¹ D` (`C` on the segment `B D'`: this is `C + E = π`), and
`E = g C`; four free parameters, as the type. The group of the tiling: `id, g, s, s g` and the lattice
`(2, 0), (0, 2 (a₂ + b₂))`; the cell holds four pentagons, and the pentagon's area is `a₂ + b₂`.

**Proof.** By `tiling_of_local_cover`: the copies cover a ball round each of their points, and their volumes add up to
the covolume. Round a point of the base pentagon, given by barycentric weights: inside, the pentagon alone
(`int_chart`); inside the sides `AB`, `CD`, `EA`, the pentagon and the copy across (`edge_chart`); at `A`, `B`, `D`,
three copies; on the line through `B`, `C`, `D'` the pentagon and `g⁻¹ P` on one side, `s g P` and `s g g P` on the other,
broken at `F = B + (1 - l)(D' - B)` (`line_chart`, whatever the order of `C` and `F`); the line through `D`, `E` is its
image under `g`. Every cone's positivity is a convexity quantity of the pentagon times `1`, `t`, `1 - t`, `l` or `1 - l`
(checked symbolically in `scripts/t2_exact.py`). Points of the other copies: the union is invariant under the group.

This file proves it for right prisms (`goldberg7II`, height `H`). With Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section P7II

/-- the corners of the type-2 pentagon in normal form -/
def t2A (a2 _b1 _b2 _l : ℝ) : ℝ × ℝ := (0, a2)
def t2B (_a2 b1 b2 _l : ℝ) : ℝ × ℝ := (b1, b2)
def t2C (a2 b1 b2 l : ℝ) : ℝ × ℝ := (b1 - l * (2 + b1), b2 + l * (a2 - b2))
def t2D (a2 _b1 _b2 _l : ℝ) : ℝ × ℝ := (-1, -a2)
def t2E (a2 b1 b2 l : ℝ) : ℝ × ℝ := (b1 - l * (2 + b1) + 1, -(b2 + l * (a2 - b2)))
/-- `D' = g⁻¹ D`, the far end of the line through `B` and `C` -/
def t2Dp (a2 _b1 _b2 _l : ℝ) : ℝ × ℝ := (-2, a2)

def t2S (a2 b1 b2 l : ℝ) : Set (ℝ × ℝ) := {t2A a2 b1 b2 l, t2B a2 b1 b2 l, t2C a2 b1 b2 l, t2D a2 b1 b2 l, t2E a2 b1 b2 l}

/-- **Goldberg's 7-II**: the right prism of height `H` over the type-2 pentagon in normal form -/
def goldberg7II (a2 b1 b2 l H : ℝ) : Set Space :=
  convexHull ℝ (liftP 0 '' t2S a2 b1 b2 l ∪ liftP H '' t2S a2 b1 b2 l)

def t2e1 : Fin 4 → ℝ := ![1, 1, -1, -1]
def t2e2 : Fin 4 → ℝ := ![1, -1, -1, 1]
def t2c1 (b1 : ℝ) : Fin 4 → ℝ := ![0, 1, b1, b1 - 1]
def t2c2 (a2 b2 : ℝ) : Fin 4 → ℝ := ![0, 0, a2 + b2, a2 + b2]

/-- the plane motions: `id, g, s, s g` (`k = 0 … 3`) followed by the lattice translation `(2 x₀, 2 (a₂ + b₂) x₁)` -/
def t2map (a2 b1 b2 : ℝ) (k : Fin 4) (x0 x1 : ℤ) (p : ℝ × ℝ) : ℝ × ℝ :=
  (t2e1 k * p.1 + t2c1 b1 k + 2 * x0, t2e2 k * p.2 + t2c2 a2 b2 k + 2 * (a2 + b2) * x1)

/-- the four motions of space over them (the height kept) -/
noncomputable def t2cell (a2 b1 b2 : ℝ) : Fin 4 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp) !₂[0, 0, 0],
    isoR ![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp) !₂[1, 0, 0],
    isoR ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp)
      !₂[b1, a2 + b2, 0],
    isoR ![![-1, 0, 0], ![0, 1, 0], ![0, 0, 1]] (by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp)
      !₂[b1 - 1, a2 + b2, 0]]

/-- the lattice -/
noncomputable def t2b (a2 b2 H : ℝ) : Fin 3 → Space := ![!₂[2, 0, 0], !₂[0, 2 * (a2 + b2), 0], !₂[0, 0, H]]

/-- the union of all copies -/
def t2U (a2 b1 b2 l H : ℝ) : Set Space :=
  ⋃ k, ⋃ x : Fin 3 → ℤ, latR (t2b a2 b2 H) x +ᵥ t2cell a2 b1 b2 k '' goldberg7II a2 b1 b2 l H

/-- a plane copy of the pentagon -/
def t2PC (a2 b1 b2 l : ℝ) (k : Fin 4) (x0 x1 : ℤ) : Set (ℝ × ℝ) :=
  t2map a2 b1 b2 k x0 x1 '' convexHull ℝ (t2S a2 b1 b2 l)

/-- the plane points whose whole vertical line lies in the union -/
def t2W (a2 b1 b2 l H : ℝ) : Set (ℝ × ℝ) := {p | ∀ w : Space, (w 0, w 1) = p → w ∈ t2U a2 b1 b2 l H}

variable {a2 b1 b2 l H : ℝ}

theorem t2cell_apply (k : Fin 4) (v : Space) :
    t2cell a2 b1 b2 k v = !₂[t2e1 k * v 0 + t2c1 b1 k, t2e2 k * v 1 + t2c2 a2 b2 k, v 2] := by
  fin_cases k <;> ext i <;> fin_cases i <;> simp [t2cell, isoR_coord, t2e1, t2e2, t2c1, t2c2] <;> ring

theorem t2lat (x : Fin 3 → ℤ) :
    latR (t2b a2 b2 H) x = !₂[2 * (x 0 : ℝ), 2 * (a2 + b2) * x 1, H * x 2] := by
  ext i; fin_cases i <;> simp [latR, t2b, Fin.sum_univ_three] <;> ring

theorem convex_t2PC (k : Fin 4) (x0 x1 : ℤ) : Convex ℝ (t2PC a2 b1 b2 l k x0 x1) := by
  rintro _ ⟨p, hp, rfl⟩ _ ⟨q, hq, rfl⟩ a b ha hb hab
  refine ⟨a • p + b • q, convex_convexHull ℝ _ hp hq ha hb hab, ?_⟩
  have hb' : b = 1 - a := by linarith
  subst hb'
  ext <;> simp [t2map] <;> ring

theorem t2mem {k : Fin 4} {x0 x1 : ℤ} {p V : ℝ × ℝ} (hV : V ∈ t2S a2 b1 b2 l) (h : p = t2map a2 b1 b2 k x0 x1 V) :
    p ∈ t2PC a2 b1 b2 l k x0 x1 :=
  h ▸ mem_image_of_mem _ (subset_convexHull ℝ _ hV)

theorem t2SA : t2A a2 b1 b2 l ∈ t2S a2 b1 b2 l := by simp [t2S]
theorem t2SB : t2B a2 b1 b2 l ∈ t2S a2 b1 b2 l := by simp [t2S]
theorem t2SC : t2C a2 b1 b2 l ∈ t2S a2 b1 b2 l := by simp [t2S]
theorem t2SD : t2D a2 b1 b2 l ∈ t2S a2 b1 b2 l := by simp [t2S]
theorem t2SE : t2E a2 b1 b2 l ∈ t2S a2 b1 b2 l := by simp [t2S]

/-- **columns**: every point over a plane copy lies in the union (the height reduced by the vertical lattice) -/
theorem t2_col (hH : 0 < H) (k : Fin 4) (x0 x1 : ℤ) (w : Space) (hw : (w 0, w 1) ∈ t2PC a2 b1 b2 l k x0 x1) :
    w ∈ t2U a2 b1 b2 l H := by
  obtain ⟨q, hq, he⟩ := hw
  have e0 := congrArg Prod.fst he
  have e1 := congrArg Prod.snd he
  simp only [t2map] at e0 e1
  set m := ⌊w 2 / H⌋ with hm
  have hm1 : (m : ℝ) * H ≤ w 2 := by
    have := Int.floor_le (w 2 / H); rwa [le_div_iff₀ hH] at this
  have hm2 : w 2 < ((m : ℝ) + 1) * H := by
    have := Int.lt_floor_add_one (w 2 / H); rwa [div_lt_iff₀ hH] at this
  have hv : !₂[q.1, q.2, w 2 - m * H] ∈ goldberg7II a2 b1 b2 l H :=
    prism_mem hH hq (by linarith) (by nlinarith)
  refine mem_iUnion.2 ⟨k, mem_iUnion.2 ⟨![x0, x1, m], ?_⟩⟩
  refine Set.mem_vadd_set.2 ⟨_, mem_image_of_mem _ hv, ?_⟩
  rw [t2cell_apply, t2lat]
  ext i; fin_cases i
  · simp [vadd_eq_add]; linarith
  · simp [vadd_eq_add]; linarith
  · simp [vadd_eq_add]; ring

theorem t2PC_sub_W (hH : 0 < H) (k : Fin 4) (x0 x1 : ℤ) : t2PC a2 b1 b2 l k x0 x1 ⊆ t2W a2 b1 b2 l H :=
  fun _ hp w hw => t2_col hH k x0 x1 w (hw ▸ hp)

/-- the cell motions keep the union -/
theorem t2U_mem {k : Fin 4} (x : Fin 3 → ℤ) {v0 w : Space} (hv0 : v0 ∈ goldberg7II a2 b1 b2 l H)
    (hw : w = latR (t2b a2 b2 H) x +ᵥ t2cell a2 b1 b2 k v0) : w ∈ t2U a2 b1 b2 l H :=
  mem_iUnion.2 ⟨k, mem_iUnion.2 ⟨x, Set.mem_vadd_set.2 ⟨_, mem_image_of_mem _ hv0, hw.symm⟩⟩⟩

theorem t2U_inv (k : Fin 4) (x : Fin 3 → ℤ) {v : Space} (hv : v ∈ t2U a2 b1 b2 l H) :
    latR (t2b a2 b2 H) x +ᵥ t2cell a2 b1 b2 k v ∈ t2U a2 b1 b2 l H := by
  obtain ⟨k', hk'⟩ := mem_iUnion.1 hv
  obtain ⟨x', hx'⟩ := mem_iUnion.1 hk'
  obtain ⟨_, ⟨v0, hv0, rfl⟩, rfl⟩ := Set.mem_vadd_set.1 hx'
  fin_cases k <;> fin_cases k'
  · exact t2U_mem (k := 0) ![x 0 + x' 0, x 1 + x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 1) ![x 0 + x' 0, x 1 + x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 2) ![x 0 + x' 0, x 1 + x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 3) ![x 0 + x' 0, x 1 + x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 1) ![x 0 + x' 0, x 1 - x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 0) ![x 0 + x' 0 + 1, x 1 - x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 3) ![x 0 + x' 0 + 1, x 1 - x' 1 - 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 2) ![x 0 + x' 0, x 1 - x' 1 - 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 2) ![x 0 - x' 0, x 1 - x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 3) ![x 0 - x' 0, x 1 - x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 0) ![x 0 - x' 0, x 1 - x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 1) ![x 0 - x' 0, x 1 - x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 3) ![x 0 - x' 0, x 1 + x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 2) ![x 0 - x' 0 - 1, x 1 + x' 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 1) ![x 0 - x' 0 - 1, x 1 + x' 1 + 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)
  · exact t2U_mem (k := 0) ![x 0 - x' 0, x 1 + x' 1 + 1, x 2 + x' 2] hv0 (by
      simp only [t2cell_apply, t2lat]; ext i; fin_cases i <;> simp [vadd_eq_add, t2e1, t2e2, t2c1, t2c2] <;> ring)

/-! ## Charts round the points of the base pentagon -/

set_option hygiene false in
local notation "pA" => t2A a2 b1 b2 l
set_option hygiene false in
local notation "pB" => t2B a2 b1 b2 l
set_option hygiene false in
local notation "pC" => t2C a2 b1 b2 l
set_option hygiene false in
local notation "pD" => t2D a2 b1 b2 l
set_option hygiene false in
local notation "pE" => t2E a2 b1 b2 l
set_option hygiene false in
local notation "pDp" => t2Dp a2 b1 b2 l
set_option hygiene false in
local notation "gm" => t2map a2 b1 b2

/-- point identities: coordinates -/
macro "t2eq" : tactic => `(tactic| (ext <;> simp [t2map, t2A, t2B, t2C, t2D, t2E, t2Dp, t2e1, t2e2, t2c1, t2c2] <;>
  (try field_simp) <;> (try ring)))

/-- cone identities: coordinates -/
macro "t2cr" : tactic => `(tactic| (simp [cr2, t2map, t2A, t2B, t2C, t2D, t2E, t2Dp, t2e1, t2e2, t2c1, t2c2]; ring))

theorem t2_area : cr2 (pB - pA) (pC - pA) + cr2 (pC - pA) (pD - pA) + cr2 (pD - pA) (pE - pA) = 2 * (a2 + b2) := by
  t2cr

theorem t2_rdet : rdet (t2b a2 b2 H 0) (t2b a2 b2 H 1) (t2b a2 b2 H 2) = 4 * (a2 + b2) * H := by
  simp [rdet, t2b]; ring

theorem ball_center {U : Set (ℝ × ℝ)} {y z : ℝ × ℝ} (h : y = z) (hz : ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - z‖ < ε → y' ∈ U) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - y‖ < ε → y' ∈ U := h ▸ hz

variable (hl0 : 0 < l) (hl1 : l < 1) (hH : 0 < H) (hc : ConvexPos5 pA pB pC pD pE)
include hl0 hl1 hH hc

theorem t2_cornerA : ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - pA‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  have hl1' : (1 : ℝ) - l ≠ 0 := by linarith
  have c0 : 0 < cr2 (pB - pA) (pE - pA) := t3
  have c1 : 0 < cr2 (pE - pA) (gm 1 0 0 pE - pA) := by
    have e : cr2 (pE - pA) (gm 1 0 0 pE - pA) = cr2 (pD - pC) (pE - pC) := by t2cr
    rw [e]; exact t7
  have c2 : 0 < cr2 (gm 1 0 0 pE - pA) (pB - pA) := by
    have e : l * cr2 (gm 1 0 0 pE - pA) (pB - pA) = (1 - l) * cr2 (pB - pA) (pC - pA) := by t2cr
    nlinarith [mul_pos (by linarith : (0 : ℝ) < 1 - l) t1]
  apply chart_cover (n := 2) ![pB - pA, pE - pA, gm 1 0 0 pE - pA]
  · intro j; fin_cases j
    · exact c0
    · exact c1
    · exact c2
  · intro d; exact dir3 c0 c1 c2 d
  · intro j; fin_cases j
    · exact ⟨t2PC a2 b1 b2 l 0 0 0, t2PC_sub_W hH 0 0 0, convex_t2PC 0 0 0, t2mem t2SA (by t2eq),
        ⟨1, one_pos, t2mem t2SB (by t2eq)⟩, ⟨1, one_pos, t2mem t2SE (by t2eq)⟩⟩
    · exact ⟨t2PC a2 b1 b2 l 1 0 0, t2PC_sub_W hH 1 0 0, convex_t2PC 1 0 0, t2mem t2SD (by t2eq),
        ⟨1, one_pos, t2mem t2SC (by t2eq)⟩, ⟨1, one_pos, t2mem t2SE (by t2eq)⟩⟩
    · exact ⟨t2PC a2 b1 b2 l 2 0 0, t2PC_sub_W hH 2 0 0, convex_t2PC 2 0 0, t2mem t2SB (by t2eq),
        ⟨l / (1 - l), div_pos hl0 (by linarith), t2mem t2SC (by t2eq)⟩, ⟨1, one_pos, t2mem t2SA (by t2eq)⟩⟩

theorem t2_cornerB : ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - pB‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  have hl0' : l ≠ 0 := hl0.ne'
  have c0 : 0 < cr2 (pC - pB) (pA - pB) := t6
  have c1 : 0 < cr2 (pA - pB) (gm 2 0 0 pE - pB) := by
    have e : cr2 (pA - pB) (gm 2 0 0 pE - pB) = cr2 (pB - pA) (pE - pA) := by t2cr
    rw [e]; exact t3
  have c2 : 0 < cr2 (gm 2 0 0 pE - pB) (pC - pB) := by
    have e : (1 - l) * cr2 (gm 2 0 0 pE - pB) (pC - pB) = l * cr2 (pD - pC) (pE - pC) := by t2cr
    nlinarith [mul_pos hl0 t7]
  apply chart_cover (n := 2) ![pC - pB, pA - pB, gm 2 0 0 pE - pB]
  · intro j; fin_cases j
    · exact c0
    · exact c1
    · exact c2
  · intro d; exact dir3 c0 c1 c2 d
  · intro j; fin_cases j
    · exact ⟨t2PC a2 b1 b2 l 0 0 0, t2PC_sub_W hH 0 0 0, convex_t2PC 0 0 0, t2mem t2SB (by t2eq),
        ⟨1, one_pos, t2mem t2SC (by t2eq)⟩, ⟨1, one_pos, t2mem t2SA (by t2eq)⟩⟩
    · exact ⟨t2PC a2 b1 b2 l 2 0 0, t2PC_sub_W hH 2 0 0, convex_t2PC 2 0 0, t2mem t2SA (by t2eq),
        ⟨1, one_pos, t2mem t2SB (by t2eq)⟩, ⟨1, one_pos, t2mem t2SE (by t2eq)⟩⟩
    · exact ⟨t2PC a2 b1 b2 l 3 0 0, t2PC_sub_W hH 3 0 0, convex_t2PC 3 0 0, t2mem t2SD (by t2eq),
        ⟨1, one_pos, t2mem t2SC (by t2eq)⟩, ⟨(1 - l) / l, div_pos (by linarith) hl0, t2mem t2SE (by t2eq)⟩⟩

theorem t2_cornerD : ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - pD‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc
  have hl1' : (1 : ℝ) - l ≠ 0 := by linarith
  have c0 : 0 < cr2 (pE - pD) (pC - pD) := t12
  have c1 : 0 < cr2 (pC - pD) (gm 1 (-1) 0 pB - pD) := by
    have e : cr2 (pC - pD) (gm 1 (-1) 0 pB - pD) = cr2 (pB - pA) (pE - pA) := by t2cr
    rw [e]; exact t3
  have c2 : 0 < cr2 (gm 1 (-1) 0 pB - pD) (pE - pD) := by
    have e : l * cr2 (gm 1 (-1) 0 pB - pD) (pE - pD) = (1 - l) * cr2 (pB - pA) (pC - pA) := by t2cr
    nlinarith [mul_pos (by linarith : (0 : ℝ) < 1 - l) t1]
  apply chart_cover (n := 2) ![pE - pD, pC - pD, gm 1 (-1) 0 pB - pD]
  · intro j; fin_cases j
    · exact c0
    · exact c1
    · exact c2
  · intro d; exact dir3 c0 c1 c2 d
  · intro j; fin_cases j
    · exact ⟨t2PC a2 b1 b2 l 0 0 0, t2PC_sub_W hH 0 0 0, convex_t2PC 0 0 0, t2mem t2SD (by t2eq),
        ⟨1, one_pos, t2mem t2SE (by t2eq)⟩, ⟨1, one_pos, t2mem t2SC (by t2eq)⟩⟩
    · exact ⟨t2PC a2 b1 b2 l 1 (-1) 0, t2PC_sub_W hH 1 (-1) 0, convex_t2PC 1 (-1) 0, t2mem t2SA (by t2eq),
        ⟨1, one_pos, t2mem t2SE (by t2eq)⟩, ⟨1, one_pos, t2mem t2SB (by t2eq)⟩⟩
    · exact ⟨t2PC a2 b1 b2 l 3 0 (-1), t2PC_sub_W hH 3 0 (-1), convex_t2PC 3 0 (-1), t2mem t2SB (by t2eq),
        ⟨1, one_pos, t2mem t2SA (by t2eq)⟩, ⟨l / (1 - l), div_pos hl0 (by linarith), t2mem t2SC (by t2eq)⟩⟩

theorem t2_edgeAB {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (pA + t • (pB - pA))‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  have hc' := hc
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc'
  refine edge_chart (P := t2PC a2 b1 b2 l 0 0 0) (N := t2PC a2 b1 b2 l 2 0 0) (Z := gm 2 0 0 pD) hc
    (t2PC_sub_W hH 0 0 0) (convex_t2PC 0 0 0) (t2mem t2SA (by t2eq)) (t2mem t2SB (by t2eq)) (t2mem t2SC (by t2eq))
    (t2mem t2SD (by t2eq)) (t2mem t2SE (by t2eq)) (t2PC_sub_W hH 2 0 0) (convex_t2PC 2 0 0)
    (t2mem t2SB (by t2eq)) (t2mem t2SA (by t2eq)) (t2mem t2SD (by t2eq)) ?_ ht0 ht1
  have e : cr2 (pB - pA) (gm 2 0 0 pD - pA) = -cr2 (pB - pA) (pD - pA) := by t2cr
  rw [e]; linarith [t2, t3, t4]

theorem t2_edgeCD {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (pC + t • (pD - pC))‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  have hc' := hc
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc'
  refine edge_chart (P := t2PC a2 b1 b2 l 0 0 0) (N := t2PC a2 b1 b2 l 1 (-1) 0) (Z := gm 1 (-1) 0 pB) hc.rot.rot
    (t2PC_sub_W hH 0 0 0) (convex_t2PC 0 0 0) (t2mem t2SC (by t2eq)) (t2mem t2SD (by t2eq)) (t2mem t2SE (by t2eq))
    (t2mem t2SA (by t2eq)) (t2mem t2SB (by t2eq)) (t2PC_sub_W hH 1 (-1) 0) (convex_t2PC 1 (-1) 0)
    (t2mem t2SE (by t2eq)) (t2mem t2SA (by t2eq)) (t2mem t2SB (by t2eq)) ?_ ht0 ht1
  have e : cr2 (pD - pC) (gm 1 (-1) 0 pB - pC) = -cr2 (pB - pA) (pE - pA) := by t2cr
  rw [e]; linarith [t2, t3, t4]

theorem t2_edgeEA {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (pE + t • (pA - pE))‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  have hc' := hc
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc'
  refine edge_chart (P := t2PC a2 b1 b2 l 0 0 0) (N := t2PC a2 b1 b2 l 1 0 0) (Z := gm 1 0 0 pB) hc.rot.rot.rot.rot
    (t2PC_sub_W hH 0 0 0) (convex_t2PC 0 0 0) (t2mem t2SE (by t2eq)) (t2mem t2SA (by t2eq)) (t2mem t2SB (by t2eq))
    (t2mem t2SC (by t2eq)) (t2mem t2SD (by t2eq)) (t2PC_sub_W hH 1 0 0) (convex_t2PC 1 0 0)
    (t2mem t2SC (by t2eq)) (t2mem t2SD (by t2eq)) (t2mem t2SB (by t2eq)) ?_ ht0 ht1
  have e : cr2 (pA - pE) (gm 1 0 0 pB - pE) = -cr2 (pC - pB) (pD - pB) := by t2cr
  rw [e]; linarith [t2, t3, t4]

/-- the line through `B`, `C`, `D'`: `P` and `g⁻¹ P` on one side, `s g P` and `s g g P` on the other -/
theorem t2_lineBC {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (pB + t • (pDp - pB))‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  have hc' := hc
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc'
  have hL : 0 < cr2 (pDp - pB) (pD - pB) := by
    have e : l * cr2 (pDp - pB) (pD - pB) = cr2 (pC - pB) (pD - pB) := by t2cr
    by_contra hn; push Not at hn; nlinarith [mul_nonpos_of_nonneg_of_nonpos hl0.le hn]
  have hR : cr2 (pDp - pB) (gm 3 0 0 pA - pB) < 0 := by
    have e : l * cr2 (pDp - pB) (gm 3 0 0 pA - pB) = -cr2 (pC - pB) (pD - pB) := by t2cr
    by_contra hn; push Not at hn; nlinarith [mul_nonneg hl0.le hn]
  exact line_chart (L := pD) (R := gm 3 0 0 pA) (Q1 := t2PC a2 b1 b2 l 0 0 0) (Q2 := t2PC a2 b1 b2 l 1 (-1) 0)
    (R1 := t2PC a2 b1 b2 l 3 0 0) (R2 := t2PC a2 b1 b2 l 2 (-1) 0) (m := 1 - l) hl0 hl1 (by linarith) (by linarith)
    ht0 ht1 hL hR (t2PC_sub_W hH 0 0 0) (t2PC_sub_W hH 1 (-1) 0) (t2PC_sub_W hH 3 0 0) (t2PC_sub_W hH 2 (-1) 0)
    (convex_t2PC 0 0 0) (convex_t2PC 1 (-1) 0) (convex_t2PC 3 0 0) (convex_t2PC 2 (-1) 0)
    (t2mem t2SB (by t2eq)) (t2mem t2SC (by t2eq)) (t2mem t2SD (by t2eq))
    (t2mem t2SE (by t2eq)) (t2mem t2SD (by t2eq)) (t2mem t2SA (by t2eq))
    (t2mem t2SD (by t2eq)) (t2mem t2SE (by t2eq)) (t2mem t2SA (by t2eq))
    (t2mem t2SC (by t2eq)) (t2mem t2SB (by t2eq)) (t2mem t2SD (by t2eq))

/-- the line through `D`, `E`: the image of the line through `B`, `C`, `D'` under `g` -/
theorem t2_lineDE {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - (gm 1 0 0 pB + t • (pD - gm 1 0 0 pB))‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  have hc' := hc
  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc'
  have hL : 0 < cr2 (pD - gm 1 0 0 pB) (gm 2 0 (-1) pA - gm 1 0 0 pB) := by
    have e : l * cr2 (pD - gm 1 0 0 pB) (gm 2 0 (-1) pA - gm 1 0 0 pB) = cr2 (pC - pB) (pD - pB) := by t2cr
    by_contra hn; push Not at hn; nlinarith [mul_nonpos_of_nonneg_of_nonpos hl0.le hn]
  have hR : cr2 (pD - gm 1 0 0 pB) (pA - gm 1 0 0 pB) < 0 := by
    have e : l * cr2 (pD - gm 1 0 0 pB) (pA - gm 1 0 0 pB) = -cr2 (pC - pB) (pD - pB) := by t2cr
    by_contra hn; push Not at hn; nlinarith [mul_nonneg hl0.le hn]
  exact line_chart (L := gm 2 0 (-1) pA) (R := pA) (Q1 := t2PC a2 b1 b2 l 2 0 (-1)) (Q2 := t2PC a2 b1 b2 l 3 0 (-1))
    (R1 := t2PC a2 b1 b2 l 1 0 0) (R2 := t2PC a2 b1 b2 l 0 0 0) (l := 1 - l) (m := l) (by linarith) (by linarith)
    hl0 hl1 ht0 ht1 hL hR (t2PC_sub_W hH 2 0 (-1)) (t2PC_sub_W hH 3 0 (-1)) (t2PC_sub_W hH 1 0 0)
    (t2PC_sub_W hH 0 0 0) (convex_t2PC 2 0 (-1)) (convex_t2PC 3 0 (-1)) (convex_t2PC 1 0 0) (convex_t2PC 0 0 0)
    (t2mem t2SD (by t2eq)) (t2mem t2SE (by t2eq)) (t2mem t2SA (by t2eq))
    (t2mem t2SC (by t2eq)) (t2mem t2SB (by t2eq)) (t2mem t2SD (by t2eq))
    (t2mem t2SB (by t2eq)) (t2mem t2SC (by t2eq)) (t2mem t2SD (by t2eq))
    (t2mem t2SE (by t2eq)) (t2mem t2SD (by t2eq)) (t2mem t2SA (by t2eq))

set_option maxHeartbeats 2000000 in
/-- **every point of the base pentagon has a ball in the union** -/
theorem t2_chart {y : ℝ × ℝ} (hy : y ∈ convexHull ℝ (t2S a2 b1 b2 l)) :
    ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - y‖ < ε → y' ∈ t2W a2 b1 b2 l H := by
  obtain ⟨w0, w1, w2, w3, w4, h0, h1, h2, h3, h4, hs, rfl⟩ := hull5_weights hy
  have pos : ∀ w : ℝ, 0 ≤ w → w ≠ 0 → 0 < w := fun w h hw => lt_of_le_of_ne h (Ne.symm hw)
  by_cases cAB : w2 = 0 ∧ w3 = 0 ∧ w4 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := cAB
    by_cases k1 : w1 = 0
    · subst k1
      have : w0 = 1 := by linarith
      subst this
      refine ball_center ?_ (t2_cornerA hl0 hl1 hH hc)
      ext <;> simp
    by_cases k0 : w0 = 0
    · subst k0
      have : w1 = 1 := by linarith
      subst this
      refine ball_center ?_ (t2_cornerB hl0 hl1 hH hc)
      ext <;> simp
    have : w0 = 1 - w1 := by linarith
    subst this
    refine ball_center ?_ (t2_edgeAB hl0 hl1 hH hc (pos w1 h1 k1) (by
      have := pos _ h0 k0; linarith))
    ext <;> simp <;> ring
  by_cases cBC : w3 = 0 ∧ w4 = 0 ∧ w0 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := cBC
    have k2 : 0 < w2 := pos w2 h2 (fun h => cAB ⟨h, rfl, rfl⟩)
    have : w1 = 1 - w2 := by linarith
    subst this
    refine ball_center ?_ (t2_lineBC hl0 hl1 hH hc (t := w2 * l) (mul_pos k2 hl0) (by nlinarith))
    ext <;> simp [t2B, t2C, t2Dp] <;> ring
  by_cases cCD : w4 = 0 ∧ w0 = 0 ∧ w1 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := cCD
    have k3 : 0 < w3 := pos w3 h3 (fun h => cBC ⟨h, rfl, rfl⟩)
    by_cases k2 : w2 = 0
    · subst k2
      have : w3 = 1 := by linarith
      subst this
      refine ball_center ?_ (t2_cornerD hl0 hl1 hH hc)
      ext <;> simp
    have : w2 = 1 - w3 := by linarith
    subst this
    refine ball_center ?_ (t2_edgeCD hl0 hl1 hH hc k3 (by
      have := pos _ h2 k2; linarith))
    ext <;> simp <;> ring
  by_cases cDE : w0 = 0 ∧ w1 = 0 ∧ w2 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := cDE
    have k4 : 0 < w4 := pos w4 h4 (fun h => cCD ⟨h, rfl, rfl⟩)
    have : w3 = 1 - w4 := by linarith
    subst this
    refine ball_center ?_ (t2_lineDE hl0 hl1 hH hc (t := 1 - w4 * (1 - l)) (by nlinarith) (by nlinarith))
    ext <;> simp [t2map, t2B, t2D, t2E, t2e1, t2e2, t2c1, t2c2] <;> ring
  by_cases cEA : w1 = 0 ∧ w2 = 0 ∧ w3 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := cEA
    have k0 : 0 < w0 := pos w0 h0 (fun h => cDE ⟨h, rfl, rfl⟩)
    have k4 : 0 < w4 := pos w4 h4 (fun h => cAB ⟨rfl, rfl, h⟩)
    have : w4 = 1 - w0 := by linarith
    subst this
    refine ball_center ?_ (t2_edgeEA hl0 hl1 hH hc k0 (by linarith))
    ext <;> simp <;> ring
  -- inside: no side carries the point
  have e3 : ∀ a b c : ℝ, 0 ≤ a → 0 ≤ b → 0 ≤ c → ¬ (a = 0 ∧ b = 0 ∧ c = 0) → 0 < a ∨ 0 < b ∨ 0 < c := by
    intro a b c ha hb hc' h
    by_contra hn
    push Not at hn
    exact h ⟨le_antisymm hn.1 ha, le_antisymm hn.2.1 hb, le_antisymm hn.2.2 hc'⟩
  refine int_chart hc (t2PC_sub_W hH 0 0 0) (convex_t2PC 0 0 0) (t2mem t2SA (by t2eq)) (t2mem t2SB (by t2eq))
    (t2mem t2SC (by t2eq)) (t2mem t2SD (by t2eq)) (t2mem t2SE (by t2eq)) h0 h1 h2 h3 h4 hs ?_
    (e3 _ _ _ h2 h3 h4 cAB) (e3 _ _ _ h3 h4 h0 cBC) (e3 _ _ _ h4 h0 h1 cCD) (e3 _ _ _ h0 h1 h2 cDE)
    (e3 _ _ _ h1 h2 h3 cEA)
  exact ⟨_, hy, by ext <;> simp [t2map, t2e1, t2e2, t2c1, t2c2]⟩

/-! ## The tiling -/

theorem t2_open : ∀ z ∈ t2U a2 b1 b2 l H, ∃ ε > 0, Metric.ball z ε ⊆ t2U a2 b1 b2 l H := by
  intro z hz
  obtain ⟨k, hk⟩ := mem_iUnion.1 hz
  obtain ⟨x, hx⟩ := mem_iUnion.1 hk
  obtain ⟨_, ⟨v0, hv0, rfl⟩, rfl⟩ := Set.mem_vadd_set.1 hx
  obtain ⟨hp, -, -⟩ := prism_proj hH.le hv0
  obtain ⟨ε, hε, hb⟩ := t2_chart hl0 hl1 hH hc hp
  have hball : Metric.ball v0 ε ⊆ t2U a2 b1 b2 l H :=
    ball_of_column (W := t2W a2 b1 b2 l H) (fun w hw => hw w rfl) hb rfl
  refine ⟨ε, hε, fun w hw => ?_⟩
  set u := (t2cell a2 b1 b2 k).symm (w - latR (t2b a2 b2 H) x) with hu
  have hw' : w = latR (t2b a2 b2 H) x +ᵥ t2cell a2 b1 b2 k u := by
    rw [hu, AffineIsometryEquiv.apply_symm_apply, vadd_eq_add]; abel
  have hu' : u ∈ Metric.ball v0 ε := by
    rw [Metric.mem_ball, ← (t2cell a2 b1 b2 k).dist_map, hu, AffineIsometryEquiv.apply_symm_apply]
    rw [Metric.mem_ball, vadd_eq_add] at hw
    calc dist (w - latR (t2b a2 b2 H) x) (t2cell a2 b1 b2 k v0)
        = dist (w - latR (t2b a2 b2 H) x) (latR (t2b a2 b2 H) x + t2cell a2 b1 b2 k v0 - latR (t2b a2 b2 H) x) := by
          rw [add_sub_cancel_left]
      _ = dist w (latR (t2b a2 b2 H) x + t2cell a2 b1 b2 k v0) := dist_sub_right _ _ _
      _ < ε := hw
  rw [hw']
  exact t2U_inv k x (hball hu')

theorem t2_vol : ∑ k, volume (t2cell a2 b1 b2 k '' goldberg7II a2 b1 b2 l H) ≤
    ENNReal.ofReal |rdet (t2b a2 b2 H 0) (t2b a2 b2 H 1) (t2b a2 b2 H 2)| := by
  have hpos : 0 < a2 + b2 := by
    obtain ⟨t1, -, -, -, -, -, -, t8, -, t10, -⟩ := hc
    have h2 : 0 < cr2 (pC - pA) (pD - pA) := by
      have e : cr2 (pC - pA) (pD - pA) = cr2 (pD - pC) (pA - pC) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e]; exact t8
    have h3 : 0 < cr2 (pD - pA) (pE - pA) := by
      have e : cr2 (pD - pA) (pE - pA) = cr2 (pE - pD) (pA - pD) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e]; exact t10
    have := t2_area (a2 := a2) (b1 := b1) (b2 := b2) (l := l)
    linarith
  have hv := prism5_volume_le hc hH
  rw [t2_area] at hv
  simp only [Fin.sum_univ_four, volume_isometry_image]
  unfold goldberg7II t2S
  rw [t2_rdet, abs_of_pos (by positivity)]
  calc _ ≤ ENNReal.ofReal (2 * (a2 + b2) * H / 2) + ENNReal.ofReal (2 * (a2 + b2) * H / 2) +
        ENNReal.ofReal (2 * (a2 + b2) * H / 2) + ENNReal.ofReal (2 * (a2 + b2) * H / 2) := by gcongr
    _ = ENNReal.ofReal (4 * (a2 + b2) * H) := by
        rw [← ENNReal.ofReal_add (by positivity) (by positivity), ← ENNReal.ofReal_add (by positivity) (by positivity),
          ← ENNReal.ofReal_add (by positivity) (by positivity)]
        congr 1; ring

/-- **Goldberg's 7-II fills space**: the right prism over every convex type-2 pentagon (normal form, `0 < l < 1`) -/
theorem goldberg7II_fillsSpace : FillsSpace (goldberg7II a2 b1 b2 l H) := by
  have hb : rdet (t2b a2 b2 H 0) (t2b a2 b2 H 1) (t2b a2 b2 H 2) ≠ 0 := by
    rw [t2_rdet]
    obtain ⟨t1, -, -, -, -, -, -, t8, -, t10, -⟩ := hc
    have h2 : 0 < cr2 (pC - pA) (pD - pA) := by
      have e : cr2 (pC - pA) (pD - pA) = cr2 (pD - pC) (pA - pC) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e]; exact t8
    have h3 : 0 < cr2 (pD - pA) (pE - pA) := by
      have e : cr2 (pD - pA) (pE - pA) = cr2 (pE - pD) (pA - pD) := by simp only [cr2, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e]; exact t10
    have := t2_area (a2 := a2) (b1 := b1) (b2 := b2) (l := l)
    have : 0 < a2 + b2 := by linarith
    positivity
  have hS : (t2S a2 b1 b2 l).Finite := by simp [t2S]
  have hfin : (liftP 0 '' t2S a2 b1 b2 l ∪ liftP H '' t2S a2 b1 b2 l).Finite := (hS.image _).union (hS.image _)
  refine ⟨_, _, tiling_of_local_cover (b := t2b a2 b2 H) hb (hfin.isCompact_convexHull (𝕜 := ℝ)) (convex_convexHull ℝ _)
    ⟨_, subset_convexHull ℝ _ (Or.inl (mem_image_of_mem _ t2SA))⟩ (t2cell a2 b1 b2) (t2_open hl0 hl1 hH hc)
    (t2_vol hl0 hl1 hH hc)⟩

end P7II

/-- **the hypotheses are met**: the member `a₂ = 1`, `b₁ = -1/2`, `b₂ = 3`, `l = 1/2` is strictly convex -/
theorem t2_member : ConvexPos5 (t2A 1 (-1/2) 3 (1/2)) (t2B 1 (-1/2) 3 (1/2)) (t2C 1 (-1/2) 3 (1/2)) (t2D 1 (-1/2) 3 (1/2))
    (t2E 1 (-1/2) 3 (1/2)) := by
  unfold ConvexPos5
  simp only [t2A, t2B, t2C, t2D, t2E, cr2, Prod.fst_sub, Prod.snd_sub]
  norm_num

example : FillsSpace (goldberg7II 1 (-1/2) 3 (1/2) 1) :=
  goldberg7II_fillsSpace (by norm_num) (by norm_num) one_pos t2_member


end GoldbergRevisited
