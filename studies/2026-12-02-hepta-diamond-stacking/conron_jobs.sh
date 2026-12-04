#!/bin/bash
# con-ron on the whole compared export of an entry at --jobs=1 and --jobs=4 (CPUs 20-23), each in its own cage: is the memory
# a base cost of the export (same at 1 worker) or a parallel cost? Gate B (4 CPUs, 16 GB) of #127 was OOM-killed in con-ron
# (anon 15.2 GB) while gate A (16 CPUs) peaked at 21.7 GB. Usage: conron_jobs.sh <built clone> <out folder>. Measures only.
export PATH=$HOME/.elan/bin:$PATH; set -u
C=$1; L=$2; mkdir -p $L; cd $C || { echo "FINAL FAIL (no clone)"; exit 1; }
CR=$(lean --print-prefix)/bin/con-ron
N=$(python3 -c "import json;print(' '.join(json.load(open('comparator.json'))['theorem_names']))")
lake env leanexport Solution -- $N > $L/all.ndjson 2> $L/all.err || { echo "FINAL FAIL (export) $(tail -1 $L/all.err)"; exit 1; }
echo "export $(du -h $L/all.ndjson | cut -f1)"
ok=1
for j in 1 4; do
  systemd-run --user --wait --pipe -q -p MemoryMax=30G -p MemorySwapMax=0 --working-directory=$L taskset -c 20-23 timeout 3600 /usr/bin/time -v $CR --jobs=$j --verified $L/all.ndjson > $L/j$j.cr 2>&1
  r=$(grep -aE '^con-ron: (accepted|rejected|error)' $L/j$j.cr | tail -1 | cut -c1-70)
  echo "JOBS $j | $r | maxRSS $(grep -a 'Maximum resident' $L/j$j.cr | awk '{print $NF}') KB | $(grep -a 'Elapsed' $L/j$j.cr | awk '{print $NF}')"
  echo "$r" | grep -q accepted || ok=0
done
rm -f $L/all.ndjson
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL FAIL (a run did not accept)"
