import DictoHeptahedra.Box
open DictoHeptahedra.Families
-- negative control: without convexity, two cubes two apart do not give the cube between; this must fail
theorem wrong {T : Set (Fin 3 → ℤ)} {m p : Fin 3 → ℤ} (hm : m ∈ T) (hp : p ∈ T) (n : Fin 3 → ℤ)
    (hn : ∀ i, min (m i) (p i) ≤ n i ∧ n i ≤ max (m i) (p i)) : n ∈ T := box (by assumption) hm hp n hn
