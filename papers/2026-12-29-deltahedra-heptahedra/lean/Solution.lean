import Mathlib
import DeltahedraHeptahedra.Assembly
import DeltahedraHeptahedra.PieceDehn
import DeltahedraHeptahedra.Plain
import DeltahedraHeptahedra.J13

/-!
# The DICTO Heptahedra of the Deltahedra: the statements, with their proofs

The statements of the Lean entry of *The DICTO Heptahedra of the Deltahedra* (DICTO, draft of 31 December 2026), with
all the definitions they use, stated plainly. Every theorem here is proved in `Solution.lean` (the same definitions
and statements, word for word), from the library `DeltahedraHeptahedra` (with the Dehn Canon in `DehnCanon/`, the
Dehn table in `DehnTable/` and the Lean of paper #126 in `DictoHeptahedra/`).

**Informal statement.** A convex deltahedron is cut from an inner point `O` into `F` tetrahedra (cones over its
faces); each tetrahedron `O, X₁, X₂, X₃` is cut into DICTO heptahedra: the tetrahedron with its three outer corners
cut off a third of the way along the edges. A point of the cone over a face is the triple `t` of whole numbers with
`3 (X − O) = t₁ (X₁ − O) + t₂ (X₂ − O) + t₃ (X₃ − O)`; a moved piece at position `p = (a, b, c)` has ten corners
`2p + o`, a turned piece the ten corners `2p + (2, 2, 2) − o` (`cornersU`, `cornersD`).

1. **Counts** (Theorem 2 of the paper): whole shell `n` holds `F (n + 1)²` pieces (`shell_pieces_count`), the filled
   build of depth `n` holds `F (n + 1)(n + 2)(2n + 3)/6` (`filled_pieces_count`); the corners in one closed cone, on one
   closed wall and on one ray, for the filled build (`corners_formula`, `card_wall1` to `card_wall3`, `card_ray1` to
   `card_ray3`) and for a whole shell (`card_shellCorners`, `card_wallS1` to `card_wallS3`, `card_rayS1` to
   `card_rayS3`).
2. **Inclusion and exclusion** over cones, walls and rays, as a theorem on finite sets (`sum_card_eq_sum_mult`,
   `incl_excl`, `corners_of_counts`), and the corner counts of a build from it, with its hypotheses
   (`filled_corners_count`, `shell_corners_count`, `shell0_corners_count`) and their arithmetic
   (`filled_corners_assembly`, `shell_corners_assembly`, `shell0_corners_assembly`). The hypotheses (the corners of a
   build are covered by the cones as stated) are the geometry of the cones of a convex solid; they are not proved here.
3. **Dehn invariants** (Propositions 5 and 6), with the Dehn invariant `dehnSet` of DICTO's Dehn Canon defined from
   the set alone (Dehn Canon entry, PALOMAR-2026-11-20-000003): every piece of every tetrahedron has Dehn invariant
   zero (`piece_dehn_zero`); equal cuts at `c` give `(1 − 3c) D(T)`, zero only at a third (`equal_cut_dehn`,
   `equal_cut_zero_iff`); the triangular bipyramid J12 is two regular tetrahedra on a common face with Dehn invariant
   twice the tetrahedron's (`bip_eq_union`, `dehnSet_bip`), not zero for any similar copy (`dehnSet_bip_ne_zero`,
   `bip_copy_ne_zero`); the regular tetrahedron, octahedron and icosahedron (`tetra_ne_zero`, `oct_ne_zero`,
   `ico_ne_zero`); the triaugmented triangular prism J51, the convex solid bounded by its 14 face planes, is a convex
   polytope with Dehn invariant 3/2 that of the regular octahedron and −3 that of the regular tetrahedron of the same
   edge, not zero for any similar copy (`isPoly_J51`, `dehnSet_J51`, `dehnSet_J51_tetra`, `dehnSet_J51_ne_zero`,
   `J51_copy_ne_zero`).

**Sources.** M. Dehn, *Math. Ann.* 55 (1901) 465–478; B. Jessen, *Math. Scand.* 22 (1968) 241–256 (the tensor form);
N. W. Johnson, *Canad. J. Math.* 18 (1966) 169–200 (the solids J12, J51); the DICTO heptahedra: DICTO's paper #126.
The definitions of the Dehn invariant are copied, character for character, from the Dehn Canon development; the
others from this entry's library (comments name the files).
-/

namespace DictoDeltahedra

noncomputable section

/-! ## The cone of one face: positions, pieces, corners (from `DeltahedraHeptahedra/Counts.lean`) -/

section Counts

open Finset

abbrev P3 := ℕ × ℕ × ℕ

/-- positions (a, b, c) with a + b + c ≤ k -/
def simplex (k : ℕ) : Finset P3 :=
  ((range (k + 1)) ×ˢ (range (k + 1)) ×ˢ (range (k + 1))).filter (fun p => p.1 + p.2.1 + p.2.2 ≤ k)

/-- positions of the turned pieces: a + b + c ≤ m - 1, written without subtraction -/
def lower (m : ℕ) : Finset P3 := (simplex m).filter (fun p => p.1 + p.2.1 + p.2.2 + 1 ≤ m)

/-- the ten corners of the moved piece (U) at p -/
def cornersU (p : P3) : Finset P3 :=
  {(2 * p.1, 2 * p.2.1, 2 * p.2.2),
   (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1, 2 * p.2.1, 2 * p.2.2 + 2),
   (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2 + 2)}

/-- the ten corners of the turned piece (D) at p: (2,2,2) minus the offsets -/
def cornersD (p : P3) : Finset P3 :=
  {(2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2 + 2),
   (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1 + 2, 2 * p.2.2),
   (2 * p.1, 2 * p.2.1 + 1, 2 * p.2.2 + 2), (2 * p.1, 2 * p.2.1 + 2, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1, 2 * p.2.2 + 2), (2 * p.1 + 2, 2 * p.2.1, 2 * p.2.2 + 1),
   (2 * p.1 + 1, 2 * p.2.1 + 2, 2 * p.2.2), (2 * p.1 + 2, 2 * p.2.1 + 1, 2 * p.2.2)}

/-- all corners of the pyramid with m + 1 layers -/
def pyrCorners (m : ℕ) : Finset P3 := (simplex m).biUnion cornersU ∪ (lower m).biUnion cornersD

/-- positions with a + b + c = n: the moved pieces of whole shell n in one cone -/
def layer (n : ℕ) : Finset P3 := (simplex n).filter (fun p => p.1 + p.2.1 + p.2.2 = n)

/-- positions with a + b + c = n - 1 (written without subtraction): the turned pieces of whole shell n in one cone -/
def layerD (n : ℕ) : Finset P3 := (simplex n).filter (fun p => p.1 + p.2.1 + p.2.2 + 1 = n)

/-- the pieces of whole shell n of a solid with F faces: a face with a moved position or a turned position -/
def shellPieces (F n : ℕ) : Finset (Fin F × (P3 ⊕ P3)) := (univ : Finset (Fin F)) ×ˢ (layer n).disjSum (layerD n)

/-- the pieces of the filled build of depth n of a solid with F faces -/
def filledPieces (F n : ℕ) : Finset (Fin F × (P3 ⊕ P3)) := (univ : Finset (Fin F)) ×ˢ (simplex n).disjSum (lower n)

def wall3 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.2.2 = 0)
def wall1 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.1 = 0)
def wall2 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.2.1 = 0)
def ray1 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.2.1 = 0 ∧ p.2.2 = 0)
def ray2 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.1 = 0 ∧ p.2.2 = 0)
def ray3 (m : ℕ) : Finset P3 := (pyrCorners m).filter (fun p => p.1 = 0 ∧ p.2.1 = 0)

/-- all corners of whole shell n in one cone: moved pieces at a + b + c = n, turned pieces at a + b + c = n - 1 -/
def shellCorners (n : ℕ) : Finset P3 := (layer n).biUnion cornersU ∪ (layerD n).biUnion cornersD

def wallS3 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.2.2 = 0)
def wallS1 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.1 = 0)
def wallS2 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.2.1 = 0)
def rayS1 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.2.1 = 0 ∧ p.2.2 = 0)
def rayS2 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.1 = 0 ∧ p.2.2 = 0)
def rayS3 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun p => p.1 = 0 ∧ p.2.1 = 0)

/-- **Theorem 2 (a): whole shell n of a solid with F triangular faces holds F (n + 1)² pieces.** -/
theorem shell_pieces_count (F n : ℕ) : (shellPieces F n).card = F * (n + 1) ^ 2 := by apply DeltaHepta.shell_pieces_count <;> assumption

/-- **Theorem 2 (b): the filled build of depth n holds F (n + 1)(n + 2)(2n + 3)/6 pieces**, over ℚ. -/
theorem filled_pieces_count (F n : ℕ) :
    ((filledPieces F n).card : ℚ) = F * ((n + 1) * (n + 2) * (2 * n + 3)) / 6 := by apply DeltaHepta.filled_pieces_count <;> assumption

/-- Corners of the filled build in one closed cone (n = m + 1 layers): (4n³ + 27n² + 23n + 6)/6. -/
theorem corners_formula (m : ℕ) :
    6 * (pyrCorners m).card = 4 * (m + 1) ^ 3 + 27 * (m + 1) ^ 2 + 23 * (m + 1) + 6 := by apply HeptaPyr.corners_formula <;> assumption

/-- Corners of the filled build on each closed wall: (n + 2)(3n + 5)/2. -/
theorem card_wall3 (m : ℕ) : 2 * (wall3 m).card = (m + 2) * (3 * m + 5) := by apply DeltaHepta.card_wall3 <;> assumption
theorem card_wall1 (m : ℕ) : 2 * (wall1 m).card = (m + 2) * (3 * m + 5) := by apply DeltaHepta.card_wall1 <;> assumption
theorem card_wall2 (m : ℕ) : 2 * (wall2 m).card = (m + 2) * (3 * m + 5) := by apply DeltaHepta.card_wall2 <;> assumption

/-- Corners of the filled build on each ray: n + 2. -/
theorem card_ray1 (m : ℕ) : (ray1 m).card = m + 2 := by apply DeltaHepta.card_ray1 <;> assumption
theorem card_ray3 (m : ℕ) : (ray3 m).card = m + 2 := by apply DeltaHepta.card_ray3 <;> assumption
theorem card_ray2 (m : ℕ) : (ray2 m).card = m + 2 := by apply DeltaHepta.card_ray2 <;> assumption

/-- Corners of whole shell n in one closed cone: (9n² + 33n + 20)/2. -/
theorem card_shellCorners (n : ℕ) : 2 * (shellCorners n).card = 9 * n ^ 2 + 33 * n + 20 := by apply DeltaHepta.card_shellCorners <;> assumption

/-- Corners of whole shell n on each closed wall: 6n + 5. -/
theorem card_wallS3 (n : ℕ) : (wallS3 n).card = 6 * n + 5 := by apply DeltaHepta.card_wallS3 <;> assumption
theorem card_wallS1 (n : ℕ) : (wallS1 n).card = 6 * n + 5 := by apply DeltaHepta.card_wallS1 <;> assumption
theorem card_wallS2 (n : ℕ) : (wallS2 n).card = 6 * n + 5 := by apply DeltaHepta.card_wallS2 <;> assumption

/-- Corners of whole shell n on each ray: 2. -/
theorem card_rayS1 (n : ℕ) : (rayS1 n).card = 2 := by apply DeltaHepta.card_rayS1 <;> assumption
theorem card_rayS3 (n : ℕ) : (rayS3 n).card = 2 := by apply DeltaHepta.card_rayS3 <;> assumption
theorem card_rayS2 (n : ℕ) : (rayS2 n).card = 2 := by apply DeltaHepta.card_rayS2 <;> assumption

/-- The arithmetic of the corner count of the filled build, F = 2k: F c − E w + V (n + 2) − 1. -/
theorem filled_corners_assembly (k n : ℕ) :
    12 * ((2 * k : ℤ) * (pyrCorners n).card - (3 * k) * (wall3 n).card + (k + 2) * (ray1 n).card - 1)
      = (2 * k) * (8 * n ^ 3 + 51 * n ^ 2 + 85 * n + 42) + 12 * (2 * n + 3) := by apply DeltaHepta.filled_corners_assembly <;> assumption

/-- The arithmetic of the corner count of whole shell n ≥ 1: F c − E w + 2V. -/
theorem shell_corners_assembly (k n : ℕ) :
    2 * ((2 * k : ℤ) * (shellCorners n).card - (3 * k) * (wallS3 n).card + (k + 2) * (rayS1 n).card)
      = (2 * k) * (9 * n ^ 2 + 15 * n + 7) + 8 := by apply DeltaHepta.shell_corners_assembly <;> assumption

/-- The arithmetic of the corner count of whole shell 0 (the body): F c − E w + 2V − 1. -/
theorem shell0_corners_assembly (k : ℕ) :
    2 * ((2 * k : ℤ) * (shellCorners 0).card - (3 * k) * (wallS3 0).card + (k + 2) * (rayS1 0).card - 1)
      = (2 * k) * 7 + 6 := by apply DeltaHepta.shell0_corners_assembly <;> assumption

end Counts

/-! ## Inclusion and exclusion over cones, walls and rays (from `DeltahedraHeptahedra/Assembly.lean`) -/

section InclExcl

open Finset

variable {α ι κ μ : Type*} [DecidableEq α] [Fintype ι] [Fintype κ] [Fintype μ]

/-- Double counting: the sizes of sets inside `X`, summed, count each point of `X` once for every set that holds it. -/
theorem sum_card_eq_sum_mult (X : Finset α) (C : ι → Finset α) (hC : ∀ i, C i ⊆ X) :
    ∑ i, (C i).card = ∑ x ∈ X, (univ.filter fun i => x ∈ C i).card := by apply DeltaHepta.sum_card_eq_sum_mult <;> assumption

/-- **Inclusion and exclusion over cones, walls and rays.** If each point `x ≠ O` of `X` lies in cones, walls and
rays with (cones) − (walls) + (rays) = 1, and `O`, if it is a point of `X`, lies in every cone, wall and ray, then
Σ|C i| − Σ|W j| + Σ|R l| = |X| + (F − E + V − 1)·[O ∈ X], with F, E, V the numbers of cones, walls and rays. -/
theorem incl_excl (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α) (O : α)
    (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hO : O ∈ X → (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l)) :
    (∑ i, ((C i).card : ℤ)) - (∑ j, ((W j).card : ℤ)) + (∑ l, ((R l).card : ℤ))
      = X.card + (if O ∈ X then ((Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ - 1) else 0) := by apply DeltaHepta.incl_excl <;> assumption

/-- **The corner count from the cone, wall and ray counts**: F cones of `c` points, E walls of `w` points, V rays
of `r` points, F − E + V = 2: |X| = F c − E w + V r − [O ∈ X]. -/
theorem corners_of_counts (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α) (O : α)
    (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hO : O ∈ X → (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l))
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    {c w r : ℕ} (hc : ∀ i, (C i).card = c) (hw : ∀ j, (W j).card = w) (hr : ∀ l, (R l).card = r) :
    (X.card : ℤ) = Fintype.card ι * c - Fintype.card κ * w + Fintype.card μ * r - (if O ∈ X then 1 else 0) := by apply DeltaHepta.corners_of_counts <;> assumption

/-- **Theorem 2 (d): corners of the filled build of depth n**: F (8n³ + 51n² + 85n + 42)/12 + 2n + 3, for a solid
with F = |ι| triangular faces, E = |κ| edges, V = |μ| vertices (2E = 3F, F − E + V = 2), when the corners `X` are
covered by the cones as in `corners_of_counts`, each closed cone with as many corners as `pyrCorners n`, each closed
wall as `wall3 n`, each ray as `ray1 n`, and `O` a corner. -/
theorem filled_corners_count (n : ℕ) (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α)
    (O : α) (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hOX : O ∈ X) (hO : (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l))
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    (hEdge : 2 * Fintype.card κ = 3 * Fintype.card ι)
    (hc : ∀ i, (C i).card = (pyrCorners n).card) (hw : ∀ j, (W j).card = (wall3 n).card)
    (hr : ∀ l, (R l).card = (ray1 n).card) :
    (X.card : ℚ) = Fintype.card ι * (8 * n ^ 3 + 51 * n ^ 2 + 85 * n + 42) / 12 + 2 * n + 3 := by exact DeltaHepta.filled_corners_count n X C W R O hC hW hR hloc hOX hO hEuler hEdge hc hw hr

/-- **Theorem 2 (c): corners of whole shell n, n ≥ 1**: F (9n² + 15n + 7)/2 + 4, when the corners `X` are covered
as in `corners_of_counts` by closed cones with as many corners as `shellCorners n`, walls as `wallS3 n`, rays as
`rayS1 n`, and `O` is not a corner. -/
theorem shell_corners_count (n : ℕ) (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α)
    (O : α) (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hOX : O ∉ X)
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    (hEdge : 2 * Fintype.card κ = 3 * Fintype.card ι)
    (hc : ∀ i, (C i).card = (shellCorners n).card) (hw : ∀ j, (W j).card = (wallS3 n).card)
    (hr : ∀ l, (R l).card = (rayS1 n).card) :
    (X.card : ℚ) = Fintype.card ι * (9 * n ^ 2 + 15 * n + 7) / 2 + 4 := by exact DeltaHepta.shell_corners_count n X C W R O hC hW hR hloc hOX hEuler hEdge hc hw hr

/-- **Theorem 2 (c): corners of whole shell 0 (the body)**: 7F/2 + 3, with `O` a corner lying in every cone, wall
and ray. -/
theorem shell0_corners_count (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α)
    (O : α) (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hOX : O ∈ X) (hO : (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l))
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    (hEdge : 2 * Fintype.card κ = 3 * Fintype.card ι)
    (hc : ∀ i, (C i).card = (shellCorners 0).card) (hw : ∀ j, (W j).card = (wallS3 0).card)
    (hr : ∀ l, (R l).card = (rayS1 0).card) :
    (X.card : ℚ) = 7 * Fintype.card ι / 2 + 3 := by exact DeltaHepta.shell0_corners_count X C W R O hC hW hR hloc hOX hO hEuler hEdge hc hw hr

end InclExcl

/-! ## The Dehn invariant of a set (from the Dehn Canon: `DehnCanon1`, `Dehn2Poly`, `Dehn2Local`, `Dehn4Similar`) -/

-- from DehnCanon1.lean
section
open Real TensorProduct

/-- The rational multiples of π, a ℚ-subspace of ℝ. -/
noncomputable def ratPi : Submodule ℚ ℝ := Submodule.span ℚ {π}

/-- Angles modulo rational multiples of π. -/
abbrev Angle := ℝ ⧸ ratPi

/-- Where Dehn invariants live. -/
abbrev DehnSpace := ℝ ⊗[ℚ] Angle

end

-- from Dehn2Poly.lean
section
open scoped RealInnerProductSpace
open Set

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The solution set of a system of linear inequalities `⟪a i, x⟫ ≤ b i`. -/
def sol {ι : Type} (a : ι → E) (b : ι → ℝ) : Set E := {x | ∀ i, ⟪a i, x⟫ ≤ b i}

/-- A convex polytope: a bounded intersection of finitely many closed half-spaces. -/
def IsPoly (P : Set E) : Prop :=
  Bornology.IsBounded P ∧ ∃ (ι : Type) (_ : Fintype ι) (a : ι → E) (b : ι → ℝ), P = sol a b

end

-- from Dehn2Local.lean
section
open scoped RealInnerProductSpace
open Set MeasureTheory Module TensorProduct

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The cone of directions that stay in `P` near the point `x` of `P` (empty when `x ∉ P`). -/
def tcone (P : Set E) (x : E) : Set E := {v | x ∈ P ∧ ∃ t : ℝ, 0 < t ∧ x + t • v ∈ P}

/-- The span of the directions `v` of a cone for which `-v` is in the cone too. -/
def linSpace (T : Set E) : Submodule ℝ E := Submodule.span ℝ {v | v ∈ T ∧ -v ∈ T}

/-- The part of the cone `T` inside the open unit disc of the space perpendicular to `K`. -/
def wedgeSet (T : Set E) (K : Submodule ℝ E) : Set Kᗮ := {w | (w : E) ∈ T ∧ ‖w‖ < 1}

/-- The angle of the cone `T` around the line `K`: 2π × area(T ∩ unit disc of Kᗮ) / area(unit disc of Kᗮ). -/
noncomputable def wedgeAngle (T : Set E) (K : Submodule ℝ E) : ℝ :=
  2 * Real.pi * ((volume (wedgeSet T K)).toReal / (volume (Metric.ball (0 : Kᗮ) 1)).toReal)

/-- The angle class in ℝ/ℚπ of a cone: its angle around `linSpace` when that is a line, else 0. -/
noncomputable def theta (T : Set E) : Angle :=
  if finrank ℝ (linSpace T) = 1 then Submodule.Quotient.mk (wedgeAngle T (linSpace T)) else 0

/-- The dihedral angle class of the set `P` at the point `x` (0 unless `x` is an edge point). -/
noncomputable def edgeAngle (P : Set E) (x : E) : Angle := theta (tcone P x)

/-- **The Dehn invariant of a set**, in ℝ ⊗[ℚ] (ℝ/ℚπ): Σ over angle classes θ of length{edge points with class θ} ⊗ θ. -/
noncomputable def dehnSet (P : Set E) : DehnSpace :=
  ∑ᶠ θ : Angle, (μH[1] {x | edgeAngle P x = θ}).toReal ⊗ₜ[ℚ] θ

end

-- from Dehn4Similar.lean
section
open scoped RealInnerProductSpace Pointwise
open Set MeasureTheory Measure Module TensorProduct

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- `Q` is a similar copy of `P`: `P` scaled by a factor `a > 0` and then moved by an isometry of the space
(rotation, translation, reflection). Any size, any position. -/
def IsSimilarCopy (P Q : Set E) : Prop := ∃ a : ℝ, 0 < a ∧ ∃ g : E ≃ᵃⁱ[ℝ] E, Q = g '' (a • P)

end

/-! ## The piece (from `DictoHeptahedra/Corollary.lean`, `Stars.lean`, `DehnCut.lean`; `DeltahedraHeptahedra/PieceDehn.lean`) -/

section Piece

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The tetrahedron `O, X₁, X₂, X₃` with its three outer corners cut at a third (kept corner `O`). -/
def cutTet (O X₁ X₂ X₃ : V) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ l₁ + l₂ + l₃ ≤ 1 ∧ l₁ ≤ 2 / 3 ∧ l₂ ≤ 2 / 3 ∧ l₃ ≤ 2 / 3 ∧
    x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

/-- The tetrahedron with corners `v, P₁, P₂, P₃`. -/
def tetra (v P₁ P₂ P₃ : V) : Set V :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 ∧ x = v + a • (P₁ - v) + b • (P₂ - v) + c • (P₃ - v)}

/-- The tetrahedron `O, X₁, X₂, X₃` with its outer corners `X₁, X₂, X₃` cut at fractions `c₁, c₂, c₃` by planes parallel
to the opposite faces: barycentric coordinate at `Xᵢ` at most `1 - cᵢ`. -/
def cutTetC (O X₁ X₂ X₃ : V) (c₁ c₂ c₃ : ℝ) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ l₁ + l₂ + l₃ ≤ 1 ∧ l₁ ≤ 1 - c₁ ∧ l₂ ≤ 1 - c₂ ∧ l₃ ≤ 1 - c₃ ∧
    x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

end Piece

section PieceDehn

open Module

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [Fact (finrank ℝ E = 3)]

/-- **Proposition 6 (a): every piece has Dehn invariant zero**: for every tetrahedron `O, X₁, X₂, X₃` (edges from `O`
independent), the piece cut at a third at the three outer corners. -/
theorem piece_dehn_zero (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) :
    dehnSet (cutTet O X₁ X₂ X₃) = 0 := by apply DeltaHepta.piece_dehn_zero <;> assumption

/-- **Proposition 6 (d): equal cuts at `c`** (0 ≤ c ≤ 1/2): the Dehn invariant of the piece is `(1 − 3c)` times that
of the tetrahedron. -/
theorem equal_cut_dehn (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) {c : ℝ}
    (h0 : 0 ≤ c) (h1 : c ≤ 1 / 2) :
    dehnSet (cutTetC O X₁ X₂ X₃ c c c) = (1 - 3 * c) • dehnSet (tetra O X₁ X₂ X₃) := by apply DeltaHepta.equal_cut_dehn <;> assumption

/-- **Equal cuts give zero only at a third**, when the tetrahedron's own Dehn invariant is not zero. -/
theorem equal_cut_zero_iff (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) {c : ℝ}
    (h0 : 0 ≤ c) (h1 : c ≤ 1 / 2) (hT : dehnSet (tetra O X₁ X₂ X₃) ≠ 0) :
    dehnSet (cutTetC O X₁ X₂ X₃ c c c) = 0 ↔ c = 1 / 3 := by apply DeltaHepta.equal_cut_zero_iff <;> assumption

end PieceDehn

/-! ## The solids (from the Dehn Canon: `Dehn2R3`, `Dehn7Octa`, `Dehn7Icosa`; `DeltahedraHeptahedra/Bipyramid.lean`,
`DeltahedraHeptahedra/Plain.lean`) -/

section Solids

open scoped RealInnerProductSpace Pointwise
open Set

abbrev R3 := EuclideanSpace ℝ (Fin 3)

/-- Outward face normals of the regular tetrahedron with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1). -/
def tetN : Fin 4 → R3 := ![!₂[1, 1, 1], !₂[-1, -1, 1], !₂[-1, 1, -1], !₂[1, -1, -1]]

/-- The regular tetrahedron with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1) (edge 2√2). -/
def tetraSet : Set R3 := sol tetN (fun _ => 1)

/-- Outward face normals. -/
noncomputable def octN : Fin 8 → R3 :=
  ![!₂[1, 1, 1],
    !₂[1, 1, (-1)],
    !₂[1, (-1), 1],
    !₂[1, (-1), (-1)],
    !₂[(-1), 1, 1],
    !₂[(-1), 1, (-1)],
    !₂[(-1), (-1), 1],
    !₂[(-1), (-1), (-1)]]

/-- Offsets. -/
noncomputable def octB : Fin 8 → ℝ := ![1, 1, 1, 1, 1, 1, 1, 1]

/-- **The octahedron** |x| + |y| + |z| ≤ 1, as its eight face half-spaces. -/
def octSet : Set R3 := sol octN octB

/-- Outward face normals. -/
noncomputable def icoN : Fin 20 → R3 :=
  ![!₂[2, 2, 2],
    !₂[2, 2, (-2)],
    !₂[2, (-2), 2],
    !₂[2, (-2), (-2)],
    !₂[(-2), 2, 2],
    !₂[(-2), 2, (-2)],
    !₂[(-2), (-2), 2],
    !₂[(-2), (-2), (-2)],
    !₂[0, (1 + √5), (-1 + √5)],
    !₂[0, (1 + √5), (1 - √5)],
    !₂[0, (-1 - √5), (-1 + √5)],
    !₂[0, (-1 - √5), (1 - √5)],
    !₂[(-1 + √5), 0, (1 + √5)],
    !₂[(-1 + √5), 0, (-1 - √5)],
    !₂[(1 - √5), 0, (1 + √5)],
    !₂[(1 - √5), 0, (-1 - √5)],
    !₂[(1 + √5), (-1 + √5), 0],
    !₂[(1 + √5), (1 - √5), 0],
    !₂[(-1 - √5), (-1 + √5), 0],
    !₂[(-1 - √5), (1 - √5), 0]]

/-- Offsets. -/
noncomputable def icoB : Fin 20 → ℝ := ![(6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5)]

/-- **The regular icosahedron**, as its twenty face half-spaces (normals along the corners of a dodecahedron). -/
def icoSet : Set R3 := sol icoN icoB

/-- The vector (1, 1, 1), the outward normal of the common face. -/
def u : R3 := !₂[1, 1, 1]

/-- The six outward normals: three faces of the regular tetrahedron and three of its mirror image. -/
noncomputable def bipN : Fin 6 → R3 :=
  ![tetN 1, tetN 2, tetN 3, tetN 1 + (2 / 3 : ℝ) • u, tetN 2 + (2 / 3 : ℝ) • u, tetN 3 + (2 / 3 : ℝ) • u]

/-- The six right-hand sides. -/
noncomputable def bipB : Fin 6 → ℝ := ![1, 1, 1, 5 / 3, 5 / 3, 5 / 3]

/-- **The triangular bipyramid J12** with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1), (5/3,5/3,5/3). -/
noncomputable def bipSet : Set R3 := sol bipN bipB

/-- **The outward normals of the 14 faces of J51 (edge √2)**, in Cartesian coordinates: the two end triangles; the
four triangles of the pyramid on the face `a₀ = 0`, on `a₁ = 0`, on `a₂ = 0`. -/
noncomputable def j51N : Fin 14 → R3 :=
  ![!₂[0, 0, √2], !₂[0, 0, -√2],
    !₂[√2 + √3, 1 - √6, 0], !₂[√3 - √2, 1 + √6, 0], !₂[√3, 1, 2 * √2], !₂[√3, 1, -(2 * √2)],
    !₂[-(√2 + √3), 1 - √6, 0], !₂[√2 - √3, 1 + √6, 0], !₂[-√3, 1, 2 * √2], !₂[-√3, 1, -(2 * √2)],
    !₂[-(2 * √2), -2, 0], !₂[2 * √2, -2, 0], !₂[0, -2, 2 * √2], !₂[0, -2, -(2 * √2)]]

/-- The offsets of the 14 faces. -/
noncomputable def j51B : Fin 14 → ℝ := ![2, 0, 2 + √6, 2 + √6, 4 + √6, √6, 0, 4, 4, 0, 0, 4, 4, 0]

/-- **The triaugmented triangular prism J51** (edge √2), the solid bounded by its 14 face planes. -/
noncomputable def J51Set : Set R3 := sol j51N j51B


/-- **The outward normals of the 10 faces of the pentagonal bipyramid J13 (edge 4)**: the five faces of the regular
icosahedron `icoSet` round its corner (0, 2, 1 + √5), and their mirror images in the plane of the five neighbours of
that corner. -/
noncomputable def j13N : Fin 10 → R3 :=
  ![!₂[2, 2, 2],
    !₂[(-2), 2, 2],
    !₂[0, (1 + √5), (-1 + √5)],
    !₂[(-1 + √5), 0, (1 + √5)],
    !₂[(1 - √5), 0, (1 + √5)],
    !₂[2, (-((2 / 5) * √5)), (-((6 / 5) * √5))],
    !₂[(-2), (-((2 / 5) * √5)), (-((6 / 5) * √5))],
    !₂[0, (-1 + (3 / 5) * √5), (-3 - (1 / 5) * √5)],
    !₂[(-1 + √5), (-2 - (2 / 5) * √5), (-1 - (1 / 5) * √5)],
    !₂[(1 - √5), (-2 - (2 / 5) * √5), (-1 - (1 / 5) * √5)]]

/-- The offsets of the 10 faces. -/
noncomputable def j13B : Fin 10 → ℝ := ![(6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (6 + 2 * √5), (2 - (2 / 5) * √5), (2 - (2 / 5) * √5), (2 - (2 / 5) * √5), (2 - (2 / 5) * √5), (2 - (2 / 5) * √5)]

/-- **The pentagonal bipyramid J13** (edge 4), the solid bounded by its 10 face planes; corners (0, ±2, 1 + √5),
(±(1 + √5), 0, 2), (±2, 1 + √5, 0) and (0, −2 + 4√5/5, 1 − 3√5/5). -/
def J13Set : Set R3 := sol j13N j13B

/-- **Proposition 5, J12: the triangular bipyramid is the regular tetrahedron with its mirror image in the face
`⟪u, x⟫ = 1`**, the reflection written out. -/
theorem bip_eq_union : bipSet = tetraSet ∪
    (fun x : R3 => (2 / 3 : ℝ) • u + (x - ((2 / 3 : ℝ) * ⟪u, x⟫) • u)) '' tetraSet := by apply DeltaHepta.Plain.bip_eq_union_plain <;> assumption

/-- **Its Dehn invariant is twice the regular tetrahedron's** … -/
theorem dehnSet_bip : dehnSet bipSet = (2 : ℝ) • dehnSet tetraSet := by apply DeltaHepta.Bipyramid.dehnSet_bip <;> assumption

/-- … and not zero … -/
theorem dehnSet_bip_ne_zero : dehnSet bipSet ≠ 0 := by apply DeltaHepta.Bipyramid.dehnSet_bip_ne_zero <;> assumption

/-- … for any similar copy (any size, any position). -/
theorem bip_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy bipSet Q) : dehnSet Q ≠ 0 := by apply DeltaHepta.Bipyramid.bip_copy_ne_zero <;> assumption

/-- Proposition 5, the regular tetrahedron: no similar copy has Dehn invariant zero (Dehn Canon). -/
theorem tetra_ne_zero {Q : Set R3} (h : IsSimilarCopy tetraSet Q) : dehnSet Q ≠ 0 := by apply DeltaHepta.Bipyramid.tetra_ne_zero <;> assumption

/-- Proposition 5, the regular octahedron (Dehn Canon). -/
theorem oct_ne_zero {Q : Set R3} (h : IsSimilarCopy octSet Q) : dehnSet Q ≠ 0 := by apply DeltaHepta.Bipyramid.oct_ne_zero <;> assumption

/-- Proposition 5, the regular icosahedron (Dehn Canon). -/
theorem ico_ne_zero {Q : Set R3} (h : IsSimilarCopy icoSet Q) : dehnSet Q ≠ 0 := by apply DeltaHepta.Bipyramid.ico_ne_zero <;> assumption

/-- **J51 is a convex polytope.** -/
theorem isPoly_J51 : IsPoly J51Set := by apply DeltaHepta.Plain.isPoly_J51Set <;> assumption

/-- **Proposition 5, J51: its Dehn invariant is 3/2 that of the regular octahedron of the same edge** … -/
theorem dehnSet_J51 : dehnSet J51Set = (3 / 2 : ℝ) • dehnSet octSet := by apply DeltaHepta.Plain.dehnSet_J51Set <;> assumption

/-- … that is −3 times that of the regular tetrahedron of the same edge √2 … -/
theorem dehnSet_J51_tetra : dehnSet J51Set = (-3 : ℝ) • dehnSet ((1 / 2 : ℝ) • tetraSet) := by apply DeltaHepta.Plain.dehnSet_J51Set_tetra <;> assumption

/-- … not zero … -/
theorem dehnSet_J51_ne_zero : dehnSet J51Set ≠ 0 := by apply DeltaHepta.Plain.dehnSet_J51Set_ne_zero <;> assumption

/-- … for any similar copy (any size, any position). -/
theorem J51_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy J51Set Q) : dehnSet Q ≠ 0 := by apply DeltaHepta.Plain.J51Set_copy_ne_zero <;> assumption


/-- **J13 is a convex polytope.** -/
theorem isPoly_J13 : IsPoly J13Set := by apply DeltaHepta.J13.isPoly_j13 <;> assumption

open TensorProduct in
/-- **Proposition 5, J13: its Dehn invariant is `4 ⊗ S`**, `S = 5 arccos((4√5 − 5)/15) + 10 arccos(−√5/3)` (Table 2) … -/
theorem dehnSet_J13 : dehnSet J13Set = (4 : ℝ) ⊗ₜ[ℚ]
    (Submodule.Quotient.mk (5 * Real.arccos ((4 * √5 - 5) / 15) + 10 * Real.arccos (-(√5 / 3))) : Angle) := by apply DeltaHepta.J13.dehnSet_J13_table <;> assumption

/-- … not zero … -/
theorem dehnSet_J13_ne_zero : dehnSet J13Set ≠ 0 := by apply DeltaHepta.J13.dehnSet_J13_ne_zero <;> assumption

/-- … for any similar copy (any size, any position). -/
theorem J13_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy J13Set Q) : dehnSet Q ≠ 0 := by apply DeltaHepta.J13.J13_copy_ne_zero <;> assumption

end Solids

end

end DictoDeltahedra
