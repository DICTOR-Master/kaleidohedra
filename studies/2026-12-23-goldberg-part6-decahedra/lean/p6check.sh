set -o pipefail
cd ~/lean/goldberg-revisited-part6-lean
export PATH=$HOME/.elan/bin:$PATH
echo "PROGRESS 0.1 build Challenge Solution"
lake build Challenge Solution 2>&1 | grep -E "error|✖" | head -40
lake build Challenge Solution >/dev/null 2>&1 || { echo "BUILD FAIL"; exit 1; }
echo "PROGRESS 0.3 axioms"
python3 - <<'PY'
import json
c = json.load(open('comparator.json'))
open('/tmp/p6axioms.lean', 'w').write('import Solution\n' + ''.join(f'#print axioms {n}\n' for n in c['theorem_names']))
PY
lake env lean /tmp/p6axioms.lean 2>&1 | tee /tmp/p6axioms.out | head -60
n=$(grep -cE "depends on axioms: \[(propext|Classical.choice|Quot.sound)(, (propext|Classical.choice|Quot.sound))*\]|does not depend on any axioms" /tmp/p6axioms.out)
bad=$(grep -c "sorryAx\|native\|Lean.ofReduceBool" /tmp/p6axioms.out)
echo "AXIOMS standard-only lines: $n; nonstandard: $bad"
echo "PROGRESS 0.4 negative control (changed statement must fail)"
python3 - <<'PY'
s = open('Solution.lean').read()
old = "FillsSpace (doubleBee ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0})"
assert s.count(old) == 1
s = s.replace(old, "FillsSpace (doubleBee ∩ {z | inner ℝ (!₂[1, 1, 2] : Space) z ≤ 0})")
s2 = s.replace("¬ ∃ E, RowCounts [(5, 5), (4, 4), (3, 1)] [(4, 3), (3, 10)] 10 E", "¬ ∃ E, RowCounts [(5, 4), (4, 5), (3, 1)] [(4, 3), (3, 10)] 10 E")
open('/tmp/p6neg1.lean', 'w').write(s.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', ''))
open('/tmp/p6neg2.lean', 'w').write(s2.replace(old.replace('[1, 1, 1]','[1, 1, 2]'), old).replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', ''))
PY
for f in /tmp/p6neg1.lean /tmp/p6neg2.lean; do lake env lean $f > $f.out 2>&1 && echo "NEGCONTROL $f ACCEPTED (BAD)" || echo "NEGCONTROL $f rejected: $(grep -m1 error $f.out | cut -c1-150)"; done
python3 - <<'PY'
import re, subprocess
s = open('Challenge.lean').read().replace('[(5, 5), (4, 4), (3, 1)] [(4, 3), (3, 10)] 10 E', '[(5, 5), (4, 4), (3, 1)] [(4, 3), (3, 11)] 10 E')
open('/tmp/p6negC.lean', 'w').write(s)
r = subprocess.run(['python3', 'scripts/compare6.py', '/tmp/p6negC.lean', 'Solution.lean', '.'], capture_output=True, text=True)
print('NEGCONTROL compare6 on a changed Challenge:', r.stdout.strip().splitlines()[-1])
PY
echo "PROGRESS 0.5 comparator"
bash scripts/verify-comparator.sh 2>&1 | tail -30
st=$?
[ "$n" = "35" ] && [ "$bad" = "0" ] && [ $st -eq 0 ] && echo "FINAL ok"
