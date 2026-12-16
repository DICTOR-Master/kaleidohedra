# Plan: inclined 7-II off the glide axes (DICTO 16 Dec 2026, "plan search")

**Question.** For a convex type-2 pentagon P (normal form lean2(a2, b1, b2, l), four parameters) and a lean in any direction, the
squeezed pentagon P' = SP, S = [[1, q], [q, r]], r > q^2: when is P' a pentagon of one of the fifteen tiling types, apart from the known
leans along or across the glide axis (q = 0, Proposition 4)? Each such lean gives a new space-filling inclined prism (Proposition 3);
if there is none, Proposition 6 extends to every inclined 7-II (column route), and Section 6's open point "inclined 7-II off its glide
axes (four parameters, not searched)" closes.

**Reduction (no computation).** Target types 3 to 9 are already answered: SP of type k with P of type 2 is the same as P' = SP of type k
with S^-1 P' of type 2, and the family searches 7-III to 7-IX tested target type 2 for every member of types 3-9 (Propositions 5, 6).
Target type 1 (two parallel sides) is impossible for a P without parallel sides (affine maps keep parallels). Left: targets 2 and 10-15.

**Stage 1, pilot (done 16 Dec, incl_7II_pilot.py, results/incl_7II_pilot_2026-12-16.log, FINAL ok).** Two exact convex members, targets
1, 2, 10-15, all ten labellings (160 cases): targets 10-15 have no complex solution at all; target 2 has the line q = 0 (control ok)
and otherwise only non-real points. So nothing new at generic members.

**Stage 2, target 2 (two conditions, two unknowns).** The solutions are finitely many points for each member, and they can turn real on
an open set of members, so samples do not decide it. Exact route: with the four parameters symbolic, the lex basis has q linear in r
and r quadratic (as at the pilot members); real points need the discriminant D(a2, b1, b2, l) >= 0, then r > q^2 and convexity.
Show D < 0 on the convex region (sum of squares or a certified sign), or describe the region where it is not. Each labelling (10).
Control: the q = 0 line in the normal form's labelling; a planted member where a real point is forced (choose S, solve for P).

**Stage 3, targets 10-15 (more conditions than unknowns).** Eliminate q, r by resultants (python-flint, as for 7-V) to the members'
subvariety in (a2, b1, b2, l), intersect with the convex region, test what is left exactly; certify as for 7-V if the bases do not finish.

**Machines.** Stage 2 symbolic bases on the main machine (ten labellings in parallel); stage 3 resultant chains split between both
machines. Every run through dbbjob.sh with a plan and controls; pilots first (one labelling, five minutes).

**Outcome.** Either new space-filling inclined prisms (Proposition 5 grows) or the column route excluded for every inclined 7-II.
The question whether a prism can fill space other than by columns stays open either way (Section 6 (a)).
