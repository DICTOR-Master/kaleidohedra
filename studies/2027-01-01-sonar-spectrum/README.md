# Sonar spectrum of the heptahedra builds (1 January 2027)

Every harmonic c_k of the limit angle distribution round the axis, in closed form, for the five Platonic builds.

Known: the dodecahedron limit measure μ and c_6, c_12, c_18, c_24 (study 2027-01-01-dodecahedron-sonar, `limit12/`).
New: μ for the tetrahedron, cube, octahedron and icosahedron builds; a closed formula for c_k at every k for all
five; no silent degree beyond symmetry in any of them (proved); the asymptotics. Labels: **proved (how)**,
**observed**, **open**. Angles are measured from the projection of a corner next to the axis (T, O: a corner of a
face at A; C: a face centre; I: a neighbour of A; D: the z-map of the dodecahedron study), so c_k is real.
The Johnson deltahedra builds are not done: the deltahedra paper defines no direction count round an axis.

## 1. The limit measures (proved, by hand, from the counts paper)
S_k(n) = Σ e^{ikθ} over the directions of whole shell n, c_k = lim S_k(n)/a(n).
- **O, T, C.** Lemma 3 and the proofs of Theorem 1: every direction of a sector (90°, 120°, 60°) is a reduced pair
  (p, q) on the basis v₁, v₂ of the sector's edges (|v₁| = |v₂|). For every set the count uses (p + q ≤ x; p + q odd
  in a band; T: p, q odd, p + q even in a residue class mod 6; C: even entry divisible by 4), u = p/(p + q) is
  equidistributed on [0, 1] (Möbius inversion; each congruence condition is asymptotically independent of p/(p + q)), so each sector
  carries arg_*(uniform on [v₁, v₂]): density sec²ψ / (2N tan β) on each sector, ψ from the bisector, β = π/N,
  N = 3, 4, 6. The same holds for the pairs of the fourth cone of T, so **the tetrahedron has one limit measure**,
  though a(n)/n² has two limits (observed agreement at n = 480, 481, 482 below).
- **I.** As for D (dodecahedron study): (45 + 90/π²) μ = (9/2) Σ_{10 middle faces} arg_*(uniform on the projected
  face) + (9/π²) Σ_{10 faces at ±A} arg_*(uniform on the projected opposite edge) (proof of Theorem 1(d): 9n²/2
  positive triples per middle cone, Ψ(n) ~ 9n²/π² pairs per axis cone, coincidences and walls o(n²)).
- In all five the density of μ is continuous (triangle pushforwards vanish at their extreme angles; touching axis
  segments are mirror images); its derivative jumps at finitely many angles.

## 2. Closed formula for c_k (proved: by hand, and checked)
**T, O, C** (N = 3, 4, 6; k ≡ 0 mod N):

    c_k = (−1)^{k/N} cot(π/N) F_k(π/N),     F_k(β) = ∫₀^β cos(kψ) sec²ψ dψ,
    k = 2m:    (−1)^m F_{2m}(β)   = tan β − 2mβ − 2 Σ_{i=1}^{m−1} (m−i)(−1)^i sin(2iβ)/i
    k = 2m+1:  (−1)^m F_{2m+1}(β) = (2m+1) artanh(sin β) + 4 Σ_{i=1}^{m} (m−i+1)(−1)^i sin((2i−1)β)/(2i−1)

The even case is the integrated Fejér kernel: cos²ψ (2m + 4 Σ (m−i)(−1)^i cos 2iψ) = 1 − (−1)^m cos 2mψ.
Values: **O** c_k ∈ ℚ + ℚπ (c_4 = π − 3, c_8 = 19/3 − 2π); **C** ℚ + ℚ√3π (c_6 = 11/2 − √3π); **T** even k
ℚ + ℚ√3π (c_6 = 2π/√3 − 7/2), odd k ℚ + ℚ√3 ln(2+√3) (c_3 = √3 ln(2+√3) − 2).

**Hypergeometric form.** On one segment, with ψ the angle from the foot of the perpendicular, x = e^{2iψ}, a = k/2 + 1,
∫ e^{ikψ} sec²ψ dψ = −2i G(x), G(x) = (x^a/a) ₂F₁(2, a; a+1; −x) = ∫₀^x t^{a−1}(1+t)^{−2} dt, the incomplete beta
function B_{−x}(a, −1) up to sign (DLMF 8.17.7; series DLMF 15.2.1; MathWorld "Incomplete Beta Function"). For T, O, C:

    c_k = (−1)^{k/N} · (2 cot(π/N)/(k/2+1)) · Im[ e^{i(k+2)π/N} ₂F₁(2, k/2+1; k/2+2; −e^{2πi/N}) ].

It is a Gauss ₂F₁ in form only: a is an integer or half-integer, and at each k it reduces to the elementary values
above. No Gegenbauer function appears. Checked (`hyp_check.py`): ₂F₁ form, elementary form and direct quadrature
agree to 70 digits (differences below 10⁻⁷⁰) for segments of all five builds, k from 3 to 120, and the single formula for every k ≤ 120.

**I, D.** c_k = Σ over 40 (I) or 156 (D) segment pieces of w · I_{k/2}(a, b), I_m = α + β Log(ā/b̄) with α, β finite
binomial sums in m (formula in `scripts/spec.py`): elementary at every k, with the same transcendental constants
for every k. **I:** all ten projected corners have one radius and angles in 36°ℤ, so the Log is iπ·ℚ: no logarithm;
c_k = ((9/2)M_k + (9/π²)X_k)/(45 + 90/π²) with M_k, X_k ∈ ℚ(φ) + ℚ(φ)·sπ, s = √(10+2√5) (form proved; the
coefficients, e.g. M_10 = (1635 + 2225φ − (108 + 204φ)sπ)/6, X_10 = (−315 − 125φ + (24 + 12φ)sπ)/6, found by integer
relation search and checked on 300-digit balls to 10⁻²⁵⁰, k ≤ 60: observed). **D:** ln 2, ln 5, ln φ, √3π and six
arguments (dodecahedron study), elementary (log/arctan).

## 3. Silent degrees and asymptotics (proved: integration by parts + rigorous balls, `spec.py`)
With A = Σ jumps of the density's derivative, c_k = −A(k)/k² + R, |R| ≤ (Σ|jumps of f″| + ∫|f‴|)/k³:

| build | c_k as k → ∞ | sign fixed for | balls (arb, 1200 bits) | silent degrees |
|---|---|---|---|---|
| T | 8/k² + O(k⁻⁴) | k > 5.63 | k ≤ 120 | none; all c_k > 0 |
| O | 4/k² + O(k⁻⁴) | k > 3.5 | k ≤ 120 | none; all c_k > 0 |
| C | 8/(3k²) + O(k⁻⁴) | k > 2.17 | k ≤ 120 | none; all c_k > 0 |
| I | −0.6214176320353616/k² + O(k⁻⁴) | k > 67.9 | k ≤ 120 | none; all c_k < 0 |
| D | −0.3635859404271807/k² − 18.5643 sin(kθ₁)/k³ + O(k⁻⁴) | k > 465.4 | k ≤ 462 | none; c_k < 0 except k = 12, 30 |

T, O, C: 2 sec²(π/N)/k², the jumps at the sector edges. θ₁ = arctan(√3/φ³) = 22.2387560930°, where f″ jumps; θ₁/π
is irrational (its tangent point lies in ℚ(√5, √−3), whose roots of unity are sixth roots), so kθ₁ is dense mod 2π.
Every ball excludes 0, so no k (beyond the multiples of N forced by symmetry) gives c_k = 0, for any k.

## 4. Cross-check against the exact direction sets (observed, floats) — `finite.py`
a(n) equals the paper's data and Theorem 1 at every n below. S_k(n)/a(n) against c_k:

| build | k | c_k | n = 120 | n = 240 | n = 480 | 2S(480) − S(240) |
|---|---|---|---|---|---|---|
| T | 3 | 0.2810380 | 0.2807989 | 0.2809022 | 0.2810423 | 0.2811823 |
| T | 12 | 0.0448025 | 0.0444667 | 0.0446273 | 0.0448266 | 0.0450259 |
| O | 4 | 0.1415927 | 0.1412956 | 0.1414953 | 0.1415859 | 0.1416764 |
| C | 6 | 0.0586019 | 0.0585738 | 0.0585132 | 0.0586040 | 0.0586948 |
| I | 10 | −0.0023487 | −0.0063247 | −0.0043676 | −0.0033444 | −0.0023212 |
| I | 20 | −0.0012350 | −0.0052365 | −0.0032241 | −0.0022150 | −0.0012059 |

D (n = 60, 120, 240; Richardson 2S(240) − S(120)): k = 6: −0.05198 (c −0.05169); 12: 0.00642 (0.00648); 18: −0.00251
(−0.00256); 30: 0.00020 (0.00017). T at n = 481, 482 (other classes mod 3): k = 3: 0.28103, 0.28107. I and D carry
an O(1/n) part (about −0.3/n to −0.5/n) that the 1/n correction removes; for T, O, C the finite error is already small and
fluctuates (totient sums), so the correction does not always help. Higher k converge more slowly (to k = 60 in the logs).

## 5. What suits Lean
Best: the Fejér identity and its integral, ∫₀^β cos(2mψ) sec²ψ dψ in closed form for every m (trigonometric identity
by induction on m, then `intervalIntegral.integral_eq_sub_of_hasDerivAt`), with the instances c_4 = π − 3
(octahedron), c_6 = 11/2 − √3π (cube), c_6 = 2π/√3 − 7/2 (tetrahedron). Next: the integration-by-parts bound, which
gives "c_k > 0 for every k" for O and C with no numerics at all (k > 3.5, k > 2.17). Not now: the weak limit
(equidistribution of reduced fractions, absent from Mathlib in this form) and the I, D balls.

## Reproduce (compute host; each under a minute)
    python3 -I scripts/spec.py 120 results/spec_TOCI.json TOCI
    python3 -I scripts/spec.py 120 results/spec_D.json D              # balls to k = 466
    python3 -I scripts/hyp_check.py results/hyp_check.json
    python3 -I scripts/ico_form.py 60 results/ico_form.json
    python3 -I scripts/finite.py TOC results/spec_TOCI.json <counts paper>/data results/finite_TOC.json 60 120 240 480
    python3 -I scripts/finite.py T results/spec_TOCI.json <counts paper>/data results/finite_T_classes.json 241 242 481 482
    python3 -I scripts/finite.py I results/spec_TOCI.json <counts paper>/data results/finite_I.json 60 120 240 480
    python3 -I scripts/finite.py D results/spec_D.json <counts paper>/data results/finite_D.json 60 120 240
(`spec.py` and `finite.py` use `dgeo.py` of the dodecahedron study by relative path.)
