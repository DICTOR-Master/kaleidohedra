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

#print axioms HeptaPyr.solids_formula
#print axioms HeptaPyr.corners_formula
#print axioms HeptaPyr.sites_formula
