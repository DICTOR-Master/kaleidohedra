#!/bin/bash
# build modules in order, one lake call each, stop before 45 s elapsed; each call capped so the whole run stays under 105 s
cd ~/lean/deltahedra-heptahedra; export PATH=$HOME/.elan/bin:$PATH; s=$(date +%s)
for m in "$@"; do e=$(( $(date +%s)-s )); [ $e -ge 45 ] && { echo "PAUSE before $m"; exit 0; }
  out=$(timeout $((104-e)) taskset -c 0-7 lake build $m 2>&1); rc=$?
  echo "$out" | grep -E "Built|error|✖" | grep -v "^✔ \[.*Replayed" | tail -3; [ $rc -ne 0 ] && { echo "FAIL/TIMEOUT rc=$rc at $m"; exit 1; }
done; echo "DONE t=$(( $(date +%s)-s ))"
