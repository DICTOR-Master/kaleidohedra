# Pila's theorem in Lean: what has to be proved, and the shortest route

Step 1 of the roadmap row PILA'S THEOREM. Written 1 January 2027.

Credit. The theorem and its method are those of E. Bombieri and J. Pila, *The number of
integral points on arcs and ovals*, Duke Math. J. 59 (1989) 337–357, and J. Pila, *Density of
integral and rational points on varieties*, Astérisque 228 (1995) 183–187. The form quoted by
the dodecahedron-angles paper is formula (1.4) of T. D. Browning, D. R. Heath-Brown,
P. Salberger, *Counting rational points on algebraic varieties*, Duke Math. J. 132 (2006)
545–578 (Pila's Theorem A).

Read for this scope: the dodecahedron-angles paper (Sections 4–6, Theorems 2 to 5 and their
proofs), its `lean/THEOREM3-SCOPE.md`, and the Mathlib v4.35.0-rc2 source on the compute host
(names below were found there by grep). Statements about the Bombieri–Pila and Pila papers
themselves are from the dodecahedron-angles paper's own citations, not from the papers: they
were not read for this scope and are marked where used.

## 1. What Theorem 3 really needs

Theorem 3 has two halves (THEOREM3-SCOPE.md).

* Half 1, the limit `a(n)/n² → 216 + 108/π²`, is elementary: Mertens' mean value of the
  totient, its odd-modulus companion, `F(n) = 12Ψ(n) + 216n² + O(n)`, and the identity
  `a = F − X` (already in Lean, `DodAngles.dodecahedron_identity`).
* Half 2 is the bound on the coincidence count `X(n)`. Pila's theorem is used in the proof's
  step (4) only here, and only for the surfaces `S_ji(M, M′)`.

**The limit needs only `X(n) = o(n²)`.** Any exponent strictly below 2 gives both the limit and
an error term; the printed error term `O(n^{3/2+ε})` is exactly what Pila's bound yields with
`δ = 2`, so only the *printed* error term, not the limit, depends on the exponent 3/2.
This is the shape of the statement the Lean proof must reach:

`∃ θ < 2, X(n) = O(n^θ)`  —  and then Half 1 gives the limit.

What form of Pila would be needed if that route were taken at all:

| feature | needed for Theorem 3 | Pila's Theorem A has |
|---|---|---|
| dimension | exactly `μ = 2`, ambient `ν = 6` | every `μ`, `ν` |
| degree | `δ ≥ 2`, and only the finitely many degrees `δ_ji` that occur | every `δ`, with the bound uniform in `δ` |
| uniformity | none: `2208 · 25 = 55,200` fixed varieties, `ε` fixed, constants may depend on all of them | uniform constants, with the factor `exp(12√(d log H log log H))` |
| exponent | any `< 2` suffices for the limit; `1 + 1/δ + ε` reproduces the printed error term | `μ − 1 + 1/δ + ε` |

So the full uniform theorem is far more than Theorem 3 uses: the target is a single fixed
geometrically integral surface of degree at least 2 in `𝔸⁶`, integer points of height `≤ B`,
with a constant allowed to depend on everything.

## 2. The weaker route, and why it replaces Pila here

The surfaces of the proof are not general: `S_ji(M, M′)` is by construction the image of the
level plane under `T ↦ (T, M′·Q_ji(T)/q_ji(T))`, and the projection to `T` is injective. So an
integer point of `S_ji(M, M′)` of height `≤ 2n + 4` is exactly an integer triple `T` of level
`M` for which the partner triple is integral. Writing `Q_ji(T) = g·P` with `P` primitive and
`p` the level of `P`, integrality of `M′Q_ji(T)/q_ji(T)` says `p | M′`: the presence condition
of Proposition 2. The counting problem on these surfaces is therefore the same divisor problem
that Theorem 4 treats, not a general algebraic-geometry problem. (Reasoning from the paper's
own construction, step (3) of the proof of Theorem 3; it is not stated there in this form.)

Consequently the paper already contains a Pila-free route to a bound far stronger than needed:
Theorem 4(e), `X(n) = O(n^{1+ε})`, whose ingredients are

* Theorem 4(a) (156 of 2256 ordered pairs have a non-empty window) and Theorem 4(b) (216 of
  6768 wall positions) — **already in Lean** (modules `DodAngles/WinCert.lean`, `WinD0–WinD22`,
  `WinMain`, `WinNE`, `WallCert.lean`, `WallD0–WallD51`, `WallMain`, `WallNE`, commit
  2eb470ced; see the 1 January 2027 update in THEOREM3-SCOPE.md);
* Theorem 4(c) (the decomposition of `X`), 4(d) (`κ`), and Theorem 5(a) (the bound on `I_q`,
  by levels written as norms in `ℤ[φ]`, contents, and the divisor bound in `ℤ[φ]`), 5(b), 5(c);
* elementary number theory only: no variety, no degree, no Bézout, no determinant method.

**Recommendation.** Do not formalise Pila's theorem for Theorem 3. The shortest route to the
limit in Lean is:

1. **Half 1** (Mertens and the odd companion, ~700–1000 lines, independent of the geometry).
2. **A Pila-free `o(n²)` bound for `X`**, via Theorem 4: the 2100 empty windows are already
   decided in Lean, the closed families `A`–`E`, `L`, `S`, `Q` are divisor sums with elementary
   bounds, and only `I_q` (the 108 quadratic pairs) needs work. For the limit, `I_q(n) = o(n²)`
   suffices — much weaker than Theorem 5(a)'s `O(n^{1+ε})`, and reachable by the level-content
   argument alone (a ray of level `S` inside cone `j` has partner level of size `≍ S²/content`,
   which must divide one of five numbers of size `≤ 2n + 3`). This is an assessment of the
   route, not a proof; it has not been written out.

Pila's theorem remains worth having as a foundation in its own right (it is a roadmap row), but
it is not on the critical path of the dodecahedron paper, and nothing else in the entries needs
it today.

## 3. What Mathlib v4.35.0-rc2 has and lacks

Found by grep in the Mathlib source on the compute host (file paths relative to `Mathlib/`).

**Has.**

* Vandermonde: `Matrix.vandermonde`, `Matrix.projVandermonde`, `Matrix.rectVandermonde`,
  `Matrix.det_vandermonde`, `Matrix.det_projVandermonde`, `Matrix.det_vandermonde_eq_zero_iff`,
  `Matrix.superFactorial_dvd_vandermonde_det` (`LinearAlgebra/Vandermonde.lean`).
* **The algebraic half of the Bombieri–Pila determinant identity is already there**:
  `Matrix.eval_matrixOfPolynomials_eq_vandermonde_mul_matrixOfPolynomials` (the matrix of
  values `p_j(v_i)` equals `vandermonde v` times the coefficient matrix, for `natDegree (p i) ≤ i`)
  and `Matrix.det_eval_matrixOfPolynomials_eq_det_vandermonde` (equality of determinants for a
  monic family of exact degrees), with `Matrix.det_matrixOfPolynomials`
  (`LinearAlgebra/Matrix/Block.lean:415`). So `det(f_i(x_j)) = det(coefficients)·V(x)` for
  polynomial `f_i` needs no new work.
* Singular matrices and kernels: `Matrix.exists_mulVec_eq_zero_iff`,
  `Matrix.exists_vecMul_eq_zero_iff` (`LinearAlgebra/Matrix/ToLinearEquiv.lean`),
  `RingHom.map_det`, `Int.cast_det`, `Rat.cast_det`
  (`LinearAlgebra/Matrix/Determinant/Basic.lean`).
* Resultants, as a Bézout substitute: `Polynomial.sylvester`, `Polynomial.resultant`,
  `Polynomial.resultant_eq_zero_iff` (over a field: vanishing resultant iff not coprime),
  `Polynomial.isUnit_resultant_iff_isCoprime` (`RingTheory/Polynomial/Resultant/Basic.lean`,
  1025 lines).
* Schwartz–Zippel: `MvPolynomial.schwartz_zippel_sup_sum`,
  `schwartz_zippel_sum_degreeOf`, `schwartz_zippel_totalDegree`
  (`Algebra/MvPolynomial/SchwartzZippel.lean`); also `Combinatorics/Nullstellensatz.lean`.
* Mean value theorem: `exists_hasDerivAt_eq_slope`, `exists_deriv_eq_slope`
  (`Analysis/Calculus/Deriv/MeanValue.lean`); Hilbert polynomials of graded modules
  (`RingTheory/Polynomial/HilbertPoly.lean`).

**Lacks** (no file in the tree mentions them; searched for Pila, Bombieri, determinant method,
divided differences, intersection multiplicity, lattice/integer point counts):

* Bombieri–Pila itself, and the determinant method in any form.
* Divided differences, and therefore the analytic half of the mean value lemma
  (`|det(f_i(x_j))| ≤ |V(x)|·(derivative bound)`): this needs iterated application of the mean
  value theorem to a family of functions, with no support in the library.
* Bézout's theorem for plane curves (intersection multiplicity, degree of a projective curve).
  Only Bézout's *identity* for rings (`RingTheory/Bezout.lean`) and the resultant above.
* The degree of an affine or projective variety, its behaviour under hyperplane sections, and
  geometric integrality as a usable hypothesis.
* Counting integer points in a box on a variety: no notion, no asymptotics, no `IsBigO`
  statement of that kind.
* The summatory totient `Σ_{m≤x} φ(m) = 3x²/π² + O(x log x)` (Mertens) — needed by Half 1, and
  confirmed absent again here.

## 4. What is in Lean from this step

`Pila/Determinant.lean` (checked with `lake env lean` against Mathlib v4.35.0-rc2; the
`lakefile.toml` and `lean-toolchain` are provided for a later standalone build, which has not
been run). Three theorems, no `sorry`, no new axioms, no `native_decide`; all three print
`[propext, Classical.choice, Quot.sound]`.

1. `Pila.det_eq_zero_of_abs_lt_one` — an integer determinant of absolute value below 1 is 0
   (step (b) of the determinant method: the analytic estimate becomes an exact algebraic fact).
2. `Pila.exists_nonzero_comb_of_abs_det_lt_one` — such a matrix annihilates a nonzero rational
   vector: one nontrivial rational relation among the columns, valid at every row.
3. `Pila.exists_curve_of_abs_det_lt_one` — the determinant method for plane curves: `N` integer
   points and `N` distinct monomials of total degree at most `d` whose determinant is below 1 in
   absolute value give a nonzero `p ∈ ℚ[x, y]` with `totalDegree p ≤ d` vanishing at all `N`
   points.

`controls/Control.lean` is the control: the same script with the bound `|det| < 2`, which must fail
to compile (the 1×1 matrix `(1)` refutes it). It fails at `linarith`, as required.

Not done, and the next step: the mean value lemma (a) of the determinant method, which is where
smoothness and the shortness of the arc enter. Honest estimate: this is the hard half. It needs
divided differences for a family of functions and an iterated mean value argument (H. A. Schwarz'
determinant identity), neither in Mathlib; several hundred lines of analysis at least, and the
first place where the work stops being formal algebra. Since section 2 above recommends not
putting Pila on the critical path of Theorem 3, that lemma should be taken up only as a
foundation in its own right.
