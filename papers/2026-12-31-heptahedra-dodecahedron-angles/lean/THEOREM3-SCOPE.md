# Theorem 3 (the limit 216 + 108/π², Pila route): scope of a Lean proof

Status, 31 December 2026: **scope only.** Theorem 3 says `X(n) ≤ C_ε n^{3/2+ε}` and hence
`a(n)/n² → 216 + 108/π²`. Its proof (paper, Section 5) has two halves of very different size.

## Half 1: the limit from a bound `X(n) = o(n²)` (elementary)

From `DodAngles.dodecahedron_identity` (`a = F − X`) the limit needs:

| step | Mathlib support (v4.35.0-rc2) | estimate (lines) |
|---|---|---|
| `Σ_{m≤x} φ(m) = 3x²/π² + O(x log x)` (Mertens; Hardy–Wright Thm 330) | `ArithmeticFunction.moebius`, `coe_zeta_mul_moebius`, `Nat.sum_totient`, `hasSum_zeta_two` (`Σ 1/n² = π²/6`), `harmonic_le_one_add_log`; the asymptotic itself was **not found** (search for totient with `IsBigO` / `Tendsto` / summatory: no hit) | 300–500 |
| the odd sum `Σ_{m≤x, m odd} φ(m) = 2x²/π² + O(x log x)` (Euler factor at 2: `Σ_{d odd} μ(d)/d² = (6/π²)(4/3)`) | `EulerProduct` files; the factor at 2 by hand | 200–300 |
| `Ψ(n) = 9n²/π² + O(n log n)`, `F(n) = (216 + 108/π²) n² + O(n log n)` | from the two lines above and `dodecahedronBound` | 100 |
| the limit, given `X(n) = o(n²)` | `Filter.Tendsto`, `Asymptotics` | 100 |

So Half 1 is about 700–1000 lines and is independent of the geometry. It would give the limit as soon as
any `o(n²)` bound for `X` is in Lean.

## Half 2: `X(n) ≤ C_ε n^{3/2+ε}` — what is missing

The proof counts the coincidences as integer points on 2208 · 25 surfaces `S_ji(M, M′)` in affine 6-space,
geometrically integral of dimension 2 and degree `δ_ji ≥ 2`, and applies **Pila's theorem** in the form of
Browning, Heath-Brown and Salberger, Duke Math. J. 132 (2006), formula (1.4):
the integer points of height `≤ B` on a geometrically integral affine variety of dimension `μ` and degree
`δ` in `𝔸^ν` number `O_{δ,ε,ν}(B^{μ−1+1/δ+ε})`.

Missing from Mathlib (searched in the Mathlib tree used by the entry, v4.35.0-rc2: no file mentions Pila,
Bombieri, or the determinant method):

1. **Bombieri–Pila** for plane curves (integer points on an irreducible curve of degree `d` in a box of side
   `B`: `O(B^{1/d+ε})`), and its proof tools: the determinant method (Bombieri–Pila's Vandermonde
   determinant and the bound for it by the mean value theorem, or Heath-Brown's p-adic version), Bézout's
   theorem for plane curves (Mathlib has Bézout's identity for rings, not the intersection theorem).
2. **Pila's extension** to varieties of dimension `μ` (by fibering into curves, with uniformity of the
   constant in the degree), which needs: the degree of an affine variety and its behaviour under hyperplane
   sections; geometric integrality of the generic fibre (Bertini-type statements); a uniform bound over the
   family of fibres.
3. **Algebraic geometry facts for the 2208 surfaces**: that `S_ji(M, M′)` is geometrically integral of
   dimension 2 (it is the Zariski closure of the image of an open part of a plane under an injective
   rational map), and that its degree is at least 2 except for the 48 plane pairs. Mathlib has schemes and
   varieties in general, but not degree, Zariski closures of images of rational maps of affine space as
   computable objects, or a decision procedure for geometric integrality; each of these would have to be
   built or replaced by a certificate (for example, the degree `≥ 2` by exhibiting a line meeting the
   surface in two points with a check that it is not contained in it).
4. The finite facts F4 for the 2256 ordered pairs (no common factor of the three forms `Q_ji` for the 2064
   quadratic pairs, the rational root of `det(B0 + x B1)`, the 192 linear pairs with an invertible `Λ`,
   `q_ji ≢ 0`, the 48 plane graphs without a positive partner, `D_ji ≢ 0` for the 576 pairs): finite and
   exact over ℚ, checkable by the kernel in the style of `DodAngles.OneCone` (polynomial identities over
   ℤ, `decide +kernel` on integer data), about 1,000–2,000 lines plus data, split into modules under 110 s.
5. The bad-ray bounds (2) and the axis-class bound (5) of the proof: zeros of a nonzero quadratic form on a
   level plane, `O(M)` points; elementary, about 300–500 lines.

## Size estimate

Half 1: 700–1000 lines. Half 2 without Pila: 1,500–2,500 lines plus data. Pila's theorem itself (with
Bombieri–Pila, the determinant method and the dimension/degree theory it needs): a major library project,
in the order of 10,000–30,000 lines; not realistic for this paper.

## Alternative that avoids Pila

Theorem 4(e) of the paper gives `X(n) = O(n^{1+ε})` without Pila but needs the exact decisions of
Theorem 4(a), (b) and Theorem 5(a) (see THEOREM1-SCOPE.md: cylindrical decomposition certificates,
divisor bound in `ℤ[φ]`); this route is also large, but it is finite plus elementary number theory, and the
same work serves Theorem 1. With either route, Half 1 above then completes the limit.

**Update 1 January 2027.** Theorem 4(a) (156 of 2256 windows: exact witnesses and kernel-checked Positivstellensatz certificates, mirror classes left out), Theorem 4(b) (216 of 6768 wall positions) and Proposition 5(a)-(c) are now in Lean (commit 2eb470ced; modules WinCert ... PropSIco in DodAngles/). The lines above that call them not in Lean are superseded; Theorem 4(c)-(e), Theorem 5 and Lemmas 7, 8 remain.
