module

public import Mathlib
public import DictoStacking.Bonds

@[expose] public section

/-!
# The reduction, first two steps (paper #127, proof of Theorem 2 (b), (c))

Same scaled coordinates as `Bonds` (×6). `inThM M` is the tiling turned by 60° at the plane `s = 0` about the line through `M` along
`(1,-1,-1)`.

* `axis_free`: for any two bonds crossing the plane (from H cores at `s = -9`, along `(6,-6,-6)`), the tilings turned about them are
  the same. The two axes differ by `λ = 12 (i, j, i - j)` in the plane; turning about the other one moves every point by
  `12 (j, j - i, i)`, a translation of the regular tiling.
* `inThM_std`: turned about the bond through `M = (12,6,6)`, it is `inTh`, the tiling of `Bonds` and `Hexagons`; so with
  `axis_free`, the bond and hexagon theorems hold whichever crossing bond is the axis.
* `plane_shift`: the translation by `(0,12,12)` keeps the regular cores and lowers `s` by 24, one layer: every layer plane is
  carried to the next.

With Claude (Anthropic).
-/

namespace DictoBonds

def back3M (M e : Z3) : Z3 :=
  (2 * (e.1 - M.1) - 2 * (e.2.1 - M.2.1) + (e.2.2 - M.2.2), (e.1 - M.1) + 2 * (e.2.1 - M.2.1) + 2 * (e.2.2 - M.2.2),
    -2 * (e.1 - M.1) - (e.2.1 - M.2.1) + 2 * (e.2.2 - M.2.2))
def ex3 (B : Z3) : Prop := B.1 % 3 = 0 ∧ B.2.1 % 3 = 0 ∧ B.2.2 % 3 = 0
def div3 (M B : Z3) : Z3 := (M.1 + B.1 / 3, M.2.1 + B.2.1 / 3, M.2.2 + B.2.2 / 3)
def inThM (M e : Z3) : Prop := (sv e < 0 ∧ reg e) ∨ (0 < sv e ∧ ex3 (back3M M e) ∧ reg (div3 M (back3M M e)))

/-- A translation by `12 (j, j - i, i)` (even coordinate sum / 12) keeps the regular cores. -/
theorem reg_shift (x : Z3) (i j : ℤ) : reg (x + (12 * j, 12 * (j - i), 12 * i)) ↔ reg x := by
  obtain ⟨x1, x2, x3⟩ := x; simp only [reg, isH, isHI, Prod.mk_add_mk]; omega

/-- Moving the axis by `λ = 12 (i, j, i - j)` (in the plane) changes the turn-back by `3 Rᵀ λ = 36 (i - j, i, -j)`. -/
theorem back3M_shift (M e : Z3) (i j : ℤ) :
    back3M (M + (12 * i, 12 * j, 12 * (i - j))) e = back3M M e + (-36 * (i - j), -36 * i, 36 * j) := by
  obtain ⟨m1, m2, m3⟩ := M; obtain ⟨a, b, c⟩ := e
  simp only [back3M, Prod.mk_add_mk, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩

theorem ex3_shift (B : Z3) (i j : ℤ) : ex3 (B + (-36 * (i - j), -36 * i, 36 * j)) ↔ ex3 B := by
  obtain ⟨b1, b2, b3⟩ := B; simp only [ex3, Prod.mk_add_mk]; omega

theorem div3_shift (M B : Z3) (i j : ℤ) :
    div3 (M + (12 * i, 12 * j, 12 * (i - j))) (B + (-36 * (i - j), -36 * i, 36 * j)) = div3 M B + (12 * j, 12 * (j - i), 12 * i) := by
  obtain ⟨m1, m2, m3⟩ := M; obtain ⟨b1, b2, b3⟩ := B
  simp only [div3, Prod.mk_add_mk, Prod.mk.injEq]; omega

/-- **The axis does not matter.** For any two bonds crossing the plane `s = 0` (from H cores at `s = -9`, along `(6,-6,-6)`), the
tilings turned about them are the same. -/
theorem axis_free (p q e : Z3) (hp : isH p ∧ sv p = -9) (hq : isH q ∧ sv q = -9) :
    inThM (p + (3, -3, -3)) e ↔ inThM (q + (3, -3, -3)) e := by
  obtain ⟨p1, p2, p3⟩ := p; obtain ⟨q1, q2, q3⟩ := q
  simp only [isH, sv] at hp hq
  -- q = p + 12 (i, j, i - j)
  have hq' : (q1, q2, q3) + ((3 : ℤ), (-3 : ℤ), (-3 : ℤ)) =
      ((p1, p2, p3) + (3, -3, -3)) + (12 * ((q1 - p1) / 12), 12 * ((q2 - p2) / 12), 12 * ((q1 - p1) / 12 - (q2 - p2) / 12)) := by
    simp only [Prod.mk_add_mk, Prod.mk.injEq]; omega
  rw [hq']
  simp only [inThM, back3M_shift, ex3_shift, div3_shift, reg_shift]

/-- Turned about the bond through `(12,6,6)` it is the tiling `inTh` of `Bonds`. -/
theorem inThM_std (e : Z3) : inThM (12, 6, 6) e ↔ inTh e := by
  obtain ⟨a, b, c⟩ := e
  have h := turned_iff (a, b, c)
  simp only [inThM, inTh, ex3, div3, back3M, back3, reg] at h ⊢
  constructor
  · rintro (h1 | ⟨h0, h2, h3⟩)
    · exact Or.inl h1
    · right; refine ⟨h0, ?_⟩
      rcases h3 with h3 | h3
      · exact Or.inl (h.1.2 ⟨h2.1, h2.2.1, h2.2.2, h3⟩)
      · exact Or.inr (h.2.2 ⟨h2.1, h2.2.1, h2.2.2, h3⟩)
  · rintro (h1 | ⟨h0, h3 | h3⟩)
    · exact Or.inl h1
    · obtain ⟨x1, x2, x3, x4⟩ := h.1.1 h3; exact Or.inr ⟨h0, ⟨x1, x2, x3⟩, Or.inl x4⟩
    · obtain ⟨x1, x2, x3, x4⟩ := h.2.1 h3; exact Or.inr ⟨h0, ⟨x1, x2, x3⟩, Or.inr x4⟩

/-- **Every crossing bond.** For any bond crossing the plane, turning about it gives `inTh`. -/
theorem any_axis (p e : Z3) (hp : isH p ∧ sv p = -9) : inThM (p + (3, -3, -3)) e ↔ inTh e := by
  rw [axis_free p (9, 9, 9) e hp ⟨by simp only [isH]; omega, by simp only [sv]; omega⟩]
  exact inThM_std e

/-- **One layer down.** The translation by `(0,12,12)` keeps the regular cores and lowers `s` by 24. -/
theorem plane_shift (x : Z3) : (reg (x + (0, 12, 12)) ↔ reg x) ∧ sv (x + (0, 12, 12)) = sv x - 24 := by
  obtain ⟨x1, x2, x3⟩ := x; simp only [reg, isH, isHI, sv, Prod.mk_add_mk]; constructor <;> omega

end DictoBonds
