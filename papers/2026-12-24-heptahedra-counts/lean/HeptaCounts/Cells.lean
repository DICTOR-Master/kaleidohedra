/-
# Corners, edges, faces and Euler characteristic of whole shell n and of the filled build

Heptahedra counts paper, Theorem 4(a)–(d) and Theorem 5, for every n. 1 January 2027. With Claude (Anthropic).

Frame (the paper's Section 3; the deltahedra paper's Lean uses the same one). In the cone (O; T₁, T₂, T₃) a point X is
the triple t with 3X = t₁T₁ + t₂T₂ + t₃T₃. The moved piece at position m has the ten corners 2m + o, o = 0, 2eₓ,
2eₓ + eₖ (k ≠ x); the turned piece at m has the corners 2m + (2,2,2) − o. Whole shell n in one cone: moved pieces at
a + b + c = n, turned pieces at a + b + c = n − 1 (`layer`, `layerD`, word for word the deltahedra paper's definitions);
the filled build of depth n: moved pieces at a + b + c ≤ n, turned pieces at a + b + c ≤ n − 1 (`simplex`, `lower`).

Cells. A corner, edge or face is a point set, given by its corners: a Finset of triples (`corners0`, `edges0`, `faces0`:
the 10 corners, 15 edges and 7 faces of the piece at the origin). The cells of a piece are the translates of these (for
the turned piece, of their reflections p ↦ (2,2,2) − p); `shellCells`, `filledCells` are the Finsets of all cells of the
pieces, so a cell shared by several pieces counts once. The refined complex of the proof of Theorem 4(c), (d):
`rcorners0` (the corners and the midpoints eₓ of the edges from the tip), `redges0` (21 edges), `rfaces0` (10 faces: each
pentagon cut into the triangle O eₓ e_y and a hexagon, the cut triangles, the cut hexagon). `piece0`: the piece itself.

Counting for every n. Each cell is a shape (a point set with a corner on each coordinate plane) moved by a translation;
the translations of one shape that occur form unions of regions {v ≥ u, v₁ + v₂ + v₃ = L (or ≤ L)} (`reg`), counted by
binomial coefficients (`card_reg`) and combined by inclusion–exclusion (`card_bunion`). The inclusion–exclusion sum is a
cubic in n from a point on (`gval_cubic`, by Pascal's rule), so it equals the stated polynomial once it does at the first
points (`gval_poly`; those values by `decide +kernel`). Walls (t₃ = 0) and rays (t₂ = t₃ = 0) by the same count
(`filter_bset`).

Gluing (`glue`): a solid with N = 2k body pieces has cones forming a triangulated sphere with 2k triangles, 3k walls and
k + 2 rays; F·(cone) − E·(wall) + V·(ray) counts each cell once, under the hypothesis of the paper's proof of
Theorem 4(a), shown there by hand: the cells in space are those of the cones, two cones sharing exactly the cells of
their common wall. The centre O is subtracted once more where it is a corner.

Main results: `shell_corners` (4(a)), `shell_faces`, `shell_faces_in_cone`, `shell_rfaces_in_cone` (4(b)), `shell_edges`
(4(c)), `shell_euler` (4(d)), `shell_literal_alternating`, `filled_pieces`, `filled_corners`, `filled_edges`,
`filled_faces`, `filled_euler` (Theorem 5), and the paper's tables `table2_*`, `table5_*`.
-/
import Mathlib
open Finset

namespace HeptaCells

abbrev P3 := ℕ × ℕ × ℕ

/-! ### Positions (word for word the definitions of the deltahedra paper's Lean, `HeptaPyr`) -/

/-- positions (a, b, c) with a + b + c ≤ k -/
def simplex (k : ℕ) : Finset P3 :=
  ((range (k + 1)) ×ˢ (range (k + 1)) ×ˢ (range (k + 1))).filter (fun p => p.1 + p.2.1 + p.2.2 ≤ k)
/-- positions of the turned pieces of the filled build: a + b + c ≤ m - 1, written without subtraction -/
def lower (m : ℕ) : Finset P3 := (simplex m).filter (fun p => p.1 + p.2.1 + p.2.2 + 1 ≤ m)
/-- positions with a + b + c = n: the moved pieces of whole shell n in one cone -/
def layer (n : ℕ) : Finset P3 := (simplex n).filter (fun p => p.1 + p.2.1 + p.2.2 = n)
/-- positions with a + b + c = n - 1: the turned pieces of whole shell n in one cone -/
def layerD (n : ℕ) : Finset P3 := (simplex n).filter (fun p => p.1 + p.2.1 + p.2.2 + 1 = n)

/-! ### Regions of triples -/

def s3 (p : P3) : ℕ := p.1 + p.2.1 + p.2.2
def add3 (p q : P3) : P3 := (p.1 + q.1, p.2.1 + q.2.1, p.2.2 + q.2.2)
def dbl (p : P3) : P3 := (2 * p.1, 2 * p.2.1, 2 * p.2.2)
def sup3 (p q : P3) : P3 := (max p.1 q.1, max p.2.1 q.2.1, max p.2.2 q.2.2)
def le3 (p q : P3) : Prop := p.1 ≤ q.1 ∧ p.2.1 ≤ q.2.1 ∧ p.2.2 ≤ q.2.2
instance (p q : P3) : Decidable (le3 p q) := inferInstanceAs (Decidable (_ ∧ _))
/-- `w = 0`: no condition (the cone); `w = 1`: third entry 0 (the wall t₃ = 0); `w = 2`: second and third
entries 0 (the ray through T₁) -/
def wok (w : ℕ) (v : P3) : Prop := (1 ≤ w → v.2.2 = 0) ∧ (2 ≤ w → v.2.1 = 0)
instance (w : ℕ) (v : P3) : Decidable (wok w v) := inferInstanceAs (Decidable (_ ∧ _))
/-- level condition: `s3 v ≤ L` (`le = true`) or `s3 v = L` (`le = false`) -/
def lev (le : Bool) (L : ℕ) (v : P3) : Prop := if le then s3 v ≤ L else s3 v = L
instance (le : Bool) (L : ℕ) (v : P3) : Decidable (lev le L v) := by unfold lev; infer_instance

def box (L : ℕ) : Finset P3 := range (L + 1) ×ˢ range (L + 1) ×ˢ range (L + 1)
/-- the triples `v ≥ u` of level `L` (or at most `L`) satisfying the wall condition `w` -/
def reg (le : Bool) (w : ℕ) (u : P3) (L : ℕ) : Finset P3 :=
  (box L).filter (fun v => le3 u v ∧ wok w v ∧ lev le L v)

theorem lev_bound {le : Bool} {L : ℕ} {v : P3} (h : lev le L v) : s3 v ≤ L := by
  cases le <;> simp [lev] at h <;> omega

theorem mem_reg {le : Bool} {w : ℕ} {u : P3} {L : ℕ} {v : P3} :
    v ∈ reg le w u L ↔ le3 u v ∧ wok w v ∧ lev le L v := by
  simp only [reg, box, mem_filter, mem_product, mem_range]
  constructor
  · exact fun h => h.2
  · intro h
    have := lev_bound h.2.2
    simp only [s3] at this
    exact ⟨⟨by omega, by omega, by omega⟩, h⟩

theorem layer_eq (n : ℕ) : layer n = reg false 0 (0, 0, 0) n := by
  ext ⟨a, b, c⟩
  simp only [layer, simplex, mem_filter, mem_product, mem_range, mem_reg, le3, wok, lev, s3]
  simp only [Bool.false_eq_true, ↓reduceIte]
  omega

theorem simplex_eq (n : ℕ) : simplex n = reg true 0 (0, 0, 0) n := by
  ext ⟨a, b, c⟩
  simp only [simplex, mem_filter, mem_product, mem_range, mem_reg, le3, wok, lev, s3]
  simp only [↓reduceIte]
  omega

theorem layerD_succ (k : ℕ) : layerD (k + 1) = layer k := by
  ext ⟨a, b, c⟩; simp only [layerD, layer, simplex, mem_filter, mem_product, mem_range]; omega

theorem lower_succ (k : ℕ) : lower (k + 1) = simplex k := by
  ext ⟨a, b, c⟩; simp only [lower, simplex, mem_filter, mem_product, mem_range]; omega

theorem layerD_zero : layerD 0 = ∅ := by
  ext ⟨a, b, c⟩; simp only [layerD, simplex, mem_filter, mem_product, mem_range]; simp

theorem lower_zero : lower 0 = ∅ := by
  ext ⟨a, b, c⟩; simp only [lower, simplex, mem_filter, mem_product, mem_range]; simp

/-! ### The number of triples in a region -/

def cntN (le : Bool) (w j : ℕ) : ℕ := if le then (j + 3 - w).choose (3 - w) else (j + 2 - w).choose (2 - w)

theorem reg_eq2 (j : ℕ) : reg false 2 (0, 0, 0) j = {(j, 0, 0)} := by
  ext ⟨a, b, c⟩
  simp only [mem_reg, le3, wok, lev, s3, mem_singleton, Prod.mk.injEq]
  simp only [Bool.false_eq_true, ↓reduceIte]
  omega

theorem reg_eq1 (j : ℕ) : reg false 1 (0, 0, 0) j = (range (j + 1)).image (fun a => (a, j - a, 0)) := by
  ext ⟨a, b, c⟩
  simp only [mem_reg, le3, wok, lev, s3, mem_image, mem_range, Prod.mk.injEq]
  simp only [Bool.false_eq_true, ↓reduceIte]
  constructor
  · intro h; exact ⟨a, by omega, rfl, by omega, by omega⟩
  · rintro ⟨x, hx, rfl, rfl, rfl⟩; omega

theorem reg_eq0_succ (j : ℕ) : reg false 0 (0, 0, 0) (j + 1) =
    (reg false 0 (0, 0, 0) j).image (fun v => (v.1 + 1, v.2)) ∪
      (range (j + 2)).image (fun b => (0, b, j + 1 - b)) := by
  ext ⟨a, b, c⟩
  simp only [mem_union, mem_image, mem_reg, le3, wok, lev, s3, mem_range, Prod.mk.injEq, Prod.exists]
  simp only [Bool.false_eq_true, ↓reduceIte]
  constructor
  · intro h
    rcases Nat.eq_zero_or_pos a with ha | ha
    · right; exact ⟨b, by omega, ha.symm, rfl, by omega⟩
    · left; exact ⟨a - 1, b, c, by omega, by omega, rfl, rfl⟩
  · rintro (⟨x, y, z, h, rfl, rfl, rfl⟩ | ⟨y, hy, rfl, rfl, rfl⟩) <;> omega

theorem card_reg0 (le : Bool) (w : ℕ) (hw : w ≤ 2) (j : ℕ) :
    (reg le w (0, 0, 0) j).card = cntN le w j := by
  have eqc : ∀ w, w ≤ 2 → ∀ j, (reg false w (0, 0, 0) j).card = cntN false w j := by
    intro w hw j
    interval_cases w
    · induction j with
      | zero => decide
      | succ j ih =>
        rw [reg_eq0_succ, card_union_of_disjoint, card_image_of_injective, card_image_of_injective, ih,
          card_range]
        · have e1 : cntN false 0 (j + 1) = (j + 2) + (j + 2).choose 2 := by
            show (j + 2 + 1).choose (1 + 1) = _
            rw [Nat.choose_succ_succ, Nat.choose_one_right]
          have e2 : cntN false 0 j = (j + 2).choose 2 := rfl
          rw [e1, e2]; omega
        · intro x y h; simp only [Prod.mk.injEq] at h; exact h.2.1
        · intro x y h; simp only [Prod.mk.injEq] at h; exact Prod.ext (by omega) h.2
        · rw [disjoint_left]
          rintro ⟨a, b, c⟩ h1 h2
          simp only [mem_image, Prod.mk.injEq, mem_range] at h1 h2
          obtain ⟨_, _, rfl, _, _⟩ := h2
          obtain ⟨⟨x, _⟩, _, h, _⟩ := h1
          omega
    · rw [reg_eq1, card_image_of_injective, card_range]
      · simp [cntN]
      · intro x y h; simp only [Prod.mk.injEq] at h; exact h.1
    · rw [reg_eq2]; simp [cntN]
  cases le
  · exact eqc w hw j
  · induction j with
    | zero =>
      have : reg true w (0, 0, 0) 0 = {(0, 0, 0)} := by
        ext ⟨a, b, c⟩
        simp only [mem_reg, le3, wok, lev, s3, mem_singleton, Prod.mk.injEq, ↓reduceIte]
        constructor
        · intro h; omega
        · rintro ⟨rfl, rfl, rfl⟩; omega
      rw [this]; interval_cases w <;> simp [cntN]
    | succ j ih =>
      have hs : reg true w (0, 0, 0) (j + 1) = reg true w (0, 0, 0) j ∪ reg false w (0, 0, 0) (j + 1) := by
        ext v; simp only [mem_union, mem_reg, lev, ↓reduceIte, Bool.false_eq_true]
        constructor
        · rintro ⟨h1, h2, h3⟩
          rcases Nat.lt_or_ge (s3 v) (j + 1) with h | h
          · exact Or.inl ⟨h1, h2, by omega⟩
          · exact Or.inr ⟨h1, h2, by omega⟩
        · rintro (⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩) <;> exact ⟨h1, h2, by omega⟩
      rw [hs, card_union_of_disjoint, ih, eqc w hw]
      · interval_cases w <;> simp only [cntN, ↓reduceIte, Bool.false_eq_true] <;>
          simp [Nat.choose_succ_succ, Nat.add_comm, Nat.add_left_comm]
      · rw [disjoint_left]; intro v h1 h2
        simp only [mem_reg, lev, ↓reduceIte, Bool.false_eq_true] at h1 h2; omega

/-- the number of triples in a region -/
def cardF (le : Bool) (w : ℕ) (u : P3) (L : ℕ) : ℕ :=
  if s3 u ≤ L ∧ wok w u then cntN le w (L - s3 u) else 0

theorem card_reg (le : Bool) (w : ℕ) (hw : w ≤ 2) (u : P3) (L : ℕ) :
    (reg le w u L).card = cardF le w u L := by
  unfold cardF
  split_ifs with h
  · rw [← card_reg0 le w hw]
    refine card_nbij' (fun v => (v.1 - u.1, v.2.1 - u.2.1, v.2.2 - u.2.2)) (fun v => add3 v u) ?_ ?_ ?_ ?_
    · rintro ⟨a, b, c⟩ hv
      simp only [mem_coe, mem_reg, le3, wok, lev, s3] at hv ⊢
      obtain ⟨u1, u2, u3⟩ := u
      simp only [s3, wok] at h
      cases le <;> simp only [Bool.false_eq_true, ↓reduceIte] at hv ⊢ <;> interval_cases w <;> omega
    · rintro ⟨a, b, c⟩ hv
      simp only [mem_coe, mem_reg, le3, wok, lev, s3, add3] at hv ⊢
      obtain ⟨u1, u2, u3⟩ := u
      simp only [s3, wok] at h
      cases le <;> simp only [Bool.false_eq_true, ↓reduceIte] at hv ⊢ <;> interval_cases w <;> omega
    · rintro ⟨a, b, c⟩ hv
      obtain ⟨u1, u2, u3⟩ := u
      simp only [mem_coe, mem_reg, le3] at hv
      simp only [add3, Prod.mk.injEq]; omega
    · rintro ⟨a, b, c⟩ _
      obtain ⟨u1, u2, u3⟩ := u
      simp only [add3, Prod.mk.injEq]; omega
  · rw [card_eq_zero, eq_empty_iff_forall_notMem]
    rintro ⟨a, b, c⟩ hv
    obtain ⟨u1, u2, u3⟩ := u
    simp only [mem_reg, le3, wok] at hv
    have := lev_bound hv.2.2
    simp only [s3, wok] at h this
    interval_cases w <;> omega

/-! ### Blocks: translated regions, and the inclusion–exclusion -/

/-- the cells `(i, 2v + r)`, `v` in the region of `u` at level `k + c` -/
structure Blk where
  i : ℕ
  r : P3
  u : P3
  c : ℕ
deriving DecidableEq

def enc (v r : P3) : P3 := add3 (dbl v) r

def bset (le : Bool) (w : ℕ) (b : Blk) (k : ℕ) : Finset (ℕ × P3) :=
  (reg le w b.u (k + b.c)).image (fun v => (b.i, enc v b.r))

def bval (b : Blk) : Prop := b.r.1 ≤ 1 ∧ b.r.2.1 ≤ 1 ∧ b.r.2.2 ≤ 1

theorem mem_bset {le : Bool} {w : ℕ} {b : Blk} {k : ℕ} {x : ℕ × P3} :
    x ∈ bset le w b k ↔ x.1 = b.i ∧ ∃ v, v ∈ reg le w b.u (k + b.c) ∧ x.2 = enc v b.r := by
  obtain ⟨j, p⟩ := x
  simp only [bset, mem_image, Prod.mk.injEq]
  constructor
  · rintro ⟨v, hv, rfl, rfl⟩; exact ⟨rfl, v, hv, rfl⟩
  · rintro ⟨rfl, v, hv, rfl⟩; exact ⟨v, hv, rfl, rfl⟩

theorem card_bset (le : Bool) (w : ℕ) (b : Blk) (k : ℕ) :
    (bset le w b k).card = (reg le w b.u (k + b.c)).card := by
  apply card_image_of_injective
  rintro ⟨a, b', c⟩ ⟨a', b'', c'⟩ h
  obtain ⟨r1, r2, r3⟩ := b.r
  simp only [enc, add3, dbl, Prod.mk.injEq] at h
  simp only [Prod.mk.injEq]; omega

def binter (le : Bool) (b b' : Blk) : Option Blk :=
  if b.i = b'.i ∧ b.r = b'.r ∧ (le = true ∨ b.c = b'.c) then some ⟨b.i, b.r, sup3 b.u b'.u, min b.c b'.c⟩
  else none

def oset (le : Bool) (w : ℕ) (o : Option Blk) (k : ℕ) : Finset (ℕ × P3) := o.elim ∅ (fun b => bset le w b k)

theorem bset_inter {le : Bool} {w : ℕ} {b b' : Blk} (hb : bval b) (hb' : bval b') (k : ℕ) :
    bset le w b k ∩ bset le w b' k = oset le w (binter le b b') k := by
  obtain ⟨i, ⟨r1, r2, r3⟩, ⟨u1, u2, u3⟩, c⟩ := b
  obtain ⟨i', ⟨r1', r2', r3'⟩, ⟨u1', u2', u3'⟩, c'⟩ := b'
  simp only [bval] at hb hb'
  unfold binter oset
  split_ifs with h
  · obtain ⟨rfl, hr, hc⟩ := h
    simp only [Prod.mk.injEq] at hr
    obtain ⟨rfl, rfl, rfl⟩ := hr
    ext ⟨j, p⟩
    simp only [Option.elim, mem_inter, mem_bset]
    constructor
    · rintro ⟨⟨rfl, v, hv, rfl⟩, ⟨-, v', hv', hp⟩⟩
      obtain ⟨a, b, d⟩ := v
      obtain ⟨a', b', d'⟩ := v'
      simp only [enc, add3, dbl, Prod.mk.injEq] at hp
      have e1 : a = a' := by omega
      have e2 : b = b' := by omega
      have e3 : d = d' := by omega
      subst e1 e2 e3
      refine ⟨rfl, (a, b, d), ?_, rfl⟩
      simp only [mem_reg, le3, sup3, lev, s3] at hv hv' ⊢
      refine ⟨⟨by omega, by omega, by omega⟩, hv.2.1, ?_⟩
      rcases hc with hc | hc
      · subst hc; simp only [↓reduceIte] at hv hv' ⊢; omega
      · subst hc; cases le <;> simp only [Bool.false_eq_true, ↓reduceIte] at hv hv' ⊢ <;> omega
    · rintro ⟨rfl, v, hv, rfl⟩
      obtain ⟨a, b, d⟩ := v
      simp only [mem_reg, le3, sup3, lev, s3] at hv
      refine ⟨⟨rfl, (a, b, d), ?_, rfl⟩, ⟨rfl, (a, b, d), ?_, rfl⟩⟩ <;>
        simp only [mem_reg, le3, lev, s3] <;> refine ⟨⟨by omega, by omega, by omega⟩, hv.2.1, ?_⟩ <;>
        rcases hc with hc | hc
      · subst hc; simp only [↓reduceIte] at hv ⊢; omega
      · subst hc; cases le <;> simp only [Bool.false_eq_true, ↓reduceIte, min_self] at hv ⊢ <;> omega
      · subst hc; simp only [↓reduceIte] at hv ⊢; omega
      · subst hc; cases le <;> simp only [Bool.false_eq_true, ↓reduceIte, min_self] at hv ⊢ <;> omega
  · simp only [Option.elim]
    rw [eq_empty_iff_forall_notMem]
    rintro ⟨j, p⟩ hx
    simp only [mem_inter, mem_bset] at hx
    obtain ⟨⟨rfl, v, hv, rfl⟩, ⟨hi, v', hv', hp⟩⟩ := hx
    obtain ⟨a, b, d⟩ := v
    obtain ⟨a', b', d'⟩ := v'
    simp only [enc, add3, dbl, Prod.mk.injEq] at hp
    simp only [mem_reg, lev, s3] at hv hv'
    apply h
    have e1 : r1 = r1' := by omega
    have e2 : r2 = r2' := by omega
    have e3 : r3 = r3' := by omega
    refine ⟨hi, by rw [e1, e2, e3], ?_⟩
    cases le
    · right; dsimp only at hv hv' ⊢; simp only [Bool.false_eq_true, ↓reduceIte] at hv hv'; omega
    · left; rfl

theorem binter_val {le : Bool} {b b' x : Blk} (hb : bval b) (h : binter le b b' = some x) : bval x := by
  unfold binter at h
  split_ifs at h
  cases h; exact hb

def bunion (le : Bool) (w : ℕ) : List Blk → ℕ → Finset (ℕ × P3)
  | [], _ => ∅
  | b :: bs, k => bset le w b k ∪ bunion le w bs k

theorem mem_bunion {le : Bool} {w : ℕ} {bs : List Blk} {k : ℕ} {x : ℕ × P3} :
    x ∈ bunion le w bs k ↔ ∃ b ∈ bs, x ∈ bset le w b k := by
  induction bs with
  | nil => simp [bunion]
  | cons b bs ih => simp [bunion, ih]

theorem bunion_append (le : Bool) (w : ℕ) (as bs : List Blk) (k : ℕ) :
    bunion le w (as ++ bs) k = bunion le w as k ∪ bunion le w bs k := by
  induction as with
  | nil => simp [bunion]
  | cons a as ih => simp [bunion, ih, union_assoc]

theorem bset_inter_bunion {le : Bool} {w : ℕ} {b : Blk} (hb : bval b) (k : ℕ) :
    ∀ bs : List Blk, (∀ x ∈ bs, bval x) →
      bset le w b k ∩ bunion le w bs k = bunion le w (bs.filterMap (binter le b)) k
  | [], _ => by simp [bunion]
  | x :: xs, hv => by
    have hx : bval x := hv x (by simp)
    have ih := bset_inter_bunion (le := le) (w := w) hb k xs (fun y hy => hv y (by simp [hy]))
    rw [bunion, inter_union_distrib_left, ih, bset_inter hb hx]
    cases h : binter le b x <;> simp [h, oset, bunion]

/-- inclusion–exclusion terms: signs and blocks -/
def ieT (le : Bool) : ℕ → List Blk → List (ℤ × Blk)
  | 0, _ => []
  | _ + 1, [] => []
  | f + 1, b :: bs => (1, b) :: (ieT le f bs ++ (ieT le f (bs.filterMap (binter le b))).map (fun x => (-x.1, x.2)))

theorem card_bunion (le : Bool) (w : ℕ) (k : ℕ) :
    ∀ (f : ℕ) (bs : List Blk), bs.length ≤ f → (∀ x ∈ bs, bval x) →
      ((bunion le w bs k).card : ℤ) = ((ieT le f bs).map (fun x => x.1 * ((bset le w x.2 k).card : ℤ))).sum
  | 0, [], _, _ => by simp [bunion, ieT]
  | f + 1, [], _, _ => by simp [bunion, ieT]
  | f + 1, b :: bs, hl, hv => by
    have hb : bval b := hv b (by simp)
    have hbs : ∀ x ∈ bs, bval x := fun x hx => hv x (by simp [hx])
    have hl' : bs.length ≤ f := by simpa using hl
    have hfm : ∀ x ∈ bs.filterMap (binter le b), bval x := by
      intro x hx
      obtain ⟨y, -, hy⟩ := List.mem_filterMap.mp hx
      exact binter_val hb hy
    have h1 := card_bunion le w k f bs hl' hbs
    have h2 := card_bunion le w k f (bs.filterMap (binter le b))
      ((List.length_filterMap_le _ _).trans hl') hfm
    have hu := card_union_add_card_inter (bset le w b k) (bunion le w bs k)
    rw [bset_inter_bunion hb k bs hbs] at hu
    simp only [bunion, ieT, List.map_cons, List.map_append, List.sum_cons, List.sum_append, List.map_map]
    have h3 : ((ieT le f (List.filterMap (binter le b) bs)).map
        ((fun x : ℤ × Blk => x.1 * ((bset le w x.2 k).card : ℤ)) ∘ fun x => (-x.1, x.2))).sum
        = -((ieT le f (List.filterMap (binter le b) bs)).map
          (fun x : ℤ × Blk => x.1 * ((bset le w x.2 k).card : ℤ))).sum := by
      generalize ieT le f (List.filterMap (binter le b) bs) = l
      induction l with
      | nil => simp
      | cons y l ih => simp only [List.map_cons, List.sum_cons, Function.comp, ih] at ih ⊢; ring
    rw [h3, ← h1, ← h2]
    have : ((bset le w b k ∪ bunion le w bs k).card : ℤ) + (bunion le w (List.filterMap (binter le b) bs) k).card
        = (bset le w b k).card + (bunion le w bs k).card := by exact_mod_cast hu
    linarith

/-- the value of the inclusion–exclusion sum, by the closed count of each region -/
def gval (le : Bool) (w : ℕ) (ts : List (ℤ × Blk)) (k : ℕ) : ℤ :=
  (ts.map (fun x => x.1 * (cardF le w x.2.u (k + x.2.c) : ℤ))).sum

theorem card_bunion_gval (le : Bool) (w : ℕ) (hw : w ≤ 2) (bs : List Blk) (hv : ∀ x ∈ bs, bval x) (k : ℕ) :
    ((bunion le w bs k).card : ℤ) = gval le w (ieT le bs.length bs) k := by
  rw [card_bunion le w k bs.length bs le_rfl hv, gval]
  congr 1; apply List.map_congr_left; intro x _
  rw [card_bset, card_reg le w hw]


/-! ### Cells of the pieces, and their codes -/

/-- the translate of a point set -/
def tr (b : P3) (c : Finset P3) : Finset P3 := c.image (add3 b)
/-- the point reflection p ↦ (2,2,2) - p that turns the moved piece into the turned piece -/
def refl2 (p : P3) : P3 := (2 - p.1, 2 - p.2.1, 2 - p.2.2)

/-- the cells of the moved piece at position m, from the list `cU` of the cells of the moved piece at the origin -/
def pieceU (cU : List (Finset P3)) (m : P3) : Finset (Finset P3) := cU.toFinset.image (tr (dbl m))
/-- the cells of the turned piece at position m: corners 2m + (2,2,2) - o -/
def pieceD (cU : List (Finset P3)) (m : P3) : Finset (Finset P3) :=
  (cU.map (fun c => c.image refl2)).toFinset.image (tr (dbl m))

/-- the distinct cells of whole shell n in one cone (a cell is a point set: shared cells count once) -/
def shellCells (cU : List (Finset P3)) (n : ℕ) : Finset (Finset P3) :=
  (layer n).biUnion (pieceU cU) ∪ (layerD n).biUnion (pieceD cU)
/-- the distinct cells of the filled build of depth n in one cone -/
def filledCells (cU : List (Finset P3)) (n : ℕ) : Finset (Finset P3) :=
  (simplex n).biUnion (pieceU cU) ∪ (lower n).biUnion (pieceD cU)

/-- a cell lies in the closed cone (`w = 0`), in the closed wall t₃ = 0 (`w = 1`), on the ray t₂ = t₃ = 0 (`w = 2`) -/
def inW (w : ℕ) (c : Finset P3) : Prop := ∀ p ∈ c, wok w p
instance (w : ℕ) : DecidablePred (inW w) := fun c => by unfold inW; infer_instance

def pts (shp : List (Finset P3)) (x : ℕ × P3) : Finset P3 := tr x.2 (shp.getD x.1 ∅)

def toBlk (e : ℕ) (it : ℕ × P3) : Blk :=
  ⟨it.1, (it.2.1 % 2, it.2.2.1 % 2, it.2.2.2 % 2), (it.2.1 / 2, it.2.2.1 / 2, it.2.2.2 / 2),
    it.2.1 / 2 + it.2.2.1 / 2 + it.2.2.2 / 2 + e⟩

def codes (T : List (ℕ × P3)) (S : Finset P3) : Finset (ℕ × P3) :=
  S.biUnion (fun m => T.toFinset.image (fun it => (it.1, add3 (dbl m) it.2)))

theorem tr_tr (a b : P3) (s : Finset P3) : tr a (tr b s) = tr (add3 a b) s := by
  simp only [tr, image_image]
  congr 1; funext p; simp only [Function.comp, add3]; ext <;> simp <;> omega

theorem biUnion_piece (shp : List (Finset P3)) (T : List (ℕ × P3)) (cs : List (Finset P3))
    (hT : cs = T.map (fun it => tr it.2 (shp.getD it.1 ∅))) (S : Finset P3) :
    S.biUnion (fun m => cs.toFinset.image (tr (dbl m))) = (codes T S).image (pts shp) := by
  subst hT
  ext c
  simp only [mem_biUnion, mem_image, List.mem_toFinset, List.mem_map, codes, pts]
  constructor
  · rintro ⟨m, hm, c0, ⟨it, hit, rfl⟩, rfl⟩
    exact ⟨(it.1, add3 (dbl m) it.2), ⟨m, hm, it, hit, rfl⟩, (tr_tr _ _ _).symm⟩
  · rintro ⟨x, ⟨m, hm, it, hit, rfl⟩, rfl⟩
    exact ⟨m, hm, _, ⟨it, hit, rfl⟩, tr_tr _ _ _⟩

theorem mem_codes_single (le : Bool) (k e : ℕ) (it : ℕ × P3) (x : ℕ × P3) :
    (∃ m ∈ reg le 0 (0, 0, 0) (k + e), (it.1, add3 (dbl m) it.2) = x) ↔ x ∈ bset le 0 (toBlk e it) k := by
  obtain ⟨i, t1, t2, t3⟩ := it
  obtain ⟨j, p1, p2, p3⟩ := x
  rw [mem_bset]
  simp only [toBlk, enc, add3, dbl, Prod.mk.injEq]
  constructor
  · rintro ⟨⟨m1, m2, m3⟩, hm, rfl, rfl, rfl, rfl⟩
    refine ⟨rfl, (m1 + t1 / 2, m2 + t2 / 2, m3 + t3 / 2), ?_, by dsimp only; omega, by dsimp only; omega, by dsimp only; omega⟩
    simp only [mem_reg, le3, wok, lev, s3] at hm ⊢
    refine ⟨⟨by omega, by omega, by omega⟩, by simp, ?_⟩
    cases le <;> simp only [Bool.false_eq_true, ↓reduceIte] at hm ⊢ <;> omega
  · rintro ⟨rfl, ⟨v1, v2, v3⟩, hv, rfl, rfl, rfl⟩
    simp only [mem_reg, le3, wok, lev, s3] at hv
    obtain ⟨⟨hv1, hv2, hv3⟩, -, hv4⟩ := hv
    refine ⟨(v1 - t1 / 2, v2 - t2 / 2, v3 - t3 / 2), ?_, rfl, by dsimp only; omega, by dsimp only; omega, by dsimp only; omega⟩
    simp only [mem_reg, le3, wok, lev, s3]
    refine ⟨⟨by omega, by omega, by omega⟩, by simp, ?_⟩
    cases le <;> simp only [Bool.false_eq_true, ↓reduceIte] at hv4 ⊢ <;> omega

theorem codes_reg (le : Bool) (T : List (ℕ × P3)) (k e : ℕ) :
    codes T (reg le 0 (0, 0, 0) (k + e)) = bunion le 0 (T.map (toBlk e)) k := by
  ext x
  rw [mem_bunion]
  simp only [codes, mem_biUnion, mem_image, List.mem_toFinset, List.mem_map]
  constructor
  · rintro ⟨m, hm, it, hit, hx⟩
    exact ⟨toBlk e it, ⟨it, hit, rfl⟩, (mem_codes_single le k e it x).mp ⟨m, hm, hx⟩⟩
  · rintro ⟨b, ⟨it, hit, rfl⟩, hx⟩
    obtain ⟨m, hm, hx⟩ := (mem_codes_single le k e it x).mpr hx
    exact ⟨m, hm, it, hit, hx⟩

/-- a shape with a corner on each coordinate plane: its translate determines the translation -/
def nrm (s : Finset P3) : Prop := (∃ p ∈ s, p.1 = 0) ∧ (∃ p ∈ s, p.2.1 = 0) ∧ (∃ p ∈ s, p.2.2 = 0)
instance (s : Finset P3) : Decidable (nrm s) := by unfold nrm; infer_instance

theorem tr_shift {a b : P3} {s s' : Finset P3} (h : tr a s = tr b s') {p : P3} (hp : p ∈ s) :
    ∃ q ∈ s', add3 b q = add3 a p := by
  have : add3 a p ∈ tr b s' := h ▸ mem_image_of_mem _ hp
  simpa [tr] using this

theorem tr_inj {a b : P3} {s s' : Finset P3} (hs : nrm s) (hs' : nrm s') (h : tr a s = tr b s') :
    a = b ∧ s = s' := by
  obtain ⟨⟨p1, hp1, e1⟩, ⟨p2, hp2, e2⟩, ⟨p3, hp3, e3⟩⟩ := hs
  obtain ⟨⟨q1, hq1, f1⟩, ⟨q2, hq2, f2⟩, ⟨q3, hq3, f3⟩⟩ := hs'
  obtain ⟨r1, -, g1⟩ := tr_shift h hp1
  obtain ⟨r2, -, g2⟩ := tr_shift h hp2
  obtain ⟨r3, -, g3⟩ := tr_shift h hp3
  obtain ⟨r1', -, g1'⟩ := tr_shift h.symm hq1
  obtain ⟨r2', -, g2'⟩ := tr_shift h.symm hq2
  obtain ⟨r3', -, g3'⟩ := tr_shift h.symm hq3
  simp only [add3, Prod.mk.injEq] at g1 g2 g3 g1' g2' g3'
  have hab : a = b := by
    obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
    simp only at *; simp only [Prod.mk.injEq]; omega
  subst hab
  refine ⟨rfl, ?_⟩
  have hinj : Function.Injective (add3 a) := by
    intro x y hxy; obtain ⟨x1, x2, x3⟩ := x; obtain ⟨y1, y2, y3⟩ := y
    simp only [add3, Prod.mk.injEq] at hxy ⊢; omega
  exact image_injective hinj h

theorem pts_inj {shp : List (Finset P3)} (hn : ∀ s ∈ shp, nrm s) (hnd : shp.Nodup) {x y : ℕ × P3}
    (hx : x.1 < shp.length) (hy : y.1 < shp.length) (h : pts shp x = pts shp y) : x = y := by
  simp only [pts, List.getD_eq_getElem _ _ hx, List.getD_eq_getElem _ _ hy] at h
  obtain ⟨h1, h2⟩ := tr_inj (hn _ (List.getElem_mem hx)) (hn _ (List.getElem_mem hy)) h
  have : x.1 = y.1 := (List.Nodup.getElem_inj_iff hnd).mp h2
  exact Prod.ext this h1

theorem wok_add (w : ℕ) (a b : P3) : wok w (add3 a b) ↔ wok w a ∧ wok w b := by
  obtain ⟨a1, a2, a3⟩ := a; obtain ⟨b1, b2, b3⟩ := b
  simp only [wok, add3]; constructor
  · rintro ⟨h1, h2⟩; exact ⟨⟨fun h => by have := h1 h; omega, fun h => by have := h2 h; omega⟩,
      ⟨fun h => by have := h1 h; omega, fun h => by have := h2 h; omega⟩⟩
  · rintro ⟨⟨h1, h2⟩, ⟨h3, h4⟩⟩
    exact ⟨fun h => by have := h1 h; have := h3 h; omega, fun h => by have := h2 h; have := h4 h; omega⟩

theorem wok_dbl (w : ℕ) (a : P3) : wok w (dbl a) ↔ wok w a := by
  obtain ⟨a1, a2, a3⟩ := a
  simp only [wok, dbl]; constructor
  · rintro ⟨h1, h2⟩; exact ⟨fun h => by have := h1 h; omega, fun h => by have := h2 h; omega⟩
  · rintro ⟨h1, h2⟩; exact ⟨fun h => by have := h1 h; omega, fun h => by have := h2 h; omega⟩

theorem wok_zero (v : P3) : wok 0 v := ⟨fun h => by omega, fun h => by omega⟩

/-- the condition for a block to contribute to the wall (or ray) `w` -/
def wcond (shp : List (Finset P3)) (w : ℕ) (b : Blk) : Bool := decide (inW w (shp.getD b.i ∅) ∧ wok w b.r)

theorem filter_bset (shp : List (Finset P3)) (le : Bool) (w : ℕ) (b : Blk) (hs : (shp.getD b.i ∅).Nonempty)
    (k : ℕ) : (bset le 0 b k).filter (fun x => inW w (pts shp x)) =
      if wcond shp w b then bset le w b k else ∅ := by
  have key : ∀ v : P3, inW w (pts shp (b.i, enc v b.r)) ↔ inW w (shp.getD b.i ∅) ∧ wok w b.r ∧ wok w v := by
    intro v
    simp only [inW, pts, tr, mem_image, forall_exists_index, and_imp, forall_apply_eq_imp_iff₂, enc, wok_add,
      wok_dbl]
    obtain ⟨q, hq⟩ := hs
    constructor
    · intro h
      exact ⟨fun p hp => (h p hp).2, (h q hq).1.2, (h q hq).1.1⟩
    · rintro ⟨h1, h2, h3⟩ p hp; exact ⟨⟨h3, h2⟩, h1 p hp⟩
  unfold wcond
  split_ifs with hc
  · simp only [decide_eq_true_eq] at hc
    ext ⟨j, p⟩
    simp only [mem_filter, mem_bset]
    constructor
    · rintro ⟨⟨rfl, v, hv, rfl⟩, h⟩
      refine ⟨rfl, v, ?_, rfl⟩
      rw [key] at h
      simp only [mem_reg] at hv ⊢; exact ⟨hv.1, h.2.2, hv.2.2⟩
    · rintro ⟨rfl, v, hv, rfl⟩
      simp only [mem_reg] at hv
      refine ⟨⟨rfl, v, ?_, rfl⟩, (key v).mpr ⟨hc.1, hc.2, hv.2.1⟩⟩
      simp only [mem_reg]; exact ⟨hv.1, wok_zero v, hv.2.2⟩
  · simp only [decide_eq_true_eq] at hc
    rw [filter_eq_empty_iff]
    rintro ⟨j, p⟩ hx h
    obtain ⟨rfl, v, hv, rfl⟩ := mem_bset.mp hx
    rw [key] at h
    exact hc ⟨h.1, h.2.1⟩

theorem filter_bunion (shp : List (Finset P3)) (le : Bool) (w : ℕ) (k : ℕ) :
    ∀ bs : List Blk, (∀ b ∈ bs, (shp.getD b.i ∅).Nonempty) →
      (bunion le 0 bs k).filter (fun x => inW w (pts shp x)) = bunion le w (bs.filter (wcond shp w)) k
  | [], _ => by simp [bunion]
  | b :: bs, h => by
    rw [bunion, filter_union, filter_bset shp le w b (h b (by simp)) k,
      filter_bunion shp le w k bs (fun x hx => h x (by simp [hx]))]
    by_cases hc : wcond shp w b = true
    · simp [hc, bunion]
    · simp [hc]

/-- the data of one kind of cell: the shapes, the cells of the moved piece at the origin, and for each cell of the moved
and of the turned piece the shape and the translation -/
structure CellData where
  shp : List (Finset P3)
  cU : List (Finset P3)
  TU : List (ℕ × P3)
  TD : List (ℕ × P3)

def CellData.ok (d : CellData) : Prop :=
  d.cU = d.TU.map (fun it => tr it.2 (d.shp.getD it.1 ∅)) ∧
  d.cU.map (fun c => c.image refl2) = d.TD.map (fun it => tr it.2 (d.shp.getD it.1 ∅)) ∧
  (∀ s ∈ d.shp, nrm s) ∧ d.shp.Nodup ∧ (∀ it ∈ d.TU ++ d.TD, it.1 < d.shp.length)
instance (d : CellData) : Decidable d.ok := by unfold CellData.ok; infer_instance

def shellBlocks (d : CellData) (n : ℕ) : List Blk :=
  if n = 0 then d.TU.map (toBlk 0) else d.TU.map (toBlk 1) ++ d.TD.map (toBlk 0)

theorem blocks_props (d : CellData) (hd : d.ok) (n : ℕ) :
    ∀ b ∈ shellBlocks d n, bval b ∧ b.i < d.shp.length ∧ (d.shp.getD b.i ∅).Nonempty := by
  obtain ⟨-, -, hn, -, hl⟩ := hd
  intro b hb
  have hi : ∃ it ∈ d.TU ++ d.TD, ∃ e, b = toBlk e it := by
    unfold shellBlocks at hb
    split_ifs at hb
    · obtain ⟨it, hit, rfl⟩ := List.mem_map.mp hb; exact ⟨it, by simp [hit], 0, rfl⟩
    · rcases List.mem_append.mp hb with h | h
      · obtain ⟨it, hit, rfl⟩ := List.mem_map.mp h; exact ⟨it, by simp [hit], 1, rfl⟩
      · obtain ⟨it, hit, rfl⟩ := List.mem_map.mp h; exact ⟨it, by simp [hit], 0, rfl⟩
  obtain ⟨it, hit, e, rfl⟩ := hi
  have hlt := hl it hit
  refine ⟨⟨by simp only [toBlk]; omega, by simp only [toBlk]; omega, by simp only [toBlk]; omega⟩, hlt, ?_⟩
  simp only [toBlk, List.getD_eq_getElem _ _ hlt]
  obtain ⟨⟨p, hp, -⟩, -⟩ := hn _ (List.getElem_mem hlt)
  exact ⟨p, hp⟩

theorem card_cells_gen (d : CellData) (hd : d.ok) (le : Bool) (w : ℕ) (hw : w ≤ 2) (n : ℕ)
    (S : Finset (Finset P3))
    (hS : S = (codes d.TU (reg le 0 (0, 0, 0) (n - 1 + (if n = 0 then 0 else 1))) ∪
      (if n = 0 then ∅ else codes d.TD (reg le 0 (0, 0, 0) (n - 1 + 0)))).image (pts d.shp)) :
    ((S.filter (inW w)).card : ℤ) =
      gval le w (ieT le ((shellBlocks d n).filter (wcond d.shp w)).length
        ((shellBlocks d n).filter (wcond d.shp w))) (n - 1) := by
  have hp := blocks_props d hd n
  have hcodes : (codes d.TU (reg le 0 (0, 0, 0) (n - 1 + (if n = 0 then 0 else 1))) ∪
      (if n = 0 then ∅ else codes d.TD (reg le 0 (0, 0, 0) (n - 1 + 0)))) =
      bunion le 0 (shellBlocks d n) (n - 1) := by
    unfold shellBlocks
    split_ifs with h
    · rw [codes_reg]; simp
    · rw [codes_reg, codes_reg, bunion_append]
  rw [hS, hcodes, filter_image, filter_bunion d.shp le w _ _ (fun b hb => (hp b hb).2.2)]
  rw [card_image_of_injOn, card_bunion_gval le w hw]
  · intro b hb; exact (hp b (List.mem_of_mem_filter hb)).1
  · intro x hx y hy hxy
    obtain ⟨-, -, hn, hnd, -⟩ := hd
    have hlen : ∀ z ∈ (bunion le w ((shellBlocks d n).filter (wcond d.shp w)) (n - 1)), z.1 < d.shp.length := by
      intro z hz
      obtain ⟨b, hb, hzb⟩ := mem_bunion.mp hz
      rw [mem_bset] at hzb
      rw [hzb.1]; exact (hp b (List.mem_of_mem_filter hb)).2.1
    exact pts_inj hn hnd (hlen x hx) (hlen y hy) hxy

theorem shell_eq (d : CellData) (hd : d.ok) (n : ℕ) : shellCells d.cU n =
    (codes d.TU (reg false 0 (0, 0, 0) (n - 1 + (if n = 0 then 0 else 1))) ∪
      (if n = 0 then ∅ else codes d.TD (reg false 0 (0, 0, 0) (n - 1 + 0)))).image (pts d.shp) := by
  obtain ⟨h1, h2, -⟩ := hd
  rw [image_union, shellCells]
  unfold pieceU pieceD
  rw [biUnion_piece d.shp d.TU d.cU h1, biUnion_piece d.shp d.TD _ h2]
  rcases n with _ | k
  · simp [layerD_zero, layer_eq, codes]
  · simp only [Nat.add_one_sub_one, Nat.add_one_ne_zero, ↓reduceIte, add_zero, layerD_succ, layer_eq]

theorem filled_eq (d : CellData) (hd : d.ok) (n : ℕ) : filledCells d.cU n =
    (codes d.TU (reg true 0 (0, 0, 0) (n - 1 + (if n = 0 then 0 else 1))) ∪
      (if n = 0 then ∅ else codes d.TD (reg true 0 (0, 0, 0) (n - 1 + 0)))).image (pts d.shp) := by
  obtain ⟨h1, h2, -⟩ := hd
  rw [image_union, filledCells]
  unfold pieceU pieceD
  rw [biUnion_piece d.shp d.TU d.cU h1, biUnion_piece d.shp d.TD _ h2]
  rcases n with _ | k
  · simp [lower_zero, simplex_eq, codes]
  · simp only [Nat.add_one_sub_one, Nat.add_one_ne_zero, ↓reduceIte, add_zero, lower_succ, simplex_eq]

/-! ### Cubic sequences -/

def D4 (h : ℕ → ℤ) (k : ℕ) : ℤ := h (k + 4) - 4 * h (k + 3) + 6 * h (k + 2) - 4 * h (k + 1) + h k
def cubicFrom (h : ℕ → ℤ) (K : ℕ) : Prop := ∀ k, K ≤ k → D4 h k = 0

theorem cubic_ext (h P : ℕ → ℤ) (K : ℕ) (hh : cubicFrom h K) (hP : cubicFrom P K)
    (hv : ∀ j < 4, h (K + j) = P (K + j)) : ∀ k, K ≤ k → h k = P k := by
  have step : ∀ j, h (K + j) = P (K + j) ∧ h (K + j + 1) = P (K + j + 1) ∧ h (K + j + 2) = P (K + j + 2) ∧
      h (K + j + 3) = P (K + j + 3) := by
    intro j
    induction j with
    | zero => exact ⟨hv 0 (by norm_num), hv 1 (by norm_num), hv 2 (by norm_num), hv 3 (by norm_num)⟩
    | succ j ih =>
      obtain ⟨a, b, c, d⟩ := ih
      have e1 := hh (K + j) (by omega)
      have e2 := hP (K + j) (by omega)
      simp only [D4] at e1 e2
      refine ⟨by rw [← add_assoc]; exact b, by rw [← add_assoc]; exact c, by rw [← add_assoc]; exact d, ?_⟩
      rw [show K + (j + 1) + 3 = K + j + 4 by omega]
      linear_combination e1 - e2 + 4 * d - 6 * c + 4 * b - a
  intro k hk
  have := (step (k - K)).1
  rwa [Nat.add_sub_cancel' hk] at this

theorem cubicFrom_mono {h : ℕ → ℤ} {K K' : ℕ} (hh : cubicFrom h K) (hK : K ≤ K') : cubicFrom h K' :=
  fun k hk => hh k (hK.trans hk)

def dif (g : ℕ → ℤ) (m : ℕ) : ℤ := g (m + 1) - g m

theorem D4_dif (g : ℕ → ℤ) (m : ℕ) : D4 g m = dif (dif (dif (dif g))) m := by
  simp only [D4, dif]; ring

theorem dif_choose (a d : ℕ) : dif (fun m => ((m + a).choose (d + 1) : ℤ)) = fun m => ((m + a).choose d : ℤ) := by
  funext m; simp only [dif]
  rw [show m + 1 + a = (m + a) + 1 by omega, Nat.choose_succ_succ]; push_cast; ring

theorem dif_choose0 (a : ℕ) : dif (fun m => ((m + a).choose 0 : ℤ)) = fun _ => 0 := by
  funext m; simp [dif]

theorem dif_zero : dif (fun _ => (0 : ℤ)) = fun _ => 0 := by funext m; simp [dif]

theorem choose_cubic (a d : ℕ) (hd : d ≤ 3) (m : ℕ) : D4 (fun m => ((m + a).choose d : ℤ)) m = 0 := by
  rw [D4_dif]
  interval_cases d
  · rw [dif_choose0, dif_zero, dif_zero, dif_zero]
  · rw [dif_choose a 0, dif_choose0, dif_zero, dif_zero]
  · rw [dif_choose a 1, dif_choose a 0, dif_choose0, dif_zero]
  · rw [dif_choose a 2, dif_choose a 1, dif_choose a 0, dif_choose0]

theorem cardF_cubic (le : Bool) (w : ℕ) (hw : w ≤ 2) (u : P3) (c : ℕ) :
    cubicFrom (fun k => (cardF le w u (k + c) : ℤ)) (s3 u - c) := by
  intro k hk
  by_cases hu : wok w u
  · have e : ∀ j, (cardF le w u (k + j + c) : ℤ) =
        (((j + (k + c - s3 u + (if le then 3 - w else 2 - w))).choose (if le then 3 - w else 2 - w) : ℕ) : ℤ) := by
      intro j
      unfold cardF cntN
      rw [if_pos ⟨by omega, hu⟩]
      cases le <;> simp only [Bool.false_eq_true, ↓reduceIte] <;> congr 2 <;> omega
    have := choose_cubic (k + c - s3 u + (if le then 3 - w else 2 - w)) (if le then 3 - w else 2 - w)
      (by split_ifs <;> omega) 0
    simp only [D4, zero_add] at this ⊢
    rw [e 4, e 3, e 2, e 1, show k + c = k + 0 + c by simp, e 0]
    simpa using this
  · simp only [D4, cardF, hu, and_false, ↓reduceIte, Nat.cast_zero]; ring

theorem sum_cubic {α : Type*} (l : List α) (f : α → ℕ → ℤ) (K : α → ℕ) (hf : ∀ x ∈ l, cubicFrom (f x) (K x)) :
    cubicFrom (fun k => (l.map (fun x => f x k)).sum) ((l.map K).foldr max 0) := by
  induction l with
  | nil => intro k _; simp [D4]
  | cons x l ih =>
    intro k hk
    simp only [List.map_cons, List.foldr_cons] at hk
    have h1 := hf x (by simp) k (le_of_max_le_left hk)
    have h2 := ih (fun y hy => hf y (by simp [hy])) k (le_of_max_le_right hk)
    simp only [D4, List.map_cons, List.sum_cons] at h1 h2 ⊢
    linear_combination h1 + h2

def Kof (ts : List (ℤ × Blk)) : ℕ := (ts.map (fun x => s3 x.2.u - x.2.c)).foldr max 0

theorem gval_cubic (le : Bool) (w : ℕ) (hw : w ≤ 2) (ts : List (ℤ × Blk)) : cubicFrom (gval le w ts) (Kof ts) := by
  have := sum_cubic ts (fun x k => x.1 * (cardF le w x.2.u (k + x.2.c) : ℤ)) (fun x => s3 x.2.u - x.2.c) ?_
  · have e : gval le w ts = fun k => (ts.map (fun x => x.1 * (cardF le w x.2.u (k + x.2.c) : ℤ))).sum := rfl
    rw [e, Kof]; simpa [List.map_map] using this
  · intro x _ k hk
    have := cardF_cubic le w hw x.2.u x.2.c k hk
    simp only [D4] at this ⊢
    linear_combination x.1 * this

/-- closing step: a value of the inclusion–exclusion sum that agrees with a cubic at enough points is that cubic -/
theorem gval_poly (le : Bool) (w : ℕ) (hw : w ≤ 2) (ts : List (ℤ × Blk)) (m : ℤ) (P : ℕ → ℤ)
    (hP : ∀ k, D4 P k = 0) (K : ℕ) (hK : Kof ts ≤ K) (hv : ∀ j < K + 4, m * gval le w ts j = P j) :
    ∀ k, m * gval le w ts k = P k := by
  intro k
  by_cases hk : k < K + 4
  · exact hv k hk
  · have hc : cubicFrom (fun k => m * gval le w ts k) K := by
      intro j hj
      have := gval_cubic le w hw ts j (hK.trans hj)
      simp only [D4] at this ⊢
      linear_combination m * this
    exact cubic_ext _ P K hc (fun j _ => hP j) (fun j hj => hv (K + j) (by omega)) k (by omega)


theorem gval_poly1 (le : Bool) (w : ℕ) (hw : w ≤ 2) (ts : List (ℤ × Blk)) (P : ℕ → ℤ)
    (hP : ∀ k, D4 P k = 0) (K : ℕ) (hK : Kof ts ≤ K) (hv : ∀ j < K + 4, gval le w ts j = P j) :
    ∀ k, gval le w ts k = P k := fun k => by
  simpa using gval_poly le w hw ts 1 P hP K hK (fun j hj => by simpa using hv j hj) k

theorem shellBlocks_succ (d : CellData) (k : ℕ) :
    shellBlocks d (k + 1) = d.TU.map (toBlk 1) ++ d.TD.map (toBlk 0) := rfl

theorem filter_inW0 (s : Finset (Finset P3)) : s.filter (inW 0) = s :=
  filter_true_of_mem (fun c _ p _ => wok_zero p)

/-! ### The cells of the piece, and the counts in one cone, on one wall and on one ray -/

/-- the ten corners of the moved piece at the origin (as one-point cells) -/
def corners0 : List (Finset P3) :=
  [{(0, 0, 0)},
   {(2, 0, 0)},
   {(0, 2, 0)},
   {(0, 0, 2)},
   {(2, 1, 0)},
   {(2, 0, 1)},
   {(1, 2, 0)},
   {(0, 2, 1)},
   {(1, 0, 2)},
   {(0, 1, 2)}]

def dV : CellData where
  shp := [{(0, 0, 0)}]
  cU := corners0
  TU := [(0, (0, 0, 0)), (0, (2, 0, 0)), (0, (0, 2, 0)), (0, (0, 0, 2)), (0, (2, 1, 0)), (0, (2, 0, 1)), (0, (1, 2, 0)), (0, (0, 2, 1)), (0, (1, 0, 2)), (0, (0, 1, 2))]
  TD := [(0, (2, 2, 2)), (0, (0, 2, 2)), (0, (2, 0, 2)), (0, (2, 2, 0)), (0, (0, 1, 2)), (0, (0, 2, 1)), (0, (1, 0, 2)), (0, (2, 0, 1)), (0, (1, 2, 0)), (0, (2, 1, 0))]

theorem dV_ok : dV.ok := by decide +kernel

/-- the 15 edges of the moved piece at the origin, as pairs of corners: tip to corner (3), corner to cut corner (6), the long sides of the cut hexagon (3) and its short sides (3) -/
def edges0 : List (Finset P3) :=
  [{(0, 0, 0), (2, 0, 0)},
   {(0, 0, 0), (0, 2, 0)},
   {(0, 0, 0), (0, 0, 2)},
   {(2, 0, 0), (2, 1, 0)},
   {(2, 0, 0), (2, 0, 1)},
   {(0, 2, 0), (1, 2, 0)},
   {(0, 2, 0), (0, 2, 1)},
   {(0, 0, 2), (1, 0, 2)},
   {(0, 0, 2), (0, 1, 2)},
   {(2, 1, 0), (1, 2, 0)},
   {(2, 0, 1), (1, 0, 2)},
   {(0, 2, 1), (0, 1, 2)},
   {(2, 1, 0), (2, 0, 1)},
   {(1, 2, 0), (0, 2, 1)},
   {(1, 0, 2), (0, 1, 2)}]

def dE : CellData where
  shp := [{(0, 0, 0), (2, 0, 0)}, {(0, 0, 0), (0, 2, 0)}, {(0, 0, 0), (0, 0, 2)}, {(0, 0, 0), (0, 1, 0)}, {(0, 0, 0), (0, 0, 1)}, {(0, 0, 0), (1, 0, 0)}, {(0, 1, 0), (1, 0, 0)}, {(0, 0, 1), (1, 0, 0)}, {(0, 0, 1), (0, 1, 0)}]
  cU := edges0
  TU := [(0, (0, 0, 0)), (1, (0, 0, 0)), (2, (0, 0, 0)), (3, (2, 0, 0)), (4, (2, 0, 0)), (5, (0, 2, 0)), (4, (0, 2, 0)), (5, (0, 0, 2)), (3, (0, 0, 2)), (6, (1, 1, 0)), (7, (1, 0, 1)), (8, (0, 1, 1)), (8, (2, 0, 0)), (7, (0, 2, 0)), (6, (0, 0, 2))]
  TD := [(0, (0, 2, 2)), (1, (2, 0, 2)), (2, (2, 2, 0)), (3, (0, 1, 2)), (4, (0, 2, 1)), (5, (1, 0, 2)), (4, (2, 0, 1)), (5, (1, 2, 0)), (3, (2, 1, 0)), (6, (0, 0, 2)), (7, (0, 2, 0)), (8, (2, 0, 0)), (8, (0, 1, 1)), (7, (1, 0, 1)), (6, (1, 1, 0))]

theorem dE_ok : dE.ok := by decide +kernel

/-- the 7 faces of the moved piece at the origin, as corner sets: three pentagons at the tip, three cut triangles, the cut hexagon -/
def faces0 : List (Finset P3) :=
  [{(0, 0, 0), (2, 0, 0), (2, 1, 0), (1, 2, 0), (0, 2, 0)},
   {(0, 0, 0), (2, 0, 0), (2, 0, 1), (1, 0, 2), (0, 0, 2)},
   {(0, 0, 0), (0, 2, 0), (0, 2, 1), (0, 1, 2), (0, 0, 2)},
   {(2, 0, 0), (2, 1, 0), (2, 0, 1)},
   {(0, 2, 0), (1, 2, 0), (0, 2, 1)},
   {(0, 0, 2), (1, 0, 2), (0, 1, 2)},
   {(2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)}]

def dF : CellData where
  shp := [{(0, 0, 0), (0, 2, 0), (1, 2, 0), (2, 0, 0), (2, 1, 0)}, {(0, 0, 0), (0, 0, 2), (1, 0, 2), (2, 0, 0), (2, 0, 1)}, {(0, 0, 0), (0, 0, 2), (0, 1, 2), (0, 2, 0), (0, 2, 1)}, {(0, 0, 0), (0, 0, 1), (0, 1, 0)}, {(0, 0, 0), (0, 0, 1), (1, 0, 0)}, {(0, 0, 0), (0, 1, 0), (1, 0, 0)}, {(0, 1, 2), (0, 2, 1), (1, 0, 2), (1, 2, 0), (2, 0, 1), (2, 1, 0)}, {(0, 1, 0), (0, 2, 0), (1, 0, 0), (2, 0, 0), (2, 2, 0)}, {(0, 0, 1), (0, 0, 2), (1, 0, 0), (2, 0, 0), (2, 0, 2)}, {(0, 0, 1), (0, 0, 2), (0, 1, 0), (0, 2, 0), (0, 2, 2)}, {(0, 0, 1), (0, 1, 0), (0, 1, 1)}, {(0, 0, 1), (1, 0, 0), (1, 0, 1)}, {(0, 1, 0), (1, 0, 0), (1, 1, 0)}]
  cU := faces0
  TU := [(0, (0, 0, 0)), (1, (0, 0, 0)), (2, (0, 0, 0)), (3, (2, 0, 0)), (4, (0, 2, 0)), (5, (0, 0, 2)), (6, (0, 0, 0))]
  TD := [(7, (0, 0, 2)), (8, (0, 2, 0)), (9, (2, 0, 0)), (10, (0, 1, 1)), (11, (1, 0, 1)), (12, (1, 1, 0)), (6, (0, 0, 0))]

theorem dF_ok : dF.ok := by decide +kernel

/-- the 13 corners of the piece in the refined complex: its ten corners and the midpoints e_x of the three edges from the tip -/
def rcorners0 : List (Finset P3) :=
  [{(0, 0, 0)},
   {(2, 0, 0)},
   {(0, 2, 0)},
   {(0, 0, 2)},
   {(2, 1, 0)},
   {(2, 0, 1)},
   {(1, 2, 0)},
   {(0, 2, 1)},
   {(1, 0, 2)},
   {(0, 1, 2)},
   {(1, 0, 0)},
   {(0, 1, 0)},
   {(0, 0, 1)}]

def dRV : CellData where
  shp := [{(0, 0, 0)}]
  cU := rcorners0
  TU := [(0, (0, 0, 0)), (0, (2, 0, 0)), (0, (0, 2, 0)), (0, (0, 0, 2)), (0, (2, 1, 0)), (0, (2, 0, 1)), (0, (1, 2, 0)), (0, (0, 2, 1)), (0, (1, 0, 2)), (0, (0, 1, 2)), (0, (1, 0, 0)), (0, (0, 1, 0)), (0, (0, 0, 1))]
  TD := [(0, (2, 2, 2)), (0, (0, 2, 2)), (0, (2, 0, 2)), (0, (2, 2, 0)), (0, (0, 1, 2)), (0, (0, 2, 1)), (0, (1, 0, 2)), (0, (2, 0, 1)), (0, (1, 2, 0)), (0, (2, 1, 0)), (0, (1, 2, 2)), (0, (2, 1, 2)), (0, (2, 2, 1))]

theorem dRV_ok : dRV.ok := by decide +kernel

/-- the 21 edges of the piece in the refined complex: the edges from the tip halved at e_x (6), corner to cut corner (6), the long sides of the hexagon (3), the cuts e_x e_y of the pentagons (3), the short sides of the hexagon (3) -/
def redges0 : List (Finset P3) :=
  [{(0, 0, 0), (1, 0, 0)},
   {(1, 0, 0), (2, 0, 0)},
   {(0, 0, 0), (0, 1, 0)},
   {(0, 1, 0), (0, 2, 0)},
   {(0, 0, 0), (0, 0, 1)},
   {(0, 0, 1), (0, 0, 2)},
   {(2, 0, 0), (2, 1, 0)},
   {(2, 0, 0), (2, 0, 1)},
   {(0, 2, 0), (1, 2, 0)},
   {(0, 2, 0), (0, 2, 1)},
   {(0, 0, 2), (1, 0, 2)},
   {(0, 0, 2), (0, 1, 2)},
   {(2, 1, 0), (1, 2, 0)},
   {(1, 0, 0), (0, 1, 0)},
   {(2, 0, 1), (1, 0, 2)},
   {(1, 0, 0), (0, 0, 1)},
   {(0, 2, 1), (0, 1, 2)},
   {(0, 1, 0), (0, 0, 1)},
   {(2, 1, 0), (2, 0, 1)},
   {(1, 2, 0), (0, 2, 1)},
   {(1, 0, 2), (0, 1, 2)}]

def dRE : CellData where
  shp := [{(0, 0, 0), (1, 0, 0)}, {(0, 0, 0), (0, 1, 0)}, {(0, 0, 0), (0, 0, 1)}, {(0, 1, 0), (1, 0, 0)}, {(0, 0, 1), (1, 0, 0)}, {(0, 0, 1), (0, 1, 0)}]
  cU := redges0
  TU := [(0, (0, 0, 0)), (0, (1, 0, 0)), (1, (0, 0, 0)), (1, (0, 1, 0)), (2, (0, 0, 0)), (2, (0, 0, 1)), (1, (2, 0, 0)), (2, (2, 0, 0)), (0, (0, 2, 0)), (2, (0, 2, 0)), (0, (0, 0, 2)), (1, (0, 0, 2)), (3, (1, 1, 0)), (3, (0, 0, 0)), (4, (1, 0, 1)), (4, (0, 0, 0)), (5, (0, 1, 1)), (5, (0, 0, 0)), (5, (2, 0, 0)), (4, (0, 2, 0)), (3, (0, 0, 2))]
  TD := [(0, (1, 2, 2)), (0, (0, 2, 2)), (1, (2, 1, 2)), (1, (2, 0, 2)), (2, (2, 2, 1)), (2, (2, 2, 0)), (1, (0, 1, 2)), (2, (0, 2, 1)), (0, (1, 0, 2)), (2, (2, 0, 1)), (0, (1, 2, 0)), (1, (2, 1, 0)), (3, (0, 0, 2)), (3, (1, 1, 2)), (4, (0, 2, 0)), (4, (1, 2, 1)), (5, (2, 0, 0)), (5, (2, 1, 1)), (5, (0, 1, 1)), (4, (1, 0, 1)), (3, (1, 1, 0))]

theorem dRE_ok : dRE.ok := by decide +kernel

/-- the moved piece at the origin as one cell: its ten corners -/
def piece0 : List (Finset P3) :=
  [{(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)}]

def dP : CellData where
  shp := [{(0, 0, 0), (0, 0, 2), (0, 1, 2), (0, 2, 0), (0, 2, 1), (1, 0, 2), (1, 2, 0), (2, 0, 0), (2, 0, 1), (2, 1, 0)}, {(0, 1, 2), (0, 2, 1), (0, 2, 2), (1, 0, 2), (1, 2, 0), (2, 0, 1), (2, 0, 2), (2, 1, 0), (2, 2, 0), (2, 2, 2)}]
  cU := piece0
  TU := [(0, (0, 0, 0))]
  TD := [(1, (0, 0, 0))]

theorem dP_ok : dP.ok := by decide +kernel

/-- the 10 faces of the piece in the refined complex: each pentagon cut into the triangle O e_x e_y and a hexagon (6), the three cut triangles, the cut hexagon -/
def rfaces0 : List (Finset P3) :=
  [{(0, 0, 0), (1, 0, 0), (0, 1, 0)},
   {(1, 0, 0), (2, 0, 0), (2, 1, 0), (1, 2, 0), (0, 2, 0), (0, 1, 0)},
   {(0, 0, 0), (1, 0, 0), (0, 0, 1)},
   {(1, 0, 0), (2, 0, 0), (2, 0, 1), (1, 0, 2), (0, 0, 2), (0, 0, 1)},
   {(0, 0, 0), (0, 1, 0), (0, 0, 1)},
   {(0, 1, 0), (0, 2, 0), (0, 2, 1), (0, 1, 2), (0, 0, 2), (0, 0, 1)},
   {(2, 0, 0), (2, 1, 0), (2, 0, 1)},
   {(0, 2, 0), (1, 2, 0), (0, 2, 1)},
   {(0, 0, 2), (1, 0, 2), (0, 1, 2)},
   {(2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)}]

def dRF : CellData where
  shp := [{(0, 0, 0), (0, 1, 0), (1, 0, 0)}, {(0, 1, 0), (0, 2, 0), (1, 0, 0), (1, 2, 0), (2, 0, 0), (2, 1, 0)}, {(0, 0, 0), (0, 0, 1), (1, 0, 0)}, {(0, 0, 1), (0, 0, 2), (1, 0, 0), (1, 0, 2), (2, 0, 0), (2, 0, 1)}, {(0, 0, 0), (0, 0, 1), (0, 1, 0)}, {(0, 0, 1), (0, 0, 2), (0, 1, 0), (0, 1, 2), (0, 2, 0), (0, 2, 1)}, {(0, 1, 2), (0, 2, 1), (1, 0, 2), (1, 2, 0), (2, 0, 1), (2, 1, 0)}, {(0, 1, 0), (1, 0, 0), (1, 1, 0)}, {(0, 0, 1), (1, 0, 0), (1, 0, 1)}, {(0, 0, 1), (0, 1, 0), (0, 1, 1)}]
  cU := rfaces0
  TU := [(0, (0, 0, 0)), (1, (0, 0, 0)), (2, (0, 0, 0)), (3, (0, 0, 0)), (4, (0, 0, 0)), (5, (0, 0, 0)), (4, (2, 0, 0)), (2, (0, 2, 0)), (0, (0, 0, 2)), (6, (0, 0, 0))]
  TD := [(7, (1, 1, 2)), (1, (0, 0, 2)), (8, (1, 2, 1)), (3, (0, 2, 0)), (9, (2, 1, 1)), (5, (2, 0, 0)), (9, (0, 1, 1)), (8, (1, 0, 1)), (7, (1, 1, 0)), (6, (0, 0, 0))]

theorem dRF_ok : dRF.ok := by decide +kernel

theorem shell_corners_cone (n : ℕ) : 2 * ((shellCells dV.cU n).card : ℤ) = 9 * (n : ℤ) ^ 2 + 33 * (n : ℤ) + 20 := by
  rw [← filter_inW0 (shellCells dV.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dV dV_ok false 0 (by norm_num) 0 _ (shell_eq dV dV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dV dV_ok false 0 (by norm_num) (k + 1) _ (shell_eq dV dV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly false 0 (by norm_num) _ 2 (fun k => 9 * ((k : ℤ) + 1) ^ 2 + 33 * ((k : ℤ) + 1) + 20) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_corners_wall (n : ℕ) : (((shellCells dV.cU n).filter (inW 1)).card : ℤ) = 6 * (n : ℤ) + 5 := by
  rcases n with _ | k
  · rw [card_cells_gen dV dV_ok false 1 (by norm_num) 0 _ (shell_eq dV dV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dV dV_ok false 1 (by norm_num) (k + 1) _ (shell_eq dV dV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 6 * ((k : ℤ) + 1) + 5) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_corners_ray (n : ℕ) : (((shellCells dV.cU n).filter (inW 2)).card : ℤ) = 2 := by
  rcases n with _ | k
  · rw [card_cells_gen dV dV_ok false 2 (by norm_num) 0 _ (shell_eq dV dV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dV dV_ok false 2 (by norm_num) (k + 1) _ (shell_eq dV dV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 2) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_corners_cone (n : ℕ) : 6 * ((filledCells dV.cU n).card : ℤ) = 4 * (n : ℤ) ^ 3 + 39 * (n : ℤ) ^ 2 + 89 * (n : ℤ) + 60 := by
  rw [← filter_inW0 (filledCells dV.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dV dV_ok true 0 (by norm_num) 0 _ (filled_eq dV dV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dV dV_ok true 0 (by norm_num) (k + 1) _ (filled_eq dV dV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 6 (fun k => 4 * ((k : ℤ) + 1) ^ 3 + 39 * ((k : ℤ) + 1) ^ 2 + 89 * ((k : ℤ) + 1) + 60) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_corners_wall (n : ℕ) : 2 * (((filledCells dV.cU n).filter (inW 1)).card : ℤ) = 3 * (n : ℤ) ^ 2 + 11 * (n : ℤ) + 10 := by
  rcases n with _ | k
  · rw [card_cells_gen dV dV_ok true 1 (by norm_num) 0 _ (filled_eq dV dV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dV dV_ok true 1 (by norm_num) (k + 1) _ (filled_eq dV dV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 1 (by norm_num) _ 2 (fun k => 3 * ((k : ℤ) + 1) ^ 2 + 11 * ((k : ℤ) + 1) + 10) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_corners_ray (n : ℕ) : (((filledCells dV.cU n).filter (inW 2)).card : ℤ) = 1 * (n : ℤ) + 2 := by
  rcases n with _ | k
  · rw [card_cells_gen dV dV_ok true 2 (by norm_num) 0 _ (filled_eq dV dV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dV dV_ok true 2 (by norm_num) (k + 1) _ (filled_eq dV dV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 1 * ((k : ℤ) + 1) + 2) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_edges_cone (n : ℕ) : ((shellCells dE.cU n).card : ℤ) = 12 * (n : ℤ) ^ 2 + 30 * (n : ℤ) + 15 := by
  rw [← filter_inW0 (shellCells dE.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dE dE_ok false 0 (by norm_num) 0 _ (shell_eq dE dE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dE dE_ok false 0 (by norm_num) (k + 1) _ (shell_eq dE dE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 0 (by norm_num) _ (fun k => 12 * ((k : ℤ) + 1) ^ 2 + 30 * ((k : ℤ) + 1) + 15) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_edges_wall (n : ℕ) : (((shellCells dE.cU n).filter (inW 1)).card : ℤ) = 8 * (n : ℤ) + 5 := by
  rcases n with _ | k
  · rw [card_cells_gen dE dE_ok false 1 (by norm_num) 0 _ (shell_eq dE dE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dE dE_ok false 1 (by norm_num) (k + 1) _ (shell_eq dE dE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 8 * ((k : ℤ) + 1) + 5) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_edges_ray (n : ℕ) : (((shellCells dE.cU n).filter (inW 2)).card : ℤ) = 1 := by
  rcases n with _ | k
  · rw [card_cells_gen dE dE_ok false 2 (by norm_num) 0 _ (shell_eq dE dE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dE dE_ok false 2 (by norm_num) (k + 1) _ (shell_eq dE dE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 1) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_edges_cone (n : ℕ) : 2 * ((filledCells dE.cU n).card : ℤ) = 5 * (n : ℤ) ^ 3 + 36 * (n : ℤ) ^ 2 + 61 * (n : ℤ) + 30 := by
  rw [← filter_inW0 (filledCells dE.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dE dE_ok true 0 (by norm_num) 0 _ (filled_eq dE dE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dE dE_ok true 0 (by norm_num) (k + 1) _ (filled_eq dE dE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 2 (fun k => 5 * ((k : ℤ) + 1) ^ 3 + 36 * ((k : ℤ) + 1) ^ 2 + 61 * ((k : ℤ) + 1) + 30) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_edges_wall (n : ℕ) : 2 * (((filledCells dE.cU n).filter (inW 1)).card : ℤ) = 7 * (n : ℤ) ^ 2 + 17 * (n : ℤ) + 10 := by
  rcases n with _ | k
  · rw [card_cells_gen dE dE_ok true 1 (by norm_num) 0 _ (filled_eq dE dE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dE dE_ok true 1 (by norm_num) (k + 1) _ (filled_eq dE dE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 1 (by norm_num) _ 2 (fun k => 7 * ((k : ℤ) + 1) ^ 2 + 17 * ((k : ℤ) + 1) + 10) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_edges_ray (n : ℕ) : (((filledCells dE.cU n).filter (inW 2)).card : ℤ) = 1 * (n : ℤ) + 1 := by
  rcases n with _ | k
  · rw [card_cells_gen dE dE_ok true 2 (by norm_num) 0 _ (filled_eq dE dE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dE dE_ok true 2 (by norm_num) (k + 1) _ (filled_eq dE dE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 1 * ((k : ℤ) + 1) + 1) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_faces_cone (n : ℕ) : ((shellCells dF.cU n).card : ℤ) = 7 * (n : ℤ) ^ 2 + 14 * (n : ℤ) + 7 := by
  rw [← filter_inW0 (shellCells dF.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dF dF_ok false 0 (by norm_num) 0 _ (shell_eq dF dF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dF dF_ok false 0 (by norm_num) (k + 1) _ (shell_eq dF dF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 0 (by norm_num) _ (fun k => 7 * ((k : ℤ) + 1) ^ 2 + 14 * ((k : ℤ) + 1) + 7) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_faces_wall (n : ℕ) : (((shellCells dF.cU n).filter (inW 1)).card : ℤ) = 2 * (n : ℤ) + 1 := by
  rcases n with _ | k
  · rw [card_cells_gen dF dF_ok false 1 (by norm_num) 0 _ (shell_eq dF dF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dF dF_ok false 1 (by norm_num) (k + 1) _ (shell_eq dF dF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 2 * ((k : ℤ) + 1) + 1) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_faces_ray (n : ℕ) : (((shellCells dF.cU n).filter (inW 2)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dF dF_ok false 2 (by norm_num) 0 _ (shell_eq dF dF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dF dF_ok false 2 (by norm_num) (k + 1) _ (shell_eq dF dF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_faces_cone (n : ℕ) : 6 * ((filledCells dF.cU n).card : ℤ) = 13 * (n : ℤ) ^ 3 + 60 * (n : ℤ) ^ 2 + 89 * (n : ℤ) + 42 := by
  rw [← filter_inW0 (filledCells dF.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dF dF_ok true 0 (by norm_num) 0 _ (filled_eq dF dF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dF dF_ok true 0 (by norm_num) (k + 1) _ (filled_eq dF dF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 6 (fun k => 13 * ((k : ℤ) + 1) ^ 3 + 60 * ((k : ℤ) + 1) ^ 2 + 89 * ((k : ℤ) + 1) + 42) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_faces_wall (n : ℕ) : (((filledCells dF.cU n).filter (inW 1)).card : ℤ) = 1 * (n : ℤ) ^ 2 + 2 * (n : ℤ) + 1 := by
  rcases n with _ | k
  · rw [card_cells_gen dF dF_ok true 1 (by norm_num) 0 _ (filled_eq dF dF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dF dF_ok true 1 (by norm_num) (k + 1) _ (filled_eq dF dF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 1 (by norm_num) _ (fun k => 1 * ((k : ℤ) + 1) ^ 2 + 2 * ((k : ℤ) + 1) + 1) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_faces_ray (n : ℕ) : (((filledCells dF.cU n).filter (inW 2)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dF dF_ok true 2 (by norm_num) 0 _ (filled_eq dF dF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dF dF_ok true 2 (by norm_num) (k + 1) _ (filled_eq dF dF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_rcorners_cone (n : ℕ) : 2 * ((shellCells dRV.cU n).card : ℤ) = 9 * (n : ℤ) ^ 2 + 33 * (n : ℤ) + 26 := by
  rw [← filter_inW0 (shellCells dRV.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dRV dRV_ok false 0 (by norm_num) 0 _ (shell_eq dRV dRV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRV dRV_ok false 0 (by norm_num) (k + 1) _ (shell_eq dRV dRV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly false 0 (by norm_num) _ 2 (fun k => 9 * ((k : ℤ) + 1) ^ 2 + 33 * ((k : ℤ) + 1) + 26) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_rcorners_wall (n : ℕ) : (((shellCells dRV.cU n).filter (inW 1)).card : ℤ) = 6 * (n : ℤ) + 7 := by
  rcases n with _ | k
  · rw [card_cells_gen dRV dRV_ok false 1 (by norm_num) 0 _ (shell_eq dRV dRV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRV dRV_ok false 1 (by norm_num) (k + 1) _ (shell_eq dRV dRV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 6 * ((k : ℤ) + 1) + 7) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_rcorners_ray (n : ℕ) : (((shellCells dRV.cU n).filter (inW 2)).card : ℤ) = 3 := by
  rcases n with _ | k
  · rw [card_cells_gen dRV dRV_ok false 2 (by norm_num) 0 _ (shell_eq dRV dRV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRV dRV_ok false 2 (by norm_num) (k + 1) _ (shell_eq dRV dRV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 3) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_rcorners_cone (n : ℕ) : 6 * ((filledCells dRV.cU n).card : ℤ) = 4 * (n : ℤ) ^ 3 + 39 * (n : ℤ) ^ 2 + 107 * (n : ℤ) + 78 := by
  rw [← filter_inW0 (filledCells dRV.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dRV dRV_ok true 0 (by norm_num) 0 _ (filled_eq dRV dRV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRV dRV_ok true 0 (by norm_num) (k + 1) _ (filled_eq dRV dRV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 6 (fun k => 4 * ((k : ℤ) + 1) ^ 3 + 39 * ((k : ℤ) + 1) ^ 2 + 107 * ((k : ℤ) + 1) + 78) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_rcorners_wall (n : ℕ) : 2 * (((filledCells dRV.cU n).filter (inW 1)).card : ℤ) = 3 * (n : ℤ) ^ 2 + 15 * (n : ℤ) + 14 := by
  rcases n with _ | k
  · rw [card_cells_gen dRV dRV_ok true 1 (by norm_num) 0 _ (filled_eq dRV dRV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRV dRV_ok true 1 (by norm_num) (k + 1) _ (filled_eq dRV dRV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 1 (by norm_num) _ 2 (fun k => 3 * ((k : ℤ) + 1) ^ 2 + 15 * ((k : ℤ) + 1) + 14) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_rcorners_ray (n : ℕ) : (((filledCells dRV.cU n).filter (inW 2)).card : ℤ) = 2 * (n : ℤ) + 3 := by
  rcases n with _ | k
  · rw [card_cells_gen dRV dRV_ok true 2 (by norm_num) 0 _ (filled_eq dRV dRV_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRV dRV_ok true 2 (by norm_num) (k + 1) _ (filled_eq dRV dRV_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 2 * ((k : ℤ) + 1) + 3) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_redges_cone (n : ℕ) : ((shellCells dRE.cU n).card : ℤ) = 12 * (n : ℤ) ^ 2 + 33 * (n : ℤ) + 21 := by
  rw [← filter_inW0 (shellCells dRE.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dRE dRE_ok false 0 (by norm_num) 0 _ (shell_eq dRE dRE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRE dRE_ok false 0 (by norm_num) (k + 1) _ (shell_eq dRE dRE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 0 (by norm_num) _ (fun k => 12 * ((k : ℤ) + 1) ^ 2 + 33 * ((k : ℤ) + 1) + 21) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_redges_wall (n : ℕ) : (((shellCells dRE.cU n).filter (inW 1)).card : ℤ) = 9 * (n : ℤ) + 8 := by
  rcases n with _ | k
  · rw [card_cells_gen dRE dRE_ok false 1 (by norm_num) 0 _ (shell_eq dRE dRE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRE dRE_ok false 1 (by norm_num) (k + 1) _ (shell_eq dRE dRE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 9 * ((k : ℤ) + 1) + 8) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_redges_ray (n : ℕ) : (((shellCells dRE.cU n).filter (inW 2)).card : ℤ) = 2 := by
  rcases n with _ | k
  · rw [card_cells_gen dRE dRE_ok false 2 (by norm_num) 0 _ (shell_eq dRE dRE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRE dRE_ok false 2 (by norm_num) (k + 1) _ (shell_eq dRE dRE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 2) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_redges_cone (n : ℕ) : 2 * ((filledCells dRE.cU n).card : ℤ) = 4 * (n : ℤ) ^ 3 + 33 * (n : ℤ) ^ 2 + 71 * (n : ℤ) + 42 := by
  rw [← filter_inW0 (filledCells dRE.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dRE dRE_ok true 0 (by norm_num) 0 _ (filled_eq dRE dRE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRE dRE_ok true 0 (by norm_num) (k + 1) _ (filled_eq dRE dRE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 2 (fun k => 4 * ((k : ℤ) + 1) ^ 3 + 33 * ((k : ℤ) + 1) ^ 2 + 71 * ((k : ℤ) + 1) + 42) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_redges_wall (n : ℕ) : (((filledCells dRE.cU n).filter (inW 1)).card : ℤ) = 3 * (n : ℤ) ^ 2 + 11 * (n : ℤ) + 8 := by
  rcases n with _ | k
  · rw [card_cells_gen dRE dRE_ok true 1 (by norm_num) 0 _ (filled_eq dRE dRE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRE dRE_ok true 1 (by norm_num) (k + 1) _ (filled_eq dRE dRE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 1 (by norm_num) _ (fun k => 3 * ((k : ℤ) + 1) ^ 2 + 11 * ((k : ℤ) + 1) + 8) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_redges_ray (n : ℕ) : (((filledCells dRE.cU n).filter (inW 2)).card : ℤ) = 2 * (n : ℤ) + 2 := by
  rcases n with _ | k
  · rw [card_cells_gen dRE dRE_ok true 2 (by norm_num) 0 _ (filled_eq dRE dRE_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRE dRE_ok true 2 (by norm_num) (k + 1) _ (filled_eq dRE dRE_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 2 * ((k : ℤ) + 1) + 2) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_pieces_cone (n : ℕ) : ((shellCells dP.cU n).card : ℤ) = 1 * (n : ℤ) ^ 2 + 2 * (n : ℤ) + 1 := by
  rw [← filter_inW0 (shellCells dP.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dP dP_ok false 0 (by norm_num) 0 _ (shell_eq dP dP_ok 0)]; try decide +kernel
  · rw [card_cells_gen dP dP_ok false 0 (by norm_num) (k + 1) _ (shell_eq dP dP_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 0 (by norm_num) _ (fun k => 1 * ((k : ℤ) + 1) ^ 2 + 2 * ((k : ℤ) + 1) + 1) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_pieces_wall (n : ℕ) : (((shellCells dP.cU n).filter (inW 1)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dP dP_ok false 1 (by norm_num) 0 _ (shell_eq dP dP_ok 0)]; try decide +kernel
  · rw [card_cells_gen dP dP_ok false 1 (by norm_num) (k + 1) _ (shell_eq dP dP_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_pieces_ray (n : ℕ) : (((shellCells dP.cU n).filter (inW 2)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dP dP_ok false 2 (by norm_num) 0 _ (shell_eq dP dP_ok 0)]; try decide +kernel
  · rw [card_cells_gen dP dP_ok false 2 (by norm_num) (k + 1) _ (shell_eq dP dP_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_pieces_cone (n : ℕ) : 6 * ((filledCells dP.cU n).card : ℤ) = 2 * (n : ℤ) ^ 3 + 9 * (n : ℤ) ^ 2 + 13 * (n : ℤ) + 6 := by
  rw [← filter_inW0 (filledCells dP.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dP dP_ok true 0 (by norm_num) 0 _ (filled_eq dP dP_ok 0)]; try decide +kernel
  · rw [card_cells_gen dP dP_ok true 0 (by norm_num) (k + 1) _ (filled_eq dP dP_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 6 (fun k => 2 * ((k : ℤ) + 1) ^ 3 + 9 * ((k : ℤ) + 1) ^ 2 + 13 * ((k : ℤ) + 1) + 6) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_pieces_wall (n : ℕ) : (((filledCells dP.cU n).filter (inW 1)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dP dP_ok true 1 (by norm_num) 0 _ (filled_eq dP dP_ok 0)]; try decide +kernel
  · rw [card_cells_gen dP dP_ok true 1 (by norm_num) (k + 1) _ (filled_eq dP dP_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 1 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_pieces_ray (n : ℕ) : (((filledCells dP.cU n).filter (inW 2)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dP dP_ok true 2 (by norm_num) 0 _ (filled_eq dP dP_ok 0)]; try decide +kernel
  · rw [card_cells_gen dP dP_ok true 2 (by norm_num) (k + 1) _ (filled_eq dP dP_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_rfaces_cone (n : ℕ) : 2 * ((shellCells dRF.cU n).card : ℤ) = 17 * (n : ℤ) ^ 2 + 37 * (n : ℤ) + 20 := by
  rw [← filter_inW0 (shellCells dRF.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dRF dRF_ok false 0 (by norm_num) 0 _ (shell_eq dRF dRF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRF dRF_ok false 0 (by norm_num) (k + 1) _ (shell_eq dRF dRF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly false 0 (by norm_num) _ 2 (fun k => 17 * ((k : ℤ) + 1) ^ 2 + 37 * ((k : ℤ) + 1) + 20) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_rfaces_wall (n : ℕ) : (((shellCells dRF.cU n).filter (inW 1)).card : ℤ) = 3 * (n : ℤ) + 2 := by
  rcases n with _ | k
  · rw [card_cells_gen dRF dRF_ok false 1 (by norm_num) 0 _ (shell_eq dRF dRF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRF dRF_ok false 1 (by norm_num) (k + 1) _ (shell_eq dRF dRF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 1 (by norm_num) _ (fun k => 3 * ((k : ℤ) + 1) + 2) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem shell_rfaces_ray (n : ℕ) : (((shellCells dRF.cU n).filter (inW 2)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dRF dRF_ok false 2 (by norm_num) 0 _ (shell_eq dRF dRF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRF dRF_ok false 2 (by norm_num) (k + 1) _ (shell_eq dRF dRF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 false 2 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_rfaces_cone (n : ℕ) : 6 * ((filledCells dRF.cU n).card : ℤ) = 10 * (n : ℤ) ^ 3 + 69 * (n : ℤ) ^ 2 + 119 * (n : ℤ) + 60 := by
  rw [← filter_inW0 (filledCells dRF.cU n)]
  rcases n with _ | k
  · rw [card_cells_gen dRF dRF_ok true 0 (by norm_num) 0 _ (filled_eq dRF dRF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRF dRF_ok true 0 (by norm_num) (k + 1) _ (filled_eq dRF dRF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 0 (by norm_num) _ 6 (fun k => 10 * ((k : ℤ) + 1) ^ 3 + 69 * ((k : ℤ) + 1) ^ 2 + 119 * ((k : ℤ) + 1) + 60) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_rfaces_wall (n : ℕ) : 2 * (((filledCells dRF.cU n).filter (inW 1)).card : ℤ) = 3 * (n : ℤ) ^ 2 + 7 * (n : ℤ) + 4 := by
  rcases n with _ | k
  · rw [card_cells_gen dRF dRF_ok true 1 (by norm_num) 0 _ (filled_eq dRF dRF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRF dRF_ok true 1 (by norm_num) (k + 1) _ (filled_eq dRF dRF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly true 1 (by norm_num) _ 2 (fun k => 3 * ((k : ℤ) + 1) ^ 2 + 7 * ((k : ℤ) + 1) + 4) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel

theorem filled_rfaces_ray (n : ℕ) : (((filledCells dRF.cU n).filter (inW 2)).card : ℤ) = 0 := by
  rcases n with _ | k
  · rw [card_cells_gen dRF dRF_ok true 2 (by norm_num) 0 _ (filled_eq dRF dRF_ok 0)]; try decide +kernel
  · rw [card_cells_gen dRF dRF_ok true 2 (by norm_num) (k + 1) _ (filled_eq dRF dRF_ok (k + 1))]
    rw [show k + 1 - 1 = k from rfl, shellBlocks_succ]; push_cast
    refine gval_poly1 true 2 (by norm_num) _ (fun k => 0) ?_ 2 ?_ ?_ k
    · intro k; simp only [D4]; (try push_cast); try ring
    · decide +kernel
    · decide +kernel


/-! ### Gluing the cones: whole shell n and the filled build of a solid

A solid with N = 2k body pieces (k = 2, 12, 4, 10, 30 for the tetrahedron, cube, octahedron, icosahedron,
dodecahedron): its cones cut a sphere round O into F = 2k triangles, with E = 3k edges (the walls) and V = k + 2
corners (the rays). `glue k f = F f(cone) − E f(wall) + V f(ray)` counts once every cell that lies in one cone, inside
one wall (two cones, one wall) or on one ray (as many cones as walls at that ray), given the hypothesis of the proof of
Theorem 4(a), shown by hand: the cells in space are those of the cones, in the frame of each cone, and two cones share
exactly the cells of their common wall, the same from both sides. The centre O (a corner of whole shell 0 and of
every filled build) lies in all cones, walls and rays and is subtracted once more. -/

def glue (k : ℕ) (f : ℕ → ℤ) : ℤ := 2 * k * f 0 - 3 * k * f 1 + (k + 2) * f 2

/-- the cells of whole shell n in one closed cone (`w = 0`), on one closed wall (`w = 1`), on one ray (`w = 2`) -/
def shellCount (cU : List (Finset P3)) (n w : ℕ) : ℤ := (((shellCells cU n).filter (inW w)).card : ℤ)
/-- the same for the filled build of depth n -/
def filledCount (cU : List (Finset P3)) (n w : ℕ) : ℤ := (((filledCells cU n).filter (inW w)).card : ℤ)

/-- **Theorem 4(a)**, corners: whole shell n ≥ 1 has N(9n² + 15n + 7)/2 + 4, the body 3N + R + 1 (N = 2k, R = k + 2). -/
theorem shell_corners (k n : ℕ) :
    glue k (shellCount dV.cU n) - (if n = 0 then 1 else 0) =
      if n = 0 then 7 * (k : ℤ) + 3 else (k : ℤ) * (9 * n ^ 2 + 15 * n + 7) + 4 := by
  have h0 := shell_corners_cone n; have h1 := shell_corners_wall n; have h2 := shell_corners_ray n
  simp only [glue, shellCount, filter_inW0]
  split_ifs with hn
  · subst hn; push_cast at h0 h1 h2 ⊢
    linear_combination (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2
  · linear_combination (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2

/-- **Theorem 4(b)**, faces: whole shell n has N(14n² + 22n + 11)/2 distinct faces (every n ≥ 0). -/
theorem shell_faces (k n : ℕ) : glue k (shellCount dF.cU n) = k * (14 * n ^ 2 + 22 * n + 11) := by
  have h0 := shell_faces_cone n; have h1 := shell_faces_wall n; have h2 := shell_faces_ray n
  simp only [glue, shellCount, filter_inW0]
  linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2

/-- Theorem 4(b), the faces of the pieces: each piece has 7 faces, no two equal; the pieces of one cone, (n+1)² of them,
have 7(n+1)² distinct faces, so no face is shared inside a cone; on each wall lie 2n + 1 of them (the faces shared with
the neighbouring cone). -/
theorem piece_faces : faces0.toFinset.card = 7 := by decide

theorem shell_faces_in_cone (n : ℕ) :
    ((shellCells dF.cU n).card : ℤ) = 7 * ((shellCells dP.cU n).card : ℤ) := by
  rw [shell_faces_cone n, shell_pieces_cone n]; ring

/-- The refined faces (10 per piece) of the pieces of one cone: (17n² + 37n + 20)/2 distinct, so 3n(n+1)/2 of the
10(n+1)² coincide (the overlapping halves of the partly shared pentagons, proof of Theorem 4(b)). -/
theorem shell_rfaces_in_cone (n : ℕ) :
    2 * (10 * ((shellCells dP.cU n).card : ℤ) - (shellCells dRF.cU n).card) = 3 * n * (n + 1) := by
  have := shell_rfaces_cone n; rw [shell_pieces_cone n]; linear_combination -this

/-- **Theorem 4(c)**, edges: whole shell n has 2N(6n² + 9n + 4) + 2 distinct edges (every n ≥ 0; N = 2k). -/
theorem shell_edges (k n : ℕ) : glue k (shellCount dE.cU n) = 4 * k * (6 * n ^ 2 + 9 * n + 4) + 2 := by
  have h0 := shell_edges_cone n; have h1 := shell_edges_wall n; have h2 := shell_edges_ray n
  simp only [glue, shellCount, filter_inW0]
  linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2

/-- Whole shell n has N(n+1)² pieces. -/
theorem shell_pieces (k n : ℕ) : glue k (shellCount dP.cU n) = 2 * k * (n + 1) ^ 2 := by
  have h0 := shell_pieces_cone n; have h1 := shell_pieces_wall n; have h2 := shell_pieces_ray n
  simp only [glue, shellCount, filter_inW0]
  linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + (k + 2) * h2

/-- The literal corners, edges, faces and pieces: V − E + F − (pieces) = 2 − 3Nn(n+1)/2 for n ≥ 1, and 1 for the body. -/
theorem shell_literal_alternating (k n : ℕ) :
    (glue k (shellCount dV.cU n) - (if n = 0 then 1 else 0)) - glue k (shellCount dE.cU n)
      + glue k (shellCount dF.cU n) - glue k (shellCount dP.cU n) = 2 - 3 * (k : ℤ) * n * (n + 1) - (if n = 0 then 1 else 0) := by
  rw [shell_corners, shell_edges, shell_faces, shell_pieces]
  split_ifs with hn
  · subst hn; push_cast; ring
  · ring

/-- **Theorem 4(d)**, Euler characteristic: over the cells of the refined complex (the corners and the midpoints of the
edges from the tips; the halved edges, the cuts and the sides of the hexagons; the triangles and hexagons of the cut
pentagons, the cut triangles and the cut hexagons; the pieces), V − E + F − (pieces) = 2 for whole shell n ≥ 1 and 1
for the body. -/
theorem shell_euler (k n : ℕ) :
    (glue k (shellCount dRV.cU n) - (if n = 0 then 1 else 0)) - glue k (shellCount dRE.cU n)
      + glue k (shellCount dRF.cU n) - glue k (shellCount dP.cU n) = if n = 0 then 1 else 2 := by
  have a0 := shell_rcorners_cone n; have a1 := shell_rcorners_wall n; have a2 := shell_rcorners_ray n
  have b0 := shell_redges_cone n; have b1 := shell_redges_wall n; have b2 := shell_redges_ray n
  have c0 := shell_rfaces_cone n; have c1 := shell_rfaces_wall n; have c2 := shell_rfaces_ray n
  have d0 := shell_pieces_cone n; have d1 := shell_pieces_wall n; have d2 := shell_pieces_ray n
  simp only [glue, shellCount, filter_inW0]
  split_ifs with hn
  · subst hn; push_cast at a0 a1 a2 b0 b1 b2 c0 c1 c2 d0 d1 d2 ⊢
    linear_combination (k : ℤ) * a0 - 3 * k * a1 + (k + 2) * a2 - (2 * k * b0 - 3 * k * b1 + (k + 2) * b2)
      + (k * c0 - 3 * k * c1 + (k + 2) * c2) - (2 * k * d0 - 3 * k * d1 + (k + 2) * d2)
  · linear_combination (k : ℤ) * a0 - 3 * k * a1 + (k + 2) * a2 - (2 * k * b0 - 3 * k * b1 + (k + 2) * b2)
      + (k * c0 - 3 * k * c1 + (k + 2) * c2) - (2 * k * d0 - 3 * k * d1 + (k + 2) * d2)

/-- **Theorem 5**, pieces: the filled build of depth n has N(n+1)(n+2)(2n+3)/6 pieces. -/
theorem filled_pieces (k n : ℕ) : 6 * glue k (filledCount dP.cU n) = 2 * k * ((n + 1) * (n + 2) * (2 * n + 3)) := by
  have h0 := filled_pieces_cone n; have h1 := filled_pieces_wall n; have h2 := filled_pieces_ray n
  simp only [glue, filledCount, filter_inW0]
  linear_combination 2 * (k : ℤ) * h0 - 18 * k * h1 + 6 * (k + 2) * h2

/-- **Theorem 5**, corners: N(8n³ + 51n² + 85n + 42)/12 + 2n + 3 (the centre O counted once). -/
theorem filled_corners (k n : ℕ) :
    6 * (glue k (filledCount dV.cU n) - 1) = k * (8 * n ^ 3 + 51 * n ^ 2 + 85 * n + 42) + 6 * (2 * n + 3) := by
  have h0 := filled_corners_cone n; have h1 := filled_corners_wall n; have h2 := filled_corners_ray n
  simp only [glue, filledCount, filter_inW0]
  linear_combination 2 * (k : ℤ) * h0 - 9 * k * h1 + 6 * (k + 2) * h2

/-- **Theorem 5**, edges: N(10n³ + 51n² + 73n + 32)/4 + 2n + 2. -/
theorem filled_edges (k n : ℕ) :
    2 * glue k (filledCount dE.cU n) = k * (10 * n ^ 3 + 51 * n ^ 2 + 73 * n + 32) + 2 * (2 * n + 2) := by
  have h0 := filled_edges_cone n; have h1 := filled_edges_wall n; have h2 := filled_edges_ray n
  simp only [glue, filledCount, filter_inW0]
  linear_combination 2 * (k : ℤ) * h0 - 3 * k * h1 + 2 * (k + 2) * h2

/-- **Theorem 5**, faces: N(13n³ + 51n² + 71n + 33)/6. -/
theorem filled_faces (k n : ℕ) : 3 * glue k (filledCount dF.cU n) = k * (13 * n ^ 3 + 51 * n ^ 2 + 71 * n + 33) := by
  have h0 := filled_faces_cone n; have h1 := filled_faces_wall n; have h2 := filled_faces_ray n
  simp only [glue, filledCount, filter_inW0]
  linear_combination (k : ℤ) * h0 - 9 * k * h1 + 3 * (k + 2) * h2

/-- **Theorem 5**, Euler characteristic 1 (refined complex, as in Theorem 4(d); the centre O counted once). -/
theorem filled_euler (k n : ℕ) :
    (glue k (filledCount dRV.cU n) - 1) - glue k (filledCount dRE.cU n)
      + glue k (filledCount dRF.cU n) - glue k (filledCount dP.cU n) = 1 := by
  have a0 := filled_rcorners_cone n; have a1 := filled_rcorners_wall n; have a2 := filled_rcorners_ray n
  have b0 := filled_redges_cone n; have b1 := filled_redges_wall n; have b2 := filled_redges_ray n
  have c0 := filled_rfaces_cone n; have c1 := filled_rfaces_wall n; have c2 := filled_rfaces_ray n
  have d0 := filled_pieces_cone n; have d1 := filled_pieces_wall n; have d2 := filled_pieces_ray n
  simp only [glue, filledCount, filter_inW0]
  have : (6 : ℤ) * ((2 * k * ((filledCells dRV.cU n).card : ℤ) - 3 * k * ((filledCells dRV.cU n).filter (inW 1)).card
      + (k + 2) * ((filledCells dRV.cU n).filter (inW 2)).card - 1)
      - (2 * k * ((filledCells dRE.cU n).card : ℤ) - 3 * k * ((filledCells dRE.cU n).filter (inW 1)).card
      + (k + 2) * ((filledCells dRE.cU n).filter (inW 2)).card)
      + (2 * k * ((filledCells dRF.cU n).card : ℤ) - 3 * k * ((filledCells dRF.cU n).filter (inW 1)).card
      + (k + 2) * ((filledCells dRF.cU n).filter (inW 2)).card)
      - (2 * k * ((filledCells dP.cU n).card : ℤ) - 3 * k * ((filledCells dP.cU n).filter (inW 1)).card
      + (k + 2) * ((filledCells dP.cU n).filter (inW 2)).card)) = 6 := by
    linear_combination 2 * (k : ℤ) * a0 - 9 * k * a1 + 6 * (k + 2) * a2
      - (6 * k * b0 - 18 * k * b1 + 6 * (k + 2) * b2)
      + (2 * k * c0 - 9 * k * c1 + 6 * (k + 2) * c2) - (2 * k * d0 - 18 * k * d1 + 6 * (k + 2) * d2)
  linarith

/-- The solids: k = N/2 for the tetrahedron, cube, octahedron, icosahedron and dodecahedron. -/
example : shellCount dV.cU 0 0 = 10 ∧ glue 2 (shellCount dE.cU 1) = 154 ∧ glue 2 (shellCount dF.cU 1) = 94 := by
  refine ⟨?_, by rw [shell_edges]; norm_num, by rw [shell_faces]; norm_num⟩
  have := shell_corners_cone 0; simp only [shellCount, filter_inW0]; push_cast at this; linarith


/-! ### The terms of the paper's tables (Table 2 and the first terms after Theorem 5), from the theorems above -/

theorem table2_dodecahedron :
    (List.range 6).map (fun n => (glue 30 (shellCount dV.cU n) - (if n = 0 then 1 else 0), glue 30 (shellCount dE.cU n),
      glue 30 (shellCount dF.cU n))) = [(213,482,330),(934,2282,1410),(2194,5522,3330),(3994,10202,6090),(6334,16322,9690),(9214,23882,14130)] := by
  simp only [shell_corners, shell_edges, shell_faces]; decide

theorem table5_dodecahedron :
    (List.range 5).map (fun n => (glue 30 (filledCount dV.cU n) - 1, glue 30 (filledCount dE.cU n),
      glue 30 (filledCount dF.cU n))) = [(213,482,330),(935,2494,1680),(2407,6936,4830),(4869,14708,10560),(8561,26710,19650)] := by
  have v := filled_corners 30; have e := filled_edges 30; have f := filled_faces 30
  have v0 := v 0; have v1 := v 1; have v2 := v 2; have v3 := v 3; have v4 := v 4
  have e0 := e 0; have e1 := e 1; have e2 := e 2; have e3 := e 3; have e4 := e 4
  have f0 := f 0; have f1 := f 1; have f2 := f 2; have f3 := f 3; have f4 := f 4
  push_cast at v0 v1 v2 v3 v4 e0 e1 e2 e3 e4 f0 f1 f2 f3 f4
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append, List.map_cons, List.map_nil,
    List.cons.injEq, Prod.mk.injEq, and_true]
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩ <;> linarith

theorem table2_icosahedron :
    (List.range 6).map (fun n => (glue 10 (shellCount dV.cU n) - (if n = 0 then 1 else 0), glue 10 (shellCount dE.cU n),
      glue 10 (shellCount dF.cU n))) = [(73,162,110),(314,762,470),(734,1842,1110),(1334,3402,2030),(2114,5442,3230),(3074,7962,4710)] := by
  simp only [shell_corners, shell_edges, shell_faces]; decide

theorem table5_icosahedron :
    (List.range 5).map (fun n => (glue 10 (filledCount dV.cU n) - 1, glue 10 (filledCount dE.cU n),
      glue 10 (filledCount dF.cU n))) = [(73,162,110),(315,834,560),(807,2316,1610),(1629,4908,3520),(2861,8910,6550)] := by
  have v := filled_corners 10; have e := filled_edges 10; have f := filled_faces 10
  have v0 := v 0; have v1 := v 1; have v2 := v 2; have v3 := v 3; have v4 := v 4
  have e0 := e 0; have e1 := e 1; have e2 := e 2; have e3 := e 3; have e4 := e 4
  have f0 := f 0; have f1 := f 1; have f2 := f 2; have f3 := f 3; have f4 := f 4
  push_cast at v0 v1 v2 v3 v4 e0 e1 e2 e3 e4 f0 f1 f2 f3 f4
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append, List.map_cons, List.map_nil,
    List.cons.injEq, Prod.mk.injEq, and_true]
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩ <;> linarith

theorem table2_cube :
    (List.range 6).map (fun n => (glue 12 (shellCount dV.cU n) - (if n = 0 then 1 else 0), glue 12 (shellCount dE.cU n),
      glue 12 (shellCount dF.cU n))) = [(87,194,132),(376,914,564),(880,2210,1332),(1600,4082,2436),(2536,6530,3876),(3688,9554,5652)] := by
  simp only [shell_corners, shell_edges, shell_faces]; decide

theorem table5_cube :
    (List.range 5).map (fun n => (glue 12 (filledCount dV.cU n) - 1, glue 12 (filledCount dE.cU n),
      glue 12 (filledCount dF.cU n))) = [(87,194,132),(377,1000,672),(967,2778,1932),(1953,5888,4224),(3431,10690,7860)] := by
  have v := filled_corners 12; have e := filled_edges 12; have f := filled_faces 12
  have v0 := v 0; have v1 := v 1; have v2 := v 2; have v3 := v 3; have v4 := v 4
  have e0 := e 0; have e1 := e 1; have e2 := e 2; have e3 := e 3; have e4 := e 4
  have f0 := f 0; have f1 := f 1; have f2 := f 2; have f3 := f 3; have f4 := f 4
  push_cast at v0 v1 v2 v3 v4 e0 e1 e2 e3 e4 f0 f1 f2 f3 f4
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append, List.map_cons, List.map_nil,
    List.cons.injEq, Prod.mk.injEq, and_true]
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩ <;> linarith

theorem table2_tetrahedron :
    (List.range 6).map (fun n => (glue 2 (shellCount dV.cU n) - (if n = 0 then 1 else 0), glue 2 (shellCount dE.cU n),
      glue 2 (shellCount dF.cU n))) = [(17,34,22),(66,154,94),(150,370,222),(270,682,406),(426,1090,646),(618,1594,942)] := by
  simp only [shell_corners, shell_edges, shell_faces]; decide

theorem table5_tetrahedron :
    (List.range 5).map (fun n => (glue 2 (filledCount dV.cU n) - 1, glue 2 (filledCount dE.cU n),
      glue 2 (filledCount dF.cU n))) = [(17,34,22),(67,170,112),(167,468,322),(333,988,704),(581,1790,1310)] := by
  have v := filled_corners 2; have e := filled_edges 2; have f := filled_faces 2
  have v0 := v 0; have v1 := v 1; have v2 := v 2; have v3 := v 3; have v4 := v 4
  have e0 := e 0; have e1 := e 1; have e2 := e 2; have e3 := e 3; have e4 := e 4
  have f0 := f 0; have f1 := f 1; have f2 := f 2; have f3 := f 3; have f4 := f 4
  push_cast at v0 v1 v2 v3 v4 e0 e1 e2 e3 e4 f0 f1 f2 f3 f4
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append, List.map_cons, List.map_nil,
    List.cons.injEq, Prod.mk.injEq, and_true]
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩ <;> linarith

theorem table2_octahedron :
    (List.range 6).map (fun n => (glue 4 (shellCount dV.cU n) - (if n = 0 then 1 else 0), glue 4 (shellCount dE.cU n),
      glue 4 (shellCount dF.cU n))) = [(31,66,44),(128,306,188),(296,738,444),(536,1362,812),(848,2178,1292),(1232,3186,1884)] := by
  simp only [shell_corners, shell_edges, shell_faces]; decide

theorem table5_octahedron :
    (List.range 5).map (fun n => (glue 4 (filledCount dV.cU n) - 1, glue 4 (filledCount dE.cU n),
      glue 4 (filledCount dF.cU n))) = [(31,66,44),(129,336,224),(327,930,644),(657,1968,1408),(1151,3570,2620)] := by
  have v := filled_corners 4; have e := filled_edges 4; have f := filled_faces 4
  have v0 := v 0; have v1 := v 1; have v2 := v 2; have v3 := v 3; have v4 := v 4
  have e0 := e 0; have e1 := e 1; have e2 := e 2; have e3 := e 3; have e4 := e 4
  have f0 := f 0; have f1 := f 1; have f2 := f 2; have f3 := f 3; have f4 := f 4
  push_cast at v0 v1 v2 v3 v4 e0 e1 e2 e3 e4 f0 f1 f2 f3 f4
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append, List.map_cons, List.map_nil,
    List.cons.injEq, Prod.mk.injEq, and_true]
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩ <;> linarith

/-! ### Direct checks in one cone, computed from the pieces without the block count -/

example : (shellCells edges0 1).card = 57 ∧ (shellCells faces0 1).card = 28 ∧ (shellCells corners0 1).card = 31 := by
  decide +kernel

example : (filledCells edges0 1).card = 66 ∧ (filledCells faces0 1).card = 34 := by
  decide +kernel

end HeptaCells

#print axioms HeptaCells.shell_corners
#print axioms HeptaCells.shell_faces
#print axioms HeptaCells.shell_faces_in_cone
#print axioms HeptaCells.shell_rfaces_in_cone
#print axioms HeptaCells.shell_edges
#print axioms HeptaCells.shell_euler
#print axioms HeptaCells.shell_literal_alternating
#print axioms HeptaCells.filled_pieces
#print axioms HeptaCells.filled_corners
#print axioms HeptaCells.filled_edges
#print axioms HeptaCells.filled_faces
#print axioms HeptaCells.filled_euler
#print axioms HeptaCells.table2_tetrahedron
#print axioms HeptaCells.table5_dodecahedron
