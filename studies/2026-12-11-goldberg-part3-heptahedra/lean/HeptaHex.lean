module

public import GoldbergRevisited.HexaHouse
public import GoldbergRevisited.HeptaHalf

@[expose] public section

/-!
# Halves of hexagonal and pentagonal prisms: Goldberg's 7-XI, 7-XII, 7-XII-0 and 7-X

M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) §4 and the table: "A space-filling hexagonal
prism, which has an axis parallel to two edges of the base, can be cut into two congruent truncated prisms of seven
faces"; 7-XII and 7-XII-0 (ungulae) are halves of a hexagonal prism too.

The base is the hexagon `(0, ±(b + c))`, `(±w, ±b)` (`w, b, c > 0`): every convex hexagon with a centre and a mirror
line through two corners (it then has the perpendicular mirror through two edge midpoints as well). The prism has
lateral vector `(dx, 0, L)` (right for `dx = 0`).

* `hexQ_fillsSpace`: the prism fills space. It holds the house prism of 6-XVIII and that prism's point reflection
  (they meet in the plane `y = 0`), so its volume is at least the covolume of the 6-XVIII lattice, whose slabs hold it.
* `hexHalfA_fillsSpace`: the half-turn about the axis through the centre parallel to `y` (to the edges `x = ±w`) maps
  the prism to itself, so every plane through that axis cuts it into two halves that fill space. Goldberg's 7-XI is
  the member through a bottom edge `x = -w` and the opposite top edge (`goldberg7XI`).
* `hexHalfB_fillsSpace`: for the right prism, the same for the axis through the centre parallel to `x` (through the
  midpoints of the edges `x = ±w`); 7-XII is the member through the points `(±w, -t, 0)`, `(±w, t, L)` with
  `0 < t < b`, and 7-XII-0 the one with `t = b` (`goldberg7XII`).

* `houseHalf_fillsSpace`: the house prism of 6-XVIII has the same half-turn; every plane through its axis halves it
  into space-fillers. Goldberg's 7-X is the member meeting both pentagons (`goldberg7X`).

The face counts (7 faces; 15, 15, 13 and 15 edges) are checked on the exact pieces outside Lean.
-/

namespace GoldbergRevisited

open Set MeasureTheory

theorem mem_hull_of_eq {S : Set Space} {v p : Space} (hp : p ∈ S) (h : v = p) : v ∈ convexHull ℝ S :=
  h ▸ subset_convexHull ℝ S hp

theorem mid_mem_hull {S : Set Space} {v p q : Space} (hp : p ∈ S) (hq : q ∈ S)
    (h : v = (1 / 2 : ℝ) • p + (1 / 2 : ℝ) • q) : v ∈ convexHull ℝ S := by
  rw [h]
  exact convex_convexHull ℝ S (subset_convexHull ℝ S hp) (subset_convexHull ℝ S hq) (by norm_num) (by norm_num)
    (by norm_num)

section Hex

variable (w b c L dx : ℝ)

/-- the twelve corners of the hexagonal prism -/
def hexPts : Set Space :=
  {!₂[0, b + c, 0], !₂[w, b, 0], !₂[w, -b, 0], !₂[0, -(b + c), 0], !₂[-w, -b, 0], !₂[-w, b, 0],
    !₂[dx, b + c, L], !₂[w + dx, b, L], !₂[w + dx, -b, L], !₂[dx, -(b + c), L], !₂[-w + dx, -b, L],
    !₂[-w + dx, b, L]}

/-- the hexagonal prism over `(0, ±(b + c))`, `(±w, ±b)` with lateral vector `(dx, 0, L)` -/
def hexQ : Set Space := convexHull ℝ (hexPts w b c L dx)

theorem hexPts_finite : (hexPts w b c L dx).Finite := by unfold hexPts; exact Set.toFinite _

theorem isCompact_hexQ : IsCompact (hexQ w b c L dx) :=
  (hexPts_finite w b c L dx).isCompact_convexHull (𝕜 := ℝ)

theorem convex_hexQ : Convex ℝ (hexQ w b c L dx) := convex_convexHull ℝ _

def halfTurnX : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]]

theorem halfTurnX_ortho : OrthoR halfTurnX := by
  simp only [OrthoR, halfTurnX]; norm_num

/-- picks the listed point equal to the goal's point -/
macro "pick_pt" : tactic => `(tactic| (
  simp only [hexPts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp [isoR_coord, halfTurnY, halfTurnX, negI, dL] <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp [isoR_coord, halfTurnY, halfTurnX, negI, dL] <;> ring1)))

variable {w b c L}

theorem hexQ_box (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) :
    hexQ w b c L dx ⊆ (houseH dx hw hb hc hL).box := by
  apply convexHull_min _ (HexData.convex_box _)
  intro v hv
  simp only [hexPts, mem_insert_iff, mem_singleton_iff] at hv
  simp only [HexData.box, mem_iInter]
  intro i
  rw [mem_slab, abs_le]
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> fin_cases i <;>
    refine ⟨?_, ?_⟩ <;> simp [houseH, inner3] <;> (try field_simp) <;> nlinarith [mul_pos hb hc]

/-- the house prism of 6-XVIII lies in the hexagonal prism -/
theorem houseQ_sub_hexQ : convexHull ℝ (houseQpts w b c L dx) ⊆ hexQ w b c L dx := by
  apply convexHull_min _ (convex_hexQ _ _ _ _ _)
  intro v hv
  unfold hexQ
  simp only [houseQpts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact mid_mem_hull (p := !₂[w, b, 0]) (q := !₂[w, -b, 0]) (by pick_pt) (by pick_pt)
      (by ext i; fin_cases i <;> simp <;> ring)
  · exact mem_hull_of_eq (p := !₂[w, b, 0]) (by pick_pt) rfl
  · exact mem_hull_of_eq (p := !₂[0, b + c, 0]) (by pick_pt) rfl
  · exact mem_hull_of_eq (p := !₂[-w, b, 0]) (by pick_pt) rfl
  · exact mid_mem_hull (p := !₂[-w, b, 0]) (q := !₂[-w, -b, 0]) (by pick_pt) (by pick_pt)
      (by ext i; fin_cases i <;> simp <;> ring)
  · exact mid_mem_hull (p := !₂[w + dx, b, L]) (q := !₂[w + dx, -b, L]) (by pick_pt) (by pick_pt)
      (by ext i; fin_cases i <;> simp <;> ring)
  · exact mem_hull_of_eq (p := !₂[w + dx, b, L]) (by pick_pt) rfl
  · exact mem_hull_of_eq (p := !₂[dx, b + c, L]) (by pick_pt) rfl
  · exact mem_hull_of_eq (p := !₂[-w + dx, b, L]) (by pick_pt) rfl
  · exact mid_mem_hull (p := !₂[-w + dx, b, L]) (q := !₂[-w + dx, -b, L]) (by pick_pt) (by pick_pt)
      (by ext i; fin_cases i <;> simp <;> ring)

/-- the point reflection in the centre maps the hexagonal prism into itself -/
theorem houseRho_hexQ : houseRho L dx '' hexQ w b c L dx ⊆ hexQ w b c L dx := by
  rw [hexQ, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [hexPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [hexPts, houseRho] <;> pick_pt

theorem hexQ_volume (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) :
    ENNReal.ofReal (2 * w * L * (2 * b + c)) ≤ volume (hexQ w b c L dx) := by
  have hQ := houseQ_volume dx hw hb hc hL
  rw [houseQ_eq] at hQ
  set Q := convexHull ℝ (houseQpts w b c L dx)
  have hsub : Q ∪ houseRho L dx '' Q ⊆ hexQ w b c L dx :=
    union_subset (houseQ_sub_hexQ dx) ((image_mono (houseQ_sub_hexQ dx)).trans (houseRho_hexQ dx))
  have hmeas : NullMeasurableSet (houseRho L dx '' Q) volume := by
    rw [houseRho, image_hull]
    exact ((houseQpts_finite w b c L dx).image _).isCompact_convexHull (𝕜 := ℝ) |>.isClosed.measurableSet.nullMeasurableSet
  have hU : volume (Q ∪ houseRho L dx '' Q) = volume Q + volume Q := by
    rw [measure_union₀ hmeas (houseQ_rho_null dx hb hc)]
    rw [houseRho, volume_negI_image]
  refine le_trans ?_ (measure_mono hsub)
  rw [hU, show 2 * w * L * (2 * b + c) = w * L * (2 * b + c) + w * L * (2 * b + c) by ring,
    ENNReal.ofReal_add (by positivity) (by positivity)]
  gcongr

/-- **the hexagonal prism fills space** (by the lattice of 6-XVIII) -/
theorem hexQ_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) : FillsSpace (hexQ w b c L dx) := by
  have hdet := houseH_det dx hw hb hc hL
  refine (houseH dx hw hb hc hL).fillsSpace (m := 1) (by rw [hdet]; positivity) (isCompact_hexQ _ _ _ _ _)
    (convex_hexQ _ _ _ _ _) ![AffineIsometryEquiv.refl ℝ Space] ?_ ?_ ?_
  · intro k; fin_cases k; simpa using hexQ_box dx hw hb hc hL
  · intro k k' hkk; exact absurd (Subsingleton.elim k k') hkk
  · rw [hdet, Fin.sum_univ_one, abs_of_pos (by positivity)]
    simpa using hexQ_volume dx hw hb hc hL

/-! ## The half-turn about the axis parallel to the edges `x = ±w`: 7-XI -/

/-- the half-turn `z ↦ (dx - x, y, L - z)` -/
noncomputable def sigA (L dx : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR halfTurnY halfTurnY_ortho (dL L dx)

theorem sigA_sigA (z : Space) : sigA L dx (sigA L dx z) = z := by
  ext i; fin_cases i <;> simp [sigA, isoR_coord, halfTurnY, dL]

theorem sigA_hexQ_sub : sigA L dx '' hexQ w b c L dx ⊆ hexQ w b c L dx := by
  rw [hexQ, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [hexPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [hexPts, sigA] <;> pick_pt

theorem image_eq_of_invol {σ : Space ≃ᵃⁱ[ℝ] Space} {Q : Set Space} (hσ : ∀ z, σ (σ z) = z) (h : σ '' Q ⊆ Q) :
    σ '' Q = Q :=
  h.antisymm fun z hz => ⟨σ z, h ⟨z, hz, rfl⟩, hσ z⟩

/-- **every plane through the axis parallel to `y` halves the prism into space-fillers** -/
theorem hexHalfA_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) {n₁ n₃ d : ℝ}
    (hn : ¬ (n₁ = 0 ∧ n₃ = 0)) (hd : 2 * d = n₁ * dx + n₃ * L) :
    FillsSpace (hexQ w b c L dx ∩ {z | inner ℝ (!₂[n₁, 0, n₃] : Space) z ≤ d}) := by
  refine fillsSpace_half (hexQ_fillsSpace dx hw hb hc hL) (isCompact_hexQ _ _ _ _ _) (convex_hexQ _ _ _ _ _)
    (sigA L dx) (image_eq_of_invol (sigA_sigA dx) (sigA_hexQ_sub dx)) (sigA_sigA dx) ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, sigA, isoR_coord, halfTurnY, dL]; linear_combination (-1 : ℝ) * hd

variable (w b c L)

/-- **Goldberg's 7-XI**: the half of the hexagonal prism cut by the plane through the bottom edge at `x = -w` and the
top edge at `x = w + dx` (the half holding the top face) -/
def goldberg7XI : Set Space := hexQ w b c L dx ∩ {z | inner ℝ (!₂[L, 0, -(2 * w + dx)] : Space) z ≤ -(w * L)}

variable {w b c L}

theorem goldberg7XI_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) :
    FillsSpace (goldberg7XI w b c L dx) :=
  hexHalfA_fillsSpace dx hw hb hc hL (fun h => hL.ne' h.1) (by ring)

end Hex

/-! ## The half-turn about the axis through the midpoints of the edges `x = ±w` (right prism): 7-XII, 7-XII-0 -/

section HexB

variable {w b c L : ℝ}

/-- the half-turn `z ↦ (x, -y, L - z)` -/
noncomputable def sigB (L : ℝ) : Space ≃ᵃⁱ[ℝ] Space := isoR halfTurnX halfTurnX_ortho (dL L 0)

theorem sigB_sigB (z : Space) : sigB L (sigB L z) = z := by
  ext i; fin_cases i <;> simp [sigB, isoR_coord, halfTurnX, dL]

theorem sigB_hexQ_sub : sigB L '' hexQ w b c L 0 ⊆ hexQ w b c L 0 := by
  rw [hexQ, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [hexPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [hexPts, sigB] <;> pick_pt

/-- **every plane through the axis parallel to `x` halves the right prism into space-fillers** -/
theorem hexHalfB_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) {n₂ n₃ d : ℝ}
    (hn : ¬ (n₂ = 0 ∧ n₃ = 0)) (hd : 2 * d = n₃ * L) :
    FillsSpace (hexQ w b c L 0 ∩ {z | inner ℝ (!₂[0, n₂, n₃] : Space) z ≤ d}) := by
  refine fillsSpace_half (hexQ_fillsSpace 0 hw hb hc hL) (isCompact_hexQ _ _ _ _ _) (convex_hexQ _ _ _ _ _)
    (sigB L) (image_eq_of_invol sigB_sigB sigB_hexQ_sub) sigB_sigB ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 1) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, sigB, isoR_coord, halfTurnX, dL]; linear_combination (-1 : ℝ) * hd

variable (w b c L)

/-- **Goldberg's 7-XII** (`0 < t < b`) and **7-XII-0** (`t = b`): the half of the right hexagonal prism cut by the plane
through `(±w, -t, 0)` and `(±w, t, L)` -/
def goldberg7XII (t : ℝ) : Set Space := hexQ w b c L 0 ∩ {z | inner ℝ (!₂[0, L, -(2 * t)] : Space) z ≤ -(t * L)}

variable {w b c L}

/-- for every `t` (Goldberg's members are `0 < t ≤ b`) -/
theorem goldberg7XII_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) (t : ℝ) :
    FillsSpace (goldberg7XII w b c L t) :=
  hexHalfB_fillsSpace hw hb hc hL (fun h => hL.ne' h.1) (by ring)

end HexB

/-! ## Halves of the house prism of 6-XVIII by planes through its axis: 7-X (and 7-I-s for Type 1) -/

section HouseHalf

variable {w b c L : ℝ} (dx : ℝ)

theorem sigA_houseQ_sub :
    sigA L dx '' convexHull ℝ (houseQpts w b c L dx) ⊆ convexHull ℝ (houseQpts w b c L dx) := by
  rw [image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [houseQpts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [houseQpts, sigA] <;> pick_pt

/-- **every plane through the axis of the house prism parallel to its walls halves it into space-fillers** -/
theorem houseHalf_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) {n₁ n₃ d : ℝ}
    (hn : ¬ (n₁ = 0 ∧ n₃ = 0)) (hd : 2 * d = n₁ * dx + n₃ * L) :
    FillsSpace (convexHull ℝ (houseQpts w b c L dx) ∩ {z | inner ℝ (!₂[n₁, 0, n₃] : Space) z ≤ d}) := by
  have hQ := houseQ_fillsSpace dx hw hb hc hL
  rw [houseQ_eq] at hQ
  refine fillsSpace_half hQ ((houseQpts_finite w b c L dx).isCompact_convexHull (𝕜 := ℝ)) (convex_convexHull ℝ _)
    (sigA L dx) (image_eq_of_invol (sigA_sigA dx) (sigA_houseQ_sub dx)) (sigA_sigA dx) ?_ d ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, sigA, isoR_coord, halfTurnY, dL]; linear_combination (-1 : ℝ) * hd

variable (w b c L)

/-- **Goldberg's 7-X** (for `m w > L / 2`, the plane meeting the two ends of the prism): the half of the house prism
below the plane `z - L/2 = m (x - dx/2)` through its axis (for `0 < m w < L / 2` the plane meets the five lateral
edges and the half is a truncated pentagonal prism, Goldberg's 7-I-s for this Type 1 pentagon) -/
def goldberg7X (m : ℝ) : Set Space :=
  convexHull ℝ (houseQpts w b c L dx) ∩ {z | inner ℝ (!₂[-m, 0, 1] : Space) z ≤ L / 2 - m * dx / 2}

variable {w b c L}

/-- for every slope `m` -/
theorem goldberg7X_fillsSpace (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) (m : ℝ) :
    FillsSpace (goldberg7X w b c L dx m) :=
  houseHalf_fillsSpace dx hw hb hc hL (fun h => one_ne_zero h.2) (by ring)

end HouseHalf

end GoldbergRevisited
