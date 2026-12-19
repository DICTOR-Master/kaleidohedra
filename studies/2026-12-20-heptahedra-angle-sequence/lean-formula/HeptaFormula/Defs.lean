import Mathlib

/-!
# Heptahedra angle formula: the formulas

Sums of Euler's totient `φ` (and, for the cube, of the number of totatives below `m / 4`) plus a quadratic part.
`fD`, `fD2` (dodecahedron) count what the angles would be without coincidences between different cones.

With Claude (Anthropic).
-/

namespace HeptaFormula

/-- Sum of `φ(m)` over `lo ≤ m ≤ hi` with `c m`. -/
def phiSum (lo hi : ℕ) (c : ℕ → Bool) : ℕ := (((List.range (hi + 1)).filter (fun m => decide (lo ≤ m) && c m)).map Nat.totient).sum

/-- The number of `1 ≤ r ≤ m / 4` prime to `m`. -/
def quarter (m : ℕ) : ℕ := ((List.range (m / 4 + 1)).filter (fun r => decide (1 ≤ r) && decide (Nat.gcd r m = 1))).length

def isOdd (m : ℕ) : Bool := m % 2 == 1
def isEven (m : ℕ) : Bool := m % 2 == 0
def anyM (_ : ℕ) : Bool := true

/-- One open axis sector: reduced pairs with `p + q ≤ n + 1`, or `p + q` odd and at most `2 n + 3`. -/
def psi (n : ℕ) : ℕ := phiSum 2 (n + 1) anyM + phiSum (n + 2) (2 * n + 3) isOdd

/-- Octahedron. -/
def fO (n : ℕ) : ℕ := 4 * (1 + phiSum 2 (n + 1) isEven + phiSum 3 (2 * n + 3) isOdd)

/-- Tetrahedron. -/
def fT (n : ℕ) : ℕ :=
  3 * (1 + psi n + phiSum (n + 2) (2 * n) (fun m => isEven m && (m % 6 == (2 * n) % 6)))

/-- Cube. -/
def fC (n : ℕ) : ℕ :=
  6 * (1 + phiSum 2 (2 * n + 3) anyM
    + 2 * (((List.range (4 * n + 6)).filter (fun m => decide (2 * n + 5 ≤ m) && isOdd m)).map quarter).sum)

/-- Icosahedron, reading R2 (new nodes only). -/
def fI2 (n : ℕ) : ℕ := 10 * (2 * n * n + 3 * n + 3 + phiSum 3 (n + 1) anyM + phiSum (n + 2) (2 * n + 3) isOdd)

/-- Icosahedron, reading R1. -/
def fI (n : ℕ) : ℕ :=
  if n = 0 then 50 else fI2 n + 10 * (2 * (n * n / 4) + 1 - n) - (if n % 3 = 0 then 20 else 0)

/-- Dodecahedron, reading R2: the count without coincidences between different cones. -/
def fD2 (n : ℕ) : ℕ := 12 * psi n + 96 * n * n + 216 * n + 120 + (if n % 2 = 0 then 18 else 0)

/-- Dodecahedron, reading R1: the count without coincidences between different cones. -/
def fD (n : ℕ) : ℕ :=
  if n = 0 then 162 else 12 * psi n + 120 * n * n + 198 * n + 114 + (if n % 2 = 0 then 6 else 0) - (if n % 3 = 0 then 120 else 0)

end HeptaFormula
