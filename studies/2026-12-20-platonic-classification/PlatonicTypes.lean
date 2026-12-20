import Mathlib.Tactic

/-!
# The five Platonic types (step 1 of the classification)

A closed polyhedral surface with `V` corners, `E` edges and `F` faces, every face a `p`-gon and `q` faces at every corner,
satisfying Euler's formula `V - E + F = 2`, is of one of five types: those of the tetrahedron, octahedron, cube,
icosahedron and dodecahedron. Euler's formula is a hypothesis here (it is not proved in this file).
Classical (Euclid XIII; Euler, Schläfli). With Claude (Anthropic).
-/

namespace PlatonicTypes

/-- The key identity: `E (2p + 2q - pq) = 2pq`. -/
theorem key (p q V E F : ℕ) (heuler : (V : ℤ) - E + F = 2) (hf : p * F = 2 * E) (hv : q * V = 2 * E) :
    (E : ℤ) * (2 * p + 2 * q - p * q) = 2 * p * q := by
  have hf' : (p : ℤ) * F = 2 * E := by exact_mod_cast hf
  have hv' : (q : ℤ) * V = 2 * E := by exact_mod_cast hv
  linear_combination (↑p * ↑q : ℤ) * heuler - (↑p : ℤ) * hv' - (↑q : ℤ) * hf'

/-- **The five Platonic types.** `(p, q, V, E, F)`: tetrahedron, octahedron, cube, icosahedron, dodecahedron. -/
theorem platonic_types (p q V E F : ℕ) (hp : 3 ≤ p) (hq : 3 ≤ q)
    (heuler : (V : ℤ) - E + F = 2) (hf : p * F = 2 * E) (hv : q * V = 2 * E) :
    (p, q, V, E, F) ∈ [(3, 3, 4, 6, 4), (3, 4, 6, 12, 8), (4, 3, 8, 12, 6), (3, 5, 12, 30, 20), (5, 3, 20, 30, 12)] := by
  have k := key p q V E F heuler hf hv
  have hpos : 0 < 2 * (p : ℤ) + 2 * q - p * q := by
    by_contra h
    push_neg at h
    have : (E : ℤ) * (2 * p + 2 * q - p * q) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by positivity) h
    have : (0 : ℤ) < 2 * p * q := by positivity
    linarith
  have hp' : (3 : ℤ) ≤ p := by exact_mod_cast hp
  have hq' : (3 : ℤ) ≤ q := by exact_mod_cast hq
  have hp5 : p ≤ 5 := by
    by_contra h
    push_neg at h
    have h6 : (6 : ℤ) ≤ p := by exact_mod_cast h
    nlinarith [mul_nonneg (sub_nonneg.mpr h6) (sub_nonneg.mpr hq')]
  have hq5 : q ≤ 5 := by
    by_contra h
    push_neg at h
    have h6 : (6 : ℤ) ≤ q := by exact_mod_cast h
    nlinarith [mul_nonneg (sub_nonneg.mpr h6) (sub_nonneg.mpr hp')]
  interval_cases p <;> interval_cases q <;> (try norm_num at k) <;> (try norm_num) <;> omega

/-- Control: the type of a square tiling of the plane, `(4, 4)`, has no solution. -/
theorem no_four_four (V E F : ℕ) (heuler : (V : ℤ) - E + F = 2) (hf : 4 * F = 2 * E)
    (hv : 4 * V = 2 * E) : False := by
  have k := key 4 4 V E F heuler hf hv
  push_cast at k
  omega

end PlatonicTypes

#print axioms PlatonicTypes.platonic_types
#print axioms PlatonicTypes.no_four_four
