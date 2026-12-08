#!/bin/bash
# Gate A for the metal stacking entry (8 Dec 2026; copy of icelat-gate.sh): for each, the general Palomar gate (fresh clone of the
# exact commit, metadata, source rules, clean build, axioms, three-kernel comparator, comparator controls), then in the same
# clone: compare_statements.py, the expected-fail Lean controls (each must end with an error), and git clean.
export PATH=$HOME/.elan/bin:$PATH; set -u
G=$HOME/k-research/studies/2026-12-02-hepta-diamond-stacking/palomar_gate.sh
all=1
for spec in "metal-stacking-entry aa0c07844430ef780eeea589bf0df1039be43f74 metal-entry-checks metal-gate-controls.txt"; do
  set -- $spec; E=$1; H=$2; K=$HOME/lean/$3; CT=$HOME/lean/$4; C=$HOME/lean/$E-gateA
  echo "===== $E at $H"
  bash $G $HOME/lean/$E $H $C 0-15 $CT > $HOME/lean/$E-gateA.log 2>&1
  sed "s/^FINAL/GATE-FINAL/" $HOME/lean/$E-gateA.log | grep -v "^PROGRESS"
  tail -n 3 $HOME/lean/$E-gateA.log | grep -q "^FINAL ok" || all=0
  cd $C || { all=0; continue; }
  r=$(python3 scripts/compare_statements.py Challenge.lean Solution.lean comparator.json | tail -1); echo "COMPARE STATEMENTS: $r"; [ "$r" = "FINAL ok" ] || all=0
  for f in $K/*.lean; do out=$(timeout 300 lake env lean $f 2>&1); st=$?
    if [ $st != 0 ] && echo "$out" | grep -q "error"; then echo "EXPECTED-FAIL $(basename $f): fails (ok): $(echo "$out" | grep -m1 error | sed "s#^.*\.lean:##" | cut -c1-100)"; else echo "EXPECTED-FAIL $(basename $f): DID NOT FAIL"; all=0; fi; done
  [ -z "$(git status --porcelain --untracked-files=no)" ] && echo "GIT CLEAN ok" || { echo "GIT NOT CLEAN"; git status --short | head -5; all=0; }
done
[ $all = 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
