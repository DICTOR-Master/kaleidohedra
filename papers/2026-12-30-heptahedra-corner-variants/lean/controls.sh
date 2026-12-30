#!/bin/bash
# Negative controls: each copies one module, changes one statement (or removes one hypothesis), and must be rejected.
# Usage: in the root of this lake project after `lake build`: ./controls.sh [first last]  (each check under 100 s).
# With Claude (Anthropic).
export PATH="$HOME/.elan/bin:$PATH"; mkdir -p controls
ctl() { f=$1; n=$2; old=$3; new=$4
  OLD="$old" NEW="$new" perl -pe 's/\Q$ENV{OLD}\E/$ENV{NEW}/' CornerVariants/$f.lean > controls/$n.lean
  cmp -s CornerVariants/$f.lean controls/$n.lean && { echo "$n NOT APPLIED"; return; }
  if timeout 100 taskset -c 0-7 lake env lean controls/$n.lean 2>&1 | grep -q "error"; then echo "$n ($f): rejected, as expected"; else echo "$n ($f): ACCEPTED (FAIL)"; fi; }
all() {
cp CornerVariants/Counts.lean controls/p00.lean; if timeout 60 taskset -c 0-7 lake env lean controls/p00.lean 2>&1 | grep -q "error"; then echo "p00 (Counts, unchanged copy): REJECTED (setup broken)"; else echo "p00 (Counts, unchanged copy): accepted, as expected"; fi
cp CornerVariants/KCcornerb.lean controls/p01.lean; if timeout 60 taskset -c 0-7 lake env lean controls/p01.lean 2>&1 | grep -q "error"; then echo "p01 (KCcornerb, unchanged copy): REJECTED (setup broken)"; else echo "p01 (KCcornerb, unchanged copy): accepted, as expected"; fi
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
ctl SolidT c13 "  ![1, 1, 1, 1]" "  ![1, 1, 1, 2]"                                                          # a wrong plane (face 3 moved)
ctl SolidT c14 "theorem corner_set : Cor2 (solid N H) (Pt 0) (triX Z Pt fv 0) :=" "theorem corner_set : Cor2 (solid N H) ((2 : ℝ) • Pt 0) (triX Z Pt fv 0) :=" # apex outside the solid
ctl SolidT c15 "![![1, 3, 2]," "![![3, 1, 2],"                                                           # a wrong neighbour table
ctl SolidC c16 "theorem corner_card : Fintype.card (FanCone 4 Z 0) = 12" "theorem corner_card : Fintype.card (FanCone 4 Z 0) = 13" # wrong cone count
ctl SetData c17 "(hind : ∀ u, ℓf u = 0 → ℓg u = 0 → la u = 0 → u = 0)" "(hind : True)"               # an edge without independent planes
ctl KCcornerb c18 "(PC (Pt 0)) 4 ∧" "(PC (Pt 0)) 3 ∧"                                                  # wrong class count, mirror images apart
ctl KCcornerb c19 "(AC (Pt 0)) 2 := by" "(AC (Pt 0)) 3 := by"                                         # wrong class count, together
ctl KCcornerb c20 "(PC (Pt 0)) 4 ∧" "(AC (Pt 0)) 4 ∧"                                                  # 4 classes claimed with mirror images together
ctl Check4 c21 "SolidD.cf 0) 1350 :=" "SolidD.cf 0) 1351 :="                                          # wrong piece count at depth 3
cp CornerVariants/ScreenCount.lean controls/p02.lean; if timeout 100 taskset -c 0-7 lake env lean controls/p02.lean 2>&1 | grep -q "error"; then echo "p02 (ScreenCount, unchanged copy): REJECTED (setup broken)"; else echo "p02 (ScreenCount, unchanged copy): accepted, as expected"; fi
ctl ScreenCount c22 "SClasses gcone PSim 223 ∧ SClasses gcone SSim 142 :=" "SClasses gcone PSim 222 ∧ SClasses gcone SSim 142 :=" # wrong count, mirror images apart
ctl ScreenCount c23 "SClasses gcone PSim 223 ∧ SClasses gcone SSim 142 :=" "SClasses gcone PSim 223 ∧ SClasses gcone SSim 143 :=" # wrong count, together
ctl ScreenCount c24 "theorem reg_OT : PSim (SolidO.scone (SolidO.lrA 7))" "theorem reg_OT : PSim (SolidO.scone (SolidO.lrA 6))" # a false shared pair: another octahedron face-centre cone
ctl ScreenCount c25 "(gcone (rA j))) ↔ j = 179 := by" "(gcone (rA j))) ↔ j = 178 := by"   # the shared class claimed elsewhere
ctl Screen c26 "(hs : s = 0 ∨ s = 3 ∨ s = 4) (c : ℝ)" "(hs : True) (c : ℝ)"                # mirror images apart without an even order
ctl Body c27 "9 * volume (body A X) = 8 * volume P" "9 * volume (body A X) = 7 * volume P"   # body 7/9
}

all
