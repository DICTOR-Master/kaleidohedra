module

public import Mathlib
public import HeptahedraLadder.FreeDiag

@[expose] public section

/-!
# A second grouping of the truncated-octahedron tiling into clusters of eight (Proposition 3 of "From Cube to C60")

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 2, Proposition 3: "The truncated-octahedron grouping
is not the only grouping of the TO tiling into congruent clusters of eight. The boxes
`[2i + k, 2i + k + 2] × [2j + k, 2j + k + 2] × [k, k + 1]` (i, j, k integers; four cubes, eight half-cubes each)
cover space and are images of one dissected box under symmetries of the tiling (translations by 2ℤ³ and by
(1,1,1)) … In a general free-diagonal tiling the TO grouping is absent: a TO cluster exists at a lattice point only
where the eight cubes round it are all cut on diagonals through it."

The TO tiling is the tiling of Proposition 1(c): every unit cube `cubeZ m` cut into its two halves `halfZ m p`,
`p` its two corners in `B` (`Regroup`).

* `box_zero_eq_iUnion`, `box_zero_interior_disjoint`, `boxCorner_mem_B`: the box `[0,2] × [0,2] × [0,1]` is the
  union of eight halves of the TO tiling (two in each of its four unit cubes, at the cubes' corners in `B`), with
  disjoint interiors;
* `boxShift_mem_B`, `boxShift_eq`, `box_eq_image`, `image_halfZ`: the box at `(i, j, k)` is the image of that box
  under the translation by `v = (2i + k, 2j + k, k) = 2(i, j, 0) + k(1, 1, 1) ∈ B`, which maps every half
  `halfZ m p` of the TO tiling to the half `halfZ (m + v) (p + v)`, again of the TO tiling (`p + v ∈ B`);
* `box_cover`, `box_interior_disjoint`: the boxes cover space and have disjoint interiors;
* `box_ne_TOat`: a box is no truncated octahedron of the tiling (so the grouping is a second one);
* `TO_cluster_forces`: **in a free-diagonal tiling, if the truncated octahedron at a lattice point `p` is a union
  of tiles, then every unit cube with corner `p` is cut on a diagonal through `p`.**

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set

/-! ### Cubes with different positions meet in a plane -/

lemma cube_inter_plane {m m' : Z3} {i : Fin 3} (hi : m i ≠ m' i) :
    cubeZ m ∩ cubeZ m' ⊆ {x | (Pi.single i 1 : R3) 0 * x 0 + (Pi.single i 1 : R3) 1 * x 1 +
      (Pi.single i 1 : R3) 2 * x 2 = (max (m i) (m' i) : ℤ)} := by
  rintro x ⟨h, h'⟩
  have hx : x i = (max (m i) (m' i) : ℤ) := by
    have a := h i; have b := h' i
    rcases lt_or_gt_of_ne hi with hlt | hlt
    · have e : m i + 1 ≤ m' i := hlt
      have e' : (m i : ℝ) + 1 ≤ m' i := by exact_mod_cast e
      rw [max_eq_right hlt.le]; linarith [a.2, b.1]
    · have e : m' i + 1 ≤ m i := hlt
      have e' : (m' i : ℝ) + 1 ≤ m i := by exact_mod_cast e
      rw [max_eq_left hlt.le]; linarith [a.1, b.2]
  simp only [mem_ofPred_eq]
  fin_cases i <;> simpa using hx

/-- Two different unit cubes have disjoint interiors. -/
theorem cube_interior_disjoint {m m' : Z3} (h : m ≠ m') :
    Disjoint (interior (cubeZ m)) (interior (cubeZ m')) := by
  obtain ⟨i, hi⟩ := Function.ne_iff.mp h
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  exact Set.subset_eq_empty (interior_mono (cube_inter_plane hi))
    (interior_hyperplane _ _ (i := i) (by simp))

/-- Two halves of the tiling: in different cubes, or the two halves of one cube, have disjoint interiors. -/
theorem halves_disjoint_of {m m' p p' : Z3} (hp : IsCorner m p)
    (h : m ≠ m' ∨ (m = m' ∧ ∀ i, p i + p' i = 2 * m i + 1)) :
    Disjoint (interior (halfZ m p)) (interior (halfZ m' p')) := by
  rcases h with h | ⟨rfl, h⟩
  · exact (cube_interior_disjoint h).mono (interior_mono fun x hx => hx.1) (interior_mono fun x hx => hx.1)
  · exact halves_interior_disjoint hp h

/-! ### The box at the origin -/

/-- The box `[2i + k, 2i + k + 2] × [2j + k, 2j + k + 2] × [k, k + 1]`. -/
def box (i j k : ℤ) : Set R3 :=
  {x | ((2 * i + k : ℤ) : ℝ) ≤ x 0 ∧ x 0 ≤ ((2 * i + k + 2 : ℤ) : ℝ) ∧
    ((2 * j + k : ℤ) : ℝ) ≤ x 1 ∧ x 1 ≤ ((2 * j + k + 2 : ℤ) : ℝ) ∧ (k : ℝ) ≤ x 2 ∧ x 2 ≤ ((k + 1 : ℤ) : ℝ)}

/-- The unit cubes of the eight halves of the box at the origin (each cube twice). -/
def boxCube : Fin 8 → Z3 :=
  ![![0, 0, 0], ![0, 0, 0], ![1, 0, 0], ![1, 0, 0], ![0, 1, 0], ![0, 1, 0], ![1, 1, 0], ![1, 1, 0]]

/-- The corners in `B` at which the eight halves are taken. -/
def boxCorner : Fin 8 → Z3 :=
  ![![0, 0, 0], ![1, 1, 1], ![2, 0, 0], ![1, 1, 1], ![0, 2, 0], ![1, 1, 1], ![2, 2, 0], ![1, 1, 1]]

theorem boxCorner_mem_B (n : Fin 8) : boxCorner n ∈ B := by
  rw [mem_B]; fin_cases n <;> decide

theorem boxCorner_isCorner (n : Fin 8) : IsCorner (boxCube n) (boxCorner n) := by
  intro i; fin_cases n <;> fin_cases i <;> decide

lemma box_cube_opp (n : Fin 8) : ∃ n' : Fin 8, boxCube n' = boxCube n ∧
    ∀ i, boxCorner n i + boxCorner n' i = 2 * boxCube n i + 1 := by
  fin_cases n
  · exact ⟨1, rfl, by decide⟩
  · exact ⟨0, rfl, by decide⟩
  · exact ⟨3, rfl, by decide⟩
  · exact ⟨2, rfl, by decide⟩
  · exact ⟨5, rfl, by decide⟩
  · exact ⟨4, rfl, by decide⟩
  · exact ⟨7, rfl, by decide⟩
  · exact ⟨6, rfl, by decide⟩

/-- **The box at the origin is the union of its eight halves of the TO tiling.** -/
theorem box_zero_eq_iUnion : box 0 0 0 = ⋃ n, halfZ (boxCube n) (boxCorner n) := by
  ext x
  simp only [box, mem_iUnion, mem_ofPred_eq]
  constructor
  · rintro ⟨h0, h0', h1, h1', h2, h2'⟩
    push_cast at h0 h0' h1 h1' h2 h2'
    -- the unit cube holding `x`
    obtain ⟨n, hn⟩ : ∃ n : Fin 8, x ∈ cubeZ (boxCube n) ∧ n.val % 2 = 0 := by
      rcases le_or_gt (x 0) 1 with a | a <;> rcases le_or_gt (x 1) 1 with b | b
      · exact ⟨0, fun i => by fin_cases i <;> simp [boxCube] <;> constructor <;> linarith, rfl⟩
      · exact ⟨4, fun i => by fin_cases i <;> simp [boxCube] <;> constructor <;> linarith, rfl⟩
      · exact ⟨2, fun i => by fin_cases i <;> simp [boxCube] <;> constructor <;> linarith, rfl⟩
      · exact ⟨6, fun i => by fin_cases i <;> simp [boxCube] <;> constructor <;> linarith, rfl⟩
    obtain ⟨n', hc, hopp⟩ := box_cube_opp n
    rcases (cubeZ_eq_halves (boxCorner_isCorner n) hopp ▸ hn.1 :
      x ∈ halfZ (boxCube n) (boxCorner n) ∪ halfZ (boxCube n) (boxCorner n')) with h | h
    · exact ⟨n, h⟩
    · exact ⟨n', hc ▸ h⟩
  · rintro ⟨n, hx, -⟩
    have a0 := hx 0; have a1 := hx 1; have a2 := hx 2
    fin_cases n <;> simp [boxCube] at a0 a1 a2 <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> push_cast <;>
      linarith [a0.1, a0.2, a1.1, a1.2, a2.1, a2.2]

/-- **The eight halves of the box have pairwise disjoint interiors.** -/
theorem box_zero_interior_disjoint {n n' : Fin 8} (h : n ≠ n') :
    Disjoint (interior (halfZ (boxCube n) (boxCorner n))) (interior (halfZ (boxCube n') (boxCorner n'))) := by
  apply halves_disjoint_of (boxCorner_isCorner n)
  fin_cases n <;> fin_cases n' <;> first | exact absurd rfl h | (left; decide) | (right; exact ⟨rfl, by decide⟩)

/-! ### Every box is a translate by a vector of B -/

/-- The translation taking the box at the origin to the box at `(i, j, k)`. -/
def boxShift (i j k : ℤ) : Z3 := ![2 * i + k, 2 * j + k, k]

/-- It is `2 (i, j, 0) + k (1, 1, 1)`: a translation by `2ℤ³` and a multiple of `(1, 1, 1)`. -/
theorem boxShift_eq (i j k : ℤ) : boxShift i j k = (2 : ℤ) • ![i, j, 0] + k • ![1, 1, 1] := by
  funext l; fin_cases l <;> simp [boxShift] <;> ring

theorem boxShift_mem_B (i j k : ℤ) : boxShift i j k ∈ B := by
  rw [mem_B]; simp [boxShift]; try omega

/-- **The box at `(i, j, k)` is the image of the box at the origin under the translation by `boxShift i j k`.** -/
theorem box_eq_image (i j k : ℤ) : box i j k = (fun x => x + castZ (boxShift i j k)) '' box 0 0 0 := by
  ext x
  constructor
  · intro hx
    refine ⟨x - castZ (boxShift i j k), ?_, by simp⟩
    obtain ⟨h0, h0', h1, h1', h2, h2'⟩ := hx
    simp only [box, mem_ofPred_eq, Pi.sub_apply, castZ, boxShift]
    push_cast at h0 h0' h1 h1' h2 h2' ⊢
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith
  · rintro ⟨y, ⟨h0, h0', h1, h1', h2, h2'⟩, rfl⟩
    simp only [box, mem_ofPred_eq, Pi.add_apply, castZ, boxShift]
    push_cast at h0 h0' h1 h1' h2 h2' ⊢
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

/-- **A translation by a lattice vector maps the half `halfZ m p` to the half `halfZ (m + v) (p + v)`.** -/
theorem image_halfZ (m p v : Z3) :
    (fun x => x + castZ v) '' halfZ m p = halfZ (m + v) (p + v) := by
  ext x
  constructor
  · rintro ⟨y, ⟨hy, hs⟩, rfl⟩
    refine ⟨fun i => ?_, ?_⟩
    · have := hy i; simp only [Pi.add_apply, castZ]; push_cast; constructor <;> linarith [this.1, this.2]
    · simp only [mem_ofPred_eq, Pi.add_apply, castZ] at hs ⊢; push_cast
      simpa only [add_sub_add_right_eq_sub] using hs
  · rintro ⟨hx, hs⟩
    refine ⟨x - castZ v, ⟨fun i => ?_, ?_⟩, by simp⟩
    · have := hx i; simp only [Pi.sub_apply, castZ, Pi.add_apply] at this ⊢; push_cast at this
      constructor <;> linarith [this.1, this.2]
    · simp only [mem_ofPred_eq, Pi.add_apply, Pi.sub_apply, castZ] at hs ⊢; push_cast at hs
      convert hs using 3 <;> ring

/-- The corner of a translated half is again in `B`. -/
theorem add_mem_B {p v : Z3} (hp : p ∈ B) (hv : v ∈ B) : p + v ∈ B := B.add_mem hp hv

/-- **The box at `(i, j, k)` is the union of the eight translated halves, each a half of the TO tiling.** -/
theorem box_eq_iUnion (i j k : ℤ) :
    box i j k = ⋃ n, halfZ (boxCube n + boxShift i j k) (boxCorner n + boxShift i j k) := by
  rw [box_eq_image, box_zero_eq_iUnion, Set.image_iUnion]
  simp only [image_halfZ]

/-! ### The boxes cover space, with disjoint interiors -/

/-- **The boxes cover space.** -/
theorem box_cover (x : R3) : ∃ i j k : ℤ, x ∈ box i j k := by
  set k := ⌊x 2⌋
  set i := ⌊(x 0 - k) / 2⌋
  set j := ⌊(x 1 - k) / 2⌋
  have a1 := Int.floor_le ((x 0 - k) / 2); have a2 := Int.lt_floor_add_one ((x 0 - k) / 2)
  have b1 := Int.floor_le ((x 1 - k) / 2); have b2 := Int.lt_floor_add_one ((x 1 - k) / 2)
  have c1 := Int.floor_le (x 2); have c2 := Int.lt_floor_add_one (x 2)
  refine ⟨i, j, k, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> push_cast <;> linarith

lemma box_coord {i j k : ℤ} {x : R3} (h : x ∈ box i j k) :
    ((2 * i + k : ℤ) : ℝ) ≤ x 0 ∧ x 0 ≤ ((2 * i + k : ℤ) : ℝ) + 2 ∧ ((2 * j + k : ℤ) : ℝ) ≤ x 1 ∧
      x 1 ≤ ((2 * j + k : ℤ) : ℝ) + 2 ∧ (k : ℝ) ≤ x 2 ∧ x 2 ≤ (k : ℝ) + 1 := by
  obtain ⟨h0, h0', h1, h1', h2, h2'⟩ := h
  push_cast at *
  exact ⟨h0, by linarith, h1, by linarith, h2, by linarith⟩

lemma interval_meet {a a' : ℤ} {w : ℕ} (hw : 0 < w) (hne : a ≠ a') (hd : (w : ℤ) ∣ a - a') {t : ℝ}
    (h1 : (a : ℝ) ≤ t) (h2 : t ≤ (a : ℝ) + w) (h3 : (a' : ℝ) ≤ t) (h4 : t ≤ (a' : ℝ) + w) :
    t = (max a a' : ℤ) := by
  obtain ⟨c, hc⟩ := hd
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · have : (c : ℤ) ≤ -1 := by
      by_contra hc'; push Not at hc'
      have : 0 ≤ (w : ℤ) * c := mul_nonneg (by exact_mod_cast hw.le) (by omega)
      omega
    have e : a + w ≤ a' := by nlinarith
    have e' : (a : ℝ) + w ≤ a' := by exact_mod_cast e
    rw [max_eq_right hlt.le]; linarith
  · have : (1 : ℤ) ≤ c := by
      by_contra hc'; push Not at hc'
      have : (w : ℤ) * c ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by exact_mod_cast hw.le) (by omega)
      omega
    have e : a' + w ≤ a := by nlinarith
    have e' : (a' : ℝ) + w ≤ a := by exact_mod_cast e
    rw [max_eq_left hlt.le]; linarith

/-- **Two different boxes have disjoint interiors.** -/
theorem box_interior_disjoint {i j k i' j' k' : ℤ} (h : (i, j, k) ≠ (i', j', k')) :
    Disjoint (interior (box i j k)) (interior (box i' j' k')) := by
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  by_cases hk : k = k'
  · subst hk
    by_cases hi : i = i'
    · subst hi
      have hj : j ≠ j' := fun hj => h (by rw [hj])
      refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane (Pi.single 1 1)
        ((max (2 * j + k) (2 * j' + k) : ℤ) : ℝ) (i := 1) (by simp))
      rintro x ⟨hx, hx'⟩
      obtain ⟨-, -, a1, a2, -, -⟩ := box_coord hx
      obtain ⟨-, -, b1, b2, -, -⟩ := box_coord hx'
      have := interval_meet (w := 2) (by norm_num) (by omega) ⟨j - j', by ring⟩ a1 (by exact_mod_cast a2)
        b1 (by exact_mod_cast b2)
      simp only [mem_ofPred_eq]; simpa using this
    · refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane (Pi.single 0 1)
        ((max (2 * i + k) (2 * i' + k) : ℤ) : ℝ) (i := 0) (by simp))
      rintro x ⟨hx, hx'⟩
      obtain ⟨a1, a2, -, -, -, -⟩ := box_coord hx
      obtain ⟨b1, b2, -, -, -, -⟩ := box_coord hx'
      have := interval_meet (w := 2) (by norm_num) (by omega) ⟨i - i', by ring⟩ a1 (by exact_mod_cast a2)
        b1 (by exact_mod_cast b2)
      simp only [mem_ofPred_eq]; simpa using this
  · refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane (Pi.single 2 1)
      ((max k k' : ℤ) : ℝ) (i := 2) (by simp))
    rintro x ⟨hx, hx'⟩
    obtain ⟨-, -, -, -, a1, a2⟩ := box_coord hx
    obtain ⟨-, -, -, -, b1, b2⟩ := box_coord hx'
    have := interval_meet (w := 1) (by norm_num) hk ⟨k - k', by ring⟩ a1 (by exact_mod_cast a2)
      b1 (by exact_mod_cast b2)
    simp only [mem_ofPred_eq]; simpa using this

/-- **The box grouping is not the TO grouping**: the box at the origin is no truncated octahedron `p + TO`. -/
theorem box_ne_TOat (p : Z3) : box 0 0 0 ≠ TOat p := by
  intro h
  have h0 : (0 : R3) ∈ TOat p := h ▸ (by refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp)
  have h2 : (![2, 2, 0] : R3) ∈ TOat p := h ▸ (by refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp <;> norm_num)
  obtain ⟨a, as⟩ := h0
  obtain ⟨b, -⟩ := h2
  have a0 := a 0; have a1 := a 1; have b0 := b 0; have b1 := b 1
  simp only [Pi.sub_apply, castZ, Pi.zero_apply, zero_sub, abs_neg] at a0 a1 as
  simp only [Pi.sub_apply, castZ] at b0 b1
  simp at b0 b1
  rw [abs_le] at a0 a1 b0 b1
  have e0 : (p 0 : ℝ) = 1 := by
    have u : (p 0 : ℝ) ≤ 1 := by linarith [a0.2]
    have v : (1 : ℝ) ≤ p 0 := by linarith [b0.2]
    linarith
  have e1 : (p 1 : ℝ) = 1 := by
    have u : (p 1 : ℝ) ≤ 1 := by linarith [a1.2]
    have v : (1 : ℝ) ≤ p 1 := by linarith [b1.2]
    linarith
  simp only [Pi.sub_apply, Pi.zero_apply, castZ, zero_sub, abs_neg, e0, e1, abs_one] at as
  linarith [abs_nonneg ((p 2 : ℝ))]

/-! ### In a free-diagonal tiling, a TO cluster forces the diagonals through its centre -/

namespace F2F

/-- **A finite check**: if the corner `c₀` of a cube is not an end of the diagonal `d`, then the tile on the side
of `c₀` also holds a corner at ℓ¹-distance 2 from `c₀`. -/
theorem far_corner : ∀ (d : Diag) (c₀ : Fin 3 → Bool) (b : Bool), cZ c₀ ≠ corner d → cZ c₀ ≠ one3 - corner d →
    0 ≤ sgZ b * N d c₀ → ∃ c' : Fin 3 → Bool,
      |cZ c' 0 - cZ c₀ 0| + |cZ c' 1 - cZ c₀ 1| + |cZ c' 2 - cZ c₀ 2| = 2 ∧ 0 ≤ sgZ b * N d c' := by decide

/-- **Proposition 3, last part: in a free-diagonal tiling, a truncated octahedron `p + TO` (`p ∈ ℤ³`) that is a
union of tiles forces every unit cube with corner `p` to be cut on a diagonal through `p`.** -/
theorem TO_cluster_forces (σ : Z3 → Diag) (p : Z3) (S : Set (Z3 × Bool))
    (hS : TOat p = ⋃ τ ∈ S, tile σ τ) (k : Z3) (hk : IsCorner k p) : p ∈ ends k (σ k) := by
  by_contra hp
  set c₀ : Fin 3 → Bool := fun j => decide (p j = k j + 1) with hc₀
  have hpk : p = k + cZ c₀ := by
    funext j; simp only [Pi.add_apply, cZ, c₀]
    rcases hk j with h | h <;> simp [h]
  have hne1 : cZ c₀ ≠ corner (σ k) := fun h => hp (by rw [hpk, h]; exact Or.inl rfl)
  have hne2 : cZ c₀ ≠ one3 - corner (σ k) := fun h => hp (by rw [hpk, h]; exact Or.inr rfl)
  -- a point of `p + TO` inside the cube `k`, near `p`
  set x : R3 := fun j => (k j : ℝ) + (if c₀ j then 3 / 4 else 1 / 4) with hx
  have hxp : ∀ j, x j - p j = if c₀ j then -1 / 4 else 1 / 4 := by
    intro j; rw [hpk]; simp only [x, Pi.add_apply, cZ]; split_ifs <;> push_cast <;> ring
  have hxTO : x ∈ TOat p := by
    refine ⟨fun j => ?_, ?_⟩
    · simp only [sub_castZ_apply, hxp]; split_ifs <;> norm_num [abs_of_neg, abs_of_pos]
    · simp only [sub_castZ_apply, hxp]; split_ifs <;> norm_num
  rw [hS] at hxTO
  obtain ⟨τ, hτS, hxτ⟩ := Set.mem_iUnion₂.mp hxTO
  obtain ⟨hcube, hsg⟩ := hxτ
  -- the tile is in the cube `k`
  have hτk : τ.1 = k := by
    funext j
    have h1 := (hcube j).1; have h2 := (hcube j).2
    simp only [x] at h1 h2
    have a : ((τ.1 j : ℤ) : ℝ) < k j + 1 := by split_ifs at h1 <;> linarith
    have b : ((k j : ℤ) : ℝ) < τ.1 j + 1 := by split_ifs at h2 <;> linarith
    have a' : τ.1 j < k j + 1 := by exact_mod_cast a
    have b' : k j < τ.1 j + 1 := by exact_mod_cast b
    omega
  -- the side of the tile, as an integer condition
  have hphi : phi k (σ k) x = (N (σ k) c₀ : ℝ) / 4 := by
    simp only [phi, u, N, x, cZ, Fin.sum_univ_three]
    push_cast
    split_ifs <;> push_cast <;> ring
  have hsgZ : sg τ.2 = (sgZ τ.2 : ℝ) := by cases τ.2 <;> simp [sg, sgZ]
  have hside : 0 ≤ sgZ τ.2 * N (σ k) c₀ := by
    rw [hτk, hphi, hsgZ] at hsg
    have : (0 : ℝ) ≤ ((sgZ τ.2 * N (σ k) c₀ : ℤ) : ℝ) := by push_cast; linarith
    exact_mod_cast this
  obtain ⟨c', hd, hc'⟩ := far_corner (σ k) c₀ τ.2 hne1 hne2 hside
  -- the far corner lies in the tile, hence in `p + TO`, but at ℓ¹-distance 2 from `p`
  have hy : castZ (k + cZ c') ∈ tile σ τ := by
    show castZ (k + cZ c') ∈ piece τ.1 (σ τ.1) τ.2
    rw [hτk, corner_mem_iff]; exact hc'
  have hyTO : castZ (k + cZ c') ∈ TOat p := hS ▸ Set.mem_iUnion₂.mpr ⟨τ, hτS, hy⟩
  have hl := hyTO.2
  simp only [sub_castZ_apply, castZ, hpk, Pi.add_apply] at hl
  have hd' : ((|cZ c' 0 - cZ c₀ 0| + |cZ c' 1 - cZ c₀ 1| + |cZ c' 2 - cZ c₀ 2| : ℤ) : ℝ) = 2 := by
    exact_mod_cast hd
  push_cast at hd' hl
  have e : ∀ j, ((k j : ℝ) + cZ c' j - (k j + cZ c₀ j)) = (cZ c' j : ℝ) - cZ c₀ j := fun j => by ring
  rw [e 0, e 1, e 2] at hl
  linarith

end F2F

end HeptahedraLadder
