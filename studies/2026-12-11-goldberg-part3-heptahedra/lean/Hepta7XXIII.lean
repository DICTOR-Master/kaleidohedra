module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.Statement

@[expose] public section

/-!
# Goldberg's 7-XXIII (1/4 of the ten-of-diamonds) and 7-XXIV (1/2 of it): kernel-checked certificates

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table ("singular") and text p. 182; the
ten-of-diamonds from M. Goldberg, Several new space-filling polyhedra, Geom. Dedicata 5 (1976) §4: a Sommerville No. 1
tetrahedron with a No. 4 on each face, here with corners `(±1, 0, 0)`, `(0, ±1, 1)`, `(0, ±1/2, 0)`, `(±1/2, 0, 1)`. Two-colour
the No. 1 honeycomb; every tetrahedron of one colour with the four No. 4 of its neighbours is a ten-of-diamonds, and these
tile space (period lattice `2ℤ³`, as built in the 5 Dec study, `scripts/heptahedra.py`).

* **7-XXIV**: the half `x ≤ 0` of the ten-of-diamonds (the plane through its axis and a diagonal of each diamond); the
  half-turn about the `z`-axis gives the other half. 6 corners, 7 faces (F43).
* **7-XXIII**: the half `z ≤ 1/2` of 7-XXIV (the octagon-ten, midway between the diamonds, halved through the axis
  and the short diagonal of its diamond); 8 corners, 7 faces (F29).

Both pieces are single shapes, so one exact certificate each proves the class. The motions of the 12 (24) placed copies
are read off the 5 Dec tiling (`scripts/gen_td.py`) and the certificates are checked by `decide +kernel`.
-/

namespace GoldbergRevisited

open Set

def t24Corners : List Q3 :=
  [![-1, 0, 0], ![0, 1 / 2, 0], ![0, -1 / 2, 0], ![0, 1, 1], ![0, -1, 1], ![-1 / 2, 0, 1]]

def t24Mots : Fin 12 → Mot := ![
  ⟨![![-1, 0, 0], ![0, 0, 1], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, 0, 1], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 1, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![-1, 0, 0]], ![0, 1, 0]⟩,
  ⟨![![0, 1, 0], ![1, 0, 0], ![0, 0, 1]], ![1, 1, 0]⟩,
  ⟨![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]], ![1, 1, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![1, 1, 1]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![1, 1, 1]⟩,
  ⟨![![0, 0, -1], ![0, 1, 0], ![1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, -1], ![0, 1, 0], ![-1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, 1], ![0, 1, 0], ![1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, 1], ![0, 1, 0], ![-1, 0, 0]], ![1, 0, 1]⟩]

def t24Normals : List Q3 :=
  [![0, 1, 0], ![1, -1, 2], ![1, -1, -2], ![2, 1, 1], ![2, 1, -1], ![1, 0, 0], ![1, 1, -2], ![1, 1, 2], ![2, -1, -1], ![2, -1, 1], ![0, 0, 1], ![1, -2, 1], ![1, 2, -1], ![1, 2, 1], ![1, -2, -1], ![1, 3, 2], ![1, 1, 0], ![1, -3, -2], ![1, -1, 0], ![2, 3, -1], ![0, 1, -1], ![2, 3, 1], ![0, 1, 1], ![2, -1, 3], ![2, 1, 3], ![1, 2, 3], ![1, 0, 1], ![1, -2, -3], ![1, 0, -1], ![3, -2, 1], ![3, -2, -1], ![3, 2, -1], ![3, 2, 1]]

def t24Basis : Fin 3 → Q3 := ![![2, 0, 0], ![0, 2, 0], ![0, 0, 2]]

def t24Cert : Cert where
  corners := t24Corners
  m := 12
  mot := t24Mots
  basis := t24Basis
  reach := 1
  normals := t24Normals
  tets := [(0, 4, 2, 1), (0, 4, 1, 3), (0, 4, 3, 5)]

theorem t24Cert_check : t24Cert.check = true := by decide +kernel

/-- **Goldberg's 7-XXIV**: the half `x ≤ 0` of the ten-of-diamonds (its corners) -/
def goldberg7XXIV : Set Space :=
  convexHull ℝ {!₂[-1, 0, 0], !₂[0, 1 / 2, 0], !₂[0, -1 / 2, 0], !₂[0, 1, 1], !₂[0, -1, 1], !₂[-1 / 2, 0, 1]}

theorem t24Cert_piece : t24Cert.piece = goldberg7XXIV := by
  rw [Cert.piece, hullL, goldberg7XXIV]
  congr 1
  simp only [t24Cert, t24Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem goldberg7XXIV_fillsSpace : FillsSpace goldberg7XXIV :=
  t24Cert_piece ▸ Cert.fillsSpace t24Cert_check

def t23Corners : List Q3 :=
  [![-1, 0, 0], ![0, 1 / 2, 0], ![0, -1 / 2, 0], ![-1 / 2, 1 / 2, 1 / 2], ![0, 3 / 4, 1 / 2], ![-1 / 2, -1 / 2, 1 / 2], ![0, -3 / 4, 1 / 2], ![-3 / 4, 0, 1 / 2]]

def t23Mots : Fin 24 → Mot := ![
  ⟨![![-1, 0, 0], ![0, 0, 1], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, 0, 1], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, -1], ![1, 0, 0]], ![0, 1, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, -1], ![-1, 0, 0]], ![0, 1, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 1, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![-1, 0, 0]], ![0, 1, 0]⟩,
  ⟨![![1, 0, 0], ![0, 0, -1], ![0, 1, 0]], ![0, 2, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 0, -1], ![0, 1, 0]], ![0, 2, 0]⟩,
  ⟨![![0, 1, 0], ![1, 0, 0], ![0, 0, 1]], ![1, 1, 0]⟩,
  ⟨![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]], ![1, 1, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![1, 1, 1]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![1, 1, 1]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![1, 1, 1]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![1, 1, 1]⟩,
  ⟨![![0, 1, 0], ![-1, 0, 0], ![0, 0, -1]], ![1, 1, 2]⟩,
  ⟨![![0, 1, 0], ![1, 0, 0], ![0, 0, -1]], ![1, 1, 2]⟩,
  ⟨![![0, 0, -1], ![0, 1, 0], ![1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, -1], ![0, 1, 0], ![-1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 0, 1]⟩,
  ⟨![![0, 0, 1], ![-1, 0, 0], ![0, 1, 0]], ![0, 0, 1]⟩,
  ⟨![![0, 0, 1], ![0, 1, 0], ![1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, 1], ![0, 1, 0], ![-1, 0, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 0, -1], ![-1, 0, 0], ![0, 1, 0]], ![2, 0, 1]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, 1, 0]], ![2, 0, 1]⟩]

def t23Normals : List Q3 :=
  [![0, 1, 0], ![1, -1, 2], ![1, -1, -2], ![2, 1, 1], ![2, 1, -1], ![1, 0, 0], ![1, 1, -2], ![1, 1, 2], ![2, -1, -1], ![2, -1, 1], ![0, 0, 1], ![1, -2, 1], ![1, 2, -1], ![1, 2, 1], ![1, -2, -1], ![1, 5, 2], ![1, 2, 0], ![5, 7, -2], ![2, 1, -2], ![1, -5, -2], ![1, -2, 0], ![5, -7, 2], ![2, -1, 2], ![2, -5, -1], ![0, 2, 1], ![2, 7, 5], ![2, 1, 2], ![2, -5, 1], ![0, 2, -1], ![2, 7, -5], ![2, 5, -1], ![2, -7, 5], ![2, 5, 1], ![2, -7, -5], ![2, -1, -2], ![1, 5, -2], ![5, 7, 2], ![1, -5, 2], ![5, -7, -2], ![2, -1, 5], ![0, 1, -2], ![2, 5, -7], ![2, 2, -1], ![2, 1, 5], ![0, 1, 2], ![2, -5, -7], ![2, -2, -1], ![1, 2, -5], ![1, 0, -2], ![5, -2, -7], ![1, -2, 5], ![1, 0, 2], ![5, 2, 7], ![2, 2, 1], ![1, 2, 5], ![5, -2, 7], ![2, -2, 1], ![1, -2, -5], ![5, 2, -7], ![2, 1, -5], ![2, -5, 7], ![2, -1, -5], ![2, 5, 7], ![5, -2, 1], ![2, 0, 1], ![7, 2, 5], ![1, 2, 2], ![5, -2, -1], ![2, 0, -1], ![7, 2, -5], ![1, 2, -2], ![5, -1, 2], ![2, -1, 0], ![7, -5, -2], ![1, -2, -2], ![5, 1, 2], ![2, 1, 0], ![7, 5, -2], ![5, 2, -1], ![7, -2, -5], ![5, 2, 1], ![7, -2, 5], ![1, -2, 2], ![5, -1, -2], ![7, -5, 2], ![5, 1, -2], ![7, 5, 2]]

def t23Basis : Fin 3 → Q3 := ![![2, 0, 0], ![0, 2, 0], ![0, 0, 2]]

def t23Cert : Cert where
  corners := t23Corners
  m := 24
  mot := t23Mots
  basis := t23Basis
  reach := 1
  normals := t23Normals
  tets := [(0, 6, 2, 1), (0, 6, 1, 4), (0, 6, 4, 3), (0, 6, 3, 7), (0, 6, 7, 5)]

theorem t23Cert_rest : (t23Cert.orthoOK && t23Cert.normalsOK && t23Cert.detOK && t23Cert.tetsIdxOK &&
    t23Cert.tetSepOK && t23Cert.volOK) = true := by decide +kernel

theorem t23Cert_reach0 : (t23Cert.allCorners.all fun u => t23Cert.allCorners.all fun w =>
    decide (dotQ (t23Cert.dual 0) u - dotQ (t23Cert.dual 0) w < ((t23Cert.reach : ℚ) + 1) * t23Cert.delta)) = true := by
  decide +kernel

theorem t23Cert_reach1 : (t23Cert.allCorners.all fun u => t23Cert.allCorners.all fun w =>
    decide (dotQ (t23Cert.dual 1) u - dotQ (t23Cert.dual 1) w < ((t23Cert.reach : ℚ) + 1) * t23Cert.delta)) = true := by
  decide +kernel

theorem t23Cert_reach2 : (t23Cert.allCorners.all fun u => t23Cert.allCorners.all fun w =>
    decide (dotQ (t23Cert.dual 2) u - dotQ (t23Cert.dual 2) w < ((t23Cert.reach : ℚ) + 1) * t23Cert.delta)) = true := by
  decide +kernel

theorem t23Cert_row0 : t23Cert.sepRow ⟨0, by decide⟩ = true := by decide +kernel

theorem t23Cert_row1 : t23Cert.sepRow ⟨1, by decide⟩ = true := by decide +kernel

theorem t23Cert_row2 : t23Cert.sepRow ⟨2, by decide⟩ = true := by decide +kernel

theorem t23Cert_row3 : t23Cert.sepRow ⟨3, by decide⟩ = true := by decide +kernel

theorem t23Cert_row4 : t23Cert.sepRow ⟨4, by decide⟩ = true := by decide +kernel

theorem t23Cert_row5 : t23Cert.sepRow ⟨5, by decide⟩ = true := by decide +kernel

theorem t23Cert_row6 : t23Cert.sepRow ⟨6, by decide⟩ = true := by decide +kernel

theorem t23Cert_row7 : t23Cert.sepRow ⟨7, by decide⟩ = true := by decide +kernel

theorem t23Cert_row8 : t23Cert.sepRow ⟨8, by decide⟩ = true := by decide +kernel

theorem t23Cert_row9 : t23Cert.sepRow ⟨9, by decide⟩ = true := by decide +kernel

theorem t23Cert_row10 : t23Cert.sepRow ⟨10, by decide⟩ = true := by decide +kernel

theorem t23Cert_row11 : t23Cert.sepRow ⟨11, by decide⟩ = true := by decide +kernel

theorem t23Cert_row12 : t23Cert.sepRow ⟨12, by decide⟩ = true := by decide +kernel

theorem t23Cert_row13 : t23Cert.sepRow ⟨13, by decide⟩ = true := by decide +kernel

theorem t23Cert_row14 : t23Cert.sepRow ⟨14, by decide⟩ = true := by decide +kernel

theorem t23Cert_row15 : t23Cert.sepRow ⟨15, by decide⟩ = true := by decide +kernel

theorem t23Cert_row16 : t23Cert.sepRow ⟨16, by decide⟩ = true := by decide +kernel

theorem t23Cert_row17 : t23Cert.sepRow ⟨17, by decide⟩ = true := by decide +kernel

theorem t23Cert_row18 : t23Cert.sepRow ⟨18, by decide⟩ = true := by decide +kernel

theorem t23Cert_row19 : t23Cert.sepRow ⟨19, by decide⟩ = true := by decide +kernel

theorem t23Cert_row20 : t23Cert.sepRow ⟨20, by decide⟩ = true := by decide +kernel

theorem t23Cert_row21 : t23Cert.sepRow ⟨21, by decide⟩ = true := by decide +kernel

theorem t23Cert_row22 : t23Cert.sepRow ⟨22, by decide⟩ = true := by decide +kernel

theorem t23Cert_row23 : t23Cert.sepRow ⟨23, by decide⟩ = true := by decide +kernel

/-- **the certificate checks** (assembled from its parts, so that each kernel evaluation stays small) -/
theorem t23Cert_check : t23Cert.check = true :=
  Cert.check_of_parts t23Cert_rest
    (Cert.reachOK_of fun r => by fin_cases r; exacts [t23Cert_reach0, t23Cert_reach1, t23Cert_reach2])
    (fun ⟨i, hi⟩ => by
      have hi' : i < 24 := hi
      interval_cases i
      exacts [t23Cert_row0, t23Cert_row1, t23Cert_row2, t23Cert_row3, t23Cert_row4, t23Cert_row5, t23Cert_row6, t23Cert_row7, t23Cert_row8, t23Cert_row9, t23Cert_row10, t23Cert_row11, t23Cert_row12, t23Cert_row13, t23Cert_row14, t23Cert_row15, t23Cert_row16, t23Cert_row17, t23Cert_row18, t23Cert_row19, t23Cert_row20, t23Cert_row21, t23Cert_row22, t23Cert_row23])

/-- **Goldberg's 7-XXIII**: the part `z ≤ 1/2` of 7-XXIV (its corners) -/
def goldberg7XXIII : Set Space :=
  convexHull ℝ {!₂[-1, 0, 0], !₂[0, 1 / 2, 0], !₂[0, -1 / 2, 0], !₂[-1 / 2, 1 / 2, 1 / 2], !₂[0, 3 / 4, 1 / 2], !₂[-1 / 2, -1 / 2, 1 / 2], !₂[0, -3 / 4, 1 / 2], !₂[-3 / 4, 0, 1 / 2]}

theorem t23Cert_piece : t23Cert.piece = goldberg7XXIII := by
  rw [Cert.piece, hullL, goldberg7XXIII]
  congr 1
  simp only [t23Cert, t23Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem goldberg7XXIII_fillsSpace : FillsSpace goldberg7XXIII :=
  t23Cert_piece ▸ Cert.fillsSpace t23Cert_check

end GoldbergRevisited
