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
| M1 | Certificate generator (Python, exact rationals) | for each of the 384 cells (192 windows x 2 atoms): near-atom list, a witness point with strict margins for every touching neighbour, a Farkas certificate for every non-neighbour in range; self-check exact; reproduces the totals 16/14/13/11 | open |
| M2 | Far field in Lean | lemma: an atom at distance >= 3/2 from a never bounds the cell of a (bisector at >= 3/4, cell corners at dist^2 < 9/16); from `three_le_dist`, `dist_sq` | open |
| M3 | Window in Lean | the atoms within distance 3/2 of an atom of layer t are determined by e on t-3 .. t+3 (3 x 2 x 32 cases); reduction of `∀ e` to the 192 windows | open |
| M4 | Touching direction | generated Lean per window: each network neighbour has its witness point (linarith / norm_num on rationals) | open |
| M5 | Non-touching direction | generated Lean per window: each other candidate excluded by its Farkas certificate (linear_combination) | open |
| M6 | Assembly and gate | `neighbour_rule` proved; `#print axioms` standard; palomar_kcheck.sh FINAL ok; committed to the library | open |
| M7 | Paper and entry | rule paper Theorem 3 marked "in Lean"; Palomar entry packaging (Challenge/Solution, CLAIMS.md, scope sweep) | open |

## Log
- 17 Dec 2026: M0 done (this file; host folder NeighbourRule/; followups line). Fable briefed for M1-M3 (background).
