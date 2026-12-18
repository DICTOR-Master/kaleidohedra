# Rule paper: statement audit against Lean and data (bullet-proof item 5, first half; 18 Dec 2026)

Each statement of draft.html, what proves or checks it, and the verdict. Lean: DICTO geometry library (lib/HaggSum.lean,
StackingGeometry.lean, CellContact.lean, CellContactLaw.lean, NeighbourRule/). With Claude (Anthropic).

| Statement | Lean / data | Verdict |
|---|---|---|
| Thm 1: count 0 if n < d or n - d odd | HaggSum.rule_none | matches |
| Thm 1: T_{s+1} + (s^2 - sigma^2)/4 at n = d | HaggSum.rule_first / card_first, as (a+b+1)(a+b+2)/2 + ab with a, b = cntA, cntB; ab = (s^2 - sigma^2)/4 is algebra in the proof text (a + b = s, abs(a - b) = sigma) | matches (the s, sigma form is stated in the proof) |
| Thm 1: 3(s + 2m) at n = d + 2m, m >= 1 | HaggSum.rule_later / card_later | matches |
| Thm 1: layer t0: 1 at n = 0, 3n at even n >= 2 | rule_first and rule_later at t = t0 (cntA = cntB = 0: HaggSum.cntA_self, cntB_self) | matches |
| Lemma 1 nesting, Lemma 2 hexagon count | HaggSum.S_subset_succ, W_stack; card_S (T_{p+q+1} + pq) | matches |
| Corollary S(n) = D(n) + products | HaggSum.corollary (D = total diamond, the all-+ stacking); D = A008253 by data (published_check, n <= 1000) | matches; "D(n) is A008253" is data, not Lean: the paper defines D as cubic diamond's count, so no change needed |
| "cubic diamond has the least count at every distance" | corollary, products in N | matches |
| Thm 2 (same side; opposite sides with up/down exchanged) | HaggSum.theorem2_lower, theorem2_upper, theorem2_opposite (atoms at t0 = 0, 1, any sign function; every atom is such after a shift: StackingGeometry.total_shift) | matches |
| Thms 1, 2 for atoms as points in space | StackingGeometry.coordination_lower_any / upper_any, equal_counts_*_any, layer_none/first/later | matches |
| 12R example (two atoms of one bilayer count 1,4,12,25 and 1,4,12,24) | fast() on ABCACABCBCAB, 18 Dec: bilayer 0 lower 1,4,12,25,43, upper 1,4,12,24,43 | matches |
| "4H, 8H and 18R share A403005" | data: check_18r_claim.py | WRONG, fixed 18 Dec: no 18R atom has A403005 (R stackings: Hägg sums grow); the three to period 12 are 4H, 8H, 12H ABACABACBABC (hagg_new_sequences.py, PMAX 12). Also fixed in proof-theorem1.html and paper.html. Not in any OEIS entry or Lean file. |
| Thm 3 neighbour rule, 16/14/13/11 neighbours | NeighbourRule (16 local cases); exact computation 384 cells | statement matches the module's scope; the count list 16, 14, 13, 11: all four counts occur at n = 1 in the exact cell data (results/cellcontact_counts_p6_K10: 1,11 / 1,13 / 1,14 / 1,16), and follow from the rule's cases (10 + 3[c] + 3[c] + [h]) | matches |
| Thm 4 cell-contact rule, 3 sigma law | CellContact (ball_of_certificate, shell_card), CellContactLaw (three_sigma, ball_total, count_succ) | matches by theorem names and statements read |
| Prop 5 B(n) formula; equal sums => equal sequences | CellContactLaw.ball_total_arrival, count_eq_of_sums, count_eq_iff | matches |
| Section 5 numbers (84 classes; 129,364 for 130,486) | README: cellcontact_counts_p8_K10 (84 classes, all split) and cc_rule_search_p16_n36 (129,364 for 130,486) | matches |
| Section 6 cross-checks | the scripts named there, all FINAL ok 18 Dec | matches |

Open before release: the fresh review (item 5, second half).
