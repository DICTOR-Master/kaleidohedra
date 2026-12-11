module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.Statement

@[expose] public section

/-!
# Goldberg's 7-XXI (1/12 of the truncated octahedron) and 7-XXII-0 (1/8 of it): kernel-checked certificates

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table and text p. 182. Both pieces are single
shapes (no parameters), so one exact certificate each proves the class.

The truncated octahedron `|x|, |y|, |z| ≤ 2`, `|x| + |y| + |z| ≤ 3` (corners the permutations of `(0, ±1, ±2)`) tiles
space by the body-centred cubic lattice spanned by `(4, 0, 0)`, `(0, 4, 0)`, `(2, 2, 2)`.

* **7-XXI**: its part in the cone `x ≥ y`, `x ≥ z`, `y + z ≥ 0` (planes through the centre and alternate edge
  midpoints); the twelve rotations of the tetrahedral group carry it onto the twelve parts. Corners computed exactly
  (`scripts/gen7XXI.py XXI`): 10 corners, 7 faces.
* **7-XXII-0**: its part in `z ≥ 0` between the half-planes through the `z`-axis in the directions `(1, 1/2)` and
  `(-1/2, 1)` (Goldberg's 7-XXII at `t = 1/2`, the planes through corners); the four quarter-turns about the `z`-axis
  and their compositions with the half-turn about the `x`-axis give the eight parts. 9 corners, 7 faces.

Each certificate (`Cert`, `Tiling.lean`) is checked by `decide +kernel`: the copies and their lattice translates are
pairwise separated by planes, and their volumes add up to the covolume 32.
-/

namespace GoldbergRevisited

open Set

def t21Corners : List Q3 :=
  [![2, 1, 0], ![2, 0, 1], ![2, 1 / 2, -1 / 2], ![2, -1 / 2, 1 / 2], ![3 / 2, 3 / 2, 0], ![3 / 2, 0, 3 / 2], ![1, 1, 1], ![1, 1, -1], ![1, -1, 1], ![0, 0, 0]]

def t21Mots : Fin 12 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, -1], ![-1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, 1], ![-1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 0, 1], ![-1, 0, 0], ![0, -1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 0, -1], ![-1, 0, 0], ![0, 1, 0]], ![0, 0, 0]⟩]

def t21Normals : List Q3 :=
  [![1, 0, 0], ![1, 1, 1], ![1, 1, -1], ![1, -1, 1], ![0, 1, 1], ![1, -1, 0], ![1, 0, -1], ![1, -1, -1], ![1, 1, 0], ![1, 0, 1], ![0, 1, -1], ![0, 0, 1], ![0, 1, 0], ![7, 1, 3], ![2, -1, 0], ![1, -2, -6], ![1, 1, 3], ![1, -2, 1], ![1, -2, -1], ![1, -2, -3], ![1, -2, 2], ![7, -1, -3], ![2, 1, 0], ![1, -1, -3], ![1, 2, -1], ![1, 2, 1], ![1, 2, 3], ![1, 2, -2], ![1, 2, 6], ![7, -1, 3], ![1, -2, 6], ![1, -1, 3], ![1, 2, -6], ![1, 2, -3], ![1, 2, 2], ![7, 1, -3], ![1, 1, -3], ![1, -2, 3], ![1, -2, -2], ![1, 3, 7], ![1, 0, -2], ![1, 3, 1], ![2, -1, -1], ![2, 1, -1], ![2, 3, -1], ![2, -2, -1], ![2, 6, -1], ![1, -3, -7], ![1, 0, 2], ![1, -3, -1], ![2, 1, 1], ![2, -1, 1], ![2, -6, 1], ![2, -3, 1], ![2, 2, 1], ![1, -3, 7], ![1, -3, 1], ![2, -6, -1], ![2, -3, -1], ![2, 2, -1], ![1, 3, -7], ![1, 3, -1], ![2, 3, 1], ![2, -2, 1], ![2, 6, 1], ![3, 7, 1], ![0, 2, -1], ![3, 1, 1], ![1, 1, -2], ![1, -1, 2], ![3, -1, 2], ![2, 1, -2], ![6, -1, 2], ![3, -7, -1], ![3, -1, -1], ![3, 1, -2], ![2, -1, 2], ![6, 1, -2], ![3, -7, 1], ![0, 2, 1], ![3, -1, 1], ![1, -1, -2], ![1, 1, 2], ![3, 1, 2], ![2, -1, -2], ![6, 1, 2], ![3, 7, -1], ![3, 1, -1], ![3, -1, -2], ![2, 1, 2], ![6, -1, -2]]

def t21Basis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![2, 2, 2]]

def t21Cert : Cert where
  corners := t21Corners
  m := 12
  mot := t21Mots
  basis := t21Basis
  reach := 2
  normals := t21Normals
  tets := [(0, 3, 1, 5), (0, 3, 5, 8), (0, 6, 4, 7), (0, 6, 7, 9), (0, 8, 5, 6), (0, 8, 6, 9), (0, 9, 7, 2), (0, 9, 2, 3), (0, 9, 3, 8)]

theorem t21Cert_check : t21Cert.check = true := by decide +kernel

/-- **Goldberg's 7-XXI**: the part of the truncated octahedron in the cone `x ≥ y`, `x ≥ z`, `y + z ≥ 0` (its corners) -/
def goldberg7XXI : Set Space :=
  convexHull ℝ {!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 1 / 2, -1 / 2], !₂[2, -1 / 2, 1 / 2], !₂[3 / 2, 3 / 2, 0], !₂[3 / 2, 0, 3 / 2], !₂[1, 1, 1], !₂[1, 1, -1], !₂[1, -1, 1], !₂[0, 0, 0]}

theorem t21Cert_piece : t21Cert.piece = goldberg7XXI := by
  rw [Cert.piece, hullL, goldberg7XXI]
  congr 1
  simp only [t21Cert, t21Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

/-- **7-XXI fills space** -/
theorem goldberg7XXI_fillsSpace : FillsSpace goldberg7XXI :=
  t21Cert_piece ▸ Cert.fillsSpace t21Cert_check

def t22Corners : List Q3 :=
  [![2, 1, 0], ![1, 2, 0], ![0, 2, 1], ![-1, 2, 0], ![0, 1, 2], ![2 / 3, 1 / 3, 2], ![-1 / 3, 2 / 3, 2], ![0, 0, 2], ![0, 0, 0]]

def t22Mots : Fin 8 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![1, 0, 0], ![0, 0, -1]], ![0, 0, 0]⟩]

def t22Normals : List Q3 :=
  [![1, 1, 1], ![0, 0, 1], ![1, -2, 0], ![0, 1, 0], ![1, -1, -1], ![2, 1, 0], ![1, 0, 0], ![1, 1, -1], ![1, -1, 1], ![1, 2, 0], ![2, -1, 0], ![0, 1, -1], ![1, 3, -1], ![3, 9, 5], ![4, 2, 5], ![7, 5, 9], ![2, 6, 5], ![1, 0, 1], ![3, -1, 1], ![9, -3, -5], ![2, -4, -5], ![5, -7, -9], ![6, -2, -5], ![0, 1, 1], ![1, 3, 1], ![3, 9, -5], ![4, 2, -5], ![7, 5, -9], ![2, 6, -5], ![1, 0, -1], ![3, -1, -1], ![9, -3, 5], ![2, -4, 5], ![5, -7, 9], ![6, -2, 5], ![1, -3, 1], ![3, -9, -5], ![4, -2, -5], ![7, -5, -9], ![2, -6, -5], ![3, 1, -1], ![9, 3, 5], ![2, 4, 5], ![5, 7, 9], ![6, 2, 5], ![1, -3, -1], ![3, -9, 5], ![4, -2, 5], ![7, -5, 9], ![2, -6, 5], ![3, 1, 1], ![9, 3, -5], ![2, 4, -5], ![5, 7, -9], ![6, 2, -5]]

def t22Basis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![2, 2, 2]]

def t22Cert : Cert where
  corners := t22Corners
  m := 8
  mot := t22Mots
  basis := t22Basis
  reach := 2
  normals := t22Normals
  tets := [(0, 2, 1, 3), (0, 5, 4, 6), (0, 5, 6, 7), (0, 6, 4, 2), (0, 6, 2, 3), (0, 7, 6, 3), (0, 7, 3, 8)]

theorem t22Cert_check : t22Cert.check = true := by decide +kernel

/-- **Goldberg's 7-XXII-0**: the part of the truncated octahedron in `z ≥ 0` between the half-planes through the
`z`-axis in the directions `(1, 1/2)` and `(-1/2, 1)` (its corners) -/
def goldberg7XXII0 : Set Space :=
  convexHull ℝ {!₂[2, 1, 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[-1, 2, 0], !₂[0, 1, 2], !₂[2 / 3, 1 / 3, 2], !₂[-1 / 3, 2 / 3, 2], !₂[0, 0, 2], !₂[0, 0, 0]}

theorem t22Cert_piece : t22Cert.piece = goldberg7XXII0 := by
  rw [Cert.piece, hullL, goldberg7XXII0]
  congr 1
  simp only [t22Cert, t22Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

/-- **7-XXII-0 fills space** -/
theorem goldberg7XXII0_fillsSpace : FillsSpace goldberg7XXII0 :=
  t22Cert_piece ▸ Cert.fillsSpace t22Cert_check

end GoldbergRevisited
