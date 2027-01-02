# Pair-complete shells of the dodecahedron build (2 January 2027)

DICTO's idea (2 Jan 2027): "a new definition of shells for the heptahedra when pairs complete as a shell"; "could it step from
first shell: half pair, to full pair steps after that". With Claude (Anthropic).

Script: `scripts/pair_complete.py NMAX` (exact arithmetic over Z[√5], corners of whole shells exactly as the whole-shells
study, reading R1, axis points left out). Pilot to whole shell 40 on the compute host, 36 s. Result: `results/pair_complete_40.json`.
Regression: a(n) of this script = the whole-shell table at every shell 0..40 (FINAL ok).

Definitions: C(n) = classes holding a corner of some whole shell ≤ n (a direction counts once it has arrived: pairs complete);
R3(n) = distinct 3D rays arrived by shell n; Xc(n) = R3(n) − C(n), the completed coincidences; lag of a class = arrival shell of
its second ray − arrival shell of its first.

Findings (pilot, evidence only, not proofs):
1. C, R3, Xc are multiples of 12 at every shell 1..40 (the same 12 symmetries as a(n)).
2. Lags are not one fixed step: lag 1 is the most common (19,488 classes), but lags 0..24 all occur, about 2,000 classes each
   for lags 4..18. Reason: the two rays of a golden pair have levels S and S′ several times S, and a ray of level s first arrives
   near shell s/2, so the lag grows with S.
3. WITHDRAWN (see correction below). The new coincidences per shell, dXc(n), after removing a quadratic trend, follow the newest odd level 2n+3
   (correlation 0.62 with Π_{p | 2n+3}(1 − 1/p), n = 5..40) and not the two-form signal τ(n)τ(n+1) (−0.14). The whole-shell
   X(n) shows no such one-form signal (largest correlation 0.34). This fits the reasoning that in the cumulative count arrival
   depends on the size of a level, not on its divisibility, so the n / n+1 offset of Theorem 1 is absent.
4. The increments of R3 grow like n² with arithmetic fluctuations (Jordan-totient type, J₂), so the cumulative counts are not in
   the class 𝒯 of Theorem 1 for a trivial reason (𝒯 has only totients of linear size); the fair question is a class with J₂
   terms as well as φ_ρ terms.

Not done: an exact formula search for C(n) or Xc(n); the half-shell index; the other four solids.

## Correction and whole parallelepiped shells (2 January 2027, later)

DICTO: "its counting parallelepipeds", "which are stretched cubes", "whole parallelepiped shells". A build half H at layer n and
its window half H' (the point reflection in the cell centre) make one parallelepiped cell; in the frame of its cone (a, b, c) the
cells are unit cubes. A whole shell n holds the second halves of the cells of layer n - 1 and the first halves of layer n.

Correction: Xc and h above counted two trivial families that Theorem 2 leaves out of X: different rays of an axis cone with the
same ratio (beta : gamma) (one class by Lemma 3) and the rays of the six mirror classes. Finding 3 was an effect of them and is
withdrawn. `scripts/shells_x.py` counts X as in Theorem 2 (axis-cone rays, also when reached from a middle cone, count as one
marker per class; the six mirror classes, 16 to 114 rays against at most 3 in any other class, left out). Control: on whole
shells XW(n) = F(n) - a(n) at every shell 1..40 (exact). Result `results/shells_x_40.json`.

Per-shell coincidences, shells 5..40, scatter after a linear fit (relative): whole shells XW 0.136; whole parallelepiped shells,
all corners of both halves XP 0.118, the 8 cell corners only XQ 0.115 (correlation 0.38 with tau(n)tau(n+1)). So the whole
parallelepiped shells are as irregular as the whole shells, and the cell corners show the n, n+1 signature: per-shell
divisibility (cell-corner levels n..n+3) is still there, and the obstruction of Theorem 1 is expected to persist.

Cumulative (pair-complete) count: a ray of level s first arrives at a shell fixed by s and its kind, so the rays arriving at
shell n have level n, n+1, n+2, 2n+1 or 2n+3, and dXC(n) = sum over these forms of h(form), h(s) = rays of level s whose class
already holds an earlier ray: one form per term. Whether h has a totient-type formula is open; h must be recomputed with the
corrected X before any test.

## Shell 60, corrected h(s) (2 January 2027)

`results/shells_x_60.json` (job shellsx60, FINAL ok): control XW(n) = F(n) - a(n) at every shell 1..60; sum of h(s) = XC(60) =
150,576 (consistency). Test of E(s) = sum_{d|s} h(d) for a quasi-polynomial (a Möbius sum of a quasi-polynomial would make E one),
levels 6..60, one quadratic per residue class: largest misfit 157 at period 12 against values near 2,846 (5.5%); periods 1, 2, 6
worse. The misfits for periods 2, 6, 12 equal those of the uncorrected h: the removed trivial families (axis-cone same ratio,
mirror classes) add an exact quasi-polynomial of period 2 to E, as Lemma 3 predicts; the irregular part belongs to the real
coincidences. So no totient-type formula of period <= 12 fits the pair-complete count to level 60. Larger periods (60, needed if
residues mod 5 matter) cannot be tested with 60 levels. Likely cause, not tested: the coincidences of the 2064 quadratic pairs of
cones (conic windows, the part I_q of Theorem 4), whose lattice-point counts in regions bounded by conics are not quasi-polynomial.
