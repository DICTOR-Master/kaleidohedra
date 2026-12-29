#!/bin/bash
# compile one file of the 13-I region proof (build7, Part VII library); errors only, then the olean status
set -o pipefail; export PATH=$HOME/.elan/bin:$PATH
cd ~/lean/goldberg-gaps36-scratch
rm -f build7/$1.olean
s=$(date +%s)
BUILD=build7 timeout 160 ./compile.sh $1 goldberg-revisited-part7-lean 400 | grep -v "deprecated\|Replace\|Hint\|^  [a-zA-Z̵̲]*$" | grep -A10 "error" | head -${2:-30}
echo "$1 $(( $(date +%s) - s ))s $(test -f build7/$1.olean && echo OLEAN-OK || echo NO-OLEAN)"
