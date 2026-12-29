import Gaps36CutRat
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the edge graph of a solid from its incidence table; spanning trees

`HasIncidence P I`: `P` is the hull of distinct corners `V i`, with planes `N j` having every corner on the side `≤`, and
`I i j` says exactly which corner lies on which plane. `edgesOf I`: the pairs of corners on two common planes (the edges,
as in `Octahedra.FaceData`). `treeCount n E`: the number of sets of `n - 1` edges of `E` without a cycle, that is, the
number of spanning trees of the graph on `n` vertices with edge list `E` (Federico's "complexity"). The count is by
enumeration in the kernel, not by the matrix-tree theorem.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-- `I` is the corner-face incidence table of the solid `P` -/
def HasIncidence (P : Set Space) {nv nf : ℕ} (I : Fin nv → Fin nf → Bool) : Prop :=
  ∃ (V : Fin nv → Space) (N : Fin nf → Space × ℝ), P = convexHull ℝ (Set.range V) ∧ Function.Injective V ∧
    (∀ i j, inner ℝ (N j).1 (V i) ≤ (N j).2) ∧ (∀ i j, inner ℝ (N j).1 (V i) = (N j).2 ↔ I i j = true)

theorem hasIncidence_of_slack {P : Set Space} {nv nf : ℕ} (V : Fin nv → Space) (N : Fin nf → Space × ℝ)
    (I : Fin nv → Fin nf → Bool) (S : Fin nv → Fin nf → ℝ) (hP : P = convexHull ℝ (Set.range V))
    (hS : ∀ i j, inner ℝ (N j).1 (V i) + S i j = (N j).2 ∧ (if I i j = true then S i j = 0 else 0 < S i j))
    (hrow : ∀ i i', i ≠ i' → ∃ j, I i j ≠ I i' j) : HasIncidence P I := by
  have hval : ∀ i j, I i j = true → inner ℝ (N j).1 (V i) = (N j).2 := by
    intro i j h; have h1 := hS i j; simp only [h, ↓reduceIte] at h1; linarith [h1.1, h1.2]
  have hlt : ∀ i j, I i j = false → inner ℝ (N j).1 (V i) < (N j).2 := by
    intro i j h; have h1 := hS i j; simp only [h, Bool.false_eq_true, ↓reduceIte] at h1; linarith [h1.1, h1.2]
  have hiff : ∀ i j, inner ℝ (N j).1 (V i) = (N j).2 ↔ I i j = true := by
    intro i j; constructor
    · intro h; by_contra hc
      have := hlt i j (by simpa using hc); linarith
    · exact hval i j
  refine ⟨V, N, hP, ?_, ?_, hiff⟩
  · intro i i' h
    by_contra hne
    obtain ⟨j, hj⟩ := hrow i i' hne
    apply hj
    have h1 := hiff i j; have h2 := hiff i' j; rw [h] at h1
    exact Bool.eq_iff_iff.2 (h1.symm.trans h2)
  · intro i j
    cases h : I i j with
    | true => exact (hval i j h).le
    | false => exact (hlt i j h).le

theorem hasIncidence_of_rat {nv nf : ℕ} (V : Fin nv → Q3) (N : Fin nf → Q3 × ℚ) (I : Fin nv → Fin nf → Bool)
    (hS : ∀ i j, if I i j = true then (N j).2 - dotQ (N j).1 (V i) = 0 else 0 < (N j).2 - dotQ (N j).1 (V i))
    (hrow : ∀ i i', i ≠ i' → ∃ j, I i j ≠ I i' j) : HasIncidence (ratHull V) I := by
  refine hasIncidence_of_slack (fun i => toSp (V i)) (fun j => (toSp (N j).1, ((N j).2 : ℝ))) I
    (fun i j => (((N j).2 - dotQ (N j).1 (V i) : ℚ) : ℝ)) rfl ?_ hrow
  intro i j
  refine ⟨by simp only [inner_toSp_toSp36]; push_cast; ring, ?_⟩
  have h := hS i j
  by_cases hI : I i j = true
  · simp only [hI, ↓reduceIte] at h ⊢; exact_mod_cast h
  · simp only [hI] at h ⊢; exact_mod_cast h

/-- the edges: pairs of corners `a < b` on at least two common planes -/
def edgesOf {nv nf : ℕ} (I : Fin nv → Fin nf → Bool) : List (ℕ × ℕ) :=
  (List.finRange nv).flatMap fun a => ((List.finRange nv).filter fun b =>
    decide (a < b) && decide (2 ≤ ((List.finRange nf).filter fun j => I a j && I b j).length)).map fun b => (a.val, b.val)

/-- joining the classes of `a` and `b` in the labelling `l`; `none` if they are already one class (a cycle) -/
def joinLab (l : List ℕ) (e : ℕ × ℕ) : Option (List ℕ) :=
  let x := l.getD e.1 0
  let y := l.getD e.2 0
  if x = y then none else some (l.map fun z => if z = y then x else z)

/-- no cycle among the edges `T` on the vertices `0, …, n - 1` -/
def acyclicB (n : ℕ) (T : List (ℕ × ℕ)) : Bool :=
  (T.foldl (fun o e => o.bind fun l => joinLab l e) (some (List.range n))).isSome

/-- **the number of spanning trees**: the sets of `n - 1` edges without a cycle -/
def treeCount (n : ℕ) (E : List (ℕ × ℕ)) : ℕ := ((E.sublistsLen (n - 1)).filter (acyclicB n)).length

/-- the incidence table of the prism over a hexagon: corners `0..5` below and `6..11` above; planes `0..5` the sides
`(k, k + 1)`, `6` the bottom, `7` the top -/
def hexPrismI : Fin 12 → Fin 8 → Bool := fun i j =>
  if j.val < 6 then decide (i.val % 6 = j.val ∨ i.val % 6 = (j.val + 1) % 6)
  else if j.val = 6 then decide (i.val < 6) else decide (6 ≤ i.val)

theorem hexPrism_edges : (edgesOf hexPrismI).length = 18 := by decide +kernel

/-- control: the triangular prism has 75 spanning trees and the cube 384 (known values) -/
theorem treeCount_controls :
    treeCount 6 [(0, 1), (1, 2), (0, 2), (3, 4), (4, 5), (3, 5), (0, 3), (1, 4), (2, 5)] = 75 ∧
    treeCount 8 [(0, 1), (1, 2), (2, 3), (0, 3), (4, 5), (5, 6), (6, 7), (4, 7), (0, 4), (1, 5), (2, 6), (3, 7)] = 384 := by
  decide +kernel

/-- **the edge graph of the hexagonal prism has 8100 spanning trees** (Part IV, Section 4.1; Federico's F54) -/
theorem hexPrism_treeCount : treeCount 12 (edgesOf hexPrismI) = 8100 := by decide +kernel

/-- adjacency in the edge list -/
def adjB (E : List (ℕ × ℕ)) (a b : ℕ) : Bool := E.contains (a, b) || E.contains (b, a)

/-- one more vertex: every way to send vertex `m.length` to an unused vertex `v` keeping edges and non-edges to the
vertices already sent -/
def autExt (n : ℕ) (E : List (ℕ × ℕ)) (ms : List (List ℕ)) : List (List ℕ) :=
  ms.flatMap fun m => ((List.range n).filter fun v => !m.contains v &&
    (List.range m.length).all fun i => adjB E i m.length == adjB E (m.getD i 0) v).map fun v => m ++ [v]

/-- **the order of the symmetry group of the graph**: the number of one-to-one maps of the `n` vertices keeping edges and
non-edges, built one vertex at a time (Federico's "symmetry") -/
def autCount (n : ℕ) (E : List (ℕ × ℕ)) : ℕ := ((autExt n E)^[n] [[]]).length

/-- control: the triangular prism has 12 symmetries, the cube 48 -/
theorem autCount_controls :
    autCount 6 [(0, 1), (1, 2), (0, 2), (3, 4), (4, 5), (3, 5), (0, 3), (1, 4), (2, 5)] = 12 ∧
    autCount 8 [(0, 1), (1, 2), (2, 3), (0, 3), (4, 5), (5, 6), (6, 7), (4, 7), (0, 4), (1, 5), (2, 6), (3, 7)] = 48 := by
  decide +kernel

theorem hexPrism_autCount : autCount 12 (edgesOf hexPrismI) = 24 := by decide +kernel

end GoldbergRevisited
