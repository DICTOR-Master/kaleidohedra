#!/bin/bash
# Exact pit + shell checks, five Platonic solids to 3 shells, with the negative control (1 Dec 2026).
cd /tmp; PY=~/venvs/plates/bin/python; n=0; i=0
for s in octahedron tetrahedron cube icosahedron dodecahedron; do
  i=$((i+1)); echo "PROGRESS $(echo "scale=2; $i/6" | bc) $s"
  $PY exact_pits.py $s 3 | tee /tmp/exact_$s.log; grep -q "$s: FINAL ok" /tmp/exact_$s.log && n=$((n+1))
done
echo "PROGRESS 1.0 control"; $PY exact_pits.py octahedron 1 1/2 | tee /tmp/exact_ctrl.log
grep -q "FINAL FAIL" /tmp/exact_ctrl.log && c=1 || c=0
[ $n -eq 5 ] && [ $c -eq 1 ] && echo "FINAL ok (5 solids exact, control fails)" || echo "FINAL FAIL ($n of 5, control $c)"
