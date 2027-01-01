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
3. The new coincidences per shell, dXc(n), after removing a quadratic trend, follow the newest odd level 2n+3
   (correlation 0.62 with Π_{p | 2n+3}(1 − 1/p), n = 5..40) and not the two-form signal τ(n)τ(n+1) (−0.14). The whole-shell
   X(n) shows no such one-form signal (largest correlation 0.34). This fits the reasoning that in the cumulative count arrival
   depends on the size of a level, not on its divisibility, so the n / n+1 offset of Theorem 1 is absent.
4. The increments of R3 grow like n² with arithmetic fluctuations (Jordan-totient type, J₂), so the cumulative counts are not in
   the class 𝒯 of Theorem 1 for a trivial reason (𝒯 has only totients of linear size); the fair question is a class with J₂
   terms as well as φ_ρ terms.

Not done: an exact formula search for C(n) or Xc(n); the half-shell index; the other four solids.
