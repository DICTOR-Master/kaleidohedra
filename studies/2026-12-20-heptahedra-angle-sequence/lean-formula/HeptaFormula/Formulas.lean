import HeptaFormula.Farey
import HeptaAngles.Terms.O0
import HeptaAngles.Terms.O1
import HeptaAngles.Terms.O2
import HeptaAngles.Terms.O3
import HeptaAngles.Terms.O4
import HeptaAngles.Terms.O5
import HeptaAngles.Terms.O6
import HeptaAngles.Terms.O7
import HeptaAngles.Terms.O8
import HeptaAngles.Terms.O9
import HeptaAngles.Terms.T0
import HeptaAngles.Terms.T1
import HeptaAngles.Terms.T2
import HeptaAngles.Terms.T3
import HeptaAngles.Terms.T4
import HeptaAngles.Terms.T5
import HeptaAngles.Terms.T6
import HeptaAngles.Terms.T7
import HeptaAngles.Terms.T8
import HeptaAngles.Terms.T9
import HeptaAngles.Terms.T10
import HeptaAngles.Terms.C0
import HeptaAngles.Terms.C1
import HeptaAngles.Terms.C2
import HeptaAngles.Terms.C3
import HeptaAngles.Terms.C4
import HeptaAngles.Terms.C5
import HeptaAngles.Terms.C6
import HeptaAngles.Terms.C7
import HeptaAngles.Terms.I0
import HeptaAngles.Terms.I1
import HeptaAngles.Terms.I2
import HeptaAngles.Terms.I3
import HeptaAngles.Terms.I4
import HeptaAngles.Terms.I5
import HeptaAngles.Terms.I6
import HeptaAngles.Terms.I1r2
import HeptaAngles.Terms.I2r2
import HeptaAngles.Terms.I3r2
import HeptaAngles.Terms.I4r2
import HeptaAngles.Terms.I5r2
import HeptaAngles.Terms.I6r2
import HeptaAngles.Terms.D0
import HeptaAngles.Terms.D1
import HeptaAngles.Terms.D2
import HeptaAngles.Terms.D3
import HeptaAngles.Terms.D4
import HeptaAngles.Terms.D1r2
import HeptaAngles.Terms.D2r2
import HeptaAngles.Terms.D3r2
import HeptaAngles.Terms.D4r2

/-!
# Heptahedra angle formula: the formulas, and their agreement with the proved terms

`a1 s n`, `a2 s n` (readings R1, R2) are the counts of distinct angles defined from the 3D model in `HeptaAngles.Shells`.
The formulas below are sums of Euler's totient `φ` (and, for the cube, of the number of totatives below `m / 4`) plus a
quadratic part. Each agreement `a1 s n = formula n` is decided by the kernel for the shells whose terms are proved there.
For the dodecahedron there is no closed formula: `fD`, `fD2` count what the angles would be without coincidences between
different cones, and the theorems give the gap exactly.

With Claude (Anthropic).
-/

open HeptaAngles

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

theorem octahedron_formula_R1_0 : a1 octahedron 0 = fO 0 := by
  rw [oct_R1_0]
  decide +kernel

theorem octahedron_formula_R1_1 : a1 octahedron 1 = fO 1 := by
  rw [oct_R1_1]
  decide +kernel

theorem octahedron_formula_R1_2 : a1 octahedron 2 = fO 2 := by
  rw [oct_R1_2]
  decide +kernel

theorem octahedron_formula_R1_3 : a1 octahedron 3 = fO 3 := by
  rw [oct_R1_3]
  decide +kernel

theorem octahedron_formula_R1_4 : a1 octahedron 4 = fO 4 := by
  rw [oct_R1_4]
  decide +kernel

theorem octahedron_formula_R1_5 : a1 octahedron 5 = fO 5 := by
  rw [oct_R1_5]
  decide +kernel

theorem octahedron_formula_R1_6 : a1 octahedron 6 = fO 6 := by
  rw [oct_R1_6]
  decide +kernel

theorem octahedron_formula_R1_7 : a1 octahedron 7 = fO 7 := by
  rw [oct_R1_7]
  decide +kernel

theorem octahedron_formula_R1_8 : a1 octahedron 8 = fO 8 := by
  rw [oct_R1_8]
  decide +kernel

theorem octahedron_formula_R1_9 : a1 octahedron 9 = fO 9 := by
  rw [oct_R1_9]
  decide +kernel

/-- octahedron, reading R1: the formula gives the proved term for every shell `n < 10`. -/
theorem octahedron_formula_R1 : ∀ n, n < 10 → a1 octahedron n = fO n := by
  intro n hn
  interval_cases n
  · exact octahedron_formula_R1_0
  · exact octahedron_formula_R1_1
  · exact octahedron_formula_R1_2
  · exact octahedron_formula_R1_3
  · exact octahedron_formula_R1_4
  · exact octahedron_formula_R1_5
  · exact octahedron_formula_R1_6
  · exact octahedron_formula_R1_7
  · exact octahedron_formula_R1_8
  · exact octahedron_formula_R1_9

theorem tetrahedron_formula_R1_0 : a1 tetrahedron 0 = fT 0 := by
  rw [tet_R1_0]
  decide +kernel

theorem tetrahedron_formula_R1_1 : a1 tetrahedron 1 = fT 1 := by
  rw [tet_R1_1]
  decide +kernel

theorem tetrahedron_formula_R1_2 : a1 tetrahedron 2 = fT 2 := by
  rw [tet_R1_2]
  decide +kernel

theorem tetrahedron_formula_R1_3 : a1 tetrahedron 3 = fT 3 := by
  rw [tet_R1_3]
  decide +kernel

theorem tetrahedron_formula_R1_4 : a1 tetrahedron 4 = fT 4 := by
  rw [tet_R1_4]
  decide +kernel

theorem tetrahedron_formula_R1_5 : a1 tetrahedron 5 = fT 5 := by
  rw [tet_R1_5]
  decide +kernel

theorem tetrahedron_formula_R1_6 : a1 tetrahedron 6 = fT 6 := by
  rw [tet_R1_6]
  decide +kernel

theorem tetrahedron_formula_R1_7 : a1 tetrahedron 7 = fT 7 := by
  rw [tet_R1_7]
  decide +kernel

theorem tetrahedron_formula_R1_8 : a1 tetrahedron 8 = fT 8 := by
  rw [tet_R1_8]
  decide +kernel

theorem tetrahedron_formula_R1_9 : a1 tetrahedron 9 = fT 9 := by
  rw [tet_R1_9]
  decide +kernel

theorem tetrahedron_formula_R1_10 : a1 tetrahedron 10 = fT 10 := by
  rw [tet_R1_10]
  decide +kernel

/-- tetrahedron, reading R1: the formula gives the proved term for every shell `n < 11`. -/
theorem tetrahedron_formula_R1 : ∀ n, n < 11 → a1 tetrahedron n = fT n := by
  intro n hn
  interval_cases n
  · exact tetrahedron_formula_R1_0
  · exact tetrahedron_formula_R1_1
  · exact tetrahedron_formula_R1_2
  · exact tetrahedron_formula_R1_3
  · exact tetrahedron_formula_R1_4
  · exact tetrahedron_formula_R1_5
  · exact tetrahedron_formula_R1_6
  · exact tetrahedron_formula_R1_7
  · exact tetrahedron_formula_R1_8
  · exact tetrahedron_formula_R1_9
  · exact tetrahedron_formula_R1_10

theorem cube_formula_R1_0 : a1 cube 0 = fC 0 := by
  rw [cube_R1_0]
  decide +kernel

theorem cube_formula_R1_1 : a1 cube 1 = fC 1 := by
  rw [cube_R1_1]
  decide +kernel

theorem cube_formula_R1_2 : a1 cube 2 = fC 2 := by
  rw [cube_R1_2]
  decide +kernel

theorem cube_formula_R1_3 : a1 cube 3 = fC 3 := by
  rw [cube_R1_3]
  decide +kernel

theorem cube_formula_R1_4 : a1 cube 4 = fC 4 := by
  rw [cube_R1_4]
  decide +kernel

theorem cube_formula_R1_5 : a1 cube 5 = fC 5 := by
  rw [cube_R1_5]
  decide +kernel

theorem cube_formula_R1_6 : a1 cube 6 = fC 6 := by
  rw [cube_R1_6]
  decide +kernel

theorem cube_formula_R1_7 : a1 cube 7 = fC 7 := by
  rw [cube_R1_7]
  decide +kernel

/-- cube, reading R1: the formula gives the proved term for every shell `n < 8`. -/
theorem cube_formula_R1 : ∀ n, n < 8 → a1 cube n = fC n := by
  intro n hn
  interval_cases n
  · exact cube_formula_R1_0
  · exact cube_formula_R1_1
  · exact cube_formula_R1_2
  · exact cube_formula_R1_3
  · exact cube_formula_R1_4
  · exact cube_formula_R1_5
  · exact cube_formula_R1_6
  · exact cube_formula_R1_7

theorem icosahedron_formula_R1_0 : a1 icosahedron 0 = fI 0 := by
  rw [ico_R1_0]
  decide +kernel

theorem icosahedron_formula_R1_1 : a1 icosahedron 1 = fI 1 := by
  rw [ico_R1_1]
  decide +kernel

theorem icosahedron_formula_R1_2 : a1 icosahedron 2 = fI 2 := by
  rw [ico_R1_2]
  decide +kernel

theorem icosahedron_formula_R1_3 : a1 icosahedron 3 = fI 3 := by
  rw [ico_R1_3]
  decide +kernel

theorem icosahedron_formula_R1_4 : a1 icosahedron 4 = fI 4 := by
  rw [ico_R1_4]
  decide +kernel

theorem icosahedron_formula_R1_5 : a1 icosahedron 5 = fI 5 := by
  rw [ico_R1_5]
  decide +kernel

theorem icosahedron_formula_R1_6 : a1 icosahedron 6 = fI 6 := by
  rw [ico_R1_6]
  decide +kernel

/-- icosahedron, reading R1: the formula gives the proved term for every shell `n < 7`. -/
theorem icosahedron_formula_R1 : ∀ n, n < 7 → a1 icosahedron n = fI n := by
  intro n hn
  interval_cases n
  · exact icosahedron_formula_R1_0
  · exact icosahedron_formula_R1_1
  · exact icosahedron_formula_R1_2
  · exact icosahedron_formula_R1_3
  · exact icosahedron_formula_R1_4
  · exact icosahedron_formula_R1_5
  · exact icosahedron_formula_R1_6

theorem icosahedron_formula_R2_0 : a2 icosahedron 0 = fI2 0 := by
  rw [ico_R2_0]
  decide +kernel

theorem icosahedron_formula_R2_1 : a2 icosahedron 1 = fI2 1 := by
  rw [ico_R2_1]
  decide +kernel

theorem icosahedron_formula_R2_2 : a2 icosahedron 2 = fI2 2 := by
  rw [ico_R2_2]
  decide +kernel

theorem icosahedron_formula_R2_3 : a2 icosahedron 3 = fI2 3 := by
  rw [ico_R2_3]
  decide +kernel

theorem icosahedron_formula_R2_4 : a2 icosahedron 4 = fI2 4 := by
  rw [ico_R2_4]
  decide +kernel

theorem icosahedron_formula_R2_5 : a2 icosahedron 5 = fI2 5 := by
  rw [ico_R2_5]
  decide +kernel

theorem icosahedron_formula_R2_6 : a2 icosahedron 6 = fI2 6 := by
  rw [ico_R2_6]
  decide +kernel

/-- icosahedron, reading R2: the formula gives the proved term for every shell `n < 7`. -/
theorem icosahedron_formula_R2 : ∀ n, n < 7 → a2 icosahedron n = fI2 n := by
  intro n hn
  interval_cases n
  · exact icosahedron_formula_R2_0
  · exact icosahedron_formula_R2_1
  · exact icosahedron_formula_R2_2
  · exact icosahedron_formula_R2_3
  · exact icosahedron_formula_R2_4
  · exact icosahedron_formula_R2_5
  · exact icosahedron_formula_R2_6

theorem dodecahedron_gap_R1_0 : fD 0 = a1 dodecahedron 0 + 0 := by
  rw [dod_R1_0]
  decide +kernel

theorem dodecahedron_gap_R1_1 : fD 1 = a1 dodecahedron 1 + 0 := by
  rw [dod_R1_1]
  decide +kernel

theorem dodecahedron_gap_R1_2 : fD 2 = a1 dodecahedron 2 + 12 := by
  rw [dod_R1_2]
  decide +kernel

theorem dodecahedron_gap_R1_3 : fD 3 = a1 dodecahedron 3 + 48 := by
  rw [dod_R1_3]
  decide +kernel

theorem dodecahedron_gap_R1_4 : fD 4 = a1 dodecahedron 4 + 36 := by
  rw [dod_R1_4]
  decide +kernel

/-- Dodecahedron, reading R1: the structural count exceeds the proved term by exactly `[0, 0, 12, 48, 36]` (shells `0..4`). -/
theorem dodecahedron_gap_R1 :
    fD 0 = a1 dodecahedron 0 + 0 ∧
    fD 1 = a1 dodecahedron 1 + 0 ∧
    fD 2 = a1 dodecahedron 2 + 12 ∧
    fD 3 = a1 dodecahedron 3 + 48 ∧
    fD 4 = a1 dodecahedron 4 + 36 :=
  ⟨dodecahedron_gap_R1_0, dodecahedron_gap_R1_1, dodecahedron_gap_R1_2, dodecahedron_gap_R1_3, dodecahedron_gap_R1_4⟩

theorem dodecahedron_gap_R2_0 : fD2 0 = a2 dodecahedron 0 + 0 := by
  rw [dod_R2_0]
  decide +kernel

theorem dodecahedron_gap_R2_1 : fD2 1 = a2 dodecahedron 1 + 0 := by
  rw [dod_R2_1]
  decide +kernel

theorem dodecahedron_gap_R2_2 : fD2 2 = a2 dodecahedron 2 + 0 := by
  rw [dod_R2_2]
  decide +kernel

theorem dodecahedron_gap_R2_3 : fD2 3 = a2 dodecahedron 3 + 24 := by
  rw [dod_R2_3]
  decide +kernel

theorem dodecahedron_gap_R2_4 : fD2 4 = a2 dodecahedron 4 + 0 := by
  rw [dod_R2_4]
  decide +kernel

/-- Dodecahedron, reading R2: the structural count exceeds the proved term by exactly `[0, 0, 0, 24, 0]` (shells `0..4`). -/
theorem dodecahedron_gap_R2 :
    fD2 0 = a2 dodecahedron 0 + 0 ∧
    fD2 1 = a2 dodecahedron 1 + 0 ∧
    fD2 2 = a2 dodecahedron 2 + 0 ∧
    fD2 3 = a2 dodecahedron 3 + 24 ∧
    fD2 4 = a2 dodecahedron 4 + 0 :=
  ⟨dodecahedron_gap_R2_0, dodecahedron_gap_R2_1, dodecahedron_gap_R2_2, dodecahedron_gap_R2_3, dodecahedron_gap_R2_4⟩

end HeptaFormula
