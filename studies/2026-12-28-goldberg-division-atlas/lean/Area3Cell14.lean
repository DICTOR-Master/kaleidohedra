import Area3Instances
import GoldbergRevisited.P4HexPrisms
/-!
# Area 3 (29 Dec 2026): Goldberg's 14-IV in the hexagonal frame, and 13-IV as its central half

Written by `scripts/area3_gen_14iv.py` of the atlas study. Goldberg 1979 ("Convex polyhedral space-fillers of more than
twelve faces"): 14-IV is the cell of two layers of hexagonal prisms with the upper layer shifted by half a lattice step
(Fejes Tóth caps, parallel ridges at both ends). In lattice coordinates `(u, v)` of `u a₁ + v a₂` and the height `w` the
cell `cell14IV` has rational corners (`c14Corners`, the cell of `fa2_1979.py` at layer distance 1) and tiles by the
translations of the lattice `(1, 0, 0)`, `(0, 1, 0)`, `(1/2, 0, 1)` alone: `c14Cert_check` (Part I's certificate, one placed
copy). So every linear image fills space (`cell14IV_image`), in particular the true cell `hexF '' cell14IV`
(`area3_14IV`; `hexF (u, v, w) = (u + v/2, √3 v/2, w)`).

The cell is symmetric in its centre (`cell14IV_neg`), so every central half fills space (`area3_14IV_centralHalf`, the
central-half lemma in a frame, `fillsSpace_centralHalf_frame`); 13-IV is the half by the plane of Goldberg's Fig. 8, in the
frame the plane `7 u + 5 v = 0` through the prism axis (`area3_13IV`). Rows (14-IV: 8 hexagons, 6 quadrilaterals, 36 edges;
13-IV: 33 edges, faces 10, 7, 7, 6, 6, 5, 5, 4, 4, 3, 3, 3, 3): the exact check `area3_rows.py`, not Lean.
With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

def c14Corners : List Q3 :=
  [![1 / 3, 1 / 3, 3 / 8], ![1 / 3, 1 / 3, -3 / 8], ![2 / 3, -1 / 3, 3 / 8], ![2 / 3, -1 / 3, -3 / 8], ![-1 / 3, -1 / 3, 3 / 8], ![-1 / 3, -1 / 3, -3 / 8], ![-2 / 3, 1 / 3, 3 / 8], ![-2 / 3, 1 / 3, -3 / 8], ![-1 / 3, 2 / 3, 3 / 8], ![-1 / 3, 2 / 3, -3 / 8], ![0, 1 / 2, 1 / 2], ![0, 1 / 2, -1 / 2], ![1 / 3, -2 / 3, 3 / 8], ![1 / 3, -2 / 3, -3 / 8], ![0, -1 / 2, 1 / 2], ![0, -1 / 2, -1 / 2], ![1 / 2, -1 / 2, 1 / 2], ![1 / 2, -1 / 2, -1 / 2], ![-1 / 2, 1 / 2, 1 / 2], ![-1 / 2, 1 / 2, -1 / 2], ![-1 / 6, 1 / 3, 5 / 8], ![1 / 6, -1 / 3, 5 / 8], ![-1 / 6, 1 / 3, -5 / 8], ![1 / 6, -1 / 3, -5 / 8]]

def c14Mots : Fin 1 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩]

def c14Normals : List Q3 :=
  [![2, 1, 0], ![1, 2, 0], ![2, 1, 4], ![2, 1, -4], ![1, -1, 0], ![0, 3, 4], ![0, 3, -4], ![0, 9, -8], ![0, 0, 1], ![1, 17, -16], ![0, 1, 0], ![6, 3, -8], ![1, 0, 0], ![1, -1, -4], ![3, 0, 8], ![9, 0, -8], ![21, 0, -8], ![1, 8, -8], ![3, 3, -4], ![14, 7, -4], ![1, -4, 4], ![5, 1, 0], ![21, 0, 4], ![3, 0, -4], ![6, -3, 4], ![0, 21, 4], ![3, -6, -4], ![1, 5, 0], ![7, 14, -4], ![1, 2, 4], ![4, -1, -4], ![1, -1, 8], ![2, 1, 12], ![6, 9, 28], ![6, -3, -4], ![2, 7, 4], ![0, 3, 20], ![4, -13, 8], ![0, 21, -20], ![12, -9, 4], ![2, 1, -1], ![12, 21, -16], ![36, 33, -28], ![8, 19, -4], ![8, -5, -4], ![4, 5, -4], ![16, 17, -8], ![40, 29, -20]]

def c14Basis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![1 / 2, 0, 1]]

def c14Cert : Cert where
  corners := c14Corners
  m := 1
  mot := c14Mots
  basis := c14Basis
  reach := 1
  normals := c14Normals
  tets := [(0, 5, 4, 6), (0, 5, 6, 7), (0, 12, 14, 4), (0, 12, 4, 5), (0, 12, 5, 15), (0, 12, 15, 13), (0, 17, 3, 2), (0, 17, 2, 16), (0, 17, 16, 12), (0, 17, 12, 13), (0, 19, 7, 6), (0, 19, 6, 18), (0, 19, 18, 8), (0, 19, 8, 9), (0, 18, 6, 4), (0, 18, 4, 14), (0, 18, 14, 21), (0, 18, 21, 20), (0, 10, 8, 18), (0, 10, 18, 20), (0, 14, 12, 16), (0, 14, 16, 21), (0, 23, 15, 5), (0, 23, 5, 7), (0, 23, 7, 19), (0, 23, 19, 22), (0, 19, 9, 11), (0, 19, 11, 22), (0, 17, 13, 15), (0, 17, 15, 23), (0, 22, 11, 1), (0, 22, 1, 3), (0, 22, 3, 17), (0, 22, 17, 23)]

set_option maxRecDepth 100000 in
theorem c14Cert_check : c14Cert.check = true := by decide +kernel

/-- **Goldberg's 14-IV in the hexagonal frame** (lattice coordinates `u`, `v`, height `w`; layer distance 1) -/
def cell14IV : Set Space := c14Cert.piece

theorem c14_linR (k : Fin c14Cert.m) (w : Space) : (c14Cert.mot k).linR w = w := by
  ext i
  fin_cases k
  fin_cases i <;> simp [Mot.linR_apply, c14Cert, c14Mots]

/-- **every linear image of the frame cell of 14-IV fills space** -/
theorem cell14IV_image (L : Space ≃L[ℝ] Space) : FillsSpace (L '' cell14IV) :=
  ⟨_, _, Cert.tiles_conj c14Cert_check L (fun k z => by rw [c14_linR, c14_linR])⟩

/-- **14-IV fills space** (the member with lattice step 1 and layer distance 1) -/
theorem area3_14IV : FillsSpace (hexF '' cell14IV) := cell14IV_image hexF.toContinuousLinearEquiv

theorem c14Corners_neg : ∀ v ∈ c14Corners, -v ∈ c14Corners := by decide +kernel

/-- the frame cell of 14-IV is symmetric in its centre -/
theorem cell14IV_neg : ∀ z ∈ cell14IV, -z ∈ cell14IV := by
  intro z hz
  have h : hullL c14Corners ⊆ -(hullL c14Corners) := by
    refine convexHull_min ?_ (convex_convexHull ℝ _).neg
    rintro _ ⟨v, hv, rfl⟩
    exact subset_convexHull ℝ _ ⟨-v, c14Corners_neg v hv, by ext i; simp⟩
  exact h hz

/-- **central-half lemma in a frame**: if the linear image `E '' P` fills space and `P` is symmetric in the origin, the image
of every central half of `P` fills space -/
theorem fillsSpace_centralHalf_frame (E : Space ≃ₗ[ℝ] Space) {P : Set Space} (hQ : FillsSpace (E '' P)) (hPc : IsCompact P)
    (hPv : Convex ℝ P) (hsym : ∀ z ∈ P, -z ∈ P) {n : Space} (hn : n ≠ 0) :
    FillsSpace (E '' (P ∩ {z | inner ℝ n z ≤ 0})) := by
  have e1 : ∀ z : Space, AffineEquiv.pointReflection ℝ (0 : Space) z = -z := fun z => by
    simp [Equiv.pointReflection_apply, vsub_eq_sub, vadd_eq_add]
  have e2 : ∀ z : Space, AffineIsometryEquiv.pointReflection ℝ (0 : Space) z = -z := fun z => by
    simp [AffineIsometryEquiv.pointReflection_apply]
  refine fillsSpace_half_frame E hQ hPc hPv (AffineEquiv.pointReflection ℝ (0 : Space))
    (AffineIsometryEquiv.pointReflection ℝ (0 : Space)) ?_ ?_ ?_ hn 0 ?_
  · intro z; rw [e1, e2, map_neg]
  · refine Subset.antisymm ?_ fun z hz => ⟨-z, hsym z hz, by rw [e1, neg_neg]⟩
    rintro _ ⟨z, hz, rfl⟩; rw [e1]; exact hsym z hz
  · intro z; rw [e1, e1, neg_neg]
  · intro z; rw [e1, inner_neg_right]; ring

/-- **every central half of every linear image of 14-IV fills space** -/
theorem area3_14IV_centralHalf (E : Space ≃ₗ[ℝ] Space) {n : Space} (hn : n ≠ 0) :
    FillsSpace (E '' (cell14IV ∩ {z | inner ℝ n z ≤ 0})) :=
  fillsSpace_centralHalf_frame E (cell14IV_image E.toContinuousLinearEquiv) (isCompact_hullL _) (convex_convexHull ℝ _)
    cell14IV_neg hn

/-- **13-IV** (Goldberg 1979, Fig. 8; 33 edges): the half of 14-IV by the plane through the prism axis that is `7 u + 5 v = 0`
in the frame -/
theorem area3_13IV : FillsSpace (hexF '' (cell14IV ∩ {z | inner ℝ (!₂[7, 5, 0] : Space) z ≤ 0})) :=
  area3_14IV_centralHalf hexF (ne_zero_of_coord 0 (by simp))

#print axioms c14Cert_check
#print axioms cell14IV_image
#print axioms area3_14IV
#print axioms fillsSpace_centralHalf_frame
#print axioms area3_14IV_centralHalf
#print axioms area3_13IV
end GoldbergRevisited
