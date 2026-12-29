#!/bin/bash
# Lean gaps Parts III-VI (29 Dec 2026): compile one file against a BUILT library (no lake build is run).
# usage: compile.sh <File without .lean> [lib repo, default gp5-mem] [lines]
# BUILD=<dir> (default build): where the .olean goes and is looked up first (build7: Dirichlet and Cell13 against the Part VII library).
# One foreground `lean` run, cut off at 285 s. Earlier files of this folder are imported from build/.
export PATH=$HOME/.elan/bin:$PATH
LIB=${2:-gp5-mem}
LP=$(cd ~/lean/$LIB && lake env printenv LEAN_PATH)
B=${BUILD:-build}
cd ~/lean/goldberg-gaps36-scratch && mkdir -p build $B
LEAN_PATH=$LP:$PWD/$B:$PWD/build LEAN_NUM_THREADS=4 timeout 285 lean -o $B/$1.olean $1.lean 2>&1 | awk "!s[\$0]++" | head -${3:-60}
echo "exit ${PIPESTATUS[0]}"
