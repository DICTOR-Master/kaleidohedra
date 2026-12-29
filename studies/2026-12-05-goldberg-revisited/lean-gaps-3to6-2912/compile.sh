#!/bin/bash
# Lean gaps Parts III-VI (29 Dec 2026): compile one file against a BUILT library (no lake build is run).
# usage: compile.sh <File without .lean> [lib repo, default gp6-tenX] [lines]
# One foreground `lean` run, cut off at 285 s. Earlier files of this folder are imported from build/.
export PATH=$HOME/.elan/bin:$PATH
LIB=${2:-gp6-tenX}
LP=$(cd ~/lean/$LIB && lake env printenv LEAN_PATH)
cd ~/lean/goldberg-gaps36-scratch && mkdir -p build
LEAN_PATH=$LP:$PWD/build LEAN_NUM_THREADS=4 timeout 285 lean -o build/$1.olean $1.lean 2>&1 | awk "!s[\$0]++" | head -${3:-60}
echo "exit ${PIPESTATUS[0]}"
