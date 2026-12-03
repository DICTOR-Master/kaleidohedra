-- NEGATIVE CONTROL (must FAIL to compile): the global network theorem with every contact of positive area in place of the
-- pentagon contacts. Window pieces of neighbouring cones meet in positive area along small triangles on the wall without
-- their sections sharing a side, so the statement is false; the proof of global_network does not give it.
import DictoHeptahedra

open DictoHeptahedraProof

theorem neg_area (lam : ℕ → ℝ) (hlam : ∀ v, 0 < lam v) (d : ℕ) {P Q : Fin 20 × Tile} (hP : inSkin d P.2)
    (hQ : inSkin d Q.2) (hPQ : P ≠ Q) :
    areaContact (rSolid (bSteps icoData 20 lam) P) (rSolid (bSteps icoData 20 lam) Q) ↔
      lineContact (rSect (bSteps icoData 20 lam) P) (rSect (bSteps icoData 20 lam) Q) := by
  obtain ⟨t, X⟩ := P
  obtain ⟨t', Y⟩ := Q
  exact global_network (ico_closedFan lam hlam) d hP hQ hPQ
