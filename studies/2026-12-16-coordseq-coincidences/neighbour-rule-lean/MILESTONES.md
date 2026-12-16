# Neighbour rule (Theorem 3 of the rule paper) in Lean, for Palomar — staged work on the main compute machine

Set up 17 Dec 2026 at DICTO's request ("the neighbor rule work set up on dbb for background work staged against milestones and
recorded"). Goal: `theorem neighbour_rule (e : ℤ → Bool) : NeighbourRule e` in the library (module `CellTouch`'s proposition),
no sorry, no native_decide, no proof by `decide`, standard axioms only, passing the three-kernel gate (Lean, nanoda, con-ron).
The paper proof (cc_nbr_proof.py, Fable 16 Dec) has three steps; the milestones follow them. With Claude (Anthropic).

Workspace: the host Lean project of the rule paper (HaggCount, CellContact, CellContactLaw, StackingGeometry, CellTouch);
new modules under NeighbourRule/; every build and gate run as a dbbjob with a plan file; results appended below (date, commit,
job, outcome). Size estimate (Fable, 16-17 Dec): ~1,200 elementary rational inequalities using symmetries (~14,500 without).

| # | Milestone | Done when | Status |
|---|---|---|---|
| M0 | Workspace and record | this file, plan files, followups line, NeighbourRule/ in the host project | DONE 17 Dec |
| M1 | Certificate generator (Python, exact rationals) | for each of the 384 cells (192 windows x 2 atoms): near-atom list, a witness point with strict margins for every touching neighbour, a Farkas certificate for every non-neighbour in range; self-check exact; reproduces the totals 16/14/13/11 | DONE 17 Dec (16 local cases; 384 cells as control) |
| M2 | Far field in Lean | lemma: an atom at distance >= 3/2 from a never bounds the cell of a (bisector at >= 3/4, cell corners at dist^2 < 9/16); from `three_le_dist`, `dist_sq` | DONE 17 Dec (as a covering bound, see Log) |
| M3 | Window in Lean | the atoms within distance 3/2 of an atom of layer t are determined by e on t-3 .. t+3 (3 x 2 x 32 cases); reduction of `∀ e` to the 192 windows | DONE 17 Dec (reduction to 16 local cases, not 192 windows) |
| M4 | Touching direction | generated Lean per window: each network neighbour has its witness point (linarith / norm_num on rationals) | DONE 17 Dec (all 16 cases) |
| M5 | Non-touching direction | generated Lean per window: each other candidate excluded by its Farkas certificate (linear_combination) | DONE 17 Dec (all 16 cases) |
| M6 | Assembly and gate | `neighbour_rule` proved; `#print axioms` standard; palomar_kcheck.sh FINAL ok; committed to the library | DONE 17 Dec |
| M7 | Paper and entry | rule paper Theorem 3 marked "in Lean"; Palomar entry packaging (Challenge/Solution, CLAIMS.md, scope sweep) | open |

## Log
- 17 Dec 2026: M0 done (this file; host folder NeighbourRule/; followups line). Fable briefed for M1-M3 (background).
- 17 Dec 2026, CHANGE OF PLAN inside M1-M3 (the theorem statement is unchanged; the case count went down, nothing was weakened).
  The far field is proved as a covering bound: every point of space is within squared distance 41/4 of an atom (unit: a third of
  the bond; 8 in the layer + 9/4 in height). So a point on a shared face is within 41/4 of its atom, two touching atoms are at
  squared distance <= 41, and atoms at squared distance >= 42 never matter. This replaces "cell corners at dist^2 < 9/16"
  (which needs the cell first) and is sharper (41 against 54 in these units). The atoms at squared distance <= 41 lie in six
  layers fixed by THREE signs (lower atom: e(k-2), e(k-1), e(k); upper atom: e(k-1), e(k), e(k+1)), so the reduction is to
  2 x 8 = 16 local cases, not 192 windows. The 192 windows x 2 atoms = 384 exact cells are kept as the control of the generator.
- 17 Dec 2026: M1 DONE. Generator nr_cert.py (this folder; exact Fractions). Per local case: 26 or 28 atoms at squared distance
  <= 41; network 16/14/13/11; a witness point for every network place (least margin 1; all on the plane, all within 41/4);
  a Farkas certificate on two places for every other place; 6,712 elementary inequalities in all. Control: 384 exact cells
  recomputed with atomcell_exact.py, in every cell the atoms at squared distance <= 41 = K and the face atoms = N. Output:
  out/nr_certs.json, out/NeighbourRule/*.lean (16 case modules + Local.lean), out/nr_cert.log. Job nr-m1-cert: FINAL ok.
- 17 Dec 2026: M2 DONE. NeighbourRule/Basic.lean (309 lines): pt, rel, Qf, Lf, cover_layer, cover_height, cover, far_lt,
  TouchN, TouchN_congr, touch_iff (CellsTouch e a a' <-> the local form over the places seen from a).
  M3 DONE. NeighbourRule/Window.lean (458 lines): PL, PU, near_lower, near_upper (the window), small_pairs, nbrL, nbrU,
  contact_lower, contact_upper (ContactStep <-> place in the list), rule_lower, rule_upper, rule_of_local (the 16 local
  statements give NeighbourRule e for every e). Job nr-m23-build: lake build exit 0, forbidden words 0, 12 declarations all
  [propext, Classical.choice, Quot.sound], FINAL ok (out/nr_m23_build.log).
- 17 Dec 2026: M4 and M5 DONE for all 16 cases. Generated modules NeighbourRule/L_{fff..ttt}.lean, U_{fff..ttt}.lean (314-334
  lines, 15.5-17.7 kB each): near_* (the places), wit_*_i (touching: one point, 25-27 inequalities by norm_num), not_*_i (not
  touching: two places + the plane, linarith), local_* (TouchN <-> place in the network list). NeighbourRule/Local.lean:
  local_L, local_U. Tactics used: omega, simp, norm_num, linarith, rcases; no sorry, no native_decide, no decide.
  Job nr-m45-build: 18 modules built in 24 s, forbidden words 0, 20 declarations all standard axioms, FINAL ok
  (out/nr_m45_build.log).
- 17 Dec 2026: M6 PARTLY. NeighbourRule/Rule.lean: `theorem neighbour_rule (e : ℤ → Bool) : NeighbourRule e` and
  `touch_count_all` (the count of CellTouch with no hypothesis), built in job nr-m45-build, axioms [propext,
  Classical.choice, Quot.sound]. STILL TO DO for M6: the three-kernel gate (palomar_kcheck.sh on the project, module
  NeighbourRule.Rule, declaration StackingGeometry.neighbour_rule) as a job; copy the 20 modules to the library and commit;
  the doc lines of CellTouch / CellContact that say "not proved in Lean" then need their update (those five modules were
  not edited). The project lakefile got one new lean_lib entry (NeighbourRule, globs NeighbourRule.+). Nothing committed.
- 17 Dec 2026 (Claude, verification): clean rebuild of NeighbourRule.Rule on the host ok; #print axioms StackingGeometry.neighbour_rule = [propext, Classical.choice, Quot.sound]; its statement is CellTouch's NeighbourRule (no redefinition in NeighbourRule/); scan: no sorry/native_decide/decide/axiom. Three-kernel gate launched as job nr-m6-gate.

- 17 Dec 2026: M6 DONE. Job nr-m6-gate: export 147 MB (9 s), nanoda ok (11 s, 0.17 GB), con-ron accepted 19,272 declarations (19 s, 0.48 GB), FINAL ok. The 20 modules committed to the library (lib/NeighbourRule/). Left: M7 (rule paper Theorem 3 'in Lean'; stale 'not proved in Lean' doc lines of CellTouch/CellContact; Palomar entry packaging).
- 17 Dec 2026: M7 step 1 DONE: stale doc lines corrected (CellTouch: NeighbourRule now proved, StackingGeometry.neighbour_rule; CellContact: network = touching cells proved in NeighbourRule.Rule, sigma certificate proved in CellContactLaw.exists_cert); library and host copies identical; host lake build CellContact CellTouch NeighbourRule.Rule ok. Next: Palomar entry (Challenge/Solution, CLAIMS.md, scope sweep, gate).
