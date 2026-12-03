module

public import Mathlib
public import DictoStacking.Bonds

@[expose] public section

/-!
# Whole shared hexagons and corners in pairs at one hexagonal plane (paper #127, Theorem 2 (b), (c): the local checks)

Same scaled coordinates as `Bonds` (×6): the tiling turned at the plane `s = 0`, cores `inTh`. A core's kind is read from its `s`:
below the plane `s ≡ 15 (mod 24)` H, `s ≡ 9` HI; above, `s ≡ 15` turned H, `s ≡ 9` turned HI. Every core of a kind has the same
offsets from its centre: its 12 vertices (`Off`, a truncated tetrahedron) and the 4 corners of its small tetrahedron (`Sm`, the
heptahedron's kept corner `O` and the three points `Xᵢ/3`). HI offsets are the H offsets negated (point reflection), turned offsets
are the 60° turn `R` of them (exact integers at this scale).

* `hexagons_h`: across every bond `v` of every core `e`, the six vertices of `e` facing `v` are the six vertices of `e + v` facing
  `-v`: bonded cores share a whole hexagon (also across the turned plane).
* `corners_h`: every corner of every small tetrahedron is a corner of exactly one other small tetrahedron, at a listed offset
  (`Pairs`): it exists, and among all cores whose small tetrahedron could have that corner, only `e` and that one do.

With Claude (Anthropic).
-/

namespace DictoBonds

def OH : List Z3 := [(-9, -3, -3), (-9, 3, 3), (-3, -9, -3), (-3, -3, -9), (-3, 3, 9), (-3, 9, 3), (3, -9, 3), (3, -3, 9), (3, 3, -9), (3, 9, -3), (9, -3, 3), (9, 3, -3)]
def OHI : List Z3 := [(9, 3, 3), (9, -3, -3), (3, 9, 3), (3, 3, 9), (3, -3, -9), (3, -9, -3), (-3, 9, -3), (-3, 3, -9), (-3, -3, 9), (-3, -9, 3), (-9, 3, -3), (-9, -3, 3)]
def OTH : List Z3 := [(-5, 5, -7), (-7, 7, 1), (-3, -3, -9), (3, 3, -9), (-7, 1, 7), (-1, 7, 7), (-3, -9, -3), (-5, -7, 5), (9, 3, -3), (7, 5, 5), (3, -9, 3), (9, -3, 3)]
def OTHI : List Z3 := [(5, -5, 7), (7, -7, -1), (3, 3, 9), (-3, -3, 9), (7, -1, -7), (1, -7, -7), (3, 9, 3), (5, 7, -5), (-9, -3, 3), (-7, -5, -5), (-3, 9, -3), (-9, 3, -3)]
def SH : List Z3 := [(-9, -9, -9), (-3, -3, -9), (-3, -9, -3), (-9, -3, -3)]
def SHI : List Z3 := [(9, 9, 9), (3, 3, 9), (3, 9, 3), (9, 3, 3)]
def STH : List Z3 := [(-3, 3, -15), (3, 3, -9), (-3, -3, -9), (-5, 5, -7)]
def STHI : List Z3 := [(3, -3, 15), (-3, -3, 9), (3, 3, 9), (5, -5, 7)]
/-- Every corner offset of any kind. -/
def SAll : List Z3 := [(-9, -9, -9), (-9, -3, -3), (-5, 5, -7), (-3, -9, -3), (-3, -3, -9), (-3, -3, 9), (-3, 3, -15), (3, -3, 15), (3, 3, -9), (3, 3, 9), (3, 9, 3), (5, -5, 7), (9, 3, 3), (9, 9, 9)]

/-- The vertex offsets of the core at `e`, by its kind. -/
def Off (e : Z3) : List Z3 := if sv e < 0 then (if sv e % 24 = 15 then OH else OHI) else (if sv e % 24 = 15 then OTH else OTHI)
/-- The corner offsets of the small tetrahedron of the piece at `e`. -/
def Sm (e : Z3) : List Z3 := if sv e < 0 then (if sv e % 24 = 15 then SH else SHI) else (if sv e % 24 = 15 then STH else STHI)
/-- Each corner offset `q` with the offset `u` of the other core whose small tetrahedron has that corner. Next to the plane
(H cores at `s = -9`, turned HI cores at `s = 9`) some corners pair across it; farther out (`s < -9`, `9 < s`) as in diamond. -/
def Pairs (e : Z3) : List (Z3 × Z3) :=
  if sv e < 0 then (if sv e % 24 = 15 then (if sv e < -9 then [((-9, -9, -9), (-18, -18, -18)), ((-9, -3, -3), (-18, -6, -6)), ((-3, -9, -3), (-6, -18, -6)), ((-3, -3, -9), (-6, -6, -18))] else [((-9, -9, -9), (-6, -6, -18)), ((-9, -3, -3), (-18, -6, -6)), ((-3, -9, -3), (-6, -6, -18)), ((-3, -3, -9), (-6, -6, -18))]) else [((3, 3, 9), (6, 6, 18)), ((3, 9, 3), (6, 18, 6)), ((9, 3, 3), (18, 6, 6)), ((9, 9, 9), (18, 18, 18))])
  else (if sv e % 24 = 15 then [((-5, 5, -7), (-10, 10, -14)), ((-3, -3, -9), (-6, -6, -18)), ((-3, 3, -15), (-6, 6, -30)), ((3, 3, -9), (6, 6, -18))] else (if 9 < sv e then [((-3, -3, 9), (-6, -6, 18)), ((3, -3, 15), (6, -6, 30)), ((3, 3, 9), (6, 6, 18)), ((5, -5, 7), (10, -10, 14))] else [((-3, -3, 9), (6, 6, 18)), ((3, -3, 15), (6, 6, 18)), ((3, 3, 9), (6, 6, 18)), ((5, -5, 7), (10, -10, 14))]))

/-- Membership in `Sm` as plain conditions on the side and remainder of the core. -/
theorem mem_Sm (p w : Z3) : w ∈ Sm p ↔
    (sv p < 0 ∧ sv p % 24 = 15 ∧ w ∈ SH) ∨ (sv p < 0 ∧ ¬ sv p % 24 = 15 ∧ w ∈ SHI) ∨
    (¬ sv p < 0 ∧ sv p % 24 = 15 ∧ w ∈ STH) ∨ (¬ sv p < 0 ∧ ¬ sv p % 24 = 15 ∧ w ∈ STHI) := by
  unfold Sm; split_ifs <;> simp_all

def dot (a b : Z3) : ℤ := a.1 * b.1 + a.2.1 * b.2.1 + a.2.2 * b.2.2
/-- The vertices of a core (offsets `L`) facing the direction `v`: those furthest along `v`. -/
def facing (L : List Z3) (v : Z3) : List Z3 := L.filter (fun o => L.all (fun o' => dot o' v ≤ dot o v))

set_option maxHeartbeats 0 in
/-- **Whole shared hexagons.** Across every bond, the six vertices of the two cores facing each other coincide. -/
theorem hexagons_h (e v : Z3) (he : inTh e) (hv : v ∈ Bh e) :
    (facing (Off e) v).length = 6 ∧ (facing (Off e) v).Perm ((facing (Off (e + v)) (-v)).map (v + ·)) := by
  obtain ⟨x, y, z⟩ := v; obtain ⟨a, b, c⟩ := e
  simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he
  have h9 : (a - b - c) % 24 = 9 ∨ (a - b - c) % 24 = 15 := by omega
  by_cases hs : a - b - c < 0 <;> rcases h9 with h9 | h9 <;>
    simp [Bh, sv, hs, h9, A1, A2, T9, T15] at hv <;>
    by_cases t1 : a + x - (b + y) - (c + z) < 0 <;> by_cases t2 : (a + x - (b + y) - (c + z)) % 24 = 15 <;>
    rcases hv with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ <;>
    simp only [Off, sv, Prod.mk_add_mk, Prod.neg_mk, hs, h9, t1, t2, if_true, if_false] <;> first | omega | decide

set_option maxHeartbeats 0 in
/-- **Corners in pairs.** For every corner `q` of the small tetrahedron at `e`, with its listed partner offset `u`: the core
`e + u` exists, its small tetrahedron has the same corner, and no other core's small tetrahedron has it. -/
theorem corners_h (e : Z3) (he : inTh e) (q u : Z3) (hq : (q, u) ∈ Pairs e) :
    u ≠ 0 ∧ inTh (e + u) ∧ (q - u) ∈ Sm (e + u) ∧
    ∀ w ∈ SAll, inTh (e + (q - w)) → w ∈ Sm (e + (q - w)) → q - w = 0 ∨ q - w = u := by
  obtain ⟨a, b, c⟩ := e
  simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he
  have h9 : (a - b - c) % 24 = 9 ∨ (a - b - c) % 24 = 15 := by omega
  -- the kind of core and whether it is next to the plane, decided first and kept for every later step
  by_cases hs : a - b - c < 0 <;> rcases h9 with h9 | h9 <;> by_cases hm : a - b - c < -9 <;> by_cases hp : 9 < a - b - c <;>
    simp [Pairs, sv, hs, h9, hm, hp] at hq <;>
    rcases hq with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
    refine ⟨by decide, ?_, ?_, ?_⟩
  -- the partner is a core
  all_goals try (simp only [inTh, reg, isH, isHI, tH, tHI, sv, Prod.mk_add_mk]; omega)
  -- the partner's small tetrahedron has the corner
  all_goals try (rw [mem_Sm]; simp only [sv, Prod.mk_add_mk, Prod.mk_sub_mk]; simp [SH, SHI, STH, STHI]; omega)
  -- no other small tetrahedron has it
  all_goals
    intro w hw h1 h2
    simp only [SAll, List.mem_cons, List.not_mem_nil, or_false] at hw
    rcases hw with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rw [mem_Sm] at h2 <;>
    simp only [inTh, reg, isH, isHI, tH, tHI, sv, Prod.mk_add_mk, Prod.mk_sub_mk] at h1 h2 <;>
    simp [SH, SHI, STH, STHI] at h2 <;>
    first
      | decide
      | omega

end DictoBonds
