import GoldbergRevisited.P4XXX
/-!
# T1 tie (30 Dec 2026): 8-XXX tiles space without hexagonal columns, and one column can be filled a second way

Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XXX, "1/4 of regular hexagonal prism".
The piece is `goldberg8XXX L` of `P4XXX.lean` (the member z9 = -3/4, rebuilt from his drawing), in the same frame
`(x, y, z) ↦ (L x, √3 y, z)` and with the same corner list `x30Corners`.

* `goldberg8XXX_tiling_strips`: copies in half-columns (prisms over half a regular hexagon), each half-column filled by the
  piece and its glide image as in the column tiling, the half-hexagons laid in strips of parallelograms (a half-hexagon and
  its turn by 180 degrees about the midpoint of a leg), the strips stacked with no shift. No two half-hexagons share a
  long side, so no copies make up a hexagonal column (argument in the study README, section "T1 TIE: 8-XXX COLUMNS").
* `goldberg8XXX_tiling_slid`: the column tiling with the half y ≤ 0 of every column slid by L/4 along the axis: a second
  filling of the hexagonal column, not a slide or turn of the first.

Certificates written by `scripts/gen_x30_t1.py` (Part IV study) with the Part III certificate core. With Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

def t1x30stripMots : Fin 4 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![1 / 2, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 1 / 2, 3 / 2]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![1 / 2, 1 / 2, 3 / 2]⟩]

def t1x30stripNormals : List Q3 :=
  [![0, 1, 0], ![0, 1, -1], ![1, 0, 0], ![3, 0, -1], ![3, 0, 1], ![0, 1, 1], ![1, 0, -4], ![12, 5, -5], ![1, 26, -4], ![3, -13, 1], ![3, -5, 0], ![6, -14, 3], ![6, 1, -2], ![6, -5, 0], ![42, 1, -12], ![7, 0, -2], ![24, 1, -7], ![36, -65, -1], ![6, -13, 2], ![24, -13, -5], ![0, 3, -1], ![1, 0, 4], ![12, 5, 5], ![6, 1, 2], ![42, 1, 12], ![7, 0, 2], ![24, 1, 7], ![1, 26, 4], ![3, -13, -1], ![36, -65, 1], ![6, -14, -3], ![6, -13, -2], ![24, -13, 5], ![0, 3, 1], ![12, -5, 5], ![6, -1, 2], ![6, 5, 0], ![42, -1, 12], ![24, -1, 7], ![1, -26, 4], ![3, 13, -1], ![36, 65, 1], ![6, 13, -2], ![24, 13, 5], ![6, 14, -3], ![12, -5, -5], ![6, -1, -2], ![42, -1, -12], ![24, -1, -7], ![1, -26, -4], ![3, 13, 1], ![36, 65, -1], ![6, 13, 2], ![24, 13, -5], ![6, 14, 3]]

def t1x30stripBasis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1 / 2, 0], ![0, 0, 3]]

def t1x30stripCert : Cert where
  corners := x30Corners
  m := 4
  mot := t1x30stripMots
  basis := t1x30stripBasis
  reach := 1
  normals := t1x30stripNormals
  tets := [(0, 3, 1, 5), (0, 8, 6, 4), (0, 8, 4, 2), (0, 8, 2, 10), (0, 8, 10, 11), (0, 11, 10, 3), (0, 11, 3, 5), (0, 11, 5, 7), (0, 11, 7, 9), (0, 7, 6, 8), (0, 7, 8, 9), (0, 8, 11, 9)]

def t1x30slidMots : Fin 4 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![1 / 4, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![1 / 2, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![3 / 4, 0, 0]⟩]

def t1x30slidNormals : List Q3 :=
  [![0, 1, 0], ![0, 1, -1], ![1, 0, 0], ![3, 0, -1], ![3, 0, 1], ![0, 1, 1], ![1, 0, -4], ![12, 5, -5], ![1, 26, -4], ![3, -13, 1], ![3, -5, 0], ![6, -14, 3], ![6, 1, -2], ![6, -5, 0], ![42, 1, -12], ![7, 0, -2], ![24, 1, -7], ![36, -65, -1], ![6, -13, 2], ![24, -13, -5], ![0, 3, -1], ![12, -5, -5], ![6, -1, -2], ![0, 3, 1], ![6, 5, 0], ![42, -1, -12], ![24, -1, -7], ![1, -26, -4], ![3, 13, 1], ![36, 65, -1], ![6, 13, 2], ![24, 13, -5], ![6, 14, 3], ![1, 0, 4], ![12, 5, 5], ![6, 1, 2], ![42, 1, 12], ![7, 0, 2], ![24, 1, 7], ![1, 26, 4], ![3, -13, -1], ![36, -65, 1], ![6, -14, -3], ![6, -13, -2], ![24, -13, 5], ![12, -5, 5], ![6, -1, 2], ![42, -1, 12], ![24, -1, 7], ![1, -26, 4], ![3, 13, -1], ![36, 65, 1], ![6, 13, -2], ![24, 13, 5], ![6, 14, -3]]

def t1x30slidBasis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![0, 1 / 2, 3 / 2]]

def t1x30slidCert : Cert where
  corners := x30Corners
  m := 4
  mot := t1x30slidMots
  basis := t1x30slidBasis
  reach := 1
  normals := t1x30slidNormals
  tets := [(0, 3, 1, 5), (0, 8, 6, 4), (0, 8, 4, 2), (0, 8, 2, 10), (0, 8, 10, 11), (0, 11, 10, 3), (0, 11, 3, 5), (0, 11, 5, 7), (0, 11, 7, 9), (0, 7, 6, 8), (0, 7, 8, 9), (0, 8, 11, 9)]

theorem t1x30stripCert_check : t1x30stripCert.check = true := by decide +kernel

theorem t1x30stripCert_diag : ∀ k, (t1x30stripCert.mot k).diagOK = true := by decide +kernel

theorem t1x30slidCert_check : t1x30slidCert.check = true := by decide +kernel

theorem t1x30slidCert_diag : ∀ k, (t1x30slidCert.mot k).diagOK = true := by decide +kernel

/-- **8-XXX, strips of half-columns**: an explicit tiling of space by copies of 8-XXX (member z9 = -3/4, every length
`L > 0`) in which the half-columns are laid in parallelogram strips (no hexagonal column) -/
theorem goldberg8XXX_tiling_strips (L : ℝ) (hL : 0 < L) :
    IsTiling (goldberg8XXX L) (fun p : Fin t1x30stripCert.m × (Fin 3 → ℤ) =>
      t1x30stripCert.conjMotion t1x30stripCert_check (x30Map L hL) p.1 p.2) := by
  have h := Cert.tiles_conj t1x30stripCert_check (x30Map L hL) (fun k z => by
    rw [x30Map, diagE_apply, diagE_apply]
    exact Mot.linR_diagL _ (t1x30stripCert_diag k) _ z)
  have e : t1x30stripCert.piece = x30Cert.piece := by
    simp only [Cert.piece]; congr 1
  rw [e, x30Map_piece] at h
  exact h

/-- **8-XXX, a second filling of the column**: the column tiling with one half of every column slid by `L/4` -/
theorem goldberg8XXX_tiling_slid (L : ℝ) (hL : 0 < L) :
    IsTiling (goldberg8XXX L) (fun p : Fin t1x30slidCert.m × (Fin 3 → ℤ) =>
      t1x30slidCert.conjMotion t1x30slidCert_check (x30Map L hL) p.1 p.2) := by
  have h := Cert.tiles_conj t1x30slidCert_check (x30Map L hL) (fun k z => by
    rw [x30Map, diagE_apply, diagE_apply]
    exact Mot.linR_diagL _ (t1x30slidCert_diag k) _ z)
  have e : t1x30slidCert.piece = x30Cert.piece := by
    simp only [Cert.piece]; congr 1
  rw [e, x30Map_piece] at h
  exact h

end GoldbergRevisited

#print axioms GoldbergRevisited.goldberg8XXX_tiling_strips
#print axioms GoldbergRevisited.goldberg8XXX_tiling_slid
