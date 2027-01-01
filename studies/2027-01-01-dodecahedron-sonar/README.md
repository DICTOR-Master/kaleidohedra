# Dodecahedron count: sonar / silent-number pilot (1 January 2027)

DICTO's idea: apply the harmonic ("sonar", silent-number) methods of #109 Silent Running to the direction
count a(n) = F(n) − X(n) of the dodecahedron build of the DICTO Heptahedra, which has no formula of totient
type (dodecahedron-angles paper, Theorem 1), and look for signs of a formula of a wider kind
(characters, representation numbers). One careful pass; a pilot.

Labels: **proved (how)**, **observed** (computed, unexplained), **no signal**.

## Inputs
- `results/input-table-0-320.json`: the exact table of whole shells 0..320 (a, F, X, X_lin, X_quad and the golden
  maps A..E per shell) from the study record of the paper; `t1_spectrum.py` checks it against the paper's
  `data/dodecahedron-a-F-X-0-320.tsv` (X and X_lin agree at every n).
- `scripts/dgeo.py`: the exact Z[phi] geometry of the build (copied unchanged from the study record).

## Task 1. Spectrum of the remainder (`scripts/t1_spectrum.py`, `results/t1_spectrum.*`)
Fit, exact least squares over Q, n = 1..320: a linear quasi-polynomial of period 12 plus c1 φ(n) + … + c5 φ(2n+3)
(the five presence forms); fitted for X, X_lin, X_quad = X − X_lin, and each golden map A..E. R² = 0.91 (X).
Spectra of the exact residual: floats, exploratory.
- **No signal at golden frequencies.** Power at 1/φ² (= 1/φ aliased) and at 1/(2φ) is at or below the median
  (0.07 and 2.4 × median for X); 2/5 at median.
- **Observed: peaks at small rational frequencies** 1/10, 2/11, 1/8, 2/9 (40 to 100 × median), and residue-class
  structure of the residual modulo 10, 11, 8, 14, 16 (between-class shares 10 to 33 %). Modulo 10 the residual is
  high when 10 divides n, n+1 or n+2; modulo 11 (strongest in the map B: share 0.33) it is high exactly at
  n ≡ 4, 5 (mod 11), i.e. when 11 divides 2n+3 or 2n+1. Prime 5 is not special: the mod-5 share (0.03) is below
  the mod-7 share (0.05). Likely mechanism (not proved): Ramanujan-type peaks of sums over pairs of divisors
  (S | ℓ(n), S′ | ℓ′(n)) whose ratio S′/S is confined to the window of each golden map (Lemma 7), which favours
  small-height ratios; no hidden period beyond these.

## Task 2. Conic counts as representation numbers (`scripts/t2_conics.py`, `results/t2_conics.*`)
Axis conics of Table 2 (level s of the ray; R(s) = rays of level s):
- **S1, proved (by hand, checked to s = 20000):** level (x+y)², so R(s) = φ(√s)/2 for square s > 4, else 0
  (x < y coprime with x + y = √s). S1(n) is therefore a sum, over the five forms N, of Σ_{r² | N} φ(r)/2
  (with presence and axis-presence conditions): a multiplicative function of one linear form at a time, of the
  same square-divisor type as family T (Theorem 5(a)). Outside 𝒯, but a closed divisor form.
- **S4b, observed (no exact fit):** level 2x² − y², discriminant 8 (ℚ(√2), not ℚ(√5)). Over a full fundamental
  domain of the automorphs, the count equals ν(m) = #{b mod 2m : b² ≡ 8 (mod 4m)} (classical; checked m ≤ 3000).
  The window √(3/2) > y/x > 1 is not a union of automorph orbits: R(m) = ν(m)/2 fails at 1719 of 2727 m, and
  Σ R / Σ ν = 0.2469 against the window's share of the hyperbolic angle 0.2471: equidistribution, not a character
  identity.
- **S4a, proved (form):** level xy/g with a ratio window on x/y: a restricted divisor count, R(s) ≤ τ(12s), ≤ 3.

Interior quadratic pairs (one representative ordered pair per type pair; partner found by the exact coplanarity
equations and confirmed by the exact class keys, levels s ≤ 36). On a level plane the partner's level is a
quadratic polynomial in the ray; the discriminant of its quadratic part (exact integers):
- **observed:** a perfect square (the level conics are hyperbolas with rational asymptotes: divisor-type counts)
  for types (1,7), (1,8), (1,10), (3,10), (4,10); zero (parabolas: square type, as family T) for (3,4), (7,8)
  and (4,3); 865·400² for (1,4), (7,10) and their reverses (865 = 5·173: an irreducible indefinite form,
  character of ℚ(√865), not of conductor 5).
- **No χ₅ found anywhere.** The character of ℚ(√5) appears in none of the conic level forms tested.

## Task 3. Silence of the direction set (`scripts/t3_silence.py`, `results/t3_silence.*`)
Classes of whole shell n as points e^{iθ} on the circle; tone S_k(n) = Σ e^{ikθ}.
- **Proved (symmetry):** silent in every degree k not divisible by 6 (the set is invariant under the rotation by
  60°: the 3-fold rotation and central inversion). Float check: |S_k| < 4·10⁻¹⁵·a(n), n ≤ 30.
- **Proved (exact modular computation), n = 1..30:** not silent in any degree k = 6, 12, …, 60. For k = 6j,
  S_k = Σ w^{3j}, w = z/z̄ ∈ ℚ(√5, ω); each sum is non-zero modulo a prime ideal above p for p ≡ 1 (mod 15)
  near 2³⁰ (three primes, every denominator a unit), hence non-zero. Class counts equal a(n) of the table.
- **No silence pattern in n.** Observed (floats): |S_6|/a → about 0.064, |S_18|, |S_24|, |S_30| about 0.01, while
  |S_12|/a falls fast (0.097, 0.024, 0.0078, 0.0029 at n = 1, 10, 20, 30): the limit angular measure may be
  silent in degree 12 (asymptotic near-silence, unexplained).

## Verdict
A formula of a wider kind looks possible in the form the paper already points to: sums over divisors of the five
linear forms, single (square-divisor type: S1, family T) or paired with a ratio window (golden maps, Lemma 7).
The harmonic tests found no character of conductor 5, no golden frequency and no non-trivial silence; the
classical character sums (ν for discriminant 8) appear only over full automorph orbits, which the windows cut.

## Next step (recommended)
Compute the limit angular measure exactly (middle cones: projected level triangles; axis cones: Farey density) and
its 12th Fourier coefficient, to prove or refute asymptotic silence in degree 12.

## Reproduce (compute host, about a minute each)
    python3 -I scripts/t1_spectrum.py results/input-table-0-320.json <paper>/data/dodecahedron-a-F-X-0-320.tsv results/t1_spectrum.json
    python3 -I scripts/t2_conics.py 20000 36 results/t2_conics.json
    python3 -I scripts/t3_silence.py 30 10 results/input-table-0-320.json results/t3_silence.json
