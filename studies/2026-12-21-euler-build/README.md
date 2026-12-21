# Euler's polyhedron formula: outside Lean proof built here (21 Dec 2026)

Purpose: close the Euler assumption of our PlatonicTypes (#126 entry) with an existing proof, credited in full.
Source: Michal Wallace, tangentproofs/eulers-gem (main proof) and Kim Morrison, kim-em/euler-polyhedron (final layers); both Apache-2.0; toolchain v4.35.0-rc1.

Result (dbb job euler-build): `lake build` completed (2457 jobs).
`EulerPolyhedron.euler_polyhedron` depends on axioms [propext, Classical.choice, Quot.sound] only.
Control: a deliberate `sorry` lemma shows [sorryAx], so the axiom check can fail.
The job printed FINAL FAIL because of a fault in my check line (its text range also took in the control's sorryAx line); the axiom lines above are the real outcome. Script fixed.

Next: bridge its V, E, F (IsFaceOf, affDim) to PlatonicTypes' counting step (pF = 2E = qV).
