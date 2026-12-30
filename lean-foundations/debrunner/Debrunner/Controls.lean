/-
Controls for `Debrunner.DehnEdges`: the edge reading is not vacuous, and each of its two factors matters.

* The regular tetrahedron of the canon (`tetraSet`, Dehn invariant not zero) has at least one edge in the sense
  of `edges` (`control_tetra_has_edge`); so `edgeCones` is not always empty.
* Dropping the dihedral angles (all set to 0), or the lengths (all set to 0), gives a sum that is zero, which
  differs from the tetrahedron's Dehn invariant (`control_angles_matter`, `control_lengths_matter`).
* Positive control: for the cube of the canon (Dehn invariant zero) the edge sum is zero
  (`control_cube_edge_sum`), as it must be.

With Claude (Anthropic). No `sorry`.
-/
module

public import Debrunner.DehnEdges
public import DehnCanon.Dehn4Similar

@[expose] public section

open DehnCanon.Library

namespace Debrunner

theorem control_tetra_has_edge : (edgeCones tetraSet).Nonempty := by
  by_contra h
  rw [Set.not_nonempty_iff_eq_empty] at h
  apply dehnSet_tetra_ne_zero
  rw [dehnSet_eq_sum_edgeCones isPoly_tetra]
  apply Finset.sum_eq_zero
  intro T hT
  rw [Set.Finite.mem_toFinset, h] at hT
  exact absurd hT (Set.notMem_empty T)

theorem control_tetra_edges_nonempty : (edges tetraSet).Nonempty :=
  control_tetra_has_edge.image _

theorem control_angles_matter :
    dehnSet tetraSet ≠ ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm (edgeLength e) 0 := by
  have h0 : ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm (edgeLength e) 0 = 0 := by
    apply Finset.sum_eq_zero; intro e _
    have := edgeTerm_rat (edgeLength e) 0
    rwa [Rat.cast_zero, zero_mul] at this
  rw [h0]; exact dehnSet_tetra_ne_zero

theorem control_lengths_matter :
    dehnSet tetraSet ≠ ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm 0 (edgeDihedral tetraSet e) := by
  have h0 : ∑ e ∈ (edges_finite isPoly_tetra).toFinset, edgeTerm 0 (edgeDihedral tetraSet e) = 0 := by
    apply Finset.sum_eq_zero; intro e _
    exact TensorProduct.zero_tmul _ _
  rw [h0]; exact dehnSet_tetra_ne_zero

theorem control_cube_edge_sum :
    ∑ e ∈ (edges_finite (isPoly_cube 1)).toFinset, edgeTerm (edgeLength e) (edgeDihedral (cubeSet 1) e) = 0 := by
  rw [← dehnSet_eq_sum_edges (isPoly_cube 1)]
  exact dehnSet_cube 1 one_pos

end Debrunner
