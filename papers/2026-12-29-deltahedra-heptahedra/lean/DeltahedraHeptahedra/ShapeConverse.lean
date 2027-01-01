/-
The heptahedra of the deltahedra: the shape of a piece (Lemma 3, the "only if" directions, and the lemma itself),
1 January 2027.

* `w`: the ten corners of a piece, in thirds of the edges from the kept corner: the kept corner 0, `2eᵢ`, `2eᵢ + eⱼ`.
  `corner_cell`, `cell_corner`: they are exactly the corners (the points that are not the middle of a segment of the
  piece) in the coordinates of the tetrahedron.
* `kept_corner_to_kept_corner`: **an injective affine map that carries one piece onto another carries the kept corner to
  the kept corner and the three outer corners of the tetrahedron to the three outer corners.** It permutes the ten
  corners and keeps the relations `2(2eᵢ + eⱼ) = 2(2eᵢ) + 2eⱼ − 0`; only the kept corner, with the three corners `2eᵢ`,
  satisfies them (`comb`, a finite check by the kernel).
* `lemma3_a`: **Lemma 3 (a)**, both directions: the pieces of two tetrahedra with equilateral faces of the same edge
  opposite the kept corners are congruent (mirror images allowed) exactly when the two triples of distances from the kept
  corners agree as unordered triples. `dist_of_piece_congr`: "only if", for any two tetrahedra.
* `lemma3_b`: **Lemma 3 (b)**, both directions: a plane `s` is a mirror plane of the piece exactly when, for some
  numbering `i, j, k` of the outer corners, the distances to `i` and `j` are equal and `s` is the plane through the kept
  corner, the third corner `k` and the midpoint of the side `i j`. `lemma3_b_exists`: a mirror plane exists exactly when
  two of the three distances are equal.

The "if" directions use `exists_linearIsometry`, `image_cutTet`, `cutTet_perm` of `Shape.lean`; `cutTet` is that of
DICTO's #126 Lean. With Claude (Anthropic).
-/
import DeltahedraHeptahedra.Shape
import Mathlib.Analysis.Convex.StrictConvexBetween
import Mathlib.Geometry.Euclidean.Projection

open scoped RealInnerProductSpace
open Module DictoHeptahedraProof

namespace DeltaHepta.Shape

/-! ### The corners of the piece in the coordinates of its tetrahedron -/

/-- The piece in coordinates. -/
def cell : Set (Fin 3 → ℝ) := {l | (∀ i, 0 ≤ l i) ∧ ∑ i, l i ≤ 1 ∧ ∀ i, l i ≤ 2 / 3}

/-- The ten corners, in thirds. -/
def w : Fin 10 → Fin 3 → ℤ :=
  ![![0, 0, 0], ![2, 0, 0], ![0, 2, 0], ![0, 0, 2], ![2, 1, 0], ![2, 0, 1], ![1, 2, 0], ![0, 2, 1], ![1, 0, 2], ![0, 1, 2]]

/-- The corner `k` in coordinates. -/
noncomputable def wr (k : Fin 10) : Fin 3 → ℝ := fun i => (w k i : ℝ) / 3

/-- `v` is a corner of `S`: a point of `S` that is not the middle of a segment in `S`. -/
def IsCorner {V : Type*} [AddCommGroup V] (S : Set V) (v : V) : Prop :=
  v ∈ S ∧ ∀ d, v + d ∈ S → v - d ∈ S → d = 0

/-- The ten points are corners. -/
lemma cell_corner (k : Fin 10) : IsCorner cell (wr k) := by
  constructor
  · simp only [cell, Set.mem_ofPred_eq, Fin.sum_univ_three, Fin.forall_fin_succ, IsEmpty.forall_iff, and_true]
    fin_cases k <;> simp [wr, w] <;> norm_num
  · rintro d ⟨a1, a2, a3⟩ ⟨b1, b2, b3⟩
    have a10 := a1 0; have a11 := a1 1; have a12 := a1 2; have a30 := a3 0; have a31 := a3 1; have a32 := a3 2
    have b10 := b1 0; have b11 := b1 1; have b12 := b1 2; have b30 := b3 0; have b31 := b3 1; have b32 := b3 2
    simp only [Fin.sum_univ_three, Pi.add_apply, Pi.sub_apply] at *
    fin_cases k <;> simp [wr, w] at * <;>
      (ext i; fin_cases i <;> simp <;> linarith)

/-- There is no other corner. -/
lemma corner_cell {l : Fin 3 → ℝ} (h : IsCorner cell l) : ∃ k, l = wr k := by
  obtain ⟨⟨h1, h2, h3⟩, h⟩ := h
  have a0 := h1 0; have a1 := h1 1; have a2 := h1 2; have b0 := h3 0; have b1 := h3 1; have b2 := h3 2
  rw [Fin.sum_univ_three] at h2
  -- a step `(x, y, z)` that stays in the cell both ways is zero
  have st : ∀ x y z : ℝ, |x| ≤ l 0 → |x| ≤ 2 / 3 - l 0 → |y| ≤ l 1 → |y| ≤ 2 / 3 - l 1 → |z| ≤ l 2 → |z| ≤ 2 / 3 - l 2 →
      |x + y + z| ≤ 1 - (l 0 + l 1 + l 2) → x = 0 ∧ y = 0 ∧ z = 0 := by
    intro x y z x1 x2 y1 y2 z1 z2 hs
    rw [abs_le] at x1 x2 y1 y2 z1 z2 hs
    obtain ⟨x3, x4⟩ := x1; obtain ⟨x5, x6⟩ := x2; obtain ⟨y3, y4⟩ := y1; obtain ⟨y5, y6⟩ := y2
    obtain ⟨z3, z4⟩ := z1; obtain ⟨z5, z6⟩ := z2; obtain ⟨s1, s2⟩ := hs
    have hz := h ![x, y, z]
      ⟨fun t => by
        fin_cases t
        · show 0 ≤ l 0 + x; linarith
        · show 0 ≤ l 1 + y; linarith
        · show 0 ≤ l 2 + z; linarith, by
        rw [Fin.sum_univ_three]; show (l 0 + x) + (l 1 + y) + (l 2 + z) ≤ 1; linarith, fun t => by
        fin_cases t
        · show l 0 + x ≤ 2 / 3; linarith
        · show l 1 + y ≤ 2 / 3; linarith
        · show l 2 + z ≤ 2 / 3; linarith⟩
      ⟨fun t => by
        fin_cases t
        · show 0 ≤ l 0 - x; linarith
        · show 0 ≤ l 1 - y; linarith
        · show 0 ≤ l 2 - z; linarith, by
        rw [Fin.sum_univ_three]; show (l 0 - x) + (l 1 - y) + (l 2 - z) ≤ 1; linarith, fun t => by
        fin_cases t
        · show l 0 - x ≤ 2 / 3; linarith
        · show l 1 - y ≤ 2 / 3; linarith
        · show l 2 - z ≤ 2 / 3; linarith⟩
    exact ⟨congrFun hz 0, congrFun hz 1, congrFun hz 2⟩
  have n0 : |(0 : ℝ)| = 0 := abs_zero
  -- a small step along one coordinate
  have one : ∀ i, l 0 + l 1 + l 2 < 1 → 0 < l i → l i < 2 / 3 → False := by
    intro i hs hp hq
    obtain ⟨ε, he, e1, e2, e3⟩ : ∃ ε : ℝ, 0 < ε ∧ ε ≤ l i ∧ ε ≤ 2 / 3 - l i ∧ ε ≤ 1 - (l 0 + l 1 + l 2) :=
      ⟨min (l i) (min (2 / 3 - l i) (1 - (l 0 + l 1 + l 2))), by
        simp only [lt_min_iff]; exact ⟨hp, by linarith, by linarith⟩, min_le_left _ _,
        (min_le_right _ _).trans (min_le_left _ _), (min_le_right _ _).trans (min_le_right _ _)⟩
    have ha := abs_of_pos he
    fin_cases i
    · change ε ≤ l 0 at e1; change ε ≤ 2 / 3 - l 0 at e2
      exact he.ne' (st ε 0 0 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
        (by rw [add_zero, add_zero]; linarith)).1
    · change ε ≤ l 1 at e1; change ε ≤ 2 / 3 - l 1 at e2
      exact he.ne' (st 0 ε 0 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
        (by rw [add_zero, zero_add]; linarith)).2.1
    · change ε ≤ l 2 at e1; change ε ≤ 2 / 3 - l 2 at e2
      exact he.ne' (st 0 0 ε (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
        (by rw [add_zero, zero_add]; linarith)).2.2
  -- a small step along a difference of two coordinates
  have eps : ∀ i j, 0 < l i → l i < 2 / 3 → 0 < l j → l j < 2 / 3 →
      ∃ ε : ℝ, 0 < ε ∧ ε ≤ l i ∧ ε ≤ 2 / 3 - l i ∧ ε ≤ l j ∧ ε ≤ 2 / 3 - l j := fun i j hp hq hp' hq' =>
    ⟨min (min (l i) (2 / 3 - l i)) (min (l j) (2 / 3 - l j)), by
      simp only [lt_min_iff]; exact ⟨⟨hp, by linarith⟩, hp', by linarith⟩,
      (min_le_left _ _).trans (min_le_left _ _), (min_le_left _ _).trans (min_le_right _ _),
      (min_le_right _ _).trans (min_le_left _ _), (min_le_right _ _).trans (min_le_right _ _)⟩
  have t01 : 0 < l 0 → l 0 < 2 / 3 → 0 < l 1 → l 1 < 2 / 3 → False := fun p q p' q' => by
    obtain ⟨ε, he, e1, e2, e3, e4⟩ := eps 0 1 p q p' q'
    have ha := abs_of_pos he; have hb : |-ε| = ε := by rw [abs_neg, ha]
    exact he.ne' (st ε (-ε) 0 (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
      (by rw [add_neg_cancel, add_zero]; linarith)).1
  have t02 : 0 < l 0 → l 0 < 2 / 3 → 0 < l 2 → l 2 < 2 / 3 → False := fun p q p' q' => by
    obtain ⟨ε, he, e1, e2, e3, e4⟩ := eps 0 2 p q p' q'
    have ha := abs_of_pos he; have hb : |-ε| = ε := by rw [abs_neg, ha]
    exact he.ne' (st ε 0 (-ε) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
      (by rw [add_zero, add_neg_cancel]; linarith)).1
  have t12 : 0 < l 1 → l 1 < 2 / 3 → 0 < l 2 → l 2 < 2 / 3 → False := fun p q p' q' => by
    obtain ⟨ε, he, e1, e2, e3, e4⟩ := eps 1 2 p q p' q'
    have ha := abs_of_pos he; have hb : |-ε| = ε := by rw [abs_neg, ha]
    exact he.ne' (st 0 ε (-ε) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) (by linarith)
      (by rw [zero_add, add_neg_cancel]; linarith)).2.1
  have key : ∀ k, l 0 = (w k 0 : ℝ) / 3 → l 1 = (w k 1 : ℝ) / 3 → l 2 = (w k 2 : ℝ) / 3 → ∃ k, l = wr k :=
    fun k c0 c1 c2 => ⟨k, by ext i; fin_cases i <;> assumption⟩
  have tri : ∀ i, l i = 0 ∨ l i = 2 / 3 ∨ (0 < l i ∧ l i < 2 / 3) := fun i => by
    rcases (h1 i).eq_or_lt with e | e
    · exact Or.inl e.symm
    · rcases (h3 i).eq_or_lt with e' | e'
      · exact Or.inr (Or.inl e')
      · exact Or.inr (Or.inr ⟨e, e'⟩)
  have sum1 : ∀ i, 0 < l i → l i < 2 / 3 → l 0 + l 1 + l 2 = 1 := fun i hp hq => by
    by_contra hne; exact one i (lt_of_le_of_ne h2 hne) hp hq
  rcases tri 0 with c0 | c0 | ⟨c0, c0'⟩ <;> rcases tri 1 with c1 | c1 | ⟨c1, c1'⟩ <;>
    rcases tri 2 with c2 | c2 | ⟨c2, c2'⟩
  · exact key 0 (by simp [w, c0]) (by simp [w, c1]) (by simp [w, c2])
  · exact key 3 (by simp [w, c0]) (by simp [w, c1]) (by simp [w, c2])
  · exact absurd (sum1 2 c2 c2') (by linarith)
  · exact key 2 (by simp [w, c0]) (by simp [w, c1]) (by simp [w, c2])
  · linarith
  · exact key 7 (by simp [w, c0]) (by simp [w, c1]) (by have := sum1 2 c2 c2'; simp [w]; linarith)
  · exact absurd (sum1 1 c1 c1') (by linarith)
  · exact key 9 (by simp [w, c0]) (by have := sum1 1 c1 c1'; simp [w]; linarith) (by simp [w, c2])
  · exact (t12 c1 c1' c2 c2').elim
  · exact key 1 (by simp [w, c0]) (by simp [w, c1]) (by simp [w, c2])
  · linarith
  · exact key 5 (by simp [w, c0]) (by simp [w, c1]) (by have := sum1 2 c2 c2'; simp [w]; linarith)
  · linarith
  · linarith
  · linarith
  · exact key 4 (by simp [w, c0]) (by have := sum1 1 c1 c1'; simp [w]; linarith) (by simp [w, c2])
  · linarith
  · exact (t12 c1 c1' c2 c2').elim
  · exact absurd (sum1 0 c0 c0') (by linarith)
  · exact key 8 (by have := sum1 0 c0 c0'; simp [w]; linarith) (by simp [w, c1]) (by simp [w, c2])
  · exact (t02 c0 c0' c2 c2').elim
  · exact key 6 (by have := sum1 0 c0 c0'; simp [w]; linarith) (by simp [w, c1]) (by simp [w, c2])
  · linarith
  · exact (t02 c0 c0' c2 c2').elim
  · exact (t01 c0 c0' c1 c1').elim
  · exact (t01 c0 c0' c1 c1').elim
  · exact (t01 c0 c0' c1 c1').elim

/-- For some corner `m`: `2m = 2a + b − v`. -/
def rel (v a b : Fin 10) : Prop := ∃ m, ∀ t, 2 * w m t = 2 * w a t + w b t - w v t

instance (v a b : Fin 10) : Decidable (rel v a b) := by unfold rel; infer_instance

set_option maxRecDepth 20000 in
set_option maxHeartbeats 2000000 in
/-- **Only the kept corner, with the corners `2eᵢ`, satisfies the relations.** -/
lemma comb : ∀ v a b : Fin 10, v ≠ a → v ≠ b → a ≠ b → rel v a b → rel v b a → v = 0 ∧ (1 ≤ a.val ∧ a.val ≤ 3) := by
  decide


/-- The corner `2eᵢ`. -/
def ec (i : Fin 3) : Fin 10 := ⟨i.val + 1, by omega⟩

lemma ec_rel : ∀ i j : Fin 3, i ≠ j → rel 0 (ec i) (ec j) := by decide

lemma zero_ne_ec : ∀ i : Fin 3, (0 : Fin 10) ≠ ec i := by decide

lemma fin3_univ : ∀ i j k : Fin 3, i ≠ j → k ≠ i → k ≠ j → (Finset.univ : Finset (Fin 3)) = {k, i, j} := by decide

lemma fin3_cases : ∀ i j k : Fin 3, i ≠ j → k ≠ i → k ≠ j → ∀ t, t = i ∨ t = j ∨ t = k := by decide

lemma fin3_third : ∀ i j : Fin 3, ∃ k, k ≠ i ∧ k ≠ j := by decide

lemma w_zero (t : Fin 3) : w 0 t = 0 := by fin_cases t <;> rfl

lemma w_ec (i : Fin 3) : wr (ec i) = (2 / 3 : ℝ) • Pi.single i 1 := by
  ext t; fin_cases i <;> fin_cases t <;> simp [wr, w, ec]

lemma wr_injective : Function.Injective wr := by
  intro a b h
  have h' : ∀ t, w a t = w b t := fun t => by
    have := congrFun h t
    simp only [wr, div_left_inj' (show (3 : ℝ) ≠ 0 by norm_num)] at this
    exact_mod_cast this
  revert h'; clear h; revert a b; decide

/-! ### The kept corner goes to the kept corner -/

section
variable {E : Type*} [AddCommGroup E] [Module ℝ E]

/-- The edges from the kept corner, as a linear map. -/
noncomputable def lin (O : E) (X : Fin 3 → E) : (Fin 3 → ℝ) →ₗ[ℝ] E := Fintype.linearCombination ℝ (fun i => X i - O)

lemma lin_apply (O : E) (X : Fin 3 → E) (l : Fin 3 → ℝ) : lin O X l = ∑ i, l i • (X i - O) := rfl

lemma lin_single (O : E) (X : Fin 3 → E) (i : Fin 3) : lin O X (Pi.single i 1) = X i - O := by
  simp [lin_apply, Pi.single_apply]

lemma lin_injective {O : E} {X : Fin 3 → E} (h : LinearIndependent ℝ (fun i => X i - O)) :
    Function.Injective (lin O X) := 
  (injective_iff_map_eq_zero _).2 fun l hl => funext (Fintype.linearIndependent_iff.1 h l hl)

lemma mem_cutTet_iff_lin (O : E) (X : Fin 3 → E) (x : E) :
    x ∈ cutTet O (X 0) (X 1) (X 2) ↔ ∃ l ∈ cell, x = O + lin O X l := by
  constructor
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, hs, u1, u2, u3, rfl⟩
    refine ⟨![l₁, l₂, l₃], ⟨fun i => ?_, by simpa [Fin.sum_univ_three] using hs, fun i => ?_⟩, ?_⟩
    · fin_cases i <;> simpa
    · fin_cases i <;> simpa
    · simp [lin_apply, Fin.sum_univ_three]; abel
  · rintro ⟨l, ⟨hl, hs, hu⟩, rfl⟩
    refine ⟨l 0, l 1, l 2, hl 0, hl 1, hl 2, by simpa [Fin.sum_univ_three] using hs, hu 0, hu 1, hu 2, ?_⟩
    simp [lin_apply, Fin.sum_univ_three]; abel

/-- **The kept corner goes to the kept corner.** An injective affine map that carries the piece of the tetrahedron
`O, X₀, X₁, X₂` onto the piece of `O', Y₀, Y₁, Y₂` carries `O` to `O'` and permutes the outer corners. -/
theorem kept_corner_to_kept_corner {O O' : E} {X Y : Fin 3 → E} (hX : LinearIndependent ℝ (fun i => X i - O))
    (hY : LinearIndependent ℝ (fun i => Y i - O')) (φ : E →ᵃ[ℝ] E) (hφ : Function.Injective φ)
    (h : φ '' cutTet O (X 0) (X 1) (X 2) = cutTet O' (Y 0) (Y 1) (Y 2)) :
    φ O = O' ∧ ∃ σ : Equiv.Perm (Fin 3), ∀ i, φ (X i) = Y (σ i) := by
  have iX := lin_injective hX
  have iY := lin_injective hY
  have hφl : Function.Injective φ.linear := φ.linear_injective_iff.2 hφ
  have ev : ∀ l, φ (O + lin O X l) = φ O + φ.linear (lin O X l) := fun l => by
    rw [add_comm O, ← vadd_eq_add, φ.map_vadd, vadd_eq_add, add_comm]
  -- each corner goes to a corner
  have corner : ∀ k, ∃ m, φ (O + lin O X (wr k)) = O' + lin O' Y (wr m) := by
    intro k
    obtain ⟨hk, hk'⟩ := cell_corner k
    have hm : φ (O + lin O X (wr k)) ∈ cutTet O' (Y 0) (Y 1) (Y 2) := h ▸ ⟨_, (mem_cutTet_iff_lin _ _ _).2 ⟨_, hk, rfl⟩, rfl⟩
    obtain ⟨l, hl, e⟩ := (mem_cutTet_iff_lin _ _ _).1 hm
    have hc : IsCorner cell l := by
      refine ⟨hl, fun d h1 h2 => ?_⟩
      have m1 : O' + lin O' Y (l + d) ∈ φ '' cutTet O (X 0) (X 1) (X 2) := h ▸ (mem_cutTet_iff_lin _ _ _).2 ⟨_, h1, rfl⟩
      have m2 : O' + lin O' Y (l - d) ∈ φ '' cutTet O (X 0) (X 1) (X 2) := h ▸ (mem_cutTet_iff_lin _ _ _).2 ⟨_, h2, rfl⟩
      obtain ⟨y, hy, ey⟩ := m1
      obtain ⟨z, hz, ez⟩ := m2
      obtain ⟨a, ha, rfl⟩ := (mem_cutTet_iff_lin _ _ _).1 hy
      obtain ⟨b, hb, rfl⟩ := (mem_cutTet_iff_lin _ _ _).1 hz
      rw [ev] at ey ez e
      rw [map_add] at ey
      rw [map_sub] at ez
      have hab : a + b = wr k + wr k := by
        apply iX; apply hφl
        simp only [map_add]
        have := congrArg₂ (· + ·) ey ez
        rw [← sub_eq_zero] at this e ⊢
        have h2 : (φ O + φ.linear (lin O X a) + (φ O + φ.linear (lin O X b)) -
          (O' + (lin O' Y l + lin O' Y d) + (O' + (lin O' Y l - lin O' Y d)))) -
          (2 : ℝ) • (φ O + φ.linear (lin O X (wr k)) - (O' + lin O' Y l)) = 0 := by rw [this, e]; simp
        rw [← h2]; module
      have hd := hk' (a - wr k) (by rw [add_sub_cancel]; exact ha)
        (by rw [show wr k - (a - wr k) = b by rw [← sub_eq_zero, show wr k - (a - wr k) - b = wr k + wr k - (a + b) by abel, hab, sub_self]]; exact hb)
      rw [sub_eq_zero.1 hd, e] at ey
      apply iY
      rw [map_zero]
      have := add_left_cancel ey
      exact (left_eq_add.1 this)
    obtain ⟨m, rfl⟩ := corner_cell hc
    exact ⟨m, e⟩
  choose τ hτ using corner
  have τi : Function.Injective τ := by
    intro a b hab
    have := (hτ a).trans ((hab ▸ rfl : O' + lin O' Y (wr (τ a)) = O' + lin O' Y (wr (τ b))).trans (hτ b).symm)
    exact wr_injective (iX (add_left_cancel (hφ this)))
  -- the relations are kept
  have hrel : ∀ v a b, rel v a b → rel (τ v) (τ a) (τ b) := by
    rintro v a b ⟨m, hm⟩
    refine ⟨τ m, fun t => ?_⟩
    have e0 : (2 : ℝ) • wr m = (2 : ℝ) • wr a + wr b - wr v := by
      ext s; have := hm s; simp only [wr, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul]
      have h' : (2 : ℝ) * w m s = 2 * w a s + w b s - w v s := by exact_mod_cast this
      linarith
    have e1 : (2 : ℝ) • wr (τ m) = (2 : ℝ) • wr (τ a) + wr (τ b) - wr (τ v) := by
      apply iY
      have hm' := hτ m; have ha' := hτ a; have hb' := hτ b; have hv' := hτ v
      rw [ev] at hm' ha' hb' hv'
      have e0' := congrArg (fun l => φ.linear (lin O X l)) e0
      simp only [map_add, map_sub, map_smul] at e0' ⊢
      have r : ∀ k, φ O + φ.linear (lin O X (wr k)) = O' + lin O' Y (wr (τ k)) →
          lin O' Y (wr (τ k)) = φ O - O' + φ.linear (lin O X (wr k)) := fun k hk => by
        rw [eq_sub_of_add_eq' hk.symm]; abel
      rw [r m hm', r a ha', r b hb', r v hv', smul_add, e0']; module
    have := congrFun e1 t
    simp only [wr, Pi.smul_apply, Pi.add_apply, Pi.sub_apply, smul_eq_mul] at this
    have h' : (2 : ℝ) * w (τ m) t = 2 * w (τ a) t + w (τ b) t - w (τ v) t := by linarith
    exact_mod_cast h'
  have cmb : ∀ i j : Fin 3, i ≠ j → τ 0 = 0 ∧ (1 ≤ (τ (ec i)).val ∧ (τ (ec i)).val ≤ 3) := fun i j hij =>
    comb _ _ _ (fun e => zero_ne_ec i (τi e)) (fun e => zero_ne_ec j (τi e))
      (fun e => hij (by have := congrArg Fin.val (τi e); simp only [ec] at this; omega))
      (hrel _ _ _ (ec_rel i j hij)) (hrel _ _ _ (ec_rel j i hij.symm))
  have hO : φ O = O' := by
    have h0 := hτ 0
    have z : wr 0 = 0 := by ext t; simp [wr, w_zero]
    rw [(cmb 0 1 (by decide)).1, z] at h0
    simpa using h0
  have hv : ∀ i : Fin 3, 1 ≤ (τ (ec i)).val ∧ (τ (ec i)).val ≤ 3 := fun i => by
    fin_cases i
    · exact (cmb 0 1 (by decide)).2
    · exact (cmb 1 0 (by decide)).2
    · exact (cmb 2 0 (by decide)).2
  let s : Fin 3 → Fin 3 := fun i => ⟨(τ (ec i)).val - 1, by have := hv i; omega⟩
  have hs : ∀ i, ec (s i) = τ (ec i) := fun i => Fin.ext (by have := hv i; show (τ (ec i)).val - 1 + 1 = _; omega)
  have si : Function.Injective s := by
    intro i j hij
    have := τi ((hs i).symm.trans ((congrArg ec hij).trans (hs j)))
    have := congrArg Fin.val this
    simp only [ec] at this; exact Fin.ext (by omega)
  refine ⟨hO, Equiv.ofBijective s (Finite.injective_iff_bijective.1 si), fun i => ?_⟩
  have hi := hτ (ec i)
  rw [← hs, w_ec, w_ec, ev, hO] at hi
  simp only [map_smul, lin_single] at hi
  have hi' := smul_right_injective E (show (2 / 3 : ℝ) ≠ 0 by norm_num) (add_left_cancel hi)
  have e2 : φ (X i) = φ O + φ.linear (X i - O) := by rw [← lin_single O X i, ← ev, lin_single]; congr 1; abel
  rw [e2, hO]
  show O' + φ.linear (X i - O) = Y (s i)
  rw [show φ.linear (X i - O) = Y (s i) - O' from hi']; abel

end

/-! ### Lemma 3 -/

section
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] [Fact (finrank ℝ E = 3)]

omit [FiniteDimensional ℝ E] [Fact (finrank ℝ E = 3)] in
/-- **Lemma 3 (a), "only if"**, for any two tetrahedra: congruent pieces have the same unordered triple of distances from
the kept corner. -/
theorem dist_of_piece_congr {O O' : E} {X Y : Fin 3 → E} (hX : LinearIndependent ℝ (fun i => X i - O))
    (hY : LinearIndependent ℝ (fun i => Y i - O')) {φ : E → E} (hφ : Isometry φ)
    (h : φ '' cutTet O (X 0) (X 1) (X 2) = cutTet O' (Y 0) (Y 1) (Y 2)) :
    φ O = O' ∧ ∃ σ : Equiv.Perm (Fin 3), (∀ i, φ (X i) = Y (σ i)) ∧ ∀ i, dist O (X i) = dist O' (Y (σ i)) := by
  obtain ⟨h0, σ, hσ⟩ := kept_corner_to_kept_corner hX hY hφ.affineIsometryOfStrictConvexSpace.toAffineMap hφ.injective h
  have h0' : φ O = O' := h0
  have hσ' : ∀ i, φ (X i) = Y (σ i) := hσ
  exact ⟨h0', σ, hσ', fun i => by rw [← h0', ← hσ', hφ.dist_eq]⟩

/-- **Lemma 3 (a).** Two tetrahedra with kept corners `O`, `O'` and equilateral faces of the same edge `ℓ` opposite them:
the pieces are congruent, mirror images allowed, exactly when the three distances from `O` to the corners of its face and
the three from `O'` agree as unordered triples. -/
theorem lemma3_a (O O' : E) (X Y : Fin 3 → E) (ℓ : ℝ) (hX : LinearIndependent ℝ (fun i => X i - O))
    (hY : LinearIndependent ℝ (fun i => Y i - O')) (eX : ∀ i j, i ≠ j → dist (X i) (X j) = ℓ)
    (eY : ∀ i j, i ≠ j → dist (Y i) (Y j) = ℓ) :
    (∃ φ : E → E, Isometry φ ∧ φ '' cutTet O (X 0) (X 1) (X 2) = cutTet O' (Y 0) (Y 1) (Y 2)) ↔
      ∃ σ : Equiv.Perm (Fin 3), ∀ i, dist O (X i) = dist O' (Y (σ i)) := by
  constructor
  · rintro ⟨φ, hφ, h⟩
    obtain ⟨-, σ, -, hσ⟩ := dist_of_piece_congr hX hY hφ h
    exact ⟨σ, hσ⟩
  · rintro ⟨σ, hσ⟩
    exact piece_congr_of_triples O O' X Y ℓ hX eX eY σ hσ

/-- `s` is a mirror plane of `P`: a plane, and the reflection in it carries `P` onto itself. -/
def IsMirrorPlane (s : AffineSubspace ℝ E) (P : Set E) : Prop :=
  finrank ℝ s.direction = 2 ∧ ∃ _ : Nonempty s, EuclideanGeometry.reflection s '' P = P

/-- **Lemma 3 (b).** The mirror planes of the piece are exactly the planes through the kept corner `O`, an outer corner
`X k` and the midpoint of the opposite side `X i, X j`, for the numberings `i, j, k` with `O` at equal distances from
`X i` and `X j`. -/
theorem lemma3_b (O : E) (X : Fin 3 → E) (ℓ : ℝ) (hX : LinearIndependent ℝ (fun i => X i - O))
    (eX : ∀ i j, i ≠ j → dist (X i) (X j) = ℓ) (s : AffineSubspace ℝ E) :
    IsMirrorPlane s (cutTet O (X 0) (X 1) (X 2)) ↔ ∃ i j k : Fin 3, i ≠ j ∧ k ≠ i ∧ k ≠ j ∧
      dist O (X i) = dist O (X j) ∧ s = affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)} := by
  -- the plane through the three points
  have plane : ∀ i j k : Fin 3, i ≠ j → k ≠ i → k ≠ j →
      finrank ℝ (affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)}).direction = 2 := by
    intro i j k hij hki hkj
    have hli : LinearIndependent ℝ ![X k - O, midpoint ℝ (X i) (X j) - O] := by
      rw [LinearIndependent.pair_iff]
      intro a b hab
      have hm : midpoint ℝ (X i) (X j) - O = (1 / 2 : ℝ) • (X i - O) + (1 / 2 : ℝ) • (X j - O) := by
        rw [midpoint_eq_smul_add, invOf_eq_inv]; module
      rw [hm] at hab
      have := Fintype.linearIndependent_iff.1 hX (fun t => if t = k then a else b / 2) (by
        rw [← hab]
        have : (Finset.univ : Finset (Fin 3)) = {k, i, j} := fin3_univ i j k hij hki hkj
        rw [this, Finset.sum_insert (by simp [hki, hkj]), Finset.sum_insert (by simp [hij]), Finset.sum_singleton]
        simp only [ite_true, ite_eq_right hki.symm, ite_eq_right hkj.symm]; module)
      have h1 := this k; have h2 := this i
      simp only [ite_true, ite_eq_right hki.symm] at h1 h2
      exact ⟨h1, by linarith⟩
    rw [direction_affineSpan, vectorSpan_eq_span_vsub_set_right ℝ (Set.mem_insert O _)]
    have : Submodule.span ℝ ((fun x => x -ᵥ O) '' {O, X k, midpoint ℝ (X i) (X j)}) =
        Submodule.span ℝ (Set.range ![X k - O, midpoint ℝ (X i) (X j) - O]) := by
      rw [Set.image_insert_eq, Set.image_pair, vsub_self, Submodule.span_insert_zero, Matrix.range_cons, Matrix.range_cons,
        Matrix.range_empty, Set.union_empty]; rfl
    rw [this, finrank_span_eq_card hli]; rfl
  constructor
  · rintro ⟨h2, hne, h⟩
    have hiso : Isometry (EuclideanGeometry.reflection s) := (EuclideanGeometry.reflection s).isometry
    obtain ⟨h0, σ, hσ, hd⟩ := dist_of_piece_congr hX hX hiso h
    have hσ2 : ∀ i, σ (σ i) = i := fun i => by
      have e := EuclideanGeometry.reflection_reflection s (X i)
      rw [hσ, hσ] at e
      exact hX.injective (by simp only [e])
    have hO : O ∈ s := (EuclideanGeometry.reflection_eq_self_iff O).1 h0
    -- the permutation is not the identity
    have hne1 : ∃ i, σ i ≠ i := by
      by_contra hc; push Not at hc
      have hle : Submodule.span ℝ (Set.range fun i => X i - O) ≤ s.direction := by
        rw [Submodule.span_le]; rintro _ ⟨i, rfl⟩
        exact AffineSubspace.vsub_mem_direction ((EuclideanGeometry.reflection_eq_self_iff _).1 (by rw [hσ, hc])) hO
      have := Submodule.finrank_mono hle
      rw [finrank_span_eq_card hX, h2] at this
      simp at this
    obtain ⟨i, hi⟩ := hne1
    obtain ⟨k, hk1, hk2⟩ : ∃ k, k ≠ i ∧ k ≠ σ i := fin3_third i (σ i)
    have hk : σ k = k := by
      by_contra hc
      have h1 : σ k ≠ i := fun e => hk2 (by rw [← e, hσ2])
      have h3 : σ k ≠ σ i := fun e => hk1 (σ.injective e)
      generalize σ k = a at hc h1 h3
      generalize σ i = b at hi hk2 h3
      clear hσ hσ2 hd
      revert i k a b; decide
    refine ⟨i, σ i, k, hi.symm, hk1, hk2, hd i, ?_⟩
    have hle : affineSpan ℝ {O, X k, midpoint ℝ (X i) (X (σ i))} ≤ s := by
      rw [affineSpan_le]
      rintro x (rfl | rfl | rfl)
      · exact hO
      · exact (EuclideanGeometry.reflection_eq_self_iff _).1 (by rw [hσ, hk])
      · refine (EuclideanGeometry.reflection_eq_self_iff _).1 ?_
        have := (EuclideanGeometry.reflection s).toAffineEquiv.toAffineMap.map_midpoint (X i) (X (σ i))
        have e : EuclideanGeometry.reflection s (midpoint ℝ (X i) (X (σ i))) =
          midpoint ℝ (EuclideanGeometry.reflection s (X i)) (EuclideanGeometry.reflection s (X (σ i))) := this
        rw [e, hσ, hσ, hσ2, midpoint_comm]
    refine (AffineSubspace.eq_of_direction_eq_of_nonempty_of_le ?_ ⟨O, subset_affineSpan ℝ _ (by simp)⟩ hle).symm
    exact Submodule.eq_of_le_of_finrank_eq (AffineSubspace.direction_le hle)
      (by rw [plane i (σ i) k hi.symm hk1 hk2, h2])
  · rintro ⟨i, j, k, hij, hki, hkj, hd, rfl⟩
    have mO : O ∈ affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)} := subset_affineSpan ℝ _ (by simp)
    have mk : X k ∈ affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)} := subset_affineSpan ℝ _ (by simp)
    have mm : midpoint ℝ (X i) (X j) ∈ affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)} := subset_affineSpan ℝ _ (by simp)
    refine ⟨plane i j k hij hki hkj, ⟨⟨O, mO⟩⟩, ?_⟩
    have : Nonempty (affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)}) := ⟨⟨O, mO⟩⟩
    set s := affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)} with hs
    -- the half side is perpendicular to the plane
    have perp : ∀ P, dist P (X i) = dist P (X j) → ⟪P - midpoint ℝ (X i) (X j), X i - X j⟫ = 0 := by
      intro P hP
      rw [dist_eq_norm, dist_eq_norm] at hP
      have h1 : P - X i = (P - midpoint ℝ (X i) (X j)) - (1 / 2 : ℝ) • (X i - X j) := by
        rw [midpoint_eq_smul_add, invOf_eq_inv]; module
      have h2 : P - X j = (P - midpoint ℝ (X i) (X j)) + (1 / 2 : ℝ) • (X i - X j) := by
        rw [midpoint_eq_smul_add, invOf_eq_inv]; module
      have e1 := norm_sub_sq_real (P - midpoint ℝ (X i) (X j)) ((1 / 2 : ℝ) • (X i - X j))
      have e2 := norm_add_sq_real (P - midpoint ℝ (X i) (X j)) ((1 / 2 : ℝ) • (X i - X j))
      rw [← h1, hP] at e1; rw [← h2] at e2
      rw [real_inner_smul_right] at e1 e2; linarith
    have hv : (1 / 2 : ℝ) • (X i - X j) ∈ s.directionᗮ := by
      rw [Submodule.mem_orthogonal]
      have hle : s.direction ≤ (ℝ ∙ (X i - X j))ᗮ := by
        rw [hs, direction_affineSpan, vectorSpan_eq_span_vsub_set_right ℝ (show midpoint ℝ (X i) (X j) ∈
          ({O, X k, midpoint ℝ (X i) (X j)} : Set E) by simp), Submodule.span_le]
        rintro _ ⟨x, (rfl | rfl | rfl), rfl⟩
        · exact Submodule.mem_orthogonal_singleton_iff_inner_left.2 (perp _ hd)
        · exact Submodule.mem_orthogonal_singleton_iff_inner_left.2 (perp _ (by rw [eX k i hki, eX k j hkj]))
        · simp
      intro u hu
      rw [real_inner_smul_right, Submodule.mem_orthogonal_singleton_iff_inner_left.1 (hle hu), mul_zero]
    have ri : EuclideanGeometry.reflection s (X i) = X j := by
      have := EuclideanGeometry.reflection_orthogonal_vadd mm hv
      rw [vadd_eq_add, vadd_eq_add, show (1 / 2 : ℝ) • (X i - X j) + midpoint ℝ (X i) (X j) = X i by
        rw [midpoint_eq_smul_add, invOf_eq_inv]; module] at this
      rw [this, midpoint_eq_smul_add, invOf_eq_inv]; module
    have rj : EuclideanGeometry.reflection s (X j) = X i := (congrArg _ ri).symm.trans (EuclideanGeometry.reflection_reflection s (X i))
    have rk : EuclideanGeometry.reflection s (X k) = X k := (EuclideanGeometry.reflection_eq_self_iff _).2 mk
    have rO : EuclideanGeometry.reflection s O = O := (EuclideanGeometry.reflection_eq_self_iff _).2 mO
    let L := (EuclideanGeometry.reflection s).linearIsometryEquiv
    have hf : ∀ x, EuclideanGeometry.reflection s x = O + L (x - O) := fun x => by
      have := (EuclideanGeometry.reflection s).map_vadd O (x - O)
      rw [vadd_eq_add, vadd_eq_add, sub_add_cancel, rO] at this
      rw [this, add_comm]
    have hL : ∀ t, L (X t - O) = (X ∘ Equiv.swap i j) t - O := by
      intro t
      rw [eq_sub_iff_add_eq', ← hf]
      rcases fin3_cases i j k hij hki hkj t with rfl | rfl | rfl
      · simp [ri]
      · simp [rj]
      · simp [rk, Equiv.swap_apply_of_ne_of_ne hki hkj]
    have := image_cutTet O O X (X ∘ Equiv.swap i j) L hL
    rw [show (EuclideanGeometry.reflection s : E → E) = fun x => O + L (x - O) from funext hf, this]
    exact cutTet_perm O X (Equiv.swap i j)

/-- **Lemma 3 (b), the existence**: the piece has a mirror plane exactly when two of its three distances are equal. -/
theorem lemma3_b_exists (O : E) (X : Fin 3 → E) (ℓ : ℝ) (hX : LinearIndependent ℝ (fun i => X i - O))
    (eX : ∀ i j, i ≠ j → dist (X i) (X j) = ℓ) :
    (∃ s, IsMirrorPlane s (cutTet O (X 0) (X 1) (X 2))) ↔ ∃ i j : Fin 3, i ≠ j ∧ dist O (X i) = dist O (X j) := by
  constructor
  · rintro ⟨s, hs⟩
    obtain ⟨i, j, -, hij, -, -, hd, -⟩ := (lemma3_b O X ℓ hX eX s).1 hs
    exact ⟨i, j, hij, hd⟩
  · rintro ⟨i, j, hij, hd⟩
    obtain ⟨k, h1, h2⟩ : ∃ k, k ≠ i ∧ k ≠ j := fin3_third i j
    exact ⟨_, (lemma3_b O X ℓ hX eX _).2 ⟨i, j, k, hij, h1, h2, hd, rfl⟩⟩

end

end DeltaHepta.Shape
