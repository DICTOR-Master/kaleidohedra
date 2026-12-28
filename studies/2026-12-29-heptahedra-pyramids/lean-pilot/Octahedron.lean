/-
The octahedron of DICTO's heptahedra (two square pyramids of turned pairs, base to base): solids, corners and copper
sites, for every n. 29 Dec 2026. The counts of PROOFS.md, Section 5, proved here in the frame of SquarePyramid.lean.

Frame and pieces: exactly as in SquarePyramid.lean (moved piece U at (i, b, c): corners (2i + 2 - o1, 2b + o2, 2c + o3);
turned piece D: (2i + o1, 2b + 2 - o2, 2c + 2 - o3)). Positions of the octahedron with n = m + 1 layers from centre to
tip: (i, b, c) in [0, m]³ with i ≤ b + c ≤ i + m (a cube cut by two planes; the level b + c is a square of positions that
grows to side m + 1 and shrinks again); U and D at every position. scripts/lean_frame_checks.py checks that the brief's
octahedron, moved into this frame, is exactly this (positions, corner lists, site lists), n = 1..12.

Main results: solids_formula, corners_formula, sites_formula.  With Claude (Anthropic).
-/
import Mathlib
open Finset

namespace HeptaOct

abbrev P3 := ℕ × ℕ × ℕ

/-! ### The body -/

/-- positions: i, b, c ≤ m and i ≤ b + c ≤ i + m -/
def W (m : ℕ) : Finset P3 :=
  ((range (m + 1)) ×ˢ (range (m + 1)) ×ˢ (range (m + 1))).filter (fun p => p.1 ≤ p.2.1 + p.2.2 ∧ p.2.1 + p.2.2 ≤ p.1 + m)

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

/-- all corners of the octahedron with n = m + 1 -/
def octCorners (m : ℕ) : Finset P3 := (W m).biUnion cornersU ∪ (W m).biUnion cornersD

/-- all copper sites of the octahedron with n = m + 1 -/
def octSites (m : ℕ) : Finset P3 := octCorners m ∪ ((W m).biUnion longU ∪ (W m).biUnion longD)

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

theorem mem_W {m : ℕ} {p : P3} : p ∈ W m ↔
    p.1 ≤ m ∧ p.2.1 ≤ m ∧ p.2.2 ≤ m ∧ p.1 ≤ p.2.1 + p.2.2 ∧ p.2.1 + p.2.2 ≤ p.1 + m := by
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

/-! ### Turning a slab over -/

/-- the point reflection (a, b, c) ↦ (A - a, B - b, C - c) -/
def rf (A B C : ℕ) (p : P3) : P3 := (A - p.1, B - p.2.1, C - p.2.2)

theorem mem_rfGs {k d A B C a b c : ℕ} (hA : k + d ≤ A + 1) (hB : k ≤ B) (hC : k ≤ C) :
    (a, b, c) ∈ (Gs k d).image (rf A B C) ↔
      a ≤ A ∧ b ≤ B ∧ c ≤ C ∧ B + C ≤ k + b + c ∧ A + b + c < B + C + d + a := by
  simp only [mem_image, rf, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a', b', c', h, rfl, rfl, rfl⟩; rw [mem_Gs] at h; omega
  · intro h; exact ⟨A - a, B - b, C - c, by rw [mem_Gs]; omega, by omega, by omega, by omega⟩

theorem card_rfGs {k d A B C : ℕ} (hA : k + d ≤ A + 1) (hB : k ≤ B) (hC : k ≤ C) :
    ((Gs k d).image (rf A B C)).card = (Gs k d).card := by
  apply Finset.card_image_of_injOn
  rintro ⟨a, b, c⟩ h1 ⟨a', b', c'⟩ h2 h
  rw [Finset.mem_coe, mem_Gs] at h1 h2
  simp only [rf, Prod.mk.injEq] at h ⊢; omega

/-! ### The regions (halved coordinates): a slab, a middle level, the slab turned over -/

/-- tips and cut corners -/
def Ereg (m : ℕ) : Finset P3 :=
  Gs m 2 ∪ Lv (m + 1) 0 (m + 2) 0 (m + 2) ∪ (Gs m 2).image (rf (m + 1) (m + 1) (m + 1))
/-- hexagon corners, first entry odd -/
def H1 (m : ℕ) : Finset P3 := Gs m 0 ∪ Lv (m + 1) 0 (m + 2) 0 (m + 1) ∪ (Gs m 0).image (rf m (m + 1) (m + 1))
/-- hexagon corners, second entry odd; third entry odd: the same with the last two entries exchanged -/
def H2 (m : ℕ) : Finset P3 := Gs m 1 ∪ (Gs m 1).image (rf (m + 1) m (m + 1))
def H3 (m : ℕ) : Finset P3 := (H2 m).image sw
/-- hexagon corners and long-edge sites, by odd entry -/
def S1 (m : ℕ) : Finset P3 := Gs m 1 ∪ Lv (m + 1) 0 (m + 2) 0 (m + 1) ∪ (Gs m 1).image (rf m (m + 1) (m + 1))
def S2 (m : ℕ) : Finset P3 := Gs m 2 ∪ (Gs m 2).image (rf (m + 1) m (m + 1))
def S3 (m : ℕ) : Finset P3 := (S2 m).image sw

theorem mem_Ereg {m a b c : ℕ} : (a, b, c) ∈ Ereg m ↔
    (b + c ≤ m ∧ a < b + c + 2) ∨ (a ≤ m + 1 ∧ b ≤ m + 1 ∧ b + c = m + 1) ∨
      (a ≤ m + 1 ∧ b ≤ m + 1 ∧ c ≤ m + 1 ∧ m + 2 ≤ b + c ∧ b + c < m + 3 + a) := by
  rw [Ereg, mem_union, mem_union, mem_Gs, mem_Lv,
    mem_rfGs (k := m) (d := 2) (A := m + 1) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)]
  omega
theorem mem_H1 {m a b c : ℕ} : (a, b, c) ∈ H1 m ↔
    (b + c ≤ m ∧ a < b + c) ∨ (a ≤ m ∧ b ≤ m + 1 ∧ b + c = m + 1) ∨
      (a ≤ m ∧ b ≤ m + 1 ∧ c ≤ m + 1 ∧ m + 2 ≤ b + c ∧ b + c < m + 2 + a) := by
  rw [H1, mem_union, mem_union, mem_Gs, mem_Lv,
    mem_rfGs (k := m) (d := 0) (A := m) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)]
  omega
theorem mem_H2 {m a b c : ℕ} : (a, b, c) ∈ H2 m ↔
    (b + c ≤ m ∧ a ≤ b + c) ∨ (a ≤ m + 1 ∧ b ≤ m ∧ c ≤ m + 1 ∧ m + 1 ≤ b + c ∧ b + c ≤ m + a) := by
  rw [H2, mem_union, mem_Gs,
    mem_rfGs (k := m) (d := 1) (A := m + 1) (B := m) (C := m + 1) (by omega) (by omega) (by omega)]
  omega
theorem mem_H3 {m a b c : ℕ} : (a, b, c) ∈ H3 m ↔
    (c + b ≤ m ∧ a ≤ c + b) ∨ (a ≤ m + 1 ∧ c ≤ m ∧ b ≤ m + 1 ∧ m + 1 ≤ c + b ∧ c + b ≤ m + a) := by
  rw [H3, mem_sw, mem_H2]
theorem mem_S1 {m a b c : ℕ} : (a, b, c) ∈ S1 m ↔
    (b + c ≤ m ∧ a ≤ b + c) ∨ (a ≤ m ∧ b ≤ m + 1 ∧ b + c = m + 1) ∨
      (a ≤ m ∧ b ≤ m + 1 ∧ c ≤ m + 1 ∧ m + 2 ≤ b + c ∧ b + c ≤ m + 2 + a) := by
  rw [S1, mem_union, mem_union, mem_Gs, mem_Lv,
    mem_rfGs (k := m) (d := 1) (A := m) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)]
  omega
theorem mem_S2 {m a b c : ℕ} : (a, b, c) ∈ S2 m ↔
    (b + c ≤ m ∧ a ≤ b + c + 1) ∨ (a ≤ m + 1 ∧ b ≤ m ∧ c ≤ m + 1 ∧ m + 1 ≤ b + c ∧ b + c ≤ m + 1 + a) := by
  rw [S2, mem_union, mem_Gs,
    mem_rfGs (k := m) (d := 2) (A := m + 1) (B := m) (C := m + 1) (by omega) (by omega) (by omega)]
  omega
theorem mem_S3 {m a b c : ℕ} : (a, b, c) ∈ S3 m ↔
    (c + b ≤ m ∧ a ≤ c + b + 1) ∨ (a ≤ m + 1 ∧ c ≤ m ∧ b ≤ m + 1 ∧ m + 1 ≤ c + b ∧ c + b ≤ m + 1 + a) := by
  rw [S3, mem_sw, mem_S2]

/-! ### The corner set and the site set -/

set_option maxHeartbeats 4000000 in
theorem mem_octCorners {m x y z : ℕ} : (x, y, z) ∈ octCorners m ↔
    (x, y, z) ∈ (Ereg m).image dbl ∨ (x, y, z) ∈ (H1 m).image odd1 ∨ (x, y, z) ∈ (H2 m).image odd2 ∨
      (x, y, z) ∈ (H3 m).image odd3 := by
  rw [mem_dbl, mem_odd1, mem_odd2, mem_odd3, mem_Ereg, mem_H1, mem_H2, mem_H3]
  simp only [octCorners, cornersU, cornersD, mem_union, mem_biUnion, mem_W, mem_insert, mem_singleton, Prod.mk.injEq,
    Prod.exists]
  constructor
  · rintro (⟨a, b, c, h, hh⟩ | ⟨a, b, c, h, hh⟩) <;>
      rcases hh with h' | h' | h' | h' | h' | h' | h' | h' | h' | h' <;>
      (obtain ⟨rfl, rfl, rfl⟩ := h'; omega)
  · rintro (⟨hx, hy, hz, h | h | h⟩ | ⟨hx, hy, hz, h | h | h⟩ | ⟨hx, hy, hz, h | h⟩ | ⟨hx, hy, hz, h | h⟩)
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
    · by_cases h0 : y / 2 + z / 2 ≤ m + 1 + x / 2
      · wit (x / 2 - 1) (y / 2 - 1) (z / 2 - 1)
      · wit (x / 2) (y / 2 - 1) (z / 2 - 1)
    · by_cases hy1 : 1 ≤ y / 2
      · wit (x / 2) (y / 2 - 1) (z / 2)
      · wit (x / 2) (y / 2) (z / 2 - 1)
    · by_cases hy1 : 1 ≤ y / 2
      · wit (x / 2) (y / 2 - 1) (z / 2)
      · wit (x / 2) (y / 2) (z / 2 - 1)
    · by_cases hy1 : y / 2 ≤ m
      · wit (x / 2) (y / 2) (z / 2 - 1)
      · wit (x / 2) (y / 2 - 1) (z / 2)
    · wit (x / 2) (y / 2) (z / 2)
    · wit (x / 2 - 1) (y / 2) (z / 2 - 1)
    · wit (x / 2) (y / 2) (z / 2)
    · wit (x / 2 - 1) (y / 2 - 1) (z / 2)

set_option maxHeartbeats 4000000 in
theorem mem_octSites {m x y z : ℕ} : (x, y, z) ∈ octSites m ↔
    (x, y, z) ∈ (Ereg m).image dbl ∨ (x, y, z) ∈ (S1 m).image odd1 ∨ (x, y, z) ∈ (S2 m).image odd2 ∨
      (x, y, z) ∈ (S3 m).image odd3 := by
  rw [octSites, mem_union, mem_octCorners, mem_dbl, mem_odd1, mem_odd2, mem_odd3, mem_odd1, mem_odd2, mem_odd3,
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
    · by_cases h0 : (y / 2 + z / 2 ≤ m ∧ x / 2 < y / 2 + z / 2) ∨ (x / 2 ≤ m ∧ y / 2 ≤ m + 1 ∧ y / 2 + z / 2 = m + 1) ∨
          (x / 2 ≤ m ∧ y / 2 ≤ m + 1 ∧ z / 2 ≤ m + 1 ∧ m + 2 ≤ y / 2 + z / 2 ∧ y / 2 + z / 2 < m + 2 + x / 2)
      · left; right; left; exact ⟨hx, hy, hz, h0⟩
      · right
        by_cases h1 : y / 2 + z / 2 ≤ m
        · wit (x / 2) (y / 2) (z / 2)
        · wit (x / 2) (y / 2 - 1) (z / 2 - 1)
    · by_cases h0 : (y / 2 + z / 2 ≤ m ∧ x / 2 ≤ y / 2 + z / 2) ∨
          (x / 2 ≤ m + 1 ∧ y / 2 ≤ m ∧ z / 2 ≤ m + 1 ∧ m + 1 ≤ y / 2 + z / 2 ∧ y / 2 + z / 2 ≤ m + x / 2)
      · left; right; right; left; exact ⟨hx, hy, hz, h0⟩
      · right
        by_cases h1 : y / 2 + z / 2 ≤ m
        · wit (x / 2 - 1) (y / 2) (z / 2)
        · wit (x / 2) (y / 2) (z / 2 - 1)
    · by_cases h0 : (z / 2 + y / 2 ≤ m ∧ x / 2 ≤ z / 2 + y / 2) ∨
          (x / 2 ≤ m + 1 ∧ z / 2 ≤ m ∧ y / 2 ≤ m + 1 ∧ m + 1 ≤ z / 2 + y / 2 ∧ z / 2 + y / 2 ≤ m + x / 2)
      · left; right; right; right; exact ⟨hx, hy, hz, h0⟩
      · right
        by_cases h1 : y / 2 + z / 2 ≤ m
        · wit (x / 2 - 1) (y / 2) (z / 2)
        · wit (x / 2) (y / 2 - 1) (z / 2)

theorem octCorners_eq (m : ℕ) :
    octCorners m = (Ereg m).image dbl ∪ (H1 m).image odd1 ∪ (H2 m).image odd2 ∪ (H3 m).image odd3 := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_octCorners, or_assoc]

theorem octSites_eq (m : ℕ) :
    octSites m = (Ereg m).image dbl ∪ (S1 m).image odd1 ∪ (S2 m).image odd2 ∪ (S3 m).image odd3 := by
  ext ⟨x, y, z⟩; simp only [mem_union, mem_octSites, or_assoc]

/-! ### Cardinalities -/

theorem card_Ereg (m : ℕ) : (Ereg m).card = 2 * (Gs m 2).card + (m + 2) * (m + 2) := by
  rw [Ereg, card_union_disj, card_union_disj, card_Lv (by omega),
    card_rfGs (k := m) (d := 2) (A := m + 1) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)]
  · ring
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega
  · rintro ⟨a, b, c⟩ h1 h2
    rw [mem_union, mem_Gs, mem_Lv] at h1
    rw [mem_rfGs (k := m) (d := 2) (A := m + 1) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)] at h2
    omega

theorem card_H1 (m : ℕ) : (H1 m).card = 2 * (Gs m 0).card + (m + 2) * (m + 1) := by
  rw [H1, card_union_disj, card_union_disj, card_Lv (by omega),
    card_rfGs (k := m) (d := 0) (A := m) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)]
  · ring
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega
  · rintro ⟨a, b, c⟩ h1 h2
    rw [mem_union, mem_Gs, mem_Lv] at h1
    rw [mem_rfGs (k := m) (d := 0) (A := m) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)] at h2
    omega

theorem card_H2 (m : ℕ) : (H2 m).card = 2 * (Gs m 1).card := by
  rw [H2, card_union_disj,
    card_rfGs (k := m) (d := 1) (A := m + 1) (B := m) (C := m + 1) (by omega) (by omega) (by omega)]
  · ring
  · rintro ⟨a, b, c⟩ h1 h2
    rw [mem_Gs] at h1
    rw [mem_rfGs (k := m) (d := 1) (A := m + 1) (B := m) (C := m + 1) (by omega) (by omega) (by omega)] at h2
    omega

theorem card_S1 (m : ℕ) : (S1 m).card = 2 * (Gs m 1).card + (m + 2) * (m + 1) := by
  rw [S1, card_union_disj, card_union_disj, card_Lv (by omega),
    card_rfGs (k := m) (d := 1) (A := m) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)]
  · ring
  · rintro ⟨a, b, c⟩ h1 h2; rw [mem_Gs] at h1; rw [mem_Lv] at h2; omega
  · rintro ⟨a, b, c⟩ h1 h2
    rw [mem_union, mem_Gs, mem_Lv] at h1
    rw [mem_rfGs (k := m) (d := 1) (A := m) (B := m + 1) (C := m + 1) (by omega) (by omega) (by omega)] at h2
    omega

theorem card_S2 (m : ℕ) : (S2 m).card = 2 * (Gs m 2).card := by
  rw [S2, card_union_disj,
    card_rfGs (k := m) (d := 2) (A := m + 1) (B := m) (C := m + 1) (by omega) (by omega) (by omega)]
  · ring
  · rintro ⟨a, b, c⟩ h1 h2
    rw [mem_Gs] at h1
    rw [mem_rfGs (k := m) (d := 2) (A := m + 1) (B := m) (C := m + 1) (by omega) (by omega) (by omega)] at h2
    omega

theorem card_four {A B C D : Finset P3} :
    (A.image dbl ∪ B.image odd1 ∪ C.image odd2 ∪ D.image odd3).card = A.card + B.card + C.card + D.card := by
  rw [card_union_disj, card_union_disj, card_union_disj, card_image_of_injective _ dbl_inj,
    card_image_of_injective _ odd1_inj, card_image_of_injective _ odd2_inj, card_image_of_injective _ odd3_inj]
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_dbl] at h1; rw [mem_odd1] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_dbl, mem_odd1] at h1; rw [mem_odd2] at h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_dbl, mem_odd1, mem_odd2] at h1; rw [mem_odd3] at h2; omega

/-- the positions: the slab b + c ≤ m, and the slab b + c ≤ m - 1 turned over -/
theorem card_W (m : ℕ) : 3 * (W m).card = (m + 1) * (2 * (m + 1) ^ 2 + 1) := by
  cases m with
  | zero =>
    have e : W 0 = Gs 0 1 := by
      ext ⟨a, b, c⟩; simp only [mem_W, mem_Gs]; omega
    rw [e]; nlinarith [card_Gs 0 1]
  | succ k =>
    have e : W (k + 1) = Gs (k + 1) 1 ∪ (Gs k 1).image (rf (k + 1) (k + 1) (k + 1)) := by
      ext ⟨a, b, c⟩
      rw [mem_union, mem_W, mem_Gs,
        mem_rfGs (k := k) (d := 1) (A := k + 1) (B := k + 1) (C := k + 1) (by omega) (by omega) (by omega)]
      dsimp only; omega
    rw [e, card_union_disj,
      card_rfGs (k := k) (d := 1) (A := k + 1) (B := k + 1) (C := k + 1) (by omega) (by omega) (by omega)]
    · nlinarith [card_Gs (k + 1) 1, card_Gs k 1]
    · rintro ⟨a, b, c⟩ h1 h2
      rw [mem_Gs] at h1
      rw [mem_rfGs (k := k) (d := 1) (A := k + 1) (B := k + 1) (C := k + 1) (by omega) (by omega) (by omega)] at h2
      omega

/-! ### The three formulas (n = m + 1) -/

/-- Solids: a moved and a turned piece at every position; twice the octahedral number, 2n(2n² + 1)/3. -/
theorem solids_formula (m : ℕ) : 3 * ((W m).card + (W m).card) = 2 * (m + 1) * (2 * (m + 1) ^ 2 + 1) := by
  nlinarith [card_W m]

/-- Corners of the octahedron, n = m + 1: (n+1)(2n+1)(4n+3)/3, the square pyramidal number P(2n + 1). -/
theorem corners_formula (m : ℕ) :
    3 * (octCorners m).card = (m + 2) * (2 * (m + 1) + 1) * (4 * (m + 1) + 3) := by
  rw [octCorners_eq, card_four, card_Ereg, card_H1, card_H2, H3, card_image_of_injective _ sw_inj, card_H2]
  nlinarith [card_Gs m 2, card_Gs m 0, card_Gs m 1]

/-- The same number as a square pyramidal number: 6 * corners = N(N+1)(2N+1) with N = 2n + 1 = 2m + 3. -/
theorem corners_eq_pyramidal (m : ℕ) :
    6 * (octCorners m).card = (2 * m + 3) * (2 * m + 3 + 1) * (2 * (2 * m + 3) + 1) := by
  nlinarith [corners_formula m]

/-- Copper sites of the octahedron, n = m + 1: (n+1)(8n² + 19n + 3)/3. -/
theorem sites_formula (m : ℕ) :
    3 * (octSites m).card = (m + 2) * (8 * (m + 1) ^ 2 + 19 * (m + 1) + 3) := by
  rw [octSites_eq, card_four, card_Ereg, card_S1, card_S2, S3, card_image_of_injective _ sw_inj, card_S2]
  nlinarith [card_Gs m 2, card_Gs m 1]

end HeptaOct

#print axioms HeptaOct.solids_formula
#print axioms HeptaOct.corners_formula
#print axioms HeptaOct.corners_eq_pyramidal
#print axioms HeptaOct.sites_formula
