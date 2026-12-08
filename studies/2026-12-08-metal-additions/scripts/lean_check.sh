#!/bin/sh
# DICTO · dictospheres.com — build the Lean project dicto-metal (module DictoMetal.Stacking, a copy in ../lean/) on the compute host and
# print the axioms of every theorem; FINAL ok only if the build succeeds, no sorry, and only standard axioms appear (propext,
# Classical.choice, Quot.sound). The controls needs_inplane_keep and needs_step are proved theorems in the module. With Claude (Anthropic).
cd ~/lean/dicto-metal || exit 1
export PATH=$HOME/.elan/bin:$PATH
lake build 2>&1 | tail -2 > /tmp/dm_build.txt; cat /tmp/dm_build.txt
lake env lean Axioms.lean > /tmp/dm_ax.txt 2>&1; cat /tmp/dm_ax.txt
grep -q "Build completed successfully" /tmp/dm_build.txt && ! grep -q sorry DictoMetal/Stacking.lean && \
  ! grep "depends on axioms" /tmp/dm_ax.txt | sed 's/.*\[//; s/\].*//' | tr ',' '\n' | sed 's/ //g' | grep -v '^$' | grep -qv '^\(propext\|Classical.choice\|Quot.sound\)$' && \
  [ "$(grep -c 'axioms\|does not depend' /tmp/dm_ax.txt)" -eq 11 ] && echo "FINAL ok" || echo "FINAL FAIL"
