import CornerVariants.Growth

/-!
# The counts (Theorem 1(c), Step 5; the tables of Sections 3 and 4)

`layer d`: the lattice vectors `n ≥ 0` with `n₁ + n₂ + n₃ = d`; there are `(d + 1)(d + 2)/2` (`card_layer`).
`shellSet N d`: the pieces of whole shell `d` of a set of `N` cones (`Piece (Fin N)`, Growth.lean): exactly the pieces with
`shell = d` (`mem_shellSet`); there are `(d + 1)² N` (`card_shellSet`). `buildSet N d`: the filled build of depth `d` (shells
`0..d`); `6 · #buildSet = N (d + 1)(d + 2)(2d + 3)` (`card_buildSet`), so `30 N` at depth 3 and `5 N` for the body and whole
shell 1. Different pieces have disjoint, nonempty open parts (`growth_disjoint`, `pieceOpen_nonempty`), so these are counts of
different solids.

Cone numbers: from a corner, the faces not containing it are the `F - q` faces of the solid other than the `q` at the corner;
from an edge midpoint `F - 2`; from a face centre `F - 1`; each split into `t` triangles (`t = 5, 1, 4, 1, 1` for D, I, C, T, O,
#126's split). The face numbers `F` and `q` are the standard ones and enter as numbers.

With Claude (Anthropic).
-/

namespace CornerVariants

open Finset

/-- Lattice vectors `n ≥ 0` with `n₁ + n₂ + n₃ = d`, built as pairs from antidiagonals. -/
def tri (x : Σ _ : ℕ × ℕ, ℕ × ℕ) : ℕ × ℕ × ℕ := (x.1.1, x.2.1, x.2.2)

def layer (d : ℕ) : Finset (ℕ × ℕ × ℕ) := ((antidiagonal d).sigma (fun p => antidiagonal p.2)).image tri

theorem mem_layer {d : ℕ} {n : ℕ × ℕ × ℕ} : n ∈ layer d ↔ n.1 + n.2.1 + n.2.2 = d := by
  obtain ⟨a, b, c⟩ := n
  simp only [layer, mem_image, mem_sigma, HasAntidiagonal.mem_antidiagonal, tri]
  constructor
  · rintro ⟨⟨⟨a', r⟩, ⟨b', c'⟩⟩, ⟨h1, h2⟩, h3⟩
    simp only [Prod.mk.injEq] at h3
    obtain ⟨rfl, rfl, rfl⟩ := h3
    simp only at h1 h2
    omega
  · intro hs
    exact ⟨⟨(a, b + c), (b, c)⟩, ⟨by simp only; omega, rfl⟩, rfl⟩

lemma sum_antidiag (d : ℕ) : 2 * ∑ p ∈ antidiagonal d, (p.2 + 1) = (d + 1) * (d + 2) := by
  induction d with
  | zero => simp
  | succ n ih =>
    rw [Nat.sum_antidiagonal_succ']
    simp only [sum_add_distrib, sum_const, Nat.card_antidiagonal, smul_eq_mul, mul_one] at ih ⊢
    nlinarith [ih]

theorem card_layer2 (d : ℕ) : 2 * (layer d).card = (d + 1) * (d + 2) := by
  have hinj : Set.InjOn tri ((antidiagonal d).sigma (fun p => antidiagonal p.2) : Set (Σ _ : ℕ × ℕ, ℕ × ℕ)) := by
    rintro ⟨⟨a, r⟩, ⟨b, c⟩⟩ hx ⟨⟨a', r'⟩, ⟨b', c'⟩⟩ hy he
    simp only [coe_sigma, Set.mem_sigma_iff, mem_coe, HasAntidiagonal.mem_antidiagonal] at hx hy
    simp only [tri, Prod.mk.injEq] at he
    obtain ⟨rfl, rfl, rfl⟩ := he
    have : r = r' := by omega
    subst this; rfl
  rw [layer, card_image_of_injOn hinj, card_sigma]
  simp only [Nat.card_antidiagonal]
  exact sum_antidiag d

/-- **Per cone, moved pieces of whole shell `d`**: `(d + 1)(d + 2)/2`. -/
theorem card_layer (d : ℕ) : (layer d).card = (d + 1) * (d + 2) / 2 := by
  have := card_layer2 d
  omega

lemma card_layer_add (e : ℕ) : (layer (e + 1)).card + (layer e).card = (e + 2) ^ 2 := by
  have h1 := card_layer2 (e + 1)
  have h2 := card_layer2 e
  nlinarith

/-- The turned pieces' lattice vectors in whole shell `d`: sum `d - 1` (none for `d = 0`). -/
def tlayer (d : ℕ) : Finset (ℕ × ℕ × ℕ) := if d = 0 then ∅ else layer (d - 1)

/-- **Per cone, turned pieces of whole shell `d`**: `d (d + 1)/2`. -/
theorem card_tlayer (d : ℕ) : (tlayer d).card = d * (d + 1) / 2 := by
  rcases d with _ | e
  · simp [tlayer]
  · simp only [tlayer, Nat.add_one_ne_zero, ↓reduceIte, Nat.add_sub_cancel, card_layer]

/-- The pieces of whole shell `d` of a set of `N` cones. -/
def shellSet (N d : ℕ) : Finset (Piece (Fin N)) :=
  ((univ : Finset (Fin N)) ×ˢ layer d).image (fun x => ⟨x.1, true, x.2⟩) ∪
    ((univ : Finset (Fin N)) ×ˢ tlayer d).image (fun x => ⟨x.1, false, x.2⟩)

lemma mem_tlayer {d : ℕ} {n : ℕ × ℕ × ℕ} : n ∈ tlayer d ↔ n.1 + n.2.1 + n.2.2 + 1 = d := by
  unfold tlayer
  split_ifs with hd
  · constructor
    · intro hh; simp at hh
    · intro hh; exact absurd hh (by omega)
  · rw [mem_layer]; omega

theorem mem_shellSet {N d : ℕ} {p : Piece (Fin N)} : p ∈ shellSet N d ↔ p.shell = d := by
  obtain ⟨k, b, n⟩ := p
  rw [shellSet, mem_union, mem_image, mem_image]
  cases b
  · constructor
    · rintro (⟨⟨k', n'⟩, -, hx⟩ | ⟨⟨k', n'⟩, hx1, hx⟩)
      · cases hx
      · cases hx
        rw [mem_product] at hx1
        simp only [Piece.shell, Bool.cond_false]
        exact mem_tlayer.mp hx1.2
    · intro hs
      right
      refine ⟨(k, n), mem_product.mpr ⟨mem_univ _, mem_tlayer.mpr ?_⟩, rfl⟩
      simpa [Piece.shell] using hs
  · constructor
    · rintro (⟨⟨k', n'⟩, hx1, hx⟩ | ⟨⟨k', n'⟩, -, hx⟩)
      · cases hx
        rw [mem_product] at hx1
        simp only [Piece.shell, Bool.cond_true, add_zero]
        exact mem_layer.mp hx1.2
      · cases hx
    · intro hs
      left
      refine ⟨(k, n), mem_product.mpr ⟨mem_univ _, mem_layer.mpr ?_⟩, rfl⟩
      simpa [Piece.shell] using hs

/-- **Theorem 1(c)**: whole shell `d` holds `(d + 1)² N` pieces. -/
theorem card_shellSet (N d : ℕ) : (shellSet N d).card = (d + 1) ^ 2 * N := by
  have hdis : Disjoint (((univ : Finset (Fin N)) ×ˢ layer d).image (fun x => (⟨x.1, true, x.2⟩ : Piece (Fin N))))
      (((univ : Finset (Fin N)) ×ˢ tlayer d).image (fun x => (⟨x.1, false, x.2⟩ : Piece (Fin N)))) := by
    rw [disjoint_left]
    intro p h1 h2
    obtain ⟨x, -, rfl⟩ := mem_image.mp h1
    obtain ⟨y, -, hy⟩ := mem_image.mp h2
    injection hy with e1 e2 e3
    exact absurd e2 (by decide)
  rw [shellSet, card_union_of_disjoint hdis,
    card_image_of_injective _ (fun x y hxy => by injection hxy with e1 e2 e3; exact Prod.ext e1 e3),
    card_image_of_injective _ (fun x y hxy => by injection hxy with e1 e2 e3; exact Prod.ext e1 e3),
    card_product, card_product, card_univ, Fintype.card_fin]
  rcases d with _ | e
  · simp only [tlayer, ↓reduceIte, card_empty, card_layer]
    norm_num
  · simp only [tlayer, Nat.add_one_ne_zero, ↓reduceIte, Nat.add_sub_cancel]
    rw [← mul_add, card_layer_add]
    ring

/-- The filled build of depth `d`: whole shells `0` to `d`. -/
def buildSet (N d : ℕ) : Finset (Piece (Fin N)) := (range (d + 1)).biUnion (shellSet N)

theorem mem_buildSet {N d : ℕ} {p : Piece (Fin N)} : p ∈ buildSet N d ↔ p.shell ≤ d := by
  simp only [buildSet, mem_biUnion, mem_range, mem_shellSet]
  constructor
  · rintro ⟨e, he, rfl⟩; omega
  · intro hp; exact ⟨p.shell, by omega, rfl⟩

lemma sum_squares (d : ℕ) : 6 * ∑ e ∈ range (d + 1), (e + 1) ^ 2 = (d + 1) * (d + 2) * (2 * d + 3) := by
  induction d with
  | zero => simp
  | succ n ih => rw [sum_range_succ, mul_add, ih]; ring

/-- **Theorem 1(c)**: the filled build of depth `d` holds `N (d + 1)(d + 2)(2d + 3)/6` pieces. -/
theorem card_buildSet (N d : ℕ) : 6 * (buildSet N d).card = N * ((d + 1) * (d + 2) * (2 * d + 3)) := by
  rw [buildSet, card_biUnion]
  · simp only [card_shellSet, ← sum_mul]
    rw [← mul_assoc, sum_squares, mul_comm]
  · intro e _ e' _ hne
    simp only [Function.onFun]
    rw [disjoint_left]
    intro p h1 h2
    rw [mem_shellSet] at h1 h2
    exact hne (h1.symm.trans h2)

/-- **30 N at depth 3.** -/
theorem card_build3 (N : ℕ) : (buildSet N 3).card = 30 * N := by
  have := card_buildSet N 3; omega

/-- **5 N for the body and whole shell 1.** -/
theorem card_build1 (N : ℕ) : (buildSet N 1).card = 5 * N := by
  have := card_buildSet N 1; omega

/-- **The body**: `N` pieces. -/
theorem card_body (N : ℕ) : (shellSet N 0).card = N := by
  rw [card_shellSet]; ring

/-- Cones over the faces not containing the apex: `(F - a) t`, `a` the faces at the apex, `t` triangles per face. -/
def cones (F a t : ℕ) : ℕ := (F - a) * t

/-- **The cone numbers** of the tables (D, I, C, T, O: `F = 12, 20, 6, 4, 8`; `q = 3, 5, 3, 3, 4` faces at a corner; `t = 5, 1, 4,
1, 1`). -/
theorem cone_table :
    (cones 12 3 5, cones 20 5 1, cones 6 3 4, cones 4 3 1, cones 8 4 1) = (45, 15, 12, 1, 4) ∧
    (cones 12 2 5, cones 20 2 1, cones 6 2 4, cones 4 2 1, cones 8 2 1) = (50, 18, 16, 2, 6) ∧
    (cones 12 1 5, cones 20 1 1, cones 6 1 4, cones 4 1 1, cones 8 1 1) = (55, 19, 20, 3, 7) ∧
    (cones 12 0 5, cones 20 0 1, cones 6 0 4, cones 4 0 1, cones 8 0 1) = (60, 20, 24, 4, 8) := by
  simp only [cones]; norm_num

/-- **Whole shells 0 to 3 of the corner variants** (`(n + 1)² N`). -/
theorem shell_table :
    ((shellSet 45 0).card, (shellSet 45 1).card, (shellSet 45 2).card, (shellSet 45 3).card) = (45, 180, 405, 720) ∧
    ((shellSet 15 0).card, (shellSet 15 1).card, (shellSet 15 2).card, (shellSet 15 3).card) = (15, 60, 135, 240) ∧
    ((shellSet 12 0).card, (shellSet 12 1).card, (shellSet 12 2).card, (shellSet 12 3).card) = (12, 48, 108, 192) ∧
    ((shellSet 1 0).card, (shellSet 1 1).card, (shellSet 1 2).card, (shellSet 1 3).card) = (1, 4, 9, 16) ∧
    ((shellSet 4 0).card, (shellSet 4 1).card, (shellSet 4 2).card, (shellSet 4 3).card) = (4, 16, 36, 64) := by
  simp only [card_shellSet]; norm_num

/-- **Filled builds of depth 3** (corner, edge midpoint, face centre; D, I, C, T, O). -/
theorem build3_table :
    ((buildSet 45 3).card, (buildSet 15 3).card, (buildSet 12 3).card, (buildSet 1 3).card, (buildSet 4 3).card) =
      (1350, 450, 360, 30, 120) ∧
    ((buildSet 50 3).card, (buildSet 18 3).card, (buildSet 16 3).card, (buildSet 2 3).card, (buildSet 6 3).card) =
      (1500, 540, 480, 60, 180) ∧
    ((buildSet 55 3).card, (buildSet 19 3).card, (buildSet 20 3).card, (buildSet 3 3).card, (buildSet 7 3).card) =
      (1650, 570, 600, 90, 210) := by
  simp only [card_build3]; norm_num

end CornerVariants
