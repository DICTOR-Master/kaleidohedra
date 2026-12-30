/-
The heptahedra of the deltahedra: the four count formulas, and the inclusion-exclusion step of the corner count
(30 Dec 2026).

`Counts` proves, as cardinalities of explicit finite sets of triples of whole numbers, the counts in one closed cone
(`HeptaPyr.corners_formula`, `DeltaHepta.card_shellCorners`), on one closed wall (`card_wall3`, `card_wallS3`, and the
other two walls) and on one ray (`card_ray1`, `card_rayS1`, and the other two rays). This file adds:

* `incl_excl`: the inclusion-exclusion as a theorem about finite sets. A finite set `X` (the corners of a build) is
  covered by sets `C i` (cones), with sets `W j` (walls) and `R l` (rays) inside it. If every point other than `O`
  lies in cones, walls and rays with (number of cones) − (number of walls) + (number of rays) = 1, and `O`, when it
  is in `X`, lies in all of them, then Σ|C i| − Σ|W j| + Σ|R l| = |X| + F − E + V − 1 when `O ∈ X`, and = |X| when
  not.
* `corners_of_counts`: with F cones of c points, E walls of w points, V rays of r points and F − E + V = 2:
  |X| = F c − E w + V r − [O ∈ X].
* the four count formulas of Theorem 2, over ℕ and ℚ: `shell_pieces_count`, `filled_pieces_count` (pieces), and
  `filled_corners_count`, `shell_corners_count`, `shell0_corners_count` (corners), for a solid with F triangular
  faces, E edges and V vertices, 2E = 3F, F − E + V = 2.

What the corner theorems assume and is not formalised (the geometry of the cones of a convex solid, by hand in the
paper, Section 6): that the corners of the build are the union of the corner sets of the F closed cones, each in
bijection with the triples of `Counts` (`pyrCorners n` for the filled build, `shellCorners n` for a whole shell),
the closed walls and rays likewise with `wall3 n`, `ray1 n` (`wallS3 n`, `rayS1 n`); and the local condition: a
corner inside a cone lies in one cone and in no wall or ray, a corner inside a wall in two cones and one wall, a
corner on a ray other than `O` in as many cones as walls and in one ray, and `O` in all cones, walls and rays.
These are the hypotheses `hC`, `hW`, `hR`, `hcover`, `hloc`, `hO` and the card hypotheses below.
With Claude (Anthropic).
-/
import DeltahedraHeptahedra.Counts

open Finset

namespace DeltaHepta

section InclExcl

variable {α ι κ μ : Type*} [DecidableEq α] [Fintype ι] [Fintype κ] [Fintype μ]

/-- Double counting: the sizes of sets inside `X`, summed, count each point of `X` once for every set that holds it. -/
theorem sum_card_eq_sum_mult (X : Finset α) (C : ι → Finset α) (hC : ∀ i, C i ⊆ X) :
    ∑ i, (C i).card = ∑ x ∈ X, (univ.filter fun i => x ∈ C i).card := by
  have h1 : ∀ i, (C i).card = ∑ x ∈ X, if x ∈ C i then 1 else 0 := by
    intro i
    rw [← Finset.card_filter]
    congr 1
    ext x
    simp only [mem_filter]
    exact ⟨fun h => ⟨hC i h, h⟩, fun h => h.2⟩
  rw [Finset.sum_congr rfl (fun i _ => h1 i), Finset.sum_comm]
  refine Finset.sum_congr rfl (fun x _ => ?_)
  rw [Finset.card_filter]

/-- **Inclusion-exclusion over cones, walls and rays.** If each point `x ≠ O` of `X` lies in cones, walls and rays
with (cones) − (walls) + (rays) = 1, and `O`, if it is a point of `X`, lies in every cone, wall and ray, then
Σ|C i| − Σ|W j| + Σ|R l| = |X| + (F − E + V − 1)·[O ∈ X], with F, E, V the numbers of cones, walls and rays. -/
theorem incl_excl (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α) (O : α)
    (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hO : O ∈ X → (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l)) :
    (∑ i, ((C i).card : ℤ)) - (∑ j, ((W j).card : ℤ)) + (∑ l, ((R l).card : ℤ))
      = X.card + (if O ∈ X then ((Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ - 1) else 0) := by
  have eC := sum_card_eq_sum_mult X C hC
  have eW := sum_card_eq_sum_mult X W hW
  have eR := sum_card_eq_sum_mult X R hR
  have cC : (∑ i, ((C i).card : ℤ)) = ∑ x ∈ X, ((univ.filter fun i => x ∈ C i).card : ℤ) := by exact_mod_cast eC
  have cW : (∑ j, ((W j).card : ℤ)) = ∑ x ∈ X, ((univ.filter fun j => x ∈ W j).card : ℤ) := by exact_mod_cast eW
  have cR : (∑ l, ((R l).card : ℤ)) = ∑ x ∈ X, ((univ.filter fun l => x ∈ R l).card : ℤ) := by exact_mod_cast eR
  rw [cC, cW, cR, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  set K : ℤ := (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ - 1
  have hpt : ∀ x ∈ X, ((univ.filter fun i => x ∈ C i).card : ℤ) - (univ.filter fun j => x ∈ W j).card
      + (univ.filter fun l => x ∈ R l).card = 1 + (if x = O then K else 0) := by
    intro x hx
    by_cases hxO : x = O
    · subst hxO
      obtain ⟨h1, h2, h3⟩ := hO hx
      have f1 : (univ.filter fun i => x ∈ C i) = univ := by ext i; simp [h1 i]
      have f2 : (univ.filter fun j => x ∈ W j) = univ := by ext j; simp [h2 j]
      have f3 : (univ.filter fun l => x ∈ R l) = univ := by ext l; simp [h3 l]
      rw [f1, f2, f3, ite_eq_left rfl, card_univ, card_univ, card_univ]
      ring
    · rw [hloc x hx hxO, ite_eq_right hxO]; ring
  rw [Finset.sum_congr rfl hpt, Finset.sum_add_distrib, Finset.sum_ite_eq' X O (fun _ => K)]
  simp

/-- **The corner count from the cone, wall and ray counts**: F cones of `c` points, E walls of `w` points, V rays
of `r` points, F − E + V = 2: |X| = F c − E w + V r − [O ∈ X]. -/
theorem corners_of_counts (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α) (O : α)
    (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hO : O ∈ X → (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l))
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    {c w r : ℕ} (hc : ∀ i, (C i).card = c) (hw : ∀ j, (W j).card = w) (hr : ∀ l, (R l).card = r) :
    (X.card : ℤ) = Fintype.card ι * c - Fintype.card κ * w + Fintype.card μ * r - (if O ∈ X then 1 else 0) := by
  have h := incl_excl X C W R O hC hW hR hloc hO
  simp only [hc, hw, hr, Finset.sum_const, card_univ, nsmul_eq_mul] at h
  split_ifs at h ⊢ with hOX
  · linarith
  · linarith

end InclExcl

/-! ### The four count formulas of Theorem 2 -/

/-- **(a) Pieces of whole shell n**: F (n + 1)², over ℕ; for the f faces of one shape, f (n + 1)². -/
theorem shell_pieces_count (F n : ℕ) : (shellPieces F n).card = F * (n + 1) ^ 2 := shell_pieces F n

/-- **(b) Pieces of the filled build of depth n**: F (n + 1)(n + 2)(2n + 3)/6, over ℚ. -/
theorem filled_pieces_count (F n : ℕ) :
    ((filledPieces F n).card : ℚ) = F * ((n + 1) * (n + 2) * (2 * n + 3)) / 6 := by
  have h := filled_pieces F n
  have h' : (6 : ℚ) * (filledPieces F n).card = F * ((n + 1) * (n + 2) * (2 * n + 3)) := by exact_mod_cast h
  linarith

section Corners

variable {α ι κ μ : Type*} [DecidableEq α] [Fintype ι] [Fintype κ] [Fintype μ]

/-- **(d) Corners of the filled build of depth n**: F (8n³ + 51n² + 85n + 42)/12 + 2n + 3, for a solid with
F = |ι| triangular faces, E = |κ| edges, V = |μ| vertices (2E = 3F, F − E + V = 2), when the corners `X` are
covered by the cones as in `corners_of_counts`, each closed cone with as many corners as `pyrCorners n`, each closed
wall as `wall3 n`, each ray as `ray1 n`, and `O` a corner. -/
theorem filled_corners_count (n : ℕ) (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α)
    (O : α) (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hOX : O ∈ X) (hO : (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l))
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    (hEdge : 2 * Fintype.card κ = 3 * Fintype.card ι)
    (hc : ∀ i, (C i).card = (HeptaPyr.pyrCorners n).card) (hw : ∀ j, (W j).card = (wall3 n).card)
    (hr : ∀ l, (R l).card = (ray1 n).card) :
    (X.card : ℚ) = Fintype.card ι * (8 * n ^ 3 + 51 * n ^ 2 + 85 * n + 42) / 12 + 2 * n + 3 := by
  have h := corners_of_counts X C W R O hC hW hR hloc (fun _ => hO) hEuler hc hw hr
  rw [ite_eq_left hOX] at h
  have hq : (X.card : ℚ) = Fintype.card ι * ((HeptaPyr.pyrCorners n).card : ℚ) - Fintype.card κ * (wall3 n).card
      + Fintype.card μ * (ray1 n).card - 1 := by exact_mod_cast h
  have e1 : (6 : ℚ) * (HeptaPyr.pyrCorners n).card = 4 * (n + 1) ^ 3 + 27 * (n + 1) ^ 2 + 23 * (n + 1) + 6 := by
    exact_mod_cast HeptaPyr.corners_formula n
  have e2 : (2 : ℚ) * (wall3 n).card = (n + 2) * (3 * n + 5) := by exact_mod_cast card_wall3 n
  have e3 : ((ray1 n).card : ℚ) = n + 2 := by exact_mod_cast card_ray1 n
  have eE : (2 : ℚ) * Fintype.card κ = 3 * Fintype.card ι := by exact_mod_cast hEdge
  have eV : (Fintype.card ι : ℚ) - Fintype.card κ + Fintype.card μ = 2 := by exact_mod_cast hEuler
  have hκ : (Fintype.card κ : ℚ) = 3 / 2 * Fintype.card ι := by linarith
  have hμ : (Fintype.card μ : ℚ) = Fintype.card ι / 2 + 2 := by linarith
  have hc' : ((HeptaPyr.pyrCorners n).card : ℚ) = (4 * (n + 1) ^ 3 + 27 * (n + 1) ^ 2 + 23 * (n + 1) + 6) / 6 := by
    linarith
  have hw' : ((wall3 n).card : ℚ) = (n + 2) * (3 * n + 5) / 2 := by linarith
  rw [hq, hκ, hμ, hc', hw', e3]
  ring

/-- **(c) Corners of whole shell n, n ≥ 1**: F (9n² + 15n + 7)/2 + 4, when the corners `X` are covered as in
`corners_of_counts` by closed cones with as many corners as `shellCorners n`, walls as `wallS3 n`, rays as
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
    (X.card : ℚ) = Fintype.card ι * (9 * n ^ 2 + 15 * n + 7) / 2 + 4 := by
  have h := corners_of_counts X C W R O hC hW hR hloc (fun h => absurd h hOX) hEuler hc hw hr
  rw [ite_eq_right hOX] at h
  have hq : (X.card : ℚ) = Fintype.card ι * ((shellCorners n).card : ℚ) - Fintype.card κ * (wallS3 n).card
      + Fintype.card μ * (rayS1 n).card - 0 := by exact_mod_cast h
  have e1 : (2 : ℚ) * (shellCorners n).card = 9 * n ^ 2 + 33 * n + 20 := by exact_mod_cast card_shellCorners n
  have e2 : ((wallS3 n).card : ℚ) = 6 * n + 5 := by exact_mod_cast card_wallS3 n
  have e3 : ((rayS1 n).card : ℚ) = 2 := by exact_mod_cast card_rayS1 n
  have eE : (2 : ℚ) * Fintype.card κ = 3 * Fintype.card ι := by exact_mod_cast hEdge
  have eV : (Fintype.card ι : ℚ) - Fintype.card κ + Fintype.card μ = 2 := by exact_mod_cast hEuler
  have hκ : (Fintype.card κ : ℚ) = 3 / 2 * Fintype.card ι := by linarith
  have hμ : (Fintype.card μ : ℚ) = Fintype.card ι / 2 + 2 := by linarith
  have hc' : ((shellCorners n).card : ℚ) = (9 * n ^ 2 + 33 * n + 20) / 2 := by linarith
  rw [hq, hκ, hμ, hc', e2, e3]
  ring

/-- **(c) Corners of whole shell 0 (the body)**: 7F/2 + 3, with `O` a corner lying in every cone, wall and ray. -/
theorem shell0_corners_count (X : Finset α) (C : ι → Finset α) (W : κ → Finset α) (R : μ → Finset α)
    (O : α) (hC : ∀ i, C i ⊆ X) (hW : ∀ j, W j ⊆ X) (hR : ∀ l, R l ⊆ X)
    (hloc : ∀ x ∈ X, x ≠ O → ((univ.filter fun i => x ∈ C i).card : ℤ)
      - (univ.filter fun j => x ∈ W j).card + (univ.filter fun l => x ∈ R l).card = 1)
    (hOX : O ∈ X) (hO : (∀ i, O ∈ C i) ∧ (∀ j, O ∈ W j) ∧ (∀ l, O ∈ R l))
    (hEuler : (Fintype.card ι : ℤ) - Fintype.card κ + Fintype.card μ = 2)
    (hEdge : 2 * Fintype.card κ = 3 * Fintype.card ι)
    (hc : ∀ i, (C i).card = (shellCorners 0).card) (hw : ∀ j, (W j).card = (wallS3 0).card)
    (hr : ∀ l, (R l).card = (rayS1 0).card) :
    (X.card : ℚ) = 7 * Fintype.card ι / 2 + 3 := by
  have h := corners_of_counts X C W R O hC hW hR hloc (fun _ => hO) hEuler hc hw hr
  rw [ite_eq_left hOX] at h
  have hq : (X.card : ℚ) = Fintype.card ι * ((shellCorners 0).card : ℚ) - Fintype.card κ * (wallS3 0).card
      + Fintype.card μ * (rayS1 0).card - 1 := by exact_mod_cast h
  have e1 : (2 : ℚ) * (shellCorners 0).card = 9 * ((0 : ℕ) : ℚ) ^ 2 + 33 * ((0 : ℕ) : ℚ) + 20 := by
    exact_mod_cast card_shellCorners 0
  have e2 : ((wallS3 0).card : ℚ) = 6 * ((0 : ℕ) : ℚ) + 5 := by exact_mod_cast card_wallS3 0
  push_cast at e1 e2
  have e3 : ((rayS1 0).card : ℚ) = 2 := by exact_mod_cast card_rayS1 0
  have eE : (2 : ℚ) * Fintype.card κ = 3 * Fintype.card ι := by exact_mod_cast hEdge
  have eV : (Fintype.card ι : ℚ) - Fintype.card κ + Fintype.card μ = 2 := by exact_mod_cast hEuler
  have hκ : (Fintype.card κ : ℚ) = 3 / 2 * Fintype.card ι := by linarith
  have hμ : (Fintype.card μ : ℚ) = Fintype.card ι / 2 + 2 := by linarith
  have hc' : ((shellCorners 0).card : ℚ) = 10 := by linarith
  rw [hq, hκ, hμ, hc', e2, e3]
  ring

end Corners

end DeltaHepta
