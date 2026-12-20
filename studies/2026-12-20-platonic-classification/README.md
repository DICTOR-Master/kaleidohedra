# The five Platonic types in Lean: step 1 of the classification (20 Dec 2026)

DICTO 20 Dec: proving the list of convex uniform solids is on the Lean roadmap; "platonics should be first". Not in our library before
(PlatonicFill uses the five explicit solids, proves no classification); Mathlib has no Platonic classification (searched on the
host copy: no file mentions Platonic; not in Archive/Wiedijk100Theorems).

PlatonicTypes.lean (checked on the compute host against Mathlib, standard axioms only):
- `key`: from V − E + F = 2, pF = 2E, qV = 2E: E(2p + 2q − pq) = 2pq.
- `platonic_types`: p, q ≥ 3 and those three equations ⇒ (p, q, V, E, F) is one of (3,3,4,6,4), (3,4,6,12,8), (4,3,8,12,6),
  (3,5,12,30,20), (5,3,20,30,12).
- `no_four_four`: control, the square-tiling type (4,4) has no solution.
Control that must fail: the statement with the dodecahedron's type removed from the list does not compile (errors, as required).
Euler's formula is a HYPOTHESIS here, not proved. Next steps: (2) existence: the five explicit solids of PlatonicFill have these
types; (3) Euler's formula for convex polyhedra or uniqueness of the regular solids with each type (the hard part).
