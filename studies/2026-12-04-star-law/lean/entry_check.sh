#!/bin/bash
# #126 v3 star law in the Lean entry: incremental build, axioms of the 8 new compared theorems, the 4 negative controls
# (each must fail to compile), con-ron alone per kernel-decided new declaration (rule: each <= ~1.3 GB). Measures only.
export PATH=$HOME/.elan/bin:$PATH; set -u; ok=1
cd ~/lean/hepta126-entry || exit 1
/usr/bin/time -f "BUILD %e s largest process %M KB" taskset -c 16-19 lake build > /tmp/hs-build.out 2>&1 || { tail -30 /tmp/hs-build.out; ok=0; }
grep -E "BUILD|error" /tmp/hs-build.out | head; tail -1 /tmp/hs-build.out
printf 'import Solution\n' > /tmp/hs-ax.lean
for n in cornerAt_eq_third tetra_eq_cut_union volume_cornerAt volume_cutTet fcc_star_cover fcc_star_disjoint fcc_star_walls fcc_star_card; do printf '#print axioms DictoHeptahedra.%s\n' $n >> /tmp/hs-ax.lean; done
taskset -c 16-19 lake env lean /tmp/hs-ax.lean 2>&1 | tee /tmp/hs-ax.out
[ $(grep -cE "depends on axioms: \[(propext|Classical.choice|Quot.sound)(, (propext|Classical.choice|Quot.sound))*\]|does not depend on any axioms" /tmp/hs-ax.out) = 8 ] && echo "AXIOMS 8 of 8 standard" || { echo "AXIOMS not standard"; ok=0; }
for f in ~/lean/hepta126-negstar/Neg*.lean; do
  if timeout 1200 taskset -c 16-19 lake env lean $f > /tmp/hs-neg.out 2>&1; then echo "CONTROL $(basename $f): COMPILED (bad)"; ok=0
  else echo "CONTROL $(basename $f): fails as expected | $(grep -m1 -E 'error' /tmp/hs-neg.out | cut -c1-150)"; fi
done
bash ~/k-research/studies/2026-12-03-heptahedra-goldberg/decl_conron.sh ~/lean/hepta126-entry ~/lean/hepta126-stardecl 'fcc_star' 20 | grep -E "DECL|declarations|FINAL"
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
