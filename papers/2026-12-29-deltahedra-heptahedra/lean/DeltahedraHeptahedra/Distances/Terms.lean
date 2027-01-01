/-
The distance counts of the heptahedra builds of the five Johnson deltahedra: the integer invariants and the terms n ≤ 4.
Study 2027-01-01-heptahedra-distance-formulas, README Sections 2 and 4.1 (DICTO's heptahedra; with Claude, Anthropic).

Corners of whole shell n in one cone: the triples u of `DeltaHepta.shellCorners n` (the set C_n of the study's
`terms_lib.shell_u_list`: moved pieces at the positions of sum n, turned pieces at the positions of sum n - 1).
For each solid the squared distance 9|X - O|² = uᵀGu, written in the field's monomial basis, is a vector of integer
quadratic forms in u (README Section 2, up to one positive constant per solid); `valJ..` is the set of these vectors over
C_n and `distJ..` its size. The field step (equal distances ↔ equal vectors, by the linear independence of the basis) is
not in this file: the counts here are counts of the integer vectors.
-/
import DeltahedraHeptahedra.Counts
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

/-- Q = u1² + u2² + u3² -/
def qf (u : P3) : ℕ := u.1 ^ 2 + u.2.1 ^ 2 + u.2.2 ^ 2
/-- the level s = u1 + u2 + u3 -/
def lev (u : P3) : ℕ := u.1 + u.2.1 + u.2.2

/-- J12 (Q(√2)), one cone class: 2u1² + u2² − u2u3 + u3² -/
def vJ12 (u : P3) : ℤ := 2 * (u.1 : ℤ) ^ 2 + (u.2.1 : ℤ) ^ 2 - (u.2.1 : ℤ) * u.2.2 + (u.2.2 : ℤ) ^ 2
/-- J13 (basis 1, √5): (A, B), A = 4u1² − 2u1u2 + 4u2² + 6u3², B = 2u1u2 − 2u3² -/
def vJ13 (u : P3) : ℤ × ℤ :=
  (4 * (u.1 : ℤ) ^ 2 - 2 * (u.1 : ℤ) * u.2.1 + 4 * (u.2.1 : ℤ) ^ 2 + 6 * (u.2.2 : ℤ) ^ 2,
   2 * (u.1 : ℤ) * u.2.1 - 2 * (u.2.2 : ℤ) ^ 2)
/-- J84 (basis 1, q, q²): (8Q + 2ts, 26ts − 4s², 4ts) -/
def j84 (Q s t : ℕ) : ℤ × ℤ × ℤ :=
  (8 * (Q : ℤ) + 2 * (t : ℤ) * s, 26 * (t : ℤ) * s - 4 * (s : ℤ) ^ 2, 4 * (t : ℤ) * s)
/-- J84 class 1 (8 faces): t = u3 -/
def vJ84a (u : P3) : ℤ × ℤ × ℤ := j84 (qf u) (lev u) u.2.2
/-- J84 class 2 (4 faces): t = s − u1 -/
def vJ84b (u : P3) : ℤ × ℤ × ℤ := j84 (qf u) (lev u) (lev u - u.1)
/-- J51 (basis 1, √2, √3, √6; only the 1- and √6-coordinates are non-zero), class 1 (2 faces): 6Q + s² -/
def vJ51a (u : P3) : ℤ × ℤ := (6 * (qf u : ℤ) + (lev u : ℤ) ^ 2, 0)
/-- J51 class 2 (12 faces): 6Q + s² + 2u3 s √6 -/
def vJ51b (u : P3) : ℤ × ℤ := (6 * (qf u : ℤ) + (lev u : ℤ) ^ 2, 2 * (u.2.2 : ℤ) * lev u)
/-- J17 (basis 1, g, g², g³; g⁴ = 2; the g³-coordinate is 0), class 1: 4Q + g²s² -/
def vJ17a (u : P3) : ℤ × ℤ × ℤ := (4 * (qf u : ℤ), 0, (lev u : ℤ) ^ 2)
/-- J17 class 2: 4Q + 4u1 s g + g²s² -/
def vJ17b (u : P3) : ℤ × ℤ × ℤ := (4 * (qf u : ℤ), 4 * (u.1 : ℤ) * lev u, (lev u : ℤ) ^ 2)

def distJ12 (n : ℕ) : ℕ := ((shellCorners n).image vJ12).card
def distJ13 (n : ℕ) : ℕ := ((shellCorners n).image vJ13).card
def distJ84 (n : ℕ) : ℕ := ((shellCorners n).image vJ84a ∪ (shellCorners n).image vJ84b).card
def distJ51 (n : ℕ) : ℕ := ((shellCorners n).image vJ51a ∪ (shellCorners n).image vJ51b).card
def distJ17 (n : ℕ) : ℕ := ((shellCorners n).image vJ17a ∪ (shellCorners n).image vJ17b).card

/-! ### Terms n = 0..4 (results/terms.json) -/

theorem terms_J12 : (List.range 5).map distJ12 = [6, 15, 27, 37, 57] := by decide +kernel
theorem terms_J13 : (List.range 5).map distJ13 = [6, 18, 34, 55, 80] := by decide +kernel
theorem terms_J84 : (List.range 5).map distJ84 = [7, 25, 50, 84, 127] := by decide +kernel
theorem terms_J51 : (List.range 5).map distJ51 = [6, 20, 39, 63, 94] := by decide +kernel
theorem terms_J17 : (List.range 5).map distJ17 = [6, 20, 39, 63, 94] := by decide +kernel

/-- control: the corner counts (9n² + 33n + 20)/2 of the same sets -/
theorem terms_corners : (List.range 5).map (fun n => (shellCorners n).card) = [10, 31, 61, 100, 148] := by decide +kernel

end DeltaDist
