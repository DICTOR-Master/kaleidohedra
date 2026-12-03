module

public import Mathlib
public import DictoHeptahedra.IsoDefs
public import DictoHeptahedra.OcData
public import DictoHeptahedra.OcIsoData

@[expose] public section

/-!
# The octahedron and cube builds (M4): closed fans, networks, and the two swap graphs

The octahedron build (8 cones over the faces of the octahedron, corners `±e_i`) and the cube build (24 cones over the
triangles (face centre, edge) of the tetrakis hexahedron) are closed fans, by the same kernel-checked certificates as the
icosahedron and dodecahedron builds. The swap (Figure 10 of #126): the bond network of the octahedron build's body is the
graph of the cube (Q3), and the bond network of the cube build's body is the graph of the truncated octahedron (the
octahedron build's body, `OctBody.lean`; the permutohedron of order 4). Both graphs are built from coordinates.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

def octData : BData := ⟨octDirs, octTri, octPart, octSg, octSg', octW, octS⟩
def cubData : BData := ⟨cubDirs, cubTri, cubPart, cubSg, cubSg', cubW, cubS⟩

theorem oct_check : checkBuild octData 8 = true := by decide +kernel
theorem cub_check : checkBuild cubData 24 = true := by decide +kernel

/-- The octahedron surface: 6 directions `±e_i`; 8 different triangles of mutually adjacent corners (distance `√2`). -/
def octSurfOk : Bool :=
  decide (octData.dirs.length = 6) && decide (octData.tri.length = 8) &&
  (List.range 8).all (fun t => (List.range 3).all fun i => (List.range 3).all fun j =>
    decide (octData.triN t i < 6) && (decide (i = j) || decide (zvD2 (octData.dir (octData.triN t i))
      (octData.dir (octData.triN t j)) = (2, 0)))) &&
  (List.range 8).all (fun t => (List.range 8).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (octData.triN t i = octData.triN t' j)))

/-- The tetrakis hexahedron surface: labels 0 to 7 the cube's vertices `(±1, ±1, ±1)`, 8 to 13 its face centres; 24 different
triangles `(c, a, b)` with `a, b` adjacent cube vertices on the face of `c`. -/
def cubSurfOk : Bool :=
  decide (cubData.dirs.length = 14) && decide (cubData.tri.length = 24) &&
  (List.range 24).all (fun t =>
    decide (8 ≤ cubData.triN t 0) && decide (cubData.triN t 0 < 14) && decide (cubData.triN t 1 < 8) &&
    decide (cubData.triN t 2 < 8) &&
    decide (zvD2 (cubData.dir (cubData.triN t 1)) (cubData.dir (cubData.triN t 2)) = (4, 0)) &&
    decide (zvDot (cubData.dir (cubData.triN t 0)) (cubData.dir (cubData.triN t 1)) =
      zvDot (cubData.dir (cubData.triN t 0)) (cubData.dir (cubData.triN t 2))) &&
    (List.range 8).all fun v => zpNonneg (zpSub (zvDot (cubData.dir (cubData.triN t 0)) (cubData.dir (cubData.triN t 1)))
      (zvDot (cubData.dir (cubData.triN t 0)) (cubData.dir v)))) &&
  (List.range 24).all (fun t => (List.range 24).all fun t' => decide (t = t') ||
    !((List.range 3).all fun i => (List.range 3).any fun j => decide (cubData.triN t i = cubData.triN t' j)))

theorem oct_surface : octSurfOk = true := by decide +kernel
theorem cub_surface : cubSurfOk = true := by decide +kernel

theorem oct_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps octData 8 lam) (bPart octData 8) (bSg octData 8) (bSg' octData 8) :=
  closedFan_of_check octData 8 oct_check lam hlam

theorem cub_closedFan (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    ClosedFan (bSteps cubData 24 lam) (bPart cubData 24) (bSg cubData 24) (bSg' cubData 24) :=
  closedFan_of_check cubData 24 cub_check lam hlam

/-- Octahedron build, skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided octahedron. -/
theorem oct_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 8 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps octData 8 lam) P Q ↔
      lineContact (rSect (bSteps octData 8 lam) P) (rSect (bSteps octData 8 lam) Q) :=
  global_network (oct_closedFan lam hlam) d hP hQ hPQ

/-- Cube build, skin `d`: bonds are the side contacts of the `(d + 1)²`-subdivided tetrakis hexahedron. -/
theorem cub_network (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 24 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    rPentContact (bSteps cubData 24 lam) P Q ↔
      lineContact (rSect (bSteps cubData 24 lam) P) (rSect (bSteps cubData 24 lam) Q) :=
  global_network (cub_closedFan lam hlam) d hP hQ hPQ

open Classical in
/-- Octahedron build: `8 (d + 1)²` members, three bonds each, `12 (d + 1)²` bonds. -/
theorem oct_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 8) d).card = 8 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps octData 8 lam) d).degree P = 3) ∧
      (bondGraph (bSteps octData 8 lam) d).edgeFinset.card = 12 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (oct_closedFan lam hlam) d, ?_⟩
  have := bond_count (oct_closedFan lam hlam) d
  omega

open Classical in
/-- Cube build: `24 (d + 1)²` members (for skins 1, 2: 96, 216), three bonds each, `36 (d + 1)²` bonds. -/
theorem cub_bonds (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) :
    (skinMembers (N := 24) d).card = 24 * (d + 1) ^ 2 ∧ (∀ P, (bondGraph (bSteps cubData 24 lam) d).degree P = 3) ∧
      (bondGraph (bSteps cubData 24 lam) d).edgeFinset.card = 36 * (d + 1) ^ 2 := by
  refine ⟨card_skinMembers d, bond_degree (cub_closedFan lam hlam) d, ?_⟩
  have := bond_count (cub_closedFan lam hlam) d
  omega

/-- The cube `(±1, ±1, ±1)`, edges at distance 2. -/
def cubePoly : Poly := ⟨cube1, [], (4, 0), []⟩

/-- The truncated octahedron, vertices the permutations of `(0, ±1, ±2)`, edges at distance `√2`. -/
def truncOctPoly : Poly := ⟨cyc0 (1, 0) (2, 0) ++ cyc0 (2, 0) (1, 0), [], (2, 0), []⟩

/-- The graph of the cube, Q3. -/
def gpQ3 : SimpleGraph (Fin 8) := listGraph 8 cubePoly.nbrs

/-- The graph of the truncated octahedron (the permutohedron of order 4). -/
def gpTruncOct : SimpleGraph (Fin 24) := listGraph 24 truncOctPoly.nbrs

theorem isoO0_check : isoOk octData 8 0 (by norm_num) (8 * (0 + 1) ^ 2) cubePoly.nbrs piO0 piInvO0 = true := by
  decide +kernel

theorem isoC0_check : isoOk cubData 24 0 (by norm_num) (24 * (0 + 1) ^ 2) truncOctPoly.nbrs piC0 piInvC0 = true := by
  decide +kernel

/-- **Swap 1: the octahedron build's body has the bond network of the cube.** -/
theorem oct_skin0_Q3 (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps octData 8 lam) 0 ≃g gpQ3) :=
  iso_of_check (oct_closedFan lam hlam) (by norm_num) 0 _ _ _ isoO0_check

/-- **Swap 2: the cube build's body has the bond network of the truncated octahedron** (the octahedron build's body). -/
theorem cub_skin0_truncOct (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) :
    Nonempty (bondGraph (bSteps cubData 24 lam) 0 ≃g gpTruncOct) :=
  iso_of_check (cub_closedFan lam hlam) (by norm_num) 0 _ _ _ isoC0_check

end DictoHeptahedraProof
