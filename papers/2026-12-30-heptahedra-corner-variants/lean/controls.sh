#!/bin/bash
# Negative controls: each copies one module, changes one statement (or removes one hypothesis), and must be rejected.
# Usage: in the root of this lake project after `lake build`: ./controls.sh [first last]  (each check well under a minute).
# With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; mkdir -p controls
ctl() { f=$1; n=$2; old=$3; new=$4
  OLD="$old" NEW="$new" perl -pe 's/\Q$ENV{OLD}\E/$ENV{NEW}/' CornerVariants/$f.lean > controls/$n.lean
  cmp -s CornerVariants/$f.lean controls/$n.lean && { echo "$n NOT APPLIED"; return; }
  if timeout 60 taskset -c 0-7 lake env lean controls/$n.lean 2>&1 | grep -q "error"; then echo "$n ($f): rejected, as expected"; else echo "$n ($f): ACCEPTED (FAIL)"; fi; }
all() {
cp CornerVariants/Counts.lean controls/p00.lean; if timeout 60 taskset -c 0-7 lake env lean controls/p00.lean 2>&1 | grep -q "error"; then echo "p00 (Counts, unchanged copy): REJECTED (setup broken)"; else echo "p00 (Counts, unchanged copy): accepted, as expected"; fi
ctl Counts c01 "(buildSet N 3).card = 30 * N" "(buildSet N 3).card = 31 * N"                       # 30 N at depth 3
ctl Counts c02 "(shellSet N d).card = (d + 1) ^ 2 * N" "(shellSet N d).card = (d + 2) ^ 2 * N"         # (d+1)^2 N per shell
ctl Counts c03 "(layer d).card = (d + 1) * (d + 2) / 2" "(layer d).card = (d + 1) * (d + 1) / 2"       # moved per cone
ctl Growth c04 "(hsum : s + t + r ≤ d + 1) :" "(hsum : s + t + r ≤ d + 2) :"                        # closed window cover, one more layer
ctl Growth c05 "(hμ0 : 0 ≤ μ) (hμ : μ ≤ 2 * (d + 1) / 3)" "(hμ0 : 0 ≤ μ) (hμ : μ ≤ 2 * (d + 2) / 3)"   # scale 2(d+1)/3
ctl Growth c06 "(hdisj : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k')" "(hdisj : True)" # Theorem 1(a) without disjoint cones
ctl Coning c07 "= (∑ i, s i) * (h (fc k) - ℓ (fc k) A) := by" "= (∑ i, s i) * (h (fc k) + ℓ (fc k) A) := by" # gauge on the face
ctl Corollary2 c08 "(hfacet : ∀ f g, ℓ f A < h f → ℓ g A < h g → f ≠ g → ∃ z ∈ poly ℓ h, ℓ f z = h f ∧ ℓ g z < h g)" "(hfacet : True)" # faces must be facets
ctl Shared c09 "sqd (P3 0 1 0) (P3 0 0 1) = 2 := by" "sqd (P3 0 1 0) (P3 0 0 1) = 3 := by"            # tetrahedron edge
ctl Shared c10 "theorem g_corner1 : Lg (P3 (-1) 0 0) + bg = P3 1 0 0" "theorem g_corner1 : Lg (P3 1 0 0) + bg = P3 1 0 0" # cone over an adjacent face
ctl TetraCorner c11 "refine corollary2 tL tH ?bdd (P3 1 1 1)" "refine corollary2 tL tH ?bdd (P3 1 1 0)"  # apex outside the solid
ctl Fan c12 "(hedge : ∀ g, g ≠ f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ℓ g y = h g → ∃ e, y ∈ simplex ![v e, v' e])" "(hedge : True)" # fan needs the edges
}

all
