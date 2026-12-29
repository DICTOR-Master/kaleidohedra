#!/bin/bash
# QUEUE JOB (for DICTO's one launcher; not started by an agent). Runs from this scripts/ folder; PY = the geometry Python.
# Purpose: finish the snub dodecahedron's family hull cross-checks: families 2, 3 and 10 (field degree 24), the three left by
#   sdhull1 (2 and 3 past 20000 s; 10 stopped on the old exact_hull's tolerance merge at arc class 15, fixed 30 Dec).
#   hullmode=counts: exact hull + exact edge kinds at every arc class sample, compared with the rule (V, E, F, 2e edges);
#   caps.cap's face types, dihedrals and symmetry are skipped (in degree 24 they take about 10 minutes per sample).
# Expected: each of the three logs ends "FINAL ok" with hull checks 17/17, 18/18, 49/49; summary total 1003/1003.
# Pilot (30 Dec, the same checks on the stored samples): family 10 49/49, family 3 18/18, family 2 see README; about 5-12 s per sample
#   after the family's own run (SD.log: family 2 724 s, 3 470 s, 10 450 s).
# JOB_DEADLINE: 1 h per family (each expected under 20 min); a family not ended by then leaves its log without "FINAL" = PARTIAL verdict.
set -u
cd "$(dirname "$0")"
PY=${PY:-python3}
for part in 2:3 3:4 10:11; do
  timeout 3600 $PY families.py ../results SD hulls=99 dps=200 fams=$part hullmode=counts || echo "SD $part PARTIAL (deadline or error)"
done
$PY families_summary.py ../results
grep -H FINAL ../results/families/SD.hulls-*.log
