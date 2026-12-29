/-
The triangular pyramid of DICTO's heptahedra: solids, corners and copper sites, for every number of layers.
29 Dec 2026. Proofs as in PROOFS.md, Section 3 (the same sets, written in the frame of paper #126's cone).

Frame. In the cone (O; T1, T2, T3) a point X is the triple t with 3X = t1 T1 + t2 T2 + t3 T3 (as in #126's whole-shell
scripts). The moved piece at position p = (a, b, c) has the ten corners 2p + o, o = 0, 2e_x, 2e_x + e_k (k ≠ x); the turned
piece at p has the corners 2p + (2,2,2) - o. The three copper sites on the long edges are the midpoints between the tip and
the three nearest corners: 2p + e_x (moved), 2p + (2,2,2) - e_x (turned). In the brief's words the moved piece is U and the
turned piece is D. The pyramid with n = m + 1 layers: a moved piece at every p with a + b + c ≤ m, a turned piece at every
p with a + b + c ≤ m - 1 (none in the bottom layer). Shared points count once: the sets below are Finsets.

Main results: solids_formula, corners_formula, sites_formula.  With Claude (Anthropic).
-/
import Mathlib
open Finset

namespace HeptaPyr

abbrev P3 := ℕ × ℕ × ℕ

/-! ### The body -/

/-- positions (a, b, c) with a + b + c ≤ k -/
def simplex (k : ℕ) : Finset P3 :=
  ((range (k + 1)) ×ˢ (range (k + 1)) ×ˢ (range (k + 1))).filter (fun p => p.1 + p.2.1 + p.2.2 ≤ k)

/-- positions of the turned pieces: a + b + c ≤ m - 1, written without subtraction -/
def lower (m : ℕ) : Finset P3 := (simplex m).filter (fun p => p.1 + p.2.1 + p.2.2 + 1 ≤ m)

/-- the ten corners of the moved piece (U) at p -/
def cornersU (p : P3) : Finset P3 :=
  {(2 * p.1, 2 * p.2.1, 2 * p.2.2),
   (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 2),
   (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2 + 2)}

/-- the ten corners of the turned piece (D) at p: (2,2,2) minus the offsets -/
def cornersD (p : P3) : Finset P3 :=
  {(2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2 + 2),
   (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2),
   (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2)}

/-- the three long-edge copper sites of the moved piece at p -/
def longU (p : P3) : Finset P3 :=
  {(2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2), (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2), (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 1)}

/-- the three long-edge copper sites of the turned piece at p -/
def longD (p : P3) : Finset P3 :=
  {(2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2 + 2),
   (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2 + 1)}

/-- all corners of the pyramid with m + 1 layers -/
def pyrCorners (m : ℕ) : Finset P3 := (simplex m).biUnion cornersU ∪ (lower m).biUnion cornersD

/-- all copper sites of the pyramid with m + 1 layers -/
def pyrSites (m : ℕ) : Finset P3 :=
  pyrCorners m ∪ ((simplex m).biUnion longU ∪ (lower m).biUnion longD)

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

theorem mem_simplex {k : ℕ} {p : P3} : p ∈ simplex k ↔ p.1 + p.2.1 + p.2.2 ≤ k := by
  simp only [simplex, mem_filter, mem_product, mem_range]; omega

/-- pairs (a, b) with a + b ≤ k -/
def tri (k : ℕ) : Finset (ℕ × ℕ) := ((range (k + 1)) ×ˢ (range (k + 1))).filter (fun p => p.1 + p.2 ≤ k)

theorem mem_tri {k : ℕ} {p : ℕ × ℕ} : p ∈ tri k ↔ p.1 + p.2 ≤ k := by
  simp only [tri, mem_filter, mem_product, mem_range]; omega

theorem tri_succ (k : ℕ) :
    tri (k + 1) = (tri k).image (fun p => (p.1, p.2 + 1)) ∪ (range (k + 2)).image (fun a => (a, 0)) := by
  ext ⟨a, b⟩
  simp only [mem_tri, mem_union, mem_image, mem_range, Prod.mk.injEq, Prod.exists]
  constructor
  · intro h
    rcases Nat.eq_zero_or_pos b with hb | hb
    · right; exact ⟨a, by omega, rfl, hb.symm⟩
    · left; exact ⟨a, b - 1, by omega, rfl, by omega⟩
  · rintro (⟨a', b', h, rfl, rfl⟩ | ⟨a', h, rfl, rfl⟩) <;> omega

theorem card_tri (k : ℕ) : 2 * (tri k).card = (k + 1) * (k + 2) := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [tri_succ, card_union_disj, card_image_of_injective, card_image_of_injective, card_range]
    · nlinarith [ih]
    · intro a b h; simpa using h
    · rintro ⟨a, b⟩ ⟨c, d⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega
    · rintro ⟨a, b⟩ h1 h2
      simp only [mem_image, mem_range, Prod.mk.injEq, Prod.exists] at h1 h2
      obtain ⟨a', b', -, -, hb⟩ := h1
      obtain ⟨a'', -, -, hb'⟩ := h2
      omega

theorem simplex_succ (k : ℕ) :
    simplex (k + 1) = (simplex k).image (fun p => (p.1, p.2.1, p.2.2 + 1)) ∪ (tri (k + 1)).image (fun p => (p.1, p.2, 0)) := by
  ext ⟨a, b, c⟩
  simp only [mem_simplex, mem_tri, mem_union, mem_image, Prod.mk.injEq, Prod.exists]
  constructor
  · intro h
    rcases Nat.eq_zero_or_pos c with hc | hc
    · right; exact ⟨a, b, by omega, rfl, rfl, hc.symm⟩
    · left; exact ⟨a, b, c - 1, by omega, rfl, rfl, by omega⟩
  · rintro (⟨a', b', c', h, rfl, rfl, rfl⟩ | ⟨a', b', h, rfl, rfl, rfl⟩) <;> omega

theorem card_simplex (k : ℕ) : 6 * (simplex k).card = (k + 1) * (k + 2) * (k + 3) := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [simplex_succ, card_union_disj, card_image_of_injective, card_image_of_injective]
    · nlinarith [ih, card_tri (k + 1)]
    · rintro ⟨a, b⟩ ⟨c, d⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega
    · rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega
    · rintro ⟨a, b, c⟩ h1 h2
      simp only [mem_image, Prod.mk.injEq, Prod.exists] at h1 h2
      obtain ⟨a', b', c', -, -, -, hc⟩ := h1
      obtain ⟨a'', b'', -, -, -, hc'⟩ := h2
      omega

/-! ### The regions of PROOFS.md -/

/-- the cap: all entries ≥ 1, sum m + 2 (tips of the turned pieces of the last layer that has them) -/
def cap (m : ℕ) : Finset P3 :=
  (simplex (m + 2)).filter (fun z => 1 ≤ z.1 ∧ 1 ≤ z.2.1 ∧ 1 ≤ z.2.2 ∧ z.1 + z.2.1 + z.2.2 = m + 2)

def dbl (p : P3) : P3 := (2 * p.1, 2 * p.2.1, 2 * p.2.2)
def odd1 (p : P3) : P3 := (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2)
def odd2 (p : P3) : P3 := (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2)
def odd3 (p : P3) : P3 := (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 1)

theorem dbl_inj : Function.Injective dbl := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [dbl, Prod.mk.injEq] at h ⊢; omega
theorem odd1_inj : Function.Injective odd1 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [odd1, Prod.mk.injEq] at h ⊢; omega
theorem odd2_inj : Function.Injective odd2 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [odd2, Prod.mk.injEq] at h ⊢; omega
theorem odd3_inj : Function.Injective odd3 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [odd3, Prod.mk.injEq] at h ⊢; omega

/-- tips and cut corners on the long edges: the points with three even entries -/
def evenPart (m : ℕ) : Finset P3 := (simplex (m + 1) ∪ cap m).image dbl

/-- hexagon corners with first entry odd, and likewise second, third -/
def hex1 (m : ℕ) : Finset P3 := ((simplex (m + 1)).filter (fun p => ¬(p.2.1 = 0 ∧ p.2.2 = 0))).image odd1
def hex2 (m : ℕ) : Finset P3 := ((simplex (m + 1)).filter (fun p => ¬(p.1 = 0 ∧ p.2.2 = 0))).image odd2
def hex3 (m : ℕ) : Finset P3 := ((simplex (m + 1)).filter (fun p => ¬(p.1 = 0 ∧ p.2.1 = 0))).image odd3

/-- hexagon corners and long-edge sites with first entry odd, and likewise second, third -/
def site1 (m : ℕ) : Finset P3 := ((simplex (m + 1)).filter (fun p => ¬(p.1 = m + 1 ∧ p.2.1 = 0 ∧ p.2.2 = 0))).image odd1
def site2 (m : ℕ) : Finset P3 := ((simplex (m + 1)).filter (fun p => ¬(p.1 = 0 ∧ p.2.1 = m + 1 ∧ p.2.2 = 0))).image odd2
def site3 (m : ℕ) : Finset P3 := ((simplex (m + 1)).filter (fun p => ¬(p.1 = 0 ∧ p.2.1 = 0 ∧ p.2.2 = m + 1))).image odd3

theorem mem_evenPart {m x y z : ℕ} : (x, y, z) ∈ evenPart m ↔
    x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧
      (x / 2 + y / 2 + z / 2 ≤ m + 1 ∨ (2 ≤ x ∧ 2 ≤ y ∧ 2 ≤ z ∧ x / 2 + y / 2 + z / 2 = m + 2)) := by
  simp only [evenPart, cap, dbl, mem_image, mem_union, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_hex1 {m x y z : ℕ} : (x, y, z) ∈ hex1 m ↔
    x % 2 = 1 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ ¬(y = 0 ∧ z = 0) ∧ x / 2 + y / 2 + z / 2 ≤ m + 1 := by
  simp only [hex1, odd1, mem_image, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_hex2 {m x y z : ℕ} : (x, y, z) ∈ hex2 m ↔
    x % 2 = 0 ∧ y % 2 = 1 ∧ z % 2 = 0 ∧ ¬(x = 0 ∧ z = 0) ∧ x / 2 + y / 2 + z / 2 ≤ m + 1 := by
  simp only [hex2, odd2, mem_image, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_hex3 {m x y z : ℕ} : (x, y, z) ∈ hex3 m ↔
    x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 1 ∧ ¬(x = 0 ∧ y = 0) ∧ x / 2 + y / 2 + z / 2 ≤ m + 1 := by
  simp only [hex3, odd3, mem_image, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_site1 {m x y z : ℕ} : (x, y, z) ∈ site1 m ↔
    x % 2 = 1 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ ¬(x = 2 * m + 3 ∧ y = 0 ∧ z = 0) ∧ x / 2 + y / 2 + z / 2 ≤ m + 1 := by
  simp only [site1, odd1, mem_image, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_site2 {m x y z : ℕ} : (x, y, z) ∈ site2 m ↔
    x % 2 = 0 ∧ y % 2 = 1 ∧ z % 2 = 0 ∧ ¬(x = 0 ∧ y = 2 * m + 3 ∧ z = 0) ∧ x / 2 + y / 2 + z / 2 ≤ m + 1 := by
  simp only [site2, odd2, mem_image, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_site3 {m x y z : ℕ} : (x, y, z) ∈ site3 m ↔
    x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 1 ∧ ¬(x = 0 ∧ y = 0 ∧ z = 2 * m + 3) ∧ x / 2 + y / 2 + z / 2 ≤ m + 1 := by
  simp only [site3, odd3, mem_image, mem_filter, mem_simplex, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_pyrCorners {m x y z : ℕ} : (x, y, z) ∈ pyrCorners m ↔
    (x, y, z) ∈ evenPart m ∨ (x, y, z) ∈ hex1 m ∨ (x, y, z) ∈ hex2 m ∨ (x, y, z) ∈ hex3 m := by
  rw [mem_evenPart, mem_hex1, mem_hex2, mem_hex3]
  simp only [pyrCorners, lower, cornersU, cornersD, mem_union, mem_biUnion, mem_filter, mem_simplex, mem_insert,
    mem_singleton, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro (⟨a, b, c, h, hh⟩ | ⟨a, b, c, h, hh⟩) <;>
      rcases hh with h' | h' | h' | h' | h' | h' | h' | h' | h' | h' <;>
      (obtain ⟨rfl, rfl, rfl⟩ := h'; omega)
  · rintro (h | h | h | h)
    · -- three even entries
      by_cases h0 : x / 2 + y / 2 + z / 2 ≤ m
      · left; exact ⟨x / 2, y / 2, z / 2, by omega, by pick⟩
      · by_cases h1 : x / 2 + y / 2 + z / 2 ≤ m + 1
        · left
          by_cases hx : 2 ≤ x
          · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
          · by_cases hy : 2 ≤ y
            · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩
            · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
        · right; exact ⟨x / 2 - 1, y / 2 - 1, z / 2 - 1, by omega, by pick⟩
    · left
      by_cases hy : 2 ≤ y
      · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩
      · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
    · left
      by_cases hx : 2 ≤ x
      · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
      · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
    · left
      by_cases hx : 2 ≤ x
      · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
      · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩

theorem mem_pyrSites {m x y z : ℕ} : (x, y, z) ∈ pyrSites m ↔
    (x, y, z) ∈ evenPart m ∨ (x, y, z) ∈ site1 m ∨ (x, y, z) ∈ site2 m ∨ (x, y, z) ∈ site3 m := by
  rw [pyrSites, mem_union, mem_pyrCorners, mem_evenPart, mem_hex1, mem_hex2, mem_hex3, mem_site1, mem_site2, mem_site3]
  simp only [lower, longU, longD, mem_union, mem_biUnion, mem_filter, mem_simplex, mem_insert,
    mem_singleton, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro (h | ⟨a, b, c, h, hh⟩ | ⟨a, b, c, h, hh⟩)
    · omega
    · rcases hh with h' | h' | h' <;> (obtain ⟨rfl, rfl, rfl⟩ := h'; omega)
    · rcases hh with h' | h' | h' <;> (obtain ⟨rfl, rfl, rfl⟩ := h'; omega)
  · rintro (h | h | h | h)
    · left; left; exact h
    · by_cases h0 : y = 0 ∧ z = 0
      · right; left; exact ⟨x / 2, y / 2, z / 2, by omega, by pick⟩
      · left; right; left; omega
    · by_cases h0 : x = 0 ∧ z = 0
      · right; left; exact ⟨x / 2, y / 2, z / 2, by omega, by pick⟩
      · left; right; right; left; omega
    · by_cases h0 : x = 0 ∧ y = 0
      · right; left; exact ⟨x / 2, y / 2, z / 2, by omega, by pick⟩
      · left; right; right; right; omega

theorem pyrCorners_eq (m : ℕ) : pyrCorners m = evenPart m ∪ hex1 m ∪ hex2 m ∪ hex3 m := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_pyrCorners, or_assoc]

theorem pyrSites_eq (m : ℕ) : pyrSites m = evenPart m ∪ site1 m ∪ site2 m ∪ site3 m := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_pyrSites, or_assoc]

/-! ### Cardinalities -/

theorem card_cap (m : ℕ) : 2 * (cap m).card = m * (m + 1) := by
  cases m with
  | zero =>
    have : cap 0 = ∅ := by
      ext ⟨a, b, c⟩
      simp only [cap, mem_filter, mem_simplex, notMem_empty, iff_false]; omega
    rw [this]; simp
  | succ k =>
    have : cap (k + 1) = (tri k).image (fun p => (p.1 + 1, p.2 + 1, k + 1 - p.1 - p.2)) := by
      ext ⟨a, b, c⟩
      simp only [cap, mem_filter, mem_simplex, mem_image, mem_tri, Prod.mk.injEq, Prod.exists]
      constructor
      · intro h; exact ⟨a - 1, b - 1, by omega, by omega, by omega, by omega⟩
      · rintro ⟨a', b', h, rfl, rfl, rfl⟩; omega
    rw [this, card_image_of_injective]
    · nlinarith [card_tri k]
    · rintro ⟨a, b⟩ ⟨c, d⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega

theorem card_evenPart (m : ℕ) : (evenPart m).card = (simplex (m + 1)).card + (cap m).card := by
  rw [evenPart, card_image_of_injective _ dbl_inj, card_union_disj]
  rintro ⟨a, b, c⟩ h1 h2
  simp only [cap, mem_filter, mem_simplex] at h1 h2
  omega

theorem card_hex1 (m : ℕ) : (hex1 m).card + (m + 2) = (simplex (m + 1)).card := by
  have h : simplex (m + 1) = (simplex (m + 1)).filter (fun p => ¬(p.2.1 = 0 ∧ p.2.2 = 0)) ∪
      (range (m + 2)).image (fun a => (a, 0, 0)) := by
    ext ⟨a, b, c⟩
    simp only [mem_union, mem_filter, mem_simplex, mem_image, mem_range, Prod.mk.injEq]
    constructor
    · intro h
      by_cases h0 : b = 0 ∧ c = 0
      · right; exact ⟨a, by omega, rfl, h0.1.symm, h0.2.symm⟩
      · left; exact ⟨h, h0⟩
    · rintro (⟨h, -⟩ | ⟨a', h, rfl, rfl, rfl⟩) <;> omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_image_of_injective, card_range] at hc
  · rw [hex1, card_image_of_injective _ odd1_inj]; omega
  · intro a b h; simpa using h
  · rintro ⟨a, b, c⟩ h1 h2
    simp only [mem_filter, mem_image, mem_range, Prod.mk.injEq] at h1 h2
    obtain ⟨a', -, -, hb, hc'⟩ := h2
    exact h1.2 ⟨hb.symm, hc'.symm⟩

theorem card_hex2 (m : ℕ) : (hex2 m).card + (m + 2) = (simplex (m + 1)).card := by
  have h : simplex (m + 1) = (simplex (m + 1)).filter (fun p => ¬(p.1 = 0 ∧ p.2.2 = 0)) ∪
      (range (m + 2)).image (fun b => (0, b, 0)) := by
    ext ⟨a, b, c⟩
    simp only [mem_union, mem_filter, mem_simplex, mem_image, mem_range, Prod.mk.injEq]
    constructor
    · intro h
      by_cases h0 : a = 0 ∧ c = 0
      · right; exact ⟨b, by omega, h0.1.symm, rfl, h0.2.symm⟩
      · left; exact ⟨h, h0⟩
    · rintro (⟨h, -⟩ | ⟨a', h, rfl, rfl, rfl⟩) <;> omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_image_of_injective, card_range] at hc
  · rw [hex2, card_image_of_injective _ odd2_inj]; omega
  · intro a b h; simpa using h
  · rintro ⟨a, b, c⟩ h1 h2
    simp only [mem_filter, mem_image, mem_range, Prod.mk.injEq] at h1 h2
    obtain ⟨a', -, ha, -, hc'⟩ := h2
    exact h1.2 ⟨ha.symm, hc'.symm⟩

theorem card_hex3 (m : ℕ) : (hex3 m).card + (m + 2) = (simplex (m + 1)).card := by
  have h : simplex (m + 1) = (simplex (m + 1)).filter (fun p => ¬(p.1 = 0 ∧ p.2.1 = 0)) ∪
      (range (m + 2)).image (fun c => (0, 0, c)) := by
    ext ⟨a, b, c⟩
    simp only [mem_union, mem_filter, mem_simplex, mem_image, mem_range, Prod.mk.injEq]
    constructor
    · intro h
      by_cases h0 : a = 0 ∧ b = 0
      · right; exact ⟨c, by omega, h0.1.symm, h0.2.symm, rfl⟩
      · left; exact ⟨h, h0⟩
    · rintro (⟨h, -⟩ | ⟨a', h, rfl, rfl, rfl⟩) <;> omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_image_of_injective, card_range] at hc
  · rw [hex3, card_image_of_injective _ odd3_inj]; omega
  · intro a b h; simpa using h
  · rintro ⟨a, b, c⟩ h1 h2
    simp only [mem_filter, mem_image, mem_range, Prod.mk.injEq] at h1 h2
    obtain ⟨a', -, ha, hb, -⟩ := h2
    exact h1.2 ⟨ha.symm, hb.symm⟩

theorem card_erase_point (m : ℕ) (q : P3) (hq : q ∈ simplex (m + 1)) :
    ((simplex (m + 1)).filter (fun p => ¬(p = q))).card + 1 = (simplex (m + 1)).card := by
  have h : (simplex (m + 1)).filter (fun p => ¬(p = q)) = (simplex (m + 1)).erase q := by
    ext p; simp only [mem_filter, mem_erase]; tauto
  rw [h, Finset.card_erase_of_mem hq]
  have : 0 < (simplex (m + 1)).card := Finset.card_pos.mpr ⟨q, hq⟩
  omega

theorem card_site1 (m : ℕ) : (site1 m).card + 1 = (simplex (m + 1)).card := by
  rw [site1, card_image_of_injective _ odd1_inj, ← card_erase_point m (m + 1, 0, 0) (by rw [mem_simplex]; simp)]
  congr 2

theorem card_site2 (m : ℕ) : (site2 m).card + 1 = (simplex (m + 1)).card := by
  rw [site2, card_image_of_injective _ odd2_inj, ← card_erase_point m (0, m + 1, 0) (by rw [mem_simplex]; simp)]
  congr 2

theorem card_site3 (m : ℕ) : (site3 m).card + 1 = (simplex (m + 1)).card := by
  rw [site3, card_image_of_injective _ odd3_inj, ← card_erase_point m (0, 0, m + 1) (by rw [mem_simplex]; simp)]
  congr 2

/-! ### The three formulas (n = m + 1 layers) -/

/-- Solids: moved pieces at a + b + c ≤ m, turned pieces at a + b + c ≤ m - 1; the square pyramidal number P(m + 1). -/
theorem solids_formula (m : ℕ) :
    6 * ((simplex m).card + (lower m).card) = (m + 1) * (m + 2) * (2 * (m + 1) + 1) := by
  cases m with
  | zero =>
    have : lower 0 = ∅ := by
      ext ⟨a, b, c⟩; simp only [lower, mem_filter, mem_simplex, notMem_empty, iff_false]; omega
    rw [this]; decide
  | succ k =>
    have : lower (k + 1) = simplex k := by
      ext ⟨a, b, c⟩; simp only [lower, mem_filter, mem_simplex]; omega
    rw [this]; nlinarith [card_simplex k, card_simplex (k + 1)]

/-- Corners of the triangular pyramid with n = m + 1 layers: (4n³ + 27n² + 23n + 6)/6. -/
theorem corners_formula (m : ℕ) :
    6 * (pyrCorners m).card = 4 * (m + 1) ^ 3 + 27 * (m + 1) ^ 2 + 23 * (m + 1) + 6 := by
  rw [pyrCorners_eq, card_union_disj, card_union_disj, card_union_disj, card_evenPart]
  · have h1 := card_hex1 m; have h2 := card_hex2 m; have h3 := card_hex3 m
    have hS := card_simplex (m + 1); have hC := card_cap m
    nlinarith [h1, h2, h3, hS, hC]
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_evenPart] at h1; rw [mem_hex1] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_evenPart, mem_hex1] at h1; rw [mem_hex2] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_evenPart, mem_hex1, mem_hex2] at h1; rw [mem_hex3] at h2; omega

/-- Copper sites of the triangular pyramid with n = m + 1 layers: (4n³ + 27n² + 41n + 6)/6. -/
theorem sites_formula (m : ℕ) :
    6 * (pyrSites m).card = 4 * (m + 1) ^ 3 + 27 * (m + 1) ^ 2 + 41 * (m + 1) + 6 := by
  rw [pyrSites_eq, card_union_disj, card_union_disj, card_union_disj, card_evenPart]
  · have h1 := card_site1 m; have h2 := card_site2 m; have h3 := card_site3 m
    have hS := card_simplex (m + 1); have hC := card_cap m
    nlinarith [h1, h2, h3, hS, hC]
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_evenPart] at h1; rw [mem_site1] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_evenPart, mem_site1] at h1; rw [mem_site2] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_evenPart, mem_site1, mem_site2] at h1; rw [mem_site3] at h2; omega

end HeptaPyr


/-!
## The heptahedra of the deltahedra: counts (29 Dec 2026)

Everything above this line is the file TriPyramid.lean of the study 2026-12-29-heptahedra-pyramids, unchanged (its last three
`#print axioms` lines moved to the end): one closed cone of a build, in the frame where a point X of the cone (O; X1, X2, X3)
is the triple t with 3(X - O) = t1 (X1 - O) + t2 (X2 - O) + t3 (X3 - O). `pyrCorners m` is the set of corners of the filled
build of depth m in one cone (moved pieces at a + b + c ≤ m, turned pieces at a + b + c ≤ m - 1).

Added here, for a solid with F triangular faces cut from an inner point (E = 3F/2 edges, V = F/2 + 2 vertices):
* pieces: `shell_pieces` (whole shell n: F (n + 1)²), `filled_pieces` (filled build of depth n: F (n + 1)(n + 2)(2n + 3)/6);
* corners of the filled build: in one closed cone (`HeptaPyr.corners_formula`), on each closed wall (`card_wall3`,
  `card_wall1`, `card_wall2`: (n + 2)(3n + 5)/2), on each ray (`card_ray1`, `card_ray2`, `card_ray3`: n + 2), and the
  inclusion-exclusion `filled_corners_assembly`: F c - E w + V (n + 2) - 1 = F (8n³ + 51n² + 85n + 42)/12 + 2n + 3;
* corners of whole shell n: in one closed cone (`card_shellCorners`: (9n² + 33n + 20)/2), on each closed wall
  (`card_wallS3`, `card_wallS1`, `card_wallS2`: 6n + 5), on each ray (`card_rayS1`, `card_rayS2`, `card_rayS3`: 2), and
  `shell_corners_assembly` (n ≥ 1: F (9n² + 15n + 7)/2 + 4), `shell0_corners_assembly` (n = 0: 7F/2 + 3).

Not formalised: that the corners of a build in space are these triples, cone by cone, with two cones sharing exactly the
points of a common wall and the cones round a vertex exactly the points of its ray (the geometry of the cones of a convex
solid). The assembly theorems are the arithmetic of that inclusion-exclusion, with the proved counts put in.
With Claude (Anthropic).
-/

namespace DeltaHepta
open HeptaPyr

/-! ### Pieces -/

/-- positions with a + b + c = n: the moved pieces of whole shell n in one cone -/
def layer (n : ℕ) : Finset P3 := (simplex n).filter (fun p => p.1 + p.2.1 + p.2.2 = n)

/-- positions with a + b + c = n - 1 (written without subtraction): the turned pieces of whole shell n in one cone -/
def layerD (n : ℕ) : Finset P3 := (simplex n).filter (fun p => p.1 + p.2.1 + p.2.2 + 1 = n)

theorem mem_layer {n : ℕ} {p : P3} : p ∈ layer n ↔ p.1 + p.2.1 + p.2.2 = n := by
  simp only [layer, mem_filter, mem_simplex]; omega

theorem mem_layerD {n : ℕ} {p : P3} : p ∈ layerD n ↔ p.1 + p.2.1 + p.2.2 + 1 = n := by
  simp only [layerD, mem_filter, mem_simplex]; omega

theorem layer_eq (n : ℕ) : layer n = (tri n).image (fun p => (p.1, p.2, n - p.1 - p.2)) := by
  ext ⟨a, b, c⟩
  simp only [mem_layer, mem_image, mem_tri, Prod.mk.injEq, Prod.exists]
  constructor
  · intro h; exact ⟨a, b, by omega, rfl, rfl, by omega⟩
  · rintro ⟨a', b', h, rfl, rfl, rfl⟩; omega

theorem card_layer (n : ℕ) : 2 * (layer n).card = (n + 1) * (n + 2) := by
  rw [layer_eq, card_image_of_injOn, card_tri]
  rintro ⟨a, b⟩ h1 ⟨c, d⟩ h2 h
  simp only [mem_coe, mem_tri] at h1 h2
  simp only [Prod.mk.injEq] at h ⊢; omega

theorem layerD_zero : layerD 0 = ∅ := by
  ext ⟨a, b, c⟩; simp only [mem_layerD, notMem_empty, iff_false]; omega

theorem layerD_succ (k : ℕ) : layerD (k + 1) = layer k := by
  ext ⟨a, b, c⟩; simp only [mem_layerD, mem_layer]; omega

/-- one cone: whole shell n holds (n + 1)² pieces -/
theorem cone_shell (n : ℕ) : (layer n).card + (layerD n).card = (n + 1) ^ 2 := by
  cases n with
  | zero => rw [layerD_zero, card_empty]; have := card_layer 0; norm_num at this ⊢; omega
  | succ k => rw [layerD_succ]; nlinarith [card_layer (k + 1), card_layer k]

/-- the pieces of whole shell n of a solid with F faces: a face with a moved position or a turned position -/
def shellPieces (F n : ℕ) : Finset (Fin F × (P3 ⊕ P3)) := (univ : Finset (Fin F)) ×ˢ (layer n).disjSum (layerD n)

/-- the pieces of the filled build of depth n of a solid with F faces -/
def filledPieces (F n : ℕ) : Finset (Fin F × (P3 ⊕ P3)) := (univ : Finset (Fin F)) ×ˢ (simplex n).disjSum (lower n)

/-- **Whole shell n of a solid with F triangular faces holds F (n + 1)² pieces.** -/
theorem shell_pieces (F n : ℕ) : (shellPieces F n).card = F * (n + 1) ^ 2 := by
  rw [shellPieces, card_product, card_univ, Fintype.card_fin, card_disjSum, cone_shell]

/-- **The filled build of depth n holds F (n + 1)(n + 2)(2n + 3)/6 pieces.** -/
theorem filled_pieces (F n : ℕ) : 6 * (filledPieces F n).card = F * ((n + 1) * (n + 2) * (2 * n + 3)) := by
  rw [filledPieces, card_product, card_univ, Fintype.card_fin, card_disjSum]
  have h := solids_formula n
  calc 6 * (F * ((simplex n).card + (lower n).card)) = F * (6 * ((simplex n).card + (lower n).card)) := by ring
    _ = F * ((n + 1) * (n + 2) * (2 * n + 3)) := by rw [h]; ring

/-! ### Corners of the filled build: walls and rays of one cone -/

/-- turning the cone: (x, y, z) ↦ (y, z, x) -/
def rot (p : P3) : P3 := (p.2.1, p.2.2, p.1)
def rot' (p : P3) : P3 := (p.2.2, p.1, p.2.1)

theorem rot_pyrCorners {m x y z : ℕ} : (x, y, z) ∈ pyrCorners m ↔ (y, z, x) ∈ pyrCorners m := by
  rw [mem_pyrCorners, mem_pyrCorners, mem_evenPart, mem_hex1, mem_hex2, mem_hex3, mem_evenPart, mem_hex1, mem_hex2,
    mem_hex3]
  omega

def wall3 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.2.2 = 0)
def wall1 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.1 = 0)
def wall2 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.2.1 = 0)
def ray1 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.2.1 = 0 ∧ p.2.2 = 0)
def ray2 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.1 = 0 ∧ p.2.2 = 0)
def ray3 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.1 = 0 ∧ p.2.1 = 0)

def wallA (m : ℕ) : Finset P3 := (tri (m + 1)).image (fun p => (2 * p.1, 2 * p.2, 0))
def wallB (m : ℕ) : Finset P3 := (tri m).image (fun p => (2 * p.1 + 1, 2 * p.2 + 2, 0))
def wallC (m : ℕ) : Finset P3 := (tri m).image (fun p => (2 * p.1 + 2, 2 * p.2 + 1, 0))

theorem wall3_eq (m : ℕ) : wall3 m = wallA m ∪ wallB m ∪ wallC m := by
  ext ⟨x, y, z⟩
  simp only [wall3, wallA, wallB, wallC, mem_filter, mem_union, mem_image, mem_tri, Prod.mk.injEq, Prod.exists]
  rw [mem_pyrCorners, mem_evenPart, mem_hex1, mem_hex2, mem_hex3]
  constructor
  · rintro ⟨h, hz⟩
    subst hz
    rcases h with h | h | h | h
    · left; left; exact ⟨x / 2, y / 2, by omega, by omega, by omega, rfl⟩
    · left; right; exact ⟨x / 2, y / 2 - 1, by omega, by omega, by omega, rfl⟩
    · right; exact ⟨x / 2 - 1, y / 2, by omega, by omega, by omega, rfl⟩
    · omega
  · rintro ((⟨a, b, h, rfl, rfl, rfl⟩ | ⟨a, b, h, rfl, rfl, rfl⟩) | ⟨a, b, h, rfl, rfl, rfl⟩) <;>
      exact ⟨by omega, rfl⟩

theorem card_wallA (m : ℕ) : (wallA m).card = (tri (m + 1)).card := by
  rw [wallA, card_image_of_injective]; rintro ⟨a, b⟩ ⟨c, d⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega
theorem card_wallB (m : ℕ) : (wallB m).card = (tri m).card := by
  rw [wallB, card_image_of_injective]; rintro ⟨a, b⟩ ⟨c, d⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega
theorem card_wallC (m : ℕ) : (wallC m).card = (tri m).card := by
  rw [wallC, card_image_of_injective]; rintro ⟨a, b⟩ ⟨c, d⟩ h; simp only [Prod.mk.injEq] at h ⊢; omega

/-- **Corners of the filled build of depth m on one closed wall: (m + 2)(3m + 5)/2.** -/
theorem card_wall3 (m : ℕ) : 2 * (wall3 m).card = (m + 2) * (3 * m + 5) := by
  have hd1 : ∀ p, p ∈ wallA m → p ∉ wallB m := by
    rintro ⟨x, y, z⟩ h1 h2
    simp only [wallA, wallB, mem_image, Prod.mk.injEq, Prod.exists] at h1 h2
    obtain ⟨a, b, -, h1, -, -⟩ := h1; obtain ⟨c, d, -, h2, -, -⟩ := h2; omega
  have hd2 : ∀ p, p ∈ wallA m ∪ wallB m → p ∉ wallC m := by
    rintro ⟨x, y, z⟩ h1 h2
    simp only [wallA, wallB, wallC, mem_union, mem_image, Prod.mk.injEq, Prod.exists] at h1 h2
    obtain ⟨c, d, -, h2x, h2y, -⟩ := h2
    rcases h1 with ⟨a, b, -, h1x, h1y, -⟩ | ⟨a, b, -, h1x, h1y, -⟩ <;> omega
  rw [wall3_eq, card_union_disj hd2, card_union_disj hd1, card_wallA, card_wallB, card_wallC]
  nlinarith [card_tri (m + 1), card_tri m]

theorem card_wall1 (m : ℕ) : 2 * (wall1 m).card = (m + 2) * (3 * m + 5) := by
  have h : (wall1 m).card = (wall3 m).card := by
    refine Finset.card_nbij' rot rot' ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [wall1, wall3, rot, mem_coe, mem_filter] at h ⊢; exact ⟨rot_pyrCorners.mp h.1, h.2⟩
    · rintro ⟨x, y, z⟩ h; simp only [wall1, wall3, rot', mem_coe, mem_filter] at h ⊢
      exact ⟨rot_pyrCorners.mpr h.1, h.2⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_wall3]

theorem card_wall2 (m : ℕ) : 2 * (wall2 m).card = (m + 2) * (3 * m + 5) := by
  have h : (wall2 m).card = (wall1 m).card := by
    refine Finset.card_nbij' rot rot' ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [wall1, wall2, rot, mem_coe, mem_filter] at h ⊢; exact ⟨rot_pyrCorners.mp h.1, h.2⟩
    · rintro ⟨x, y, z⟩ h; simp only [wall1, wall2, rot', mem_coe, mem_filter] at h ⊢
      exact ⟨rot_pyrCorners.mpr h.1, h.2⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_wall1]

/-- **Corners of the filled build of depth m on one ray: m + 2.** -/
theorem card_ray1 (m : ℕ) : (ray1 m).card = m + 2 := by
  have h : ray1 m = (range (m + 2)).image (fun a => (2 * a, 0, 0)) := by
    ext ⟨x, y, z⟩
    simp only [ray1, mem_filter, mem_image, mem_range, Prod.mk.injEq]
    rw [mem_pyrCorners, mem_evenPart, mem_hex1, mem_hex2, mem_hex3]
    constructor
    · rintro ⟨h, hy, hz⟩; subst hy; subst hz; exact ⟨x / 2, by omega, by omega, rfl, rfl⟩
    · rintro ⟨a, h, rfl, rfl, rfl⟩; exact ⟨by omega, rfl, rfl⟩
  rw [h, card_image_of_injective, card_range]
  intro a b h; simp only [Prod.mk.injEq] at h; omega

theorem card_ray3 (m : ℕ) : (ray3 m).card = m + 2 := by
  have h : (ray3 m).card = (ray1 m).card := by
    refine Finset.card_nbij' rot' rot ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [ray1, ray3, rot', mem_coe, mem_filter] at h ⊢; exact ⟨rot_pyrCorners.mpr h.1, h.2⟩
    · rintro ⟨x, y, z⟩ h; simp only [ray1, ray3, rot, mem_coe, mem_filter] at h ⊢; exact ⟨rot_pyrCorners.mp h.1, h.2⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_ray1]

theorem card_ray2 (m : ℕ) : (ray2 m).card = m + 2 := by
  have h : (ray2 m).card = (ray3 m).card := by
    refine Finset.card_nbij' rot' rot ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [ray2, ray3, rot', mem_coe, mem_filter] at h ⊢
      exact ⟨rot_pyrCorners.mpr h.1, h.2.2, h.2.1⟩
    · rintro ⟨x, y, z⟩ h; simp only [ray2, ray3, rot, mem_coe, mem_filter] at h ⊢
      exact ⟨rot_pyrCorners.mp h.1, h.2.2, h.2.1⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_ray3]

/-- **Corners of the filled build of depth n of a solid with F = 2k triangular faces** (E = 3k edges, V = k + 2
vertices): F c − E w + V (n + 2) − 1 = F (8n³ + 51n² + 85n + 42)/12 + 2n + 3, with c, w and n + 2 the proved counts in one
closed cone, on one closed wall and on one ray. -/
theorem filled_corners_assembly (k n : ℕ) :
    12 * ((2 * k : ℤ) * (pyrCorners n).card - (3 * k) * (wall3 n).card + (k + 2) * (ray1 n).card - 1)
      = (2 * k) * (8 * n ^ 3 + 51 * n ^ 2 + 85 * n + 42) + 12 * (2 * n + 3) := by
  have hc : (6 : ℤ) * (pyrCorners n).card = 4 * (n + 1) ^ 3 + 27 * (n + 1) ^ 2 + 23 * (n + 1) + 6 := by
    exact_mod_cast corners_formula n
  have hw : (2 : ℤ) * (wall3 n).card = (n + 2) * (3 * n + 5) := by exact_mod_cast card_wall3 n
  have hr : ((ray1 n).card : ℤ) = n + 2 := by exact_mod_cast card_ray1 n
  rw [hr]
  linear_combination (4 * k : ℤ) * hc - (18 * k : ℤ) * hw

/-! ### Corners of whole shell n in one cone -/

/-- all corners of whole shell n in one cone: moved pieces at a + b + c = n, turned pieces at a + b + c = n - 1 -/
def shellCorners (n : ℕ) : Finset P3 := (layer n).biUnion cornersU ∪ (layerD n).biUnion cornersD

/-- positions with n ≤ a + b + c ≤ n + 1 -/
def band (n : ℕ) : Finset P3 := (simplex (n + 1)).filter (fun p => n ≤ p.1 + p.2.1 + p.2.2)

theorem mem_band {n : ℕ} {p : P3} : p ∈ band n ↔ n ≤ p.1 + p.2.1 + p.2.2 ∧ p.1 + p.2.1 + p.2.2 ≤ n + 1 := by
  simp only [band, mem_filter, mem_simplex]; omega

def evenS (n : ℕ) : Finset P3 := (band n ∪ cap n).image dbl
def hexS1 (n : ℕ) : Finset P3 := ((band n).filter (fun p => ¬(p.2.1 = 0 ∧ p.2.2 = 0))).image odd1
def hexS2 (n : ℕ) : Finset P3 := ((band n).filter (fun p => ¬(p.1 = 0 ∧ p.2.2 = 0))).image odd2
def hexS3 (n : ℕ) : Finset P3 := ((band n).filter (fun p => ¬(p.1 = 0 ∧ p.2.1 = 0))).image odd3

theorem mem_evenS {n x y z : ℕ} : (x, y, z) ∈ evenS n ↔
    x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧
      ((n ≤ x / 2 + y / 2 + z / 2 ∧ x / 2 + y / 2 + z / 2 ≤ n + 1) ∨
        (2 ≤ x ∧ 2 ≤ y ∧ 2 ≤ z ∧ x / 2 + y / 2 + z / 2 = n + 2)) := by
  simp only [evenS, cap, dbl, mem_image, mem_union, mem_filter, mem_simplex, mem_band, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_hexS1 {n x y z : ℕ} : (x, y, z) ∈ hexS1 n ↔
    x % 2 = 1 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ ¬(y = 0 ∧ z = 0) ∧ n ≤ x / 2 + y / 2 + z / 2 ∧ x / 2 + y / 2 + z / 2 ≤ n + 1 := by
  simp only [hexS1, odd1, mem_image, mem_filter, mem_band, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_hexS2 {n x y z : ℕ} : (x, y, z) ∈ hexS2 n ↔
    x % 2 = 0 ∧ y % 2 = 1 ∧ z % 2 = 0 ∧ ¬(x = 0 ∧ z = 0) ∧ n ≤ x / 2 + y / 2 + z / 2 ∧ x / 2 + y / 2 + z / 2 ≤ n + 1 := by
  simp only [hexS2, odd2, mem_image, mem_filter, mem_band, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_hexS3 {n x y z : ℕ} : (x, y, z) ∈ hexS3 n ↔
    x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 1 ∧ ¬(x = 0 ∧ y = 0) ∧ n ≤ x / 2 + y / 2 + z / 2 ∧ x / 2 + y / 2 + z / 2 ≤ n + 1 := by
  simp only [hexS3, odd3, mem_image, mem_filter, mem_band, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, y / 2, z / 2, by omega, by omega, by omega, by omega⟩

theorem mem_shellCorners {n x y z : ℕ} : (x, y, z) ∈ shellCorners n ↔
    (x, y, z) ∈ evenS n ∨ (x, y, z) ∈ hexS1 n ∨ (x, y, z) ∈ hexS2 n ∨ (x, y, z) ∈ hexS3 n := by
  rw [mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3]
  simp only [shellCorners, layer, layerD, cornersU, cornersD, mem_union, mem_biUnion, mem_filter, mem_simplex, mem_insert,
    mem_singleton, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro (⟨a, b, c, h, hh⟩ | ⟨a, b, c, h, hh⟩) <;>
      rcases hh with h' | h' | h' | h' | h' | h' | h' | h' | h' | h' <;>
      (obtain ⟨rfl, rfl, rfl⟩ := h'; omega)
  · rintro (h | h | h | h)
    · -- three even entries
      by_cases h0 : x / 2 + y / 2 + z / 2 = n
      · left; exact ⟨x / 2, y / 2, z / 2, by omega, by pick⟩
      · by_cases h1 : x / 2 + y / 2 + z / 2 = n + 1
        · left
          by_cases hx : 2 ≤ x
          · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
          · by_cases hy : 2 ≤ y
            · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩
            · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
        · right; exact ⟨x / 2 - 1, y / 2 - 1, z / 2 - 1, by omega, by pick⟩
    · by_cases h1 : x / 2 + y / 2 + z / 2 = n + 1
      · left
        by_cases hy : 2 ≤ y
        · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩
        · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
      · right
        by_cases hy : 2 ≤ y
        · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩
        · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
    · by_cases h1 : x / 2 + y / 2 + z / 2 = n + 1
      · left
        by_cases hx : 2 ≤ x
        · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
        · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
      · right
        by_cases hx : 2 ≤ x
        · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
        · exact ⟨x / 2, y / 2, z / 2 - 1, by omega, by pick⟩
    · by_cases h1 : x / 2 + y / 2 + z / 2 = n + 1
      · left
        by_cases hx : 2 ≤ x
        · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
        · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩
      · right
        by_cases hx : 2 ≤ x
        · exact ⟨x / 2 - 1, y / 2, z / 2, by omega, by pick⟩
        · exact ⟨x / 2, y / 2 - 1, z / 2, by omega, by pick⟩

theorem shellCorners_eq (n : ℕ) : shellCorners n = evenS n ∪ hexS1 n ∪ hexS2 n ∪ hexS3 n := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_shellCorners, or_assoc]

theorem band_eq (n : ℕ) : band n = layer n ∪ layer (n + 1) := by
  ext ⟨a, b, c⟩; simp only [mem_band, mem_union, mem_layer]; omega

theorem card_band (n : ℕ) : (band n).card = (n + 2) ^ 2 := by
  rw [band_eq, card_union_disj]
  · nlinarith [card_layer n, card_layer (n + 1)]
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_layer] at h1 h2; omega

theorem card_evenS (n : ℕ) : (evenS n).card = (band n).card + (cap n).card := by
  rw [evenS, card_image_of_injective _ dbl_inj, card_union_disj]
  rintro ⟨a, b, c⟩ h1 h2
  simp only [mem_band] at h1
  simp only [cap, mem_filter, mem_simplex] at h2
  omega

theorem card_hexS1 (n : ℕ) : (hexS1 n).card + 2 = (band n).card := by
  have h : band n = (band n).filter (fun p => ¬(p.2.1 = 0 ∧ p.2.2 = 0)) ∪ {(n, 0, 0), (n + 1, 0, 0)} := by
    ext ⟨a, b, c⟩
    simp only [mem_union, mem_filter, mem_band, mem_insert, mem_singleton, Prod.mk.injEq]
    constructor
    · intro h
      by_cases h0 : b = 0 ∧ c = 0
      · right; omega
      · left; exact ⟨h, h0⟩
    · rintro (⟨h, -⟩ | h) <;> omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_pair (show (((n, 0, 0)) : P3) ≠ (n + 1, 0, 0) by simp)] at hc
  · rw [hexS1, card_image_of_injective _ odd1_inj]; omega
  · rintro ⟨a, b, c⟩ h1 h2
    simp only [mem_filter, mem_insert, mem_singleton, Prod.mk.injEq] at h1 h2
    omega

theorem card_hexS2 (n : ℕ) : (hexS2 n).card + 2 = (band n).card := by
  have h : band n = (band n).filter (fun p => ¬(p.1 = 0 ∧ p.2.2 = 0)) ∪ {(0, n, 0), (0, n + 1, 0)} := by
    ext ⟨a, b, c⟩
    simp only [mem_union, mem_filter, mem_band, mem_insert, mem_singleton, Prod.mk.injEq]
    constructor
    · intro h
      by_cases h0 : a = 0 ∧ c = 0
      · right; omega
      · left; exact ⟨h, h0⟩
    · rintro (⟨h, -⟩ | h) <;> omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_pair (show (((0, n, 0)) : P3) ≠ (0, n + 1, 0) by simp)] at hc
  · rw [hexS2, card_image_of_injective _ odd2_inj]; omega
  · rintro ⟨a, b, c⟩ h1 h2
    simp only [mem_filter, mem_insert, mem_singleton, Prod.mk.injEq] at h1 h2
    omega

theorem card_hexS3 (n : ℕ) : (hexS3 n).card + 2 = (band n).card := by
  have h : band n = (band n).filter (fun p => ¬(p.1 = 0 ∧ p.2.1 = 0)) ∪ {(0, 0, n), (0, 0, n + 1)} := by
    ext ⟨a, b, c⟩
    simp only [mem_union, mem_filter, mem_band, mem_insert, mem_singleton, Prod.mk.injEq]
    constructor
    · intro h
      by_cases h0 : a = 0 ∧ b = 0
      · right; omega
      · left; exact ⟨h, h0⟩
    · rintro (⟨h, -⟩ | h) <;> omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_pair (show (((0, 0, n)) : P3) ≠ (0, 0, n + 1) by simp)] at hc
  · rw [hexS3, card_image_of_injective _ odd3_inj]; omega
  · rintro ⟨a, b, c⟩ h1 h2
    simp only [mem_filter, mem_insert, mem_singleton, Prod.mk.injEq] at h1 h2
    omega

/-- **Corners of whole shell n in one closed cone: (9n² + 33n + 20)/2.** -/
theorem card_shellCorners (n : ℕ) : 2 * (shellCorners n).card = 9 * n ^ 2 + 33 * n + 20 := by
  rw [shellCorners_eq, card_union_disj, card_union_disj, card_union_disj, card_evenS]
  · have h1 := card_hexS1 n; have h2 := card_hexS2 n; have h3 := card_hexS3 n
    have hB := card_band n; have hC := card_cap n
    nlinarith [h1, h2, h3, hB, hC]
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_evenS] at h1; rw [mem_hexS1] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_evenS, mem_hexS1] at h1; rw [mem_hexS2] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_evenS, mem_hexS1, mem_hexS2] at h1; rw [mem_hexS3] at h2; omega

/-! ### Corners of whole shell n: walls and rays of one cone -/

theorem rot_shellCorners {n x y z : ℕ} : (x, y, z) ∈ shellCorners n ↔ (y, z, x) ∈ shellCorners n := by
  rw [mem_shellCorners, mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3, mem_evenS, mem_hexS1, mem_hexS2,
    mem_hexS3]
  omega

def wallS3 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.2.2 = 0)
def wallS1 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.1 = 0)
def wallS2 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.2.1 = 0)
def rayS1 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.2.1 = 0 ∧ p.2.2 = 0)
def rayS2 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.1 = 0 ∧ p.2.2 = 0)
def rayS3 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.1 = 0 ∧ p.2.1 = 0)

/-- the wall points by the sum x + y: 2n (x even), 2n + 2 (x even), 2n + 1 (1 ≤ x ≤ 2n), 2n + 3 (1 ≤ x ≤ 2n + 2) -/
def wS0 (n : ℕ) : Finset P3 := (range (n + 1)).image (fun a => (2 * a, 2 * n - 2 * a, 0))
def wS2 (n : ℕ) : Finset P3 := (range (n + 2)).image (fun a => (2 * a, 2 * n + 2 - 2 * a, 0))
def wS1 (n : ℕ) : Finset P3 := (range (2 * n)).image (fun a => (a + 1, 2 * n - a, 0))
def wS3 (n : ℕ) : Finset P3 := (range (2 * n + 2)).image (fun a => (a + 1, 2 * n + 2 - a, 0))

theorem mem_wS0 {n x y z : ℕ} : (x, y, z) ∈ wS0 n ↔ x % 2 = 0 ∧ x + y = 2 * n ∧ z = 0 := by
  simp only [wS0, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨a, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, by omega, by omega, by omega, by omega⟩
theorem mem_wS2 {n x y z : ℕ} : (x, y, z) ∈ wS2 n ↔ x % 2 = 0 ∧ x + y = 2 * n + 2 ∧ z = 0 := by
  simp only [wS2, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨a, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x / 2, by omega, by omega, by omega, by omega⟩
theorem mem_wS1 {n x y z : ℕ} : (x, y, z) ∈ wS1 n ↔ 1 ≤ x ∧ x ≤ 2 * n ∧ x + y = 2 * n + 1 ∧ z = 0 := by
  simp only [wS1, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨a, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x - 1, by omega, by omega, by omega, by omega⟩
theorem mem_wS3 {n x y z : ℕ} : (x, y, z) ∈ wS3 n ↔ 1 ≤ x ∧ x ≤ 2 * n + 2 ∧ x + y = 2 * n + 3 ∧ z = 0 := by
  simp only [wS3, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨a, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨x - 1, by omega, by omega, by omega, by omega⟩

theorem wallS3_eq (n : ℕ) : wallS3 n = wS0 n ∪ wS2 n ∪ wS1 n ∪ wS3 n := by
  ext ⟨x, y, z⟩
  simp only [wallS3, mem_filter, mem_union]
  rw [mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3, mem_wS0, mem_wS2, mem_wS1, mem_wS3]
  omega

/-- **Corners of whole shell n on one closed wall: 6n + 5.** -/
theorem card_wallS3 (n : ℕ) : (wallS3 n).card = 6 * n + 5 := by
  have c0 : (wS0 n).card = n + 1 := by
    rw [wS0, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c2 : (wS2 n).card = n + 2 := by
    rw [wS2, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c1 : (wS1 n).card = 2 * n := by
    rw [wS1, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c3 : (wS3 n).card = 2 * n + 2 := by
    rw [wS3, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have d1 : ∀ p, p ∈ wS0 n → p ∉ wS2 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_wS0] at h1; rw [mem_wS2] at h2; omega
  have d2 : ∀ p, p ∈ wS0 n ∪ wS2 n → p ∉ wS1 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_wS0, mem_wS2] at h1; rw [mem_wS1] at h2; omega
  have d3 : ∀ p, p ∈ wS0 n ∪ wS2 n ∪ wS1 n → p ∉ wS3 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_wS0, mem_wS2, mem_wS1] at h1; rw [mem_wS3] at h2; omega
  rw [wallS3_eq, card_union_disj d3, card_union_disj d2, card_union_disj d1, c0, c1, c2, c3]; omega

theorem card_wallS1 (n : ℕ) : (wallS1 n).card = 6 * n + 5 := by
  have h : (wallS1 n).card = (wallS3 n).card := by
    refine Finset.card_nbij' rot rot' ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [wallS1, wallS3, rot, mem_coe, mem_filter] at h ⊢; exact ⟨rot_shellCorners.mp h.1, h.2⟩
    · rintro ⟨x, y, z⟩ h; simp only [wallS1, wallS3, rot', mem_coe, mem_filter] at h ⊢
      exact ⟨rot_shellCorners.mpr h.1, h.2⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_wallS3]

theorem card_wallS2 (n : ℕ) : (wallS2 n).card = 6 * n + 5 := by
  have h : (wallS2 n).card = (wallS1 n).card := by
    refine Finset.card_nbij' rot rot' ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [wallS1, wallS2, rot, mem_coe, mem_filter] at h ⊢; exact ⟨rot_shellCorners.mp h.1, h.2⟩
    · rintro ⟨x, y, z⟩ h; simp only [wallS1, wallS2, rot', mem_coe, mem_filter] at h ⊢
      exact ⟨rot_shellCorners.mpr h.1, h.2⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_wallS1]

/-- **Corners of whole shell n on one ray: 2.** -/
theorem card_rayS1 (n : ℕ) : (rayS1 n).card = 2 := by
  have h : rayS1 n = {(2 * n, 0, 0), (2 * n + 2, 0, 0)} := by
    ext ⟨x, y, z⟩
    simp only [rayS1, mem_filter, mem_insert, mem_singleton, Prod.mk.injEq]
    rw [mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3]
    omega
  rw [h, card_pair (show ((2 * n, 0, 0) : P3) ≠ (2 * n + 2, 0, 0) by simp)]

theorem card_rayS3 (n : ℕ) : (rayS3 n).card = 2 := by
  have h : (rayS3 n).card = (rayS1 n).card := by
    refine Finset.card_nbij' rot' rot ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [rayS1, rayS3, rot', mem_coe, mem_filter] at h ⊢; exact ⟨rot_shellCorners.mpr h.1, h.2⟩
    · rintro ⟨x, y, z⟩ h; simp only [rayS1, rayS3, rot, mem_coe, mem_filter] at h ⊢; exact ⟨rot_shellCorners.mp h.1, h.2⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_rayS1]

theorem card_rayS2 (n : ℕ) : (rayS2 n).card = 2 := by
  have h : (rayS2 n).card = (rayS3 n).card := by
    refine Finset.card_nbij' rot' rot ?_ ?_ ?_ ?_
    · rintro ⟨x, y, z⟩ h; simp only [rayS2, rayS3, rot', mem_coe, mem_filter] at h ⊢
      exact ⟨rot_shellCorners.mpr h.1, h.2.2, h.2.1⟩
    · rintro ⟨x, y, z⟩ h; simp only [rayS2, rayS3, rot, mem_coe, mem_filter] at h ⊢
      exact ⟨rot_shellCorners.mp h.1, h.2.2, h.2.1⟩
    · rintro ⟨x, y, z⟩ -; rfl
    · rintro ⟨x, y, z⟩ -; rfl
  rw [h, card_rayS3]

/-- **Corners of whole shell n ≥ 1 of a solid with F = 2k triangular faces**: F c − E w + 2V = F (9n² + 15n + 7)/2 + 4
(the centre O is not a corner of a whole shell n ≥ 1). -/
theorem shell_corners_assembly (k n : ℕ) :
    2 * ((2 * k : ℤ) * (shellCorners n).card - (3 * k) * (wallS3 n).card + (k + 2) * (rayS1 n).card)
      = (2 * k) * (9 * n ^ 2 + 15 * n + 7) + 8 := by
  have hc : (2 : ℤ) * (shellCorners n).card = 9 * n ^ 2 + 33 * n + 20 := by exact_mod_cast card_shellCorners n
  have hw : ((wallS3 n).card : ℤ) = 6 * n + 5 := by exact_mod_cast card_wallS3 n
  have hr : ((rayS1 n).card : ℤ) = 2 := by exact_mod_cast card_rayS1 n
  rw [hw, hr]
  linear_combination (2 * k : ℤ) * hc

/-- **Corners of whole shell 0 (the body)**: the centre O lies in all F cones, E walls and V rays and is counted once:
F c − E w + 2V − 1 = 7F/2 + 3. -/
theorem shell0_corners_assembly (k : ℕ) :
    2 * ((2 * k : ℤ) * (shellCorners 0).card - (3 * k) * (wallS3 0).card + (k + 2) * (rayS1 0).card - 1)
      = (2 * k) * 7 + 6 := by
  have h := shell_corners_assembly k 0
  norm_num at h ⊢
  linarith

end DeltaHepta

#print axioms HeptaPyr.corners_formula
#print axioms DeltaHepta.shell_pieces
#print axioms DeltaHepta.filled_pieces
#print axioms DeltaHepta.card_wall3
#print axioms DeltaHepta.card_wall1
#print axioms DeltaHepta.card_wall2
#print axioms DeltaHepta.card_ray1
#print axioms DeltaHepta.card_ray2
#print axioms DeltaHepta.card_ray3
#print axioms DeltaHepta.filled_corners_assembly
#print axioms DeltaHepta.card_shellCorners
#print axioms DeltaHepta.card_wallS3
#print axioms DeltaHepta.card_wallS1
#print axioms DeltaHepta.card_wallS2
#print axioms DeltaHepta.card_rayS1
#print axioms DeltaHepta.card_rayS2
#print axioms DeltaHepta.card_rayS3
#print axioms DeltaHepta.shell_corners_assembly
#print axioms DeltaHepta.shell0_corners_assembly
