import DictoHeptahedra.Families
open DictoHeptahedra.Families
-- negative control: without "at least two pieces" the single heptahedron is convex and has no window; this must fail
theorem wrong {S : Finset (Bool × (Fin 3 → ℤ))} (hK : Convex ℝ (K S)) {n : Fin 3 → ℤ} (hH : (true, n) ∈ S) :
    (false, n) ∈ S := H_imp_W hK (by omega) hH
