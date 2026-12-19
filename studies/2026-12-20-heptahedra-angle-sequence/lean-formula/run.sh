#!/bin/bash
# Heptahedra angle formula: build and checks. Needs ../hepta-angles built (the terms proved from the 3D model).
# Ends with "FINAL ok" only if both modules build, every axiom list is within {propext, Classical.choice, Quot.sound},
# every control fails, and the sources hold no forbidden word. Relative paths only. With Claude (Anthropic).
export PATH=$HOME/.elan/bin:$PATH
cd "$(dirname "$0")"; . ./env.sh; mkdir -p logs build/HeptaFormula
python3 py/gen.py
ok=1
for m in Farey Formulas; do
  s=$(date +%s); lean -o build/HeptaFormula/$m.olean -i build/HeptaFormula/$m.ilean HeptaFormula/$m.lean > logs/$m.log 2>&1; rc=$?
  echo "PROGRESS built $m rc=$rc $(( $(date +%s)-s ))s"; [ $rc -eq 0 ] || { ok=0; head -n 40 logs/$m.log; }
done
grep -l "warning" logs/Farey.log logs/Formulas.log 2>/dev/null | sed 's/^/warnings in /'
lean HeptaFormula/Axioms.lean > logs/axioms.out 2>&1; ax=$?
want=$(grep -c "^#print axioms" HeptaFormula/Axioms.lean)
total=$(grep -cE "depends on axioms|does not depend on any axioms" logs/axioms.out)
bad=$(grep "depends on axioms" logs/axioms.out | sed 's/.*axioms: \[//; s/\]//' | tr ',' '\n' | tr -d ' ' | grep -cvE '^(propext|Classical.choice|Quot.sound)$')
echo "axioms: $total of $want printed, $bad outside {propext, Classical.choice, Quot.sound} (lean exit $ax)"
[ "$ax" -eq 0 ] && [ "$bad" -eq 0 ] && [ "$total" -eq "$want" ] || ok=0
lean HeptaFormula/Controls.lean > logs/controls.out 2>&1
n=$(grep -c "^theorem c_" HeptaFormula/Controls.lean); failed=0
for l in $(grep -n "^theorem c_" HeptaFormula/Controls.lean | cut -d: -f1); do grep -qE "^HeptaFormula/Controls.lean:$l:[0-9]+: error" logs/controls.out && failed=$((failed+1)); done
other=$(grep -E "^HeptaFormula/Controls.lean:[0-9]+:[0-9]+: error" logs/controls.out | grep -vcE "decide|kernel|evaluat")
echo "controls: $failed of $n fail; errors of another kind: $other"
[ "$failed" -eq "$n" ] && [ "$other" -eq 0 ] || ok=0
th=$(cat HeptaFormula/Farey.lean HeptaFormula/Formulas.lean | grep -cE "^(theorem|lemma) ")
echo "theorems: $th"
fw=$(grep -lE "sorry|native_decide|^axiom |admit|/home/|dicto-big" HeptaFormula/Farey.lean HeptaFormula/Formulas.lean HeptaFormula/Controls.lean | wc -l)
echo "files with forbidden words (sorry, native_decide, axiom, admit, machine paths): $fw"
[ "$fw" -eq 0 ] || ok=0
[ "$ok" -eq 1 ] && echo "FINAL ok" || echo "FINAL FAIL"
