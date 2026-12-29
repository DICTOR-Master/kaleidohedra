#!/bin/bash
# QUEUE JOB (for DICTO's one launcher; not started by an agent). Runs from this scripts/ folder; PY = the geometry Python.
# Purpose: finish item 2 of the Archimedean stretches study.
#   (a) the snub dodecahedron's 12 one-parameter cap families (field degree up to 24; family 2 alone takes longer than 165 s), and
#   (b) the exact hull cross-checks for the solids whose families were classified without them (SC D I ID TD TI RID TID).
# Expected: every log ends "FINAL ok"; then families_summary.py, and copy results/families/ back to the study.
# Pilot: SD families 0:2 ran in 40 s at 100 digits; family 2 needs dps=200 (root of a nested field).
# JOB_DEADLINE: 6 h; a part that has not ended by then leaves its log without "FINAL" = PARTIAL verdict for that part.
set -u
cd "$(dirname "$0")"
PY=${PY:-python3}
for ab in SC D I ID TD TI RID TID; do
  for part in 0:3 3:6 6:9 9:12; do
    timeout 2700 $PY families.py ../results $ab hulls=99 fams=$part || echo "$ab $part PARTIAL (deadline or error)"
  done
done
timeout 14400 $PY families.py ../results SD hulls=0 dps=200 || echo "SD PARTIAL (deadline or error)"
$PY families_summary.py ../results
grep -H FINAL ../results/families/*.log
# (c) item 3: honeycomb-aligned periodic tilings of cap solid row 50 with period index 60 (p = 3); p <= 2 ran here: none (index 20: 1085 lattices, index 40: 4805).
timeout 14400 $PY tile_search_tetoct.py ../results 3 || echo "tet-oct search p=3 PARTIAL (deadline or error)"
