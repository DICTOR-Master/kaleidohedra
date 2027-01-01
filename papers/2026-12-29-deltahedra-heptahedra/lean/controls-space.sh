#!/bin/bash
# Negative controls for Distances/Space.lean (1 Jan 2027): each changes one thing; each must be rejected.
# Usage: as controls-dehn.sh, in the root of this lake project after `lake build`. With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; mkdir -p controls
ctl() { f=$1; n=$2; [ -n "$ONLY" ] && ! [[ " $ONLY " == *" $n "* ]] && return; sed "$3" DeltahedraHeptahedra/$f.lean > controls/$n.lean
  [ "$3" != "" ] && cmp -s DeltahedraHeptahedra/$f.lean controls/$n.lean && { echo "$n NOT APPLIED"; return; }
  if timeout 60 lake env lean controls/$n.lean 2>&1 | grep "error" | head -1 | cut -d: -f2- | sed "s/^/$n: rejected at /" | grep .; then :; else echo "$n: accepted"; fi; }
S=Distances/Space
ctl $S c20 ""                                                                  # unchanged: accepted
ctl $S c21 "s/spaceDist j51P j51F n = distJ51 n/spaceDist j51P j51F n = distJ17 n/"       # J17's vectors for J51
ctl $S c22 "s/(fun _ h => shell_s13 h) (fun _ => rfl) (fun u => by rw \[e\]; simp \[form, wt, vJ51b, lev, qf, ev2, s13\]; ring)/(σ₂ := id) (fun _ h => h) (fun _ => rfl) (fun u => by rw [e]; simp [form, wt, vJ51b, lev, qf, ev2]; ring)/" # the far corner in the wrong place
ctl $S c23 "s/TwoDist j17P j17F j17Cl (8 + 2 \* g4 ^ 2)/TwoDist j17P j17F j17Cl (8 + 3 * g4 ^ 2)/" # a wrong distance from O
ctl $S c24 "s/then i + j + k + 1 = n/then i + j + k = n/" # the turned pieces of the next layer
