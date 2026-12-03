#!/bin/bash
# Palomar-style measurement of the #126 entry (55 theorems): fresh clone of ~/lean/hepta126-entry, 16 CPUs (taskset 0-15),
# 32 GB cgroup (dbbjob JOBMEM=32G), clean `lake build` then scripts/verify-comparator.sh (Lean kernel, NanoDa, con-ron at
# default workers), timestamped; cgroup peak sampled. Waits first until l20-palomar3 has printed its final line.
export PATH=$HOME/.elan/bin:$PATH; set -u
while ! tail -n 3 ~/dbb-logs/l20-palomar3.log 2>/dev/null | grep -qE "^FINAL|^\[exit"; do
  echo "PROGRESS 0.01 waiting for l20-palomar3 to end $(date +%H:%M)"; sleep 300
done
echo "l20-palomar3 ended: $(tail -n 2 ~/dbb-logs/l20-palomar3.log | tr '\n' ' ')"
A=~/lean/hepta126-entry; C=~/lean/hepta126-palomar
rm -rf $C && git clone -q $A $C && cd $C || { echo "FINAL FAIL (clone)"; exit 1; }
git log --format="commit %H" -1
mkdir -p .lake && cp -al $A/.lake/packages .lake/packages
CG=/sys/fs/cgroup$(cut -d: -f3 /proc/self/cgroup)
echo "cgroup memory.max $(( $(cat $CG/memory.max) / 1048576 )) MB"
( while sleep 300; do echo "PROGRESS 0.5 heartbeat $(date +%H:%M) cgroup $(( $(cat $CG/memory.current) / 1048576 )) MB, peak $(( $(cat $CG/memory.peak) / 1048576 )) MB"; done ) &
HB=$!
T0=$(date +%s)
echo "PROGRESS 0.05 clean lake build (16 CPUs, 32 GB)"
/usr/bin/time -f "BUILD %e s largest process %M KB" -o /tmp/h126p.btime taskset -c 0-15 lake build > /tmp/h126p.build 2>&1; bs=$?
T1=$(date +%s)
cat /tmp/h126p.btime; tail -1 /tmp/h126p.build; grep -E "^error" /tmp/h126p.build | head -5
echo "BUILD wall $((T1-T0)) s; cgroup peak after build $(( $(cat $CG/memory.peak) / 1048576 )) MB"
[ $bs = 0 ] || { kill $HB; echo "FINAL FAIL (build)"; exit 1; }
echo "PROGRESS 0.5 comparator (three kernels, default workers)"
taskset -c 0-15 scripts/verify-comparator.sh 2>&1 | while IFS= read -r l; do printf "%s %s\n" "$(date +%T)" "$l"; done > /tmp/h126p.out; cs=${PIPESTATUS[0]}
T2=$(date +%s)
grep -aE "Exporting|Running|accepts|okay|rror|Terminated|Killed|does not match" /tmp/h126p.out | tail -12 | cut -c1-160
echo "COMPARATOR wall $((T2-T1)) s; BUILD+COMPARATOR $((T2-T0)) s = $(( (T2-T0)/60 )) min (allowance 330 min); cgroup peak $(( $(cat $CG/memory.peak) / 1048576 )) MB"
kill $HB
[ $cs = 0 ] && grep -q "Your solution is okay" /tmp/h126p.out && echo "FINAL ok" || echo "FINAL FAIL"
