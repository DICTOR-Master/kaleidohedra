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

/-! ## 12-X-0: P = (1/5, 1/3, 7/15) off the medians, d = L = 3/2 -/

def c12x0Corners : List Q3 :=
  [![3 / 2, 3 / 2, 3 / 2], ![19 / 5, 8 / 3, 38 / 15], ![1 / 3, -4 / 5, 7 / 15], ![5 / 2, 1 / 2, 3 / 2], ![7 / 15, 1 / 3, -4 / 5], ![5 / 2, 3 / 2, 1 / 2], ![-3 / 2, -3 / 2, -3 / 2], ![6 / 5, -8 / 15, -2 / 3], ![-1 / 2, -5 / 2, -3 / 2], ![-1 / 2, -3 / 2, -5 / 2], ![-11 / 5, -10 / 3, -52 / 15]]

def c12x0Mots : Fin 6 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]], ![3, 3, 3]⟩,
  ⟨![![-1, 0, 0], ![0, 0, -1], ![0, -1, 0]], ![3, 3, 3]⟩,
  ⟨![![0, 0, -1], ![0, -1, 0], ![-1, 0, 0]], ![3, 3, 3]⟩]

def c12x0Normals : List Q3 :=
  [![1, -2, 1], ![13, 4, -17], ![74, -61, -61], ![83, -43, 2], ![2, -1, -1], ![61, 61, -74], ![1, 1, -2], ![61, -74, 61], ![49, 94, -95], ![95, -49, -94], ![5, -22, 23], ![22, -23, -5], ![979, -56, -911], ![56, 911, -979], ![22, -5, -23], ![2, 17, -19], ![7, -20, 7], ![19, -2, -17], ![17, -19, 2], ![2, -19, 17], ![19, -17, -2], ![17, 2, -19], ![979, -911, -56], ![911, -979, 56], ![7, 7, -20], ![20, -7, -7], ![23, 5, -22], ![5, 23, -22], ![23, -22, 5], ![31, 31, -104], ![32, -13, -13], ![4, -17, 13], ![59, 59, -76], ![17, -13, -4], ![2, 11, -13], ![11, -16, 11], ![13, -2, -11], ![28, -17, -17], ![104, -31, -31], ![13, -32, 13], ![76, -59, -59], ![11, 11, -16], ![11, -13, 2], ![17, -28, 17], ![31, -104, 31], ![13, 13, -32], ![59, -76, 59], ![16, -11, -11], ![17, 17, -28], ![17, -4, -13], ![13, -17, 4], ![11, 2, -13], ![2, -13, 11], ![4, 13, -17], ![13, -11, -2], ![64, -701, 649], ![13, 13, -14], ![649, 64, -701], ![14, -13, -13], ![13, -14, 13], ![77, -103, 86], ![67, -14, -23], ![2893, -887, -1292], ![56, -979, 911], ![133, -146, 43], ![2, 83, -43], ![86, 77, -103], ![23, -67, 14], ![1292, -2893, 887], ![911, 56, -979], ![43, 133, -146], ![701, -649, -64], ![43, -2, -83], ![103, -86, -77], ![94, -95, 49], ![14, 23, -67], ![887, 1292, -2893], ![146, -43, -133], ![701, -64, -649], ![43, -83, -2], ![103, -77, -86], ![94, 49, -95], ![14, -67, 23], ![887, -2893, 1292], ![146, -133, -43], ![64, 649, -701], ![83, 2, -43], ![77, 86, -103], ![49, -95, 94], ![67, -23, -14], ![2893, -1292, -887], ![133, 43, -146], ![649, -701, 64], ![2, -43, 83], ![86, -103, 77], ![95, -94, -49], ![23, 14, -67], ![1292, 887, -2893], ![43, -146, 133]]

def c12x0Basis : Fin 3 → Q3 := ![![1, -2, 1], ![2, -1, -1], ![6, 6, 6]]

def c12x0Cert : Cert where
  corners := c12x0Corners
  m := 6
  mot := c12x0Mots
  basis := c12x0Basis
  reach := 1
  normals := c12x0Normals
  tets := [(0, 7, 5, 1), (0, 7, 1, 3), (0, 3, 2, 8), (0, 7, 3, 8), (0, 9, 5, 7), (0, 9, 4, 5), (0, 10, 8, 2), (0, 10, 2, 6), (0, 10, 9, 7), (0, 10, 7, 8), (0, 6, 4, 9), (0, 6, 9, 10)]

theorem c12x0Cert_rest : (c12x0Cert.orthoOK && c12x0Cert.normalsOK && c12x0Cert.detOK && c12x0Cert.reachOK && c12x0Cert.tetsIdxOK &&
    c12x0Cert.tetSepOK && c12x0Cert.volOK) = true := by decide +kernel

end GoldbergRevisited
