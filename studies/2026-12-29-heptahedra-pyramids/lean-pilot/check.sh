#!/bin/bash
# Compile the three Lean files against an existing Mathlib build, print the first terms from the Lean definitions, and run
# the controls (a changed coefficient must be rejected). Usage: check.sh <dir of a lake project with Mathlib built>
# (29 Dec 2026: Lean 4.35.0-rc2 with that project's Mathlib). The whole run (12 Lean runs) took 4.5 minutes. With Claude (Anthropic).
set -u
PROJ="$1"; HERE="$(cd "$(dirname "$0")" && pwd)"; TMP="$(mktemp -d)"; export PATH="$HOME/.elan/bin:$PATH"; bad=0
run() { (cd "$PROJ" && lake env lean "$1" 2>&1); }
for f in TriPyramid SquarePyramid Octahedron; do
  out="$(run "$HERE/$f.lean")"
  if echo "$out" | grep -q "error\|sorryAx\|warning: declaration uses"; then echo "$f: FAIL"; echo "$out" | head -20; bad=1
  else echo "$f: ok"; echo "$out" | grep "depends on axioms"; fi
  if grep -n "sorry\|native_decide\|^axiom\|^unsafe" "$HERE/$f.lean"; then echo "$f: scan FAIL"; bad=1; fi
done
# first terms from the Lean definitions (n = m + 1 = 1..4): corners, sites
cp "$HERE"/*.lean "$TMP"/
echo '#eval (List.range 4).map fun m => ((HeptaPyr.pyrCorners m).card, (HeptaPyr.pyrSites m).card)' >> "$TMP/TriPyramid.lean"
echo '#eval (List.range 4).map fun m => ((HeptaSq.sqCorners m).card, (HeptaSq.sqSites m).card)' >> "$TMP/SquarePyramid.lean"
echo '#eval (List.range 4).map fun m => ((HeptaOct.octCorners m).card, (HeptaOct.octSites m).card)' >> "$TMP/Octahedron.lean"
t1="$(run "$TMP/TriPyramid.lean" | grep '^\[')"; t2="$(run "$TMP/SquarePyramid.lean" | grep '^\[')"; t3="$(run "$TMP/Octahedron.lean" | grep '^\[')"
echo "terms tri: $t1"; echo "terms sq:  $t2"; echo "terms oct: $t3"
[ "$t1" = "[(10, 13), (32, 38), (71, 80), (131, 143)]" ] || { echo "tri terms FAIL"; bad=1; }
[ "$t2" = "[(14, 20), (49, 66), (114, 147), (217, 271)]" ] || { echo "sq terms FAIL"; bad=1; }
[ "$t3" = "[(14, 20), (55, 73), (140, 176), (285, 345)]" ] || { echo "oct terms FAIL"; bad=1; }
# controls: one coefficient changed in each main statement; Lean must report an error
ctl() { sed "$2" "$HERE/$1.lean" > "$TMP/ctl.lean"; if cmp -s "$HERE/$1.lean" "$TMP/ctl.lean"; then echo "control $1 '$2': NOT APPLIED"; bad=1; return; fi
  if run "$TMP/ctl.lean" | grep -q "error"; then echo "control $1 '$2': rejected, as expected"; else echo "control $1 '$2': ACCEPTED (FAIL)"; bad=1; fi; }
ctl TriPyramid 's/27 \* (m + 1) ^ 2 + 23 \* (m + 1) + 6/27 * (m + 1) ^ 2 + 24 * (m + 1) + 6/'
ctl TriPyramid 's/27 \* (m + 1) ^ 2 + 41 \* (m + 1) + 6/27 * (m + 1) ^ 2 + 41 * (m + 1) + 7/'
ctl SquarePyramid 's/21 \* (m + 1) ^ 2 + 14 \* (m + 1) + 3/21 * (m + 1) ^ 2 + 15 * (m + 1) + 3/'
ctl SquarePyramid 's/57 \* (m + 1) ^ 2 + 49 \* (m + 1) + 6/58 * (m + 1) ^ 2 + 49 * (m + 1) + 6/'
ctl Octahedron 's/(m + 2) \* (2 \* (m + 1) + 1) \* (4 \* (m + 1) + 3)/(m + 2) * (2 * (m + 1) + 1) * (4 * (m + 1) + 4)/'
ctl Octahedron 's/8 \* (m + 1) ^ 2 + 19 \* (m + 1) + 3)/8 * (m + 1) ^ 2 + 18 * (m + 1) + 3)/'
rm -rf "$TMP"
[ $bad = 0 ] && echo "FINAL ok" || echo "FINAL FAIL"
