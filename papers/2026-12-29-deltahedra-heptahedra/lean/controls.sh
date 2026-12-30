#!/bin/bash
# Negative controls for the modules added on 30 Dec 2026: each changes one number in a statement; each must be rejected.
# Usage: run in the root of this lake project after `lake build` (each check under a minute). With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; mkdir -p controls
ctl() { f=$1; n=$2; sed "$3" DeltahedraHeptahedra/$f.lean > controls/$n.lean
  cmp -s DeltahedraHeptahedra/$f.lean controls/$n.lean && { echo "$n NOT APPLIED"; return; }
  if timeout 60 lake env lean controls/$n.lean 2>&1 | grep -q "error"; then echo "$n: rejected, as expected"; else echo "$n: ACCEPTED (FAIL)"; fi; }
ctl Assembly c1 "s/85 \* n + 42) \/ 12 + 2 \* n + 3 := by/85 * n + 42) \/ 12 + 2 * n + 4 := by/"   # filled corners + 1
ctl Assembly c2 "s/(9 \* n ^ 2 + 15 \* n + 7) \/ 2 + 4 := by/(9 * n ^ 2 + 15 * n + 7) \/ 2 + 5 := by/" # shell corners + 1
ctl Assembly c3 "s/Fintype.card μ - 1) else 0)/Fintype.card μ - 2) else 0)/"                          # inclusion-exclusion
ctl PieceDehn c4 "s/= (1 - 3 \* c) •/= (1 - 2 * c) •/"                                                # equal cuts
ctl Bipyramid c5 "s/dehnSet bipSet = (2 : ℝ) •/dehnSet bipSet = (3 : ℝ) •/"                           # J12 = 2 tetrahedra
ctl Assembly c6 "s/7 \* Fintype.card ι \/ 2 + 3 := by/7 * Fintype.card ι \/ 2 + 4 := by/"             # body corners + 1
ctl J51 c7 "s/dehnLocal J51 = (3 \/ 2 : ℝ) •/dehnLocal J51 = (1 : ℝ) •/"                               # J51 = 3\/2 octahedron
ctl J51 c8 "s/dehnLocal J51 = (-3 : ℝ) •/dehnLocal J51 = (-2 : ℝ) •/"                                 # J51 = -3 tetrahedra
ctl J51 c9 "s/gA !₂\[1, 0, 0\] = vc 1 0 1/gA !₂[1, 0, 0] = vc 1 1 1/"                                 # pyramid A on its face
ctl J51 c10 "s/gC : R3 ≃ᵃⁱ\[ℝ\] R3 := place (vc (1 \/ 2) (1 \/ 2) (1 \/ 2))/gC : R3 ≃ᵃⁱ[ℝ] R3 := place (vc (1 \/ 4) (1 \/ 4) (1 \/ 2))/" # pyramid C pushed into the prism
