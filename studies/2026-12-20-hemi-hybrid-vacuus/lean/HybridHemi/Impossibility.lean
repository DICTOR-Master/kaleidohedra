import HybridHemi.Data
import HybridHemi.Antiprism

/-!
# (B) Impossibility: no other convex uniform hull gives such a member

The argument:
* (i) `alternation_forces_even` (in `HybridHemi.Basic`, proved in general): if every edge borders one
  dug and one kept face, then around every vertex the faces alternate, so every vertex degree is even.
* (ii) Among the convex uniform polyhedra the even-degree ones are the octahedron, cuboctahedron,
  icosidodecahedron, rhombicuboctahedron (3.4.4.4), rhombicosidodecahedron (3.4.5.4) and the
  antiprisms (3.3.3.n); all others have vertex degree 3 or 5. The list of vertex configurations is
  classical and is **cited** (Coxeter, Longuet-Higgins and Miller 1954); the classification of the
  convex uniform polyhedra is not formalised. What is proved here is only the arithmetic on the cited
  table (`uniformTable_even`, `uniformTable_odd`, `prism_degree`, `antiprism_degree`).
* (iii) The rhombicuboctahedron and the rhombicosidodecahedron are 2-colourable as maps (proved:
  `rco_alternates`, `rid_alternates`, with the colour classes counted in `rco_classes`,
  `rid_classes`), but both fail (b) (`rco_not_planes`, `rid_not_planes`), exactly, with their
  classical coordinates.
* (iv) Every `n`-antiprism with `n ≥ 4` fails (b): `antiprism_no_equator` (general `n`).

Control: the truncated octahedron (not even-degree) fails (b) too (`toct_not_planes`), and the
witness test is refuted on the octahedron (in the separate control files, which must not compile).
-/

namespace HybridHemi
open Hull

/-! ## (ii) The cited table of vertex configurations -/

/-- Vertex configurations of the five Platonic and thirteen Archimedean solids (classical; cited). -/
def uniformTable : List (String × List ℕ) :=
  [("tetrahedron", [3, 3, 3]), ("octahedron", [3, 3, 3, 3]), ("cube", [4, 4, 4]),
   ("icosahedron", [3, 3, 3, 3, 3]), ("dodecahedron", [5, 5, 5]),
   ("truncated tetrahedron", [3, 6, 6]), ("cuboctahedron", [3, 4, 3, 4]),
   ("truncated cube", [3, 8, 8]), ("truncated octahedron", [4, 6, 6]),
   ("rhombicuboctahedron", [3, 4, 4, 4]), ("truncated cuboctahedron", [4, 6, 8]),
   ("snub cube", [3, 3, 3, 3, 4]), ("icosidodecahedron", [3, 5, 3, 5]),
   ("truncated dodecahedron", [3, 10, 10]), ("truncated icosahedron", [5, 6, 6]),
   ("rhombicosidodecahedron", [3, 4, 5, 4]), ("truncated icosidodecahedron", [4, 6, 10]),
   ("snub dodecahedron", [3, 3, 3, 3, 5])]

/-- Prism `4.4.n` and antiprism `3.3.3.n` (classical; cited). -/
def prismConfig (n : ℕ) : List ℕ := [4, 4, n]
def antiprismConfig (n : ℕ) : List ℕ := [3, 3, 3, n]

/-- In the table, the solids of even vertex degree are exactly these five. -/
theorem uniformTable_even :
    (uniformTable.filter (fun p => p.2.length % 2 == 0)).map Prod.fst =
      ["octahedron", "cuboctahedron", "rhombicuboctahedron", "icosidodecahedron",
       "rhombicosidodecahedron"] := by decide +kernel

/-- All other solids of the table have vertex degree 3 or 5. -/
theorem uniformTable_odd :
    ∀ p ∈ uniformTable, p.2.length % 2 = 1 → p.2.length = 3 ∨ p.2.length = 5 := by decide +kernel

theorem prism_degree (n : ℕ) : (prismConfig n).length = 3 := rfl
theorem antiprism_degree (n : ℕ) : (antiprismConfig n).length = 4 := rfl

/-! ## (iii) Rhombicuboctahedron and rhombicosidodecahedron -/

theorem rco_faces : rco.FacesValid := by decide +kernel
/-- The rhombicuboctahedron is 2-colourable as a map: classes `D` and `K`. -/
theorem rco_alternates : rco.Alternates := by decide +kernel
/-- The colouring: `D` = the 8 triangles and the 6 squares on the coordinate axes, `K` = the other
12 squares. -/
theorem rco_classes :
    (rco.D.filter (·.length = 3)).length = 8 ∧ (rco.D.filter (·.length = 4)).length = 6 ∧
    rco.D.length = 14 ∧ (∀ f ∈ rco.K, f.length = 4) ∧ rco.K.length = 12 ∧
    (∀ f ∈ rco.D, f.length = 4 →
      ((rco.vsum f).x = 0 ∧ (rco.vsum f).y = 0) ∨ ((rco.vsum f).y = 0 ∧ (rco.vsum f).z = 0) ∨
      ((rco.vsum f).x = 0 ∧ (rco.vsum f).z = 0)) := by decide +kernel
theorem rco_witness : rco.Witness 7 15 := by decide +kernel
/-- (iii) The rhombicuboctahedron fails (b). -/
theorem rco_not_planes : ¬ rco.CentralPlanesArePolygons := rco.not_planes_of_witness 7 15 rco_witness

theorem rid_faces : rid.FacesValid := by decide +kernel
/-- The rhombicosidodecahedron is 2-colourable as a map: classes `D` and `K`. -/
theorem rid_alternates : rid.Alternates := by decide +kernel
/-- The colouring: `D` = the 20 triangles and 12 pentagons, `K` = the 30 squares. -/
theorem rid_classes :
    (rid.D.filter (·.length = 3)).length = 20 ∧ (rid.D.filter (·.length = 5)).length = 12 ∧
    rid.D.length = 32 ∧ (∀ f ∈ rid.K, f.length = 4) ∧ rid.K.length = 30 := by decide +kernel
theorem rid_witness : rid.Witness 20 22 := by decide +kernel
/-- (iii) The rhombicosidodecahedron fails (b). -/
theorem rid_not_planes : ¬ rid.CentralPlanesArePolygons := rid.not_planes_of_witness 20 22 rid_witness

/-! ## Control: the truncated octahedron -/

theorem toct_faces : toct.FacesValid := by decide +kernel
theorem toct_witness : toct.Witness 4 13 := by decide +kernel
/-- Control: the truncated octahedron fails (b). -/
theorem toct_not_planes : ¬ toct.CentralPlanesArePolygons :=
  toct.not_planes_of_witness 4 13 toct_witness

end HybridHemi
