module

public import Mathlib
public import DictoHeptahedra.GPGraphs

@[expose] public section

/-!
# Chamfer and leapfrog on plane cubic graphs with faces

A plane graph is given by its number of vertices, neighbour lists and faces (vertex sets). Two operations:

* `chamfer` (the Goldberg–Coxeter operation GC(2,0)): keep every vertex; add a vertex for every corner `(f, v)`; join `v` to its
  corners and two corners of one face whose vertices are adjacent. Faces: the shrunken faces and one hexagon per edge.
* `leapfrog` (the Goldberg–Coxeter operation GC(1,1), the truncation of the dual): one vertex per pair `(f, e)` of a face
  and one of its edges; join `(f, e)` to `(f, e')` for the two edges `e'` of `f` meeting `e`, and to `(g, e)` for the other face
  `g` on `e`. Faces: one per old face and one hexagon per old vertex.

From the dodecahedron (GP(1,0)) and the truncated icosahedron (GP(1,1)), built from coordinates in `Iso.lean`:
C180 = leapfrog(C60) = GP(3,0), C540 = leapfrog(C180) = GP(3,3), C320 = chamfer(C80) = GP(4,0), C960 = chamfer(C240) = GP(4,4).
That the operations are GC(2,0), GC(1,1) and multiply the classes as Eisenstein integers is the Goldberg–Coxeter
construction (cited, not formalised).

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- A plane graph: vertices `0, …, n - 1`, neighbour lists, faces as vertex lists. -/
structure PG where
  n : ℕ
  nb : List (List ℕ)
  faces : List (List ℕ)
deriving DecidableEq

namespace PG

def nbrs (G : PG) (v : ℕ) : List ℕ := G.nb.getD v []
def face (G : PG) (f : ℕ) : List ℕ := G.faces.getD f []
def nf (G : PG) : ℕ := G.faces.length

/-- The edges `(a, b)`, `a < b`, of face `f`. -/
def fedges (G : PG) (f : ℕ) : List (ℕ × ℕ) :=
  (G.face f).flatMap fun a => ((G.face f).filter fun b => decide (a < b) && decide (b ∈ G.nbrs a)).map fun b => (a, b)

/-- Corners before face `f`. -/
def foff (G : PG) (f : ℕ) : ℕ := ((List.range f).map fun g => (G.face g).length).sum

/-- Face edges before face `f`. -/
def eoff (G : PG) (f : ℕ) : ℕ := ((List.range f).map fun g => (G.fedges g).length).sum

/-- The chamfer vertex of corner `(f, v)`. -/
def chC (G : PG) (f v : ℕ) : ℕ := G.n + G.foff f + (G.face f).idxOf v

/-- The chamfer (GC(2,0)). -/
def chamfer (G : PG) : PG where
  n := G.n + (G.faces.map List.length).sum
  nb := (List.range G.n).map (fun v => ((List.range G.nf).filter fun f => decide (v ∈ G.face f)).map fun f => G.chC f v) ++
    (List.range G.nf).flatMap fun f => (G.face f).map fun v =>
      v :: ((G.face f).filter fun w => decide (w ∈ G.nbrs v)).map fun w => G.chC f w
  faces := (List.range G.nf).map (fun f => (G.face f).map fun v => G.chC f v) ++
    (List.range G.n).flatMap fun u => ((G.nbrs u).filter fun v => decide (u < v)).map fun v =>
      [u, v] ++ ((List.range G.nf).filter fun f => decide (u ∈ G.face f) && decide (v ∈ G.face f)).flatMap
        fun f => [G.chC f u, G.chC f v]

/-- The leapfrog vertex of face `f` and its edge `e`. -/
def lfD (G : PG) (f : ℕ) (e : ℕ × ℕ) : ℕ := G.eoff f + (G.fedges f).idxOf e

/-- The leapfrog (GC(1,1)). -/
def leapfrog (G : PG) : PG where
  n := ((List.range G.nf).map fun f => (G.fedges f).length).sum
  nb := (List.range G.nf).flatMap fun f => (G.fedges f).map fun e =>
    (((G.fedges f).filter fun e' => decide (e' ≠ e) &&
        decide (e'.1 = e.1 ∨ e'.1 = e.2 ∨ e'.2 = e.1 ∨ e'.2 = e.2)).map fun e' => G.lfD f e') ++
      (((List.range G.nf).filter fun g => decide (g ≠ f) && decide (e.1 ∈ G.face g) && decide (e.2 ∈ G.face g)).map
        fun g => G.lfD g e)
  faces := (List.range G.nf).map (fun f => (G.fedges f).map (G.lfD f)) ++
    (List.range G.n).map fun v => (List.range G.nf).flatMap fun f =>
      ((G.fedges f).filter fun e => decide (e.1 = v ∨ e.2 = v)).map (G.lfD f)

end PG

/-- The dodecahedron as a plane graph (GP(1,0)). -/
def dodPG : PG := ⟨20, (List.range 20).map dodPoly.nbrs, dodFaces⟩

/-- The truncated icosahedron as a plane graph (GP(1,1)). -/
def tiPG : PG := ⟨60, (List.range 60).map tiPoly.nbrs, tiFaces⟩

/-- GP(3,0) = C180: the leapfrog of C60. -/
def gpC180 : SimpleGraph (Fin 180) := listGraph 180 (PG.leapfrog tiPG).nbrs

/-- GP(4,0) = C320: the chamfer of C80, the chamfer of C20. -/
def gpC320 : SimpleGraph (Fin 320) := listGraph 320 (PG.chamfer (PG.chamfer dodPG)).nbrs

/-- GP(3,3) = C540: the leapfrog of C180. -/
def gpC540 : SimpleGraph (Fin 540) := listGraph 540 (PG.leapfrog (PG.leapfrog tiPG)).nbrs

/-- GP(4,4) = C960: the chamfer of C240, the chamfer of C60. -/
def gpC960 : SimpleGraph (Fin 960) := listGraph 960 (PG.chamfer (PG.chamfer tiPG)).nbrs

end DictoHeptahedraProof
