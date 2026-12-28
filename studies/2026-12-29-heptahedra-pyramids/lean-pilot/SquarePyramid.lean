/-
The square pyramid of DICTO's heptahedra: solids, corners and copper sites, for every number of layers.
29 Dec 2026. The same sets as PROOFS.md, Section 4, in a whole-number frame.

Frame. As in TriPyramid.lean (3X = t1 T1 + t2 T2 + t3 T3 in a cone, a piece at position p with corners 2p + o or
2p + (2,2,2) - o), with the first coordinate reversed and moved by 2, so that all entries are natural numbers: the moved
piece (U) at (i, b, c) has the corners (2i + 2 - o1, 2b + o2, 2c + o3), the turned piece (D) the corners
(2i + o1, 2b + 2 - o2, 2c + 2 - o3), o = 0, 2e_x, 2e_x + e_k. Positions of the pyramid with n = m + 1 layers:
(i, b, c) with i ≤ b + c ≤ m (layer b + c, a square of (b + c + 1)² positions); U and D at every position.
scripts/lean_frame_checks.py checks that the brief's solids, in this frame, are exactly the lists below.

Main results: solids_formula, corners_formula, sites_formula.  With Claude (Anthropic).
-/
import Mathlib
open Finset

namespace HeptaSq

abbrev P3 := ℕ × ℕ × ℕ

/-! ### The body -/

/-- positions: i ≤ b + c ≤ m -/
def W (m : ℕ) : Finset P3 :=
  ((range (m + 1)) ×ˢ (range (m + 1)) ×ˢ (range (m + 1))).filter (fun p => p.1 ≤ p.2.1 + p.2.2 ∧ p.2.1 + p.2.2 ≤ m)

/-- the ten corners of the moved piece (U) at p -/
def cornersU (p : P3) : Finset P3 :=
  {(2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2),
   (2 * p.1, 2 * p.2.1, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 2),
   (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2), (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2 + 2)}

/-- the ten corners of the turned piece (D) at p -/
def cornersD (p : P3) : Finset P3 :=
  {(2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 2),
   (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2),
   (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2)}

/-- the three long-edge copper sites of the moved piece at p -/
def longU (p : P3) : Finset P3 :=
  {(2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 1)}

/-- the three long-edge copper sites of the turned piece at p -/
def longD (p : P3) : Finset P3 :=
  {(2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2 + 2),
   (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 1)}

/-- all corners of the pyramid with m + 1 layers -/
def sqCorners (m : ℕ) : Finset P3 := (W m).biUnion cornersU ∪ (W m).biUnion cornersD

/-- all copper sites of the pyramid with m + 1 layers -/
def sqSites (m : ℕ) : Finset P3 := sqCorners m ∪ ((W m).biUnion longU ∪ (W m).biUnion longD)

/-! ### Counting tools -/

theorem card_union_disj {α : Type*} [DecidableEq α] {s t : Finset α} (h : ∀ a, a ∈ s → a ∉ t) :
    (s ∪ t).card = s.card + t.card :=
  Finset.card_union_of_disjoint (Finset.disjoint_left.mpr h)

/-- choose the disjunct (a triple of equations) that holds -/
syntax "pick" : tactic
macro_rules
  | `(tactic| pick) => `(tactic| first
      | (refine ⟨?_, ?_, ?_⟩ <;> omega)
      | (refine Or.inl ⟨?_, ?_, ?_⟩ <;> omega)
      | (refine Or.inr ?_; pick))

/-- a piece at the position (a, b, c): try the moved piece, then the turned one -/
macro "wit" a:term:max b:term:max c:term:max : tactic =>
  `(tactic| first
      | (left; exact ⟨$a, $b, $c, by omega, by pick⟩)
      | (right; exact ⟨$a, $b, $c, by omega, by pick⟩))

/-- the class of a long-edge site: first, second or third entry odd -/
macro "cls" : tactic =>
  `(tactic| first
      | (right; left; omega)
      | (right; right; left; omega)
      | (right; right; right; omega))

theorem mem_W {m : ℕ} {p : P3} : p ∈ W m ↔ p.1 ≤ p.2.1 + p.2.2 ∧ p.2.1 + p.2.2 ≤ m := by
  simp only [W, mem_filter, mem_product, mem_range]; omega

/-- the slab b + c ≤ k, a < b + c + d -/
def Gs (k d : ℕ) : Finset P3 :=
  ((range (k + d + 1)) ×ˢ (range (k + 1)) ×ˢ (range (k + 1))).filter
    (fun p => p.2.1 + p.2.2 ≤ k ∧ p.1 < p.2.1 + p.2.2 + d)

theorem mem_Gs {k d a b c : ℕ} : (a, b, c) ∈ Gs k d ↔ b + c ≤ k ∧ a < b + c + d := by
  simp only [Gs, mem_filter, mem_product, mem_range]; omega

/-- a piece of one level: b + c = t, I0 ≤ a < I0 + N, y0 ≤ b < y0 + ny -/
def Lv (t y0 ny I0 N : ℕ) : Finset P3 :=
  ((range (I0 + N)) ×ˢ (range (y0 + ny)) ×ˢ (range (t + 1))).filter
    (fun p => I0 ≤ p.1 ∧ y0 ≤ p.2.1 ∧ p.2.1 + p.2.2 = t)

theorem mem_Lv {t y0 ny I0 N a b c : ℕ} :
    (a, b, c) ∈ Lv t y0 ny I0 N ↔ I0 ≤ a ∧ a < I0 + N ∧ y0 ≤ b ∧ b < y0 + ny ∧ b + c = t := by
  simp only [Lv, mem_filter, mem_product, mem_range]; omega

theorem card_Lv {t y0 ny I0 N : ℕ} (h : y0 + ny ≤ t + 1) : (Lv t y0 ny I0 N).card = ny * N := by
  have e : Lv t y0 ny I0 N = ((range ny) ×ˢ (range N)).image (fun q => (I0 + q.2, y0 + q.1, t - y0 - q.1)) := by
    ext ⟨a, b, c⟩
    simp only [mem_Lv, mem_image, mem_product, mem_range, Prod.mk.injEq, Prod.exists]
    constructor
    · intro h'; exact ⟨b - y0, a - I0, ⟨by omega, by omega⟩, by omega, by omega, by omega⟩
    · rintro ⟨y, i, ⟨hy, hi⟩, rfl, rfl, rfl⟩; omega
  rw [e, card_image_of_injective, card_product, card_range, card_range]
  rintro ⟨y, i⟩ ⟨y', i'⟩ h'; simp only [Prod.mk.injEq] at h' ⊢; omega

theorem Gs_succ (k d : ℕ) : Gs (k + 1) d = Gs k d ∪ Lv (k + 1) 0 (k + 2) 0 (k + 1 + d) := by
  ext ⟨a, b, c⟩; simp only [mem_union, mem_Gs, mem_Lv]; omega

theorem card_Gs (k d : ℕ) :
    6 * (Gs k d).card + 3 * (k + 1) * (k + 2) = (k + 1) * (k + 2) * (2 * k + 3) + 3 * d * (k + 1) * (k + 2) := by
  induction k with
  | zero =>
    have e : Gs 0 d = Lv 0 0 1 0 d := by
      ext ⟨a, b, c⟩; simp only [mem_Gs, mem_Lv]; omega
    rw [e, card_Lv (by omega)]; ring
  | succ k ih =>
    rw [Gs_succ, card_union_disj, card_Lv (by omega)]
    · nlinarith [ih]
    · rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega

/-! ### Parity classes -/

def dbl (p : P3) : P3 := (2 * p.1, 2 * p.2.1, 2 * p.2.2)
def odd1 (p : P3) : P3 := (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2)
def odd2 (p : P3) : P3 := (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2)
def odd3 (p : P3) : P3 := (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 1)
def sw (p : P3) : P3 := (p.1, p.2.2, p.2.1)

theorem dbl_inj : Function.Injective dbl := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [dbl, Prod.mk.injEq] at h ⊢; omega
theorem odd1_inj : Function.Injective odd1 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [odd1, Prod.mk.injEq] at h ⊢; omega
theorem odd2_inj : Function.Injective odd2 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [odd2, Prod.mk.injEq] at h ⊢; omega
theorem odd3_inj : Function.Injective odd3 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [odd3, Prod.mk.injEq] at h ⊢; omega
theorem sw_inj : Function.Injective sw := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [sw, Prod.mk.injEq] at h ⊢; omega

theorem mem_dbl {R : Finset P3} {x y z : ℕ} :
    (x, y, z) ∈ R.image dbl ↔ x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ (x / 2, y / 2, z / 2) ∈ R := by
  simp only [mem_image, dbl, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩
    have e1 : 2 * a / 2 = a := by omega
    have e2 : 2 * b / 2 = b := by omega
    have e3 : 2 * c / 2 = c := by omega
    rw [e1, e2, e3]; exact ⟨by omega, by omega, by omega, h⟩
  · rintro ⟨hx, hy, hz, h⟩; exact ⟨x / 2, y / 2, z / 2, h, by omega, by omega, by omega⟩

theorem mem_odd1 {R : Finset P3} {x y z : ℕ} :
    (x, y, z) ∈ R.image odd1 ↔ x % 2 = 1 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ (x / 2, y / 2, z / 2) ∈ R := by
  simp only [mem_image, odd1, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩
    have e1 : (2 * a + 1) / 2 = a := by omega
    have e2 : 2 * b / 2 = b := by omega
    have e3 : 2 * c / 2 = c := by omega
    rw [e1, e2, e3]; exact ⟨by omega, by omega, by omega, h⟩
  · rintro ⟨hx, hy, hz, h⟩; exact ⟨x / 2, y / 2, z / 2, h, by omega, by omega, by omega⟩

theorem mem_odd2 {R : Finset P3} {x y z : ℕ} :
    (x, y, z) ∈ R.image odd2 ↔ x % 2 = 0 ∧ y % 2 = 1 ∧ z % 2 = 0 ∧ (x / 2, y / 2, z / 2) ∈ R := by
  simp only [mem_image, odd2, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩
    have e1 : 2 * a / 2 = a := by omega
    have e2 : (2 * b + 1) / 2 = b := by omega
    have e3 : 2 * c / 2 = c := by omega
    rw [e1, e2, e3]; exact ⟨by omega, by omega, by omega, h⟩
  · rintro ⟨hx, hy, hz, h⟩; exact ⟨x / 2, y / 2, z / 2, h, by omega, by omega, by omega⟩

theorem mem_odd3 {R : Finset P3} {x y z : ℕ} :
    (x, y, z) ∈ R.image odd3 ↔ x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 1 ∧ (x / 2, y / 2, z / 2) ∈ R := by
  simp only [mem_image, odd3, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩
    have e1 : 2 * a / 2 = a := by omega
    have e2 : 2 * b / 2 = b := by omega
    have e3 : (2 * c + 1) / 2 = c := by omega
    rw [e1, e2, e3]; exact ⟨by omega, by omega, by omega, h⟩
  · rintro ⟨hx, hy, hz, h⟩; exact ⟨x / 2, y / 2, z / 2, h, by omega, by omega, by omega⟩

theorem mem_sw {R : Finset P3} {a b c : ℕ} : (a, b, c) ∈ R.image sw ↔ (a, c, b) ∈ R := by
  simp only [mem_image, sw, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a', b', c', h, rfl, rfl, rfl⟩; exact h
  · intro h; exact ⟨a, c, b, h, rfl, rfl, rfl⟩

/-! ### The regions (halved coordinates) -/

/-- tips and cut corners -/
def Ereg (m : ℕ) : Finset P3 := Gs m 2 ∪ Lv (m + 1) 0 (m + 2) 0 (m + 2) ∪ Lv (m + 2) 1 (m + 1) 0 (m + 2)
/-- hexagon corners, first entry odd -/
def H1 (m : ℕ) : Finset P3 := Gs (m + 1) 0
/-- hexagon corners, second entry odd; third entry odd: the same with the last two entries exchanged -/
def H2 (m : ℕ) : Finset P3 := Gs m 1 ∪ Lv (m + 1) 0 (m + 1) 1 (m + 1)
def H3 (m : ℕ) : Finset P3 := (H2 m).image sw
/-- hexagon corners and long-edge sites, by odd entry -/
def S1 (m : ℕ) : Finset P3 := Gs m 1 ∪ Lv (m + 1) 0 (m + 2) 0 (m + 1) ∪ Lv (m + 2) 1 (m + 1) 0 (m + 1)
def S2 (m : ℕ) : Finset P3 := Gs m 2 ∪ Lv (m + 1) 0 (m + 1) 0 (m + 2)
def S3 (m : ℕ) : Finset P3 := (S2 m).image sw

theorem mem_Ereg {m a b c : ℕ} : (a, b, c) ∈ Ereg m ↔
    (b + c ≤ m ∧ a ≤ b + c + 1) ∨ (b + c = m + 1 ∧ a ≤ m + 1) ∨ (b + c = m + 2 ∧ 1 ≤ b ∧ 1 ≤ c ∧ a ≤ m + 1) := by
  simp only [Ereg, mem_union, mem_Gs, mem_Lv]; omega
theorem mem_H1 {m a b c : ℕ} : (a, b, c) ∈ H1 m ↔ b + c ≤ m + 1 ∧ a < b + c := by
  simp only [H1, mem_Gs]; omega
theorem mem_H2 {m a b c : ℕ} : (a, b, c) ∈ H2 m ↔
    (b + c ≤ m ∧ a ≤ b + c) ∨ (b + c = m + 1 ∧ 1 ≤ c ∧ 1 ≤ a ∧ a ≤ m + 1) := by
  simp only [H2, mem_union, mem_Gs, mem_Lv]; omega
theorem mem_H3 {m a b c : ℕ} : (a, b, c) ∈ H3 m ↔
    (c + b ≤ m ∧ a ≤ c + b) ∨ (c + b = m + 1 ∧ 1 ≤ b ∧ 1 ≤ a ∧ a ≤ m + 1) := by
  rw [H3, mem_sw, mem_H2]
theorem mem_S1 {m a b c : ℕ} : (a, b, c) ∈ S1 m ↔
    (b + c ≤ m ∧ a ≤ b + c) ∨ (b + c = m + 1 ∧ a ≤ m) ∨ (b + c = m + 2 ∧ 1 ≤ b ∧ 1 ≤ c ∧ a ≤ m) := by
  simp only [S1, mem_union, mem_Gs, mem_Lv]; omega
theorem mem_S2 {m a b c : ℕ} : (a, b, c) ∈ S2 m ↔
    (b + c ≤ m ∧ a ≤ b + c + 1) ∨ (b + c = m + 1 ∧ 1 ≤ c ∧ a ≤ m + 1) := by
  simp only [S2, mem_union, mem_Gs, mem_Lv]; omega
theorem mem_S3 {m a b c : ℕ} : (a, b, c) ∈ S3 m ↔
    (c + b ≤ m ∧ a ≤ c + b + 1) ∨ (c + b = m + 1 ∧ 1 ≤ b ∧ a ≤ m + 1) := by
  rw [S3, mem_sw, mem_S2]

/-! ### The corner set and the site set -/

theorem mem_sqCorners {m x y z : ℕ} : (x, y, z) ∈ sqCorners m ↔
    (x, y, z) ∈ (Ereg m).image dbl ∨ (x, y, z) ∈ (H1 m).image odd1 ∨ (x, y, z) ∈ (H2 m).image odd2 ∨
      (x, y, z) ∈ (H3 m).image odd3 := by
  rw [mem_dbl, mem_odd1, mem_odd2, mem_odd3, mem_Ereg, mem_H1, mem_H2, mem_H3]
  simp only [sqCorners, cornersU, cornersD, mem_union, mem_biUnion, mem_W, mem_insert, mem_singleton, Prod.mk.injEq,
    Prod.exists]
  constructor
  · rintro (⟨a, b, c, h, hh⟩ | ⟨a, b, c, h, hh⟩) <;>
      rcases hh with h' | h' | h' | h' | h' | h' | h' | h' | h' | h' <;>
      (obtain ⟨rfl, rfl, rfl⟩ := h'; omega)
  · rintro (⟨hx, hy, hz, h | h | h⟩ | ⟨hx, hy, hz, h⟩ | ⟨hx, hy, hz, h | h⟩ | ⟨hx, hy, hz, h | h⟩)
    · by_cases h0 : x / 2 ≤ y / 2 + z / 2
      · wit (x / 2) (y / 2) (z / 2)
      · wit (x / 2 - 1) (y / 2) (z / 2)
    · by_cases hy1 : 1 ≤ y / 2
      · by_cases hx1 : 1 ≤ x / 2
        · wit (x / 2 - 1) (y / 2 - 1) (z / 2)
        · wit (x / 2) (y / 2 - 1) (z / 2)
      · by_cases hx1 : 1 ≤ x / 2
        · wit (x / 2 - 1) (y / 2) (z / 2 - 1)
        · wit (x / 2) (y / 2) (z / 2 - 1)
    · by_cases hx1 : 1 ≤ x / 2
      · wit (x / 2 - 1) (y / 2 - 1) (z / 2 - 1)
      · wit (x / 2) (y / 2 - 1) (z / 2 - 1)
    · by_cases hy1 : 1 ≤ y / 2
      · wit (x / 2) (y / 2 - 1) (z / 2)
      · wit (x / 2) (y / 2) (z / 2 - 1)
    · wit (x / 2) (y / 2) (z / 2)
    · wit (x / 2 - 1) (y / 2) (z / 2 - 1)
    · wit (x / 2) (y / 2) (z / 2)
    · wit (x / 2 - 1) (y / 2 - 1) (z / 2)

set_option maxHeartbeats 1000000 in
theorem mem_sqSites {m x y z : ℕ} : (x, y, z) ∈ sqSites m ↔
    (x, y, z) ∈ (Ereg m).image dbl ∨ (x, y, z) ∈ (S1 m).image odd1 ∨ (x, y, z) ∈ (S2 m).image odd2 ∨
      (x, y, z) ∈ (S3 m).image odd3 := by
  rw [sqSites, mem_union, mem_sqCorners, mem_dbl, mem_odd1, mem_odd2, mem_odd3, mem_odd1, mem_odd2, mem_odd3,
    mem_Ereg, mem_H1, mem_H2, mem_H3, mem_S1, mem_S2, mem_S3]
  simp only [longU, longD, mem_union, mem_biUnion, mem_W, mem_insert, mem_singleton, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ((h | h | h | h) | ⟨a, b, c, h, hh⟩ | ⟨a, b, c, h, hh⟩)
    · left; exact h
    · right; left; omega
    · right; right; left; omega
    · right; right; right; omega
    · rcases hh with h' | h' | h' <;> (obtain ⟨rfl, rfl, rfl⟩ := h'; cls)
    · rcases hh with h' | h' | h' <;> (obtain ⟨rfl, rfl, rfl⟩ := h'; cls)
  · rintro (h | ⟨hx, hy, hz, h⟩ | ⟨hx, hy, hz, h⟩ | ⟨hx, hy, hz, h⟩)
    · left; left; exact h
    · by_cases h0 : y / 2 + z / 2 ≤ m + 1 ∧ x / 2 < y / 2 + z / 2
      · left; right; left; exact ⟨hx, hy, hz, h0⟩
      · right
        by_cases h1 : y / 2 + z / 2 ≤ m
        · wit (x / 2) (y / 2) (z / 2)
        · wit (x / 2) (y / 2 - 1) (z / 2 - 1)
    · by_cases h0 : (y / 2 + z / 2 ≤ m ∧ x / 2 ≤ y / 2 + z / 2) ∨
          (y / 2 + z / 2 = m + 1 ∧ 1 ≤ z / 2 ∧ 1 ≤ x / 2 ∧ x / 2 ≤ m + 1)
      · left; right; right; left; exact ⟨hx, hy, hz, h0⟩
      · right
        by_cases h1 : y / 2 + z / 2 ≤ m
        · wit (x / 2 - 1) (y / 2) (z / 2)
        · wit (x / 2) (y / 2) (z / 2 - 1)
    · by_cases h0 : (z / 2 + y / 2 ≤ m ∧ x / 2 ≤ z / 2 + y / 2) ∨
          (z / 2 + y / 2 = m + 1 ∧ 1 ≤ y / 2 ∧ 1 ≤ x / 2 ∧ x / 2 ≤ m + 1)
      · left; right; right; right; exact ⟨hx, hy, hz, h0⟩
      · right
        by_cases h1 : y / 2 + z / 2 ≤ m
        · wit (x / 2 - 1) (y / 2) (z / 2)
        · wit (x / 2) (y / 2 - 1) (z / 2)

theorem sqCorners_eq (m : ℕ) :
    sqCorners m = (Ereg m).image dbl ∪ (H1 m).image odd1 ∪ (H2 m).image odd2 ∪ (H3 m).image odd3 := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_sqCorners, or_assoc]

theorem sqSites_eq (m : ℕ) :
    sqSites m = (Ereg m).image dbl ∪ (S1 m).image odd1 ∪ (S2 m).image odd2 ∪ (S3 m).image odd3 := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_sqSites, or_assoc]

/-! ### Cardinalities -/

theorem card_Ereg (m : ℕ) : (Ereg m).card = (Gs m 2).card + (m + 2) * (m + 2) + (m + 1) * (m + 2) := by
  rw [Ereg, card_union_disj, card_union_disj, card_Lv (by omega), card_Lv (by omega)]
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_union, mem_Gs, mem_Lv] at h1; rw [mem_Lv] at h2; omega

theorem card_H2 (m : ℕ) : (H2 m).card = (Gs m 1).card + (m + 1) * (m + 1) := by
  rw [H2, card_union_disj, card_Lv (by omega)]
  rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega

theorem card_S1 (m : ℕ) : (S1 m).card = (Gs m 1).card + (m + 2) * (m + 1) + (m + 1) * (m + 1) := by
  rw [S1, card_union_disj, card_union_disj, card_Lv (by omega), card_Lv (by omega)]
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_union, mem_Gs, mem_Lv] at h1; rw [mem_Lv] at h2; omega

theorem card_S2 (m : ℕ) : (S2 m).card = (Gs m 2).card + (m + 1) * (m + 2) := by
  rw [S2, card_union_disj, card_Lv (by omega)]
  rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega

theorem card_four {A B C D : Finset P3} :
    (A.image dbl ∪ B.image odd1 ∪ C.image odd2 ∪ D.image odd3).card = A.card + B.card + C.card + D.card := by
  rw [card_union_disj, card_union_disj, card_union_disj, card_image_of_injective _ dbl_inj,
    card_image_of_injective _ odd1_inj, card_image_of_injective _ odd2_inj, card_image_of_injective _ odd3_inj]
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_dbl] at h1; rw [mem_odd1] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_dbl, mem_odd1] at h1; rw [mem_odd2] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_dbl, mem_odd1, mem_odd2] at h1; rw [mem_odd3] at h2; omega

/-! ### The three formulas (n = m + 1 layers) -/

/-- Solids: a moved and a turned piece at every position; twice the square pyramidal number P(m + 1). -/
theorem solids_formula (m : ℕ) : 3 * ((W m).card + (W m).card) = (m + 1) * (m + 2) * (2 * (m + 1) + 1) := by
  have e : W m = Gs m 1 := by
    ext ⟨a, b, c⟩; simp only [mem_W, mem_Gs]; omega
  rw [e]; nlinarith [card_Gs m 1]

/-- Corners of the square pyramid with n = m + 1 layers: (4n³ + 21n² + 14n + 3)/3. -/
theorem corners_formula (m : ℕ) :
    3 * (sqCorners m).card = 4 * (m + 1) ^ 3 + 21 * (m + 1) ^ 2 + 14 * (m + 1) + 3 := by
  rw [sqCorners_eq, card_four, card_Ereg, H1, card_H2, H3, card_image_of_injective _ sw_inj, card_H2]
  nlinarith [card_Gs m 2, card_Gs (m + 1) 0, card_Gs m 1]

/-- Copper sites of the square pyramid with n = m + 1 layers: (8n³ + 57n² + 49n + 6)/6. -/
theorem sites_formula (m : ℕ) :
    6 * (sqSites m).card = 8 * (m + 1) ^ 3 + 57 * (m + 1) ^ 2 + 49 * (m + 1) + 6 := by
  rw [sqSites_eq, card_four, card_Ereg, card_S1, card_S2, S3, card_image_of_injective _ sw_inj, card_S2]
  nlinarith [card_Gs m 2, card_Gs m 1]

end HeptaSq

#print axioms HeptaSq.solids_formula
#print axioms HeptaSq.corners_formula
#print axioms HeptaSq.sites_formula
