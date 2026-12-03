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

theorem c11_coreB_b0 : (List.range' 0 20).all (chkCoreT c11Data.toB 60) = true := by decide +kernel

theorem c11_coreB_b1 : (List.range' 20 20).all (chkCoreT c11Data.toB 60) = true := by decide +kernel

theorem c11_coreB_b2 : (List.range' 40 20).all (chkCoreT c11Data.toB 60) = true := by decide +kernel

theorem c11_coreB_all : (List.range 60).all (chkCoreT c11Data.toB 60) = true :=
  all_range_of_blocks _ 60 20 (by norm_num) fun j hj => by
    have hj' : j < 3 := by omega
    interval_cases j
    · exact c11_coreB_b0
    · exact c11_coreB_b1
    · exact c11_coreB_b2

theorem c11_core : chkCore c11Data.toB 60 = true := c11_coreB_all

theorem c11_mult : (List.range c11Data.dirs.length).all (fun v => decide (1 ≤ c11Data.mult.getD v 0)) = true := by
  decide +kernel

theorem c11_convB_b0 : (List.range' 0 20).all (chkConvT c11Data) = true := by decide +kernel

theorem c11_convB_b1 : (List.range' 20 20).all (chkConvT c11Data) = true := by decide +kernel

theorem c11_convB_b2 : (List.range' 40 20).all (chkConvT c11Data) = true := by decide +kernel

theorem c11_convB_all : (List.range 60).all (chkConvT c11Data) = true :=
  all_range_of_blocks _ 60 20 (by norm_num) fun j hj => by
    have hj' : j < 3 := by omega
    interval_cases j
    · exact c11_convB_b0
    · exact c11_convB_b1
    · exact c11_convB_b2

theorem c11_conv : chkConv c11Data 60 = true := by
  simp only [chkConv, Bool.and_eq_true]; exact ⟨c11_mult, c11_convB_all⟩

theorem c11_incT_b0 : (List.range' 0 20).all (chkIncT c11Data) = true := by decide +kernel

theorem c11_incT_b1 : (List.range' 20 20).all (chkIncT c11Data) = true := by decide +kernel

theorem c11_incT_b2 : (List.range' 40 20).all (chkIncT c11Data) = true := by decide +kernel

theorem c11_incT_all : (List.range 60).all (chkIncT c11Data) = true :=
  all_range_of_blocks _ 60 20 (by norm_num) fun j hj => by
    have hj' : j < 3 := by omega
    interval_cases j
    · exact c11_incT_b0
    · exact c11_incT_b1
    · exact c11_incT_b2

theorem c11_incV_len : c11Data.dirs.length = 32 := by decide +kernel

theorem c11_incV_b0 : (List.range' 0 20).all (chkIncV c11Data) = true := by decide +kernel

theorem c11_incV_b1 : (List.range' 20 20).all (chkIncV c11Data) = true := by decide +kernel

theorem c11_incV_all : (List.range 32).all (chkIncV c11Data) = true :=
  all_range_of_blocks _ 32 20 (by norm_num) fun j hj => by
    have hj' : j < 2 := by omega
    interval_cases j
    · exact c11_incV_b0
    · exact c11_incV_b1

theorem c11_inc : chkInc c11Data 60 = true := by
  simp only [chkInc, Bool.and_eq_true]; rw [c11_incV_len]; exact ⟨c11_incT_all, c11_incV_all⟩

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

theorem c11_isoB_b0 : (List.range' 0 20).all (isoT c11Data.toB 60 0 (by norm_num) (60 * (0 + 1) ^ 2) (fun a => net11Nbrs.getD a []) pic11 piInvc11) = true := by decide +kernel

theorem c11_isoB_b1 : (List.range' 20 20).all (isoT c11Data.toB 60 0 (by norm_num) (60 * (0 + 1) ^ 2) (fun a => net11Nbrs.getD a []) pic11 piInvc11) = true := by decide +kernel

theorem c11_isoB_b2 : (List.range' 40 20).all (isoT c11Data.toB 60 0 (by norm_num) (60 * (0 + 1) ^ 2) (fun a => net11Nbrs.getD a []) pic11 piInvc11) = true := by decide +kernel

theorem c11_isoB_all : (List.range 60).all (isoT c11Data.toB 60 0 (by norm_num) (60 * (0 + 1) ^ 2) (fun a => net11Nbrs.getD a []) pic11 piInvc11) = true :=
  all_range_of_blocks _ 60 20 (by norm_num) fun j hj => by
    have hj' : j < 3 := by omega
    interval_cases j
    · exact c11_isoB_b0
    · exact c11_isoB_b1
    · exact c11_isoB_b2

theorem c11_iso_check : isoOk c11Data.toB 60 0 (by norm_num) (60 * (0 + 1) ^ 2) (fun a => net11Nbrs.getD a [])
    pic11 piInvc11 = true := c11_isoB_all

/-- **Class (1,1): the body's bond network is GP(1,1).** -/
theorem c11_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c11Data.toB 60 lam) 0 ≃g gpNet 1 1 60) := by
  have h := iso_of_check (c11_closedFan lam hlam) (by norm_num) 0 _ _ _ c11_iso_check
  unfold gpNet
  rw [c11_tris, c11_nbrs]
  exact h

/-- The class-(2,0) set: 80 heptahedra. -/
def c20Data : CData := ⟨c20Dirs, c20Tri, c20Part, c20Sg, c20Sg', c20W, c20Mult, c20Inc⟩

theorem c20_coreB_b0 : (List.range' 0 20).all (chkCoreT c20Data.toB 80) = true := by decide +kernel

theorem c20_coreB_b1 : (List.range' 20 20).all (chkCoreT c20Data.toB 80) = true := by decide +kernel

theorem c20_coreB_b2 : (List.range' 40 20).all (chkCoreT c20Data.toB 80) = true := by decide +kernel

theorem c20_coreB_b3 : (List.range' 60 20).all (chkCoreT c20Data.toB 80) = true := by decide +kernel

theorem c20_coreB_all : (List.range 80).all (chkCoreT c20Data.toB 80) = true :=
  all_range_of_blocks _ 80 20 (by norm_num) fun j hj => by
    have hj' : j < 4 := by omega
    interval_cases j
    · exact c20_coreB_b0
    · exact c20_coreB_b1
    · exact c20_coreB_b2
    · exact c20_coreB_b3

theorem c20_core : chkCore c20Data.toB 80 = true := c20_coreB_all

theorem c20_mult : (List.range c20Data.dirs.length).all (fun v => decide (1 ≤ c20Data.mult.getD v 0)) = true := by
  decide +kernel

theorem c20_convB_b0 : (List.range' 0 20).all (chkConvT c20Data) = true := by decide +kernel

theorem c20_convB_b1 : (List.range' 20 20).all (chkConvT c20Data) = true := by decide +kernel

theorem c20_convB_b2 : (List.range' 40 20).all (chkConvT c20Data) = true := by decide +kernel

theorem c20_convB_b3 : (List.range' 60 20).all (chkConvT c20Data) = true := by decide +kernel

theorem c20_convB_all : (List.range 80).all (chkConvT c20Data) = true :=
  all_range_of_blocks _ 80 20 (by norm_num) fun j hj => by
    have hj' : j < 4 := by omega
    interval_cases j
    · exact c20_convB_b0
    · exact c20_convB_b1
    · exact c20_convB_b2
    · exact c20_convB_b3

theorem c20_conv : chkConv c20Data 80 = true := by
  simp only [chkConv, Bool.and_eq_true]; exact ⟨c20_mult, c20_convB_all⟩

theorem c20_incT_b0 : (List.range' 0 20).all (chkIncT c20Data) = true := by decide +kernel

theorem c20_incT_b1 : (List.range' 20 20).all (chkIncT c20Data) = true := by decide +kernel

theorem c20_incT_b2 : (List.range' 40 20).all (chkIncT c20Data) = true := by decide +kernel

theorem c20_incT_b3 : (List.range' 60 20).all (chkIncT c20Data) = true := by decide +kernel

theorem c20_incT_all : (List.range 80).all (chkIncT c20Data) = true :=
  all_range_of_blocks _ 80 20 (by norm_num) fun j hj => by
    have hj' : j < 4 := by omega
    interval_cases j
    · exact c20_incT_b0
    · exact c20_incT_b1
    · exact c20_incT_b2
    · exact c20_incT_b3

theorem c20_incV_len : c20Data.dirs.length = 42 := by decide +kernel

theorem c20_incV_b0 : (List.range' 0 20).all (chkIncV c20Data) = true := by decide +kernel

theorem c20_incV_b1 : (List.range' 20 20).all (chkIncV c20Data) = true := by decide +kernel

theorem c20_incV_b2 : (List.range' 40 20).all (chkIncV c20Data) = true := by decide +kernel

theorem c20_incV_all : (List.range 42).all (chkIncV c20Data) = true :=
  all_range_of_blocks _ 42 20 (by norm_num) fun j hj => by
    have hj' : j < 3 := by omega
    interval_cases j
    · exact c20_incV_b0
    · exact c20_incV_b1
    · exact c20_incV_b2

theorem c20_inc : chkInc c20Data 80 = true := by
  simp only [chkInc, Bool.and_eq_true]; rw [c20_incV_len]; exact ⟨c20_incT_all, c20_incV_all⟩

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

theorem c20_isoB_b0 : (List.range' 0 20).all (isoT c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a []) pic20 piInvc20) = true := by decide +kernel

theorem c20_isoB_b1 : (List.range' 20 20).all (isoT c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a []) pic20 piInvc20) = true := by decide +kernel

theorem c20_isoB_b2 : (List.range' 40 20).all (isoT c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a []) pic20 piInvc20) = true := by decide +kernel

theorem c20_isoB_b3 : (List.range' 60 20).all (isoT c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a []) pic20 piInvc20) = true := by decide +kernel

theorem c20_isoB_all : (List.range 80).all (isoT c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a []) pic20 piInvc20) = true :=
  all_range_of_blocks _ 80 20 (by norm_num) fun j hj => by
    have hj' : j < 4 := by omega
    interval_cases j
    · exact c20_isoB_b0
    · exact c20_isoB_b1
    · exact c20_isoB_b2
    · exact c20_isoB_b3

theorem c20_iso_check : isoOk c20Data.toB 80 0 (by norm_num) (80 * (0 + 1) ^ 2) (fun a => net20Nbrs.getD a [])
    pic20 piInvc20 = true := c20_isoB_all

/-- **Class (2,0): the body's bond network is GP(2,0).** -/
theorem c20_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c20Data.toB 80 lam) 0 ≃g gpNet 2 0 80) := by
  have h := iso_of_check (c20_closedFan lam hlam) (by norm_num) 0 _ _ _ c20_iso_check
  unfold gpNet
  rw [c20_tris, c20_nbrs]
  exact h

/-- The class-(2,1) set: 140 heptahedra. -/
def c21Data : CData := ⟨c21Dirs, c21Tri, c21Part, c21Sg, c21Sg', c21W, c21Mult, c21Inc⟩

theorem c21_coreB_b0 : (List.range' 0 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_b1 : (List.range' 20 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_b2 : (List.range' 40 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_b3 : (List.range' 60 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_b4 : (List.range' 80 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_b5 : (List.range' 100 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_b6 : (List.range' 120 20).all (chkCoreT c21Data.toB 140) = true := by decide +kernel

theorem c21_coreB_all : (List.range 140).all (chkCoreT c21Data.toB 140) = true :=
  all_range_of_blocks _ 140 20 (by norm_num) fun j hj => by
    have hj' : j < 7 := by omega
    interval_cases j
    · exact c21_coreB_b0
    · exact c21_coreB_b1
    · exact c21_coreB_b2
    · exact c21_coreB_b3
    · exact c21_coreB_b4
    · exact c21_coreB_b5
    · exact c21_coreB_b6

theorem c21_core : chkCore c21Data.toB 140 = true := c21_coreB_all

theorem c21_mult : (List.range c21Data.dirs.length).all (fun v => decide (1 ≤ c21Data.mult.getD v 0)) = true := by
  decide +kernel

theorem c21_convB_b0 : (List.range' 0 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_b1 : (List.range' 20 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_b2 : (List.range' 40 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_b3 : (List.range' 60 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_b4 : (List.range' 80 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_b5 : (List.range' 100 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_b6 : (List.range' 120 20).all (chkConvT c21Data) = true := by decide +kernel

theorem c21_convB_all : (List.range 140).all (chkConvT c21Data) = true :=
  all_range_of_blocks _ 140 20 (by norm_num) fun j hj => by
    have hj' : j < 7 := by omega
    interval_cases j
    · exact c21_convB_b0
    · exact c21_convB_b1
    · exact c21_convB_b2
    · exact c21_convB_b3
    · exact c21_convB_b4
    · exact c21_convB_b5
    · exact c21_convB_b6

theorem c21_conv : chkConv c21Data 140 = true := by
  simp only [chkConv, Bool.and_eq_true]; exact ⟨c21_mult, c21_convB_all⟩

theorem c21_incT_b0 : (List.range' 0 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_b1 : (List.range' 20 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_b2 : (List.range' 40 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_b3 : (List.range' 60 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_b4 : (List.range' 80 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_b5 : (List.range' 100 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_b6 : (List.range' 120 20).all (chkIncT c21Data) = true := by decide +kernel

theorem c21_incT_all : (List.range 140).all (chkIncT c21Data) = true :=
  all_range_of_blocks _ 140 20 (by norm_num) fun j hj => by
    have hj' : j < 7 := by omega
    interval_cases j
    · exact c21_incT_b0
    · exact c21_incT_b1
    · exact c21_incT_b2
    · exact c21_incT_b3
    · exact c21_incT_b4
    · exact c21_incT_b5
    · exact c21_incT_b6

theorem c21_incV_len : c21Data.dirs.length = 72 := by decide +kernel

theorem c21_incV_b0 : (List.range' 0 20).all (chkIncV c21Data) = true := by decide +kernel

theorem c21_incV_b1 : (List.range' 20 20).all (chkIncV c21Data) = true := by decide +kernel

theorem c21_incV_b2 : (List.range' 40 20).all (chkIncV c21Data) = true := by decide +kernel

theorem c21_incV_b3 : (List.range' 60 20).all (chkIncV c21Data) = true := by decide +kernel

theorem c21_incV_all : (List.range 72).all (chkIncV c21Data) = true :=
  all_range_of_blocks _ 72 20 (by norm_num) fun j hj => by
    have hj' : j < 4 := by omega
    interval_cases j
    · exact c21_incV_b0
    · exact c21_incV_b1
    · exact c21_incV_b2
    · exact c21_incV_b3

theorem c21_inc : chkInc c21Data 140 = true := by
  simp only [chkInc, Bool.and_eq_true]; rw [c21_incV_len]; exact ⟨c21_incT_all, c21_incV_all⟩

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

theorem c21_isoB_b0 : (List.range' 0 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_b1 : (List.range' 20 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_b2 : (List.range' 40 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_b3 : (List.range' 60 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_b4 : (List.range' 80 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_b5 : (List.range' 100 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_b6 : (List.range' 120 20).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true := by decide +kernel

theorem c21_isoB_all : (List.range 140).all (isoT c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a []) pic21 piInvc21) = true :=
  all_range_of_blocks _ 140 20 (by norm_num) fun j hj => by
    have hj' : j < 7 := by omega
    interval_cases j
    · exact c21_isoB_b0
    · exact c21_isoB_b1
    · exact c21_isoB_b2
    · exact c21_isoB_b3
    · exact c21_isoB_b4
    · exact c21_isoB_b5
    · exact c21_isoB_b6

theorem c21_iso_check : isoOk c21Data.toB 140 0 (by norm_num) (140 * (0 + 1) ^ 2) (fun a => net21Nbrs.getD a [])
    pic21 piInvc21 = true := c21_isoB_all

/-- **Class (2,1): the body's bond network is GP(2,1).** -/
theorem c21_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c21Data.toB 140 lam) 0 ≃g gpNet 2 1 140) := by
  have h := iso_of_check (c21_closedFan lam hlam) (by norm_num) 0 _ _ _ c21_iso_check
  unfold gpNet
  rw [c21_tris, c21_nbrs]
  exact h

/-- The class-(3,1) set: 260 heptahedra. -/
def c31Data : CData := ⟨c31Dirs, c31Tri, c31Part, c31Sg, c31Sg', c31W, c31Mult, c31Inc⟩

theorem c31_coreB_b0 : (List.range' 0 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b1 : (List.range' 20 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b2 : (List.range' 40 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b3 : (List.range' 60 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b4 : (List.range' 80 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b5 : (List.range' 100 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b6 : (List.range' 120 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b7 : (List.range' 140 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b8 : (List.range' 160 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b9 : (List.range' 180 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b10 : (List.range' 200 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b11 : (List.range' 220 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_b12 : (List.range' 240 20).all (chkCoreT c31Data.toB 260) = true := by decide +kernel

theorem c31_coreB_all : (List.range 260).all (chkCoreT c31Data.toB 260) = true :=
  all_range_of_blocks _ 260 20 (by norm_num) fun j hj => by
    have hj' : j < 13 := by omega
    interval_cases j
    · exact c31_coreB_b0
    · exact c31_coreB_b1
    · exact c31_coreB_b2
    · exact c31_coreB_b3
    · exact c31_coreB_b4
    · exact c31_coreB_b5
    · exact c31_coreB_b6
    · exact c31_coreB_b7
    · exact c31_coreB_b8
    · exact c31_coreB_b9
    · exact c31_coreB_b10
    · exact c31_coreB_b11
    · exact c31_coreB_b12

theorem c31_core : chkCore c31Data.toB 260 = true := c31_coreB_all

theorem c31_mult : (List.range c31Data.dirs.length).all (fun v => decide (1 ≤ c31Data.mult.getD v 0)) = true := by
  decide +kernel

theorem c31_convB_b0 : (List.range' 0 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b1 : (List.range' 20 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b2 : (List.range' 40 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b3 : (List.range' 60 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b4 : (List.range' 80 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b5 : (List.range' 100 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b6 : (List.range' 120 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b7 : (List.range' 140 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b8 : (List.range' 160 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b9 : (List.range' 180 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b10 : (List.range' 200 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b11 : (List.range' 220 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_b12 : (List.range' 240 20).all (chkConvT c31Data) = true := by decide +kernel

theorem c31_convB_all : (List.range 260).all (chkConvT c31Data) = true :=
  all_range_of_blocks _ 260 20 (by norm_num) fun j hj => by
    have hj' : j < 13 := by omega
    interval_cases j
    · exact c31_convB_b0
    · exact c31_convB_b1
    · exact c31_convB_b2
    · exact c31_convB_b3
    · exact c31_convB_b4
    · exact c31_convB_b5
    · exact c31_convB_b6
    · exact c31_convB_b7
    · exact c31_convB_b8
    · exact c31_convB_b9
    · exact c31_convB_b10
    · exact c31_convB_b11
    · exact c31_convB_b12

theorem c31_conv : chkConv c31Data 260 = true := by
  simp only [chkConv, Bool.and_eq_true]; exact ⟨c31_mult, c31_convB_all⟩

theorem c31_incT_b0 : (List.range' 0 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b1 : (List.range' 20 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b2 : (List.range' 40 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b3 : (List.range' 60 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b4 : (List.range' 80 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b5 : (List.range' 100 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b6 : (List.range' 120 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b7 : (List.range' 140 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b8 : (List.range' 160 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b9 : (List.range' 180 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b10 : (List.range' 200 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b11 : (List.range' 220 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_b12 : (List.range' 240 20).all (chkIncT c31Data) = true := by decide +kernel

theorem c31_incT_all : (List.range 260).all (chkIncT c31Data) = true :=
  all_range_of_blocks _ 260 20 (by norm_num) fun j hj => by
    have hj' : j < 13 := by omega
    interval_cases j
    · exact c31_incT_b0
    · exact c31_incT_b1
    · exact c31_incT_b2
    · exact c31_incT_b3
    · exact c31_incT_b4
    · exact c31_incT_b5
    · exact c31_incT_b6
    · exact c31_incT_b7
    · exact c31_incT_b8
    · exact c31_incT_b9
    · exact c31_incT_b10
    · exact c31_incT_b11
    · exact c31_incT_b12

theorem c31_incV_len : c31Data.dirs.length = 132 := by decide +kernel

theorem c31_incV_b0 : (List.range' 0 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_b1 : (List.range' 20 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_b2 : (List.range' 40 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_b3 : (List.range' 60 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_b4 : (List.range' 80 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_b5 : (List.range' 100 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_b6 : (List.range' 120 20).all (chkIncV c31Data) = true := by decide +kernel

theorem c31_incV_all : (List.range 132).all (chkIncV c31Data) = true :=
  all_range_of_blocks _ 132 20 (by norm_num) fun j hj => by
    have hj' : j < 7 := by omega
    interval_cases j
    · exact c31_incV_b0
    · exact c31_incV_b1
    · exact c31_incV_b2
    · exact c31_incV_b3
    · exact c31_incV_b4
    · exact c31_incV_b5
    · exact c31_incV_b6

theorem c31_inc : chkInc c31Data 260 = true := by
  simp only [chkInc, Bool.and_eq_true]; rw [c31_incV_len]; exact ⟨c31_incT_all, c31_incV_all⟩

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

theorem c31_isoB_b0 : (List.range' 0 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b1 : (List.range' 20 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b2 : (List.range' 40 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b3 : (List.range' 60 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b4 : (List.range' 80 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b5 : (List.range' 100 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b6 : (List.range' 120 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b7 : (List.range' 140 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b8 : (List.range' 160 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b9 : (List.range' 180 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b10 : (List.range' 200 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b11 : (List.range' 220 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_b12 : (List.range' 240 20).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true := by decide +kernel

theorem c31_isoB_all : (List.range 260).all (isoT c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a []) pic31 piInvc31) = true :=
  all_range_of_blocks _ 260 20 (by norm_num) fun j hj => by
    have hj' : j < 13 := by omega
    interval_cases j
    · exact c31_isoB_b0
    · exact c31_isoB_b1
    · exact c31_isoB_b2
    · exact c31_isoB_b3
    · exact c31_isoB_b4
    · exact c31_isoB_b5
    · exact c31_isoB_b6
    · exact c31_isoB_b7
    · exact c31_isoB_b8
    · exact c31_isoB_b9
    · exact c31_isoB_b10
    · exact c31_isoB_b11
    · exact c31_isoB_b12

theorem c31_iso_check : isoOk c31Data.toB 260 0 (by norm_num) (260 * (0 + 1) ^ 2) (fun a => net31Nbrs.getD a [])
    pic31 piInvc31 = true := c31_isoB_all

/-- **Class (3,1): the body's bond network is GP(3,1).** -/
theorem c31_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c31Data.toB 260 lam) 0 ≃g gpNet 3 1 260) := by
  have h := iso_of_check (c31_closedFan lam hlam) (by norm_num) 0 _ _ _ c31_iso_check
  unfold gpNet
  rw [c31_tris, c31_nbrs]
  exact h

/-- The class-(3,2) set: 380 heptahedra. -/
def c32Data : CData := ⟨c32Dirs, c32Tri, c32Part, c32Sg, c32Sg', c32W, c32Mult, c32Inc⟩

theorem c32_coreB_b0 : (List.range' 0 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b1 : (List.range' 20 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b2 : (List.range' 40 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b3 : (List.range' 60 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b4 : (List.range' 80 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b5 : (List.range' 100 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b6 : (List.range' 120 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b7 : (List.range' 140 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b8 : (List.range' 160 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b9 : (List.range' 180 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b10 : (List.range' 200 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b11 : (List.range' 220 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b12 : (List.range' 240 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b13 : (List.range' 260 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b14 : (List.range' 280 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b15 : (List.range' 300 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b16 : (List.range' 320 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b17 : (List.range' 340 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_b18 : (List.range' 360 20).all (chkCoreT c32Data.toB 380) = true := by decide +kernel

theorem c32_coreB_all : (List.range 380).all (chkCoreT c32Data.toB 380) = true :=
  all_range_of_blocks _ 380 20 (by norm_num) fun j hj => by
    have hj' : j < 19 := by omega
    interval_cases j
    · exact c32_coreB_b0
    · exact c32_coreB_b1
    · exact c32_coreB_b2
    · exact c32_coreB_b3
    · exact c32_coreB_b4
    · exact c32_coreB_b5
    · exact c32_coreB_b6
    · exact c32_coreB_b7
    · exact c32_coreB_b8
    · exact c32_coreB_b9
    · exact c32_coreB_b10
    · exact c32_coreB_b11
    · exact c32_coreB_b12
    · exact c32_coreB_b13
    · exact c32_coreB_b14
    · exact c32_coreB_b15
    · exact c32_coreB_b16
    · exact c32_coreB_b17
    · exact c32_coreB_b18

theorem c32_core : chkCore c32Data.toB 380 = true := c32_coreB_all

theorem c32_mult : (List.range c32Data.dirs.length).all (fun v => decide (1 ≤ c32Data.mult.getD v 0)) = true := by
  decide +kernel

theorem c32_convB_b0 : (List.range' 0 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b1 : (List.range' 20 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b2 : (List.range' 40 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b3 : (List.range' 60 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b4 : (List.range' 80 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b5 : (List.range' 100 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b6 : (List.range' 120 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b7 : (List.range' 140 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b8 : (List.range' 160 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b9 : (List.range' 180 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b10 : (List.range' 200 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b11 : (List.range' 220 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b12 : (List.range' 240 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b13 : (List.range' 260 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b14 : (List.range' 280 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b15 : (List.range' 300 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b16 : (List.range' 320 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b17 : (List.range' 340 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_b18 : (List.range' 360 20).all (chkConvT c32Data) = true := by decide +kernel

theorem c32_convB_all : (List.range 380).all (chkConvT c32Data) = true :=
  all_range_of_blocks _ 380 20 (by norm_num) fun j hj => by
    have hj' : j < 19 := by omega
    interval_cases j
    · exact c32_convB_b0
    · exact c32_convB_b1
    · exact c32_convB_b2
    · exact c32_convB_b3
    · exact c32_convB_b4
    · exact c32_convB_b5
    · exact c32_convB_b6
    · exact c32_convB_b7
    · exact c32_convB_b8
    · exact c32_convB_b9
    · exact c32_convB_b10
    · exact c32_convB_b11
    · exact c32_convB_b12
    · exact c32_convB_b13
    · exact c32_convB_b14
    · exact c32_convB_b15
    · exact c32_convB_b16
    · exact c32_convB_b17
    · exact c32_convB_b18

theorem c32_conv : chkConv c32Data 380 = true := by
  simp only [chkConv, Bool.and_eq_true]; exact ⟨c32_mult, c32_convB_all⟩

theorem c32_incT_b0 : (List.range' 0 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b1 : (List.range' 20 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b2 : (List.range' 40 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b3 : (List.range' 60 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b4 : (List.range' 80 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b5 : (List.range' 100 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b6 : (List.range' 120 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b7 : (List.range' 140 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b8 : (List.range' 160 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b9 : (List.range' 180 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b10 : (List.range' 200 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b11 : (List.range' 220 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b12 : (List.range' 240 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b13 : (List.range' 260 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b14 : (List.range' 280 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b15 : (List.range' 300 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b16 : (List.range' 320 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b17 : (List.range' 340 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_b18 : (List.range' 360 20).all (chkIncT c32Data) = true := by decide +kernel

theorem c32_incT_all : (List.range 380).all (chkIncT c32Data) = true :=
  all_range_of_blocks _ 380 20 (by norm_num) fun j hj => by
    have hj' : j < 19 := by omega
    interval_cases j
    · exact c32_incT_b0
    · exact c32_incT_b1
    · exact c32_incT_b2
    · exact c32_incT_b3
    · exact c32_incT_b4
    · exact c32_incT_b5
    · exact c32_incT_b6
    · exact c32_incT_b7
    · exact c32_incT_b8
    · exact c32_incT_b9
    · exact c32_incT_b10
    · exact c32_incT_b11
    · exact c32_incT_b12
    · exact c32_incT_b13
    · exact c32_incT_b14
    · exact c32_incT_b15
    · exact c32_incT_b16
    · exact c32_incT_b17
    · exact c32_incT_b18

theorem c32_incV_len : c32Data.dirs.length = 192 := by decide +kernel

theorem c32_incV_b0 : (List.range' 0 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b1 : (List.range' 20 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b2 : (List.range' 40 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b3 : (List.range' 60 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b4 : (List.range' 80 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b5 : (List.range' 100 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b6 : (List.range' 120 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b7 : (List.range' 140 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b8 : (List.range' 160 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_b9 : (List.range' 180 20).all (chkIncV c32Data) = true := by decide +kernel

theorem c32_incV_all : (List.range 192).all (chkIncV c32Data) = true :=
  all_range_of_blocks _ 192 20 (by norm_num) fun j hj => by
    have hj' : j < 10 := by omega
    interval_cases j
    · exact c32_incV_b0
    · exact c32_incV_b1
    · exact c32_incV_b2
    · exact c32_incV_b3
    · exact c32_incV_b4
    · exact c32_incV_b5
    · exact c32_incV_b6
    · exact c32_incV_b7
    · exact c32_incV_b8
    · exact c32_incV_b9

theorem c32_inc : chkInc c32Data 380 = true := by
  simp only [chkInc, Bool.and_eq_true]; rw [c32_incV_len]; exact ⟨c32_incT_all, c32_incV_all⟩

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

theorem c32_isoB_b0 : (List.range' 0 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b1 : (List.range' 20 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b2 : (List.range' 40 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b3 : (List.range' 60 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b4 : (List.range' 80 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b5 : (List.range' 100 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b6 : (List.range' 120 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b7 : (List.range' 140 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b8 : (List.range' 160 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b9 : (List.range' 180 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b10 : (List.range' 200 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b11 : (List.range' 220 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b12 : (List.range' 240 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b13 : (List.range' 260 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b14 : (List.range' 280 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b15 : (List.range' 300 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b16 : (List.range' 320 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b17 : (List.range' 340 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_b18 : (List.range' 360 20).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true := by decide +kernel

theorem c32_isoB_all : (List.range 380).all (isoT c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a []) pic32 piInvc32) = true :=
  all_range_of_blocks _ 380 20 (by norm_num) fun j hj => by
    have hj' : j < 19 := by omega
    interval_cases j
    · exact c32_isoB_b0
    · exact c32_isoB_b1
    · exact c32_isoB_b2
    · exact c32_isoB_b3
    · exact c32_isoB_b4
    · exact c32_isoB_b5
    · exact c32_isoB_b6
    · exact c32_isoB_b7
    · exact c32_isoB_b8
    · exact c32_isoB_b9
    · exact c32_isoB_b10
    · exact c32_isoB_b11
    · exact c32_isoB_b12
    · exact c32_isoB_b13
    · exact c32_isoB_b14
    · exact c32_isoB_b15
    · exact c32_isoB_b16
    · exact c32_isoB_b17
    · exact c32_isoB_b18

theorem c32_iso_check : isoOk c32Data.toB 380 0 (by norm_num) (380 * (0 + 1) ^ 2) (fun a => net32Nbrs.getD a [])
    pic32 piInvc32 = true := c32_isoB_all

/-- **Class (3,2): the body's bond network is GP(3,2).** -/
theorem c32_body_GP (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps c32Data.toB 380 lam) 0 ≃g gpNet 3 2 380) := by
  have h := iso_of_check (c32_closedFan lam hlam) (by norm_num) 0 _ _ _ c32_iso_check
  unfold gpNet
  rw [c32_tris, c32_nbrs]
  exact h

end DictoHeptahedraProof
