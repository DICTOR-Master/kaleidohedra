module

public import Mathlib

@[expose] public section

/-!
# Keyed cells force the stackings: ice and the close-packed metals

Sources: DICTO, *A Key for the Close-Packed Stackings*, paper #133 (the counts of Theorem 2; Theorem 6, first sentence,
ideal ratio, proof steps (1)-(3)), DICTO DOI: 10.5281/zenodo.24973586; DICTO, *Four Cells Build Every Ice Stacking*,
paper #131, Version 1 (the four keyed oxygen cells and their key, Section 5), DICTO DOI: 10.5281/zenodo.24962889.
#133 states the rigidity as Theorem 6; for ice, #131 v1 left it open (Section 5) and it is proved here.

**Frame.** A point `x : E3` is the real point `(x₀, √3 x₁, √(2/3) x₂)`; the Euclidean inner product of real points is
`gR`, with Gram matrix `G = diag(1, 3, 2/3)`. Exact data are integer vectors `V3` in units of `1/24` (`V3.toE`). In
this frame the in-plane lattice is spanned by `(1, 0, 0)` and `(1/2, 1/2, 0)` (unit distance), the positions A, B, C
of a layer are offset by `(0, 0)`, `(1/2, 1/6)`, `(1, 1/3)`, and layer `k` lies at height `k` (spacing `√(2/3)`).

**Motions.** `Motion`: `x ↦ L x + T` with `Lᵀ G L = G`; these are exactly the isometries of Euclidean space (rotations,
reflections, translations) written in the frame. `RMotion`: an exact motion `x ↦ (N x + t) / q` with integer data.

**Keyed cells.** A `Cell` is a list of `Face`s; its set `Cell.set` is the set of points at least as close to the
atom (the origin) as to the neighbour `nu` of each face (bisector half-spaces). A face also lists its corners (cyclic
order), a class, marks on its corners and marks on its edges. The close-packed cells `rd` (rhombic dodecahedron, c)
and `trd` (trapezo-rhombic dodecahedron, h) carry the key of #133 (edge pair on the RD's in-plane rhombi, dot at the
pole of every between-layer rhombus, class 1, 2, 3 = RD in-plane, TRD in-plane, between layers). The four ice cells
`iceCC`, `iceHH`, `iceHC`, `iceCH` (the oxygen cells of an upper atom, named by its own layer's letter and the next
layer's) carry the key of #131 (bumps and sockets on the slanted hexagons; classes 1 nine-gon, 2 bare hexagon,
3 slanted hexagon, 4 triangle). `keyFits f g corr`: face `g` may lie on face `f`, corner `k` on corner `corr k`, when
the classes agree, every corner mark meets its partner, and marked edges lie on marked edges.

**Tilings.** `KeyedPacking τ M`: copies `M i '' (τ i).set` with pairwise disjoint interiors, every face of every copy a
face of another copy *corner for corner* (`M j '' g.cornerSet = M i '' f.cornerSet`; for convex polygons this is the
same as the two faces coinciding), and the key fitting wherever a face lies on a face. `KeyedTiling` adds that the
copies cover space; every theorem below needs only the packing.

**Placements.** `placementsBoth f g`: an algorithm listing exact motions that place face `g` on face `f`; `placements`
keeps those whose copy lies beyond the face, `admitted` those the key admits. The census theorems characterise the
list exactly: a motion carries the corners of `g` onto those of `f` if and only if it is a listed one. `tilted`: the
motion does not keep the layer planes parallel.

**Stackings.** `IsStacking a`: positions `a k : ZMod 3` of the layers, consecutive layers different; `letter a k` is h
(`true`) when the layers below and above lie over the same position. `metalSite`, `iceSite`: the sites of the
close-packed stacking and the oxygen atoms of the ice stacking (upper atom at height `k + 3/4`), with `metalSites`,
`iceSites` their sets. `localCell S ρ s`: the points at least as close to `s` as to every site `s'` with
`|s' - s|² ≤ ρ`; for the close packings `ρ = 1` (the twelve nearest neighbours), for ice `ρ = 25/24` (the sites
across the faces of the oxygen cell, and some redundant ones).

**Informal statements.** *Sanity of the data*: `cells_corners_on_faces` (every corner of every face lies in the cell
and on its face's bisector plane). *Census*: `metal_census`, `ice_census`. *Counts*: `metal_counts_*` (1368 placements of one
close-packed cell on another, 936 tilted, 432 admitted, none admitted tilted), `ice_counts_*` (3696 placements,
1464 admitted). *Contacts*: `metal_contact`, `ice_contact`: in any keyed face-to-face packing every face of every copy
is covered by another copy placed by an admitted placement. *The stackings are forced*: `metal_tiling_is_stacking`,
`ice_tiling_is_stacking`: every keyed face-to-face packing by these cells is, up to a motion `Φ`, the cell complex
of a stacking: every copy is `Φ` of the cell of a site (of the right letters), and each site's cell is exactly one
copy. For ice this includes that the 24 placements the key admits on the bare hexagons but which occur in no stacking
(two c-cells eclipsed) cannot occur in a packing: a copy covering an adjacent triangle would overlap; `ice_eclipsed`
counts them (48 admitted on bare hexagons, 24 excluded). That every stacking occurs (the converse) is the papers'
statement, not formalised here; that `localCell` is the Voronoi cell of the site is the papers' computation (#131
Theorem 1; classical for close packings), also not formalised.
-/

namespace KeyedStackings

/-! ## Exact integer vectors and matrices of the frame (coordinates in units of 1/24) -/

/-- A point or vector of the frame with integer coordinates in units of `1/24`: the real point
`(x / 24, √3 y / 24, √(2/3) z / 24)`. -/
structure V3 where
  x : ℤ
  y : ℤ
  z : ℤ
deriving DecidableEq, Inhabited

namespace V3

/-- sum -/
def add (p q : V3) : V3 := ⟨p.x + q.x, p.y + q.y, p.z + q.z⟩
/-- difference -/
def sub (p q : V3) : V3 := ⟨p.x - q.x, p.y - q.y, p.z - q.z⟩
/-- scalar multiple -/
def smul (c : ℤ) (p : V3) : V3 := ⟨c * p.x, c * p.y, c * p.z⟩
/-- the coordinate dot product -/
def dot (p q : V3) : ℤ := p.x * q.x + p.y * q.y + p.z * q.z
/-- `3 · 24²` times the real inner product of the frame (metric `G = diag(1, 3, 2/3)`; `3 G = diag(3, 9, 2)`) -/
def g (p q : V3) : ℤ := 3 * (p.x * q.x) + 9 * (p.y * q.y) + 2 * (p.z * q.z)
/-- the coordinate cross product -/
def cross (p q : V3) : V3 := ⟨p.y * q.z - p.z * q.y, p.z * q.x - p.x * q.z, p.x * q.y - p.y * q.x⟩
/-- `6 G⁻¹ p = (6 x, 2 y, 9 z)` -/
def gInv (p : V3) : V3 := ⟨6 * p.x, 2 * p.y, 9 * p.z⟩

end V3

/-- An integer `3 × 3` matrix, by rows. -/
structure M3 where
  r0 : V3
  r1 : V3
  r2 : V3
deriving DecidableEq

namespace M3

/-- matrix times vector -/
def app (A : M3) (v : V3) : V3 := ⟨A.r0.dot v, A.r1.dot v, A.r2.dot v⟩
/-- the matrix with columns `a`, `b`, `c` -/
def ofCols (a b c : V3) : M3 := ⟨⟨a.x, b.x, c.x⟩, ⟨a.y, b.y, c.y⟩, ⟨a.z, b.z, c.z⟩⟩
/-- column `0` -/
def c0 (A : M3) : V3 := ⟨A.r0.x, A.r1.x, A.r2.x⟩
/-- column `1` -/
def c1 (A : M3) : V3 := ⟨A.r0.y, A.r1.y, A.r2.y⟩
/-- column `2` -/
def c2 (A : M3) : V3 := ⟨A.r0.z, A.r1.z, A.r2.z⟩
/-- product -/
def mul (A B : M3) : M3 := ofCols (A.app B.c0) (A.app B.c1) (A.app B.c2)
/-- determinant -/
def det (A : M3) : ℤ := A.r0.dot (A.r1.cross A.r2)
/-- the adjugate: `A * adj A = det A • 1` -/
def adj (A : M3) : M3 := ofCols (A.r1.cross A.r2) (A.r2.cross A.r0) (A.r0.cross A.r1)
/-- the identity -/
def one : M3 := ⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩
/-- scalar multiple -/
def smul (c : ℤ) (A : M3) : M3 := ⟨A.r0.smul c, A.r1.smul c, A.r2.smul c⟩

end M3

/-- A rational motion `x ↦ (N x + t) / q` (`q ≠ 0`; integer coordinates in units of `1/24`). -/
structure RMotion where
  N : M3
  t : V3
  q : ℤ
deriving DecidableEq

namespace RMotion

/-- the motion carries the point `h` to the point `c` -/
def maps (p : RMotion) (h c : V3) : Bool := (p.N.app h).add p.t == c.smul p.q
/-- `Lᵀ G L = G` for `L = N / q`, and `q ≠ 0` -/
def isG (p : RMotion) : Bool :=
  p.q != 0 && p.N.c0.g p.N.c0 == 3 * (p.q * p.q) && p.N.c1.g p.N.c1 == 9 * (p.q * p.q) &&
    p.N.c2.g p.N.c2 == 2 * (p.q * p.q) && p.N.c0.g p.N.c1 == 0 && p.N.c0.g p.N.c2 == 0 && p.N.c1.g p.N.c2 == 0
/-- `p ∘ p'` -/
def comp (p p' : RMotion) : RMotion := ⟨p.N.mul p'.N, (p.N.app p'.t).add (p.t.smul p'.q), p.q * p'.q⟩
/-- the same motion (`N, t` proportional to `q`) -/
def same (p p' : RMotion) : Bool := p.N.smul p'.q == p'.N.smul p.q && p.t.smul p'.q == p'.t.smul p.q
/-- the translation by `δ` -/
def trans (δ : V3) : RMotion := ⟨M3.one, δ, 1⟩

end RMotion

/-! ## Real space, the metric and the motions -/

/-- Space in the coordinates of the frame: the point `x` is the real point `(x₀, √3 x₁, √(2/3) x₂)`. -/
abbrev E3 := Fin 3 → ℝ

/-- the point of space of an integer vector (units of `1/24`) -/
noncomputable def V3.toE (p : V3) : E3 := ![(p.x : ℝ) / 24, (p.y : ℝ) / 24, (p.z : ℝ) / 24]

/-- the real matrix of an integer one -/
noncomputable def M3.toM (A : M3) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![(A.r0.x : ℝ), A.r0.y, A.r0.z; A.r1.x, A.r1.y, A.r1.z; A.r2.x, A.r2.y, A.r2.z]

/-- The Gram matrix of the frame: `G = diag(1, 3, 2/3)`. -/
noncomputable def Gm : Matrix (Fin 3) (Fin 3) ℝ := Matrix.diagonal ![1, 3, 2 / 3]

/-- The real inner product of the frame: the Euclidean inner product of the real points. -/
noncomputable def gR (v w : E3) : ℝ := v 0 * w 0 + 3 * (v 1 * w 1) + 2 / 3 * (v 2 * w 2)

/-- A motion of space (rotation, reflection, translation) in the coordinates of the frame: `x ↦ L x + T` with
`Lᵀ G L = G`, which says exactly that the map is a Euclidean isometry of the real points. -/
structure Motion where
  L : Matrix (Fin 3) (Fin 3) ℝ
  T : E3
  isom : L.transpose * Gm * L = Gm

/-- the motion as a map of space -/
noncomputable def Motion.toFun (M : Motion) (x : E3) : E3 := M.L.mulVec x + M.T

noncomputable instance : CoeFun Motion (fun _ => E3 → E3) := ⟨Motion.toFun⟩

/-- the real map of a rational motion: `x ↦ (N x + t) / q` -/
noncomputable def RMotion.toFun (p : RMotion) (x : E3) : E3 := (p.q : ℝ)⁻¹ • (p.N.toM.mulVec x + p.t.toE)

/-! ## Keyed cells -/

/-- A face of a cell (atom at the origin): it lies on the bisector plane of the atom and its neighbour `nu`; its
corners in cyclic order; its class (faces meet only faces of the same class); marks on its corners (`0` for none; a
mark `m` must meet the mark `partner m`); marks on its edges (edge `k` joins corners `k` and `k + 1`; a marked edge must
meet a marked edge). -/
structure Face where
  nu : V3
  corners : List V3
  cls : ℕ
  cmarks : List ℕ
  emarks : List Bool
deriving DecidableEq, Inhabited

/-- A keyed cell: its faces. The cell itself is the set of points at least as close to the atom (the origin) as to
the neighbour of every face. -/
structure Cell where
  faces : List Face
deriving DecidableEq

/-- the cell as a set of points of space: bounded by the bisector planes of its faces -/
def Cell.set (c : Cell) : Set E3 :=
  {x | ∀ f ∈ c.faces, 2 * gR f.nu.toE x ≤ gR f.nu.toE f.nu.toE}

/-- the corners of a face, as points of space -/
def Face.cornerSet (f : Face) : Set E3 := {x | ∃ p ∈ f.corners, x = p.toE}

/-- the `k`-th corner of a face -/
def Face.corner (f : Face) (k : ℕ) : V3 := f.corners.getD k ⟨0, 0, 0⟩

/-- the mark that fits a corner mark: none on none, `1` on `2`, `3` on `4` -/
def partner : ℕ → ℕ
  | 0 => 0
  | 1 => 2
  | 2 => 1
  | 3 => 4
  | 4 => 3
  | n => n + 5

/-- edge `k` of `f` (corners `k`, `k + 1`) is marked -/
def Face.edgeMarked (f : Face) (k : ℕ) : Bool := f.emarks.getD k false

/-- the edge of `f` joining corners `a` and `b` is marked -/
def Face.marked (f : Face) (a b : ℕ) : Bool :=
  (b == (a + 1) % f.corners.length && f.edgeMarked a) || (a == (b + 1) % f.corners.length && f.edgeMarked b)

/-- **The key.** Face `g` of one cell meets face `f` of another, corner `k` of `g` on corner `corr k` of `f`: the
classes agree, every corner mark of `g` meets its partner, and an edge of `g` is marked exactly when the edge of `f`
it lies on is marked. -/
def keyFits (f g : Face) (corr : ℕ → ℕ) : Bool :=
  f.cls == g.cls &&
    (List.range g.corners.length).all (fun k => f.cmarks.getD (corr k) 0 == partner (g.cmarks.getD k 0)) &&
    (List.range g.corners.length).all
      (fun k => g.edgeMarked k == f.marked (corr k) (corr ((k + 1) % g.corners.length)))

/-! ## Tilings by keyed cells -/

/-- **Face-to-face keyed packing.** Copies `M i '' (τ i).set` of keyed cells (the cell `τ i` carried by the motion
`M i`): distinct copies have disjoint interiors; every face of every copy is a face of another copy, corner for corner;
and wherever a face `g` of copy `j` lies on a face `f` of copy `i`, corner `k` on corner `corr k`, the key fits. -/
structure KeyedPacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) : Prop where
  disjoint : ∀ i j, i ≠ j → Disjoint (interior (M i '' (τ i).set)) (interior (M j '' (τ j).set))
  faceToFace : ∀ i, ∀ f ∈ (τ i).faces, ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, M j '' g.cornerSet = M i '' f.cornerSet
  keyed : ∀ i j, i ≠ j → ∀ f ∈ (τ i).faces, ∀ g ∈ (τ j).faces, ∀ corr : ℕ → ℕ,
    (∀ k < g.corners.length, corr k < f.corners.length ∧ M j (g.corner k).toE = M i (f.corner (corr k)).toE) →
      keyFits f g corr = true

/-- **Face-to-face keyed tiling**: a keyed packing whose copies cover space. -/
structure KeyedTiling {ι : Type*} (τ : ι → Cell) (M : ι → Motion) : Prop extends KeyedPacking τ M where
  cover : ∀ x : E3, ∃ i, x ∈ M i '' (τ i).set

/-! ## Stackings and their cells -/

/-- A stacking: the positions `A, B, C` (`0, 1, 2 : ZMod 3`) of the layers `k : ℤ`, consecutive layers different. -/
def IsStacking (a : ℤ → ZMod 3) : Prop := ∀ k, a (k + 1) ≠ a k

/-- The letter of layer `k`: `true` (h) when the layers below and above lie over the same position, `false` (c)
otherwise. -/
def letter (a : ℤ → ZMod 3) (k : ℤ) : Bool := decide (a (k - 1) = a (k + 1))

/-- The site of layer `k`, column `(m, n)`, of the close-packed stacking `a` (units of `1/24`): `m a₁ + n a₂`
(`a₁ = (1, 0)`, `a₂ = (1/2, 1/2)` in the frame, unit distance) plus the offset of the layer's position (A `(0, 0)`,
B `(1/2, 1/6)`, C `(1, 1/3)`), at height `k` (layer spacing `√(2/3)`). -/
def metalSite (a : ℤ → ZMod 3) (k m n : ℤ) : V3 :=
  ⟨24 * m + 12 * n + 12 * ((a k).val : ℤ), 12 * n + 4 * ((a k).val : ℤ), 24 * k⟩

/-- the sites of the close-packed stacking `a`, as points of space -/
def metalSites (a : ℤ → ZMod 3) : Set E3 := {x | ∃ k m n : ℤ, x = (metalSite a k m n).toE}

/-- The cell of the site `s` among the sites `S` within squared distance `ρ`: the points at least as close to `s` as to
every site `s'` with `|s' - s|² ≤ ρ`. -/
def localCell (S : Set E3) (ρ : ℝ) (s : E3) : Set E3 :=
  {x | ∀ s' ∈ S, gR (s' - s) (s' - s) ≤ ρ → gR (x - s) (x - s) ≤ gR (x - s') (x - s')}

/-- The atom of layer `j`, column `(m, n)`, of the ice stacking `a` (units of `1/24`), upper (`up`, at height
`j + 3/4` layer spacings) or lower (at height `j`): `m a₁ + n a₂` plus the offset of the layer's position. -/
def iceSite (a : ℤ → ZMod 3) (j m n : ℤ) (up : Bool) : V3 :=
  ⟨24 * m + 12 * n + 12 * ((a j).val : ℤ), 12 * n + 4 * ((a j).val : ℤ), 24 * j + if up then 18 else 0⟩

/-- the oxygen atoms of the ice stacking `a`, as points of space -/
def iceSites (a : ℤ → ZMod 3) : Set E3 := {x | ∃ j m n : ℤ, ∃ up : Bool, x = (iceSite a j m n up).toE}

/-! ## Placements -/

/-- The motion placing face `g` on face `f`, corners `0, 1, 2` of `g` on corners `p0, p1, p2` of `f`, with the sign `e`
of its determinant: `L = [a | b | e G⁻¹(a × b)] [u₁ | u₂ | G⁻¹(u₁ × u₂)]⁻¹` (`u₁, u₂` and `a, b` the edges from corner
`0` of `g` and from corner `p0` of `f`; the inverse by the adjugate), the translation carrying corner `0` of `g` to
corner `p0` of `f`. -/
def cand (f g : Face) (p0 p1 p2 : ℕ) (e : ℤ) : RMotion :=
  let u1 := (g.corner 1).sub (g.corner 0)
  let u2 := (g.corner 2).sub (g.corner 0)
  let a := (f.corner p1).sub (f.corner p0)
  let b := (f.corner p2).sub (f.corner p0)
  let C := M3.ofCols u1 u2 (u1.cross u2).gInv
  let N := (M3.ofCols a b ((a.cross b).gInv.smul e)).mul C.adj
  ⟨N, ((f.corner p0).smul C.det).sub (N.app (g.corner 0)), C.det⟩

/-- the map (`q ≠ 0`) carries every corner of `g` to a corner of `f` -/
def placesOn (f g : Face) (p : RMotion) : Bool :=
  p.q != 0 && g.corners.all (fun h => f.corners.any (fun c => p.maps h c))

/-- the atom of the placed cell (the image `t / q` of the origin) lies beyond the plane of `f` -/
def farSide (f : Face) (p : RMotion) : Bool := decide (0 < p.q * (2 * f.nu.g p.t - p.q * f.nu.g f.nu))

/-- squared distance (times `3 · 24²`) -/
def dist2 (p q : V3) : ℤ := (p.sub q).g (p.sub q)

/-- the corner triples of `f` at the three distances of corners `0, 1, 2` of `g`, such that every corner of `g` has a
corner of `f` at its distances from the three -/
def triples (f g : Face) : List (ℕ × ℕ × ℕ) :=
  (List.range f.corners.length).flatMap fun p0 => (List.range f.corners.length).flatMap fun p1 =>
    if dist2 (f.corner p1) (f.corner p0) == dist2 (g.corner 1) (g.corner 0) then
      (List.range f.corners.length).filterMap fun p2 =>
        if (dist2 (f.corner p2) (f.corner p0) == dist2 (g.corner 2) (g.corner 0)) &&
            (dist2 (f.corner p2) (f.corner p1) == dist2 (g.corner 2) (g.corner 1)) &&
            g.corners.all (fun h => f.corners.any fun c =>
              (dist2 c (f.corner p0) == dist2 h (g.corner 0)) && (dist2 c (f.corner p1) == dist2 h (g.corner 1)) &&
                (dist2 c (f.corner p2) == dist2 h (g.corner 2))) then
          some (p0, p1, p2) else none
    else []

/-- All motions placing `g` on `f` corner for corner (on both sides of `f`). -/
def placementsBoth (f g : Face) : List RMotion :=
  if f.corners.length = g.corners.length then
    ((triples f g).flatMap fun t => [cand f g t.1 t.2.1 t.2.2 1, cand f g t.1 t.2.1 t.2.2 (-1)]).filter
      (placesOn f g)
  else []

/-- **Placements**: the motions placing a copy of a cell with face `g` on face `f`, corner for corner, the copy beyond
the plane of `f`. -/
def placements (f g : Face) : List RMotion := (placementsBoth f g).filter (farSide f)

/-- the matching of corners made by a placement: corner `k` of `g` goes to corner `corrOf f g p k` of `f` -/
def corrOf (f g : Face) (p : RMotion) (k : ℕ) : ℕ := f.corners.findIdx (p.maps (g.corner k))

/-- the placements admitted by the key -/
def admitted (f g : Face) : List RMotion := (placements f g).filter fun p => keyFits f g (corrOf f g p)

/-- all placements of a copy of `B` on `A` -/
def allPlacements (A B : Cell) : List RMotion := A.faces.flatMap fun f => B.faces.flatMap fun g => placements f g

/-- all admitted placements of a copy of `B` on `A` -/
def allAdmitted (A B : Cell) : List RMotion := A.faces.flatMap fun f => B.faces.flatMap fun g => admitted f g

/-- a placement turns the layers: `L e_z ≠ ± e_z` -/
def tilted (p : RMotion) : Bool := !(p.N.c2 == ⟨0, 0, p.q⟩ || p.N.c2 == ⟨0, 0, -p.q⟩)


/-! ## The close-packed cells (paper #133), units of `1/24` -/


/-- the rhombic dodecahedron (c): the cell of a site of a layer over A, the layers below and above over C and B; faces in cyclic order -/
def rd : Cell where
  faces := [
  { nu := ⟨-12, -4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, 4, -12⟩, ⟨-12, -4, -6⟩, ⟨0, -8, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, 8, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, 4, -12⟩, ⟨0, 8, -6⟩, ⟨12, 4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, -4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨0, -8, -12⟩, ⟨12, -4, -6⟩, ⟨12, 4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, 4, -12⟩, ⟨-12, -4, -6⟩, ⟨-12, -4, 12⟩, ⟨-12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨-12, 4, -12⟩, ⟨0, 8, -6⟩, ⟨0, 8, 12⟩, ⟨-12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨0, -8, -12⟩, ⟨-12, -4, -6⟩, ⟨-12, -4, 12⟩, ⟨0, -8, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨12, 4, -12⟩, ⟨0, 8, -6⟩, ⟨0, 8, 12⟩, ⟨12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨0, -8, -12⟩, ⟨12, -4, -6⟩, ⟨12, -4, 12⟩, ⟨0, -8, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, 4, -12⟩, ⟨12, -4, -6⟩, ⟨12, -4, 12⟩, ⟨12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨-12, 4, 24⟩
    corners := [⟨-12, 4, 6⟩, ⟨-12, -4, 12⟩, ⟨0, 0, 18⟩, ⟨0, 8, 12⟩]
    cls := 3, cmarks := [2, 0, 1, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, -8, 24⟩
    corners := [⟨-12, -4, 12⟩, ⟨0, -8, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] },
  { nu := ⟨12, 4, 24⟩
    corners := [⟨0, 8, 12⟩, ⟨12, 4, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] }]

/-- the trapezo-rhombic dodecahedron (h): the cell of a site of a layer over A, the layers below and above over B and B; faces in cyclic order -/
def trd : Cell where
  faces := [
  { nu := ⟨-12, 4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, -4, -12⟩, ⟨-12, 4, -6⟩, ⟨0, 8, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, -8, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, -4, -12⟩, ⟨0, -8, -6⟩, ⟨12, -4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, 4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨0, 8, -12⟩, ⟨12, 4, -6⟩, ⟨12, -4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, -4, -12⟩, ⟨-12, 4, -6⟩, ⟨-12, 4, 6⟩, ⟨-12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨0, 8, -12⟩, ⟨-12, 4, -6⟩, ⟨-12, 4, 6⟩, ⟨0, 8, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨-12, -4, -12⟩, ⟨0, -8, -6⟩, ⟨0, -8, 6⟩, ⟨-12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨0, 8, -12⟩, ⟨12, 4, -6⟩, ⟨12, 4, 6⟩, ⟨0, 8, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨12, -4, -12⟩, ⟨0, -8, -6⟩, ⟨0, -8, 6⟩, ⟨12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, -4, -12⟩, ⟨12, 4, -6⟩, ⟨12, 4, 6⟩, ⟨12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨-12, 4, 24⟩
    corners := [⟨-12, 4, 6⟩, ⟨-12, -4, 12⟩, ⟨0, 0, 18⟩, ⟨0, 8, 12⟩]
    cls := 3, cmarks := [2, 0, 1, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, -8, 24⟩
    corners := [⟨-12, -4, 12⟩, ⟨0, -8, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] },
  { nu := ⟨12, 4, 24⟩
    corners := [⟨0, 8, 12⟩, ⟨12, 4, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] }]

/-- the two close-packed cells -/
def metalCells : List Cell := [rd, trd]


/-! ## The keyed oxygen cells of ice (paper #131), units of `1/24` -/


/-- the keyed oxygen cell of type cc (upper atom; own letter, then the next layer's letter) -/
def iceCC : Cell where
  faces := [
  { nu := ⟨-12, -4, -24⟩
    corners := [⟨-12, -4, -6⟩, ⟨-12, 0, -9⟩, ⟨-6, -6, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨0, 8, -24⟩
    corners := [⟨6, 6, -9⟩, ⟨-6, 6, -9⟩, ⟨0, 8, -6⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, -4, -24⟩
    corners := [⟨6, -6, -9⟩, ⟨12, 0, -9⟩, ⟨12, -4, -6⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨0, 0, -18⟩
    corners := [⟨6, -6, -9⟩, ⟨-6, -6, -9⟩, ⟨-12, 0, -9⟩, ⟨-6, 6, -9⟩, ⟨6, 6, -9⟩, ⟨12, 0, -9⟩]
    cls := 2, cmarks := [0, 0, 0, 0, 0, 0], emarks := [false, false, false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, -4, 3⟩, ⟨-12, 0, -9⟩, ⟨-12, -4, -6⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨0, 8, -6⟩, ⟨-6, 6, -9⟩, ⟨0, 8, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨-12, -4, 3⟩, ⟨-12, -4, -6⟩, ⟨-6, -6, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨6, 6, -9⟩, ⟨0, 8, -6⟩, ⟨0, 8, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨6, -6, -9⟩, ⟨12, -4, -6⟩, ⟨12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, -4, -6⟩, ⟨12, 0, -9⟩, ⟨12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 4, 6⟩
    corners := [⟨0, 4, 15⟩, ⟨0, 8, 3⟩, ⟨-6, 6, -9⟩, ⟨-12, 0, -9⟩, ⟨-12, -4, 3⟩, ⟨-6, -2, 15⟩]
    cls := 3, cmarks := [3, 0, 4, 4, 0, 3], emarks := [false, false, false, false, false, false] },
  { nu := ⟨0, -8, 6⟩
    corners := [⟨6, -6, -9⟩, ⟨12, -4, 3⟩, ⟨6, -2, 15⟩, ⟨-6, -2, 15⟩, ⟨-12, -4, 3⟩, ⟨-6, -6, -9⟩]
    cls := 3, cmarks := [4, 0, 3, 3, 0, 4], emarks := [false, false, false, false, false, false] },
  { nu := ⟨12, 4, 6⟩
    corners := [⟨6, -2, 15⟩, ⟨12, -4, 3⟩, ⟨12, 0, -9⟩, ⟨6, 6, -9⟩, ⟨0, 8, 3⟩, ⟨0, 4, 15⟩]
    cls := 3, cmarks := [3, 0, 4, 4, 0, 3], emarks := [false, false, false, false, false, false] },
  { nu := ⟨-12, 4, 24⟩
    corners := [⟨0, 4, 15⟩, ⟨-6, -2, 15⟩, ⟨0, 0, 18⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨0, -8, 24⟩
    corners := [⟨0, 0, 18⟩, ⟨-6, -2, 15⟩, ⟨6, -2, 15⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, 4, 24⟩
    corners := [⟨0, 4, 15⟩, ⟨0, 0, 18⟩, ⟨6, -2, 15⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] }]

/-- the keyed oxygen cell of type hh (upper atom; own letter, then the next layer's letter) -/
def iceHH : Cell where
  faces := [
  { nu := ⟨0, 0, -18⟩
    corners := [⟨6, -6, -9⟩, ⟨-6, -6, -9⟩, ⟨-12, -4, -9⟩, ⟨-12, 0, -9⟩, ⟨-6, 6, -9⟩, ⟨0, 8, -9⟩, ⟨6, 6, -9⟩, ⟨12, 0, -9⟩, ⟨12, -4, -9⟩]
    cls := 1, cmarks := [0, 0, 0, 0, 0, 0, 0, 0, 0], emarks := [false, false, false, false, false, false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, -4, 3⟩, ⟨-12, 0, -9⟩, ⟨-12, -4, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨0, 8, -9⟩, ⟨-6, 6, -9⟩, ⟨0, 8, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨-12, -4, -9⟩, ⟨-6, -6, -9⟩, ⟨-12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨0, 8, 3⟩, ⟨6, 6, -9⟩, ⟨0, 8, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨12, -4, 3⟩, ⟨6, -6, -9⟩, ⟨12, -4, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, -4, -9⟩, ⟨12, 0, -9⟩, ⟨12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 4, 6⟩
    corners := [⟨-12, 0, -9⟩, ⟨-12, -4, 3⟩, ⟨-6, -2, 15⟩, ⟨0, 4, 15⟩, ⟨0, 8, 3⟩, ⟨-6, 6, -9⟩]
    cls := 3, cmarks := [2, 0, 1, 1, 0, 2], emarks := [false, false, false, false, false, false] },
  { nu := ⟨0, -8, 6⟩
    corners := [⟨12, -4, 3⟩, ⟨6, -2, 15⟩, ⟨-6, -2, 15⟩, ⟨-12, -4, 3⟩, ⟨-6, -6, -9⟩, ⟨6, -6, -9⟩]
    cls := 3, cmarks := [0, 1, 1, 0, 2, 2], emarks := [false, false, false, false, false, false] },
  { nu := ⟨12, 4, 6⟩
    corners := [⟨6, 6, -9⟩, ⟨0, 8, 3⟩, ⟨0, 4, 15⟩, ⟨6, -2, 15⟩, ⟨12, -4, 3⟩, ⟨12, 0, -9⟩]
    cls := 3, cmarks := [2, 0, 1, 1, 0, 2], emarks := [false, false, false, false, false, false] },
  { nu := ⟨0, 0, 30⟩
    corners := [⟨6, -2, 15⟩, ⟨0, 4, 15⟩, ⟨-6, -2, 15⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] }]

/-- the keyed oxygen cell of type hc (upper atom; own letter, then the next layer's letter) -/
def iceHC : Cell where
  faces := [
  { nu := ⟨0, 0, -18⟩
    corners := [⟨12, -4, -9⟩, ⟨6, -6, -9⟩, ⟨-6, -6, -9⟩, ⟨-12, -4, -9⟩, ⟨-12, 0, -9⟩, ⟨-6, 6, -9⟩, ⟨0, 8, -9⟩, ⟨6, 6, -9⟩, ⟨12, 0, -9⟩]
    cls := 1, cmarks := [0, 0, 0, 0, 0, 0, 0, 0, 0], emarks := [false, false, false, false, false, false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, -4, 3⟩, ⟨-12, 0, -9⟩, ⟨-12, -4, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨0, 8, -9⟩, ⟨-6, 6, -9⟩, ⟨0, 8, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨-12, -4, -9⟩, ⟨-6, -6, -9⟩, ⟨-12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨0, 8, 3⟩, ⟨6, 6, -9⟩, ⟨0, 8, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨12, -4, 3⟩, ⟨6, -6, -9⟩, ⟨12, -4, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, -4, -9⟩, ⟨12, 0, -9⟩, ⟨12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 4, 6⟩
    corners := [⟨0, 4, 15⟩, ⟨0, 8, 3⟩, ⟨-6, 6, -9⟩, ⟨-12, 0, -9⟩, ⟨-12, -4, 3⟩, ⟨-6, -2, 15⟩]
    cls := 3, cmarks := [1, 0, 4, 4, 0, 1], emarks := [false, false, false, false, false, false] },
  { nu := ⟨0, -8, 6⟩
    corners := [⟨-6, -2, 15⟩, ⟨-12, -4, 3⟩, ⟨-6, -6, -9⟩, ⟨6, -6, -9⟩, ⟨12, -4, 3⟩, ⟨6, -2, 15⟩]
    cls := 3, cmarks := [1, 0, 4, 4, 0, 1], emarks := [false, false, false, false, false, false] },
  { nu := ⟨12, 4, 6⟩
    corners := [⟨6, -2, 15⟩, ⟨12, -4, 3⟩, ⟨12, 0, -9⟩, ⟨6, 6, -9⟩, ⟨0, 8, 3⟩, ⟨0, 4, 15⟩]
    cls := 3, cmarks := [1, 0, 4, 4, 0, 1], emarks := [false, false, false, false, false, false] },
  { nu := ⟨-12, 4, 24⟩
    corners := [⟨0, 4, 15⟩, ⟨-6, -2, 15⟩, ⟨0, 0, 18⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨0, -8, 24⟩
    corners := [⟨0, 0, 18⟩, ⟨-6, -2, 15⟩, ⟨6, -2, 15⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, 4, 24⟩
    corners := [⟨0, 4, 15⟩, ⟨0, 0, 18⟩, ⟨6, -2, 15⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] }]

/-- the keyed oxygen cell of type ch (upper atom; own letter, then the next layer's letter) -/
def iceCH : Cell where
  faces := [
  { nu := ⟨-12, -4, -24⟩
    corners := [⟨-12, -4, -6⟩, ⟨-12, 0, -9⟩, ⟨-6, -6, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨0, 8, -24⟩
    corners := [⟨6, 6, -9⟩, ⟨-6, 6, -9⟩, ⟨0, 8, -6⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, -4, -24⟩
    corners := [⟨6, -6, -9⟩, ⟨12, 0, -9⟩, ⟨12, -4, -6⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨0, 0, -18⟩
    corners := [⟨6, -6, -9⟩, ⟨-6, -6, -9⟩, ⟨-12, 0, -9⟩, ⟨-6, 6, -9⟩, ⟨6, 6, -9⟩, ⟨12, 0, -9⟩]
    cls := 2, cmarks := [0, 0, 0, 0, 0, 0], emarks := [false, false, false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, -4, 3⟩, ⟨-12, 0, -9⟩, ⟨-12, -4, -6⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨0, 8, -6⟩, ⟨-6, 6, -9⟩, ⟨0, 8, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨-12, -4, 3⟩, ⟨-12, -4, -6⟩, ⟨-6, -6, -9⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨6, 6, -9⟩, ⟨0, 8, -6⟩, ⟨0, 8, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨6, -6, -9⟩, ⟨12, -4, -6⟩, ⟨12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, -4, -6⟩, ⟨12, 0, -9⟩, ⟨12, -4, 3⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] },
  { nu := ⟨-12, 4, 6⟩
    corners := [⟨-12, 0, -9⟩, ⟨-12, -4, 3⟩, ⟨-6, -2, 15⟩, ⟨0, 4, 15⟩, ⟨0, 8, 3⟩, ⟨-6, 6, -9⟩]
    cls := 3, cmarks := [2, 0, 3, 3, 0, 2], emarks := [false, false, false, false, false, false] },
  { nu := ⟨0, -8, 6⟩
    corners := [⟨6, -6, -9⟩, ⟨12, -4, 3⟩, ⟨6, -2, 15⟩, ⟨-6, -2, 15⟩, ⟨-12, -4, 3⟩, ⟨-6, -6, -9⟩]
    cls := 3, cmarks := [2, 0, 3, 3, 0, 2], emarks := [false, false, false, false, false, false] },
  { nu := ⟨12, 4, 6⟩
    corners := [⟨6, 6, -9⟩, ⟨0, 8, 3⟩, ⟨0, 4, 15⟩, ⟨6, -2, 15⟩, ⟨12, -4, 3⟩, ⟨12, 0, -9⟩]
    cls := 3, cmarks := [2, 0, 3, 3, 0, 2], emarks := [false, false, false, false, false, false] },
  { nu := ⟨0, 0, 30⟩
    corners := [⟨6, -2, 15⟩, ⟨0, 4, 15⟩, ⟨-6, -2, 15⟩]
    cls := 4, cmarks := [0, 0, 0], emarks := [false, false, false] }]

/-- the four keyed oxygen cells -/
def iceCells : List Cell := [iceCC, iceHH, iceHC, iceCH]


/-- the ice cell of two letters (`true` = h): the atom's own layer's, then the other layer's (the next for an upper
atom, the previous for a lower atom) -/
def iceCellOf (l : Bool × Bool) : Cell :=
  match l with
  | (false, false) => iceCC
  | (true, true) => iceHH
  | (true, false) => iceHC
  | (false, true) => iceCH

/-! ## The exclusion of a placement (ice) -/

/-- the identity motion -/
def idI : RMotion := ⟨M3.one, ⟨0, 0, 0⟩, 1⟩

/-- the point `Z / d` (units of `1/24`) lies strictly inside the cell -/
def strictIn (c : Cell) (Z : V3) (d : ℕ) : Bool :=
  c.faces.all fun φ => decide (2 * φ.nu.g Z < (d : ℤ) * φ.nu.g φ.nu)

/-- the image of the point `Z / d` under `p` lies strictly inside the cell -/
def strictInImage (A : Cell) (p : RMotion) (Z : V3) (d : ℕ) : Bool :=
  A.faces.all fun φ =>
    decide (p.q * (2 * φ.nu.g ((p.N.app Z).add (p.t.smul d)) - p.q * d * φ.nu.g φ.nu) < 0)

/-- `6 G⁻¹` -/
def gInvM : M3 := ⟨⟨6, 0, 0⟩, ⟨0, 2, 0⟩, ⟨0, 0, 9⟩⟩
/-- `3 G` -/
def g3M : M3 := ⟨⟨3, 0, 0⟩, ⟨0, 9, 0⟩, ⟨0, 0, 2⟩⟩

/-- transpose -/
def M3.tr (A : M3) : M3 := M3.ofCols A.r0 A.r1 A.r2

/-- the inverse of a motion with `Lᵀ G L = G`: `x ↦ G⁻¹ Lᵀ G (x - T)` -/
def RMotion.inv (p : RMotion) : RMotion :=
  let A := gInvM.mul (p.N.tr.mul g3M)
  ⟨A.smul p.q, (A.app p.t).smul (-1), 18 * p.q * p.q⟩

/-- a bond face: not a triangle -/
def isBond (f : Face) : Bool := f.cls != 4

/-- the point `Z / d` lies strictly inside the image under `p` of the cell `B` (checked through the inverse) -/
def strictInMotion (B : Cell) (p : RMotion) (Z : V3) (d : ℕ) : Bool :=
  (p.comp p.inv).same idI && strictInImage B p.inv Z d

/-- the witness point two thirds of the way from the atom of `p`'s cell to the atom of `q`'s cell, as `Z / d` -/
def witness2 (p q : RMotion) : V3 × ℤ := ((p.t.smul q.q).add (q.t.smul (2 * p.q)), 3 * p.q * q.q)

/-- the witness normalised to a positive denominator -/
def witnessN (p q : RMotion) : V3 × ℕ :=
  let w := witness2 p q
  if 0 < w.2 then (w.1, w.2.toNat) else (w.1.smul (-1), (-w.2).toNat)

/-- **Exclusion of a placement `p` of `B` on the cell `A`**: some triangle face `t` of `A` is such that every admitted
placement `q` of any ice cell `C` on `t` has its atom elsewhere than `p`'s and a point strictly inside both placed
cells. In a packing the copy covering `t` would overlap the copy placed by `p`. -/
def excluded (A B : Cell) (p : RMotion) : Bool :=
  A.faces.any fun t => t.cls == 4 && iceCells.all fun C => C.faces.all fun g' => (admitted t g').all fun q =>
    q.t.smul p.q != p.t.smul q.q && 0 < (witnessN p q).2 &&
      strictInMotion B p (witnessN p q).1 (witnessN p q).2 && strictInMotion C q (witnessN p q).1 (witnessN p q).2

/-- for every admitted placement of an ice cell on a bare hexagon (class `2`) of an ice cell: is it excluded? -/
def bareHexagonFlags : List Bool :=
  iceCells.flatMap fun A => A.faces.flatMap fun f =>
    if f.cls = 2 then iceCells.flatMap fun B => B.faces.flatMap fun g => (admitted f g).map fun p => excluded A B p
    else []

-- END DEFINITIONS

/-- **The cell data are consistent.** Every corner of every face of the six cells lies in the cell and on the
bisector plane of its face. -/
theorem cells_corners_on_faces : ∀ A ∈ [rd, trd, iceCC, iceHH, iceHC, iceCH], ∀ f ∈ A.faces, ∀ c ∈ f.corners,
    c.toE ∈ A.set ∧ 2 * gR f.nu.toE c.toE = gR f.nu.toE f.nu.toE := by
  sorry

/-- **Census (close-packed cells).** A motion carries the corners of face `g` of one cell onto the corners of face
`f` of another exactly when it is one of the listed placements. -/
theorem metal_census (A B : Cell) (hA : A = rd ∨ A = trd) (hB : B = rd ∨ B = trd) (f : Face) (hf : f ∈ A.faces)
    (g : Face) (hg : g ∈ B.faces) (R : Motion) :
    R '' g.cornerSet = f.cornerSet ↔ ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  sorry

/-- **Counts (close-packed cells).** Placements of a cell on a cell (beyond the face), those that tilt the layers, and
those admitted by the key (edge pair + dot), for the four pairs RD on RD, TRD on RD, RD on TRD, TRD on TRD. -/
theorem metal_counts_rd_rd : ((allPlacements rd rd).length, ((allPlacements rd rd).filter tilted).length,
    (allAdmitted rd rd).length, ((allAdmitted rd rd).filter tilted).length) = (576, 432, 144, 0) := by
  sorry

theorem metal_counts_rd_trd : ((allPlacements rd trd).length, ((allPlacements rd trd).filter tilted).length,
    (allAdmitted rd trd).length, ((allAdmitted rd trd).filter tilted).length) = (288, 216, 72, 0) := by
  sorry

theorem metal_counts_trd_rd : ((allPlacements trd rd).length, ((allPlacements trd rd).filter tilted).length,
    (allAdmitted trd rd).length, ((allAdmitted trd rd).filter tilted).length) = (288, 216, 72, 0) := by
  sorry

theorem metal_counts_trd_trd : ((allPlacements trd trd).length, ((allPlacements trd trd).filter tilted).length,
    (allAdmitted trd trd).length, ((allAdmitted trd trd).filter tilted).length) = (216, 72, 144, 0) := by
  sorry

/-- **Contacts (close-packed cells).** In a keyed face-to-face packing by copies of the two cells, every face `f` of
every copy `i` is covered by a face `g` of another copy `j`, placed by an admitted placement: `M j = M i ∘ p`. -/
theorem metal_contact {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, ∀ x, M j x = M i (p.toFun x) := by
  sorry

/-- **Keyed close-packed cells force the stackings.** In every keyed face-to-face packing by copies of the rhombic
and trapezo-rhombic dodecahedra (in particular in every keyed face-to-face tiling of space), there are a motion `Φ`
and a close-packed stacking `a` such that every copy is `Φ` of the cell of a site of `a` (the points at least as
close to the site as to every site within distance one), of the TRD exactly when its layer is h, and every site's
cell is exactly one copy. -/
theorem metal_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ k m n, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE ∧
        (τ i = trd ↔ letter a k = true)) ∧
      ∀ k m n, ∃! i, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE := by
  sorry

/-- **Census (ice cells).** A motion carries the corners of face `g` of one cell onto the corners of face `f` of
another exactly when it is one of the listed placements. -/
theorem ice_census (A B : Cell) (hA : A ∈ iceCells) (hB : B ∈ iceCells) (f : Face) (hf : f ∈ A.faces)
    (g : Face) (hg : g ∈ B.faces) (R : Motion) :
    R '' g.cornerSet = f.cornerSet ↔ ∃ p ∈ placementsBoth f g, ∀ x, R x = p.toFun x := by
  sorry

/-- **Counts (ice cells).** Placements of a copy of one keyed oxygen cell on another (beyond the face), and those
admitted by the key, for the given pair of cells. -/
theorem ice_counts_cc_cc :
    ((allPlacements iceCC iceCC).length, (allAdmitted iceCC iceCC).length) = (480, 318) := by
  sorry

theorem ice_counts_cc_hh :
    ((allPlacements iceCC iceHH).length, (allAdmitted iceCC iceHH).length) = (144, 0) := by
  sorry

theorem ice_counts_cc_hc :
    ((allPlacements iceCC iceHC).length, (allAdmitted iceCC iceHC).length) = (216, 72) := by
  sorry

theorem ice_counts_cc_ch :
    ((allPlacements iceCC iceCH).length, (allAdmitted iceCC iceCH).length) = (408, 228) := by
  sorry

theorem ice_counts_hh_cc :
    ((allPlacements iceHH iceCC).length, (allAdmitted iceHH iceCC).length) = (144, 0) := by
  sorry

theorem ice_counts_hh_hh :
    ((allPlacements iceHH iceHH).length, (allAdmitted iceHH iceHH).length) = (156, 66) := by
  sorry

theorem ice_counts_hh_hc :
    ((allPlacements iceHH iceHC).length, (allAdmitted iceHH iceHC).length) = (150, 42) := by
  sorry

theorem ice_counts_hh_ch :
    ((allPlacements iceHH iceCH).length, (allAdmitted iceHH iceCH).length) = (150, 6) := by
  sorry

theorem ice_counts_hc_cc :
    ((allPlacements iceHC iceCC).length, (allAdmitted iceHC iceCC).length) = (216, 72) := by
  sorry

theorem ice_counts_hc_hh :
    ((allPlacements iceHC iceHH).length, (allAdmitted iceHC iceHH).length) = (150, 42) := by
  sorry

theorem ice_counts_hc_hc :
    ((allPlacements iceHC iceHC).length, (allAdmitted iceHC iceHC).length) = (168, 60) := by
  sorry

theorem ice_counts_hc_ch :
    ((allPlacements iceHC iceCH).length, (allAdmitted iceHC iceCH).length) = (198, 72) := by
  sorry

theorem ice_counts_ch_cc :
    ((allPlacements iceCH iceCC).length, (allAdmitted iceCH iceCC).length) = (408, 228) := by
  sorry

theorem ice_counts_ch_hh :
    ((allPlacements iceCH iceHH).length, (allAdmitted iceCH iceHH).length) = (150, 6) := by
  sorry

theorem ice_counts_ch_hc :
    ((allPlacements iceCH iceHC).length, (allAdmitted iceCH iceHC).length) = (198, 72) := by
  sorry

theorem ice_counts_ch_ch :
    ((allPlacements iceCH iceCH).length, (allAdmitted iceCH iceCH).length) = (360, 180) := by
  sorry

/-- **The eclipsed placements of ice.** The key admits 48 placements of an ice cell on the bare hexagons of the
ice cells; exactly 24 of them are excluded (some triangle face of the cell is such that every placement of any ice
cell on it overlaps the placed cell); the other 24 are the true contacts. -/
theorem ice_eclipsed : (bareHexagonFlags.length, (bareHexagonFlags.filter id).length) = (48, 24) := by
  sorry

/-- **Contacts (ice cells).** In a keyed face-to-face packing by copies of the four keyed oxygen cells, every face
`f` of every copy `i` is covered by a face `g` of another copy `j`, placed by an admitted placement. -/
theorem ice_contact {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i : ι) (f : Face) (hf : f ∈ (τ i).faces) :
    ∃ j, j ≠ i ∧ ∃ g ∈ (τ j).faces, ∃ p ∈ admitted f g, ∀ x, M j x = M i (p.toFun x) := by
  sorry

/-- **Keyed ice cells force the ice stackings.** In every keyed face-to-face packing by copies of the four keyed
oxygen cells (in particular in every keyed face-to-face tiling of space), there are a motion `Φ` and a stacking `a`
such that every copy is `Φ` of the cell of an atom of the ice stacking `a` (the points at least as close to the
atom as to every atom within squared distance `25/24`), the cell of the atom's two letters, and every atom's cell is
exactly one copy. -/
theorem ice_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a j, letter a (if up then j + 1 else j - 1))) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE := by
  sorry

end KeyedStackings
