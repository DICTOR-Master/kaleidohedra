module

public import Mathlib
public import DictoHeptahedra.IsoDefs
public import DictoHeptahedra.IsoData

@[expose] public section

/-!
# Skins 0 and 1 of the two builds are the Goldberg cages C20, C80, C60, C240

The Goldberg graphs are built from coordinates (`GPGraphs.lean`); the faces tables are checked against their definition by
the kernel (`dodPoly_ok`, `tiPoly_ok`); each isomorphism certificate (a permutation found by search) is checked by the kernel
(`isoOk`), and `iso_of_check` turns it into an isomorphism of graphs. With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- The dodecahedron: vertices `(±1, ±1, ±1)`, `(0, ±1/φ, ±φ)` and cyclic; faces by the normals `(0, ±φ, ±1)` and cyclic. -/
def dodPoly : Poly := ⟨cube1 ++ cyc0 (-1, 1) (0, 1), cyc0 (0, 1) (1, 0), (8, -4), dodFaces⟩

/-- The truncated icosahedron: vertices `(0, ±1, ±3φ)`, `(±1, ±(2+φ), ±2φ)`, `(±φ, ±2, ±(2φ+1))` and cyclic; pentagon normals
`(0, ±1, ±φ)`, hexagon normals `(±1, ±1, ±1)` and `(0, ±φ, ±1/φ)`, cyclic. -/
def tiPoly : Poly :=
  ⟨cyc0 (1, 0) (0, 3) ++ cyc3 (1, 0) (2, 1) (0, 2) ++ cyc3 (0, 1) (2, 0) (1, 2),
    cyc0 (1, 0) (0, 1) ++ cube1 ++ cyc0 (0, 1) (-1, 1), (4, 0), tiFaces⟩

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
  iso_of_check (ico_closedFan lam hlam) (by norm_num) 0 (by norm_num) _ _ _ isoI0_check

/-- **Icosahedron build, skin 1: C80 = GP(2,0).** -/
theorem ico_skin1_C80 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps icoData 20 lam) 1 ≃g gpC80) :=
  iso_of_check (ico_closedFan lam hlam) (by norm_num) 1 (by norm_num) _ _ _ isoI1_check

/-- **Dodecahedron build, skin 0 (the body): C60 = GP(1,1).** -/
theorem dod_skin0_C60 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps dodData 60 lam) 0 ≃g gpC60) :=
  iso_of_check (dod_closedFan lam hlam) (by norm_num) 0 (by norm_num) _ _ _ isoD0_check

/-- **Dodecahedron build, skin 1: C240 = GP(2,2).** -/
theorem dod_skin1_C240 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps dodData 60 lam) 1 ≃g gpC240) :=
  iso_of_check (dod_closedFan lam hlam) (by norm_num) 1 (by norm_num) _ _ _ isoD1_check

end DictoHeptahedraProof
