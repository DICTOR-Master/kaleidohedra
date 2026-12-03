module

public import Mathlib

@[expose] public section

/-!
# Bonds at one layer plane, cubic and hexagonal (paper #127, Theorem 2 (b): the local check of the bonds)

Coordinates scaled by 6, so that every core of the regular tiling of the regular heptahedron and of the tiling turned at the plane
`s = 0` is an integer point (`s = x - y - z`). The regular cores are the H cores `(9,9,9) + 6l` and the HI cores `(15,15,15) + 6l`,
`l` in the lattice of even vectors with coordinate sum divisible by 4 (`isH`, `isHI`). The turned tiling keeps the cores with `s < 0`
and turns those with `s > 0` by 60° about the line through `M = (12,6,6)` along `(1,-1,-1)`, the bond from `(9,9,9)` to `(15,3,3)`.
The turned H and HI cores are cosets of one lattice, described by remainders (`tH`, `tHI`); `turned_iff` proves that this is exactly
the 60° turn (`e` is a turned core iff `M + R⁻¹ (e - M)`, `R⁻¹ = Rᵀ` with entries in thirds, is an integer regular core).
A bond has length `√3`: squared length 108 after scaling.

* `sq108`: the 32 integer vectors of squared length 108.
* `bonds_c`, `bonds_h`: at every core of the regular tiling (a c plane) and of the turned tiling (an h plane), a vector of squared
  length 108 leads to a core exactly when it is one of the four listed for that core; the list depends only on `s` mod 24 and the side.
* `four`: each list has four different vectors: every core has exactly four bonds.
* `letters`: across the plane the bond runs along `(6,-6,-6)`; the other three bonds at its two ends are opposite at the c plane
  (staggered) and mirror images in the plane through the bond's middle perpendicular to it at the h plane (eclipsed).

With Claude (Anthropic).
-/

namespace DictoBonds

abbrev Z3 := ℤ × ℤ × ℤ

def sv (q : Z3) : ℤ := q.1 - q.2.1 - q.2.2
def isH (q : Z3) : Prop := q.1 % 12 = 9 ∧ q.2.1 % 12 = 9 ∧ q.2.2 % 12 = 9 ∧ (q.1 + q.2.1 + q.2.2 - 27) % 24 = 0
def isHI (q : Z3) : Prop := q.1 % 12 = 3 ∧ q.2.1 % 12 = 3 ∧ q.2.2 % 12 = 3 ∧ (q.1 + q.2.1 + q.2.2 - 45) % 24 = 0
/-- A core of the regular tiling. -/
def reg (q : Z3) : Prop := isH q ∨ isHI q

/-- Cores turned from H cores: `e - (9,9,9)` in the turned lattice (spanned by (12,0,12), (0,-12,12), (-4,4,16)). -/
def tH (e : Z3) : Prop := (5 * (e.1 - 9) + (e.2.1 - 9) + (e.2.2 - 9)) % 72 = 0 ∧ ((e.1 - 9) + 5 * (e.2.1 - 9) - (e.2.2 - 9)) % 72 = 0 ∧
  ((e.1 - 9) - (e.2.1 - 9) - (e.2.2 - 9)) % 24 = 0
/-- Cores turned from HI cores: base point (11, 7, 19). -/
def tHI (e : Z3) : Prop := (5 * (e.1 - 11) + (e.2.1 - 7) + (e.2.2 - 19)) % 72 = 0 ∧ ((e.1 - 11) + 5 * (e.2.1 - 7) - (e.2.2 - 19)) % 72 = 0 ∧
  ((e.1 - 11) - (e.2.1 - 7) - (e.2.2 - 19)) % 24 = 0
/-- A core of the tiling turned at the plane `s = 0` (an h plane). -/
def inTh (e : Z3) : Prop := (sv e < 0 ∧ reg e) ∨ (0 < sv e ∧ (tH e ∨ tHI e))

/-- `3 Rᵀ (e - M)`: the turn back, before the division by 3. -/
def back3 (e : Z3) : Z3 :=
  (2 * (e.1 - 12) - 2 * (e.2.1 - 6) + (e.2.2 - 6), (e.1 - 12) + 2 * (e.2.1 - 6) + 2 * (e.2.2 - 6),
    -2 * (e.1 - 12) - (e.2.1 - 6) + 2 * (e.2.2 - 6))

/-- The remainder description is exactly the 60° turn: `e` is a turned H (HI) core iff the turn back is exact and lands on an H
(HI) core. -/
theorem turned_iff (e : Z3) :
    (tH e ↔ ((back3 e).1 % 3 = 0 ∧ (back3 e).2.1 % 3 = 0 ∧ (back3 e).2.2 % 3 = 0 ∧
      isH (12 + (back3 e).1 / 3, 6 + (back3 e).2.1 / 3, 6 + (back3 e).2.2 / 3))) ∧
    (tHI e ↔ ((back3 e).1 % 3 = 0 ∧ (back3 e).2.1 % 3 = 0 ∧ (back3 e).2.2 % 3 = 0 ∧
      isHI (12 + (back3 e).1 / 3, 6 + (back3 e).2.1 / 3, 6 + (back3 e).2.2 / 3))) := by
  obtain ⟨a, b, c⟩ := e
  simp only [tH, tHI, back3, isH, isHI]
  constructor <;> omega

set_option maxHeartbeats 0 in
/-- The 32 vectors of squared length 108. -/
theorem sq108 {x y z : ℤ} (h : x ^ 2 + y ^ 2 + z ^ 2 = 108) : (x, y, z) ∈ ([(-10, -2, -2), (-10, -2, 2), (-10, 2, -2), (-10, 2, 2), (-6, -6, -6), (-6, -6, 6), (-6, 6, -6), (-6, 6, 6), (-2, -10, -2), (-2, -10, 2), (-2, -2, -10), (-2, -2, 10), (-2, 2, -10), (-2, 2, 10), (-2, 10, -2), (-2, 10, 2), (2, -10, -2), (2, -10, 2), (2, -2, -10), (2, -2, 10), (2, 2, -10), (2, 2, 10), (2, 10, -2), (2, 10, 2), (6, -6, -6), (6, -6, 6), (6, 6, -6), (6, 6, 6), (10, -2, -2), (10, -2, 2), (10, 2, -2), (10, 2, 2)] : List Z3) := by
  have hx : x ≤ 10 := by nlinarith [sq_nonneg y, sq_nonneg z, sq_nonneg (x - 11)]
  have hx' : -10 ≤ x := by nlinarith [sq_nonneg y, sq_nonneg z, sq_nonneg (x + 11)]
  have hy : y ≤ 10 := by nlinarith [sq_nonneg x, sq_nonneg z, sq_nonneg (y - 11)]
  have hy' : -10 ≤ y := by nlinarith [sq_nonneg x, sq_nonneg z, sq_nonneg (y + 11)]
  have hz : z ≤ 10 := by nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg (z - 11)]
  have hz' : -10 ≤ z := by nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg (z + 11)]
  revert h
  interval_cases x <;> interval_cases y <;> interval_cases z <;> decide

/-- The diamond bond vectors at an H core and at an HI core, and their turned images. -/
def A1 : List Z3 := [(-6, -6, 6), (-6, 6, -6), (6, -6, -6), (6, 6, 6)]
def A2 : List Z3 := [(-6, -6, -6), (-6, 6, 6), (6, -6, 6), (6, 6, -6)]
def T9 : List Z3 := [(-6, 6, 6), (-2, -10, 2), (-2, 2, -10), (10, 2, 2)]
def T15 : List Z3 := [(-10, -2, -2), (2, -2, 10), (2, 10, -2), (6, -6, -6)]

/-- The bond vectors at a core of the regular tiling. -/
def Bc (e : Z3) : List Z3 := if sv e % 24 = 15 then A1 else A2
/-- The bond vectors at a core of the turned tiling. -/
def Bh (e : Z3) : List Z3 := if sv e < 0 then (if sv e % 24 = 15 then A1 else A2) else (if sv e % 24 = 9 then T9 else T15)

set_option maxHeartbeats 0 in
theorem bonds_c (e v : Z3) (he : reg e) (hv : v.1 ^ 2 + v.2.1 ^ 2 + v.2.2 ^ 2 = 108) :
    reg (e + v) ↔ v ∈ Bc e := by
  obtain ⟨x, y, z⟩ := v; obtain ⟨a, b, c⟩ := e
  have hv' := sq108 hv
  simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at hv'
  simp only [reg, isH, isHI] at he
  have h9 : (a - b - c) % 24 = 9 ∨ (a - b - c) % 24 = 15 := by omega
  rcases hv' with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ <;>
  · simp only [reg, isH, isHI, Bc, sv, Prod.mk_add_mk]
    rcases h9 with h9 | h9 <;> simp [h9, A1, A2] <;> omega

set_option maxHeartbeats 0 in
theorem bonds_h (e v : Z3) (he : inTh e) (hv : v.1 ^ 2 + v.2.1 ^ 2 + v.2.2 ^ 2 = 108) :
    inTh (e + v) ↔ v ∈ Bh e := by
  obtain ⟨x, y, z⟩ := v; obtain ⟨a, b, c⟩ := e
  have hv' := sq108 hv
  simp only [List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at hv'
  simp only [inTh, reg, isH, isHI, tH, tHI, sv] at he
  rcases he with ⟨hs, hc⟩ | ⟨hs, hc⟩
  · have h9 : (a - b - c) % 24 = 9 ∨ (a - b - c) % 24 = 15 := by omega
    rcases hv' with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ <;>
    · simp only [inTh, reg, isH, isHI, tH, tHI, Bh, sv, Prod.mk_add_mk]
      rcases h9 with h9 | h9 <;> simp [h9, hs, A1, A2, T9, T15] <;> omega
  · have hn : ¬ (a - b - c < 0) := by omega
    have h9 : (a - b - c) % 24 = 9 ∨ (a - b - c) % 24 = 15 := by omega
    rcases hv' with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ <;>
    · simp only [inTh, reg, isH, isHI, tH, tHI, Bh, sv, Prod.mk_add_mk]
      rcases h9 with h9 | h9 <;> simp [h9, hn, A1, A2, T9, T15] <;> omega

/-- Each list has four different vectors: every core has exactly four bonds. -/
theorem four : A1.Nodup ∧ A2.Nodup ∧ T9.Nodup ∧ T15.Nodup ∧ A1.length = 4 ∧ A2.length = 4 ∧ T9.length = 4 ∧ T15.length = 4 := by
  decide

/-- The mirror in the plane through the middle of the bond `(6,-6,-6)`, perpendicular to it: `a ↦ a - (2 a·N / N·N) N`,
`N = (6,-6,-6)`, `N·N = 108` (exact on the bond vectors, where `2 (a·N) · 6` is a multiple of 108). -/
def mirror (a : Z3) : Z3 :=
  let k := (2 * (6 * a.1 - 6 * a.2.1 - 6 * a.2.2) * 6) / 108
  (a.1 - k, a.2.1 + k, a.2.2 + k)

/-- **Letters.** A core below the plane with a bond across it has bond vectors `A1` (its only vector leaving the slab is `(6,-6,-6)`);
the core it reaches has `A2` at a c plane and `T9` at an h plane. The other three bonds at the two ends are opposite at the c plane
(staggered: the same vectors up to order) and mirror images at the h plane (eclipsed), and neither is the other. -/
theorem letters :
    (A2.erase (-6, 6, 6)).Perm ((A1.erase (6, -6, -6)).map (fun a => -a)) ∧
    (T9.erase (-6, 6, 6)).Perm ((A1.erase (6, -6, -6)).map mirror) ∧
    ¬ (T9.erase (-6, 6, 6)).Perm ((A1.erase (6, -6, -6)).map (fun a => -a)) ∧
    ¬ (A2.erase (-6, 6, 6)).Perm ((A1.erase (6, -6, -6)).map mirror) := by
  decide

/-- How each bond vector changes `s`: by 6 or 18. A bond can cross the plane `s = 0` only from a core at `s = -9` (vector
`(6,-6,-6)` of `A1`, +18) or, from above, from a core at `s = 9` (vector `(-6,6,6)` of `A2` or `T9`, -18): the bonds across the
plane are exactly the bonds along `(6,-6,-6)`. -/
theorem across : A1.map sv = [-6, -6, 18, -6] ∧ A2.map sv = [6, -18, 6, 6] ∧ T9.map sv = [-18, 6, 6, 6] ∧
    T15.map sv = [-6, -6, -6, 18] := by
  decide

end DictoBonds
