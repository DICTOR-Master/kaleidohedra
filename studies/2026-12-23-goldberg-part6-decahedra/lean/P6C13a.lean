module

public import GoldbergRevisited.P5TetRow
public import GoldbergRevisited.P6C13Cut

@[expose] public section

/-!
# Goldberg's 13-I fills space: the tiling certificate (part 1)

The certificate `p5c13Cert` of Goldberg's 13-I and the first half of its separation check, copied unchanged from the Part V
entry (DICTOR-Master/goldberg-revisited-part5-lean at daea0f8, module `P5C13`), so that the Part VI halves of 13-I
(10-X, 10-XI; module `P6C13Cut`) rest on a tiling proved in this library. Only the imports differ.

* the tiling: the four quarter turns about the `z` axis, the odd ones with a rise of one layer, and the lattice `(1,0,0)`,
  `(0,1,0)`, `(0,0,2)`; checked by the kernel in parts.

DICTO, with Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

section P5C13

/-- the corners of the cell -/
def p5c13Corners : List Q3 := [![-13/80, 27/80, 0], ![-7/80, 33/80, -1], ![-7/80, 33/80, 1], ![-3/50, 3/100, 0], ![0, 0, -1/2], ![0, 0, 1/2], ![3/100, 3/50, -1], ![3/100, 3/50, 1], ![3/50, -3/100, 0], ![7/80, 47/80, -1], ![7/80, 47/80, 1], ![13/80, 53/80, 0], ![27/80, 13/80, -1], ![27/80, 13/80, 1], ![33/80, 7/80, 0], ![11/25, 47/100, -1], ![11/25, 47/100, 1], ![47/100, 14/25, 0], ![1/2, 1/2, -1/2], ![1/2, 1/2, 1/2], ![53/100, 11/25, 0]]

/-- the quarter turns about the `z` axis, the odd ones with a rise of one layer -/
def p5c13Mots : Fin 4 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]], ![0, 0, 1]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]], ![0, 0, 1]⟩]

noncomputable def p5c13Cert : Cert where
  corners := p5c13Corners
  m := 4
  mot := p5c13Mots
  basis := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 2]]
  reach := 1
  normals := [![0, 0, 1], ![400, 920, 39], ![920, -400, -39], ![410, -2770, -357], ![2770, 410, -357], ![280, 800, -449], ![280, 800, 449], ![800, -1320, -631], ![890, -2530, 357], ![43, 3, 10], ![400, 680, -81], ![120, -40, 67], ![2530, 890, 357], ![3, -43, 10], ![680, -400, 81], ![1, 3, 1], ![3, -1, -1], ![2890, 770, -81], ![11080, 1640, -2759], ![40, -120, 41], ![770, -2890, -81], ![680, -400, -81], ![400, 680, 81], ![1470, 890, -123], ![230, -2110, 141], ![1470, 890, 123], ![400, 920, -39], ![89, -253, -41], ![120, 40, 41], ![40, 120, 67], ![2110, 230, 141], ![890, -1470, 123], ![890, -1470, -123], ![253, 89, -41], ![230, -2110, -141], ![40, -120, -41], ![120, -40, -67], ![1, 3, -1], ![800, -280, 449], ![400, 920, -491], ![800, -280, -449], ![400, 920, 491], ![3, -43, -10], ![770, -2890, 81], ![89, -253, 41], ![890, -2530, -357], ![1640, -11080, 2759], ![800, -1320, 631], ![1640, -11080, -2759], ![410, -2770, 357], ![2110, 230, -141], ![120, 40, -41], ![40, 120, -67], ![3, -1, 1], ![920, -400, 491], ![920, -400, -491], ![920, -400, 39], ![43, 3, -10], ![2890, 770, 81], ![253, 89, 41], ![2530, 890, -357], ![11080, 1640, 2759], ![1320, 800, 631], ![1320, 800, -631], ![2770, 410, 357], ![30, 10, 3], ![30, 10, -3], ![10, -30, -3], ![10, -30, 3], ![10, 30, -3], ![10, 30, 3], ![30, -10, -3], ![30, -10, 3], ![1, -1, 0], ![1, 2, 0], ![2, 1, 0], ![1, 1, 0], ![1, -2, 0], ![2, -1, 0]]
  tets := [(0, 1, 6, 12), (0, 1, 12, 15), (0, 1, 15, 9), (0, 2, 7, 13), (0, 2, 13, 16), (0, 2, 16, 10), (0, 3, 4, 8), (0, 3, 8, 5), (0, 4, 6, 12), (0, 4, 12, 14), (0, 4, 14, 8), (0, 5, 7, 13), (0, 5, 13, 14), (0, 5, 14, 8), (0, 9, 11, 17), (0, 9, 17, 18), (0, 9, 18, 15), (0, 10, 11, 17), (0, 10, 17, 19), (0, 10, 19, 16), (0, 12, 14, 20), (0, 12, 20, 18), (0, 12, 18, 15), (0, 13, 14, 20), (0, 13, 20, 19), (0, 13, 19, 16), (0, 17, 18, 20), (0, 17, 20, 19)]

theorem p5c13Cert_rest0 : (p5c13Cert.orthoOK && p5c13Cert.normalsOK && p5c13Cert.detOK && p5c13Cert.tetsIdxOK &&
    p5c13Cert.volOK) = true := by decide +kernel

theorem p5c13Cert_reach0 : (p5c13Cert.allCorners.all fun u => p5c13Cert.allCorners.all fun w =>
    decide (dotQ (p5c13Cert.dual 0) u - dotQ (p5c13Cert.dual 0) w < ((p5c13Cert.reach : ℚ) + 1) * p5c13Cert.delta)) = true := by
  decide +kernel

theorem p5c13Cert_reach1 : (p5c13Cert.allCorners.all fun u => p5c13Cert.allCorners.all fun w =>
    decide (dotQ (p5c13Cert.dual 1) u - dotQ (p5c13Cert.dual 1) w < ((p5c13Cert.reach : ℚ) + 1) * p5c13Cert.delta)) = true := by
  decide +kernel

theorem p5c13Cert_reach2 : (p5c13Cert.allCorners.all fun u => p5c13Cert.allCorners.all fun w =>
    decide (dotQ (p5c13Cert.dual 2) u - dotQ (p5c13Cert.dual 2) w < ((p5c13Cert.reach : ℚ) + 1) * p5c13Cert.delta)) = true := by
  decide +kernel

theorem p5c13Cert_c0_0 : p5c13Cert.sepCell ⟨0, by decide⟩ ⟨0, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c0_1 : p5c13Cert.sepCell ⟨0, by decide⟩ ⟨1, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c0_2 : p5c13Cert.sepCell ⟨0, by decide⟩ ⟨2, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c0_3 : p5c13Cert.sepCell ⟨0, by decide⟩ ⟨3, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_row0 : p5c13Cert.sepRow ⟨0, by decide⟩ = true := Cert.sepRow_of fun ⟨j, hj⟩ => by
  have hj' : j < 4 := hj
  interval_cases j
  exacts [p5c13Cert_c0_0, p5c13Cert_c0_1, p5c13Cert_c0_2, p5c13Cert_c0_3]

theorem p5c13Cert_tet0 : p5c13Cert.tetRow ⟨0, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c1_0 : p5c13Cert.sepCell ⟨1, by decide⟩ ⟨0, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c1_1 : p5c13Cert.sepCell ⟨1, by decide⟩ ⟨1, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c1_2 : p5c13Cert.sepCell ⟨1, by decide⟩ ⟨2, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_c1_3 : p5c13Cert.sepCell ⟨1, by decide⟩ ⟨3, by decide⟩ = true := by decide +kernel

theorem p5c13Cert_row1 : p5c13Cert.sepRow ⟨1, by decide⟩ = true := Cert.sepRow_of fun ⟨j, hj⟩ => by
  have hj' : j < 4 := hj
  interval_cases j
  exacts [p5c13Cert_c1_0, p5c13Cert_c1_1, p5c13Cert_c1_2, p5c13Cert_c1_3]

theorem p5c13Cert_tet1 : p5c13Cert.tetRow ⟨1, by decide⟩ = true := by decide +kernel

end P5C13

end GoldbergRevisited
