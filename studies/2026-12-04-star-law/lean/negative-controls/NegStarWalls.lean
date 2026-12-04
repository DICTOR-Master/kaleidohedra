-- NEGATIVE CONTROL (must FAIL to compile): the close-packed star with one corner (an octahedron corner) removed. Its three
-- inner walls then belong to one corner only, so the kernel evaluates the wall count to false and `decide` fails.
import DictoHeptahedra

open DictoHeptahedraProof

theorem neg_walls : ∀ i : SIdx, ∀ w : Fin 3,
    (Finset.univ.filter (fun j : SIdx => j ≠ (0, fun _ => true, true) ∧ ∃ p q : Fin 3, p ≠ q ∧
      starPt j p = starPt i (w + 1) ∧ starPt j q = starPt i (w + 2))).card = 2 := by
  decide +kernel
