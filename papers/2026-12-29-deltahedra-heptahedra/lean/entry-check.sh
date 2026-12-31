#!/bin/bash
# Checks of the Palomar entry layout (31 Dec 2026): Challenge.lean and Solution.lean are identical apart from the
# library imports, the title line and the proofs; no sorry, native_decide or axiom in Solution.lean and the library;
# every one of the 44 theorems depends only on propext, Classical.choice, Quot.sound; controls e1-e4 must be caught.
# Usage: run in the root of this lake project after `lake build Challenge Solution` (each step under a minute).
# The comparator itself (`lake comparator`) is not run here. With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; bad=0; mkdir -p controls
strip() { grep -v '^import DeltahedraHeptahedra\.' "$1" | sed -e 's/: the statements, with their proofs$/: the statements/' \
  -e 's/:= by sorry$/:= by PROOF/' -e 's/:= by apply .*$/:= by PROOF/' -e 's/:= by exact .*$/:= by PROOF/'; }
if diff <(strip Challenge.lean) <(strip Solution.lean) > /dev/null; then echo "Challenge = Solution apart from proofs: ok"
else echo "Challenge and Solution DIFFER"; bad=1; fi
n=$(grep -c '^theorem ' Challenge.lean); s=$(grep -c ':= by sorry$' Challenge.lean)
[ "$n" = 44 ] && [ "$s" = 44 ] && echo "Challenge: 44 theorems, 44 sorry: ok" || { echo "Challenge counts FAIL ($n, $s)"; bad=1; }
if grep -n 'sorry\|native_decide\|^axiom ' Solution.lean DeltahedraHeptahedra/*.lean DehnCanon/*.lean DehnTable/*.lean \
  DictoHeptahedra/*.lean | grep -v 'o `sorry`'; then echo "scan FAIL"; bad=1
else echo "scan (sorry, native_decide, axiom): ok"; fi
out=$(timeout 90 lake env lean SolutionAxioms.lean 2>&1)
k=$(echo "$out" | grep -c "depends on axioms: \[propext, Classical.choice, Quot.sound\]")
[ "$k" = 44 ] && echo "axioms: 44 of 44 standard: ok" || { echo "axioms FAIL ($k)"; echo "$out" | head; bad=1; }
ctl() { n=$1; sed "$2" Solution.lean > controls/$n.lean
  cmp -s Solution.lean controls/$n.lean && { echo "$n NOT APPLIED"; bad=1; return; }
  [ -n "$3" ] && echo "$3" >> controls/$n.lean
  o=$(timeout 90 lake env lean controls/$n.lean 2>&1)
  if echo "$o" | grep -q "error\|sorryAx"; then echo "$n: rejected, as expected"; else echo "$n: ACCEPTED (FAIL)"; bad=1; fi; }
ctl e1 's/theorem card_ray1 (m : ℕ) : (ray1 m).card = m + 2/theorem card_ray1 (m : ℕ) : (ray1 m).card = m + 3/'   # a count
ctl e2 's/noncomputable def j51B : Fin 14 → ℝ := !\[2, 0,/noncomputable def j51B : Fin 14 → ℝ := ![3, 0,/'           # a face of J51
ctl e3 's/theorem dehnSet_bip_ne_zero : dehnSet bipSet ≠ 0 := by apply .*$/theorem dehnSet_bip_ne_zero : dehnSet bipSet ≠ 0 := by sorry/' \
  '#print axioms DictoDeltahedra.dehnSet_bip_ne_zero'                                                                 # a proof replaced by sorry
sed 's/(1 - 3 \* c) • dehnSet (tetra O X₁ X₂ X₃)/(1 - 2 * c) • dehnSet (tetra O X₁ X₂ X₃)/' Challenge.lean > controls/e4.lean
if diff <(strip controls/e4.lean) <(strip Solution.lean) > /dev/null; then echo "e4: ACCEPTED (FAIL)"; bad=1
else echo "e4: rejected, as expected (a changed Challenge statement differs from the Solution)"; fi
[ $bad = 0 ] && echo "ENTRY CHECK FINAL ok" || echo "ENTRY CHECK FINAL FAIL"
