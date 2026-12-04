#!/bin/bash
# gap L40 job: the exact second-Vacuus scan of all 81 chain-group Wythoff polytopes, then the verdict (its FINAL line is the job's).
cd ~/k-research/studies/2026-12-04-gap-L40 || exit 1
P=${PYTHON:-python3}
rm -f data/obs4.json
taskset -c 23 $P scripts/obs4.py A3,B3,H3,A4,B4,F4,H4 data/obs4.json
$P scripts/verify_obs4.py data/obs4.json
