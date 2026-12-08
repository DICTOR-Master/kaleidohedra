#!/bin/bash
# Palomar-style gate for a prepared Lean entry (heptahedra #127 and #126; 4 Dec 2026). Runs on the compute host inside a
# dbbjob memory cage (JOBMEM=32G for gate A, 16G for gate B). Nothing is submitted or pushed.
# Usage: bash palomar_gate.sh REPO COMMIT CLONE CPUS CONTROLS [WAITLOG ...]
#   REPO     entry repository (local git), COMMIT the exact commit to check, CLONE a scratch folder (deleted and re-cloned)
#   CPUS     taskset list, e.g. 0-15 (gate A) or 16-19 (gate B)
#   CONTROLS file of negative controls, one per line: label|||old text in Challenge.lean|||new text (old must occur once)
#   WAITLOG  dbb logs that must have ended (an "[exit" line) before the run starts (CPU and memory scheduling)
# Steps: hold until the logs end; fresh clone at COMMIT; metadata (Palomar's own parser) and Lean source requirements; clean `lake build`
# (timed); #print axioms of every compared theorem; scripts/verify-comparator.sh (Lean kernel, NanoDa, con-ron at their
# default workers; timestamped); cgroup peak; negative controls (each changed Challenge must be rejected).
export PATH=$HOME/.elan/bin:$PATH; set -u
R=$1; H=$2; C=$3; CPUS=$4; CTL=$5; shift 5
for L in "$@"; do
  while ! tail -n 3 "$L" 2>/dev/null | grep -qE "^\[exit"; do echo "PROGRESS 0.01 waiting for $(basename "$L") $(date +%H:%M)"; sleep 300; done
  echo "ended: $(basename "$L"): $(tail -n 2 "$L" | head -1)"
done
# 8 Dec GUARD (ice-ctl-rerun: the first run's scratch file .gate.ax.lean failed the Lean source rules on a controls-only rerun): remove the gate's own scratch files first
if [ "${CONTROLS_ONLY:-0}" = 1 ]; then cd "$C" && git checkout -q "$H" && rm -f .gate.* || { echo "FINAL FAIL (no clone)"; exit 1; }; else
rm -rf "$C" && git clone -q "$R" "$C" && git -C "$C" checkout -q "$H" && cd "$C" || { echo "FINAL FAIL (clone)"; exit 1; }
mkdir -p .lake && cp -al "$R/.lake/packages" .lake/packages
fi
echo "commit $(git rev-parse HEAD) cpus $CPUS"
CG=/sys/fs/cgroup$(cut -d: -f3 /proc/self/cgroup)
echo "cgroup memory.max $(( $(cat $CG/memory.max) / 1048576 )) MB"
ok=1
[ -r "$CTL" ] || { echo "CONTROLS file missing: $CTL"; ok=0; }
python3 - "$C/formalization.yaml" <<'PY' || ok=0
import sys
sys.path.insert(0, __import__("os").path.expanduser("~/lean/palomar-ref/PalomarSubmission"))
from pathlib import Path
import yaml
from scripts.submission_contract import load_formalization_metadata
p = Path(sys.argv[1]); load_formalization_metadata(p)
d = yaml.safe_load(p.read_text())
assert d["version"] == "v0.4" and d["project"]["license"] == "Apache-2.0"
assert all(isinstance(d.get(k), dict) for k in ("project", "classification", "automation", "review"))
assert 0 < len(d["project"]["description"].strip()) <= 10000
def walk(v):
    if isinstance(v, dict): [walk(x) for x in v.values()]
    elif isinstance(v, list): [walk(x) for x in v]
    elif isinstance(v, str): assert not v.lstrip().startswith("TEMPLATE"), v
walk(d)
print("METADATA ok (Palomar parser and template checks)")
PY
grep -q "https://submit.palomar-registry.org/" README.md && echo "README submission link ok" || { echo "README submission link MISSING"; ok=0; }
python3 scripts/check-lean-sources.py && echo "SOURCES ok" || ok=0
# 4 Dec GUARD (#126 refused: Challenge 1180 lines > Palomar's 1,000-line cap): Palomar's own source rules, incl. the Challenge cap
psc=$(python3 $HOME/lean/get-palomar/scripts/palomar_source_check.py 2>&1); echo "$psc" | sed "s/^/  [source-check] /" | tail -n 15
echo "$psc" | tail -n 1 | grep -q "FINAL ok" && echo "PALOMAR SOURCE RULES ok (Challenge $(wc -l < Challenge.lean) lines)" || { echo "PALOMAR SOURCE RULES FAIL"; ok=0; }
if grep -rn "native_decide" --include=*.lean . | grep -v "^./.lake" | head -3 | grep -q .; then echo "native_decide FOUND"; ok=0; else echo "no native_decide"; fi
if [ "${CONTROLS_ONLY:-0}" != 1 ]; then
( while sleep 300; do echo "PROGRESS 0.5 heartbeat $(date +%H:%M) cgroup $(( $(cat $CG/memory.current) / 1048576 )) MB, peak $(( $(cat $CG/memory.peak) / 1048576 )) MB"; done ) &
HB=$!
T0=$(date +%s)
echo "PROGRESS 0.05 clean lake build (cpus $CPUS)"
/usr/bin/time -f "BUILD %e s largest process %M KB" -o "$C/.gate.btime" taskset -c "$CPUS" lake build > "$C/.gate.build" 2>&1; bs=$?
T1=$(date +%s)
cat "$C/.gate.btime"; tail -1 "$C/.gate.build"; grep -E "error" "$C/.gate.build" | head -5
echo "BUILD wall $((T1-T0)) s; cgroup peak after build $(( $(cat $CG/memory.peak) / 1048576 )) MB"
[ $bs = 0 ] || { kill $HB; echo "FINAL FAIL (build)"; exit 1; }
printf 'import Solution\n' > "$C/.gate.ax.lean"
NT=$(python3 -c "import json;print(len(json.load(open('comparator.json'))['theorem_names']))")
for n in $(python3 -c "import json;print(' '.join(json.load(open('comparator.json'))['theorem_names']))"); do printf '#print axioms %s\n' "$n" >> "$C/.gate.ax.lean"; done
taskset -c "$CPUS" lake env lean "$C/.gate.ax.lean" > "$C/.gate.ax" 2>&1
NA=$(python3 - "$C/.gate.ax" <<'PY'
import re, sys
ok = 0
for l in open(sys.argv[1]):
    m = re.search(r"depends on axioms: \[(.*)\]", l)
    if m and set(a.strip() for a in m.group(1).split(",")) <= {"propext", "Classical.choice", "Quot.sound"}: ok += 1
    elif "does not depend on any axioms" in l: ok += 1
print(ok)
PY
)
echo "AXIOMS $NA of $NT theorems use only propext, Classical.choice, Quot.sound (or a subset)"
grep -v "\[propext, Classical.choice, Quot.sound\]" "$C/.gate.ax" | head -6
[ "$NA" -eq "$NT" ] && ! grep -q sorryAx "$C/.gate.ax" || ok=0
T2=$(date +%s)
echo "PROGRESS 0.5 comparator (three kernels, default workers)"
/usr/bin/time -f "COMPARATOR %e s largest process %M KB" -o "$C/.gate.ctime" taskset -c "$CPUS" scripts/verify-comparator.sh 2>&1 | while IFS= read -r l; do printf "%s %s\n" "$(date +%T)" "$l"; done > "$C/.gate.out"; cs=${PIPESTATUS[0]}
T3=$(date +%s)
cat "$C/.gate.ctime"
grep -aE "Running|accepts|okay|rror|Terminated|Killed|does not match" "$C/.gate.out" | tail -12 | cut -c1-160
echo "COMPARATOR wall $((T3-T2)) s; BUILD+COMPARATOR $((T1-T0+T3-T2)) s = $(( (T1-T0+T3-T2)/60 )) min (verifier allowance 330 min); cgroup peak $(( $(cat $CG/memory.peak) / 1048576 )) MB"
[ $cs = 0 ] && grep -q "Your solution is okay" "$C/.gate.out" || ok=0
kill $HB
fi
echo "PROGRESS 0.85 negative controls"
while IFS= read -r line; do
  [ -z "$line" ] && continue
  lab=${line%%|||*}; rest=${line#*|||}; old=${rest%%|||*}; new=${rest#*|||}
  python3 - "$old" "$new" <<'PY' || { echo "CONTROL $lab: text not found once"; ok=0; continue; }
import sys
s = open("Challenge.lean").read(); o, n = sys.argv[1], sys.argv[2]
assert s.count(o) == 1, o
open("Challenge.lean", "w").write(s.replace(o, n, 1))
PY
  T=$(date +%s)
  taskset -c "$CPUS" lake build Challenge > "$C/.gate.negb" 2>&1 # the changed Challenge only has to compile; its proofs are sorry
  timeout 5400 taskset -c "$CPUS" scripts/verify-comparator.sh > "$C/.gate.neg" 2>&1
  git checkout -q Challenge.lean
  if grep -qiE "do(es)? not match" "$C/.gate.neg" && ! grep -q "Your solution is okay" "$C/.gate.neg"; then
    echo "CONTROL $lab: rejected (ok) in $(( $(date +%s) - T )) s | $(grep -iE -m1 'do(es)? not match' "$C/.gate.neg" | cut -c1-140)"
  else echo "CONTROL $lab: NOT rejected"; tail -3 "$C/.gate.neg"; ok=0; fi
done < "$CTL"
git status --short | grep -v "^??" | head -3
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL FAIL (metadata, axioms, comparator or controls)"
