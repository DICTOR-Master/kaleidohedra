module

public import GoldbergRevisited.Hepta7Is

@[expose] public section

/-!
# Goldberg's 7-IX-s and 7-IX-s-0 (halves of the prism on the symmetric James pentagon): every one fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-IX-s ("1/2 of the pentagonal prism on
a symmetric pentagon of Type 9") and 7-IX-s-0 (the same, "eliminate one edge"). Goldberg's type 9 is R. E. James's
pentagon (`E = π/2`, `A = π - D`, `B = (π + D)/2`, `C = π - D/2`; `e = a = d + b`).

A mirror of a pentagon fixes one corner and swaps the pairs beside it. In a James pentagon only a mirror through `E` can
match the angles (through `A`, `B` or `D` it forces `D = 0` or `D = π`; through `C` it forces `D = π/2` and `B = D`), and it
swaps `A, D`, so `A = D = π/2`, `B = C = 3π/4`,
`AB = CD = EA/2`: the only symmetric member is a square with one corner cut off. It has `CD ∥ EA`, so it is also of
Kershner's type 1: scaled by `√2`, with its mirror as the `y` axis, it is the splayed symmetric pentagon of `Hepta7Is`
with `a = 1/2`, `p = 1`, `q = 1/2`, `r = 3/2` (James's `C, B, A, E, D` are `B₁, B₂, C₂, A, C₁` there). Every half of
its prism by a plane through the 2-fold axis fills space (`goldberg7Is_fillsSpace`).
* `james_sym`: the corners meet James's conditions (right angles at `E`, `A`, `D`; `EA = DE`, `AB = CD`, `EA = AB + CD`).
* `goldberg7IXs_fillsSpace`: the half below `z - H/2 = m x`, every slope `m`, every height `H`.
* Shapes (study, `scripts/t9s_edges.py`, exact): 10 corners, 7 faces, 15 edges (7-IX-s) at general slopes; 9, 7, 14
  (7-IX-s-0, the plane through two corners) at `m = ± H/2` and `m = ± H`; 12, 8, 18 (not a heptahedron) between them.

With Claude (Anthropic).
-/

namespace GoldbergRevisited

/-- James's corners `E, A, B, C, D` of the symmetric member, in the frame of `splPts` -/
noncomputable def jamesE : ℝ × ℝ := (0, 3 / 2)
noncomputable def jamesA : ℝ × ℝ := (1, 1 / 2)
noncomputable def jamesB : ℝ × ℝ := (1 / 2, 0)
noncomputable def jamesC : ℝ × ℝ := (-1 / 2, 0)
noncomputable def jamesD : ℝ × ℝ := (-1, 1 / 2)

/-- squared length and dot product -/
noncomputable def sq2 (u v : ℝ × ℝ) : ℝ := (u.1 - v.1) ^ 2 + (u.2 - v.2) ^ 2
noncomputable def dot2 (o u v : ℝ × ℝ) : ℝ := (u.1 - o.1) * (v.1 - o.1) + (u.2 - o.2) * (v.2 - o.2)

/-- **James's conditions** on the symmetric member: right angles at `E`, `A`, `D`; `EA = DE`, `AB = CD`,
`EA = AB + CD` (as `EA² = 4 AB²` with `AB = CD`); the angles `B = C = 3π/4` follow (the sum is `3π`) -/
theorem james_sym : dot2 jamesE jamesA jamesD = 0 ∧ dot2 jamesA jamesE jamesB = 0 ∧ dot2 jamesD jamesC jamesE = 0 ∧
    sq2 jamesE jamesA = sq2 jamesD jamesE ∧ sq2 jamesA jamesB = sq2 jamesC jamesD ∧
    sq2 jamesE jamesA = 4 * sq2 jamesA jamesB := by
  simp only [dot2, sq2, jamesE, jamesA, jamesB, jamesC, jamesD]
  norm_num

/-- they are the splayed pentagon's corners `B₁, B₂, C₂, A, C₁` for `a = 1/2`, `p = 1`, `q = 1/2`, `r = 3/2` -/
theorem james_spl (H : ℝ) : splPts (1 / 2) 1 (1 / 2) (3 / 2) 0 H =
    {!₂[jamesD.1, jamesD.2, 0], !₂[jamesC.1, jamesC.2, 0], !₂[jamesB.1, jamesB.2, 0], !₂[jamesA.1, jamesA.2, 0],
      !₂[jamesE.1, jamesE.2, 0], !₂[jamesD.1, jamesD.2, H], !₂[jamesC.1, jamesC.2, H],
      !₂[jamesB.1, jamesB.2, H], !₂[jamesA.1, jamesA.2, H], !₂[jamesE.1, jamesE.2, H]} := by
  simp only [splPts, jamesA, jamesB, jamesC, jamesD, jamesE]
  norm_num

/-- **Goldberg's 7-IX-s** (and, at `m = ± H/2`, `± H`, 7-IX-s-0): the half of the right prism of height `H` on the
symmetric James pentagon below the plane `z - H/2 = m x` through its 2-fold axis -/
def goldberg7IXs (H m : ℝ) : Set Space := goldberg7Is (1 / 2) 1 (1 / 2) (3 / 2) 0 H m

theorem goldberg7IXs_fillsSpace {H : ℝ} (hH : 0 < H) (m : ℝ) : FillsSpace (goldberg7IXs H m) :=
  goldberg7Is_fillsSpace (by norm_num) (by norm_num) (by norm_num) (by norm_num) hH m

end GoldbergRevisited
