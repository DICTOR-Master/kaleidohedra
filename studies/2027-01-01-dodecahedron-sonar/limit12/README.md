# Degree 12 in the limit: not silent (1 January 2027)

Question (DICTO's sonar line): is the limit angular distribution of the dodecahedron direction set silent in
harmonic degree 12? Answer: **no. c_12 = 0.0064785832544129784736639… ≠ 0** (proved: exact closed form, rigorous
ball arithmetic). The fast fall of |S_12|/a(n) seen in the pilot (n ≤ 30) is a sign change of S_12(n)/a(n) between
n = 40 and n = 60, not a limit 0.

Labels: **proved (how)**, **observed**, **open**.

## 1. The limit measure (proved, by hand, from the paper's Proposition 1, Lemma 3, Theorems 2 and 3)
With z the map of the paper (Section 4), D_j = conv(z(C), z(P), z(Q)) for middle cone j and [z(C), z(B)] for axis
cone (C, ±A, B), the classes of whole shell n, as points e^{iθ}, tend weakly to μ with

    (216 + 108/π²) μ = (9/2) Σ_{48 middle cones} arg_*(uniform on D_j) + (9/π²) Σ_{12 axis cones} arg_*(uniform on [zC, zB]).

Reasons: a(n) = 12Ψ(n) + 6 + R(n) − M(n) − X(n) (Theorem 2); the interior rays of a middle cone are the positive
triples of the five layers of Proposition 1 (9n²/2 lattice points of the level triangle; Riemann sums of the
continuous function arg z on the closed triangle); the axis classes are the reduced pairs (p, q) with p + q ≤ n + 1, or
p + q odd ≤ 2n + 3 (Lemma 3), density 6/π² on the first triangle and 4/π² on the odd band, and the ratio p/(p + q) is
equidistributed on [0, 1] in both (Möbius inversion), so each axis cone gives 9n²/π² times the uniform law on its
segment; wall rays, mirror rays, M(n) and X(n) = O(n^{3/2+ε}) are o(n²). The uniform law on the triangle (0, a, b)
has the same angle law as the uniform law on the segment [a, b]; a triangle off 0 is the signed fan of its edges.

## 2. Exact c_k (proved: exact computation over L = ℚ(√5, √−3), then rigorous arb balls) — `limit_ck.py`, `limit_form.py`
On a segment, for k = 2m, ∫₀¹ (w/w̄)^m du = α + β Log(ā/b̄) with α, β ∈ L (formula in `limit_ck.py`; checked against
quadrature). Summed over the 60 cones (T = 216 + 108/π²; c_k = ((9/2) M_k + (9/π²) X_k)/T):

    X_12 = −309729/5120 − (95931/2560)φ + (31185/8192)φ(ln 5 − 2 ln φ) + (24429/4096)(2 + φ)√3 π
    M_12 = 386733/1024 + (264447/512)φ + (4455/32)(1 + φ) ln 2 − (31185/8192)φ(ln 5 − 2 ln φ) − (24429/4096)(2 + φ)√3 π
           + √3 [ (63/32)(1 + 3φ)(θ1 − θ2) + 12(7 + 11φ)(θ3 − θ5) + 36(4 + 7φ)(θ6 − θ4) ]
    θ1 = Arg((φ−1)/2 − ω/2), θ2 = Arg(φ/2 + ω/2), θ3 = Arg((φ−1)/2 − (φ/2)ω), θ4 = Arg(φ − 1/2 + ((φ−1)/2)ω),
    θ5 = Arg(φ − 1/2 + (φ/2)ω), θ6 = Arg(φ/2 + ((1−φ)/2)ω),   ω = e^{2πi/3}.

| k | c_k (ball, 400-bit arb) | M_k | X_k |
|---|---|---|---|
| 6 | −0.051693271627220820811164 | −2.78735 | 0.89007 |
| 12 | **0.006478583254412978473664** | 0.27098 | 0.27509 |
| 18 | −0.002561521194938763393836 | −0.15538 | 0.12929 |
| 24 | −0.000887705670521778456860 | −0.05983 | 0.07435 |

Every ball excludes 0 (radius below 10⁻²⁷); the real form of `limit_form.py` and the direct form of `limit_ck.py`
agree ball for ball (full exact coefficients in `limit_form.json`, `limit_ck.json`).

## 3. Why not silent
No symmetry forces it: the axis group (order 12, dihedral on the angle) kills only k ≢ 0 (mod 6). No cancellation
between cone classes: in degree 12 the middle cones (M_12 = 0.271) and the axis cones (X_12 = 0.275) both contribute
positively. The golden log ln 5 − 2 ln φ = 2 ln(√5/φ) enters M and X with opposite coefficients, but their weights
9/2 and 9/π² differ, so it does not cancel.

## 4. Cross-check against the exact direction sets (observed, floats) — `finite_check.py`
Exact class keys (as the pilot, a(n) equal to the table at every n below); S_k(n)/a(n), real parts:

| n | 30 | 40 | 60 | 80 | 160 | 320 | 2·(320) − (160) | limit c_k |
|---|---|---|---|---|---|---|---|---|
| k = 6 | −0.06391 | −0.06032 | −0.05769 | −0.05617 | −0.05402 | −0.05283 | −0.05164 | −0.05169 |
| k = 12 | −0.00286 | −0.00082 | +0.00152 | +0.00268 | +0.00454 | +0.00549 | +0.00644 | +0.00648 |
| k = 18 | −0.01342 | −0.01120 | −0.00821 | −0.00685 | −0.00462 | −0.00359 | −0.00255 | −0.00256 |
| k = 24 | −0.01258 | −0.00946 | −0.00630 | −0.00486 | −0.00280 | −0.00185 | −0.00090 | −0.00089 |

So S_12(n)/a(n) ≈ 0.00648 − 0.30/n (observed): the O(1/n) part (walls, mirror rays, the error of Ψ) is negative and
crosses the limit near n ≈ 46. The angle distribution (folded to one 60° sector, 1° bins) differs from μ by at most
0.0059, 0.0028, 0.0010, 0.0005 in the cumulative distribution at n = 30, 60, 160, 320.

## 5. Lean
Not a good target now. The weak limit needs Riemann sums on a triangle and equidistribution of reduced fractions in
two regions (absent from Mathlib in this form); the sign of c_12 needs enclosures of ln 2, ln 5, ln φ, π and six
arguments to about 10⁻⁶ relative (the terms of M_12 are of size 10³, c_12 of size 10⁻²), beyond Mathlib's current
bounds for log and arctan. The exact segment integral (a rational-function antiderivative) would be provable.

## Reproduce (compute host)
    python3 -I limit12/limit_ck.py limit12/limit_ck.json                    # seconds
    python3 -I limit12/limit_form.py limit12/limit_form.json                # seconds
    python3 -I limit12/finite_check.py input/table_0_320_input.json limit12/finite_check_10_160.json 10 20 30 40 60 80 120 160
    python3 -I limit12/finite_check.py input/table_0_320_input.json limit12/finite_check_240_320.json 240 320   # about 45 s
(`input/table_0_320_input.json` is `results/input-table-0-320.json` of this study.)
