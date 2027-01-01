#!/bin/bash
# Negative controls for DehnJ17, DehnJ84 and ShapeConverse (1 Jan 2027): each changes one thing; each must be rejected.
# Usage: as controls.sh, in the root of this lake project after `lake build`; ONLY="c14 c15" runs only the controls named.
# The unchanged file is checked first (c0), so a rejection comes from the change. With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; mkdir -p controls
ctl() { f=$1; n=$2; [ -n "$ONLY" ] && ! [[ " $ONLY " == *" $n "* ]] && return; sed "$3" DeltahedraHeptahedra/$f.lean > controls/$n.lean
  [ "$3" != "" ] && cmp -s DeltahedraHeptahedra/$f.lean controls/$n.lean && { echo "$n NOT APPLIED"; return; }
  if timeout 60 lake env lean controls/$n.lean 2>&1 | grep "error" | head -1 | cut -d: -f2- | sed "s/^/$n: rejected at /" | grep .; then :; else echo "$n: accepted"; fi; }
ctl DehnJ17 c0 ""                                                                          # unchanged: accepted
ctl DehnJ17 c14 "s/(j17_cos_sin 0) hI (-1) (2 \* X ^ 2)/(j17_cos_sin 0) hI 1 (2 * X ^ 2)/; s/aeval γ (-1 : ℤ\[X\])/aeval γ (1 : ℤ[X])/" # the tetrahedron's angle (residue 0) in place of the octahedron's
ctl DehnJ17 c15 "s/8 \* Real.arccos (-1 \/ 3) + 8/7 * Real.arccos (-1 \/ 3) + 8/"             # one edge fewer in S
ctl DehnJ84 c16 "s/= edgeTerm 2 S84/= edgeTerm 1 S84/"                                         # wrong edge length
ctl DehnJ84 c17 "s/(γ ^ 2 - γ + 1) where/(-(γ ^ 2 - γ + 1) + 1) where/"                         # not a root of X² = −2γ
ctl ShapeConverse c18 "s/∀ i, φ (X i) = Y (σ i) := by/∀ i, φ (X i) = Y i := by/"                # no permutation of the corners
ctl ShapeConverse c19 "s/s = affineSpan ℝ {O, X k, midpoint ℝ (X i) (X j)} := by/s = affineSpan ℝ {O, X i, midpoint ℝ (X i) (X j)} := by/" # a plane through the wrong corner
