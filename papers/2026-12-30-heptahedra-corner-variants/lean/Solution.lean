import Mathlib
import CornerVariants.Plain

/-!
# DICTO Heptahedra Grown from a Corner (DICTO): the statements, with their proofs

The statements of the Lean entry of *DICTO Heptahedra Grown from a Corner: the Corner Variants of the Five Platonic Solids*
(DICTO, draft of 30 December 2026), with all
the definitions they use, stated plainly. Every theorem here is proved in `Solution.lean` (the same definitions and
statements, word for word), from the library `CornerVariants` (with four modules of DICTO's paper #126).

A DICTO Heptahedron is the tetrahedron `A, X₁, X₂, X₃` with its three outer corners cut off at a third, the corner `A`
kept (`cutTet`); it is the half `half1` of the parallelepiped on the steps `aᵢ = (2/3)(Xᵢ - A)` (`stp`), and the other
half `half2` is the turned piece.

Paper claims and names:
* Step 3 and Corollary 2 in general (a bounded polytope given by its face planes, any point `A` of it, any
  triangulation of the faces not containing `A`, any dimension): `tet_subset_poly`, `coning_cover`, `coning_eq_union`,
  `coning_disjoint`, `cone_indep`;
* Theorem 1 (growth from any common apex): (a) `piece_open_scone`, `growth_disjoint`, `pieceOpen_nonempty`; (b)
  `window_cover_closed`, `growth_cover`; Corollary 2 with the conclusions of Theorem 1: `corollary2`;
* Theorem 1(c) and the counts: `mem_layer`, `card_layer`, `card_tlayer`, `mem_shellSet`, `card_shellSet`,
  `mem_buildSet`, `card_buildSet`, `card_build3`, `card_build1`, `card_body`, `cone_table`, `shell_table`,
  `build3_table`;
* the fifteen sets of Sections 3 and 4 (apex at a corner, at the midpoint of an edge, at the centre of a face of each
  of the five Platonic solids, given by exact face planes and points): `SolidX.corner_set`, `SolidX.edge_set`,
  `SolidX.face_set` (Corollary 2 and Theorem 1 hold) and `SolidX.corner_card`, `edge_card`, `face_card` (the numbers of
  cones), for X = T, C, O, D, I;
* Proposition 3, the table of Section 4, Proposition 5 (kinds = classes of cones under congruence apex to apex):
  `prop3`, `table4`, `prop5`, `classes_unique`; Proposition 3's step that congruent cones give congruent pieces:
  `cutTet_map`;
* Check 4 (to whole shell 3): `check4_T_corner`, …, `check4_I_face` (fifteen);
* Proposition 6: `prop6`, `octa_cone_regular`, `octa_face_centre`, `tetra_regular`;
* Section 5 (shapes up to similarity apex to apex): `screen_cones`, `screen_count`, `screen_count_unique`,
  `shared_apart`, `shared_together`, `no_other_shared`, `reg_OT`, `regCone_regular`;
* the body is 8/9 of the solid: `body_volume`, `body_fifteen`.

Interiors are read in coordinates, as in #126's Lean: the interior of a cone is the set of points with all cone
coordinates positive (`scone`), the open part of a piece the points with all its coordinates strict (`pieceOpen`).
The five solids are given as data (face planes `N`, `H`; points `Pt`; incidence table `Z`; faces `fv`; centres `cf`):
that they are the regular solids named, and that `Pt 0` is a corner and the other apexes an edge midpoint and a face
centre at it, is read from the coordinates, not a compared statement; the compared statements hold for the data as given.
Not formalised (by hand, see the README): that the interiors in coordinates are the topological interiors for
non-degenerate cones; that any
other corner, edge or face of a solid gives a congruent set (symmetry); that a piece fixes its cone and its apex (the
converse step of Proposition 3, #126); the centre's one kind in Proposition 5 (#126's symmetry argument); Proposition 6 in coordinates other than those of
its proof.
-/

open Finset Matrix MeasureTheory

namespace DictoCornerVariants

/-! ## Polytopes, cones and simplices (any real vector space) -/

section general

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*} {m : ℕ}

/-- The polytope given by its face planes: `ℓ f x ≤ h f` for every face `f`. -/
def poly (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) : Set V := {x | ∀ f, ℓ f x ≤ h f}

/-- The point `A + Σ sᵢ (Xᵢ - A)`. -/
def cpt (A : V) (X : Fin m → V) (s : Fin m → ℝ) : V := A + ∑ i, s i • (X i - A)

/-- The simplex on the apex `A` and the corners `X` (for `m = 3`, the tetrahedron). -/
def tet (A : V) (X : Fin m → V) : Set V :=
  {x | ∃ s : Fin m → ℝ, (∀ i, 0 ≤ s i) ∧ ∑ i, s i ≤ 1 ∧ x = cpt A X s}

/-- The interior of the cone from `A` over `X`, in coordinates: all coordinates positive. -/
def scone (A : V) (X : Fin m → V) : Set V := {x | ∃ s : Fin m → ℝ, (∀ i, 0 < s i) ∧ x = cpt A X s}

/-- The simplex on the corners `X`. -/
def simplex (X : Fin m → V) : Set V :=
  {y | ∃ w : Fin m → ℝ, (∀ i, 0 ≤ w i) ∧ ∑ i, w i = 1 ∧ y = ∑ i, w i • X i}

/-- Its relative interior: all barycentric coordinates positive. -/
def relint (X : Fin m → V) : Set V :=
  {y | ∃ w : Fin m → ℝ, (∀ i, 0 < w i) ∧ ∑ i, w i = 1 ∧ y = ∑ i, w i • X i}

/-- The simplices from a point `A` of the polytope lie in it. -/
theorem tet_subset_poly (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (hA : A ∈ poly ℓ h) (X : Fin m → V)
    (hX : ∀ i, X i ∈ poly ℓ h) : tet A X ⊆ poly ℓ h := by exact CornerVariants.tet_subset_poly ℓ h A hA X hX

/-- **Step 3, cover**: for a bounded polytope (`hbdd`: no ray stays in it), a point `A` of it, and simplices covering
every face not containing `A`, every point `x ≠ A` of the polytope lies in a simplex from `A`. -/
theorem coning_cover [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (hA : A ∈ poly ℓ h)
    (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    {ι : Type*} (X : ι → Fin m → V)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, y ∈ simplex (X k))
    {x : V} (hx : x ∈ poly ℓ h) (hxA : x ≠ A) : ∃ k, x ∈ tet A (X k) := by exact CornerVariants.coning_cover ℓ h A hA hbdd X hcov hx hxA

/-- **Step 3, cover and inclusion**: the polytope is the union of the simplices from `A`. -/
theorem coning_eq_union [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (hA : A ∈ poly ℓ h)
    (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    {ι : Type*} [Nonempty ι] (X : ι → Fin m → V) (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, y ∈ simplex (X k)) :
    poly ℓ h = ⋃ k, tet A (X k) := by exact CornerVariants.coning_eq_union ℓ h A hA hbdd X hX hcov

/-- **Step 3, disjoint interiors**: simplex `X k` lies on the face `fc k`, not containing `A`; simplices of one face have
disjoint relative interiors (`hrel`); no simplex of a face lies on another face not containing `A` (`hnot`). Then no
point has positive coordinates in the cones of two different simplices. -/
theorem coning_disjoint (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) {ι : Type*} (X : ι → Fin m → V) (fc : ι → φ)
    (hm : 0 < m)
    (hfar : ∀ k, ℓ (fc k) A < h (fc k)) (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k))
    (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hnot : ∀ k g, ℓ g A < h g → g ≠ fc k → ∃ i, ℓ g (X k i) < h g)
    (hrel : ∀ k k', fc k = fc k' → ∀ y, y ∈ relint (X k) → y ∈ relint (X k') → k = k')
    {k k' : ι} {x : V} (h1 : x ∈ scone A (X k)) (h2 : x ∈ scone A (X k')) : k = k' := by exact CornerVariants.coning_disjoint ℓ h A X fc hm hfar hon hX hnot hrel h1 h2

/-- **Not flat**: a simplex with affinely independent corners on a face not containing `A` spans a cone from `A` with
independent edges. -/
theorem cone_indep (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (f : φ) (hfar : ℓ f A < h f) (X : Fin m → V)
    (hon : ∀ i, ℓ f (X i) = h f)
    (haff : ∀ w : Fin m → ℝ, ∑ i, w i = 0 → ∑ i, w i • X i = 0 → ∀ i, w i = 0)
    (s : Fin m → ℝ) (hs : ∑ i, s i • (X i - A) = 0) : ∀ i, s i = 0 := by exact CornerVariants.cone_indep ℓ h A f hfar X hon haff s hs

end general

/-! ## The pieces (#126) and Theorem 1 -/

section growth

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*} {ι : Type*}

/-- The point with parameters `s, t, r`. -/
def pt (o a b c : V) (s t r : ℝ) : V := o + s • a + t • b + r • c

/-- The first half of the parallelepiped (#126): the tetrahedron `o, o + 3/2 a, o + 3/2 b, o + 3/2 c` with its three far
corners cut a third of the way along its edges. -/
def half1 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ r ∧ s + t + r ≤ 3 / 2 ∧ s ≤ 1 ∧ t ≤ 1 ∧ r ≤ 1 ∧ x = pt o a b c s t r}

/-- The second half (#126). -/
def half2 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ 3 / 2 ≤ s + t + r ∧ x = pt o a b c s t r}

/-- The lattice vector with integer coordinates `i, j, k`. -/
def latv (a b c : V) (i j k : ℤ) : V := (i : ℝ) • a + (j : ℝ) • b + (k : ℝ) • c

/-- The strict parts of the two halves (#126). -/
def open1 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 < s ∧ s < 1 ∧ 0 < t ∧ t < 1 ∧ 0 < r ∧ r < 1 ∧ s + t + r < 3 / 2 ∧ x = pt o a b c s t r}
def open2 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 < s ∧ s < 1 ∧ 0 < t ∧ t < 1 ∧ 0 < r ∧ r < 1 ∧ 3 / 2 < s + t + r ∧ x = pt o a b c s t r}

/-- The DICTO Heptahedron: the tetrahedron `O, X₁, X₂, X₃` with its three outer corners cut at a third (#126). -/
def cutTet (O X₁ X₂ X₃ : V) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ l₁ + l₂ + l₃ ≤ 1 ∧ l₁ ≤ 2 / 3 ∧ l₂ ≤ 2 / 3 ∧ l₃ ≤ 2 / 3 ∧
    x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

/-- The steps of the cone over `X`: `aᵢ = (2/3)(Xᵢ - A)`. -/
noncomputable def stp (A : V) (X : Fin 3 → V) (i : Fin 3) : V := (2 / 3 : ℝ) • (X i - A)

/-- A piece: its cone `k`, whether it is moved (`true`, a translate of `half1`) or turned (`false`, of `half2`), and its
lattice vector `n ≥ 0`. -/
abbrev Piece (ι : Type*) := ι × Bool × (ℕ × ℕ × ℕ)

/-- The whole shell of a piece: `n₁ + n₂ + n₃` for a moved piece, one more for a turned piece. -/
def shell (p : Piece ι) : ℕ := p.2.2.1 + p.2.2.2.1 + p.2.2.2.2 + (bif p.2.1 then 0 else 1)

/-- The translation of a piece: `Σ nᵢ aᵢ`. -/
noncomputable def lat (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : V :=
  latv (stp A (X p.1) 0) (stp A (X p.1) 1) (stp A (X p.1) 2) p.2.2.1 p.2.2.2.1 p.2.2.2.2

/-- The (closed) piece. -/
def pieceSet (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : Set V :=
  {x | x - lat A X p ∈ (bif p.2.1 then half1 else half2) A (stp A (X p.1) 0) (stp A (X p.1) 1) (stp A (X p.1) 2)}

/-- Its open part (all coordinates strict). -/
def pieceOpen (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : Set V :=
  {x | x - lat A X p ∈ (bif p.2.1 then open1 else open2) A (stp A (X p.1) 0) (stp A (X p.1) 1) (stp A (X p.1) 2)}

/-- **Step 3, first half**: the open part of a piece lies in the interior of its cone. -/
theorem piece_open_scone (A : V) (X : ι → Fin 3 → V) (p : Piece ι) {x : V} (hx : x ∈ pieceOpen A X p) :
    x ∈ scone A (X p.1) := by exact CornerVariants.Plain.piece_open_sconeP A X p hx

/-- **Theorem 1(a)**: if every cone has independent steps and the cones have disjoint interiors, the open parts of two
different pieces never meet. -/
theorem growth_disjoint (A : V) (X : ι → Fin 3 → V)
    (hind : ∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    (hdisj : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k')
    {p p' : Piece ι} {x : V} (h1 : x ∈ pieceOpen A X p) (h2 : x ∈ pieceOpen A X p') : p = p' := by exact CornerVariants.Plain.growth_disjointP A X hind hdisj h1 h2

/-- Every piece has a nonempty open part (so different pieces are different sets). -/
theorem pieceOpen_nonempty (A : V) (X : ι → Fin 3 → V) (p : Piece ι) : (pieceOpen A X p).Nonempty := by exact CornerVariants.Plain.pOpen_nonempty A X p

/-- **Step 4, closed region**: a cone point with `s + t + r ≤ d + 1` lies in a moved piece of whole shell `≤ d` or a
turned piece of whole shell `≤ d`. -/
theorem window_cover_closed (o a b c : V) (d : ℕ) {s t r : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) (hr : 0 ≤ r)
    (hsum : s + t + r ≤ d + 1) :
    (∃ i j k : ℕ, i + j + k ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half1 o a b c) ∨
    (∃ i j k : ℕ, i + j + k + 1 ≤ d ∧ pt o a b c s t r - latv a b c i j k ∈ half2 o a b c) := by exact CornerVariants.window_cover_closed o a b c d hs ht hr hsum

/-- **Theorem 1(b)**: for `p` in the tetrahedron of cone `k` and `0 ≤ μ ≤ 2(d + 1)/3`, the point `A + μ (p - A)` lies in a
piece of cone `k` of whole shell at most `d`. -/
theorem growth_cover (A : V) (X : ι → Fin 3 → V) (d : ℕ) {k : ι} {p : V} (hp : p ∈ tet A (X k)) {μ : ℝ}
    (hμ0 : 0 ≤ μ) (hμ : μ ≤ 2 * (d + 1) / 3) :
    ∃ q : Piece ι, q.1 = k ∧ shell q ≤ d ∧ A + μ • (p - A) ∈ pieceSet A X q := by exact CornerVariants.Plain.growth_coverP A X d hp hμ0 hμ

/-- **Corollary 2** for a bounded polytope `P = poly ℓ h`, any point `A` of `P` and triangles `X k` on the faces not
containing `A` (covering each such face, relative interiors disjoint, corners affinely independent), in a space
spanned by each cone (`hspan`), each face a facet (`hfacet`): the tetrahedra from `A` dissect `P` (union, disjoint cone
interiors), none is flat, the open parts of different pieces never meet, and the filled build of depth `d` contains `P`
scaled by `2(d + 1)/3` about `A`. -/
theorem corollary2 [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    (A : V) (hA : A ∈ poly ℓ h)
    [Nonempty ι] (X : ι → Fin 3 → V) (fc : ι → φ)
    (hfar : ∀ k, ℓ (fc k) A < h (fc k))
    (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k)) (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, fc k = f ∧ y ∈ simplex (X k))
    (hrel : ∀ k k', fc k = fc k' → ∀ y, y ∈ relint (X k) → y ∈ relint (X k') → k = k')
    (haff : ∀ k, ∀ w : Fin 3 → ℝ, ∑ i, w i = 0 → ∑ i, w i • X k i = 0 → ∀ i, w i = 0)
    (hspan : ∀ k, ∀ v : V, ∃ s : Fin 3 → ℝ, v = ∑ i, s i • (X k i - A))
    (hfacet : ∀ f g, ℓ f A < h f → ℓ g A < h g → f ≠ g → ∃ z ∈ poly ℓ h, ℓ f z = h f ∧ ℓ g z < h g) :
    (poly ℓ h = ⋃ k, tet A (X k)) ∧
    (∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k') ∧
    (∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0) ∧
    (∀ (p p' : Piece ι) (x : V), x ∈ pieceOpen A X p → x ∈ pieceOpen A X p' → p = p') ∧
    (∀ (d : ℕ) (y : V), y ∈ poly ℓ h → ∀ μ : ℝ, 0 ≤ μ → μ ≤ 2 * (d + 1) / 3 →
      ∃ q : Piece ι, shell q ≤ d ∧ A + μ • (y - A) ∈ pieceSet A X q) := by exact CornerVariants.Plain.corollary2P ℓ h hbdd A hA X fc hfar hon hX hcov hrel haff hspan hfacet

/-- The conclusions of Corollary 2 for the cones `X` from `A` in `P`: dissection, disjoint cone interiors, no flat cone,
no overlap of pieces, and the cover of `P` scaled by `2(d + 1)/3` about `A` by the filled build of depth `d`. -/
def Cor2 (P : Set V) (A : V) {ι : Type*} (X : ι → Fin 3 → V) : Prop :=
  (P = ⋃ k, tet A (X k)) ∧
  (∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k') ∧
  (∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0) ∧
  (∀ (p p' : Piece ι) (x : V), x ∈ pieceOpen A X p → x ∈ pieceOpen A X p' → p = p') ∧
  (∀ (d : ℕ) (y : V), y ∈ P → ∀ μ : ℝ, 0 ≤ μ → μ ≤ 2 * (d + 1) / 3 →
    ∃ q : Piece ι, shell q ≤ d ∧ A + μ • (y - A) ∈ pieceSet A X q)

end growth

/-! ## The counts (Theorem 1(c), Sections 3 and 4) -/

/-- A pair of pairs read as a triple. -/
def tri (x : Σ _ : ℕ × ℕ, ℕ × ℕ) : ℕ × ℕ × ℕ := (x.1.1, x.2.1, x.2.2)

/-- Lattice vectors `n ≥ 0` with `n₁ + n₂ + n₃ = d`, built as pairs from antidiagonals. -/
def layer (d : ℕ) : Finset (ℕ × ℕ × ℕ) := ((antidiagonal d).sigma (fun p => antidiagonal p.2)).image tri

/-- The turned pieces' lattice vectors in whole shell `d`: sum `d - 1` (none for `d = 0`). -/
def tlayer (d : ℕ) : Finset (ℕ × ℕ × ℕ) := if d = 0 then ∅ else layer (d - 1)

/-- Whole shell `d` of `N` cones: the moved pieces with `Σ nᵢ = d` and the turned pieces with `Σ nᵢ = d - 1`. -/
def shellSet (N d : ℕ) : Finset (Piece (Fin N)) :=
  ((univ : Finset (Fin N)) ×ˢ layer d).image (fun x => (x.1, true, x.2)) ∪
    ((univ : Finset (Fin N)) ×ˢ tlayer d).image (fun x => (x.1, false, x.2))

/-- The filled build of depth `d`: whole shells `0` to `d`. -/
def buildSet (N d : ℕ) : Finset (Piece (Fin N)) := (range (d + 1)).biUnion (shellSet N)

/-- Cones over the faces not containing the apex: `(F - a) t`, `a` the faces at the apex, `t` triangles per face. -/
def cones (F a t : ℕ) : ℕ := (F - a) * t

theorem mem_layer {d : ℕ} {n : ℕ × ℕ × ℕ} : n ∈ layer d ↔ n.1 + n.2.1 + n.2.2 = d := by exact CornerVariants.mem_layer

/-- `(d + 1)(d + 2)/2` moved pieces per cone in whole shell `d`. -/
theorem card_layer (d : ℕ) : (layer d).card = (d + 1) * (d + 2) / 2 := by exact CornerVariants.card_layer d

/-- `d(d + 1)/2` turned pieces per cone in whole shell `d`. -/
theorem card_tlayer (d : ℕ) : (tlayer d).card = d * (d + 1) / 2 := by exact CornerVariants.card_tlayer d

theorem mem_shellSet {N d : ℕ} {p : Piece (Fin N)} : p ∈ shellSet N d ↔ shell p = d := by exact CornerVariants.Plain.mem_pshellSet

/-- Whole shell `d` holds `(d + 1)² N` pieces. -/
theorem card_shellSet (N d : ℕ) : (shellSet N d).card = (d + 1) ^ 2 * N := by exact CornerVariants.Plain.card_pshellSet N d

theorem mem_buildSet {N d : ℕ} {p : Piece (Fin N)} : p ∈ buildSet N d ↔ shell p ≤ d := by exact CornerVariants.Plain.mem_pbuildSet

/-- The filled build of depth `d` holds `N (d + 1)(d + 2)(2d + 3)/6` pieces. -/
theorem card_buildSet (N d : ℕ) : 6 * (buildSet N d).card = N * ((d + 1) * (d + 2) * (2 * d + 3)) := by exact CornerVariants.Plain.card_pbuildSet N d

theorem card_build3 (N : ℕ) : (buildSet N 3).card = 30 * N := by exact CornerVariants.Plain.card_pbuild3 N

theorem card_build1 (N : ℕ) : (buildSet N 1).card = 5 * N := by exact CornerVariants.Plain.card_pbuild1 N

theorem card_body (N : ℕ) : (shellSet N 0).card = N := by exact CornerVariants.Plain.card_pbody N

/-- The cone numbers for D, I, C, T, O: corner, edge midpoint, face centre, centre. -/
theorem cone_table :
    (cones 12 3 5, cones 20 5 1, cones 6 3 4, cones 4 3 1, cones 8 4 1) = (45, 15, 12, 1, 4) ∧
    (cones 12 2 5, cones 20 2 1, cones 6 2 4, cones 4 2 1, cones 8 2 1) = (50, 18, 16, 2, 6) ∧
    (cones 12 1 5, cones 20 1 1, cones 6 1 4, cones 4 1 1, cones 8 1 1) = (55, 19, 20, 3, 7) ∧
    (cones 12 0 5, cones 20 0 1, cones 6 0 4, cones 4 0 1, cones 8 0 1) = (60, 20, 24, 4, 8) := by exact CornerVariants.cone_table

/-- Whole shells 0–3 of the corner variants of D, I, C, T, O. -/
theorem shell_table :
    ((shellSet 45 0).card, (shellSet 45 1).card, (shellSet 45 2).card, (shellSet 45 3).card) = (45, 180, 405, 720) ∧
    ((shellSet 15 0).card, (shellSet 15 1).card, (shellSet 15 2).card, (shellSet 15 3).card) = (15, 60, 135, 240) ∧
    ((shellSet 12 0).card, (shellSet 12 1).card, (shellSet 12 2).card, (shellSet 12 3).card) = (12, 48, 108, 192) ∧
    ((shellSet 1 0).card, (shellSet 1 1).card, (shellSet 1 2).card, (shellSet 1 3).card) = (1, 4, 9, 16) ∧
    ((shellSet 4 0).card, (shellSet 4 1).card, (shellSet 4 2).card, (shellSet 4 3).card) = (4, 16, 36, 64) := by exact CornerVariants.Plain.pshell_table

/-- Filled builds of depth 3 for corner, edge-midpoint and face-centre apexes of D, I, C, T, O. -/
theorem build3_table :
    ((buildSet 45 3).card, (buildSet 15 3).card, (buildSet 12 3).card, (buildSet 1 3).card, (buildSet 4 3).card) =
      (1350, 450, 360, 30, 120) ∧
    ((buildSet 50 3).card, (buildSet 18 3).card, (buildSet 16 3).card, (buildSet 2 3).card, (buildSet 6 3).card) =
      (1500, 540, 480, 60, 180) ∧
    ((buildSet 55 3).card, (buildSet 19 3).card, (buildSet 20 3).card, (buildSet 3 3).card, (buildSet 7 3).card) =
      (1650, 570, 600, 90, 210) := by exact CornerVariants.Plain.pbuild3_table

/-! ## The five solids in exact coordinates -/

abbrev R3 := Fin 3 → ℝ

/-- The dot product with `n`, as a linear form. -/
noncomputable def dotL (n : R3) : R3 →ₗ[ℝ] ℝ where
  toFun x := n 0 * x 0 + n 1 * x 1 + n 2 * x 2
  map_add' x y := by simp only [Pi.add_apply]; ring
  map_smul' r x := by simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring

/-- The solid with outer face normals `N` and heights `H`: `N f · x ≤ H f` for every face `f`. -/
def solid {F : ℕ} (N : Fin F → R3) (H : Fin F → ℝ) : Set R3 := poly (fun f => dotL (N f)) H

section sets

variable {F nP K : ℕ}

/-- The cones of a solid whose faces are split at their centres: a face `f` not containing the point `a` (`Z f a` is
false) and an edge `j` of it. -/
abbrev FanCone (K : ℕ) (Z : Fin F → Fin nP → Bool) (a : Fin nP) := {p : Fin F × Fin K // Z p.1 a = false}

/-- The triangle of the cone: the face centre and the edge `fv f j, fv f (j + 1)` (#126's face split). -/
def fanX [NeZero K] (Z : Fin F → Fin nP → Bool) (Pt : Fin nP → R3) (fv : Fin F → Fin K → Fin nP)
    (cf : Fin F → Fin nP) (a : Fin nP) : FanCone K Z a → Fin 3 → R3 :=
  fun p => ![Pt (cf p.1.1), Pt (fv p.1.1 p.1.2), Pt (fv p.1.1 (p.1.2 + 1))]

/-- The cones of a solid with triangular faces: a face not containing the point `a`. -/
abbrev TriCone (Z : Fin F → Fin nP → Bool) (a : Fin nP) := {f : Fin F // Z f a = false}

def triX (Z : Fin F → Fin nP → Bool) (Pt : Fin nP → R3) (fv : Fin F → Fin 3 → Fin nP) (a : Fin nP) :
    TriCone Z a → Fin 3 → R3 := fun f i => Pt (fv f.1 i)

end sets

/-! Each solid: outer normals `N` and heights `H` of its faces, points `Pt` (corners, face centres, one edge midpoint),
the table `Z f p` (point `p` on the plane of face `f`), the corners `fv f` of each face in cyclic order, the centres
`cf f`, and the apexes `ia` of Section 5 (index 0 unused: the centre). -/
namespace SolidT

/-! The regular tetrahedron with corners (1, 1, 1), (1, −1, −1), (−1, 1, −1), (−1, −1, 1). -/
noncomputable def N : Fin 4 → R3 := ![![1, 1, (-1)], ![1, (-1), 1], ![(-1), 1, 1], ![(-1), (-1), (-1)]]
noncomputable def H : Fin 4 → ℝ := ![1, 1, 1, 1]
noncomputable def Pt : Fin 9 → R3 :=
  ![![1, 1, 1], ![1, (-1), (-1)], ![(-1), 1, (-1)], ![(-1), (-1), 1], ![(1 / 3), (1 / 3), (-1 / 3)],
    ![(1 / 3), (-1 / 3), (1 / 3)], ![(-1 / 3), (1 / 3), (1 / 3)], ![(-1 / 3), (-1 / 3), (-1 / 3)], ![1, 0, 0]]
def Z : Fin 4 → Fin 9 → Bool :=
  ![![true, true, true, false, true, false, false, false, true],
    ![true, true, false, true, false, true, false, false, true],
    ![true, false, true, true, false, false, true, false, false],
    ![false, true, true, true, false, false, false, true, false]]
def fv : Fin 4 → Fin 3 → Fin 9 := ![![0, 1, 2], ![0, 3, 1], ![0, 2, 3], ![1, 3, 2]]
def ia : Fin 4 → Fin 9 := ![0, 0, 8, 4]

/-- **The corner set**: Corollary 2 and Theorem 1 for the cones from the corner `Pt 0`. -/
theorem corner_set : Cor2 (solid N H) (Pt 0) (triX Z Pt fv 0) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidT.corner_set
theorem corner_card : Fintype.card (TriCone Z 0) = 1 := by exact CornerVariants.SolidT.corner_card

/-- **The edge set**: Corollary 2 and Theorem 1 for the cones from the midpoint of an edge at `Pt 0`. -/
theorem edge_set : Cor2 (solid N H) (Pt 8) (triX Z Pt fv 8) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidT.edge_set
theorem edge_card : Fintype.card (TriCone Z 8) = 2 := by exact CornerVariants.SolidT.edge_card

/-- **The face set**: Corollary 2 and Theorem 1 for the cones from the centre of a face at `Pt 0`. -/
theorem face_set : Cor2 (solid N H) (Pt 4) (triX Z Pt fv 4) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidT.face_set
theorem face_card : Fintype.card (TriCone Z 4) = 3 := by exact CornerVariants.SolidT.face_card

end SolidT

namespace SolidC

/-! The cube with corners (±1, ±1, ±1). -/
noncomputable def N : Fin 6 → R3 :=
  ![![4, 0, 0], ![0, 4, 0], ![0, 0, 4], ![0, 0, (-4)], ![0, (-4), 0], ![(-4), 0, 0]]
noncomputable def H : Fin 6 → ℝ := ![4, 4, 4, 4, 4, 4]
noncomputable def Pt : Fin 15 → R3 :=
  ![![1, 1, 1], ![1, 1, (-1)], ![1, (-1), 1], ![1, (-1), (-1)], ![(-1), 1, 1], ![(-1), 1, (-1)], ![(-1), (-1), 1],
    ![(-1), (-1), (-1)], ![1, 0, 0], ![0, 1, 0], ![0, 0, 1], ![0, 0, (-1)], ![0, (-1), 0], ![(-1), 0, 0], ![1, 0, 1]]
def Z : Fin 6 → Fin 15 → Bool :=
  ![![true, true, true, true, false, false, false, false, true, false, false, false, false, false, true],
    ![true, true, false, false, true, true, false, false, false, true, false, false, false, false, false],
    ![true, false, true, false, true, false, true, false, false, false, true, false, false, false, true],
    ![false, true, false, true, false, true, false, true, false, false, false, true, false, false, false],
    ![false, false, true, true, false, false, true, true, false, false, false, false, true, false, false],
    ![false, false, false, false, true, true, true, true, false, false, false, false, false, true, false]]
def fv : Fin 6 → Fin 4 → Fin 15 :=
  ![![0, 2, 3, 1], ![0, 1, 5, 4], ![0, 4, 6, 2], ![1, 3, 7, 5], ![2, 6, 7, 3], ![4, 5, 7, 6]]
def cf : Fin 6 → Fin 15 := ![8, 9, 10, 11, 12, 13]
def ia : Fin 4 → Fin 15 := ![0, 0, 14, 8]

/-- **The corner set**: Corollary 2 and Theorem 1 for the cones from the corner `Pt 0`. -/
theorem corner_set : Cor2 (solid N H) (Pt 0) (fanX Z Pt fv cf 0) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidC.corner_set
theorem corner_card : Fintype.card (FanCone 4 Z 0) = 12 := by exact CornerVariants.SolidC.corner_card

/-- **The edge set**: Corollary 2 and Theorem 1 for the cones from the midpoint of an edge at `Pt 0`. -/
theorem edge_set : Cor2 (solid N H) (Pt 14) (fanX Z Pt fv cf 14) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidC.edge_set
theorem edge_card : Fintype.card (FanCone 4 Z 14) = 16 := by exact CornerVariants.SolidC.edge_card

/-- **The face set**: Corollary 2 and Theorem 1 for the cones from the centre of a face at `Pt 0`. -/
theorem face_set : Cor2 (solid N H) (Pt 8) (fanX Z Pt fv cf 8) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidC.face_set
theorem face_card : Fintype.card (FanCone 4 Z 8) = 20 := by exact CornerVariants.SolidC.face_card

end SolidC

namespace SolidO

/-! The regular octahedron with corners ±eᵢ. -/
noncomputable def N : Fin 8 → R3 :=
  ![![1, 1, 1], ![1, 1, (-1)], ![1, (-1), 1], ![1, (-1), (-1)], ![(-1), 1, 1], ![(-1), 1, (-1)], ![(-1), (-1), 1],
    ![(-1), (-1), (-1)]]
noncomputable def H : Fin 8 → ℝ := ![1, 1, 1, 1, 1, 1, 1, 1]
noncomputable def Pt : Fin 15 → R3 :=
  ![![1, 0, 0], ![(-1), 0, 0], ![0, 1, 0], ![0, (-1), 0], ![0, 0, 1], ![0, 0, (-1)], ![(1 / 3), (1 / 3), (1 / 3)],
    ![(1 / 3), (1 / 3), (-1 / 3)], ![(1 / 3), (-1 / 3), (1 / 3)], ![(1 / 3), (-1 / 3), (-1 / 3)],
    ![(-1 / 3), (1 / 3), (1 / 3)], ![(-1 / 3), (1 / 3), (-1 / 3)], ![(-1 / 3), (-1 / 3), (1 / 3)],
    ![(-1 / 3), (-1 / 3), (-1 / 3)], ![(1 / 2), (1 / 2), 0]]
def Z : Fin 8 → Fin 15 → Bool :=
  ![![true, false, true, false, true, false, true, false, false, false, false, false, false, false, true],
    ![true, false, true, false, false, true, false, true, false, false, false, false, false, false, true],
    ![true, false, false, true, true, false, false, false, true, false, false, false, false, false, false],
    ![true, false, false, true, false, true, false, false, false, true, false, false, false, false, false],
    ![false, true, true, false, true, false, false, false, false, false, true, false, false, false, false],
    ![false, true, true, false, false, true, false, false, false, false, false, true, false, false, false],
    ![false, true, false, true, true, false, false, false, false, false, false, false, true, false, false],
    ![false, true, false, true, false, true, false, false, false, false, false, false, false, true, false]]
def fv : Fin 8 → Fin 3 → Fin 15 :=
  ![![0, 2, 4], ![0, 5, 2], ![0, 4, 3], ![0, 3, 5], ![1, 4, 2], ![1, 2, 5], ![1, 3, 4], ![1, 5, 3]]
def ia : Fin 4 → Fin 15 := ![0, 0, 14, 6]

/-- **The corner set**: Corollary 2 and Theorem 1 for the cones from the corner `Pt 0`. -/
theorem corner_set : Cor2 (solid N H) (Pt 0) (triX Z Pt fv 0) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidO.corner_set
theorem corner_card : Fintype.card (TriCone Z 0) = 4 := by exact CornerVariants.SolidO.corner_card

/-- **The edge set**: Corollary 2 and Theorem 1 for the cones from the midpoint of an edge at `Pt 0`. -/
theorem edge_set : Cor2 (solid N H) (Pt 14) (triX Z Pt fv 14) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidO.edge_set
theorem edge_card : Fintype.card (TriCone Z 14) = 6 := by exact CornerVariants.SolidO.edge_card

/-- **The face set**: Corollary 2 and Theorem 1 for the cones from the centre of a face at `Pt 0`. -/
theorem face_set : Cor2 (solid N H) (Pt 6) (triX Z Pt fv 6) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidO.face_set
theorem face_card : Fintype.card (TriCone Z 6) = 7 := by exact CornerVariants.SolidO.face_card

end SolidO

namespace SolidD

/-! The regular dodecahedron with corners (±1, ±1, ±1) and the cyclic (0, ±φ, ±1/φ), φ the golden ratio. -/
noncomputable def N : Fin 12 → R3 :=
  ![![((5 / 2) + (1 / 2) * √5), ((5 / 2) + (3 / 2) * √5), 0],
    ![((5 / 2) + (3 / 2) * √5), 0, ((5 / 2) + (1 / 2) * √5)],
    ![0, ((5 / 2) + (1 / 2) * √5), ((5 / 2) + (3 / 2) * √5)],
    ![((5 / 2) + (3 / 2) * √5), 0, ((-5 / 2) + (-1 / 2) * √5)],
    ![0, ((5 / 2) + (1 / 2) * √5), ((-5 / 2) + (-3 / 2) * √5)],
    ![((5 / 2) + (1 / 2) * √5), ((-5 / 2) + (-3 / 2) * √5), 0],
    ![0, ((-5 / 2) + (-1 / 2) * √5), ((5 / 2) + (3 / 2) * √5)],
    ![0, ((-5 / 2) + (-1 / 2) * √5), ((-5 / 2) + (-3 / 2) * √5)],
    ![((-5 / 2) + (-1 / 2) * √5), ((5 / 2) + (3 / 2) * √5), 0],
    ![((-5 / 2) + (-3 / 2) * √5), 0, ((5 / 2) + (1 / 2) * √5)],
    ![((-5 / 2) + (-3 / 2) * √5), 0, ((-5 / 2) + (-1 / 2) * √5)],
    ![((-5 / 2) + (-1 / 2) * √5), ((-5 / 2) + (-3 / 2) * √5), 0]]
noncomputable def H : Fin 12 → ℝ :=
  ![(5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5), (5 + 2 * √5)]
noncomputable def Pt : Fin 33 → R3 :=
  ![![1, 1, 1], ![1, 1, (-1)], ![1, (-1), 1], ![1, (-1), (-1)], ![(-1), 1, 1], ![(-1), 1, (-1)], ![(-1), (-1), 1],
    ![(-1), (-1), (-1)], ![0, ((1 / 2) + (1 / 2) * √5), ((-1 / 2) + (1 / 2) * √5)],
    ![((-1 / 2) + (1 / 2) * √5), 0, ((1 / 2) + (1 / 2) * √5)],
    ![((1 / 2) + (1 / 2) * √5), ((-1 / 2) + (1 / 2) * √5), 0],
    ![0, ((1 / 2) + (1 / 2) * √5), ((1 / 2) + (-1 / 2) * √5)],
    ![((-1 / 2) + (1 / 2) * √5), 0, ((-1 / 2) + (-1 / 2) * √5)],
    ![((1 / 2) + (1 / 2) * √5), ((1 / 2) + (-1 / 2) * √5), 0],
    ![0, ((-1 / 2) + (-1 / 2) * √5), ((-1 / 2) + (1 / 2) * √5)],
    ![((1 / 2) + (-1 / 2) * √5), 0, ((1 / 2) + (1 / 2) * √5)],
    ![((-1 / 2) + (-1 / 2) * √5), ((-1 / 2) + (1 / 2) * √5), 0],
    ![0, ((-1 / 2) + (-1 / 2) * √5), ((1 / 2) + (-1 / 2) * √5)],
    ![((1 / 2) + (-1 / 2) * √5), 0, ((-1 / 2) + (-1 / 2) * √5)],
    ![((-1 / 2) + (-1 / 2) * √5), ((1 / 2) + (-1 / 2) * √5), 0],
    ![((1 / 2) + (1 / 10) * √5), ((1 / 2) + (3 / 10) * √5), 0],
    ![((1 / 2) + (3 / 10) * √5), 0, ((1 / 2) + (1 / 10) * √5)],
    ![0, ((1 / 2) + (1 / 10) * √5), ((1 / 2) + (3 / 10) * √5)],
    ![((1 / 2) + (3 / 10) * √5), 0, ((-1 / 2) + (-1 / 10) * √5)],
    ![0, ((1 / 2) + (1 / 10) * √5), ((-1 / 2) + (-3 / 10) * √5)],
    ![((1 / 2) + (1 / 10) * √5), ((-1 / 2) + (-3 / 10) * √5), 0],
    ![0, ((-1 / 2) + (-1 / 10) * √5), ((1 / 2) + (3 / 10) * √5)],
    ![0, ((-1 / 2) + (-1 / 10) * √5), ((-1 / 2) + (-3 / 10) * √5)],
    ![((-1 / 2) + (-1 / 10) * √5), ((1 / 2) + (3 / 10) * √5), 0],
    ![((-1 / 2) + (-3 / 10) * √5), 0, ((1 / 2) + (1 / 10) * √5)],
    ![((-1 / 2) + (-3 / 10) * √5), 0, ((-1 / 2) + (-1 / 10) * √5)],
    ![((-1 / 2) + (-1 / 10) * √5), ((-1 / 2) + (-3 / 10) * √5), 0],
    ![((3 / 4) + (1 / 4) * √5), ((1 / 4) + (1 / 4) * √5), (1 / 2)]]
def Z : Fin 12 → Fin 33 → Bool :=
  ![![true, true, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, true],
    ![true, false, true, false, false, false, false, false, false, true, true, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true],
    ![true, false, false, false, true, false, false, false, true, true, false, false, false, false, false, true, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false],
    ![false, true, false, true, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false],
    ![false, true, false, false, false, true, false, false, false, false, false, true, true, false, false, false, false, false, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false],
    ![false, false, true, true, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false],
    ![false, false, true, false, false, false, true, false, false, true, false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false],
    ![false, false, false, true, false, false, false, true, false, false, false, false, true, false, false, false, false, true, true, false, false, false, false, false, false, false, false, true, false, false, false, false, false],
    ![false, false, false, false, true, true, false, false, true, false, false, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false],
    ![false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false, false, false, false, false, false, false, false, true, false, false, false],
    ![false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, false, false, false, false, false, false, false, true, false, false],
    ![false, false, false, false, false, false, true, true, false, false, false, false, false, false, true, false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, true, false]]
def fv : Fin 12 → Fin 5 → Fin 33 :=
  ![![0, 10, 1, 11, 8], ![0, 9, 2, 13, 10], ![0, 8, 4, 15, 9], ![1, 10, 13, 3, 12], ![1, 12, 18, 5, 11], ![2, 14, 17, 3, 13], ![2, 9, 15, 6, 14], ![3, 17, 7, 18, 12], ![4, 8, 11, 5, 16], ![4, 16, 19, 6, 15], ![5, 18, 7, 19, 16], ![6, 19, 7, 17, 14]]
def cf : Fin 12 → Fin 33 := ![20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31]
def ia : Fin 4 → Fin 33 := ![0, 0, 32, 20]

/-- **The corner set**: Corollary 2 and Theorem 1 for the cones from the corner `Pt 0`. -/
theorem corner_set : Cor2 (solid N H) (Pt 0) (fanX Z Pt fv cf 0) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidD.corner_set
theorem corner_card : Fintype.card (FanCone 5 Z 0) = 45 := by exact CornerVariants.SolidD.corner_card

/-- **The edge set**: Corollary 2 and Theorem 1 for the cones from the midpoint of an edge at `Pt 0`. -/
theorem edge_set : Cor2 (solid N H) (Pt 32) (fanX Z Pt fv cf 32) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidD.edge_set
theorem edge_card : Fintype.card (FanCone 5 Z 32) = 50 := by exact CornerVariants.SolidD.edge_card

/-- **The face set**: Corollary 2 and Theorem 1 for the cones from the centre of a face at `Pt 0`. -/
theorem face_set : Cor2 (solid N H) (Pt 20) (fanX Z Pt fv cf 20) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidD.face_set
theorem face_card : Fintype.card (FanCone 5 Z 20) = 55 := by exact CornerVariants.SolidD.face_card

end SolidD

namespace SolidI

/-! The regular icosahedron with corners the cyclic (0, ±1, ±φ). -/
noncomputable def N : Fin 20 → R3 :=
  ![![((3 / 2) + (1 / 2) * √5), ((3 / 2) + (1 / 2) * √5), ((3 / 2) + (1 / 2) * √5)],
    ![0, (2 + √5), ((1 / 2) + (1 / 2) * √5)], ![((1 / 2) + (1 / 2) * √5), 0, (2 + √5)],
    ![((-1 / 2) + (-1 / 2) * √5), 0, (2 + √5)],
    ![((-3 / 2) + (-1 / 2) * √5), ((3 / 2) + (1 / 2) * √5), ((3 / 2) + (1 / 2) * √5)],
    ![(2 + √5), ((1 / 2) + (1 / 2) * √5), 0], ![0, (2 + √5), ((-1 / 2) + (-1 / 2) * √5)],
    ![((3 / 2) + (1 / 2) * √5), ((3 / 2) + (1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5)],
    ![((3 / 2) + (1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5), ((3 / 2) + (1 / 2) * √5)],
    ![(2 + √5), ((-1 / 2) + (-1 / 2) * √5), 0],
    ![((-3 / 2) + (-1 / 2) * √5), ((3 / 2) + (1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5)],
    ![((1 / 2) + (1 / 2) * √5), 0, ((-2) + (-1) * √5)], ![((-1 / 2) + (-1 / 2) * √5), 0, ((-2) + (-1) * √5)],
    ![0, ((-2) + (-1) * √5), ((1 / 2) + (1 / 2) * √5)],
    ![((3 / 2) + (1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5)],
    ![0, ((-2) + (-1) * √5), ((-1 / 2) + (-1 / 2) * √5)],
    ![((-3 / 2) + (-1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5), ((3 / 2) + (1 / 2) * √5)],
    ![((-2) + (-1) * √5), ((1 / 2) + (1 / 2) * √5), 0], ![((-2) + (-1) * √5), ((-1 / 2) + (-1 / 2) * √5), 0],
    ![((-3 / 2) + (-1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5), ((-3 / 2) + (-1 / 2) * √5)]]
noncomputable def H : Fin 20 → ℝ :=
  ![((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5), ((7 / 2) + (3 / 2) * √5)]
noncomputable def Pt : Fin 33 → R3 :=
  ![![0, 1, ((1 / 2) + (1 / 2) * √5)], ![1, ((1 / 2) + (1 / 2) * √5), 0], ![((1 / 2) + (1 / 2) * √5), 0, 1],
    ![0, 1, ((-1 / 2) + (-1 / 2) * √5)], ![1, ((-1 / 2) + (-1 / 2) * √5), 0],
    ![((-1 / 2) + (-1 / 2) * √5), 0, 1], ![0, (-1), ((1 / 2) + (1 / 2) * √5)],
    ![(-1), ((1 / 2) + (1 / 2) * √5), 0], ![((1 / 2) + (1 / 2) * √5), 0, (-1)],
    ![0, (-1), ((-1 / 2) + (-1 / 2) * √5)], ![(-1), ((-1 / 2) + (-1 / 2) * √5), 0],
    ![((-1 / 2) + (-1 / 2) * √5), 0, (-1)],
    ![((1 / 2) + (1 / 6) * √5), ((1 / 2) + (1 / 6) * √5), ((1 / 2) + (1 / 6) * √5)],
    ![0, ((2 / 3) + (1 / 3) * √5), ((1 / 6) + (1 / 6) * √5)],
    ![((1 / 6) + (1 / 6) * √5), 0, ((2 / 3) + (1 / 3) * √5)],
    ![((-1 / 6) + (-1 / 6) * √5), 0, ((2 / 3) + (1 / 3) * √5)],
    ![((-1 / 2) + (-1 / 6) * √5), ((1 / 2) + (1 / 6) * √5), ((1 / 2) + (1 / 6) * √5)],
    ![((2 / 3) + (1 / 3) * √5), ((1 / 6) + (1 / 6) * √5), 0],
    ![0, ((2 / 3) + (1 / 3) * √5), ((-1 / 6) + (-1 / 6) * √5)],
    ![((1 / 2) + (1 / 6) * √5), ((1 / 2) + (1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5)],
    ![((1 / 2) + (1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5), ((1 / 2) + (1 / 6) * √5)],
    ![((2 / 3) + (1 / 3) * √5), ((-1 / 6) + (-1 / 6) * √5), 0],
    ![((-1 / 2) + (-1 / 6) * √5), ((1 / 2) + (1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5)],
    ![((1 / 6) + (1 / 6) * √5), 0, ((-2 / 3) + (-1 / 3) * √5)],
    ![((-1 / 6) + (-1 / 6) * √5), 0, ((-2 / 3) + (-1 / 3) * √5)],
    ![0, ((-2 / 3) + (-1 / 3) * √5), ((1 / 6) + (1 / 6) * √5)],
    ![((1 / 2) + (1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5)],
    ![0, ((-2 / 3) + (-1 / 3) * √5), ((-1 / 6) + (-1 / 6) * √5)],
    ![((-1 / 2) + (-1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5), ((1 / 2) + (1 / 6) * √5)],
    ![((-2 / 3) + (-1 / 3) * √5), ((1 / 6) + (1 / 6) * √5), 0],
    ![((-2 / 3) + (-1 / 3) * √5), ((-1 / 6) + (-1 / 6) * √5), 0],
    ![((-1 / 2) + (-1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5), ((-1 / 2) + (-1 / 6) * √5)],
    ![((1 / 4) + (1 / 4) * √5), (1 / 2), ((3 / 4) + (1 / 4) * √5)]]
def Z : Fin 20 → Fin 33 → Bool :=
  ![![true, true, true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true],
    ![true, true, false, false, false, false, false, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    ![true, false, true, false, false, false, true, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true],
    ![true, false, false, false, false, true, true, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    ![true, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    ![false, true, true, false, false, false, false, false, true, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    ![false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    ![false, true, false, true, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false],
    ![false, false, true, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false],
    ![false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false],
    ![false, false, false, true, false, false, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, false],
    ![false, false, false, true, false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false],
    ![false, false, false, true, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false],
    ![false, false, false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false],
    ![false, false, false, false, true, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false],
    ![false, false, false, false, true, false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false],
    ![false, false, false, false, false, true, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false],
    ![false, false, false, false, false, true, false, true, false, false, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false],
    ![false, false, false, false, false, true, false, false, false, false, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false],
    ![false, false, false, false, false, false, false, false, false, true, true, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false]]
def fv : Fin 20 → Fin 3 → Fin 33 :=
  ![![0, 2, 1], ![0, 1, 7], ![0, 6, 2], ![0, 5, 6], ![0, 7, 5], ![1, 2, 8], ![1, 3, 7], ![1, 8, 3], ![2, 6, 4], ![2, 4, 8], ![3, 11, 7], ![3, 8, 9], ![3, 9, 11], ![4, 6, 10], ![4, 9, 8], ![4, 10, 9], ![5, 10, 6], ![5, 7, 11], ![5, 11, 10], ![9, 10, 11]]
def ia : Fin 4 → Fin 33 := ![0, 0, 32, 12]

/-- **The corner set**: Corollary 2 and Theorem 1 for the cones from the corner `Pt 0`. -/
theorem corner_set : Cor2 (solid N H) (Pt 0) (triX Z Pt fv 0) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidI.corner_set
theorem corner_card : Fintype.card (TriCone Z 0) = 15 := by exact CornerVariants.SolidI.corner_card

/-- **The edge set**: Corollary 2 and Theorem 1 for the cones from the midpoint of an edge at `Pt 0`. -/
theorem edge_set : Cor2 (solid N H) (Pt 32) (triX Z Pt fv 32) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidI.edge_set
theorem edge_card : Fintype.card (TriCone Z 32) = 18 := by exact CornerVariants.SolidI.edge_card

/-- **The face set**: Corollary 2 and Theorem 1 for the cones from the centre of a face at `Pt 0`. -/
theorem face_set : Cor2 (solid N H) (Pt 12) (triX Z Pt fv 12) := by exact CornerVariants.Plain.pcor2_of CornerVariants.SolidI.face_set
theorem face_card : Fintype.card (TriCone Z 12) = 19 := by exact CornerVariants.SolidI.face_card

end SolidI

/-! ## Kinds: classes of cones under congruence apex to apex (Proposition 3, Section 4, Proposition 5) -/

/-- The six orders of the base. -/
def perm3 : Fin 6 → Fin 3 → Fin 3 := ![![0, 1, 2], ![0, 2, 1], ![1, 0, 2], ![1, 2, 0], ![2, 0, 1], ![2, 1, 0]]

/-- Congruence apex to apex, mirror images together: an orthogonal matrix takes the edges from the apex `A` to the edges
from `A'`, in some order of the base. -/
def ACong (A : R3) (X : Fin 3 → R3) (A' : R3) (X' : Fin 3 → R3) : Prop :=
  ∃ Q : Matrix (Fin 3) (Fin 3) ℝ, Qᵀ * Q = 1 ∧ ∃ s : Fin 6, ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A'

/-- Congruence apex to apex by a rotation, mirror images apart. -/
def PCong (A : R3) (X : Fin 3 → R3) (A' : R3) (X' : Fin 3 → R3) : Prop :=
  ∃ Q : Matrix (Fin 3) (Fin 3) ℝ, Qᵀ * Q = 1 ∧ Q.det = 1 ∧ ∃ s : Fin 6, ∀ i, Q *ᵥ (X i - A) = X' (perm3 s i) - A'

/-- The cones `X` fall into exactly `k` classes of the relation `R`: `k` representatives, every cone related to one, no
two related. -/
def Classes {ι : Type*} (X : ι → Fin 3 → R3) (R : (Fin 3 → R3) → (Fin 3 → R3) → Prop) (k : ℕ) : Prop :=
  ∃ r : Fin k → ι, (∀ c, ∃ j, R (X c) (X (r j))) ∧ ∀ j j', R (X (r j)) (X (r j')) → j = j'

/-- Mirror images together, about the apex `A`. -/
def AC (A : R3) : (Fin 3 → R3) → (Fin 3 → R3) → Prop := fun X X' => ACong A X A X'

/-- Mirror images apart, about the apex `A`. -/
def PC (A : R3) : (Fin 3 → R3) → (Fin 3 → R3) → Prop := fun X X' => PCong A X A X'

/-- **An affine map carries the piece onto the piece** (Proposition 3: cones congruent apex to apex give congruent
pieces). -/
theorem cutTet_map {V W : Type*} [AddCommGroup V] [Module ℝ V] [AddCommGroup W] [Module ℝ W]
    (L : V →ₗ[ℝ] W) (b : W) (O X₁ X₂ X₃ : V) :
    (fun x => L x + b) '' cutTet O X₁ X₂ X₃ = cutTet (L O + b) (L X₁ + b) (L X₂ + b) (L X₃ + b) := by exact CornerVariants.cutTet_map L b O X₁ X₂ X₃

/-- **Proposition 3**: the corner variants of D, I, C, T, O have 9, 3, 2, 1, 1 kinds (15, 3, 4, 1, 1 apart). -/
theorem prop3 :
    (Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) (PC (SolidD.Pt 0)) 15 ∧ Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) (AC (SolidD.Pt 0)) 9) ∧
    (Classes (triX SolidI.Z SolidI.Pt SolidI.fv 0) (PC (SolidI.Pt 0)) 3 ∧ Classes (triX SolidI.Z SolidI.Pt SolidI.fv 0) (AC (SolidI.Pt 0)) 3) ∧
    (Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) (PC (SolidC.Pt 0)) 4 ∧ Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) (AC (SolidC.Pt 0)) 2) ∧
    (Classes (triX SolidT.Z SolidT.Pt SolidT.fv 0) (PC (SolidT.Pt 0)) 1 ∧ Classes (triX SolidT.Z SolidT.Pt SolidT.fv 0) (AC (SolidT.Pt 0)) 1) ∧
    (Classes (triX SolidO.Z SolidO.Pt SolidO.fv 0) (PC (SolidO.Pt 0)) 1 ∧ Classes (triX SolidO.Z SolidO.Pt SolidO.fv 0) (AC (SolidO.Pt 0)) 1)
  := by exact CornerVariants.prop3

/-- **The table of Section 4**: edge midpoint 14, 6, 5, 1, 2 kinds (25, 9, 8, 1, 3 apart); face centre 7, 5, 4, 1, 3 (11, 7, 5, 1, 3). -/
theorem table4 :
    (Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) (PC (SolidD.Pt 32)) 25 ∧ Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) (AC (SolidD.Pt 32)) 14) ∧
    (Classes (triX SolidI.Z SolidI.Pt SolidI.fv 32) (PC (SolidI.Pt 32)) 9 ∧ Classes (triX SolidI.Z SolidI.Pt SolidI.fv 32) (AC (SolidI.Pt 32)) 6) ∧
    (Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) (PC (SolidC.Pt 14)) 8 ∧ Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) (AC (SolidC.Pt 14)) 5) ∧
    (Classes (triX SolidT.Z SolidT.Pt SolidT.fv 8) (PC (SolidT.Pt 8)) 1 ∧ Classes (triX SolidT.Z SolidT.Pt SolidT.fv 8) (AC (SolidT.Pt 8)) 1) ∧
    (Classes (triX SolidO.Z SolidO.Pt SolidO.fv 14) (PC (SolidO.Pt 14)) 3 ∧ Classes (triX SolidO.Z SolidO.Pt SolidO.fv 14) (AC (SolidO.Pt 14)) 2) ∧
    (Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) (PC (SolidD.Pt 20)) 11 ∧ Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) (AC (SolidD.Pt 20)) 7) ∧
    (Classes (triX SolidI.Z SolidI.Pt SolidI.fv 12) (PC (SolidI.Pt 12)) 7 ∧ Classes (triX SolidI.Z SolidI.Pt SolidI.fv 12) (AC (SolidI.Pt 12)) 5) ∧
    (Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) (PC (SolidC.Pt 8)) 5 ∧ Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) (AC (SolidC.Pt 8)) 4) ∧
    (Classes (triX SolidT.Z SolidT.Pt SolidT.fv 4) (PC (SolidT.Pt 4)) 1 ∧ Classes (triX SolidT.Z SolidT.Pt SolidT.fv 4) (AC (SolidT.Pt 4)) 1) ∧
    (Classes (triX SolidO.Z SolidO.Pt SolidO.fv 6) (PC (SolidO.Pt 6)) 3 ∧ Classes (triX SolidO.Z SolidO.Pt SolidO.fv 6) (AC (SolidO.Pt 6)) 3)
  := by exact CornerVariants.table4


/-- The number of classes is determined. -/
theorem classes_unique {ι : Type*} {X : ι → Fin 3 → R3} {A : R3} {k k' : ℕ} (h : Classes X (AC A) k)
    (h' : Classes X (AC A) k') : k = k' := by exact CornerVariants.classes_unique h h'

/-- **Proposition 5** (corner, edge midpoint, face centre): one kind (mirror images together) exactly for T and O from a
corner and for T alone from an edge midpoint and from a face centre. -/
theorem prop5 :
    (∀ k, Classes (triX SolidT.Z SolidT.Pt SolidT.fv 0) (AC (SolidT.Pt 0)) k → k = 1) ∧
    (∀ k, Classes (triX SolidO.Z SolidO.Pt SolidO.fv 0) (AC (SolidO.Pt 0)) k → k = 1) ∧
    (∀ k, Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) (AC (SolidD.Pt 0)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidI.Z SolidI.Pt SolidI.fv 0) (AC (SolidI.Pt 0)) k → k ≠ 1) ∧
    (∀ k, Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) (AC (SolidC.Pt 0)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidT.Z SolidT.Pt SolidT.fv 8) (AC (SolidT.Pt 8)) k → k = 1) ∧
    (∀ k, Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) (AC (SolidD.Pt 32)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidI.Z SolidI.Pt SolidI.fv 32) (AC (SolidI.Pt 32)) k → k ≠ 1) ∧
    (∀ k, Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) (AC (SolidC.Pt 14)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidO.Z SolidO.Pt SolidO.fv 14) (AC (SolidO.Pt 14)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidT.Z SolidT.Pt SolidT.fv 4) (AC (SolidT.Pt 4)) k → k = 1) ∧
    (∀ k, Classes (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) (AC (SolidD.Pt 20)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidI.Z SolidI.Pt SolidI.fv 12) (AC (SolidI.Pt 12)) k → k ≠ 1) ∧
    (∀ k, Classes (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) (AC (SolidC.Pt 8)) k → k ≠ 1) ∧
    (∀ k, Classes (triX SolidO.Z SolidO.Pt SolidO.fv 6) (AC (SolidO.Pt 6)) k → k ≠ 1) := by exact CornerVariants.prop5

/-! ## Check 4 (to whole shell 3) -/

/-- The three statements of Check 4 at depth 3 for the cones `X` from `A` in `P`, with `n` pieces in the filled build:
no two different pieces share an open point, the filled build of depth 3 covers `P` scaled by 8/3 about `A`, and it has
`n` pieces. -/
def Check4 {ι : Type*} [Fintype ι] (P : Set R3) (A : R3) (X : ι → Fin 3 → R3) (n : ℕ) : Prop :=
  (∀ (p p' : Piece ι) (x : R3), x ∈ pieceOpen A X p → x ∈ pieceOpen A X p' → p = p') ∧
  (∀ y ∈ P, ∃ q : Piece ι, shell q ≤ 3 ∧ A + (8 / 3 : ℝ) • (y - A) ∈ pieceSet A X q) ∧
  (buildSet (Fintype.card ι) 3).card = n

theorem check4_T_corner : Check4 (solid SolidT.N SolidT.H) (SolidT.Pt 0) (triX SolidT.Z SolidT.Pt SolidT.fv 0) 30 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_T_corner
theorem check4_T_edge : Check4 (solid SolidT.N SolidT.H) (SolidT.Pt 8) (triX SolidT.Z SolidT.Pt SolidT.fv 8) 60 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_T_edge
theorem check4_T_face : Check4 (solid SolidT.N SolidT.H) (SolidT.Pt 4) (triX SolidT.Z SolidT.Pt SolidT.fv 4) 90 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_T_face
theorem check4_C_corner : Check4 (solid SolidC.N SolidC.H) (SolidC.Pt 0) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0) 360 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_C_corner
theorem check4_C_edge : Check4 (solid SolidC.N SolidC.H) (SolidC.Pt 14) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14) 480 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_C_edge
theorem check4_C_face : Check4 (solid SolidC.N SolidC.H) (SolidC.Pt 8) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8) 600 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_C_face
theorem check4_O_corner : Check4 (solid SolidO.N SolidO.H) (SolidO.Pt 0) (triX SolidO.Z SolidO.Pt SolidO.fv 0) 120 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_O_corner
theorem check4_O_edge : Check4 (solid SolidO.N SolidO.H) (SolidO.Pt 14) (triX SolidO.Z SolidO.Pt SolidO.fv 14) 180 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_O_edge
theorem check4_O_face : Check4 (solid SolidO.N SolidO.H) (SolidO.Pt 6) (triX SolidO.Z SolidO.Pt SolidO.fv 6) 210 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_O_face
theorem check4_D_corner : Check4 (solid SolidD.N SolidD.H) (SolidD.Pt 0) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0) 1350 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_D_corner
theorem check4_D_edge : Check4 (solid SolidD.N SolidD.H) (SolidD.Pt 32) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32) 1500 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_D_edge
theorem check4_D_face : Check4 (solid SolidD.N SolidD.H) (SolidD.Pt 20) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20) 1650 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_D_face
theorem check4_I_corner : Check4 (solid SolidI.N SolidI.H) (SolidI.Pt 0) (triX SolidI.Z SolidI.Pt SolidI.fv 0) 450 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_I_corner
theorem check4_I_edge : Check4 (solid SolidI.N SolidI.H) (SolidI.Pt 32) (triX SolidI.Z SolidI.Pt SolidI.fv 32) 540 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_I_edge
theorem check4_I_face : Check4 (solid SolidI.N SolidI.H) (SolidI.Pt 12) (triX SolidI.Z SolidI.Pt SolidI.fv 12) 570 := by exact CornerVariants.Plain.pcheck4_of CornerVariants.check4_I_face

/-! ## Proposition 6 -/

/-- Squared distance. -/
def sqd (x y : R3) : ℝ := ∑ i, (x i - y i) ^ 2

/-- The point with coordinates `x, y, z`. -/
def P3 (x y z : ℝ) : R3 := ![x, y, z]

/-- The linear part of `g`: `x ↦ -x + (2/3)(x₁ + x₂ + x₃)(1, 1, 1)`. -/
noncomputable def Lg : R3 →ₗ[ℝ] R3 where
  toFun x := fun i => -x i + 2 / 3 * (x 0 + x 1 + x 2)
  map_add' x y := by ext i; simp only [Pi.add_apply]; ring
  map_smul' r x := by ext i; simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring

/-- The translation part of `g`. -/
noncomputable def bg : R3 := fun _ => 2 / 3

/-- The octahedron's cone from the centre (1/3, 1/3, 1/3) of the face `e₁ e₂ e₃` over the opposite face is regular, of
edge √2. -/
theorem octa_cone_regular :
    sqd (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 (-1) 0 0) = 2 ∧ sqd (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 0 (-1) 0) = 2 ∧
    sqd (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 0 0 (-1)) = 2 ∧ sqd (P3 (-1) 0 0) (P3 0 (-1) 0) = 2 ∧
    sqd (P3 (-1) 0 0) (P3 0 0 (-1)) = 2 ∧ sqd (P3 0 (-1) 0) (P3 0 0 (-1)) = 2 := by exact CornerVariants.octa_cone_regular

/-- (1/3, 1/3, 1/3) is the centre of the octahedron's face `e₁ e₂ e₃`, whose edge is √2. -/
theorem octa_face_centre : P3 (1 / 3) (1 / 3) (1 / 3) = (1 / 3 : ℝ) • (P3 1 0 0 + P3 0 1 0 + P3 0 0 1) ∧
    sqd (P3 1 0 0) (P3 0 1 0) = 2 := by exact CornerVariants.octa_face_centre

/-- The tetrahedron (1, 1, 1), e₁, e₂, e₃ is regular, of edge √2 (the tetrahedron's corner cone in the coordinates of
the proof of Proposition 6). -/
theorem tetra_regular :
    sqd (P3 1 1 1) (P3 1 0 0) = 2 ∧ sqd (P3 1 1 1) (P3 0 1 0) = 2 ∧ sqd (P3 1 1 1) (P3 0 0 1) = 2 ∧
    sqd (P3 1 0 0) (P3 0 1 0) = 2 ∧ sqd (P3 1 0 0) (P3 0 0 1) = 2 ∧ sqd (P3 0 1 0) (P3 0 0 1) = 2 := by exact CornerVariants.tetra_regular

/-- **Proposition 6**: the map `g x = Lg x + bg` keeps all distances, takes the apex (1/3, 1/3, 1/3) of the octahedron's
cone to the apex (1, 1, 1) of the tetrahedron's corner cone, and takes the octahedron's piece onto the tetrahedron's. -/
theorem prop6 :
    (∀ x y : R3, sqd (Lg x + bg) (Lg y + bg) = sqd x y) ∧
    Lg (P3 (1 / 3) (1 / 3) (1 / 3)) + bg = P3 1 1 1 ∧
    (fun x => Lg x + bg) '' cutTet (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 (-1) 0 0) (P3 0 (-1) 0) (P3 0 0 (-1)) =
      cutTet (P3 1 1 1) (P3 1 0 0) (P3 0 1 0) (P3 0 0 1) := by exact CornerVariants.prop6

/-! ## Section 5: shapes of cones up to similarity apex to apex -/

/-- A cone: its apex and the three corners of its base. -/
abbrev Cn := R3 × (Fin 3 → R3)

/-- Similarity apex to apex, mirror images together: `M` is an orthogonal matrix times a scale (`Mᵀ M = c · 1`,
`c > 0`) taking the edges from the apex to the edges from the other apex, in some order of the base. -/
def SSim (C C' : Cn) : Prop :=
  ∃ M : Matrix (Fin 3) (Fin 3) ℝ, ∃ c : ℝ, 0 < c ∧ Mᵀ * M = c • (1 : Matrix (Fin 3) (Fin 3) ℝ) ∧
    ∃ s : Fin 6, ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1

/-- Similarity apex to apex by a rotation times a scale, mirror images apart. -/
def PSim (C C' : Cn) : Prop :=
  ∃ M : Matrix (Fin 3) (Fin 3) ℝ, ∃ c : ℝ, 0 < c ∧ Mᵀ * M = c • (1 : Matrix (Fin 3) (Fin 3) ℝ) ∧ 0 < M.det ∧
    ∃ s : Fin 6, ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1

/-- The cones `C` fall into exactly `k` classes of the relation `R`. -/
def SClasses {ι : Type*} (C : ι → Cn) (R : Cn → Cn → Prop) (k : ℕ) : Prop :=
  ∃ r : Fin k → ι, (∀ c, ∃ j, R (C c) (C (r j))) ∧ ∀ j j', R (C (r j)) (C (r j')) → j = j'

section fam

variable {F nP K : ℕ}

/-- The apex: the centre (`a = 0`) or the point `ia a` of the table (corner, edge midpoint, face centre). -/
noncomputable def apx (Pt : Fin nP → R3) (ia : Fin 4 → Fin nP) (a : Fin 4) : R3 := if a = 0 then 0 else Pt (ia a)

/-- The face `f` does not contain the apex `a`. -/
def farB (Z : Fin F → Fin nP → Bool) (ia : Fin 4 → Fin nP) (a : Fin 4) (f : Fin F) : Bool := a == 0 || !Z f (ia a)

/-- The triangles of a face: #126's split (`Sum.inl j`) and the fans from each corner (`Sum.inr (j, i)`, `i + 2 < K`). -/
abbrev Spl (K : ℕ) := Fin K ⊕ (Fin K × Fin K)

def splOK : Spl K → Bool
  | .inl _ => true
  | .inr (_, i) => i.val + 2 < K

/-- The corners (point indices) of a triangle of the face `f`. -/
def splTri [NeZero K] (fv : Fin F → Fin K → Fin nP) (cf : Fin F → Fin nP) (f : Fin F) : Spl K → Fin 3 → Fin nP
  | .inl j => ![cf f, fv f j, fv f (j + 1)]
  | .inr (j, i) => ![fv f j, fv f (j + i + 1), fv f (j + i + 2)]

/-- The cones of a solid with triangular faces: apex, far face. -/
abbrev TIx (Z : Fin F → Fin nP → Bool) (ia : Fin 4 → Fin nP) := {x : Fin 4 × Fin F // farB Z ia x.1 x.2 = true}

noncomputable def tcone (Pt : Fin nP → R3) (Z : Fin F → Fin nP → Bool) (fv : Fin F → Fin 3 → Fin nP)
    (ia : Fin 4 → Fin nP) : TIx Z ia → Cn :=
  fun x => (apx Pt ia x.1.1, fun k => Pt (fv x.1.2 k))

/-- The cones of a solid with square or pentagonal faces: apex, far face, triangle of the face. -/
abbrev FIx (K : ℕ) (Z : Fin F → Fin nP → Bool) (ia : Fin 4 → Fin nP) :=
  {x : Fin 4 × Fin F × Spl K // (farB Z ia x.1 x.2.1 && splOK x.2.2) = true}

noncomputable def fcone [NeZero K] (Pt : Fin nP → R3) (Z : Fin F → Fin nP → Bool) (fv : Fin F → Fin K → Fin nP)
    (cf : Fin F → Fin nP) (ia : Fin 4 → Fin nP) : FIx K Z ia → Cn :=
  fun x => (apx Pt ia x.1.1, fun k => Pt (splTri fv cf x.1.2.1 x.1.2.2 k))

end fam

/-- All cones of the search: the five solids, the four apexes, every face not containing the apex, and for squares and
pentagons #126's split and the fans from each corner. -/
abbrev GIdx := TIx SolidT.Z SolidT.ia ⊕ FIx 4 SolidC.Z SolidC.ia ⊕ TIx SolidO.Z SolidO.ia ⊕ FIx 5 SolidD.Z SolidD.ia ⊕
  TIx SolidI.Z SolidI.ia

noncomputable def gcone : GIdx → Cn :=
  Sum.elim (tcone SolidT.Pt SolidT.Z SolidT.fv SolidT.ia) (Sum.elim (fcone SolidC.Pt SolidC.Z SolidC.fv SolidC.cf SolidC.ia)
    (Sum.elim (tcone SolidO.Pt SolidO.Z SolidO.fv SolidO.ia) (Sum.elim (fcone SolidD.Pt SolidD.Z SolidD.fv SolidD.cf SolidD.ia)
      (tcone SolidI.Pt SolidI.Z SolidI.fv SolidI.ia))))

/-- The solid of a cone: 0 to 4 for T, C, O, D, I. -/
def sol : GIdx → Fin 5 :=
  Sum.elim (fun _ => 0) (Sum.elim (fun _ => 1) (Sum.elim (fun _ => 2) (Sum.elim (fun _ => 3) (fun _ => 4))))

/-- The search has 10, 216, 25, 840, 72 cones in T, C, O, D, I, 1163 in all. -/
theorem screen_cones : Fintype.card (TIx SolidT.Z SolidT.ia) = 10 ∧ Fintype.card (FIx 4 SolidC.Z SolidC.ia) = 216 ∧
    Fintype.card (TIx SolidO.Z SolidO.ia) = 25 ∧ Fintype.card (FIx 5 SolidD.Z SolidD.ia) = 840 ∧
    Fintype.card (TIx SolidI.Z SolidI.ia) = 72 ∧ Fintype.card GIdx = 1163 := by exact CornerVariants.Plain.screen_conesP

/-- The regular tetrahedron with apex at a corner: the tetrahedron's cone from the corner (1, 1, 1). -/
def regCone : Cn := (![1, 1, 1], ![![1, -1, -1], ![-1, -1, 1], ![-1, 1, -1]])

/-- Squared length. -/
def sqn (u : R3) : ℝ := u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2

/-- `regCone` is regular: all six squared edges are 8. -/
theorem regCone_regular : ∀ i, sqn (regCone.2 i - regCone.1) = 8 ∧ sqn (regCone.2 (i + 1) - regCone.2 (i + 2)) = 8 := by exact CornerVariants.Plain.regConeP_regular

/-- **The count of Section 5**: the 1163 cones fall into exactly 223 classes up to similarity with the apex kept apart
and mirror images apart, and 142 with mirror images together. -/
theorem screen_count : SClasses gcone PSim 223 ∧ SClasses gcone SSim 142 := by exact CornerVariants.screen_count

/-- The counts are determined. -/
theorem screen_count_unique : (∀ k, SClasses gcone PSim k → k = 223) ∧ (∀ k, SClasses gcone SSim k → k = 142) := by exact CornerVariants.screen_count_unique

/-- **Exactly one shared shape, mirror images apart**: the regular cone occurs (up to similarity) in two solids, and any
two similar cones of different solids are similar to it. -/
theorem shared_apart :
    (∃ x y : GIdx, sol x ≠ sol y ∧ PSim (gcone x) regCone ∧ PSim (gcone y) regCone) ∧
    ∀ x y : GIdx, sol x ≠ sol y → PSim (gcone x) (gcone y) → PSim (gcone x) regCone ∧ PSim (gcone y) regCone := by exact CornerVariants.Plain.shared_apartP

/-- **The decisive claim**: two similar cones (apex to apex, mirror images together) of different solids are both
similar to the regular cone. -/
theorem no_other_shared (x y : GIdx) (hxy : sol x ≠ sol y) (h : SSim (gcone x) (gcone y)) :
    SSim (gcone x) regCone ∧ SSim (gcone y) regCone := by exact CornerVariants.Plain.no_other_sharedP x y hxy h

/-- **Exactly one shared shape, mirror images together.** -/
theorem shared_together :
    (∃ x y : GIdx, sol x ≠ sol y ∧ SSim (gcone x) regCone ∧ SSim (gcone y) regCone) ∧
    ∀ x y : GIdx, sol x ≠ sol y → SSim (gcone x) (gcone y) → SSim (gcone x) regCone ∧ SSim (gcone y) regCone := by exact CornerVariants.Plain.shared_togetherP

/-- **The regular cone is met by the octahedron's face centre**: the octahedron's cone from the centre `Pt 6` of face 0 over
the opposite face 7 is similar to it, mirror images apart (it is the tetrahedron's corner cone, `regCone`). -/
theorem reg_OT : PSim (SolidO.Pt 6, fun k => SolidO.Pt (SolidO.fv 7 k)) regCone := by exact CornerVariants.Plain.reg_OTP

/-! ## The body is 8/9 of the solid -/

/-- The body: the pieces keeping the apex, one per cone. -/
def body {ι : Type*} (A : R3) (X : ι → Fin 3 → R3) : Set R3 := ⋃ k, cutTet A (X k 0) (X k 1) (X k 2)

/-- **The body is 8/9 of the solid**, for every set satisfying the conclusions of Corollary 2. -/
theorem body_volume {ι : Type*} [Fintype ι] {P : Set R3} {A : R3} {X : ι → Fin 3 → R3} (h : Cor2 P A X) :
    9 * volume (body A X) = 8 * volume P := by exact CornerVariants.Plain.body_volumeP h

theorem body_fifteen :
    9 * volume (body (SolidT.Pt 0) (triX SolidT.Z SolidT.Pt SolidT.fv 0)) = 8 * volume (solid SolidT.N SolidT.H) ∧
    9 * volume (body (SolidT.Pt 8) (triX SolidT.Z SolidT.Pt SolidT.fv 8)) = 8 * volume (solid SolidT.N SolidT.H) ∧
    9 * volume (body (SolidT.Pt 4) (triX SolidT.Z SolidT.Pt SolidT.fv 4)) = 8 * volume (solid SolidT.N SolidT.H) ∧
    9 * volume (body (SolidC.Pt 0) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 0)) = 8 * volume (solid SolidC.N SolidC.H) ∧
    9 * volume (body (SolidC.Pt 14) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 14)) = 8 * volume (solid SolidC.N SolidC.H) ∧
    9 * volume (body (SolidC.Pt 8) (fanX SolidC.Z SolidC.Pt SolidC.fv SolidC.cf 8)) = 8 * volume (solid SolidC.N SolidC.H) ∧
    9 * volume (body (SolidO.Pt 0) (triX SolidO.Z SolidO.Pt SolidO.fv 0)) = 8 * volume (solid SolidO.N SolidO.H) ∧
    9 * volume (body (SolidO.Pt 14) (triX SolidO.Z SolidO.Pt SolidO.fv 14)) = 8 * volume (solid SolidO.N SolidO.H) ∧
    9 * volume (body (SolidO.Pt 6) (triX SolidO.Z SolidO.Pt SolidO.fv 6)) = 8 * volume (solid SolidO.N SolidO.H) ∧
    9 * volume (body (SolidD.Pt 0) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 0)) = 8 * volume (solid SolidD.N SolidD.H) ∧
    9 * volume (body (SolidD.Pt 32) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 32)) = 8 * volume (solid SolidD.N SolidD.H) ∧
    9 * volume (body (SolidD.Pt 20) (fanX SolidD.Z SolidD.Pt SolidD.fv SolidD.cf 20)) = 8 * volume (solid SolidD.N SolidD.H) ∧
    9 * volume (body (SolidI.Pt 0) (triX SolidI.Z SolidI.Pt SolidI.fv 0)) = 8 * volume (solid SolidI.N SolidI.H) ∧
    9 * volume (body (SolidI.Pt 32) (triX SolidI.Z SolidI.Pt SolidI.fv 32)) = 8 * volume (solid SolidI.N SolidI.H) ∧
    9 * volume (body (SolidI.Pt 12) (triX SolidI.Z SolidI.Pt SolidI.fv 12)) = 8 * volume (solid SolidI.N SolidI.H) := by exact CornerVariants.body_fifteen

end DictoCornerVariants
