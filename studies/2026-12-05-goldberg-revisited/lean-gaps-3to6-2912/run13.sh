#!/bin/bash
# compile the listed files in order while the total stays under ~150 s; stops at the first failure
cd ~/lean/goldberg-gaps36-scratch; t0=$(date +%s)
for f in "$@"; do
  if [ -f build7/$f.olean ] && [ build7/$f.olean -nt $f.lean ]; then echo "$f up-to-date"; continue; fi
  left=$(( 158 - ($(date +%s) - t0) )); [ $left -lt 20 ] && { echo "STOP budget before $f"; exit 0; }
  rm -f build7/$f.olean
  export PATH=$HOME/.elan/bin:$PATH
  out=$(BUILD=build7 timeout $left ./compile.sh $f goldberg-revisited-part7-lean 400 | grep -v "deprecated\|Replace\|Hint\|^  [a-zA-Z̵̲]*$" | grep -A10 "error" | head -30)
  if [ -f build7/$f.olean ]; then echo "$f OK $(( $(date +%s) - t0 ))s"; else echo "$f FAIL"; echo "$out"; exit 1; fi
done
