#!/bin/bash
# Compile DeltahedraHeptahedra/Counts.lean (until 29 Dec 2026: DeltahedraCounts.lean, the same text with its #print axioms lines) against an existing Mathlib build, print first terms from the Lean definitions and run the
# controls (a changed coefficient must be rejected). Usage: PART=1|2|3 check.sh <dir of a lake project with Mathlib built>
# (three parts so that each run stays short: 1 = compile, axioms, scan, first terms; 2 = controls 1-4; 3 = controls 5-8).
# Pattern: studies/2026-12-29-heptahedra-pyramids/lean-pilot/check.sh. With Claude (Anthropic).
set -u
PROJ="$1"; HERE="$(cd "$(dirname "$0")" && pwd)"; TMP="$(mktemp -d)"; export PATH="$HOME/.elan/bin:$PATH"; bad=0
F=DeltahedraHeptahedra/Counts
run() { (cd "$PROJ" && lake env lean "$1" 2>&1); }
PART="${PART:-1}"
if [ "$PART" = 1 ]; then
out="$(run "$HERE/$F.lean")"
if echo "$out" | grep -q "error\|sorryAx\|warning: declaration uses"; then echo "$F: FAIL"; echo "$out" | head -40; bad=1
else echo "$F: ok"; echo "$out" | grep "depends on axioms"; fi
if echo "$out" | grep "depends on axioms" | grep -v "\[propext, Classical.choice, Quot.sound\]"; then echo "axioms FAIL"; bad=1; fi
if grep -n "sorry\|native_decide\|^axiom\|^unsafe" "$HERE/$F.lean"; then echo "$F: scan FAIL"; bad=1; fi
# first terms from the Lean definitions, n = 0..3: one closed cone (filled corners, wall, ray; shell corners, wall, ray)
cp "$HERE/$F.lean" "$TMP/t.lean"
echo 'open HeptaPyr DeltaHepta in #eval (List.range 4).map fun n => ((pyrCorners n).card, (wall3 n).card, (ray1 n).card, (shellCorners n).card, (wallS3 n).card, (rayS1 n).card)' >> "$TMP/t.lean"
echo 'open HeptaPyr DeltaHepta in #eval (List.range 4).map fun n => ((shellPieces 6 n).card, (filledPieces 6 n).card)' >> "$TMP/t.lean"
t="$(run "$TMP/t.lean" | grep '^\[')"; echo "terms: $t"
want='[(10, 5, 2, 10, 5, 2), (32, 12, 3, 31, 11, 2), (71, 22, 4, 61, 17, 2), (131, 35, 5, 100, 23, 2)]
[(6, 6), (24, 30), (54, 84), (96, 180)]'
[ "$t" = "$want" ] || { echo "terms FAIL"; bad=1; }
fi
ctl() { sed "$1" "$HERE/$F.lean" > "$TMP/ctl.lean"; if cmp -s "$HERE/$F.lean" "$TMP/ctl.lean"; then echo "control '$1': NOT APPLIED"; bad=1; return; fi
  if run "$TMP/ctl.lean" | grep -q "error"; then echo "control '$1': rejected, as expected"; else echo "control '$1': ACCEPTED (FAIL)"; bad=1; fi; }
if [ "$PART" = 2 ]; then
ctl 's/(shellPieces F n).card = F \* (n + 1) ^ 2/(shellPieces F n).card = F * (n + 1) ^ 2 + 1/'
ctl 's/F \* ((n + 1) \* (n + 2) \* (2 \* n + 3)) := by$/F * ((n + 1) * (n + 2) * (2 * n + 4)) := by/'
ctl 's/2 \* (wall3 m).card = (m + 2) \* (3 \* m + 5)/2 * (wall3 m).card = (m + 2) * (3 * m + 6)/'
ctl 's/(ray1 m).card = m + 2 := by/(ray1 m).card = m + 3 := by/'
fi
if [ "$PART" = 3 ]; then
ctl 's/8 \* n ^ 3 + 51 \* n ^ 2 + 85 \* n + 42) + 12/8 * n ^ 3 + 51 * n ^ 2 + 86 * n + 42) + 12/'
ctl 's/(shellCorners n).card = 9 \* n ^ 2 + 33 \* n + 20 := by/(shellCorners n).card = 9 * n ^ 2 + 33 * n + 22 := by/'
ctl 's/(wallS3 n).card = 6 \* n + 5 := by/(wallS3 n).card = 6 * n + 6 := by/'
ctl 's/(9 \* n ^ 2 + 15 \* n + 7) + 8 := by/(9 * n ^ 2 + 15 * n + 7) + 10 := by/'
fi
rm -rf "$TMP"
[ $bad = 0 ] && echo "PART $PART FINAL ok" || echo "PART $PART FINAL FAIL"
