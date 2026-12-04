#!/bin/bash
# Apply split_certs.py to the built clone ~/lean/hepta126-palomar (entry commit 1061c82), rebuild incrementally, check the
# axioms of the 55 compared theorems, then measure every new block declaration alone in con-ron (--jobs=1).
# Holds until hepta127-gateA has ended (no overlap with a 16-CPU / 32 GB run).
export PATH=$HOME/.elan/bin:$PATH; set -u
S=~/k-research/studies/2026-12-03-heptahedra-goldberg; C=~/lean/hepta126-palomar
while ! tail -n 3 ~/dbb-logs/hepta127-gateA.log 2>/dev/null | grep -qE "^\[exit"; do echo "PROGRESS 0.01 holding for hepta127-gateA $(date +%H:%M)"; sleep 300; done
cd $C || { echo "FINAL FAIL (no clone)"; exit 1; }
git checkout -q -- DictoHeptahedra && git status --short | grep -v "^??" | head -3
python3 $S/split_certs.py $C/DictoHeptahedra || { echo "FINAL FAIL (split script)"; exit 1; }
git diff --stat | tail -3
T0=$(date +%s)
echo "PROGRESS 0.1 incremental lake build (cpus 0-15)"
/usr/bin/time -f "BUILD %e s largest process %M KB" -o $C/.split.btime taskset -c 0-15 lake build > $C/.split.build 2>&1; bs=$?
cat $C/.split.btime; tail -1 $C/.split.build; grep -B2 -A12 ": error" $C/.split.build | head -80
[ $bs = 0 ] || { echo "FINAL FAIL (build)"; exit 1; }
printf 'import Solution\n' > $C/.split.ax.lean
NT=$(python3 -c "import json;print(len(json.load(open('comparator.json'))['theorem_names']))")
for n in $(python3 -c "import json;print(' '.join(json.load(open('comparator.json'))['theorem_names']))"); do printf '#print axioms %s\n' "$n" >> $C/.split.ax.lean; done
taskset -c 0-15 lake env lean $C/.split.ax.lean > $C/.split.ax 2>&1
NA=$(grep -cE 'depends on axioms: \[(propext|Classical.choice|Quot.sound)(, (propext|Classical.choice|Quot.sound))*\]' $C/.split.ax); grep -q sorryAx $C/.split.ax && NA=0; echo "AXIOMS $NA of $NT (only propext, Classical.choice, Quot.sound or a subset)"
echo "PROGRESS 0.5 con-ron per new declaration"
bash $S/decl_conron.sh $C ~/lean/hepta126-decl2 "${PAT:-_b[0-9]+$|_len|_eq_n$}" 0 | sed 's/^FINAL/DECLS/'
[ "$NA" -eq "$NT" ] && echo "FINAL ok" || echo "FINAL FAIL (axioms)"
