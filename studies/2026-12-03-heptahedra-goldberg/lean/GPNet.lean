module

public import Mathlib
public import DictoHeptahedra.Builds
public import DictoHeptahedra.GPGraphs

@[expose] public section

/-!
# GP(h, k) from the triangular-lattice net on the icosahedron

Goldberg's and Coxeter's construction, computed exactly: on every face `(A, B, C)` of the icosahedron (oriented outward)
lay the triangular lattice `a + b τ` (`τ` the turn by 60°) with `A` at `0`, `B` at `z = h + k τ` and `C` at `τ z`. A lattice
point `q` has barycentric coordinates `(U, S, R) / T`, `T = h² + hk + k²`, with `S = a(h+k) + bk`, `R = bh - ak`; its point on
the icosahedron is `U A + S B + R C` (scaled by `T`), and a point just outside the face is placed on the neighbouring face by
unfolding across the edge (`netPt`). The geodesic triangles are the lattice unit triangles whose centre lies in a face
(`netTris`, duplicates removed); GP(h, k) is their dual graph: two triangles are joined when they share two points
(`nbrsOf`). No Goldberg–Coxeter theorem is used.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

def zc (n : ℤ) : ZP := (n, 0)

def lin3 (a b c : ℤ) (A B C : ZV) : ZV := zvAdd (zvAdd (zvSmul (zc a) A) (zvSmul (zc b) B)) (zvSmul (zc c) C)

/-- Face `f` of the icosahedron, oriented outward. -/
def icoFace (f : ℕ) : ZV × ZV × ZV :=
  if zpPos (zvDet (icoData.dir (icoData.triN f 0)) (icoData.dir (icoData.triN f 1)) (icoData.dir (icoData.triN f 2)))
  then (icoData.dir (icoData.triN f 0), icoData.dir (icoData.triN f 1), icoData.dir (icoData.triN f 2))
  else (icoData.dir (icoData.triN f 0), icoData.dir (icoData.triN f 2), icoData.dir (icoData.triN f 1))

/-- The third corner of the face through `a` and `c` that does not contain `b`. -/
def icoOther (a c b : ZV) : ZV :=
  ((List.range 20).filterMap fun f =>
    if a ∈ [(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2] ∧ c ∈ [(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2] ∧
        b ∉ [(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2] then
      ([(icoFace f).1, (icoFace f).2.1, (icoFace f).2.2].filter fun x => decide (x ≠ a) && decide (x ≠ c)).head?
    else none).headD zv0

/-- The point of lattice point `a + b τ` of face `F` (scaled by `T`), unfolding across one edge if needed. -/
def netPt (h k : ℤ) (F : ZV × ZV × ZV) (a b : ℤ) : Option ZV :=
  if 0 ≤ a * (h + k) + b * k ∧ 0 ≤ b * h - a * k ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k) then
    some (lin3 (h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k)) (a * (h + k) + b * k) (b * h - a * k)
      F.1 F.2.1 F.2.2)
  else if a * (h + k) + b * k < 0 ∧ 0 ≤ (b * h - a * k) + (a * (h + k) + b * k) ∧
      0 ≤ h * h + h * k + k * k - (b * h - a * k) then
    some (lin3 (h * h + h * k + k * k - (b * h - a * k)) ((b * h - a * k) + (a * (h + k) + b * k))
      (-(a * (h + k) + b * k)) F.1 F.2.2 (icoOther F.1 F.2.2 F.2.1))
  else if b * h - a * k < 0 ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) ∧
      0 ≤ (a * (h + k) + b * k) + (b * h - a * k) then
    some (lin3 (h * h + h * k + k * k - (a * (h + k) + b * k)) ((a * (h + k) + b * k) + (b * h - a * k))
      (-(b * h - a * k)) F.1 F.2.1 (icoOther F.1 F.2.1 F.2.2))
  else if h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k) < 0 ∧
      0 ≤ h * h + h * k + k * k - (b * h - a * k) ∧ 0 ≤ h * h + h * k + k * k - (a * (h + k) + b * k) then
    some (lin3 (h * h + h * k + k * k - (b * h - a * k)) (h * h + h * k + k * k - (a * (h + k) + b * k))
      (-(h * h + h * k + k * k - (a * (h + k) + b * k) - (b * h - a * k))) F.2.1 F.2.2 (icoOther F.2.1 F.2.2 F.1))
  else none

/-- Is the point with three times the lattice coordinates `(x, y)` in the face (closed)? -/
def inFace3 (h k x y : ℤ) : Bool :=
  decide (0 ≤ x * (h + k) + y * k) && decide (0 ≤ y * h - x * k) &&
    decide ((x * (h + k) + y * k) + (y * h - x * k) ≤ 3 * (h * h + h * k + k * k))

/-- The lattice range around a face. -/
def netRange (h k : ℤ) : List ℤ := (List.range (2 * (h + k).toNat + 5)).map fun i => (i : ℤ) - ((h + k).toNat + 2)

/-- The lattice unit triangles of face `f` whose centre lies in the face, as point lists. -/
def faceTris (h k : ℤ) (f : ℕ) : List (List ZV) :=
  (netRange h k).flatMap fun a => (netRange h k).flatMap fun b =>
    (if inFace3 h k (3 * a + 1) (3 * b + 1) then
      ([netPt h k (icoFace f) a b, netPt h k (icoFace f) (a + 1) b, netPt h k (icoFace f) a (b + 1)].mapM id).toList
     else []) ++
    (if inFace3 h k (3 * a + 2) (3 * b + 2) then
      ([netPt h k (icoFace f) (a + 1) b, netPt h k (icoFace f) a (b + 1),
        netPt h k (icoFace f) (a + 1) (b + 1)].mapM id).toList
     else [])

/-- Same triangle (same points). -/
def sameTri (x y : List ZV) : Bool := x.all (· ∈ y) && y.all (· ∈ x)

/-- The geodesic triangles of class `(h, k)`, duplicates removed. -/
def netTris (h k : ℤ) : List (List ZV) :=
  ((List.range 20).flatMap (faceTris h k)).foldl (fun acc t => if acc.any (sameTri t) then acc else acc ++ [t]) []

/-- The dual graph of a list of triangles: neighbours share exactly two points. -/
def nbrsOf (L : List (List ZV)) : List (List ℕ) :=
  (List.range L.length).map fun i => (List.range L.length).filter fun j =>
    decide (i ≠ j) && decide (((L.getD i []).filter (· ∈ L.getD j [])).length = 2)

/-- **GP(h, k)**: the dual graph of the class-`(h, k)` geodesic triangulation of the icosahedron, on `n` vertices. -/
def gpNet (h k : ℤ) (n : ℕ) : SimpleGraph (Fin n) := listGraph n fun a => (nbrsOf (netTris h k)).getD a []

/-- An integer stored as a natural number with offset 1000. -/
def offZ (n : ℕ) : ℤ := (n : ℤ) - 1000

/-- Triangles from a flat list (18 numbers per triangle: three points, three coordinates `a + b φ`, each `+ 1000`). -/
def decodeTris : List ℕ → List (List ZV)
  | a1 :: b1 :: a2 :: b2 :: a3 :: b3 :: c1 :: d1 :: c2 :: d2 :: c3 :: d3 :: e1 :: f1 :: e2 :: f2 :: e3 :: f3 :: rest =>
    [((offZ a1, offZ b1), (offZ a2, offZ b2), (offZ a3, offZ b3)), ((offZ c1, offZ d1), (offZ c2, offZ d2), (offZ c3, offZ d3)),
      ((offZ e1, offZ f1), (offZ e2, offZ f2), (offZ e3, offZ f3))] :: decodeTris rest
  | _ => []

end DictoHeptahedraProof
