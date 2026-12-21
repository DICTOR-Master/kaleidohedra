# The Hägg Sum (#138): which new sequences can go to the OEIS (22 Dec 2026)

Purpose (DICTO, 22 Dec 2026): up to three new sequences from #138 for the OEIS slots now opening, each (i) clarified, explainable,
useful, (ii) proved, (iii) not in the OEIS. Nothing submitted; read-only OEIS searches only.

## Method
- scripts/hagg_oeis_terms.py (exact integers): the cell-contact sequences (atoms at contact distance n, #138 Theorem 4) of every atom
  kind of 3C (c), 2H (h), 4H (ch), 6H (cch), three independent ways: (1) Theorem 4 as coded in cc_rule.py (largest walk size per layer),
  to n = 80; (2) Proposition 5, B(n) = (3n²+3n+1)N(n) − 3nK(n) + Q(n)/4 with d and κ from two shortest-path searches, to n = 80;
  (3) plain breadth-first search on the atoms with the step sets of the network (cc_network.py, the network of Theorem 3), no formula,
  to n = 30; also (4) the exact-Voronoi-cell BFS of the 16 Dec study, n ≤ 10. Control: the bonds alone give A008253 (3C), A008264
  (2H and 4H cubic atoms), A403005 (4H hexagonal atoms), and differ from the cell counts from n = 1.
  Result (results/hagg_oeis_terms_n80_b30_2026-12-22.txt): **FINAL ok**, all 14 atom kinds, all four ways agree; 7 distinct sequences.
- scripts/oeis_search.py: OEIS JSON search, 8 terms from n = 0 and from n = 1, for the shell counts, their partial sums (atoms within
  n steps, Proposition 5's B(n)) and first differences: 42 searches (results/oeis_search_2026-12-22.txt). Control search: diamond's
  A008253 terms return A008253 (results/oeis_control_and_live_entries_2026-12-22.txt).
- scripts/fit_forms.py: exact quasi-polynomial fits on all terms to n = 80 (results/fit_forms_2026-12-22.txt). These are fits, NOT proofs.
- scripts/program_check.py: the Program of the draft entry prints the Data exactly (n = 0..41; FINAL ok).

## What is proved, and where
The terms, for every atom of every stacking and every n: Lean entry diamond-stacking-rules-lean (Palomar PALOMAR-2026-12-20-000140):
`StackingGeometry.touch_ball_all` (the atoms within n steps across touching Voronoi cells are the walks of the cell-contact network,
with `neighbour_rule`, module NeighbourRule, #138 Theorem 3) and `CellContact.ball_count` (their number: the sum over the layers reached
of the hexagon counts, #138 Theorem 4, with `three_sigma` / `three_sigma_layer`); Proposition 5 is `ball_total_arrival` /
`four_count_succ`; `count_eq_iff` is the exact coincidence condition in the arrival sums. So each term is a proved value of an explicit
finite formula. The closed forms below are NOT proved (#138 Section 6: "the rule's counts equal 20n² − 10n + 6 for 1 ≤ n ≤ 200 (not
proved here)"); they would enter an entry as "Empirical", as in DICTO's entries A403005 and A401417. Proof route (lead, for a discrete
Lean task): the state recursion `CellContactLaw.next` commutes with adding constants to its distance and cost fields, so for a periodic
word one periodic step of `runA`/`runB` proves d and κ affine for ever; the sum in `ball_count` is then a sum of quadratics.

## Table
| sequence (atoms at contact distance n) | terms n = 0.. | proved how | OEIS (22 Dec) | empirical form (to n = 80) | recommendation |
|---|---|---|---|---|---|
| 3C cubic diamond, every atom | 1, 16, 66, 156, 286, 456, 666, 916, 1206 | Lean, terms (ball_count + touch_ball_all) | no hits (shell, partial sums, differences) | 20n² − 10n + 6 (n ≥ 1); g.f. (1+13x+21x²+5x³)/(1−x)³ | **1st** |
| 2H lonsdaleite, every atom | 1, 11, 41, 95, 173, 275, 401, 551, 725 | same | no hits (differences from n = 1 hit A259752 = 24n − 18, a consequence of the form) | 12n² − 6n + 5 (n ≥ 1) | **2nd** |
| 4H hexagonal atoms (bonds give A403005) | 1, 13, 51, 124, 227, 361, 525, 724, 953 | same | no hits | period 4: 63n²/4 − 15n/2 + (5, 19/4, 3, 19/4) (n ≥ 1) | **3rd** |
| 4H cubic atoms (bonds give A008264) | 1, 14, 53, 125, 227, 362, 527, 725, 953 | same | no hits | period 2: 63n²/4 − 15n/2 + (5, 23/4) (n ≥ 1) | later |
| 6H atoms, three kinds (h; c bonded to h; c bonded to c) | 1, 13, 54, 130, 245, 401, 581 / 1, 14, 58, 135, 247, 401 / 1, 16, 58, 137, 256, 394 | same | no hits | period 6 (from n = 6 for h), leading 52n²/3 | later |
| atoms within n steps (partial sums, Prop. 5 B(n)), all above | 3C 1, 17, 83, 239, 525, 981 | same (ball_count) | no hits | cubic quasi-polynomials | no: partial sums of the above |

Not sequences or not candidates: the neighbour counts 16 / 14 / 13 / 11 of Theorem 3 are four values, not a sequence; the number of
distinct cell-contact sequences per period is a bounded census (#138 Section 4), not proved, so not offered.

## Recommendation (in order)
1. 3C cubic diamond: the simplest; a(1) = 16 is the 16 faces of the cell (Theorem 3, Figure 5); the Voronoi graph sequence Conway and
   Sloane asked for (§§1, 5), for the diamond structure; terms proved; draft entry: results/draft-entry-3C-cell-contacts.txt.
2. 2H lonsdaleite: the other end (11 faces); #138 prints its first terms beside diamond's (Theorem 4 text).
3. 4H hexagonal atoms: shows what the cells add: these atoms share their bond counts A403005 with the middle cubic atoms of 8H, whose
   cell counts differ (1, 16, 63, 142, ...), so it is the cell-contact partner of DICTO's A403005.
Before the Formula field: prove the closed form first (DICTO rule PROVE BEFORE POSTING) or give it as Empirical.
