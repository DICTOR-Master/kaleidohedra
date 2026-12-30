module

public import Mathlib
public import HeptahedraLadder.HalfCube

@[expose] public section

/-!
# The truncated-octahedron tiling is the cube tiling regrouped; the grand cube; the halves are directly congruent

DICTO, *From Cube to C60* (draft of 30 December 2026), Section 2: Proposition 1(c), the chirality part of
Proposition 1(d), and Corollary 1 (the grand cube). Exact counterpart of `halfcube_two_groupings.py` and of the
Corollary 1 checks in `scripts/fig_ladder.py`.

Notation. `cubeZ m = m + [0,1]³` is the unit cube of `ℤ³` at `m`; `p` is a corner of it (`IsCorner m p`) when
`p i ∈ {m i, m i + 1}` for every `i`. `halfZ m p` is the half of `cubeZ m` that holds its corner `p`: the points of
the cube at ℓ¹-distance at most 3/2 from `p`, which is the side of `p` of the hexagonal plane through the centre
square to the diagonal from `p` to the opposite corner. `TOat p = p + TO` is the truncated octahedron at `p`.

**Proposition 1(c).**
* `cube_corners`: every unit cube has exactly one corner with all coordinates even (in `2ℤ³`) and exactly one
  with all coordinates odd (in `2ℤ³ + (1,1,1)`), and they are opposite: `p + q = 2m + (1,1,1)`.
* `cubeZ_eq_halves`, `halves_interior_disjoint`: the hexagonal plane between two opposite corners cuts the cube
  into the two halves at those corners, with disjoint interiors.
* `TOat_eq_iUnion`: **each `TOat p` is the union of the eight halves that hold `p`** (one in each of the eight
  unit cubes with corner `p`).
* `TOat_cover`, `TOat_interior_disjoint`: the `TOat p`, `p ∈ B`, cover space and two different ones have
  disjoint interiors (from Proposition 1(b), `TO_eq_voronoi`). So the cube tiling, every cube cut between its two
  corners in `B`, and the truncated-octahedron tiling are one tiling by halves, grouped in twos or in eights.
* `half_eq_image`: every half is the image of `Q` under `y ↦ p + diag(±1) y`.

**Proposition 1(d), the chirality part.**
* `Q_achiral`: an orthogonal matrix of determinant `−1` (the transposition of the first two coordinates) maps
  `Q` onto itself.
* `congruent_iff_directly`: so every congruent copy `A Q + t` (`A` orthogonal) is a directly congruent copy
  `A' Q + t` (`A'` orthogonal of determinant 1).
* `half_directly_congruent`: **every half `halfZ m p` of every unit cube (four diagonals, two sides) is directly
  congruent to `Q`**.

**Corollary 1 (the grand cube).** For `s ∈ {±1}³` (a Boolean vector, `true` for `−1`) the unit cube `cubeZ (mS s)`
of `[−1,1]³` has the corners `0` and `vS s = s`; its inner half is `halfZ (mS s) 0`, its outer half
`halfZ (mS s) (vS s)`.
* `grandCube_eq_iUnion`: `[−1,1]³` is the union of the sixteen halves;
* `grand_interior_disjoint`: the sixteen have pairwise disjoint interiors;
* `inner_eq_sQ`, `TO_eq_iUnion_inner`: the inner halves are the `s · Q` and make `TO`;
* `outer_eq`, `outer_subset_TOat`, `vS_mem_B`: the outer half is `s − s · Q`, it lies in `TOat s = s + TO`, and
  `s ∈ B`; with `TOat_eq_iUnion` it is one of the eight halves of `TOat s`.

Not formalised here (by hand in the paper): the volumes (1/2 per half, 4 for `TO`, 8 for the cube) and the
regrouping of the sixteen halves into the two boxes of Proposition 3; the statement that the six coordinate
permutations are *all* the symmetries of `Q` (that they are symmetries is `perm_Q`).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set Matrix

/-! ### A plane has empty interior -/

lemma dot_add_single (c x : R3) (i : Fin 3) (t : ℝ) :
    c 0 * (x + t • (Pi.single i 1 : R3)) 0 + c 1 * (x + t • (Pi.single i 1 : R3)) 1 +
      c 2 * (x + t • (Pi.single i 1 : R3)) 2 =
      (c 0 * x 0 + c 1 * x 1 + c 2 * x 2) + t * c i := by
  fin_cases i <;> simp [Pi.single_apply] <;> ring

/-- A plane `c · x = d` with `c ≠ 0` has empty interior. -/
lemma interior_hyperplane (c : R3) (d : ℝ) {i : Fin 3} (hc : c i ≠ 0) :
    interior {x : R3 | c 0 * x 0 + c 1 * x 1 + c 2 * x 2 = d} = ∅ := by
  by_contra hne
  obtain ⟨x, hx⟩ := Set.nonempty_iff_ne_empty.mpr hne
  have hn := mem_interior_iff_mem_nhds.mp hx
  let f : ℝ → R3 := fun t => x + t • (Pi.single i 1 : R3)
  have hf : Continuous f := by fun_prop
  have h0 : f 0 = x := by simp [f]
  have hpre : f ⁻¹' {x : R3 | c 0 * x 0 + c 1 * x 1 + c 2 * x 2 = d} ∈ nhds (0 : ℝ) :=
    hf.continuousAt.preimage_mem_nhds (by rw [h0]; exact hn)
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp hpre
  have h1 : f (ε / 2) ∈ {x : R3 | c 0 * x 0 + c 1 * x 1 + c 2 * x 2 = d} :=
    hball (by rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos (by linarith)]; linarith)
  have h2 : f 0 ∈ {x : R3 | c 0 * x 0 + c 1 * x 1 + c 2 * x 2 = d} := hball (Metric.mem_ball_self hε)
  simp only [mem_preimage, mem_ofPred_eq, f, dot_add_single] at h1 h2
  have h3 : ε / 2 * c i = 0 := by linarith
  rcases mul_eq_zero.mp h3 with h | h
  · linarith
  · exact hc h

/-! ### Cubes, corners, halves -/

/-- The unit cube `m + [0,1]³` of the cube tiling. -/
def cubeZ (m : Z3) : Set R3 := {x | ∀ i, (m i : ℝ) ≤ x i ∧ x i ≤ m i + 1}

/-- `p` is a corner of `cubeZ m`. -/
def IsCorner (m p : Z3) : Prop := ∀ i, p i = m i ∨ p i = m i + 1

/-- The half of `cubeZ m` that holds its corner `p`: the points at ℓ¹-distance at most 3/2 from `p`. -/
def halfZ (m p : Z3) : Set R3 :=
  cubeZ m ∩ {x | |x 0 - p 0| + |x 1 - p 1| + |x 2 - p 2| ≤ 3 / 2}

/-- The truncated octahedron `p + TO` at the lattice point `p`. -/
def TOat (p : Z3) : Set R3 := {x | x - castZ p ∈ TO}

lemma sub_castZ_apply (x : R3) (p : Z3) (i : Fin 3) : (x - castZ p) i = x i - p i := by
  simp [castZ]

/-- **Proposition 1(c), corners: every unit cube has exactly one corner in `2ℤ³` and exactly one in
`2ℤ³ + (1,1,1)`, and they are opposite.** -/
theorem cube_corners (m : Z3) :
    (∃! p : Z3, IsCorner m p ∧ ∀ i, p i % 2 = 0) ∧
    (∃! q : Z3, IsCorner m q ∧ ∀ i, q i % 2 = 1) ∧
    ∀ p q : Z3, IsCorner m p → (∀ i, p i % 2 = 0) → IsCorner m q → (∀ i, q i % 2 = 1) →
      ∀ i, p i + q i = 2 * m i + 1 := by
  refine ⟨⟨fun i => if m i % 2 = 0 then m i else m i + 1, ⟨fun i => ?_, fun i => ?_⟩, ?_⟩,
    ⟨fun i => if m i % 2 = 1 then m i else m i + 1, ⟨fun i => ?_, fun i => ?_⟩, ?_⟩, ?_⟩
  · dsimp only; split_ifs <;> simp
  · dsimp only; split_ifs <;> omega
  · rintro q ⟨hq, he⟩
    funext i
    have := he i
    rcases hq i with h | h <;> (try dsimp only) <;> split_ifs <;> omega
  · dsimp only; split_ifs <;> simp
  · dsimp only; split_ifs <;> omega
  · rintro q ⟨hq, he⟩
    funext i
    have := he i
    rcases hq i with h | h <;> (try dsimp only) <;> split_ifs <;> omega
  · intro p q hp he hq ho i
    have := he i
    have := ho i
    rcases hp i with h1 | h1 <;> rcases hq i with h2 | h2 <;> omega

lemma coord_one {l p q : ℤ} {a : ℝ} (ha : (l : ℝ) ≤ a ∧ a ≤ l + 1) (hp : p = l ∨ p = l + 1)
    (hpq : p + q = 2 * l + 1) : |a - p| + |a - q| = 1 := by
  rcases hp with h | h
  · have hq : q = l + 1 := by omega
    rw [h, hq]; push_cast
    rw [abs_of_nonneg (by linarith), abs_of_nonpos (by linarith)]; ring
  · have hq : q = l := by omega
    rw [h, hq]; push_cast
    rw [abs_of_nonpos (by linarith), abs_of_nonneg (by linarith)]; ring

lemma l1_sum {m p q : Z3} (hp : IsCorner m p) (hpq : ∀ i, p i + q i = 2 * m i + 1) {x : R3}
    (hx : x ∈ cubeZ m) :
    (|x 0 - p 0| + |x 1 - p 1| + |x 2 - p 2|) + (|x 0 - q 0| + |x 1 - q 1| + |x 2 - q 2|) = 3 := by
  have h0 := coord_one (hx 0) (hp 0) (hpq 0)
  have h1 := coord_one (hx 1) (hp 1) (hpq 1)
  have h2 := coord_one (hx 2) (hp 2) (hpq 2)
  linarith

/-- **The hexagonal plane between two opposite corners cuts the cube into the halves at those corners.** -/
theorem cubeZ_eq_halves {m p q : Z3} (hp : IsCorner m p) (hpq : ∀ i, p i + q i = 2 * m i + 1) :
    cubeZ m = halfZ m p ∪ halfZ m q := by
  ext x
  constructor
  · intro hx
    have h := l1_sum hp hpq hx
    by_cases h' : |x 0 - p 0| + |x 1 - p 1| + |x 2 - p 2| ≤ 3 / 2
    · exact Or.inl ⟨hx, h'⟩
    · exact Or.inr ⟨hx, by simp only [mem_ofPred_eq]; linarith⟩
  · rintro (h | h) <;> exact h.1

/-- The sign of the coordinate `i` of a half: `+1` if `p i = m i`, `−1` if `p i = m i + 1`. -/
def sgnv (m p : Z3) : Fin 3 → Bool := fun i => decide (p i = m i + 1)

/-- On a coordinate: membership in the cube's interval and the value of `|a − p|`, through the sign. -/
lemma coord_sign {l p : ℤ} (hp : p = l ∨ p = l + 1) (a : ℝ) :
    (((l : ℝ) ≤ a ∧ a ≤ l + 1) ↔ (0 ≤ sg (decide (p = l + 1)) * (a - p) ∧
      sg (decide (p = l + 1)) * (a - p) ≤ 1)) ∧
    ((l : ℝ) ≤ a ∧ a ≤ l + 1 → |a - p| = sg (decide (p = l + 1)) * (a - p)) := by
  rcases hp with h | h
  · subst h
    have hd : decide (p = p + 1) = false := by simp
    rw [hd]
    simp only [sg, Bool.false_eq_true, ite_false, one_mul]
    refine ⟨⟨fun ⟨h1, h2⟩ => ⟨by linarith, by linarith⟩, fun ⟨h1, h2⟩ => ⟨by linarith, by linarith⟩⟩,
      fun ⟨h1, _⟩ => abs_of_nonneg (by linarith)⟩
  · subst h
    have hd : decide (l + 1 = l + 1) = true := by simp
    rw [hd]
    simp only [sg, ite_true]
    push_cast
    refine ⟨⟨fun ⟨h1, h2⟩ => ⟨by linarith, by linarith⟩, fun ⟨h1, h2⟩ => ⟨by linarith, by linarith⟩⟩,
      fun ⟨_, h2⟩ => by rw [abs_of_nonpos (by linarith)]; ring⟩

/-- **Every half is an isometric copy of `Q`**: `halfZ m p = p + diag(±1) Q`. -/
theorem half_eq_image {m p : Z3} (hp : IsCorner m p) :
    halfZ m p = (fun y => castZ p + sMap (sgnv m p) y) '' Q := by
  have key := fun i => coord_sign (hp i)
  ext x
  constructor
  · rintro ⟨hx, hs⟩
    refine ⟨sMap (sgnv m p) (x - castZ p), ⟨fun i => ?_, ?_⟩, ?_⟩
    · simp only [sMap, sub_castZ_apply, sgnv]
      exact ((key i (x i)).1.mp (hx i))
    · simp only [sMap, sub_castZ_apply, sgnv]
      rw [← (key 0 (x 0)).2 (hx 0), ← (key 1 (x 1)).2 (hx 1), ← (key 2 (x 2)).2 (hx 2)]
      exact hs
    · simp only [sMap_sMap]; abel
  · rintro ⟨y, ⟨hb, hs⟩, rfl⟩
    have e : ∀ i, sg (sgnv m p i) * ((castZ p + sMap (sgnv m p) y) i - p i) = y i := by
      intro i; simp only [Pi.add_apply, castZ, sMap, add_sub_cancel_left, ← mul_assoc, sg_mul_self, one_mul]
    have hc : ∀ i, (m i : ℝ) ≤ (castZ p + sMap (sgnv m p) y) i ∧ (castZ p + sMap (sgnv m p) y) i ≤ m i + 1 :=
      fun i => (key i _).1.mpr (by simp only [sgnv] at e; rw [e i]; exact hb i)
    refine ⟨hc, ?_⟩
    simp only [mem_ofPred_eq]
    rw [(key 0 _).2 (hc 0), (key 1 _).2 (hc 1), (key 2 _).2 (hc 2)]
    simp only [sgnv] at e
    rw [e 0, e 1, e 2]; exact hs

/-- In the cube, `|x i − p i|` is linear: `sg · (x i − p i)`. -/
lemma abs_eq_sgnv {m p : Z3} (hp : IsCorner m p) {x : R3} (hx : x ∈ cubeZ m) (i : Fin 3) :
    |x i - p i| = sg (sgnv m p i) * (x i - p i) :=
  (coord_sign (hp i) (x i)).2 (hx i)

lemma sg_ne_zero (b : Bool) : sg b ≠ 0 := by cases b <;> simp [sg]

/-- **The two halves at opposite corners have disjoint interiors.** -/
theorem halves_interior_disjoint {m p q : Z3} (hp : IsCorner m p) (hpq : ∀ i, p i + q i = 2 * m i + 1) :
    Disjoint (interior (halfZ m p)) (interior (halfZ m q)) := by
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  have hI := interior_hyperplane (fun i => sg (sgnv m p i))
    (3 / 2 + (sg (sgnv m p 0) * p 0 + sg (sgnv m p 1) * p 1 + sg (sgnv m p 2) * p 2)) (i := 0) (sg_ne_zero _)
  refine Set.subset_eq_empty (interior_mono ?_) hI
  rintro x ⟨⟨hx, h1⟩, ⟨-, h2⟩⟩
  have h := l1_sum hp hpq hx
  simp only [mem_ofPred_eq] at h1 h2 ⊢
  rw [abs_eq_sgnv hp hx 0, abs_eq_sgnv hp hx 1, abs_eq_sgnv hp hx 2] at h1 h
  linarith

/-! ### Proposition 1(c): the truncated octahedra are the halves regrouped -/

/-- **Each `TOat p` is the union of the eight halves that hold `p`**, one in each unit cube with corner `p`. -/
theorem TOat_eq_iUnion (p : Z3) : TOat p = ⋃ (m : Z3) (_ : IsCorner m p), halfZ m p := by
  ext x
  simp only [mem_iUnion, TOat, TO, mem_ofPred_eq, sub_castZ_apply]
  constructor
  · rintro ⟨hb, hs⟩
    refine ⟨fun i => if x i < p i then p i - 1 else p i, fun i => ?_, ⟨fun i => ?_, hs⟩⟩
    · dsimp only; split_ifs <;> omega
    · have := hb i
      rw [abs_le] at this
      dsimp only
      split_ifs with h
      · push_cast; constructor <;> linarith
      · push Not at h; constructor <;> linarith
  · rintro ⟨m, hm, hx, hs⟩
    refine ⟨fun i => ?_, hs⟩
    rw [abs_le]
    have := hx i
    rcases hm i with h | h <;> rw [h] <;> push_cast <;> constructor <;> linarith

lemma halfZ_subset_TOat {m p : Z3} (hp : IsCorner m p) : halfZ m p ⊆ TOat p := by
  intro x hx
  rw [TOat_eq_iUnion]
  exact mem_iUnion₂.mpr ⟨m, hp, hx⟩

/-- **The truncated octahedra at the points of B cover space.** -/
theorem TOat_cover (x : R3) : ∃ p ∈ B, x ∈ TOat p := by
  set m : Z3 := fun i => ⌊x i⌋ with hm
  have hx : x ∈ cubeZ m := fun i => ⟨Int.floor_le _, (Int.lt_floor_add_one _).le⟩
  obtain ⟨⟨p, ⟨hp, he⟩, -⟩, ⟨q, ⟨hq, ho⟩, -⟩, hpq⟩ := cube_corners m
  rcases (cubeZ_eq_halves hp (hpq p q hp he hq ho) ▸ hx : x ∈ halfZ m p ∪ halfZ m q) with h | h
  · exact ⟨p, by rw [mem_B]; have := he 0; have := he 1; have := he 2; omega, halfZ_subset_TOat hp h⟩
  · exact ⟨q, by rw [mem_B]; have := ho 0; have := ho 1; have := ho 2; omega, halfZ_subset_TOat hq h⟩

lemma castZ_sub (p q : Z3) : castZ (q - p) = castZ q - castZ p := by
  funext i; simp [castZ]

lemma TOat_le {p q : Z3} (hp : p ∈ B) (hq : q ∈ B) {x : R3} (hx : x ∈ TOat p) :
    dotR (x - castZ p) (x - castZ p) ≤ dotR (x - castZ q) (x - castZ q) := by
  have h := (TO_eq_voronoi ▸ hx : x - castZ p ∈ {x : R3 | ∀ r ∈ B, dotR x x ≤
    dotR (x - castZ r) (x - castZ r)}) (q - p) (B.sub_mem hq hp)
  rw [castZ_sub, show x - castZ p - (castZ q - castZ p) = x - castZ q by abel] at h
  exact h

/-- **Two different truncated octahedra of the tiling have disjoint interiors.** -/
theorem TOat_interior_disjoint {p q : Z3} (hp : p ∈ B) (hq : q ∈ B) (hpq : p ≠ q) :
    Disjoint (interior (TOat p)) (interior (TOat q)) := by
  rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
  obtain ⟨i, hi⟩ := Function.ne_iff.mp hpq
  have hc : (fun j => 2 * ((q j : ℝ) - p j)) i ≠ 0 := by
    have : (q i : ℝ) ≠ p i := by exact_mod_cast (Ne.symm hi)
    dsimp only
    intro h; apply this; linarith
  have hI := interior_hyperplane (fun j => 2 * ((q j : ℝ) - p j))
    (((q 0 : ℝ) ^ 2 + (q 1 : ℝ) ^ 2 + (q 2 : ℝ) ^ 2) - ((p 0 : ℝ) ^ 2 + (p 1 : ℝ) ^ 2 + (p 2 : ℝ) ^ 2)) hc
  refine Set.subset_eq_empty (interior_mono ?_) hI
  rintro x ⟨h1, h2⟩
  have a := TOat_le hp hq h1
  have b := TOat_le hq hp h2
  simp only [dotR, Pi.sub_apply, castZ] at a b
  simp only [mem_ofPred_eq]
  nlinarith

/-! ### Proposition 1(d): achirality, and every half is directly congruent to Q -/

/-- The transposition of the first two coordinates, as a matrix. -/
def swapM : Matrix (Fin 3) (Fin 3) ℝ := !![0, 1, 0; 1, 0, 0; 0, 0, 1]

lemma swapM_orth : swapM.transpose * swapM = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [swapM, Matrix.mul_apply, Fin.sum_univ_three]

lemma swapM_det : swapM.det = -1 := by
  simp [swapM, Matrix.det_fin_three]

lemma swapM_mulVec (x : R3) : swapM *ᵥ x = x ∘ Equiv.swap 0 1 := by
  funext i; fin_cases i <;> simp [swapM, Matrix.mulVec, dotProduct, Fin.sum_univ_three, Equiv.swap_apply_of_ne_of_ne]

lemma swapM_image_Q : (fun x => swapM *ᵥ x) '' Q = Q := by
  simp only [swapM_mulVec]
  exact perm_Q (Equiv.swap 0 1)

/-- **Q is achiral**: an orthogonal matrix of determinant `−1` maps it onto itself. -/
theorem Q_achiral : ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ A.det = -1 ∧
    (fun x => A *ᵥ x) '' Q = Q :=
  ⟨swapM, swapM_orth, swapM_det, swapM_image_Q⟩

lemma det_sq_of_orth {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A.transpose * A = 1) : A.det = 1 ∨ A.det = -1 := by
  have h := congrArg Matrix.det hA
  rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h
  have : (A.det - 1) * (A.det + 1) = 0 := by linear_combination h
  rcases mul_eq_zero.mp this with h1 | h1
  · left; linarith
  · right; linarith

/-- **Every congruent copy of Q is directly congruent to Q**: for every orthogonal `A` and every `t` there is an
orthogonal `A'` of determinant 1 with `A' Q + t = A Q + t`. -/
theorem congruent_iff_directly (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.transpose * A = 1) (t : R3) :
    ∃ A' : Matrix (Fin 3) (Fin 3) ℝ, A'.transpose * A' = 1 ∧ A'.det = 1 ∧
      (fun x => A' *ᵥ x + t) '' Q = (fun x => A *ᵥ x + t) '' Q := by
  rcases det_sq_of_orth hA with h | h
  · exact ⟨A, hA, h, rfl⟩
  · refine ⟨A * swapM, ?_, ?_, ?_⟩
    · rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc A.transpose, hA, Matrix.one_mul,
        swapM_orth]
    · rw [Matrix.det_mul, h, swapM_det]; norm_num
    · nth_rewrite 2 [← swapM_image_Q]
      rw [Set.image_image]
      simp only [Matrix.mulVec_mulVec]

lemma sMap_eq_mulVec (s : Fin 3 → Bool) (y : R3) :
    sMap s y = Matrix.diagonal (fun i => sg (s i)) *ᵥ y := by
  funext i; simp [sMap, Matrix.mulVec_diagonal]

lemma diag_orth (s : Fin 3 → Bool) :
    (Matrix.diagonal (fun i => sg (s i))).transpose * Matrix.diagonal (fun i => sg (s i)) = 1 := by
  rw [Matrix.diagonal_transpose, Matrix.diagonal_mul_diagonal, ← Matrix.diagonal_one]
  congr 1; funext i; exact sg_mul_self _

/-- **Every half of every unit cube (four diagonals, two sides) is directly congruent to Q.** -/
theorem half_directly_congruent {m p : Z3} (hp : IsCorner m p) :
    ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ A.det = 1 ∧
      (fun x => A *ᵥ x + castZ p) '' Q = halfZ m p := by
  obtain ⟨A, hA, hd, he⟩ := congruent_iff_directly _ (diag_orth (sgnv m p)) (castZ p)
  refine ⟨A, hA, hd, ?_⟩
  rw [he, half_eq_image hp]
  congr 1; funext y; rw [sMap_eq_mulVec, add_comm]

/-- `Q` is the half of the unit cube at its corner `0`. -/
theorem Q_eq_halfZ : Q = halfZ 0 0 := by
  ext x
  simp only [Q, halfZ, cubeZ, mem_ofPred_eq, mem_inter_iff, Pi.zero_apply, Int.cast_zero, zero_add, sub_zero]
  constructor
  · rintro ⟨hb, hs⟩
    refine ⟨hb, ?_⟩
    rw [abs_of_nonneg (hb 0).1, abs_of_nonneg (hb 1).1, abs_of_nonneg (hb 2).1]; exact hs
  · rintro ⟨hb, hs⟩
    refine ⟨hb, ?_⟩
    rw [abs_of_nonneg (hb 0).1, abs_of_nonneg (hb 1).1, abs_of_nonneg (hb 2).1] at hs; exact hs

/-! ### Corollary 1: the grand cube -/

/-- The unit cube of `[−1,1]³` in the octant of `s` (`true` = negative side): `mS s = min(0, s)`. -/
def mS (s : Fin 3 → Bool) : Z3 := fun i => if s i then -1 else 0

/-- Its corner opposite the origin: the point `s ∈ {±1}³`. -/
def vS (s : Fin 3 → Bool) : Z3 := fun i => if s i then -1 else 1

lemma zero_corner (s : Fin 3 → Bool) : IsCorner (mS s) 0 := by
  intro i; simp only [mS, Pi.zero_apply]; split_ifs <;> simp

lemma vS_opp (s : Fin 3 → Bool) (i : Fin 3) : (0 : Z3) i + vS s i = 2 * mS s i + 1 := by
  simp only [mS, vS, Pi.zero_apply]; split_ifs <;> simp

lemma vS_corner (s : Fin 3 → Bool) : IsCorner (mS s) (vS s) := by
  intro i; simp only [mS, vS]; split_ifs <;> simp

/-- The corner `s` is a point of B (all coordinates odd). -/
theorem vS_mem_B (s : Fin 3 → Bool) : vS s ∈ B := by
  rw [mem_B]; simp only [vS]; split_ifs <;> simp

/-- The sixteen halves: `(false, s)` the inner half of the cube at `s`, `(true, s)` the outer half. -/
def grandHalf : Bool × (Fin 3 → Bool) → Set R3
  | (false, s) => halfZ (mS s) 0
  | (true, s) => halfZ (mS s) (vS s)

lemma grandHalf_subset_cube (k : Bool × (Fin 3 → Bool)) : grandHalf k ⊆ cubeZ (mS k.2) := by
  rcases k with ⟨_ | _, s⟩ <;> exact fun x hx => hx.1

/-- **Corollary 1: the cube `[−1,1]³` is the union of the sixteen halves of its eight unit cubes.** -/
theorem grandCube_eq_iUnion : {x : R3 | ∀ i, |x i| ≤ 1} = ⋃ k, grandHalf k := by
  have hcube : {x : R3 | ∀ i, |x i| ≤ 1} = ⋃ s, cubeZ (mS s) := by
    ext x
    simp only [mem_ofPred_eq, mem_iUnion, cubeZ, mS]
    constructor
    · intro h
      refine ⟨fun i => decide (x i < 0), fun i => ?_⟩
      have := abs_le.mp (h i)
      by_cases hx : x i < 0 <;> simp [hx] <;> constructor <;> linarith
    · rintro ⟨s, hs⟩ i
      have := hs i
      rw [abs_le]
      split_ifs at this <;> push_cast at this <;> constructor <;> linarith
  rw [hcube]
  ext x
  simp only [mem_iUnion]
  constructor
  · rintro ⟨s, hs⟩
    rcases (cubeZ_eq_halves (zero_corner s) (vS_opp s) ▸ hs : x ∈ halfZ (mS s) 0 ∪ halfZ (mS s) (vS s))
      with h | h
    · exact ⟨(false, s), h⟩
    · exact ⟨(true, s), h⟩
  · rintro ⟨k, hk⟩
    exact ⟨k.2, grandHalf_subset_cube k hk⟩

/-- **Corollary 1: the sixteen halves have pairwise disjoint interiors.** -/
theorem grand_interior_disjoint : Pairwise fun k l => Disjoint (interior (grandHalf k)) (interior (grandHalf l)) := by
  rintro ⟨b, s⟩ ⟨b', t⟩ hne
  by_cases hst : s = t
  · subst hst
    have hb : b ≠ b' := fun h => hne (by rw [h])
    rcases b with _ | _ <;> rcases b' with _ | _
    · exact absurd rfl hb
    · exact halves_interior_disjoint (zero_corner s) (vS_opp s)
    · exact (halves_interior_disjoint (zero_corner s) (vS_opp s)).symm
    · exact absurd rfl hb
  · obtain ⟨i, hi⟩ := Function.ne_iff.mp hst
    rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
    apply Set.subset_eq_empty (interior_mono _) (interior_coordPlane i)
    rintro x ⟨h1, h2⟩
    have a := (grandHalf_subset_cube (b, s) h1) i
    have c := (grandHalf_subset_cube (b', t) h2) i
    simp only [mS] at a c
    show x i = 0
    cases hs : s i <;> cases ht : t i <;> simp only [hs, ht] at hi a c <;> simp at hi a c <;> push_cast at a c <;>
      linarith [a.1, a.2, c.1, c.2]

/-- **Corollary 1: the inner half of the cube at `s` is `s · Q`.** -/
theorem inner_eq_sQ (s : Fin 3 → Bool) : halfZ (mS s) 0 = sQ s := by
  rw [half_eq_image (zero_corner s), sQ]
  have hs : sgnv (mS s) 0 = s := by
    funext i; simp only [sgnv, mS, Pi.zero_apply]; rcases Bool.eq_false_or_eq_true (s i) with h | h <;> simp [h]
  rw [hs]
  congr 1; funext y; funext i; simp [castZ]

/-- **Corollary 1: the eight inner halves make the truncated octahedron at the centre.** -/
theorem TO_eq_iUnion_inner : TO = ⋃ s, halfZ (mS s) 0 := by
  simp only [inner_eq_sQ]; exact TO_eq_iUnion

/-- **Corollary 1: the outer half of the cube at `s` is `s − s · Q`.** -/
theorem outer_eq (s : Fin 3 → Bool) : halfZ (mS s) (vS s) = (fun y => castZ (vS s) - sMap s y) '' Q := by
  rw [half_eq_image (vS_corner s)]
  congr 1; funext y; funext i
  simp only [Pi.add_apply, Pi.sub_apply, sMap, sgnv, mS, vS, castZ]
  rcases Bool.eq_false_or_eq_true (s i) with h | h <;> simp [h, sg] <;> ring

/-- **Corollary 1: the outer half lies in the neighbouring truncated octahedron `TOat s = s + TO`** (it is one of
its eight halves, `TOat_eq_iUnion`), and `s ∈ B` (`vS_mem_B`). -/
theorem outer_subset_TOat (s : Fin 3 → Bool) : halfZ (mS s) (vS s) ⊆ TOat (vS s) :=
  halfZ_subset_TOat (vS_corner s)

end HeptahedraLadder
