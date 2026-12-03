module

public import Mathlib
public import DictoHeptahedra.ZPhi
public import DictoHeptahedra.FaceData

@[expose] public section

/-!
# The Goldberg graphs GP(1,0), GP(1,1), GP(2,0), GP(2,2), built from coordinates

Independent of the heptahedra: GP(1,0) is the graph of the dodecahedron with vertices `(±1, ±1, ±1)`, `(0, ±1/φ, ±φ)` and
cyclic, edges the pairs at distance `2/φ`; GP(1,1) is the graph of the truncated icosahedron with vertices `(0, ±1, ±3φ)`,
`(±1, ±(2+φ), ±2φ)`, `(±φ, ±2, ±(2φ+1))` and cyclic, edges the pairs at distance 2. Faces are the vertex sets on which a given
outer normal is largest (checked to be faces: at least three vertices, every vertex in exactly three faces). GP(2,0) and
GP(2,2) are the chamfers (the Goldberg–Coxeter operation GC(2,0)) of these two: keep every vertex `v`; add a vertex for each
corner `(f, v)` of a face; join `v` to its three corners and join two corners of one face when their vertices are adjacent.
All computed exactly in `ℤ[φ]`.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

def sgnZ (b : Bool) (x : ZP) : ZP := if b then zpNeg x else x
def cycV (v : ZV) : List ZV := [v, (v.2.1, v.2.2, v.1), (v.2.2, v.1, v.2.1)]
def bools : List Bool := [false, true]

/-- `(0, ±a, ±b)` and its cyclic permutations. -/
def cyc0 (a b : ZP) : List ZV :=
  bools.flatMap fun s1 => bools.flatMap fun s2 => cycV ((0, 0), sgnZ s1 a, sgnZ s2 b)

/-- `(±1, ±1, ±1)`. -/
def cube1 : List ZV :=
  bools.flatMap fun s1 => bools.flatMap fun s2 => bools.map fun s3 => (sgnZ s1 (1, 0), sgnZ s2 (1, 0), sgnZ s3 (1, 0))

/-- `(±a, ±b, ±c)` and its cyclic permutations. -/
def cyc3 (a b c : ZP) : List ZV :=
  bools.flatMap fun s1 => bools.flatMap fun s2 => bools.flatMap fun s3 => cycV (sgnZ s1 a, sgnZ s2 b, sgnZ s3 c)

/-- A convex polyhedron with exact vertices, outer face normals and squared edge length. -/
structure Poly where
  verts : List ZV
  normals : List ZV
  e2 : ZP
  faces : List (List ℕ)

namespace Poly

def nv (P : Poly) : ℕ := P.verts.length
def nf (P : Poly) : ℕ := P.normals.length
def vert (P : Poly) (v : ℕ) : ZV := P.verts.getD v ((0, 0), (0, 0), (0, 0))
def normal (P : Poly) (f : ℕ) : ZV := P.normals.getD f ((0, 0), (0, 0), (0, 0))
def face (P : Poly) (f : ℕ) : List ℕ := P.faces.getD f []

/-- Squared distance. -/
def d2 (u v : ZV) : ZP := zvDot (zvSub u v) (zvSub u v)

/-- Two vertices are adjacent when at the edge distance. -/
def adj (P : Poly) (v w : ℕ) : Bool := decide (v ≠ w) && decide (d2 (P.vert v) (P.vert w) = P.e2)

/-- The largest value of `n · v` over the vertices. -/
def maxDot (P : Poly) (f : ℕ) : ZP :=
  P.verts.foldl (fun m v => if zpPos (zpSub (zvDot (P.normal f) v) m) then zvDot (P.normal f) v else m)
    (zvDot (P.normal f) (P.vert 0))

/-- The face of normal `f`, computed. -/
def faceC (P : Poly) (f : ℕ) : List ℕ :=
  (List.range P.nv).filter fun v => decide (zvDot (P.normal f) (P.vert v) = P.maxDot f)

/-- The faces table is the computed faces, each face has at least three vertices, every vertex lies in exactly three
faces. -/
def facesOk (P : Poly) : Bool :=
  decide (P.faces.length = P.nf) &&
  (List.range P.nf).all (fun f => decide (P.face f = P.faceC f) && decide (3 ≤ (P.face f).length)) &&
  (List.range P.nv).all (fun v => decide (((List.range P.nf).filter fun f => decide (v ∈ P.face f)).length = 3))

/-- Neighbours in the graph of the polyhedron. -/
def nbrs (P : Poly) (v : ℕ) : List ℕ := (List.range P.nv).filter (P.adj v)

/-- The corners `(f, v)` of the faces, in order. -/
def corners (P : Poly) : List (ℕ × ℕ) := (List.range P.nf).flatMap fun f => (P.face f).map fun v => (f, v)

/-- The vertex of the chamfer at corner `(f, v)`. -/
def cidx (P : Poly) (f v : ℕ) : ℕ := P.nv + P.corners.idxOf (f, v)

/-- Neighbours in the chamfer: an old vertex has its three corners; a corner `(f, v)` has `v` and the corners `(f, w)` of
the same face with `w` adjacent to `v`. -/
def chNbrs (P : Poly) (a : ℕ) : List ℕ :=
  if a < P.nv then
    ((List.range P.nf).filter fun f => decide (a ∈ P.face f)).map fun f => P.cidx f a
  else
    (P.corners.getD (a - P.nv) (0, 0)).2 ::
      ((P.face (P.corners.getD (a - P.nv) (0, 0)).1).filter fun w => P.adj (P.corners.getD (a - P.nv) (0, 0)).2 w).map
        fun w => P.cidx (P.corners.getD (a - P.nv) (0, 0)).1 w

/-- The number of vertices of the chamfer. -/
def nch (P : Poly) : ℕ := P.nv + P.corners.length

end Poly

/-- A graph on `Fin M` from neighbour lists (symmetrised). -/
def listGraph (M : ℕ) (nb : ℕ → List ℕ) : SimpleGraph (Fin M) :=
  SimpleGraph.fromRel fun a b => (b : ℕ) ∈ nb a

/-- The dodecahedron: vertices `(±1, ±1, ±1)`, `(0, ±1/φ, ±φ)` and cyclic; faces by the normals `(0, ±φ, ±1)` and cyclic. -/
def dodPoly : Poly := ⟨cube1 ++ cyc0 (-1, 1) (0, 1), cyc0 (0, 1) (1, 0), (8, -4), dodFaces⟩

/-- The truncated icosahedron: vertices `(0, ±1, ±3φ)`, `(±1, ±(2+φ), ±2φ)`, `(±φ, ±2, ±(2φ+1))` and cyclic; pentagon normals
`(0, ±1, ±φ)`, hexagon normals `(±1, ±1, ±1)` and `(0, ±φ, ±1/φ)`, cyclic. -/
def tiPoly : Poly :=
  ⟨cyc0 (1, 0) (0, 3) ++ cyc3 (1, 0) (2, 1) (0, 2) ++ cyc3 (0, 1) (2, 0) (1, 2),
    cyc0 (1, 0) (0, 1) ++ cube1 ++ cyc0 (0, 1) (-1, 1), (4, 0), tiFaces⟩

end DictoHeptahedraProof
