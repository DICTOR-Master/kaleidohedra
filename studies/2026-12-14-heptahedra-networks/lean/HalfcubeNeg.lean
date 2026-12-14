import DictoHeptahedra.Pieces
open DictoHeptahedraProof DictoNesting DictoHeptahedra.Hulls DictoHeptahedra.Props
-- negative control: the half-cube with the wrong cutting plane x + y + z ≤ 2 must not be provable by the same route
example : convexHull ℝ (Set.range cutCorner) = {x | ∀ i, halfN i ⬝ᵥ x ≤ (![0, 0, 0, 2, 2, 2, 2] : Fin 7 → ℝ) i} :=
  bridge half_two halfN ![0, 0, 0, 2, 2, 2, 2] cutCorner
    (by intro i; funext k; fin_cases i <;> fin_cases k <;> simp [evV, ev, halfA, halfN])
    (by intro i; fin_cases i <;> simp [ev, halfB])
    (by intro j; funext k; fin_cases j <;> fin_cases k <;> simp [cutCorner, Xc, cutPair, evV, ev, halfP])
