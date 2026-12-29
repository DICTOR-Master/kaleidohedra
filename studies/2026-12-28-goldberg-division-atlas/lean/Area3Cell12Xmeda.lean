import Area3Instances
/-!
# Area 3 (29 Dec 2026): members of Goldberg's 12-X and 12-X-0 with P off the medians

Written by `scripts/area3_gen_12x.py` of the atlas study. Goldberg, Part VII: 12-X is the hexagonal cell
`E₁ O₁₂ E₂ O₂₃ E₃ O₃₁` (the `O` the mirror images of an inner point `P` of the triangle in its sides) with caps of rise `d` at
both ends; with `P` on a median it is a union of four 7-XXIX-1 (Part VII). The cell of the atlas study's
area 4 (`fa4_12x.py`) is placed with the layer normal along `(1, 1, 1)`; then the 120 degree turns about `E₁` and the
half-turn about the line `E₁E₂` at height `L` are rational isometries, and the certificate of Part I checks the tiling of
the solid itself: six placed copies and the lattice `(1, -2, 1)`, `(2, -1, -1)`, `4L (1, 1, 1)`. Members: two with `P` off
the medians (12-X and the reduced 12-X-0, `d = L`), one on a median as a control. The theorem for every `P` (area 4) is not
proved here. Rows: checked by the generator (12 quadrilaterals, 24 edges; reduced: 6 quadrilaterals, 6 triangles, 21 edges).
With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-! ## 12-X: P = (1/4, 1/2, 1/4) on a median (the union of four 7-XXIX-1), L = 2, d = 1 -/

def c12xmCorners : List Q3 :=
  [![2, 2, 2], ![15 / 4, 5 / 2, 11 / 4], ![3 / 2, 1 / 4, 5 / 4], ![3, 1, 2], ![5 / 4, 3 / 2, 1 / 4], ![3, 2, 1], ![-2, -2, -2], ![-1 / 2, -7 / 4, -3 / 4], ![-3 / 4, -1 / 2, -7 / 4], ![9 / 4, 1 / 4, 1 / 2], ![-1, -3, -2], ![1 / 4, -7 / 4, -3 / 2], ![-1, -2, -3], ![-9 / 4, -7 / 2, -13 / 4]]

def c12xmMots : Fin 6 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]], ![4, 4, 4]⟩,
  ⟨![![-1, 0, 0], ![0, 0, -1], ![0, -1, 0]], ![4, 4, 4]⟩,
  ⟨![![0, 0, -1], ![0, -1, 0], ![-1, 0, 0]], ![4, 4, 4]⟩]

def c12xmNormals : List Q3 :=
  [![7, -5, -5], ![5, -7, 5], ![5, 5, -7], ![1, 1, -2], ![1, -2, 1], ![2, -1, -1], ![1, 1, 1], ![1, 1, -3], ![3, -1, -1], ![1, -3, 1], ![4, 1, -5], ![5, -4, -1], ![1, 4, -5], ![5, -1, -4], ![1, -5, 4], ![4, -5, 1], ![1, -1, 1], ![1, 1, -1], ![1, -1, -1], ![7, 7, -11], ![11, -7, -7], ![7, -11, 7], ![0, 1, -1], ![1, -1, 0], ![1, 0, -1], ![73, -23, -35], ![35, -73, 23], ![23, 35, -73], ![23, -73, 35], ![73, -35, -23], ![35, 23, -73], ![1, -5, 1], ![1, 1, -5], ![5, -1, -1], ![7, -5, 7], ![11, 11, -25], ![1, 7, -8], ![17, 5, -19], ![7, 91, -101], ![7, 7, -5], ![25, -11, -11], ![8, -1, -7], ![19, -17, -5], ![1, 13, -11], ![5, -7, -7], ![11, -25, 11], ![7, -8, 1], ![5, -19, 17], ![11, -1, -13], ![11, -13, -1], ![7, -101, 91], ![1, -11, 13], ![11, 23, -25], ![19, 7, -17], ![5, -1, -3], ![13, -11, 1], ![25, -11, -23], ![17, -19, -7], ![3, -5, 1], ![101, -7, -91], ![23, -25, 11], ![7, -17, 19], ![1, 3, -5], ![91, -101, 7], ![7, 1, -8], ![23, 11, -25], ![7, 19, -17], ![5, 17, -19], ![1, -5, 3], ![91, 7, -101], ![1, -8, 7], ![11, -25, 23], ![19, -17, 7], ![17, -19, 5], ![5, -3, -1], ![13, 1, -11], ![8, -7, -1], ![25, -23, -11], ![17, -7, -19], ![19, -5, -17], ![3, 1, -5], ![101, -91, -7]]

def c12xmBasis : Fin 3 → Q3 := ![![1, -2, 1], ![2, -1, -1], ![8, 8, 8]]

def c12xmCert : Cert where
  corners := c12xmCorners
  m := 6
  mot := c12xmMots
  basis := c12xmBasis
  reach := 1
  normals := c12xmNormals
  tets := [(0, 5, 1, 3), (0, 5, 3, 9), (0, 3, 2, 7), (0, 3, 7, 10), (0, 11, 9, 3), (0, 11, 3, 10), (0, 12, 5, 9), (0, 12, 9, 11), (0, 12, 8, 4), (0, 12, 4, 5), (0, 7, 6, 13), (0, 7, 13, 10), (0, 13, 6, 8), (0, 13, 8, 12), (0, 11, 10, 13), (0, 11, 13, 12)]

theorem c12xmCert_rest : (c12xmCert.orthoOK && c12xmCert.normalsOK && c12xmCert.detOK && c12xmCert.reachOK && c12xmCert.tetsIdxOK &&
    c12xmCert.tetSepOK && c12xmCert.volOK) = true := by decide +kernel

end GoldbergRevisited
