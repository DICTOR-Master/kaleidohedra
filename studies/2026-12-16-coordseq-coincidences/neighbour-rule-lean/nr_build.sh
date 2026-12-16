#!/bin/bash
# nr_build.sh "MODULES" DECL...  (Fable for DICTO, 17 Dec 2026). Purpose: one checked build of the neighbour-rule Lean modules.
# Builds the listed modules of the rule-paper Lean project with lake (Lean's kernel checks every proof), refuses the words
# sorry / admit / native_decide / decide / axiom in their sources, and prints the axioms of the listed declarations; every one must be
# the standard three. Prints FINAL ok only if the build, the scan and the axioms all pass. Run as a job on the compute machine.
set -u
cd "$HOME/lean/hagg-count-check" || { echo "FINAL fail (no project)"; exit 1; }
export PATH=$HOME/.elan/bin:$PATH
M=$1; shift
ok=1; W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
t0=$(date +%s)
lake build $M > "$W/build.log" 2>&1; rc=$?
grep -E "error|warning|Built NeighbourRule|Build completed" "$W/build.log" | cut -c1-300 | tail -n 60
echo "lake build exit $rc, $(( $(date +%s) - t0 )) s"
[ $rc = 0 ] || ok=0
grep -q "error" "$W/build.log" && ok=0
for m in $M; do
  f=$(echo "$m" | tr . /).lean
  n=$(grep -cE "sorry|admit|native_decide|(^|[^_[:alnum:].])decide([^_[:alnum:]]|$)|^axiom" "$f")
  echo "scan $f: $(wc -l < "$f") lines, $(wc -c < "$f") bytes, forbidden words: $n"
  [ "$n" = 0 ] || ok=0
done
for m in $M; do echo "import $m"; done > "$W/ax.lean"
for d in "$@"; do echo "#print axioms StackingGeometry.$d"; done >> "$W/ax.lean"
a=$(lake env lean "$W/ax.lean" 2>&1); echo "$a"
[ "$(echo "$a" | grep -c "depends on axioms: \[propext, Classical.choice, Quot.sound\]")" = "$#" ] || ok=0
[ $ok = 1 ] && echo "FINAL ok" || echo "FINAL fail"
