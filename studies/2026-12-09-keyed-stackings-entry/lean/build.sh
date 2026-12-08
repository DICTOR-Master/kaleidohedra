#!/usr/bin/env bash
# Build targets on the compute host with a 280 s limit and a 10 GB memory cap; print errors, time and peak memory.
cd ~/lean/keyed-stackings-entry && mkdir -p logs && export PATH=$HOME/.elan/bin:$PATH
timeout 280 systemd-run --user --scope -q -p MemoryMax=10G -p MemorySwapMax=0 /usr/bin/time -v lake build "$@" > logs/last.log 2>&1
echo "EXIT $?" >> logs/last.log
grep -E 'error|warning: declaration uses|Elapsed|Maximum resident|EXIT' -A6 logs/last.log | head -${LINES_OUT:-80}
