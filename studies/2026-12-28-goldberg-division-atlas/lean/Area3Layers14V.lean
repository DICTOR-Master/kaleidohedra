import Area3Instances
import GoldbergRevisited.P4HexPrisms
/-!
# Area 3 (29 Dec 2026): Goldberg's 14-V and 14-V-0 in the hexagonal frame

Written by `scripts/area3_gen_layers.py` of the atlas study. Goldberg 1979, two layers of hexagonal prisms with a
corrugated interface. In lattice coordinates `(u, v)` of `u a₁ + v a₂` and the height `w` the cell of `fa2_1979.py` has
rational corners. The cells of one layer are translates; the cells of the next layer are the point reflections of the first
(moved to the shifted centre), and the layer after that is a translate of the first, so the stacking is: the cell, its point
reflection, and a lattice of translations. The certificate of Part I checks this tiling in the frame (`…Cert_check`); the
identity and the point reflection commute with every linear map, so every linear image fills space (`area3_…_image`). The
true cell at layer distance 1 is the image by `hexF`; the reduced form (`δ = d²` below) is the image by `hexF` after
`w ↦ w / d`. Rows: the exact check `area3_rows.py`, not Lean. With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-! ## 14-V -/

def c14vCorners : List Q3 :=
  [![1 / 3, 1 / 3, 3 / 8], ![1 / 3, 1 / 3, -3 / 8], ![2 / 3, -1 / 3, 3 / 8], ![2 / 3, -1 / 3, -3 / 8], ![1 / 2, 0, -1 / 2], ![-1 / 3, -1 / 3, 3 / 8], ![-1 / 3, -1 / 3, -3 / 8], ![-2 / 3, 1 / 3, 3 / 8], ![-2 / 3, 1 / 3, -3 / 8], ![-1 / 2, 0, -1 / 2], ![-1 / 3, 2 / 3, 3 / 8], ![-1 / 3, 2 / 3, -3 / 8], ![0, 1 / 2, 1 / 2], ![1 / 3, -2 / 3, 3 / 8], ![1 / 3, -2 / 3, -3 / 8], ![0, -1 / 2, 1 / 2], ![1 / 2, -1 / 2, 1 / 2], ![1 / 2, -1 / 2, -1 / 2], ![-1 / 2, 1 / 2, 1 / 2], ![-1 / 2, 1 / 2, -1 / 2], ![-1 / 6, 1 / 3, 5 / 8], ![1 / 6, -1 / 3, 5 / 8], ![-1 / 3, 1 / 6, -5 / 8], ![1 / 3, -1 / 6, -5 / 8]]

def c14vMots : Fin 2 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![1 / 2, 0, 1]⟩]

def c14vNormals : List Q3 :=
  [![2, 1, 0], ![1, 2, 0], ![2, 1, 4], ![1, 2, -4], ![1, -1, 0], ![3, 0, -4], ![2, 1, -4], ![1, 2, 4], ![3, 0, 4], ![0, 3, 4], ![0, 3, -4], ![7, -7, -4], ![0, 0, 1], ![2, -5, 0], ![8, 1, -8], ![0, 21, -8], ![0, 1, 0], ![3, 3, -4], ![1, -1, -4], ![3, 0, 8], ![9, 0, -8], ![1, 0, 0], ![3, 6, -8], ![14, 7, -4], ![1, -4, 4], ![5, 1, 0], ![21, 0, 4], ![6, -3, 4], ![0, 21, 4], ![3, -6, -4], ![1, 5, 0], ![7, 14, -4], ![4, -1, -4], ![1, -1, 8], ![2, 1, 12], ![6, 9, 28], ![6, -3, -4], ![2, 7, 4], ![0, 3, 20], ![21, 0, -20], ![9, -12, -4], ![5, 4, -4], ![1, 17, -16], ![7, 14, -12], ![33, 36, -28], ![1, 2, -1], ![19, 8, -4], ![29, 40, -20], ![5, -8, 4]]

def c14vBasis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![1 / 2, -1 / 2, 2]]

def c14vCert : Cert where
  corners := c14vCorners
  m := 2
  mot := c14vMots
  basis := c14vBasis
  reach := 1
  normals := c14vNormals
  tets := [(0, 9, 6, 5), (0, 9, 5, 7), (0, 9, 7, 8), (0, 13, 15, 5), (0, 13, 5, 6), (0, 13, 6, 14), (0, 17, 3, 2), (0, 17, 2, 16), (0, 17, 16, 13), (0, 17, 13, 14), (0, 19, 8, 7), (0, 19, 7, 18), (0, 19, 18, 10), (0, 19, 10, 11), (0, 18, 7, 5), (0, 18, 5, 15), (0, 18, 15, 21), (0, 18, 21, 20), (0, 12, 10, 18), (0, 12, 18, 20), (0, 15, 13, 16), (0, 15, 16, 21), (0, 9, 8, 19), (0, 9, 19, 22), (0, 17, 14, 6), (0, 17, 6, 9), (0, 17, 9, 22), (0, 17, 22, 23), (0, 19, 11, 1), (0, 19, 1, 4), (0, 19, 4, 23), (0, 19, 23, 22), (0, 4, 3, 17), (0, 4, 17, 23)]

set_option maxRecDepth 100000 in
theorem c14vCert_check : c14vCert.check = true := by decide +kernel

/-- **Goldberg's 14-V in the hexagonal frame**: Fejes Tóth caps with crossed ridges (top shift `a₁/2`, bottom shift `a₂/2`), layer distance 1 -/
def cell14V : Set Space := c14vCert.piece

theorem c14v_linR (k : Fin c14vCert.m) : (∀ w : Space, (c14vCert.mot k).linR w = w) ∨ (∀ w : Space, (c14vCert.mot k).linR w = -w) := by
  fin_cases k
  · left; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c14vCert, c14vMots]
  · right; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c14vCert, c14vMots]

/-- **every linear image of the frame cell of 14-V fills space** -/
theorem area3_14V_image (L : Space ≃L[ℝ] Space) : FillsSpace (L '' cell14V) :=
  ⟨_, _, Cert.tiles_conj c14vCert_check L (fun k z => by
    rcases c14v_linR k with h | h
    · rw [h, h]
    · rw [h, h, map_neg])⟩

/-- **14-V fills space** (the member with lattice step 1 and layer distance 1) -/
theorem area3_14V : FillsSpace (hexF '' cell14V) := area3_14V_image hexF.toContinuousLinearEquiv

#print axioms area3_14V
#print axioms area3_14V_image

/-! ## 14-V-0 -/

def c14v0Corners : List Q3 :=
  [![1 / 3, 1 / 3, 0], ![2 / 3, -1 / 3, 0], ![1 / 2, 0, -1 / 8], ![-1 / 3, -1 / 3, 0], ![-2 / 3, 1 / 3, 0], ![-1 / 2, 0, -1 / 8], ![-1 / 3, 2 / 3, 0], ![0, 1 / 2, 1 / 8], ![1 / 3, -2 / 3, 0], ![0, -1 / 2, 1 / 8], ![1 / 2, -1 / 2, 1 / 8], ![1 / 2, -1 / 2, -1 / 8], ![-1 / 2, 1 / 2, 1 / 8], ![-1 / 2, 1 / 2, -1 / 8], ![-1 / 6, 1 / 3, 1 / 4], ![1 / 6, -1 / 3, 1 / 4], ![-1 / 3, 1 / 6, -1 / 4], ![1 / 3, -1 / 6, -1 / 4]]

def c14v0Mots : Fin 2 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![1 / 2, 0, 1 / 4]⟩]

def c14v0Normals : List Q3 :=
  [![2, 1, 0], ![2, 1, 4], ![1, 2, -4], ![1, 2, 0], ![3, 0, -4], ![1, -1, 0], ![2, 1, -4], ![1, 2, 4], ![3, 0, 4], ![0, 3, 4], ![0, 3, -4], ![0, 0, 1], ![0, 3, -8], ![1, -1, -4], ![3, 0, 8], ![5, 1, 0], ![1, 5, 0], ![1, -1, 8], ![2, 1, 12], ![6, 9, 28], ![6, -3, -4], ![2, 7, 4], ![0, 3, 20], ![3, 0, -20], ![3, -6, -4], ![1, 2, -12], ![9, 6, -28], ![7, 2, -4]]

def c14v0Basis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![1 / 2, -1 / 2, 1 / 2]]

def c14v0Cert : Cert where
  corners := c14v0Corners
  m := 2
  mot := c14v0Mots
  basis := c14v0Basis
  reach := 1
  normals := c14v0Normals
  tets := [(0, 5, 3, 4), (0, 9, 3, 8), (0, 11, 1, 10), (0, 11, 10, 8), (0, 13, 4, 12), (0, 13, 12, 6), (0, 12, 4, 3), (0, 12, 3, 9), (0, 12, 9, 15), (0, 12, 15, 14), (0, 7, 6, 12), (0, 7, 12, 14), (0, 9, 8, 10), (0, 9, 10, 15), (0, 5, 4, 13), (0, 5, 13, 16), (0, 11, 8, 3), (0, 11, 3, 5), (0, 11, 5, 16), (0, 11, 16, 17), (0, 2, 1, 11), (0, 2, 11, 17)]

set_option maxRecDepth 100000 in
theorem c14v0Cert_check : c14v0Cert.check = true := by decide +kernel

/-- **Goldberg's 14-V-0 in the hexagonal frame**: the same with `δ = d² = 1/4`: the six prism edges have length 0 -/
def cell14V0 : Set Space := c14v0Cert.piece

theorem c14v0_linR (k : Fin c14v0Cert.m) : (∀ w : Space, (c14v0Cert.mot k).linR w = w) ∨ (∀ w : Space, (c14v0Cert.mot k).linR w = -w) := by
  fin_cases k
  · left; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c14v0Cert, c14v0Mots]
  · right; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c14v0Cert, c14v0Mots]

/-- **every linear image of the frame cell of 14-V-0 fills space** -/
theorem area3_14V0_image (L : Space ≃L[ℝ] Space) : FillsSpace (L '' cell14V0) :=
  ⟨_, _, Cert.tiles_conj c14v0Cert_check L (fun k z => by
    rcases c14v0_linR k with h | h
    · rw [h, h]
    · rw [h, h, map_neg])⟩

#print axioms area3_14V0_image

end GoldbergRevisited
