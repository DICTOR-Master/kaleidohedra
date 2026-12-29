import Area3Instances
import GoldbergRevisited.P4HexPrisms
/-!
# Area 3 (29 Dec 2026): Goldberg's 13-II and 13-II-0 in the hexagonal frame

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

/-! ## 13-II -/

def c13iiCorners : List Q3 :=
  [![1 / 3, 1 / 3, 1 / 3], ![1 / 3, 1 / 3, -3 / 8], ![2 / 3, -1 / 3, 1 / 2], ![2 / 3, -1 / 3, -3 / 8], ![-1 / 3, -1 / 3, 1 / 2], ![-1 / 3, -1 / 3, -3 / 8], ![-2 / 3, 1 / 3, 1 / 3], ![-2 / 3, 1 / 3, -3 / 8], ![-1 / 3, 2 / 3, 1 / 2], ![-1 / 3, 2 / 3, -3 / 8], ![0, 1 / 2, -1 / 2], ![1 / 3, -2 / 3, 1 / 3], ![1 / 3, -2 / 3, -3 / 8], ![0, -1 / 2, -1 / 2], ![1 / 2, -1 / 2, -1 / 2], ![-1 / 2, 1 / 2, -1 / 2], ![0, 0, 2 / 3], ![-1 / 6, 1 / 3, -5 / 8], ![1 / 6, -1 / 3, -5 / 8]]

def c13iiMots : Fin 2 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![1 / 3, 1 / 3, 1]⟩]

def c13iiNormals : List Q3 :=
  [![2, 1, 0], ![1, 2, 0], ![1, 1, 2], ![2, 1, -4], ![1, -1, 0], ![0, 1, -2], ![1, 0, -2], ![2, 1, 4], ![0, 3, -4], ![0, 3, 4], ![0, 17, -16], ![0, 1, 4], ![5, 97, -96], ![0, 1, 0], ![34, 17, -48], ![23, -17, 24], ![1, 0, 0], ![1, 0, 1], ![1, 0, 4], ![17, 34, -48], ![5, 46, -48], ![35, 34, -48], ![25, 11, -6], ![5, -23, 24], ![5, 0, 1], ![35, -17, 24], ![0, 5, 1], ![17, -35, -24], ![11, 25, -6], ![23, -5, -24], ![0, 1, 1], ![8, -25, 16], ![0, 1, -1], ![35, -26, 12], ![8, 21, -16], ![35, 43, -36], ![68, 121, -96], ![103, 95, -84], ![23, 55, -12], ![46, 23, -24], ![23, -14, -12], ![92, 97, -48], ![115, 83, -60]]

def c13iiBasis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![-1 / 6, 1 / 3, 2]]

def c13iiCert : Cert where
  corners := c13iiCorners
  m := 2
  mot := c13iiMots
  basis := c13iiBasis
  reach := 1
  normals := c13iiNormals
  tets := [(0, 5, 4, 6), (0, 5, 6, 7), (0, 12, 11, 4), (0, 12, 4, 5), (0, 12, 5, 13), (0, 14, 3, 2), (0, 14, 2, 11), (0, 14, 11, 12), (0, 15, 7, 6), (0, 15, 6, 8), (0, 15, 8, 9), (0, 6, 4, 16), (0, 6, 16, 8), (0, 11, 2, 16), (0, 11, 16, 4), (0, 18, 13, 5), (0, 18, 5, 7), (0, 18, 7, 15), (0, 18, 15, 17), (0, 15, 9, 10), (0, 15, 10, 17), (0, 14, 12, 13), (0, 14, 13, 18), (0, 17, 10, 1), (0, 17, 1, 3), (0, 17, 3, 14), (0, 17, 14, 18)]

set_option maxRecDepth 100000 in
theorem c13iiCert_check : c13iiCert.check = true := by decide +kernel

/-- **Goldberg's 13-II in the hexagonal frame**: a bee-cell end (top shift to a hexagon corner) and a Fejes Tóth end (bottom shift `a₁/2`), layer distance 1 -/
def cell13II : Set Space := c13iiCert.piece

theorem c13ii_linR (k : Fin c13iiCert.m) : (∀ w : Space, (c13iiCert.mot k).linR w = w) ∨ (∀ w : Space, (c13iiCert.mot k).linR w = -w) := by
  fin_cases k
  · left; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c13iiCert, c13iiMots]
  · right; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c13iiCert, c13iiMots]

/-- **every linear image of the frame cell of 13-II fills space** -/
theorem area3_13II_image (L : Space ≃L[ℝ] Space) : FillsSpace (L '' cell13II) :=
  ⟨_, _, Cert.tiles_conj c13iiCert_check L (fun k z => by
    rcases c13ii_linR k with h | h
    · rw [h, h]
    · rw [h, h, map_neg])⟩

/-- **13-II fills space** (the member with lattice step 1 and layer distance 1) -/
theorem area3_13II : FillsSpace (hexF '' cell13II) := area3_13II_image hexF.toContinuousLinearEquiv

#print axioms area3_13II
#print axioms area3_13II_image

/-! ## 13-II-0 -/

def c13ii0Corners : List Q3 :=
  [![1 / 3, 1 / 3, -1 / 48], ![2 / 3, -1 / 3, 7 / 48], ![2 / 3, -1 / 3, -1 / 48], ![-1 / 3, -1 / 3, 7 / 48], ![-1 / 3, -1 / 3, -1 / 48], ![-2 / 3, 1 / 3, -1 / 48], ![-1 / 3, 2 / 3, 7 / 48], ![-1 / 3, 2 / 3, -1 / 48], ![0, 1 / 2, -7 / 48], ![1 / 3, -2 / 3, -1 / 48], ![0, -1 / 2, -7 / 48], ![1 / 2, -1 / 2, -7 / 48], ![-1 / 2, 1 / 2, -7 / 48], ![0, 0, 5 / 16], ![-1 / 6, 1 / 3, -13 / 48], ![1 / 6, -1 / 3, -13 / 48]]

def c13ii0Mots : Fin 2 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![1 / 3, 1 / 3, 7 / 24]⟩]

def c13ii0Normals : List Q3 :=
  [![2, 1, 0], ![1, 1, 2], ![2, 1, -4], ![1, 2, 0], ![1, -1, 0], ![0, 1, -2], ![1, 0, -2], ![2, 1, 4], ![0, 3, -4], ![0, 3, 4], ![0, 0, 1], ![0, 1, 4], ![1, 0, 1], ![1, 0, 4], ![1, -1, 4], ![3, 0, -8], ![16, 5, -12], ![3, 0, 4], ![1, 2, -4], ![0, 1, 1], ![1, -1, 2], ![6, -3, 4], ![0, 3, -8], ![6, 9, -28], ![2, 7, -4], ![0, 3, -20]]

def c13ii0Basis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![-1 / 6, 1 / 3, 7 / 12]]

def c13ii0Cert : Cert where
  corners := c13ii0Corners
  m := 2
  mot := c13ii0Mots
  basis := c13ii0Basis
  reach := 1
  normals := c13ii0Normals
  tets := [(0, 4, 3, 5), (0, 9, 3, 4), (0, 9, 4, 10), (0, 11, 2, 1), (0, 11, 1, 9), (0, 7, 12, 5), (0, 7, 5, 6), (0, 5, 3, 13), (0, 5, 13, 6), (0, 9, 1, 13), (0, 9, 13, 3), (0, 15, 10, 4), (0, 15, 4, 5), (0, 15, 5, 12), (0, 15, 12, 14), (0, 12, 7, 8), (0, 12, 8, 14), (0, 11, 9, 10), (0, 11, 10, 15)]

set_option maxRecDepth 100000 in
theorem c13ii0Cert_check : c13ii0Cert.check = true := by decide +kernel

/-- **Goldberg's 13-II-0 in the hexagonal frame**: the same with `δ = d² = 7/24`: three prism edges have length 0 -/
def cell13II0 : Set Space := c13ii0Cert.piece

theorem c13ii0_linR (k : Fin c13ii0Cert.m) : (∀ w : Space, (c13ii0Cert.mot k).linR w = w) ∨ (∀ w : Space, (c13ii0Cert.mot k).linR w = -w) := by
  fin_cases k
  · left; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c13ii0Cert, c13ii0Mots]
  · right; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, c13ii0Cert, c13ii0Mots]

/-- **every linear image of the frame cell of 13-II-0 fills space** -/
theorem area3_13II0_image (L : Space ≃L[ℝ] Space) : FillsSpace (L '' cell13II0) :=
  ⟨_, _, Cert.tiles_conj c13ii0Cert_check L (fun k z => by
    rcases c13ii0_linR k with h | h
    · rw [h, h]
    · rw [h, h, map_neg])⟩

#print axioms area3_13II0_image

end GoldbergRevisited
