module

public import Mathlib
public import DictoHeptahedra.IsoDefs
public import DictoHeptahedra.IsoData
public import DictoHeptahedra.GCOps

@[expose] public section

/-!
# Skins 0 to 3 of the two builds are the Goldberg cages C20, C80, C180, C320 and C60, C240, C540, C960

The Goldberg graphs are built from coordinates (`GPGraphs.lean`); the faces tables are checked against their definition by
the kernel (`dodPoly_ok`, `tiPoly_ok`); each isomorphism certificate (a permutation found by search) is checked by the kernel
(`isoOk`), and `iso_of_check` turns it into an isomorphism of graphs. With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

theorem dodPoly_ok : dodPoly.facesOk = true ∧ dodPoly.nv = 20 ∧ dodPoly.nf = 12 ∧ dodPoly.nch = 80 := by
  decide +kernel

theorem tiPoly_ok : tiPoly.facesOk = true ∧ tiPoly.nv = 60 ∧ tiPoly.nf = 32 ∧ tiPoly.nch = 240 := by
  decide +kernel

/-- GP(1,0) = C20, the graph of the dodecahedron. -/
def gpC20 : SimpleGraph (Fin 20) := listGraph 20 dodPoly.nbrs

/-- GP(2,0) = C80, the chamfered dodecahedron. -/
def gpC80 : SimpleGraph (Fin 80) := listGraph 80 dodPoly.chNbrs

/-- GP(1,1) = C60, the graph of the truncated icosahedron. -/
def gpC60 : SimpleGraph (Fin 60) := listGraph 60 tiPoly.nbrs

/-- GP(2,2) = C240, the chamfered truncated icosahedron. -/
def gpC240 : SimpleGraph (Fin 240) := listGraph 240 tiPoly.chNbrs

theorem isoI0_check : isoOk icoData 20 0 (by norm_num) (20 * (0 + 1) ^ 2) dodPoly.nbrs piI0 piInvI0 = true := by
  decide +kernel

theorem isoI1_check : isoOk icoData 20 1 (by norm_num) (20 * (1 + 1) ^ 2) dodPoly.chNbrs piI1 piInvI1 = true := by
  decide +kernel

theorem isoD0_check : isoOk dodData 60 0 (by norm_num) (60 * (0 + 1) ^ 2) tiPoly.nbrs piD0 piInvD0 = true := by
  decide +kernel

theorem isoD1_check : isoOk dodData 60 1 (by norm_num) (60 * (1 + 1) ^ 2) tiPoly.chNbrs piD1 piInvD1 = true := by
  decide +kernel

/-- **Icosahedron build, skin 0 (the body): its bond network is C20 = GP(1,0).** -/
theorem ico_skin0_C20 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps icoData 20 lam) 0 ≃g gpC20) :=
  iso_of_check (ico_closedFan lam hlam) (by norm_num) 0 _ _ _ isoI0_check

/-- **Icosahedron build, skin 1: C80 = GP(2,0).** -/
theorem ico_skin1_C80 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps icoData 20 lam) 1 ≃g gpC80) :=
  iso_of_check (ico_closedFan lam hlam) (by norm_num) 1 _ _ _ isoI1_check

/-- **Dodecahedron build, skin 0 (the body): C60 = GP(1,1).** -/
theorem dod_skin0_C60 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps dodData 60 lam) 0 ≃g gpC60) :=
  iso_of_check (dod_closedFan lam hlam) (by norm_num) 0 _ _ _ isoD0_check

/-- **Dodecahedron build, skin 1: C240 = GP(2,2).** -/
theorem dod_skin1_C240 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps dodData 60 lam) 1 ≃g gpC240) :=
  iso_of_check (dod_closedFan lam hlam) (by norm_num) 1 _ _ _ isoD1_check

/-! ## Skins 2 and 3: C180, C540 (leapfrog), C320, C960 (chamfer) -/

set_option maxRecDepth 100000

theorem pg20_eq : dodPG = pgT20 := by decide +kernel
theorem pg60_eq : tiPG = pgT60 := by decide +kernel
theorem pg80_eq : PG.chamfer pgT20 = pgT80 := by decide +kernel
theorem pg320_eq : PG.chamfer pgT80 = pgT320 := by decide +kernel
theorem pg240_eq : PG.chamfer pgT60 = pgT240 := by decide +kernel
theorem pg960_eq : PG.chamfer pgT240 = pgT960 := by decide +kernel
theorem pg180_eq : PG.leapfrog pgT60 = pgT180 := by decide +kernel
theorem pg540_eq : PG.leapfrog pgT180 = pgT540 := by decide +kernel

theorem isoI2_check : isoOk icoData 20 2 (by norm_num) (20 * (2 + 1) ^ 2) pgT180.nbrs piI2 piInvI2 = true := by
  decide +kernel

theorem isoI3_check : isoOk icoData 20 3 (by norm_num) (20 * (3 + 1) ^ 2) pgT320.nbrs piI3 piInvI3 = true := by
  decide +kernel

theorem isoD2_check : isoOk dodData 60 2 (by norm_num) (60 * (2 + 1) ^ 2) pgT540.nbrs piD2 piInvD2 = true := by
  decide +kernel

theorem isoD3_check : isoOk dodData 60 3 (by norm_num) (60 * (3 + 1) ^ 2) pgT960.nbrs piD3 piInvD3 = true := by
  decide +kernel

/-- **Icosahedron build, skin 2: C180 = GP(3,0).** -/
theorem ico_skin2_C180 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps icoData 20 lam) 2 ≃g gpC180) := by
  have h := iso_of_check (ico_closedFan lam hlam) (by norm_num) 2 _ _ _ isoI2_check
  have e : PG.leapfrog tiPG = pgT180 := by rw [pg60_eq, pg180_eq]
  unfold gpC180
  rw [e]
  exact h

/-- **Icosahedron build, skin 3: C320 = GP(4,0).** -/
theorem ico_skin3_C320 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps icoData 20 lam) 3 ≃g gpC320) := by
  have h := iso_of_check (ico_closedFan lam hlam) (by norm_num) 3 _ _ _ isoI3_check
  have e : PG.chamfer (PG.chamfer dodPG) = pgT320 := by rw [pg20_eq, pg80_eq, pg320_eq]
  unfold gpC320
  rw [e]
  exact h

/-- **Dodecahedron build, skin 2: C540 = GP(3,3).** -/
theorem dod_skin2_C540 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps dodData 60 lam) 2 ≃g gpC540) := by
  have h := iso_of_check (dod_closedFan lam hlam) (by norm_num) 2 _ _ _ isoD2_check
  have e : PG.leapfrog (PG.leapfrog tiPG) = pgT540 := by rw [pg60_eq, pg180_eq, pg540_eq]
  unfold gpC540
  rw [e]
  exact h

/-- **Dodecahedron build, skin 3: C960 = GP(4,4).** -/
theorem dod_skin3_C960 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps dodData 60 lam) 3 ≃g gpC960) := by
  have h := iso_of_check (dod_closedFan lam hlam) (by norm_num) 3 _ _ _ isoD3_check
  have e : PG.chamfer (PG.chamfer tiPG) = pgT960 := by rw [pg60_eq, pg240_eq, pg960_eq]
  unfold gpC960
  rw [e]
  exact h

end DictoHeptahedraProof
