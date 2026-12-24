#!/bin/sh
# Reproduces every result of the study (each step well under five minutes).
cd "$(dirname "$0")"
python3 -u q1_k3.py . > log_q1.txt
python3 -u q3_minimal.py . 7 > log_q3.txt
python3 -u crosscheck.py . "$(python3 -c 'import json;print(json.dumps(json.load(open("results_q3.json"))["5"]["rows"][0]["cells"]))')" > log_q3_five_crosscheck.txt
rm -f results_q2_*.json
for t in S1 S2 S3 S4 T2; do for k in 2 3 4; do python3 -u q2_cuts.py . $t $k 250; done; done > log_q2.txt
for a in "S2 4" "S4 3" "T2 2" "T2 3" "T2 4"; do python3 -u q2_open.py . $a; done > log_q2_open.txt
python3 -u q2_complex.py . > log_q2_complex.txt
python3 -u t_generic.py . > log_generic_check.txt
python3 summarize.py . > RESULTS.txt
