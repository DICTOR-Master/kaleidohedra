module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Basic

@[expose] public section

/-!
# The neighbour rule, step 2: the window

Seen from an atom `a`, the atoms at squared distance at most `41` lie in six layers, and their places are fixed by three
Hägg signs: for a lower atom (layer `2k`) the signs `e (k - 2)`, `e (k - 1)`, `e k`; for an upper atom (layer `2k + 1`) the
signs `e (k - 1)`, `e k`, `e (k + 1)`. The steps of the network from `a` are fixed by the same three signs. So the neighbour
rule for every stacking comes down to `2 × 8` statements about explicit sets of places.

* `PL s1 s2 s3`, `PU s1 s2 s3`: the places of the atoms in the six layers, seen from a lower / an upper atom (signs as `±1`).
* `near_lower`, `near_upper`: among the places at squared distance at most `41`, the places of the atoms of the stacking seen
  from `a` are those of `PL` / `PU`.
* `nbrL s1 s2 s3`, `nbrU s1 s2 s3`: the places of the steps of the network, as lists.
* `contact_lower`, `contact_upper`: `ContactStep e a a'` if and only if the place of `a'` seen from `a` is in the list.
* `small_pairs`: the pairs `(x, y)` and heights `C` with `8 (x² - xy + y²) + C² ≤ 41`.
* `rule_lower`, `rule_upper`: the neighbour rule from an atom, given the local statement for its three signs.

With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact
open scoped Pointwise

/-! ## The places of the atoms near an atom -/

/-- The places of the atoms in the six layers around a lower atom; `σ1, σ2, σ3 = ±1` the Hägg signs `e (k - 2)`, `e (k - 1)`,
`e k`. -/
def PL (σ1 σ2 σ3 : ℤ) (r : ℤ × ℤ × ℤ) : Prop :=
  (r.2.2 = -5 ∧ (3 : ℤ) ∣ r.1 + r.2.1 + σ2 + σ1) ∨ (r.2.2 = -4 ∧ (3 : ℤ) ∣ r.1 + r.2.1 + σ2) ∨
  (r.2.2 = -1 ∧ (3 : ℤ) ∣ r.1 + r.2.1 + σ2) ∨ (r.2.2 = 0 ∧ (3 : ℤ) ∣ r.1 + r.2.1) ∨
  (r.2.2 = 3 ∧ (3 : ℤ) ∣ r.1 + r.2.1) ∨ (r.2.2 = 4 ∧ (3 : ℤ) ∣ r.1 + r.2.1 - σ3)

theorem PL_mk (σ1 σ2 σ3 x y C : ℤ) : PL σ1 σ2 σ3 (x, y, C) ↔
    (C = -5 ∧ (3 : ℤ) ∣ x + y + σ2 + σ1) ∨ (C = -4 ∧ (3 : ℤ) ∣ x + y + σ2) ∨
    (C = -1 ∧ (3 : ℤ) ∣ x + y + σ2) ∨ (C = 0 ∧ (3 : ℤ) ∣ x + y) ∨
    (C = 3 ∧ (3 : ℤ) ∣ x + y) ∨ (C = 4 ∧ (3 : ℤ) ∣ x + y - σ3) := Iff.rfl

/-- The places of the atoms in the six layers around an upper atom; `σ1, σ2, σ3 = ±1` the Hägg signs `e (k - 1)`, `e k`,
`e (k + 1)`. -/
def PU (σ1 σ2 σ3 : ℤ) (r : ℤ × ℤ × ℤ) : Prop :=
  (r.2.2 = -4 ∧ (3 : ℤ) ∣ r.1 + r.2.1 + σ1) ∨ (r.2.2 = -3 ∧ (3 : ℤ) ∣ r.1 + r.2.1) ∨
  (r.2.2 = 0 ∧ (3 : ℤ) ∣ r.1 + r.2.1) ∨ (r.2.2 = 1 ∧ (3 : ℤ) ∣ r.1 + r.2.1 - σ2) ∨
  (r.2.2 = 4 ∧ (3 : ℤ) ∣ r.1 + r.2.1 - σ2) ∨ (r.2.2 = 5 ∧ (3 : ℤ) ∣ r.1 + r.2.1 - σ2 - σ3)

theorem PU_mk (σ1 σ2 σ3 x y C : ℤ) : PU σ1 σ2 σ3 (x, y, C) ↔
    (C = -4 ∧ (3 : ℤ) ∣ x + y + σ1) ∨ (C = -3 ∧ (3 : ℤ) ∣ x + y) ∨
    (C = 0 ∧ (3 : ℤ) ∣ x + y) ∨ (C = 1 ∧ (3 : ℤ) ∣ x + y - σ2) ∨
    (C = 4 ∧ (3 : ℤ) ∣ x + y - σ2) ∨ (C = 5 ∧ (3 : ℤ) ∣ x + y - σ2 - σ3) := Iff.rfl

/-- The potential of the six layers around layer `2k`. -/
theorem w_window (e : ℤ → Bool) (k : ℤ) :
    w e (2 * k - 3) = hagg e k - sgn (e (k - 1)) - sgn (e (k - 2)) ∧
    w e (2 * k - 2) = hagg e k - sgn (e (k - 1)) ∧ w e (2 * k - 1) = hagg e k - sgn (e (k - 1)) ∧
    w e (2 * k) = hagg e k ∧ w e (2 * k + 1) = hagg e k ∧ w e (2 * k + 2) = hagg e k + sgn (e k) ∧
    w e (2 * k + 3) = hagg e k + sgn (e k) ∧ w e (2 * k + 4) = hagg e k + sgn (e k) + sgn (e (k + 1)) := by
  have h1 := hagg_succ e k
  have h2 := hagg_succ e (k + 1)
  have h3 := hagg_pred e k
  have h4 := hagg_pred e (k - 1)
  have e1 : (2 * k - 3) / 2 = k - 1 - 1 := by omega
  have e2 : (2 * k - 2) / 2 = k - 1 := by omega
  have e3 : (2 * k - 1) / 2 = k - 1 := by omega
  have e4 : (2 * k) / 2 = k := by omega
  have e5 : (2 * k + 1) / 2 = k := by omega
  have e6 : (2 * k + 2) / 2 = k + 1 := by omega
  have e7 : (2 * k + 3) / 2 = k + 1 := by omega
  have e8 : (2 * k + 4) / 2 = k + 1 + 1 := by omega
  have e9 : k - 1 - 1 = k - 2 := by ring
  unfold w
  rw [e1, e2, e3, e4, e5, e6, e7, e8]
  rw [e9] at h4 ⊢
  refine ⟨by omega, by omega, by omega, rfl, rfl, by omega, by omega, by omega⟩

theorem height_bound {x y C : ℤ} (h : 8 * (x ^ 2 - x * y + y ^ 2) + C ^ 2 ≤ 41) : -6 ≤ C ∧ C ≤ 6 := by
  have hN := norm_nonneg x y
  constructor <;> nlinarith

/-- **The window, lower atom.** Among the places at squared distance at most `41`, the places of the atoms seen from an atom
of layer `2k` are those of `PL`, for the signs `e (k - 2)`, `e (k - 1)`, `e k`. -/
theorem near_lower (e : ℤ → Bool) (k u v : ℤ) (ha : IsAtom e (2 * k, u, v)) (r : ℤ × ℤ × ℤ) (hQ : Qf r ≤ 41) :
    (∃ b, IsAtom e b ∧ rel (2 * k, u, v) b = r) ↔ PL (sgn (e (k - 2))) (sgn (e (k - 1))) (sgn (e k)) r := by
  obtain ⟨hw1, hw2, hw3, hw4, hw5, hw6, -, -⟩ := w_window e k
  simp only [IsAtom] at ha
  constructor
  · rintro ⟨⟨t', u', v'⟩, hb, rfl⟩
    simp only [IsAtom] at hb
    obtain ⟨hC1, hC2⟩ := height_bound hQ
    simp only [rel] at hC1 hC2
    have ht : t' = 2 * k - 3 ∨ t' = 2 * k - 2 ∨ t' = 2 * k - 1 ∨ t' = 2 * k ∨ t' = 2 * k + 1 ∨ t' = 2 * k + 2 := by
      rcases Int.even_or_odd' t' with ⟨q, rfl | rfl⟩ <;> unfold height at hC1 hC2 <;> omega
    simp only [rel]
    rw [PL_mk]
    rcases ht with rfl | rfl | rfl | rfl | rfl | rfl
    · exact Or.inl ⟨by unfold height; omega, by omega⟩
    · exact Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩)
    · exact Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩))
    · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩)))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩))))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨by unfold height; omega, by omega⟩))))
  · obtain ⟨x, y, C⟩ := r
    rw [PL_mk]
    have hrel : ∀ t' : ℤ, height t' - height (2 * k) = C → rel (2 * k, u, v) (t', u + x, v + y) = (x, y, C) := by
      intro t' ht
      simp only [rel, ht, add_sub_cancel_left]
    rintro (⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩)
    · exact ⟨(2 * k - 3, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k - 2, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k - 1, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k + 1, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k + 2, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩

/-- **The window, upper atom.** The same for an atom of layer `2k + 1`, the signs `e (k - 1)`, `e k`, `e (k + 1)`. -/
theorem near_upper (e : ℤ → Bool) (k u v : ℤ) (ha : IsAtom e (2 * k + 1, u, v)) (r : ℤ × ℤ × ℤ) (hQ : Qf r ≤ 41) :
    (∃ b, IsAtom e b ∧ rel (2 * k + 1, u, v) b = r) ↔ PU (sgn (e (k - 1))) (sgn (e k)) (sgn (e (k + 1))) r := by
  obtain ⟨-, -, hw3, hw4, hw5, hw6, hw7, hw8⟩ := w_window e k
  simp only [IsAtom] at ha
  constructor
  · rintro ⟨⟨t', u', v'⟩, hb, rfl⟩
    simp only [IsAtom] at hb
    obtain ⟨hC1, hC2⟩ := height_bound hQ
    simp only [rel] at hC1 hC2
    have ht : t' = 2 * k - 1 ∨ t' = 2 * k ∨ t' = 2 * k + 1 ∨ t' = 2 * k + 2 ∨ t' = 2 * k + 3 ∨ t' = 2 * k + 4 := by
      rcases Int.even_or_odd' t' with ⟨q, rfl | rfl⟩ <;> unfold height at hC1 hC2 <;> omega
    simp only [rel]
    rw [PU_mk]
    rcases ht with rfl | rfl | rfl | rfl | rfl | rfl
    · exact Or.inl ⟨by unfold height; omega, by omega⟩
    · exact Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩)
    · exact Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩))
    · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩)))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, by omega⟩))))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨by unfold height; omega, by omega⟩))))
  · obtain ⟨x, y, C⟩ := r
    rw [PU_mk]
    have hrel : ∀ t' : ℤ, height t' - height (2 * k + 1) = C →
        rel (2 * k + 1, u, v) (t', u + x, v + y) = (x, y, C) := by
      intro t' ht
      simp only [rel, ht, add_sub_cancel_left]
    rintro (⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩)
    · exact ⟨(2 * k - 1, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k + 1, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k + 2, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k + 3, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩
    · exact ⟨(2 * k + 4, u + x, v + y), by simp only [IsAtom]; omega, hrel _ (by unfold height; omega)⟩

/-! ## The pairs of small norm -/

/-- The integer solutions of `8 (x² - xy + y²) + C² ≤ 41`: nineteen pairs `(x, y)`, each with its range of `C`. -/
theorem small_pairs {x y C : ℤ} (h : 8 * (x ^ 2 - x * y + y ^ 2) + C ^ 2 ≤ 41) :
    (x = 0 ∧ y = 0 ∧ -6 ≤ C ∧ C ≤ 6) ∨
    (x = 1 ∧ y = 0 ∧ -5 ≤ C ∧ C ≤ 5) ∨ (x = 0 ∧ y = 1 ∧ -5 ≤ C ∧ C ≤ 5) ∨ (x = -1 ∧ y = -1 ∧ -5 ≤ C ∧ C ≤ 5) ∨
    (x = -1 ∧ y = 0 ∧ -5 ≤ C ∧ C ≤ 5) ∨ (x = 0 ∧ y = -1 ∧ -5 ≤ C ∧ C ≤ 5) ∨ (x = 1 ∧ y = 1 ∧ -5 ≤ C ∧ C ≤ 5) ∨
    (x = 1 ∧ y = -1 ∧ -4 ≤ C ∧ C ≤ 4) ∨ (x = 2 ∧ y = 1 ∧ -4 ≤ C ∧ C ≤ 4) ∨ (x = -1 ∧ y = 1 ∧ -4 ≤ C ∧ C ≤ 4) ∨
    (x = 1 ∧ y = 2 ∧ -4 ≤ C ∧ C ≤ 4) ∨ (x = -2 ∧ y = -1 ∧ -4 ≤ C ∧ C ≤ 4) ∨ (x = -1 ∧ y = -2 ∧ -4 ≤ C ∧ C ≤ 4) ∨
    (x = 2 ∧ y = 0 ∧ -3 ≤ C ∧ C ≤ 3) ∨ (x = 0 ∧ y = 2 ∧ -3 ≤ C ∧ C ≤ 3) ∨ (x = -2 ∧ y = -2 ∧ -3 ≤ C ∧ C ≤ 3) ∨
    (x = -2 ∧ y = 0 ∧ -3 ≤ C ∧ C ≤ 3) ∨ (x = 0 ∧ y = -2 ∧ -3 ≤ C ∧ C ≤ 3) ∨ (x = 2 ∧ y = 2 ∧ -3 ≤ C ∧ C ≤ 3) := by
  have hN := norm_nonneg x y
  have hy1 : y ≤ 2 := by nlinarith [sq_nonneg (2 * x - y), sq_nonneg C]
  have hy2 : -2 ≤ y := by nlinarith [sq_nonneg (2 * x - y), sq_nonneg C]
  have hx1 : x ≤ 2 := by nlinarith [sq_nonneg (2 * y - x), sq_nonneg C]
  have hx2 : -2 ≤ x := by nlinarith [sq_nonneg (2 * y - x), sq_nonneg C]
  obtain ⟨hC1, hC2⟩ := height_bound h
  interval_cases x <;> interval_cases y <;> interval_cases C <;> revert h <;> norm_num

/-! ## The steps of the network from an atom -/

/-- The three sideways displacements of a slanted bond of sign `s`, going up. -/
def tri (s : Bool) : List (ℤ × ℤ) := if s then [(1, 0), (0, 1), (-1, -1)] else [(-1, 0), (0, -1), (1, 1)]

/-- The six neighbours in the layer. -/
def hex6 : List (ℤ × ℤ) := [(1, -1), (2, 1), (-1, 1), (1, 2), (-2, -1), (-1, -2)]

/-- Sideways displacements at the height difference `C`. -/
def atH (C : ℤ) (l : List (ℤ × ℤ)) : List (ℤ × ℤ × ℤ) := l.map (fun d => (d.1, d.2, C))

/-- The places of the steps of the network from a lower atom (signs `e (k - 2)`, `e (k - 1)`, `e k`): six in the layer, the
vertical bond, the three slanted bonds, the c-steps up and down or the h-step down. -/
def nbrL (s1 s2 s3 : Bool) : List (ℤ × ℤ × ℤ) :=
  atH 0 hex6 ++ [(0, 0, 3)] ++ atH (-1) (tri (!s2)) ++ (if s3 = s2 then atH 4 (tri s3) else []) ++
    (if s2 = s1 then atH (-4) (tri (!s2)) else [(0, 0, -5)])

/-- The places of the steps of the network from an upper atom (signs `e (k - 1)`, `e k`, `e (k + 1)`). -/
def nbrU (s1 s2 s3 : Bool) : List (ℤ × ℤ × ℤ) :=
  atH 0 hex6 ++ [(0, 0, -3)] ++ atH 1 (tri s2) ++ (if s3 = s2 then atH 4 (tri s3) else [(0, 0, 5)]) ++
    (if s2 = s1 then atH (-4) (tri (!s2)) else [])

theorem mem_atH (C : ℤ) (l : List (ℤ × ℤ)) (x y C' : ℤ) : (x, y, C') ∈ atH C l ↔ C' = C ∧ (x, y) ∈ l := by
  simp only [atH, List.mem_map, Prod.mk.injEq, Prod.exists]
  constructor
  · rintro ⟨a, b, hab, rfl, rfl, rfl⟩
    exact ⟨rfl, hab⟩
  · rintro ⟨rfl, hab⟩
    exact ⟨x, y, hab, rfl, rfl, rfl⟩

theorem S_one_zero : S Tri negTri 1 0 = Tri := by
  show mink Tri 0 + Tri + mink negTri 0 = Tri
  simp

theorem S_zero_one : S Tri negTri 0 1 = negTri := by
  show mink Tri 0 + (mink negTri 0 + negTri) = negTri
  simp

theorem mem_S_zero (x y : ℤ) : ((x, y) : ℤ × ℤ) ∈ S Tri negTri 0 0 ↔ x = 0 ∧ y = 0 := by
  constructor
  · intro h
    have := eq_zero_of_mem_S_zero Tri negTri h
    exact Prod.mk_eq_zero.mp this
  · rintro ⟨rfl, rfl⟩
    exact zero_mem_S_zero Tri negTri

theorem mem_tri (s : Bool) (x y : ℤ) : (x, y) ∈ tri s ↔ ((x, y) : ℤ × ℤ) ∈ S Tri negTri (upA s) (upB s) := by
  cases s
  · simp [tri, upA, upB, S_zero_one, mem_negTri]
  · simp [tri, upA, upB, S_one_zero, mem_Tri]

theorem mem_tri_not (s : Bool) (x y : ℤ) :
    (x, y) ∈ tri (!s) ↔ ((x, y) : ℤ × ℤ) ∈ S Tri negTri (upB s) (upA s) := by
  cases s
  · simp [tri, upA, upB, S_one_zero, mem_Tri]
  · simp [tri, upA, upB, S_zero_one, mem_negTri]

theorem mem_hex6 (x y : ℤ) : (x, y) ∈ hex6 ↔ ((x, y) : ℤ × ℤ) ∈ Hx ∧ ((x, y) : ℤ × ℤ) ≠ 0 := by
  simp only [hex6, Hx, Finset.mem_add, Tri, negTri, List.mem_cons, List.mem_nil_iff, or_false, Prod.mk.injEq,
    Finset.mem_insert, Finset.mem_singleton, exists_eq_or_imp, exists_eq_left, Prod.mk_add_mk, ne_eq,
    Prod.mk_eq_zero]
  omega

theorem mem_nbrL (s1 s2 s3 : Bool) (x y C : ℤ) : (x, y, C) ∈ nbrL s1 s2 s3 ↔
    (C = 0 ∧ (x, y) ∈ hex6) ∨ (C = 3 ∧ x = 0 ∧ y = 0) ∨ (C = -1 ∧ (x, y) ∈ tri (!s2)) ∨
    (C = 4 ∧ s3 = s2 ∧ (x, y) ∈ tri s3) ∨ (C = -4 ∧ s2 = s1 ∧ (x, y) ∈ tri (!s2)) ∨
    (C = -5 ∧ s2 ≠ s1 ∧ x = 0 ∧ y = 0) := by
  cases s1 <;> cases s2 <;> cases s3 <;> simp [nbrL, mem_atH] <;> tauto

theorem mem_nbrU (s1 s2 s3 : Bool) (x y C : ℤ) : (x, y, C) ∈ nbrU s1 s2 s3 ↔
    (C = 0 ∧ (x, y) ∈ hex6) ∨ (C = -3 ∧ x = 0 ∧ y = 0) ∨ (C = 1 ∧ (x, y) ∈ tri s2) ∨
    (C = 4 ∧ s3 = s2 ∧ (x, y) ∈ tri s3) ∨ (C = 5 ∧ s3 ≠ s2 ∧ x = 0 ∧ y = 0) ∨
    (C = -4 ∧ s2 = s1 ∧ (x, y) ∈ tri (!s2)) := by
  cases s1 <;> cases s2 <;> cases s3 <;> simp [nbrU, mem_atH] <;> tauto

/-- The steps of the network that leave an even layer. -/
theorem bond_lower (e : ℤ → Bool) (k t' : ℤ) (p q : ℕ) (h : Bond e (2 * k) t' p q) :
    (t' = 2 * k + 1 ∧ p = 0 ∧ q = 0) ∨
    (t' = 2 * k - 1 ∧ p = upB (e (k - 1)) ∧ q = upA (e (k - 1))) ∨
    (t' = 2 * k + 2 ∧ e k = e (k - 1) ∧ p = upA (e k) ∧ q = upB (e k)) ∨
    (t' = 2 * k - 2 ∧ e (k - 1) = e (k - 2) ∧ p = upB (e (k - 1)) ∧ q = upA (e (k - 1))) ∨
    (t' = 2 * k - 3 ∧ e (k - 1) ≠ e (k - 2) ∧ p = 0 ∧ q = 0) := by
  have e9 : k - 1 - 1 = k - 2 := by ring
  generalize ht : 2 * k = t at h
  cases h with
  | vertUp j =>
    obtain rfl : j = k := by omega
    exact Or.inl ⟨rfl, rfl, rfl⟩
  | vertDn j => omega
  | bondUp j => omega
  | bondDn j =>
    obtain rfl : j = k - 1 := by omega
    exact Or.inr (Or.inl ⟨by ring, rfl, rfl⟩)
  | cLowUp j hc =>
    obtain rfl : j = k := by omega
    exact Or.inr (Or.inr (Or.inl ⟨rfl, hc, rfl, rfl⟩))
  | cLowDn j hc =>
    obtain rfl : j = k - 1 := by omega
    rw [e9] at hc
    exact Or.inr (Or.inr (Or.inr (Or.inl ⟨by ring, hc, rfl, rfl⟩)))
  | cUppUp j hc => omega
  | cUppDn j hc => omega
  | hUp j hc => omega
  | hDn j hc =>
    obtain rfl : j = k - 1 := by omega
    rw [e9] at hc
    exact Or.inr (Or.inr (Or.inr (Or.inr ⟨by ring, hc, rfl, rfl⟩)))

/-- The steps of the network that leave an odd layer. -/
theorem bond_upper (e : ℤ → Bool) (k t' : ℤ) (p q : ℕ) (h : Bond e (2 * k + 1) t' p q) :
    (t' = 2 * k ∧ p = 0 ∧ q = 0) ∨
    (t' = 2 * k + 2 ∧ p = upA (e k) ∧ q = upB (e k)) ∨
    (t' = 2 * k + 3 ∧ e (k + 1) = e k ∧ p = upA (e (k + 1)) ∧ q = upB (e (k + 1))) ∨
    (t' = 2 * k - 1 ∧ e k = e (k - 1) ∧ p = upB (e k) ∧ q = upA (e k)) ∨
    (t' = 2 * k + 4 ∧ e (k + 1) ≠ e k ∧ p = 0 ∧ q = 0) := by
  have e9 : k + 1 - 1 = k := by ring
  generalize ht : 2 * k + 1 = t at h
  cases h with
  | vertUp j => omega
  | vertDn j =>
    obtain rfl : j = k := by omega
    exact Or.inl ⟨rfl, rfl, rfl⟩
  | bondUp j =>
    obtain rfl : j = k := by omega
    exact Or.inr (Or.inl ⟨rfl, rfl, rfl⟩)
  | bondDn j => omega
  | cLowUp j hc => omega
  | cLowDn j hc => omega
  | cUppUp j hc =>
    obtain rfl : j = k + 1 := by omega
    rw [e9] at hc
    exact Or.inr (Or.inr (Or.inl ⟨by ring, hc, rfl, rfl⟩))
  | cUppDn j hc =>
    obtain rfl : j = k := by omega
    exact Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, hc, rfl, rfl⟩)))
  | hUp j hc =>
    obtain rfl : j = k + 1 := by omega
    rw [e9] at hc
    exact Or.inr (Or.inr (Or.inr (Or.inr ⟨by ring, hc, rfl, rfl⟩)))
  | hDn j hc => omega

/-- **The steps of the network from a lower atom**, as places. -/
theorem contact_lower (e : ℤ → Bool) (k u v : ℤ) (a' : ℤ × ℤ × ℤ) :
    ContactStep e (2 * k, u, v) a' ↔ rel (2 * k, u, v) a' ∈ nbrL (e (k - 2)) (e (k - 1)) (e k) := by
  obtain ⟨t', u', v'⟩ := a'
  have e9 : k - 1 - 1 = k - 2 := by ring
  rw [rel, mem_nbrL]
  simp only [ContactStep, Prod.mk_sub_mk]
  constructor
  · rintro (⟨h1, h2, h3⟩ | ⟨p, q, hb, hS⟩)
    · have h1' : t' = 2 * k := h1
      subst h1'
      exact Or.inl ⟨by ring, (mem_hex6 _ _).mpr ⟨h2, h3⟩⟩
    · rcases bond_lower e k t' p q hb with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, hc, rfl, rfl⟩ |
        ⟨rfl, hc, rfl, rfl⟩ | ⟨rfl, hc, rfl, rfl⟩
      · exact Or.inr (Or.inl ⟨by unfold height; omega, (mem_S_zero _ _).mp hS⟩)
      · exact Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, (mem_tri_not _ _ _).mpr hS⟩))
      · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, hc, (mem_tri _ _ _).mpr hS⟩)))
      · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, hc, (mem_tri_not _ _ _).mpr hS⟩))))
      · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨by unfold height; omega, hc, (mem_S_zero _ _).mp hS⟩))))
  · rintro (⟨hC, hh⟩ | ⟨hC, hx, hy⟩ | ⟨hC, hh⟩ | ⟨hC, hc, hh⟩ | ⟨hC, hc, hh⟩ | ⟨hC, hc, hx, hy⟩)
    · have ht : t' = 2 * k := by
        unfold height at hC
        omega
      exact Or.inl ⟨ht, ((mem_hex6 _ _).mp hh).1, ((mem_hex6 _ _).mp hh).2⟩
    · have ht : t' = 2 * k + 1 := by
        unfold height at hC
        omega
      subst ht
      exact Or.inr ⟨0, 0, Bond.vertUp k, (mem_S_zero _ _).mpr ⟨hx, hy⟩⟩
    · have ht : t' = 2 * k - 1 := by
        unfold height at hC
        omega
      subst ht
      have hb := Bond.bondDn (e := e) (k - 1)
      rw [show 2 * (k - 1) + 2 = 2 * k by ring, show 2 * (k - 1) + 1 = 2 * k - 1 by ring] at hb
      exact Or.inr ⟨_, _, hb, (mem_tri_not _ _ _).mp hh⟩
    · have ht : t' = 2 * k + 2 := by
        unfold height at hC
        omega
      subst ht
      exact Or.inr ⟨_, _, Bond.cLowUp k hc, (mem_tri _ _ _).mp hh⟩
    · have ht : t' = 2 * k - 2 := by
        unfold height at hC
        omega
      subst ht
      have hb := Bond.cLowDn (e := e) (k - 1) (by rw [e9]; exact hc)
      rw [show 2 * (k - 1) + 2 = 2 * k by ring, show 2 * (k - 1) = 2 * k - 2 by ring] at hb
      exact Or.inr ⟨_, _, hb, (mem_tri_not _ _ _).mp hh⟩
    · have ht : t' = 2 * k - 3 := by
        unfold height at hC
        omega
      subst ht
      have hb := Bond.hDn (e := e) (k - 1) (by rw [e9]; exact hc)
      rw [show 2 * (k - 1) + 2 = 2 * k by ring, show 2 * (k - 1) - 1 = 2 * k - 3 by ring] at hb
      exact Or.inr ⟨0, 0, hb, (mem_S_zero _ _).mpr ⟨hx, hy⟩⟩

/-- **The steps of the network from an upper atom**, as places. -/
theorem contact_upper (e : ℤ → Bool) (k u v : ℤ) (a' : ℤ × ℤ × ℤ) :
    ContactStep e (2 * k + 1, u, v) a' ↔ rel (2 * k + 1, u, v) a' ∈ nbrU (e (k - 1)) (e k) (e (k + 1)) := by
  obtain ⟨t', u', v'⟩ := a'
  have e9 : k + 1 - 1 = k := by ring
  rw [rel, mem_nbrU]
  simp only [ContactStep, Prod.mk_sub_mk]
  constructor
  · rintro (⟨h1, h2, h3⟩ | ⟨p, q, hb, hS⟩)
    · have h1' : t' = 2 * k + 1 := h1
      subst h1'
      exact Or.inl ⟨by ring, (mem_hex6 _ _).mpr ⟨h2, h3⟩⟩
    · rcases bond_upper e k t' p q hb with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, hc, rfl, rfl⟩ |
        ⟨rfl, hc, rfl, rfl⟩ | ⟨rfl, hc, rfl, rfl⟩
      · exact Or.inr (Or.inl ⟨by unfold height; omega, (mem_S_zero _ _).mp hS⟩)
      · exact Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, (mem_tri _ _ _).mpr hS⟩))
      · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, hc, (mem_tri _ _ _).mpr hS⟩)))
      · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨by unfold height; omega, hc, (mem_tri_not _ _ _).mpr hS⟩))))
      · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨by unfold height; omega, hc, (mem_S_zero _ _).mp hS⟩))))
  · rintro (⟨hC, hh⟩ | ⟨hC, hx, hy⟩ | ⟨hC, hh⟩ | ⟨hC, hc, hh⟩ | ⟨hC, hc, hx, hy⟩ | ⟨hC, hc, hh⟩)
    · have ht : t' = 2 * k + 1 := by
        unfold height at hC
        omega
      exact Or.inl ⟨ht, ((mem_hex6 _ _).mp hh).1, ((mem_hex6 _ _).mp hh).2⟩
    · have ht : t' = 2 * k := by
        unfold height at hC
        omega
      subst ht
      exact Or.inr ⟨0, 0, Bond.vertDn k, (mem_S_zero _ _).mpr ⟨hx, hy⟩⟩
    · have ht : t' = 2 * k + 2 := by
        unfold height at hC
        omega
      subst ht
      exact Or.inr ⟨_, _, Bond.bondUp k, (mem_tri _ _ _).mp hh⟩
    · have ht : t' = 2 * k + 3 := by
        unfold height at hC
        omega
      subst ht
      have hb := Bond.cUppUp (e := e) (k + 1) (by rw [e9]; exact hc)
      rw [show 2 * (k + 1) - 1 = 2 * k + 1 by ring, show 2 * (k + 1) + 1 = 2 * k + 3 by ring] at hb
      exact Or.inr ⟨_, _, hb, (mem_tri _ _ _).mp hh⟩
    · have ht : t' = 2 * k + 4 := by
        unfold height at hC
        omega
      subst ht
      have hb := Bond.hUp (e := e) (k + 1) (by rw [e9]; exact hc)
      rw [show 2 * (k + 1) - 1 = 2 * k + 1 by ring, show 2 * (k + 1) + 2 = 2 * k + 4 by ring] at hb
      exact Or.inr ⟨0, 0, hb, (mem_S_zero _ _).mpr ⟨hx, hy⟩⟩
    · have ht : t' = 2 * k - 1 := by
        unfold height at hC
        omega
      subst ht
      exact Or.inr ⟨_, _, Bond.cUppDn k hc, (mem_tri_not _ _ _).mp hh⟩

/-! ## The reduction -/

/-- **The neighbour rule from a lower atom**, given the local statement for its three signs. -/
theorem rule_lower (e : ℤ → Bool) (k u v : ℤ) (ha : IsAtom e (2 * k, u, v))
    (hloc : ∀ r, TouchN (PL (sgn (e (k - 2))) (sgn (e (k - 1))) (sgn (e k))) r ↔
      r ∈ nbrL (e (k - 2)) (e (k - 1)) (e k)) (a' : ℤ × ℤ × ℤ) :
    CellsTouch e (2 * k, u, v) a' ↔ ContactStep e (2 * k, u, v) a' := by
  rw [touch_iff e _ _ ha, contact_lower, TouchN_congr (fun r hQ => near_lower e k u v ha r hQ), hloc]

/-- **The neighbour rule from an upper atom**, given the local statement for its three signs. -/
theorem rule_upper (e : ℤ → Bool) (k u v : ℤ) (ha : IsAtom e (2 * k + 1, u, v))
    (hloc : ∀ r, TouchN (PU (sgn (e (k - 1))) (sgn (e k)) (sgn (e (k + 1)))) r ↔
      r ∈ nbrU (e (k - 1)) (e k) (e (k + 1))) (a' : ℤ × ℤ × ℤ) :
    CellsTouch e (2 * k + 1, u, v) a' ↔ ContactStep e (2 * k + 1, u, v) a' := by
  rw [touch_iff e _ _ ha, contact_upper, TouchN_congr (fun r hQ => near_upper e k u v ha r hQ), hloc]

/-- **The reduction**: the neighbour rule for every stacking follows from the sixteen local statements (a lower or an upper
atom; three Hägg signs). -/
theorem rule_of_local
    (hL : ∀ s1 s2 s3 : Bool, ∀ r, TouchN (PL (sgn s1) (sgn s2) (sgn s3)) r ↔ r ∈ nbrL s1 s2 s3)
    (hU : ∀ s1 s2 s3 : Bool, ∀ r, TouchN (PU (sgn s1) (sgn s2) (sgn s3)) r ↔ r ∈ nbrU s1 s2 s3)
    (e : ℤ → Bool) : NeighbourRule e := by
  rintro ⟨t, u, v⟩ a' ha
  rcases Int.even_or_odd' t with ⟨k, rfl | rfl⟩
  · exact rule_lower e k u v ha (hL _ _ _) a'
  · exact rule_upper e k u v ha (hU _ _ _) a'

end StackingGeometry
