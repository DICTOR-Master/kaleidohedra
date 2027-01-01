/-
The distance counts as counts of corners in space (1 January 2027): the step from the exact coordinates of the five
Johnson deltahedra (`Coords.lean`, `Table1.lean`) to the integer vectors of `Terms.lean`.

* `shellPts P F n`: the corners in space of whole shell `n` of the solid with corners `P` and faces `F`, centre `O = 0`:
  the points that are corners (`Shape.IsCorner`: not the middle of a segment of the piece) of a tile of whole shell `n`
  in the cone over some face: the pieces moved to the positions `i + j + k = n` and the turned pieces at
  `i + j + k = n − 1` (`Cone.tile`, the tiles of Theorem 1 (c)).
* `mem_shellPts`: they are the points `(u₁X₁ + u₂X₂ + u₃X₃)/3`, `X₁, X₂, X₃` the corners of a face and `u` one of the
  triples `shellCorners n` of `Counts.lean`.
* `nine_norm`: `9|X|² = s Σ uᵢ|Xᵢ|² − ℓ²(s² − Q)/2`, `s = Σ uᵢ`, `Q = Σ uᵢ²`, for a face with sides `ℓ`.
* `squares_eq`: for a solid with two distances from `O` the values `9|X|²` are one quadratic form for each number of far
  corners of a face.
* `dist_count_J12`, `_J13`, `_J84`, `_J51`, `_J17`: **the number of distinct distances from the centre among the corners in
  space of whole shell `n` is `distJ.. n`**, the count of integer vectors, for every `n`. `space_J17`, `space_J13`,
  `space_J51_eq`, `space_J51_lt`, `space_J84_not_quasiPoly`, `space_terms`: the results on these counts, for the corners
  in space.

The solids have the edges of `Coords.lean` and `Table1.lean` (2 or 4); the number of distinct distances does not depend
on the size. With Claude (Anthropic).
-/
import DeltahedraHeptahedra.ShapeConverse
import DeltahedraHeptahedra.Cone
import DeltahedraHeptahedra.Coords
import DeltahedraHeptahedra.Table1
import DeltahedraHeptahedra.Distances.RealCounts

open scoped RealInnerProductSpace
open Module Finset HeptaPyr DehnCanon.Library DictoHeptahedraProof DeltaHepta DeltaHepta.Shape DeltaHepta.Cone

namespace DeltaDist

/-! ### The corners of a tile -/

section
variable {V W : Type*} [AddCommGroup V] [Module ℝ V] [AddCommGroup W] [Module ℝ W]

/-- An injective affine map carries corners to corners. -/
lemma isCorner_image (A : V →ₗ[ℝ] W) (hA : Function.Injective A) (c : W) (S : Set V) (x : W) :
    IsCorner ((fun l => c + A l) '' S) x ↔ ∃ v, IsCorner S v ∧ x = c + A v := by
  constructor
  · rintro ⟨⟨v, hv, rfl⟩, h⟩
    refine ⟨v, ⟨hv, fun d h1 h2 => ?_⟩, rfl⟩
    exact hA (by rw [map_zero]; exact h (A d) ⟨_, h1, by simp only [map_add]; abel⟩ ⟨_, h2, by simp only [map_sub]; abel⟩)
  · rintro ⟨v, ⟨hv, h⟩, rfl⟩
    refine ⟨⟨v, hv, rfl⟩, fun d h1 h2 => ?_⟩
    obtain ⟨a, ha, ea⟩ := h1
    obtain ⟨b, hb, eb⟩ := h2
    simp only at ea eb
    have e1 : A a = A v + d := by rw [add_assoc] at ea; exact add_left_cancel ea
    have e2 : A b = A v - d := by rw [add_sub_assoc] at eb; exact add_left_cancel eb
    have e3 : a + b = v + v := hA (by rw [map_add, map_add, e1, e2]; abel)
    have e4 := h (a - v) (by rw [add_sub_cancel]; exact ha)
      (by rw [show v - (a - v) = b by rw [← sub_eq_zero, show v - (a - v) - b = v + v - (a + b) by abel, e3, sub_self]]; exact hb)
    rw [sub_eq_zero.1 e4] at e1
    exact left_eq_add.1 e1

/-- The corners of a cell. -/
lemma isCorner_cell (v : Fin 3 → ℝ) : IsCorner cell v ↔ ∃ m, v = wr m :=
  ⟨corner_cell, by rintro ⟨m, rfl⟩; exact cell_corner m⟩

lemma cutTet_image (O : V) (X : Fin 3 → V) : cutTet O (X 0) (X 1) (X 2) = (fun l => O + lin O X l) '' cell := by
  ext x; rw [mem_cutTet_iff_lin]; constructor
  · rintro ⟨l, hl, rfl⟩; exact ⟨l, hl, rfl⟩
  · rintro ⟨l, hl, rfl⟩; exact ⟨l, hl, rfl⟩

lemma lin_three (O : V) (X : Fin 3 → V) (l : Fin 3 → ℝ) :
    lin O X l = l 0 • (X 0 - O) + l 1 • (X 1 - O) + l 2 • (X 2 - O) := by
  rw [lin_apply, Fin.sum_univ_three]

/-- The corners of the moved piece at `(i, j, k)`. -/
lemma corner_tile_false {X : Fin 3 → V} (hX : LinearIndependent ℝ (fun i => X i - 0)) (i j k : ℕ) (x : V) :
    IsCorner (tile 0 (X 0) (X 1) (X 2) false i j k) x ↔ ∃ m, x = lin 0 X (fun t => ((![(i : ℤ), j, k] t * 2 + w m t : ℤ) : ℝ) / 3) := by
  have e : tile 0 (X 0) (X 1) (X 2) false i j k =
      (fun l => (latv (stp 0 (X 0)) (stp 0 (X 1)) (stp 0 (X 2)) i j k) + lin 0 X l) '' cell := by
    simp only [tile, Bool.false_eq_true, ↓reduceIte, tshift]
    rw [cutTet_image, Set.image_image]
    exact Set.image_congr fun l _ => by abel
  rw [e, isCorner_image _ (lin_injective hX)]
  simp only [isCorner_cell]
  constructor
  · rintro ⟨v, ⟨m, rfl⟩, rfl⟩
    refine ⟨m, ?_⟩
    rw [lin_three, lin_three]; simp [latv, stp, wr]; module
  · rintro ⟨m, rfl⟩
    refine ⟨_, ⟨m, rfl⟩, ?_⟩
    rw [lin_three, lin_three]; simp [latv, stp, wr]; module

/-- The corners of the turned piece at `(i, j, k)`. -/
lemma corner_tile_true {X : Fin 3 → V} (hX : LinearIndependent ℝ (fun i => X i - 0)) (i j k : ℕ) (x : V) :
    IsCorner (tile 0 (X 0) (X 1) (X 2) true i j k) x ↔
      ∃ m, x = lin 0 X (fun t => ((![(i : ℤ), j, k] t * 2 + 2 - w m t : ℤ) : ℝ) / 3) := by
  have e : tile 0 (X 0) (X 1) (X 2) true i j k =
      (fun l => (latv (stp 0 (X 0)) (stp 0 (X 1)) (stp 0 (X 2)) i j k + (stp 0 (X 0) + stp 0 (X 1) + stp 0 (X 2))) +
        (-lin 0 X) l) '' cell := by
    simp only [tile, ↓reduceIte, tshift]
    rw [cutTet_image, Set.image_image, Set.image_image]
    refine Set.image_congr fun l _ => ?_
    simp only [DictoHeptahedraProof.refl, LinearMap.neg_apply]; module
  have hi : Function.Injective (-lin 0 X) := fun a b h => lin_injective hX (neg_injective h)
  rw [e, isCorner_image _ hi]
  simp only [isCorner_cell]
  constructor
  · rintro ⟨v, ⟨m, rfl⟩, rfl⟩
    refine ⟨m, ?_⟩
    rw [LinearMap.neg_apply, lin_three, lin_three]; simp [latv, stp, wr]; module
  · rintro ⟨m, rfl⟩
    refine ⟨_, ⟨m, rfl⟩, ?_⟩
    rw [LinearMap.neg_apply, lin_three, lin_three]; simp [latv, stp, wr]; module

end

/-! ### The triples -/

/-- The triple as a function. -/
def tv (u : P3) : Fin 3 → ℤ := ![(u.1 : ℤ), u.2.1, u.2.2]

lemma mem_cornersU_iff (u p : P3) : u ∈ cornersU p ↔ ∃ m, ∀ t, tv u t = tv p t * 2 + w m t := by
  obtain ⟨a, b, c⟩ := u; obtain ⟨i, j, k⟩ := p
  constructor
  · intro h
    simp only [cornersU, mem_insert, mem_singleton, Prod.mk.injEq] at h
    rcases h with h | h | h | h | h | h | h | h | h | h <;> obtain ⟨h1, h2, h3⟩ := h
    · exact ⟨0, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨1, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨2, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨3, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨4, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨5, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨6, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨7, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨8, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨9, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
  · rintro ⟨m, h⟩
    have h0 := h 0; have h1 := h 1; have h2 := h 2
    simp only [cornersU, mem_insert, mem_singleton, Prod.mk.injEq]
    fin_cases m <;> simp [tv, w] at h0 h1 h2 <;> omega

lemma mem_cornersD_iff (u p : P3) : u ∈ cornersD p ↔ ∃ m, ∀ t, tv u t = tv p t * 2 + 2 - w m t := by
  obtain ⟨a, b, c⟩ := u; obtain ⟨i, j, k⟩ := p
  constructor
  · intro h
    simp only [cornersD, mem_insert, mem_singleton, Prod.mk.injEq] at h
    rcases h with h | h | h | h | h | h | h | h | h | h <;> obtain ⟨h1, h2, h3⟩ := h
    · exact ⟨0, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨1, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨2, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨3, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨4, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨5, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨6, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨7, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨8, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
    · exact ⟨9, fun t => by fin_cases t <;> simp [tv, w] <;> omega⟩
  · rintro ⟨m, h⟩
    have h0 := h 0; have h1 := h 1; have h2 := h 2
    simp only [cornersD, mem_insert, mem_singleton, Prod.mk.injEq]
    fin_cases m <;> simp [tv, w] at h0 h1 h2 <;> omega

lemma mem_shell_iff (n : ℕ) (u : P3) : u ∈ shellCorners n ↔
    (∃ p : P3, p.1 + p.2.1 + p.2.2 = n ∧ u ∈ cornersU p) ∨ (∃ p : P3, p.1 + p.2.1 + p.2.2 + 1 = n ∧ u ∈ cornersD p) := by
  simp only [shellCorners, Finset.mem_union, Finset.mem_biUnion, mem_layer, mem_layerD]

/-- Exchange of the first and the last coordinate. -/
def s13 (u : P3) : P3 := (u.2.2, u.2.1, u.1)
/-- Exchange of the first and the second coordinate. -/
def s12 (u : P3) : P3 := (u.2.1, u.1, u.2.2)

lemma shell_s13 {n : ℕ} {u : P3} (h : u ∈ shellCorners n) : s13 u ∈ shellCorners n := by
  rw [mem_shell_iff] at h ⊢
  obtain ⟨a, b, c⟩ := u
  rcases h with ⟨⟨i, j, k⟩, hp, h⟩ | ⟨⟨i, j, k⟩, hp, h⟩
  · refine Or.inl ⟨(k, j, i), by simp only at hp ⊢; omega, ?_⟩
    simp only [s13, cornersU, mem_insert, mem_singleton, Prod.mk.injEq] at h ⊢
    rcases h with h | h | h | h | h | h | h | h | h | h <;> obtain ⟨rfl, rfl, rfl⟩ := h <;> simp
  · refine Or.inr ⟨(k, j, i), by simp only at hp ⊢; omega, ?_⟩
    simp only [s13, cornersD, mem_insert, mem_singleton, Prod.mk.injEq] at h ⊢
    rcases h with h | h | h | h | h | h | h | h | h | h <;> obtain ⟨rfl, rfl, rfl⟩ := h <;> simp

lemma shell_s12 {n : ℕ} {u : P3} (h : u ∈ shellCorners n) : s12 u ∈ shellCorners n := by
  rw [mem_shell_iff] at h ⊢
  obtain ⟨a, b, c⟩ := u
  rcases h with ⟨⟨i, j, k⟩, hp, h⟩ | ⟨⟨i, j, k⟩, hp, h⟩
  · refine Or.inl ⟨(j, i, k), by simp only at hp ⊢; omega, ?_⟩
    simp only [s12, cornersU, mem_insert, mem_singleton, Prod.mk.injEq] at h ⊢
    rcases h with h | h | h | h | h | h | h | h | h | h <;> obtain ⟨rfl, rfl, rfl⟩ := h <;> simp
  · refine Or.inr ⟨(j, i, k), by simp only at hp ⊢; omega, ?_⟩
    simp only [s12, cornersD, mem_insert, mem_singleton, Prod.mk.injEq] at h ⊢
    rcases h with h | h | h | h | h | h | h | h | h | h <;> obtain ⟨rfl, rfl, rfl⟩ := h <;> simp

/-! ### The corners in space -/

variable {nf nc ne : ℕ}

/-- The corners in space of whole shell `n`, centre `O = 0` (see the header). -/
def shellPts (P : Fin nc → R3) (F : Fin nf → Fin nc × Fin nc × Fin nc) (n : ℕ) : Set R3 :=
  {x | ∃ f, ∃ b : Bool, ∃ i j k : ℕ, (if b then i + j + k + 1 = n else i + j + k = n) ∧
    IsCorner (tile 0 (P (F f).1) (P (F f).2.1) (P (F f).2.2) b i j k) x}

/-- The point with the coordinates `u/3` on the corners of the face `t`. -/
noncomputable def pt3 (P : Fin nc → R3) (t : Fin nc × Fin nc × Fin nc) (u : P3) : R3 :=
  ((u.1 : ℝ) / 3) • P t.1 + ((u.2.1 : ℝ) / 3) • P t.2.1 + ((u.2.2 : ℝ) / 3) • P t.2.2

/-- **The corners in space are the points of the triples of `Counts.lean`.** -/
theorem mem_shellPts {P : Fin nc → R3} {F : Fin nf → Fin nc × Fin nc × Fin nc}
    (hli : ∀ f, LinearIndependent ℝ (fun i => ![P (F f).1, P (F f).2.1, P (F f).2.2] i - 0)) (n : ℕ) (x : R3) :
    x ∈ shellPts P F n ↔ ∃ f, ∃ u ∈ shellCorners n, x = pt3 P (F f) u := by
  have key : ∀ f (u : P3) (l : Fin 3 → ℤ), (∀ t, tv u t = l t) →
      lin 0 ![P (F f).1, P (F f).2.1, P (F f).2.2] (fun t => (l t : ℝ) / 3) = pt3 P (F f) u := by
    intro f u l h
    have h0 := h 0; have h1 := h 1; have h2 := h 2
    rw [lin_three, ← h0, ← h1, ← h2]; simp [tv, pt3]
  constructor
  · rintro ⟨f, b, i, j, k, hb, hx⟩
    cases b
    · obtain ⟨m, rfl⟩ := (corner_tile_false (hli f) i j k x).1 hx
      have hnn : ∀ t, 0 ≤ w m t := by clear hx; revert m; decide
      obtain ⟨u, hu⟩ : ∃ u : P3, ∀ t, tv u t = ![(i : ℤ), j, k] t * 2 + w m t :=
        ⟨((2 * i + w m 0).toNat, (2 * j + w m 1).toNat, (2 * k + w m 2).toNat), fun t => by
          have := hnn t; fin_cases t <;> simp [tv] at * <;> omega⟩
      refine ⟨f, u, (mem_shell_iff n u).2 (Or.inl ⟨(i, j, k), by simpa using hb, (mem_cornersU_iff _ _).2 ⟨m, hu⟩⟩), ?_⟩
      exact key f u _ hu
    · obtain ⟨m, rfl⟩ := (corner_tile_true (hli f) i j k x).1 hx
      have hnn : ∀ t, w m t ≤ 2 := by clear hx; revert m; decide
      obtain ⟨u, hu⟩ : ∃ u : P3, ∀ t, tv u t = ![(i : ℤ), j, k] t * 2 + 2 - w m t :=
        ⟨((2 * i + 2 - w m 0).toNat, (2 * j + 2 - w m 1).toNat, (2 * k + 2 - w m 2).toNat), fun t => by
          have := hnn t; fin_cases t <;> simp [tv] at * <;> omega⟩
      refine ⟨f, u, (mem_shell_iff n u).2 (Or.inr ⟨(i, j, k), by simpa using hb, (mem_cornersD_iff _ _).2 ⟨m, hu⟩⟩), ?_⟩
      exact key f u _ hu
  · rintro ⟨f, u, hu, rfl⟩
    rcases (mem_shell_iff n u).1 hu with ⟨⟨i, j, k⟩, hp, h⟩ | ⟨⟨i, j, k⟩, hp, h⟩
    · obtain ⟨m, hm⟩ := (mem_cornersU_iff _ _).1 h
      exact ⟨f, false, i, j, k, by simpa using hp, (corner_tile_false (hli f) i j k _).2 ⟨m, (key f u _ hm).symm⟩⟩
    · obtain ⟨m, hm⟩ := (mem_cornersD_iff _ _).1 h
      exact ⟨f, true, i, j, k, by simpa using hp, (corner_tile_true (hli f) i j k _).2 ⟨m, (key f u _ hm).symm⟩⟩

/-! ### The squared distances -/

lemma inner_of_dist {A B : R3} {ℓ : ℝ} (h : dist A B = ℓ) : 2 * ⟪A, B⟫ = ⟪A, A⟫ + ⟪B, B⟫ - ℓ ^ 2 := by
  have e := norm_sub_sq_real A B
  rw [← dist_eq_norm, h, ← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq] at e
  linarith

/-- **Nine times the squared distance from `O`.** -/
lemma nine_norm {A B C : R3} {ℓ : ℝ} (hAB : dist A B = ℓ) (hAC : dist A C = ℓ) (hBC : dist B C = ℓ) (a b c : ℝ) :
    9 * ⟪(a / 3) • A + (b / 3) • B + (c / 3) • C, (a / 3) • A + (b / 3) • B + (c / 3) • C⟫ =
      (a + b + c) * (a * ⟪A, A⟫ + b * ⟪B, B⟫ + c * ⟪C, C⟫) - ℓ ^ 2 * (a * b + a * c + b * c) := by
  simp only [inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right]
  rw [real_inner_comm A B, real_inner_comm A C, real_inner_comm B C]
  linear_combination a * b * inner_of_dist hAB + a * c * inner_of_dist hAC + b * c * inner_of_dist hBC

/-- The corners of a face not through `O` are independent. -/
lemma face_indep {A B C : R3} {ℓ h : ℝ} {N : R3} (hℓ : 0 < ℓ) (hh : h ≠ 0) (hAB : dist A B = ℓ) (hAC : dist A C = ℓ)
    (hBC : dist B C = ℓ) (hA : ⟪N, A⟫ = h) (hB : ⟪N, B⟫ = h) (hC : ⟪N, C⟫ = h) :
    LinearIndependent ℝ (fun i => ![A, B, C] i - 0) := by
  rw [Fintype.linearIndependent_iff]
  intro g hg
  rw [Fin.sum_univ_three] at hg
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, sub_zero] at hg
  have h1 := congrArg (fun v => ⟪N, v⟫) hg
  simp only [inner_add_right, real_inner_smul_right, inner_zero_right, hA, hB, hC] at h1
  have hs : g 0 + g 1 + g 2 = 0 := by
    have : (g 0 + g 1 + g 2) * h = 0 := by linear_combination h1
    exact (mul_eq_zero.1 this).resolve_right hh
  have h2 := nine_norm hAB hAC hBC (3 * g 0) (3 * g 1) (3 * g 2)
  simp only [mul_div_cancel_left₀ _ (show (3 : ℝ) ≠ 0 by norm_num)] at h2
  rw [hg, inner_zero_left, show 3 * g 0 + 3 * g 1 + 3 * g 2 = 3 * (g 0 + g 1 + g 2) by ring, hs] at h2
  have h3 : g 0 ^ 2 + g 1 ^ 2 + g 2 ^ 2 = 0 := by
    have h4 : ℓ ^ 2 * (g 0 * g 1 + g 0 * g 2 + g 1 * g 2) = 0 := by linear_combination (1 / 9 : ℝ) * h2
    have h5 := (mul_eq_zero.1 h4).resolve_left (pow_pos hℓ 2).ne'
    linear_combination (g 0 + g 1 + g 2) * hs - 2 * h5
  have z : ∀ i, g i ^ 2 = 0 := fun i => by
    have a := sq_nonneg (g 0); have b := sq_nonneg (g 1); have c := sq_nonneg (g 2)
    fin_cases i
    · show g 0 ^ 2 = 0; linarith
    · show g 1 ^ 2 = 0; linarith
    · show g 2 ^ 2 = 0; linarith
  exact fun i => pow_eq_zero_iff two_ne_zero |>.1 (z i)

/-- The number of far corners (class 1) of a face. -/
def farNo (Cl : Fin nc → Fin 2) (t : Fin nc × Fin nc × Fin nc) : ℕ :=
  (Cl t.1).val + (Cl t.2.1).val + (Cl t.2.2).val

/-- The weight on the far corners, for a face with `m` far corners. -/
def wt (m : ℕ) (u : P3) : ℕ := match m with | 0 => 0 | 1 => u.1 | 2 => u.2.1 + u.2.2 | _ => lev u

/-- The quadratic form `9|X|²` for two distances `√D₀`, `√D₁` from `O` and sides `ℓ`. -/
noncomputable def form (D₀ D₁ ℓ : ℝ) (m : ℕ) (u : P3) : ℝ :=
  lev u * (lev u * D₀ + wt m u * (D₁ - D₀)) - ℓ ^ 2 * (((lev u : ℝ) ^ 2 - qf u) / 2)

/-- The data of a solid with triangular faces of side `ℓ` and two distances from `O = 0`, none of the face planes through
`O`. -/
structure TwoDist (P : Fin nc → R3) (F : Fin nf → Fin nc × Fin nc × Fin nc) (Cl : Fin nc → Fin 2) (D₀ D₁ ℓ : ℝ) :
    Prop where
  pos : 0 < ℓ
  s1 : ∀ f, dist (P (F f).1) (P (F f).2.1) = ℓ
  s2 : ∀ f, dist (P (F f).1) (P (F f).2.2) = ℓ
  s3 : ∀ f, dist (P (F f).2.1) (P (F f).2.2) = ℓ
  plane : ∀ f, ∃ N : R3, ∃ h : ℝ, h ≠ 0 ∧ ⟪N, P (F f).1⟫ = h ∧ ⟪N, P (F f).2.1⟫ = h ∧ ⟪N, P (F f).2.2⟫ = h
  norm : ∀ k, ⟪P k, P k⟫ = if Cl k = 0 then D₀ else D₁

namespace TwoDist
variable {P : Fin nc → R3} {F : Fin nf → Fin nc × Fin nc × Fin nc} {Cl : Fin nc → Fin 2} {D₀ D₁ ℓ : ℝ}

/-- The values `9|X|²` at the corners of whole shell `n` are the values of the forms of its faces. -/
theorem squares_eq (T : TwoDist P F Cl D₀ D₁ ℓ) (n : ℕ) :
    {y | ∃ x ∈ shellPts P F n, y = 9 * ⟪x, x⟫} =
      {y | ∃ f, ∃ u ∈ shellCorners n, y = form D₀ D₁ ℓ (farNo Cl (F f)) u} := by
  have hli : ∀ f, LinearIndependent ℝ (fun i => ![P (F f).1, P (F f).2.1, P (F f).2.2] i - 0) := fun f => by
    obtain ⟨N, h, h0, h1, h2, h3⟩ := T.plane f
    exact face_indep T.pos h0 (T.s1 f) (T.s2 f) (T.s3 f) h1 h2 h3
  have val : ∀ f u, 9 * ⟪pt3 P (F f) u, pt3 P (F f) u⟫ =
      (u.1 + u.2.1 + u.2.2 : ℝ) * (u.1 * (if Cl (F f).1 = 0 then D₀ else D₁) + u.2.1 * (if Cl (F f).2.1 = 0 then D₀ else D₁)
        + u.2.2 * (if Cl (F f).2.2 = 0 then D₀ else D₁)) - ℓ ^ 2 * (u.1 * u.2.1 + u.1 * u.2.2 + u.2.1 * u.2.2) := fun f u => by
    rw [pt3, nine_norm (T.s1 f) (T.s2 f) (T.s3 f), T.norm, T.norm, T.norm]
  -- a permutation that puts the corners of the face in the order of `wt`
  have perm : ∀ f, ∃ σ : P3 → P3, (∀ u ∈ shellCorners n, σ u ∈ shellCorners n) ∧ (∀ u, σ (σ u) = u) ∧
      ∀ u, 9 * ⟪pt3 P (F f) u, pt3 P (F f) u⟫ = form D₀ D₁ ℓ (farNo Cl (F f)) (σ u) := by
    intro f
    simp only [val, farNo]
    have two : ∀ c : Fin 2, c = 0 ∨ c = 1 := by decide
    have t10 : ¬ ((1 : Fin 2) = 0) := by decide
    rcases two (Cl (F f).1) with e1 | e1 <;> rcases two (Cl (F f).2.1) with e2 | e2 <;>
      rcases two (Cl (F f).2.2) with e3 | e3 <;> rw [e1, e2, e3]
    · exact ⟨id, fun _ h => h, fun _ => rfl, fun u => by simp [form, wt, lev, qf]; ring⟩
    · exact ⟨s13, fun _ h => shell_s13 h, fun _ => rfl, fun u => by simp [form, wt, lev, qf, s13]; ring⟩
    · exact ⟨s12, fun _ h => shell_s12 h, fun _ => rfl, fun u => by simp [form, wt, lev, qf, s12]; ring⟩
    · exact ⟨id, fun _ h => h, fun _ => rfl, fun u => by simp [form, wt, lev, qf]; ring⟩
    · exact ⟨id, fun _ h => h, fun _ => rfl, fun u => by simp [form, wt, lev, qf]; ring⟩
    · exact ⟨s12, fun _ h => shell_s12 h, fun _ => rfl, fun u => by simp [form, wt, lev, qf, s12]; ring⟩
    · exact ⟨s13, fun _ h => shell_s13 h, fun _ => rfl, fun u => by simp [form, wt, lev, qf, s13]; ring⟩
    · exact ⟨id, fun _ h => h, fun _ => rfl, fun u => by simp [form, wt, lev, qf]; ring⟩
  ext y; constructor
  · rintro ⟨x, hx, rfl⟩
    obtain ⟨f, u, hu, rfl⟩ := (mem_shellPts hli n x).1 hx
    obtain ⟨σ, h1, -, h3⟩ := perm f
    exact ⟨f, σ u, h1 u hu, h3 u⟩
  · rintro ⟨f, u, hu, rfl⟩
    obtain ⟨σ, h1, h2, h3⟩ := perm f
    exact ⟨_, (mem_shellPts hli n _).2 ⟨f, σ u, h1 u hu, rfl⟩, by rw [h3, h2]⟩

/-- The number of distinct distances is the number of distinct values of the forms. -/
theorem ncard_dist (T : TwoDist P F Cl D₀ D₁ ℓ) (n : ℕ) (s : Finset ℝ)
    (hs : ∀ y, (∃ f, ∃ u ∈ shellCorners n, y = form D₀ D₁ ℓ (farNo Cl (F f)) u) ↔ y ∈ s) :
    {d | ∃ x ∈ shellPts P F n, d = dist (0 : R3) x}.ncard = s.card := by
  have e : (s : Set ℝ) = (fun d => 9 * d ^ 2) '' {d | ∃ x ∈ shellPts P F n, d = dist (0 : R3) x} := by
    have h0 := T.squares_eq n
    ext y
    have h1 : y ∈ (s : Set ℝ) ↔ ∃ x ∈ shellPts P F n, y = 9 * ⟪x, x⟫ := by
      rw [Finset.mem_coe, ← hs]; exact (Set.ext_iff.1 h0 y).symm
    rw [h1]; constructor
    · rintro ⟨x, hx, rfl⟩
      exact ⟨_, ⟨x, hx, rfl⟩, by simp only [dist_zero_left]; rw [real_inner_self_eq_norm_sq]⟩
    · rintro ⟨_, ⟨x, hx, rfl⟩, rfl⟩
      exact ⟨x, hx, by simp only [dist_zero_left]; rw [real_inner_self_eq_norm_sq]⟩
  rw [← Set.ncard_coe_finset, e, Set.InjOn.ncard_image]
  rintro _ ⟨x, -, rfl⟩ _ ⟨y, -, rfl⟩ h
  simp only at h
  exact (sq_eq_sq₀ dist_nonneg dist_nonneg).1 (by linarith)

end TwoDist

/-! ### The five solids -/

/-- Two classes of faces give the union of the two sets of values. -/
lemma two_classes {m : Fin nf → ℕ} {a b : ℕ} (hab : ∀ f, m f = a ∨ m f = b) (ha : ∃ f, m f = a) (hb : ∃ f, m f = b)
    {Φ : ℕ → P3 → ℝ} {g₁ g₂ : P3 → ℝ} {σ₁ σ₂ : P3 → P3} {n : ℕ}
    (p₁ : ∀ u ∈ shellCorners n, σ₁ u ∈ shellCorners n) (q₁ : ∀ u, σ₁ (σ₁ u) = u) (h₁ : ∀ u, Φ a u = g₁ (σ₁ u))
    (p₂ : ∀ u ∈ shellCorners n, σ₂ u ∈ shellCorners n) (q₂ : ∀ u, σ₂ (σ₂ u) = u) (h₂ : ∀ u, Φ b u = g₂ (σ₂ u)) (y : ℝ) :
    (∃ f, ∃ u ∈ shellCorners n, y = Φ (m f) u) ↔ y ∈ (shellCorners n).image g₁ ∪ (shellCorners n).image g₂ := by
  simp only [Finset.mem_union, Finset.mem_image]
  constructor
  · rintro ⟨f, u, hu, rfl⟩
    rcases hab f with e | e
    · exact Or.inl ⟨σ₁ u, p₁ u hu, by rw [e, h₁]⟩
    · exact Or.inr ⟨σ₂ u, p₂ u hu, by rw [e, h₂]⟩
  · rintro (⟨u, hu, rfl⟩ | ⟨u, hu, rfl⟩)
    · obtain ⟨f, e⟩ := ha; exact ⟨f, σ₁ u, p₁ u hu, by rw [e, h₁, q₁]⟩
    · obtain ⟨f, e⟩ := hb; exact ⟨f, σ₂ u, p₂ u hu, by rw [e, h₂, q₂]⟩

lemma edge_dist {P : Fin nc → R3} {Ea Eb : Fin ne → Fin nc} {ℓ : ℝ} (h : ∀ e, dist (P (Ea e)) (P (Eb e)) = ℓ)
    {a b : Fin nc} (hab : ∃ e, Ea e = a ∧ Eb e = b) : dist (P a) (P b) = ℓ := by
  obtain ⟨e, rfl, rfl⟩ := hab; exact h e

open DeltaHepta.Table1 in
lemma th_sq_bounds : 9 < th ^ 2 ∧ th ^ 2 < 10 := by
  have h1 := th_lo; have h2 := th_hi
  have h3 : th < 3.15 := lt_trans h2 (by norm_num)
  have h4 : 3.14 < th := lt_trans (by norm_num) h1
  constructor <;> nlinarith

open DeltaHepta.Table1 in
lemma j12B_pos (f : Fin 6) : 0 < j12B f := by
  have h := th_sq_bounds.1; have h0 := th_pos
  have e : 0 < (-6 : ℝ) * th + 2 / 3 * th ^ 3 := by
    have := mul_pos h0 (sub_pos.2 h); linarith [show th * (th ^ 2 - 9) = th ^ 3 - 9 * th by ring]
  fin_cases f <;> exact e

open DeltaHepta.Table1 in
lemma j13B_pos (f : Fin 10) : 0 < j13B f := by
  have e : 0 < (16 : ℝ) + 16 / 5 * s5 := by unfold s5; positivity
  fin_cases f <;> exact e

open DeltaHepta.Table1 in
lemma j51B_pos (f : Fin 14) : 0 < j51B f := by
  obtain ⟨h1, h2⟩ := th_sq_bounds; have h0 := th_pos
  have e1 : 0 < (11 : ℝ) * th + -1 * th ^ 3 := by
    have := mul_pos h0 (sub_pos.2 h2); linarith [show th * (10 - th ^ 2) = 10 * th - th ^ 3 by ring]
  have e2 : 0 < (-16 / 3 : ℝ) * th + 2 / 3 * th ^ 3 := by
    have := mul_pos h0 (sub_pos.2 h1); linarith [show th * (th ^ 2 - 9) = th ^ 3 - 9 * th by ring]
  fin_cases f <;> first | exact e1 | exact e2

open DeltaHepta.Coords in
lemma j17B_pos (f : Fin 16) : 0 < j17B f := by
  have := g4_pos
  fin_cases f <;> simp [j17B] <;> positivity

open DeltaHepta.Coords in
lemma j84B_pos (f : Fin 12) : 0 < j84B f := by
  have := r84_pos
  fin_cases f <;> simp [j84B] <;> positivity

open DeltaHepta.Table1 in
theorem two_J12 : TwoDist j12P j12F j12Cl (4 / 3) (8 / 3) 2 where
  pos := by norm_num
  s1 f := edge_dist j12_edge (by revert f; decide)
  s2 f := edge_dist j12_edge (by revert f; decide)
  s3 f := edge_dist j12_edge (by revert f; decide)
  plane f := ⟨j12N f, j12B f, (j12B_pos f).ne', j12_tight f _ (by simp [j12Z]), j12_tight f _ (by simp [j12Z]),
    j12_tight f _ (by simp [j12Z])⟩
  norm k := by rw [j12_norm, j12_D_cl]

open DeltaHepta.Table1 in
theorem two_J13 : TwoDist j13P j13F j13Cl (8 + (-8 / 5) * s5) (8 + (8 / 5) * s5) 4 where
  pos := by norm_num
  s1 f := edge_dist j13_edge (by revert f; decide)
  s2 f := edge_dist j13_edge (by revert f; decide)
  s3 f := edge_dist j13_edge (by revert f; decide)
  plane f := ⟨j13N f, j13B f, (j13B_pos f).ne', j13_tight f _ (by simp [j13Z]), j13_tight f _ (by simp [j13Z]),
    j13_tight f _ (by simp [j13Z])⟩
  norm k := by rw [j13_norm, j13_D_cl]

open DeltaHepta.Table1 in
theorem two_J51 : TwoDist j51P j51F j51Cl (7 / 3) (2 / 3 + 1 / 3 * th ^ 2) 2 where
  pos := by norm_num
  s1 f := edge_dist j51_edge (by revert f; decide)
  s2 f := edge_dist j51_edge (by revert f; decide)
  s3 f := edge_dist j51_edge (by revert f; decide)
  plane f := ⟨j51N f, j51B f, (j51B_pos f).ne', j51_tight f _ (by simp [j51Z]), j51_tight f _ (by simp [j51Z]),
    j51_tight f _ (by simp [j51Z])⟩
  norm k := by rw [j51_norm, j51_D_cl]

open DeltaHepta.Coords in
theorem two_J17 : TwoDist j17P j17F j17Cl (8 + 2 * g4 ^ 2) (8 + 8 * g4 + 2 * g4 ^ 2) 4 where
  pos := by norm_num
  s1 f := edge_dist j17_edge (by revert f; decide)
  s2 f := edge_dist j17_edge (by revert f; decide)
  s3 f := edge_dist j17_edge (by revert f; decide)
  plane f := ⟨j17N f, j17B f, (j17B_pos f).ne', j17_tight f _ (by simp [j17Z]), j17_tight f _ (by simp [j17Z]),
    j17_tight f _ (by simp [j17Z])⟩
  norm k := by rw [j17_norm, j17_D_cl]

open DeltaHepta.Coords in
theorem two_J84 : TwoDist j84P j84F j84Cl (2 + (-1) * r84 ^ 2) (5 / 2 + 11 / 2 * r84 ^ 2 + 1 * r84 ^ 4) 2 where
  pos := by norm_num
  s1 f := edge_dist j84_edge (by revert f; decide)
  s2 f := edge_dist j84_edge (by revert f; decide)
  s3 f := edge_dist j84_edge (by revert f; decide)
  plane f := ⟨j84N f, j84B f, (j84B_pos f).ne', j84_tight f _ (by simp [j84Z]), j84_tight f _ (by simp [j84Z]),
    j84_tight f _ (by simp [j84Z])⟩
  norm k := by rw [j84_norm, j84_D_cl]

/-- The number of distinct distances from the centre among the corners in space of whole shell `n`. -/
noncomputable def spaceDist (P : Fin nc → R3) (F : Fin nf → Fin nc × Fin nc × Fin nc) (n : ℕ) : ℕ :=
  {d | ∃ x ∈ shellPts P F n, d = dist (0 : R3) x}.ncard

open DeltaHepta.Table1 in
/-- **J12.** -/
theorem dist_count_J12 (n : ℕ) : spaceDist j12P j12F n = distJ12 n := by
  rw [← rdistJ12_eq (show (4 / 3 : ℝ) ≠ 0 by norm_num), rdistJ12,
    ← Finset.union_self ((shellCorners n).image _)]
  have h : ∀ u, form (4 / 3) (8 / 3) 2 1 u = 4 / 3 * (vJ12 u : ℝ) := fun u => by
    simp [form, wt, vJ12, lev, qf]; ring
  exact two_J12.ncard_dist n _ (two_classes (a := 1) (b := 1) (by decide) (by decide) (by decide) (σ₁ := id) (σ₂ := id)
    (fun _ h => h) (fun _ => rfl) h (fun _ h => h) (fun _ => rfl) h)

open DeltaHepta.Table1 in
/-- **J13.** -/
theorem dist_count_J13 (n : ℕ) : spaceDist j13P j13F n = distJ13 n := by
  have hc : (2 + 2 / 5 * √5 : ℝ) ≠ 0 := by positivity
  rw [← rdistJ13_eq hc, rdistJ13, ← Finset.union_self ((shellCorners n).image _)]
  have h : ∀ u, form (8 + (-8 / 5) * s5) (8 + (8 / 5) * s5) 4 2 u = (2 + 2 / 5 * √5) * ev2 √5 (vJ13 (s13 u)) := fun u => by
    have e := s5_rel
    simp only [s5] at e ⊢
    simp [form, wt, vJ13, lev, qf, s13, ev2]
    linear_combination (-(2 / 5 : ℝ) * (2 * u.2.2 * u.2.1 - 2 * u.1 ^ 2)) * e
  exact two_J13.ncard_dist n _ (two_classes (a := 2) (b := 2) (by decide) (by decide) (by decide)
    (fun _ h => shell_s13 h) (fun _ => rfl) h (fun _ h => shell_s13 h) (fun _ => rfl) h)

open DeltaHepta.Table1 in
/-- **J51.** -/
theorem dist_count_J51 (n : ℕ) : spaceDist j51P j51F n = distJ51 n := by
  have hc : (1 / 3 : ℝ) ≠ 0 := by norm_num
  have e : th ^ 2 = 5 + 2 * √6 := by
    have h6 : √6 = √2 * √3 := by rw [← Real.sqrt_mul (by norm_num)]; norm_num
    rw [th, h6]; linear_combination sqrt2_sq + sqrt3_sq
  rw [← rdistJ51_eq hc, rdistJ51]
  exact two_J51.ncard_dist n _ (two_classes (a := 0) (b := 1) (by decide) (by decide) (by decide) (σ₁ := id)
    (fun _ h => h) (fun _ => rfl) (fun u => by rw [e]; simp [form, wt, vJ51a, lev, qf, ev2]; ring)
    (fun _ h => shell_s13 h) (fun _ => rfl) (fun u => by rw [e]; simp [form, wt, vJ51b, lev, qf, ev2, s13]; ring))

open DeltaHepta.Coords in
/-- **J17.** -/
theorem dist_count_J17 (n : ℕ) : spaceDist j17P j17F n = distJ17 n := by
  rw [← rdistJ17_eq (show (2 : ℝ) ≠ 0 by norm_num), rdistJ17]
  exact two_J17.ncard_dist n _ (two_classes (a := 0) (b := 1) (by decide) (by decide) (by decide) (σ₁ := id) (σ₂ := id)
    (fun _ h => h) (fun _ => rfl) (fun u => by simp [form, wt, vJ17a, lev, qf, ev3]; ring)
    (fun _ h => h) (fun _ => rfl) (fun u => by simp [form, wt, vJ17b, lev, qf, ev3]; ring))

open DeltaHepta.Coords in
/-- **J84.** -/
theorem dist_count_J84 (n : ℕ) : spaceDist j84P j84F n = distJ84 n := by
  rw [← rdistJ84_eq (show (1 / 4 : ℝ) ≠ 0 by norm_num) q84_root, rdistJ84]
  have e4 : r84 ^ 4 = q84 ^ 2 := by rw [← r84_sq]; ring
  exact two_J84.ncard_dist n _ (two_classes (a := 1) (b := 2) (by decide) (by decide) (by decide) (σ₂ := id)
    (fun _ h => shell_s13 h) (fun _ => rfl)
    (fun u => by rw [e4, r84_sq]; simp [form, wt, vJ84a, j84, lev, qf, ev3, s13]; ring)
    (fun _ h => h) (fun _ => rfl) (fun u => by
      have e5 : ((lev u - u.1 : ℕ) : ℤ) = u.2.1 + u.2.2 := by simp only [lev]; omega
      show _ = 1 / 4 * ev3 q84 (vJ84b u)
      rw [e4, r84_sq, vJ84b, j84, e5]; simp [form, wt, lev, qf, ev3]; ring))

/-! ### The results, for the corners in space -/

open DeltaHepta.Coords DeltaHepta.Table1

/-- **J17**: four times the number of distinct distances, for every `n`. -/
theorem space_J17 (n : ℕ) : 4 * spaceDist j17P j17F n = 4 * Npairs n + (9 * n ^ 2 + 26 * n + 12 + n % 2) := by
  rw [dist_count_J17, four_distJ17]

/-- **J13.** -/
theorem space_J13 (n : ℕ) : 4 * (spaceDist j13P j13F n + deltaJ13 n) = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [dist_count_J13, four_distJ13_add_delta]

/-- **J51 and J17 have equally many distances for `n ≢ 2 (mod 3)`.** -/
theorem space_J51_eq {n : ℕ} (hn : n % 3 ≠ 2) : spaceDist j51P j51F n = spaceDist j17P j17F n := by
  rw [dist_count_J51, dist_count_J17, distJ51_eq_distJ17 hn]

/-- **J51 has fewer for `n ≡ 2 (mod 3)`, `n ≥ 5`.** -/
theorem space_J51_lt {n : ℕ} (hn : n % 3 = 2) (h5 : 5 ≤ n) : spaceDist j51P j51F n < spaceDist j17P j17F n := by
  rw [dist_count_J51, dist_count_J17]; exact distJ51_lt_distJ17 hn h5

/-- **J84**: `2(dist + I) = 9n² + 38n + 24 + [n odd]`, `I` the number of values common to the two classes of faces. -/
theorem space_J84 (n : ℕ) :
    2 * (spaceDist j84P j84F n + (K84 n ∩ K84' n).card) = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [dist_count_J84, two_distJ84_add_inter]

/-- **The J84 count is not a quasi-polynomial.** -/
theorem space_J84_not_quasiPoly : ¬ IsQuasiPoly (fun n => (spaceDist j84P j84F n : ℚ)) := by
  simp only [dist_count_J84]; exact distJ84_not_quasiPoly

/-- **The first five terms, for the corners in space.** -/
theorem space_terms :
    (List.range 5).map (spaceDist j12P j12F) = [6, 15, 27, 37, 57] ∧
    (List.range 5).map (spaceDist j13P j13F) = [6, 18, 34, 55, 80] ∧
    (List.range 5).map (spaceDist j84P j84F) = [7, 25, 50, 84, 127] ∧
    (List.range 5).map (spaceDist j51P j51F) = [6, 20, 39, 63, 94] ∧
    (List.range 5).map (spaceDist j17P j17F) = [6, 20, 39, 63, 94] := by
  rw [funext dist_count_J12, funext dist_count_J13, funext dist_count_J84, funext dist_count_J51, funext dist_count_J17]
  exact ⟨terms_J12, terms_J13, terms_J84, terms_J51, terms_J17⟩

end DeltaDist
