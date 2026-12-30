#!/bin/bash
# Checks of the Palomar entry layout: Challenge.lean and Solution.lean are identical apart from the library import,
# the title line and the proofs; Challenge within the registry's size limits; comparator.json lists exactly the
# Challenge theorems; no sorry, native_decide or axiom in Solution.lean and the library; every one of the 88 theorems
# depends only on propext, Classical.choice, Quot.sound (cone_table on propext alone); controls e1-e4 must be caught.
# Usage: run in the root of this lake project after `lake build Challenge Solution` (each step under a minute).
# The comparator itself (`lake comparator`) is not run here. With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; bad=0; mkdir -p controls
strip() { grep -v '^import CornerVariants\.Plain$' "$1" | sed -e 's/: the statements, with their proofs$/: the statements/' \
  -e 's/:= by sorry$/:= by PROOF/' -e 's/:= by exact .*$/:= by PROOF/'; }
if diff <(strip Challenge.lean) <(strip Solution.lean) > /dev/null; then echo "Challenge = Solution apart from proofs: ok"
else echo "Challenge and Solution DIFFER"; bad=1; fi
n=$(grep -c '^theorem ' Challenge.lean); s=$(grep -c ':= by sorry$' Challenge.lean)
[ "$n" = 88 ] && [ "$s" = 88 ] && echo "Challenge: 88 theorems, 88 sorry: ok" || { echo "Challenge counts FAIL ($n, $s)"; bad=1; }
l=$(wc -l < Challenge.lean); b=$(wc -c < Challenge.lean)
[ "$l" -lt 1000 ] && [ "$b" -lt 102400 ] && echo "Challenge size: $l lines, $b bytes: ok" || { echo "Challenge size FAIL ($l, $b)"; bad=1; }
names() { awk '/^namespace Solid/{split($0,a," "); s=a[2] "."} /^end Solid/{s=""} /^theorem /{split($0,a," "); t=a[2]; sub(/[:(\{].*$/,"",t); print "DictoCornerVariants." s t}' Challenge.lean; }
if diff <(names) <(grep -o '"DictoCornerVariants\.[^"]*"' comparator.json | tr -d '"') > /dev/null; then echo "comparator.json = Challenge theorems: ok"
else echo "comparator.json FAIL"; bad=1; fi
if grep -n 'sorry\|native_decide\|^axiom \|admit\|implemented_by\|extern' Solution.lean CornerVariants/*.lean DictoHeptahedra/*.lean \
  | grep -v 'o `sorry`\|no `sorry`\|No `sorry`'; then echo "scan FAIL"; bad=1
else echo "scan (sorry, native_decide, axiom): ok"; fi
out=$(timeout 100 lake env lean SolutionAxioms.lean 2>&1)
k=$(echo "$out" | grep -c "depends on axioms: \[propext, Classical.choice, Quot.sound\]")
k1=$(echo "$out" | grep -c "'DictoCornerVariants.cone_table' depends on axioms: \[propext\]")
[ "$k" = 87 ] && [ "$k1" = 1 ] && echo "axioms: 88 of 88 within the standard three: ok" || { echo "axioms FAIL ($k, $k1)"; echo "$out" | head; bad=1; }
ctl() { n=$1; sed "$2" Solution.lean > controls/$n.lean
  cmp -s Solution.lean controls/$n.lean && { echo "$n NOT APPLIED"; bad=1; return; }
  [ -n "$3" ] && echo "$3" >> controls/$n.lean
  o=$(timeout 100 lake env lean controls/$n.lean 2>&1)
  if echo "$o" | grep -q "error\|sorryAx"; then echo "$n: rejected, as expected"; else echo "$n: ACCEPTED (FAIL)"; bad=1; fi; }
ctl e1 's/theorem card_build3 (N : ℕ) : (buildSet N 3).card = 30 \* N/theorem card_build3 (N : ℕ) : (buildSet N 3).card = 31 * N/'   # a count
ctl e2 's/^def cf : Fin 12 → Fin 33 := !\[20, 21,/def cf : Fin 12 → Fin 33 := ![21, 20,/'                                          # dodecahedron face centres swapped
ctl e3 's/^theorem screen_count : SClasses gcone PSim 223 ∧ SClasses gcone SSim 142 := by exact .*$/theorem screen_count : SClasses gcone PSim 223 ∧ SClasses gcone SSim 142 := by sorry/' \
  '#print axioms DictoCornerVariants.screen_count'                                                                         # a proof replaced by sorry
sed 's/μ ≤ 2 \* (d + 1) \/ 3)/μ ≤ 2 * (d + 2) \/ 3)/' Challenge.lean > controls/e4.lean
if cmp -s Challenge.lean controls/e4.lean; then echo "e4 NOT APPLIED"; bad=1
elif diff <(strip controls/e4.lean) <(strip Solution.lean) > /dev/null; then echo "e4: ACCEPTED (FAIL)"; bad=1
else echo "e4: rejected, as expected (a changed Challenge statement differs from the Solution)"; fi
[ $bad = 0 ] && echo "ENTRY CHECK FINAL ok" || echo "ENTRY CHECK FINAL FAIL"
