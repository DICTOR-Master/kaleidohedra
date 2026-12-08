#!/bin/bash
# Gate A for the keyed stackings entry (DICTO 9 Dec 2026): the general Palomar gate (fresh clone of the exact commit,
# metadata, source rules, clean build, axioms, three-kernel comparator, comparator controls), then in the same clone:
# compare_statements.py, the expected-fail Lean checks (each must end with an error), and git clean. Nothing is pushed.
export PATH=$HOME/.elan/bin:$PATH; set -u
G=$HOME/k-research/studies/2026-12-02-hepta-diamond-stacking/palomar_gate.sh
E=keyed-stackings-entry; H=$(git -C $HOME/lean/$E rev-parse HEAD); K=$HOME/lean/ks-entry-checks; CT=$HOME/lean/ks-gate-controls.txt
C=$HOME/lean/$E-gateA; all=1
echo "===== $E at $H"
bash $G $HOME/lean/$E $H $C 0-5 $CT > $HOME/lean/$E-gateA.log 2>&1
sed "s/^FINAL/GATE-FINAL/" $HOME/lean/$E-gateA.log | grep -v "^PROGRESS"
tail -n 3 $HOME/lean/$E-gateA.log | grep -q "^FINAL ok" || all=0
cd $C || { echo "FINAL FAIL (no clone)"; exit 1; }
r=$(python3 scripts/compare_statements.py Challenge.lean Solution.lean . | tail -1); echo "COMPARE STATEMENTS: $r"; [ "$r" = "FINAL ok" ] || all=0
for f in $K/*.lean; do out=$(timeout 600 lake env lean $f 2>&1); st=$?
  if [ $st != 0 ] && echo "$out" | grep -q "error"; then echo "EXPECTED-FAIL $(basename $f): fails (ok): $(echo "$out" | grep -m1 error | sed "s#^.*\.lean:##" | cut -c1-120)"; else echo "EXPECTED-FAIL $(basename $f): DID NOT FAIL"; all=0; fi; done
[ -z "$(git status --porcelain --untracked-files=no)" ] && echo "GIT CLEAN ok" || { echo "GIT NOT CLEAN"; git status --short | head -5; all=0; }
[ $all = 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
