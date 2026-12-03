module

public import Mathlib
public import DictoHeptahedra.Builds2
public import DictoHeptahedra.GPNet
public import DictoHeptahedra.IsoDefs
public import DictoHeptahedra.ClassData
public import DictoHeptahedra.ClassIsoData

@[expose] public section

/-!
# Every class (h, k): the heptahedron sets of classes (1,1), (2,0), (2,1), (3,1), (3,2)

For each class the set of heptahedra over the triangles of the convex hull of the class-(h, k) lattice points (projected to
the sphere; as in chiral_sets.py) is a closed fan (convexity certificate, `closedFan_of_convex`); its bond network is the dual
of its triangulation for every skin; and the network of its body is isomorphic to GP(h, k), built from the lattice net
(`gpNet`). The chiral classes (2,1), (3,1), (3,2) give C140, C260, C380. A graph isomorphism does not see the mirror image:
GP(h, k) and GP(k, h) have isomorphic graphs.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

/-- The class-(1,1) set: 60 heptahedra. -/
def c11Data : CData := ⟨c11Dirs, c11Tri, c11Part, c11Sg, c11Sg', c11W, c11Mult, c11Inc⟩

theorem c11_core : chkCore c11Data.toB 60 = true := by decide +kernel
theorem c11_conv : chkConv c11Data 60 = true := by decide +kernel
theorem c11_inc : chkInc c11Data 60 = true := by decide +kernel

/-- **The class-(1,1) set is a closed fan** (any positive placement of its corners along their directions). -/
theorem c11_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps c11Data.toB 60 lam) (bPart c11Data.toB 60) (bSg c11Data.toB 60) (bSg' c11Data.toB 60) :=
  closedFan_of_convex c11Data 60 c11_core c11_conv c11_inc lam hlam

/-- Class (1,1), skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided triangulation. -/
theorem c11_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 60 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps c11Data.toB 60 lam) P Q ↔
      lineContact (rSect (bSteps c11Data.toB 60 lam) P) (rSect (bSteps c11Data.toB 60 lam) Q) :=
  global_network (c11_closedFan lam hlam) d hP hQ hPQ

open Classical in
/-- Class (1,1): `60 (d + 1)²` members, three bonds each, `90 (d + 1)²` bonds. -/
theorem c11_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 60) d).card = 60 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps c11Data.toB 60 lam) d).degree P = 3) ∧
      (bondGraph (bSteps c11Data.toB 60 lam) d).edgeFinset.card = 90 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (c11_closedFan lam hlam) d, ?_⟩
  have := bond_count (c11_closedFan lam hlam) d
  omega

theorem c11_tris : netTris 1 1 = decodeTris net11Flat := by decide +kernel
theorem c11_nbrs : nbrsOf (decodeTris net11Flat) = net11Nbrs := by decide +kernel

theorem c11_iso_check : isoOk c11Data.toB 60 0 (by norm_num) (60 * (0 + 1) ^ 2) (fun a => net11Nbrs.getD a [])
    pic11 piInvc11 = true := by decide +kernel

/-- **Class (1,1): the body's bond network is GP(1,1).** -/
theorem c11_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c11Data.toB 60 lam) 0 ≃g gpNet 1 1 60) := by
  have h := iso_of_check (c11_closedFan lam hlam) (by norm_num) 0 _ _ _ c11_iso_check
  unfold gpNet
  rw [c11_tris, c11_nbrs]
  exact h

/-- The class-(2,0) set: 80 heptahedra. -/
def c20Data : CData := ⟨c20Dirs, c20Tri, c20Part, c20Sg, c20Sg', c20W, c20Mult, c20Inc⟩

theorem c20_core : chkCore c20Data.toB 80 = true := by decide +kernel
theorem c20_conv : chkConv c20Data 80 = true := by decide +kernel
theorem c20_inc : chkInc c20Data 80 = true := by decide +kernel

/-- **The class-(2,0) set is a closed fan** (any positive placement of its corners along their directions). -/
theorem c20_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps c20Data.toB 80 lam) (bPart c20Data.toB 80) (bSg c20Data.toB 80) (bSg' c20Data.toB 80) :=
  closedFan_of_convex c20Data 80 c20_core c20_conv c20_inc lam hlam

/-- Class (2,0), skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided triangulation. -/
theorem c20_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 80 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps c20Data.toB 80 lam) P Q ↔
      lineContact (rSect (bSteps c20Data.toB 80 lam) P) (rSect (bSteps c20Data.toB 80 lam) Q) :=
  global_network (c20_closedFan lam hlam) d hP hQ hPQ

open Classical in
/-- Class (2,0): `80 (d + 1)²` members, three bonds each, `120 (d + 1)²` bonds. -/
theorem c20_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 80) d).card = 80 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps c20Data.toB 80 lam) d).degree P = 3) ∧
      (bondGraph (bSteps c20Data.toB 80 lam) d).edgeFinset.card = 120 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (c20_closedFan lam hlam) d, ?_⟩
  have := bond_count (c20_closedFan lam hlam) d
  omega

theorem c20_tris : netTris 2 0 = decodeTris net20Flat := by decide +kernel
theorem c20_nbrs : nbrsOf (decodeTris net20Flat) = net20Nbrs := by decide +kernel

theorem c20_iso_check : isoOk c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a [])
    pic20 piInvc20 = true := by decide +kernel

/-- **Class (2,0): the body's bond network is GP(2,0).** -/
theorem c20_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c20Data.toB 80 lam) 0 ≃g gpNet 2 0 80) := by
  have h := iso_of_check (c20_closedFan lam hlam) (by norm_num) 0 _ _ _ c20_iso_check
  unfold gpNet
  rw [c20_tris, c20_nbrs]
  exact h

/-- The class-(2,1) set: 140 heptahedra. -/
def c21Data : CData := ⟨c21Dirs, c21Tri, c21Part, c21Sg, c21Sg', c21W, c21Mult, c21Inc⟩

theorem c21_core : chkCore c21Data.toB 140 = true := by decide +kernel
theorem c21_conv : chkConv c21Data 140 = true := by decide +kernel
theorem c21_inc : chkInc c21Data 140 = true := by decide +kernel

/-- **The class-(2,1) set is a closed fan** (any positive placement of its corners along their directions). -/
theorem c21_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps c21Data.toB 140 lam) (bPart c21Data.toB 140) (bSg c21Data.toB 140) (bSg' c21Data.toB 140) :=
  closedFan_of_convex c21Data 140 c21_core c21_conv c21_inc lam hlam

/-- Class (2,1), skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided triangulation. -/
theorem c21_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 140 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps c21Data.toB 140 lam) P Q ↔
      lineContact (rSect (bSteps c21Data.toB 140 lam) P) (rSect (bSteps c21Data.toB 140 lam) Q) :=
  global_network (c21_closedFan lam hlam) d hP hQ hPQ

open Classical in
/-- Class (2,1): `140 (d + 1)²` members, three bonds each, `210 (d + 1)²` bonds. -/
theorem c21_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 140) d).card = 140 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps c21Data.toB 140 lam) d).degree P = 3) ∧
      (bondGraph (bSteps c21Data.toB 140 lam) d).edgeFinset.card = 210 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (c21_closedFan lam hlam) d, ?_⟩
  have := bond_count (c21_closedFan lam hlam) d
  omega

theorem c21_tris : netTris 2 1 = decodeTris net21Flat := by decide +kernel
theorem c21_nbrs : nbrsOf (decodeTris net21Flat) = net21Nbrs := by decide +kernel

theorem c21_iso_check : isoOk c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a [])
    pic21 piInvc21 = true := by decide +kernel

/-- **Class (2,1): the body's bond network is GP(2,1).** -/
theorem c21_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c21Data.toB 140 lam) 0 ≃g gpNet 2 1 140) := by
  have h := iso_of_check (c21_closedFan lam hlam) (by norm_num) 0 _ _ _ c21_iso_check
  unfold gpNet
  rw [c21_tris, c21_nbrs]
  exact h

/-- The class-(3,1) set: 260 heptahedra. -/
def c31Data : CData := ⟨c31Dirs, c31Tri, c31Part, c31Sg, c31Sg', c31W, c31Mult, c31Inc⟩

theorem c31_core : chkCore c31Data.toB 260 = true := by decide +kernel
theorem c31_conv : chkConv c31Data 260 = true := by decide +kernel
theorem c31_inc : chkInc c31Data 260 = true := by decide +kernel

/-- **The class-(3,1) set is a closed fan** (any positive placement of its corners along their directions). -/
theorem c31_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps c31Data.toB 260 lam) (bPart c31Data.toB 260) (bSg c31Data.toB 260) (bSg' c31Data.toB 260) :=
  closedFan_of_convex c31Data 260 c31_core c31_conv c31_inc lam hlam

/-- Class (3,1), skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided triangulation. -/
theorem c31_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 260 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps c31Data.toB 260 lam) P Q ↔
      lineContact (rSect (bSteps c31Data.toB 260 lam) P) (rSect (bSteps c31Data.toB 260 lam) Q) :=
  global_network (c31_closedFan lam hlam) d hP hQ hPQ

open Classical in
/-- Class (3,1): `260 (d + 1)²` members, three bonds each, `390 (d + 1)²` bonds. -/
theorem c31_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 260) d).card = 260 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps c31Data.toB 260 lam) d).degree P = 3) ∧
      (bondGraph (bSteps c31Data.toB 260 lam) d).edgeFinset.card = 390 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (c31_closedFan lam hlam) d, ?_⟩
  have := bond_count (c31_closedFan lam hlam) d
  omega

theorem c31_tris : netTris 3 1 = decodeTris net31Flat := by decide +kernel
theorem c31_nbrs : nbrsOf (decodeTris net31Flat) = net31Nbrs := by decide +kernel

theorem c31_iso_check : isoOk c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a [])
    pic31 piInvc31 = true := by decide +kernel

/-- **Class (3,1): the body's bond network is GP(3,1).** -/
theorem c31_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c31Data.toB 260 lam) 0 ≃g gpNet 3 1 260) := by
  have h := iso_of_check (c31_closedFan lam hlam) (by norm_num) 0 _ _ _ c31_iso_check
  unfold gpNet
  rw [c31_tris, c31_nbrs]
  exact h

/-- The class-(3,2) set: 380 heptahedra. -/
def c32Data : CData := ⟨c32Dirs, c32Tri, c32Part, c32Sg, c32Sg', c32W, c32Mult, c32Inc⟩

theorem c32_core : chkCore c32Data.toB 380 = true := by decide +kernel
theorem c32_conv : chkConv c32Data 380 = true := by decide +kernel
theorem c32_inc : chkInc c32Data 380 = true := by decide +kernel

/-- **The class-(3,2) set is a closed fan** (any positive placement of its corners along their directions). -/
theorem c32_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps c32Data.toB 380 lam) (bPart c32Data.toB 380) (bSg c32Data.toB 380) (bSg' c32Data.toB 380) :=
  closedFan_of_convex c32Data 380 c32_core c32_conv c32_inc lam hlam

/-- Class (3,2), skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided triangulation. -/
theorem c32_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 380 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps c32Data.toB 380 lam) P Q ↔
      lineContact (rSect (bSteps c32Data.toB 380 lam) P) (rSect (bSteps c32Data.toB 380 lam) Q) :=
  global_network (c32_closedFan lam hlam) d hP hQ hPQ

open Classical in
/-- Class (3,2): `380 (d + 1)²` members, three bonds each, `570 (d + 1)²` bonds. -/
theorem c32_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 380) d).card = 380 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps c32Data.toB 380 lam) d).degree P = 3) ∧
      (bondGraph (bSteps c32Data.toB 380 lam) d).edgeFinset.card = 570 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (c32_closedFan lam hlam) d, ?_⟩
  have := bond_count (c32_closedFan lam hlam) d
  omega

theorem c32_tris : netTris 3 2 = decodeTris net32Flat := by decide +kernel
theorem c32_nbrs : nbrsOf (decodeTris net32Flat) = net32Nbrs := by decide +kernel

theorem c32_iso_check : isoOk c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a [])
    pic32 piInvc32 = true := by decide +kernel

/-- **Class (3,2): the body's bond network is GP(3,2).** -/
theorem c32_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c32Data.toB 380 lam) 0 ≃g gpNet 3 2 380) := by
  have h := iso_of_check (c32_closedFan lam hlam) (by norm_num) 0 _ _ _ c32_iso_check
  unfold gpNet
  rw [c32_tris, c32_nbrs]
  exact h

end DictoHeptahedraProof
