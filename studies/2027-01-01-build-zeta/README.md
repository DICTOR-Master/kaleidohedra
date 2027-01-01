# Zeta functions of the heptahedra builds (1 January 2027)

DICTO's decision (part 2, after the sonar spectrum): for each Platonic build find Z(s) = Σ_{n≥1} a(n) n^{−s}, a(n) the
direction count of whole shell n (counts paper, Theorem 1; dodecahedron-angles paper for D).
Labels: **proved (how)**, **observed**, **open**. Notation: G(s) = ζ(s−1)/ζ(s) = Σ φ(m) m^{−s}; χ₄, χ₃ the non-principal
characters mod 4 and 3; B_k Bernoulli polynomials; ζ(s, x) Hurwitz.

## 1. The method (proved, by hand)
Every formula of Theorem 1 is a(n) = Q(n) + Σ_atoms c Σ_{m ≡ r (L)} g(m)[n ∈ S(m)], g = φ or q (q(m) = #{r ≤ m/4 : (r, m) = 1}),
and S(m) the n ≡ e (mod P) in a range [lo(m), hi(m)] that is linear in m on the class (atoms listed in `results/zeta_builds.json`).
Swapping the sums (positive terms, Re s > 3):

    Z(s) = Z_Q(s) + Σ_atoms c Σ_m g(m) P^{−s} [ ζ(s, lo(m)/P) − ζ(s, (hi(m)+P)/P) ]    (Hurwitz form; finitely many small m exact)

With lo(m)/P = m/(αP) + b and the expansion ζ(s, x + b) ~ Σ_k (−1)^k B_k(b)/k! · Γ(s+k−1)/Γ(s) · x^{1−s−k}:

    Σ_m g(m) P^{−s} ζ(s, m/(αP) + b) = P^{−s} Σ_{k<K} (−1)^k B_k(b)/k! · Γ(s+k−1)/Γ(s) · (αP)^{s+k−1} · W(s+k−1) + R_K(s),

W = Σ_{m ≡ r (L)} g(m) m^{−s}, R_K holomorphic for Re s > 3 − K. So **every Z is meromorphic on ℂ**. The W are exact:
odd m: G·(1−2^{1−s})/(1−2^{−s}); classes mod 6 through L(s−1, χ₃)/L(s, χ₃) and Euler factors at 2, 3; and for q
(new identity, **proved** by Möbius inversion of ⌊m/4d⌋, checked for odd m ≤ 20001):

    4q(m) = φ(m) − 2[m = 1] + Σ_{d|m} μ(d) χ₄(m/d)   (m odd),
    Σ_{m odd} q(m) m^{−s} = G_odd(s)/4 − 1/2 + L(s, χ₄)/(4ζ(s)(1 − 2^{−s})),
    Σ_{m odd} q(m) χ₄(m) m^{−s} = L(s−1, χ₄)/(4L(s, χ₄)) − 1/2 + ζ(s)(1 − 2^{−s})/(4L(s, χ₄)).

## 2. Z(s) per build (proved, by hand; all checked, §4)
The k = 0 terms add up to one closed principal part; H(s) (the k ≥ 1 terms) is meromorphic with, in Re s > 1, one simple pole, at s = 2:

| build | Z(s) = principal part + H(s) | Res s=3 | Res s=2 | Res s=1+ρ (ρ a zero of ζ) |
|---|---|---|---|---|
| O | 4(2^{s−1}−1) ζ(s−2)/((s−1)ζ(s−1)) + 4ζ(s) | 36/π² | 140/π² | 4(2^ρ−1)ζ(ρ−1)/(ρζ′(ρ)) |
| T | (3·2^{s−1}−1) ζ(s−2)/((s−1)ζ(s−1)) + 3ζ(s) | 33/π² | 459/(4π²) | (3·2^ρ−1)ζ(ρ−1)/(ρζ′(ρ)) |
| C | 3·4^{s−1}(ζ(s−2) + L(s−1,χ₄))/((s−1)ζ(s−1)) − 6(4^{s−1}−2^{s−1})/(s−1) + 6ζ(s) | 144/π² | 456/π² | 3·4^ρ(ζ(ρ−1)+L(ρ,χ₄))/(ρζ′(ρ)) |
| I | 10(2^{s−1}−1) ζ(s−2)/((s−1)ζ(s−1)) + 45ζ(s−2) + 20ζ(s−1) + (40 − 5(1−2^{−s}) − 20·3^{−s})ζ(s) | 45 + 90/π² | 20 + 350/π² | 10(2^ρ−1)ζ(ρ−1)/(ρζ′(ρ)) |
| F (of D) | 12(2^{s−1}−1) ζ(s−2)/((s−1)ζ(s−1)) + 216ζ(s−2) + 258ζ(s−1) + (129 − 3(1−2^{1−s}) − 120·3^{−s})ζ(s) | 216 + 108/π² | 258 + 420/π² | 12(2^ρ−1)ζ(ρ−1)/(ρζ′(ρ)) |

- **Abscissa of convergence 3** for all (a(n) ≍ n², positive terms). **Poles in Re s > 1:** exactly s = 3 (simple), s = 2 (simple)
  and s = 1 + ρ for the non-trivial zeros ρ (order = multiplicity of ρ). The twisted parts (χ₃ in T, χ₄ in C) cancel in the
  k = 0 terms (the two classes have the same α and P), so no zero of L(s, χ₃) or L(s, χ₄) gives a pole there.
- **Residue at 3 = the growth constant** of Corollary 2 (O, C, I). For T it is 33/π², the mean (2·261/8 + 135/4)/3 of the two
  limits; split by n mod 3 (the n-classes of the atoms) it gives 261/(8π²) for n ≡ 0, 1 and 135/(4π²) for n ≡ 2 (by hand).
- **Residues at 1 + ρ non-zero:** O, I, F, T proved (|2^ρ| ≠ 1, |3·2^ρ| > 1, and ζ(ρ−1) ≠ 0 since −1 < Re(ρ−1) < 0).
  So for O, T, I, F: the Riemann hypothesis ⇔ Z − (poles at 3, 2) is holomorphic in Re s > 3/2. C: non-zero at the first two
  zeros (0.6020 − 0.0227i, 0.5117 − 0.0995i) **observed**; ζ(ρ−1) + L(ρ, χ₄) ≠ 0 in general **open**.
- The residue at 2 of C has no 1/π part: the poles ±1/(4π) at s = 1 of the two q-classes cancel.

## 3. The dodecahedron
- **Z_F exact** (table). Z_D = Z_F − Z_X. By Theorem 4(e) X(n) = O(n^{1+ε}), so Z_X converges absolutely for Re s > 2:
  **Z_D is meromorphic on Re s > 2 with the single simple pole s = 3, residue 216 + 108/π²** (proved: Theorems 3, 4(e) + §2),
  equal to Res Z_F, as Theorem 3's limit requires.
- Closed parts of Z_X (Theorem 4(c)): 12ζ(s); w(n) periodic (4^{−s}(ζ(s) + ζ(s, 3/4)) less n < 5); 12L(n) a φ_ρ-type term of single
  values at N ∈ {n, n+1, n+2}, exact by the same expansion (not written out), with **Res_{s=2} Z_{12L} = 9/2 − 27/(4π²) = 3.8161**
  (proved by hand from Lemma 6 and the class shares of φ; partial sums 3.8154 at N = 20000, `results/dodeca_parts.json`).
  Theorem 4(e): the rest after 12(A + B) + 12L has Σ|R_X| = O(N^{11/6+ε}), holomorphic for Re s > 11/6.
- S1 ingredient: h(N) = Σ_{r²|N} φ(r)/2 has Σ_N h(N) N^{−s} = ζ(s)ζ(2s−1)/(2ζ(2s)) (h = 1 ∗ (φ(r)/2 on squares); proved), and for a
  form N = un + v, Σ_n h(un+v) n^{−s} = u^s Σ_j C(−s, j)(−v)^j D_v(s+j) (convergent; D_v the class series); double pole at s = 1.
  S(n) = O(n^{1/2+ε}) puts all of S in Re s > 3/2 anyway. Z_{S1} itself needs the per-form presence conditions: not assembled.
- **Open:** Res_{s=2} Z_X (it holds 12·mean of (A + B)(n)/n; observed Σ X/Σ n = 25.7 at n ≤ 160, 21.0 at n ≤ 320: not settled);
  whether Z_D continues left of Re s = 2 and keeps Z_F's poles at 2 and 1 + ρ; the golden maps A, B as Dirichlet series.
  Theorem 1 (a_D ∉ 𝒯) with uniqueness of Dirichlet coefficients: **Z_D is not of the form of §1** (no finite atom sum).

## 4. Checks (`scripts/zeta_builds.py`, 90 digits; `results/zeta_builds.json`, `.log`)
- Atoms reproduce a(n) exactly (n ≤ 400, all five); the class series W equal direct sums (s = 12, 7.5, within tail bounds); q identity.
- **Closed form (K = 20 terms, brackets m ≤ 800) = direct sum n ≤ 20000 + rigorous tail** (a(n) ≤ 1000n², from a(n) ≤ 10(5n² + 2n + 4 + Σ_{m≤4n+5} m)): at s = 11 agreement
  to ≤ 1.1·10⁻³³ (bound 4.9·10⁻³³), at s = 12 to ≤ 5·10⁻³⁸ (bound 2.2·10⁻³⁷), all five. E.g. Z_O(12) = 32.013845973945863604218124765250413.
- s = 4, 5: closed forms to ≥ 37 digits by the truncation estimate (Z_O(4) = 38.293589735837576854074385417606688,
  Z_T(4) = 29.400366890926426200942613076504943, Z_C(4) = 117.97235105936388345198690508470935,
  Z_I(4) = 210.1029796225377869206662396552353, Z_F(4) = 902.50448668989619239986834338200254); partial sums to 20000 plus the
  smooth tail Res₃ζ(s−2, N+1) + Res₂ζ(s−1, N+1) agree to 10⁻¹¹ to 10⁻¹⁷ (**observed**, as expected from the O(n^{3/2}) fluctuation).
- Residues: h·Z(s₀ + h), h = 10⁻³⁰, equals the exact Res at s₀ = 3 and 2 to 29 digits and the 1 + ρ formula at ρ₁, ρ₂ to 25 digits.

## 5. For Lean (suggested, not built)
1. The q identity above for odd m (Möbius inversion; Mathlib `ZMod.χ₄`, `ArithmeticFunction.moebius`): finite, self-contained.
2. `LSeries φ s · ζ(s) = ζ(s−1)` for Re s > 2 from `Nat.sum_totient` and `LSeries_convolution'`; the odd-m version by Euler factor.
3. The principal-part algebra 1 + (2^x−1)(1−2^{1−x})/(1−2^{−x}) = 2^x − 1 (and the T, C analogues): `field_simp; ring`.
4. Res_{s=3} of each principal part = growth constant, from `riemannZeta_residue_one` and `riemannZeta_two`.
The Hurwitz rearrangement (tsum Fubini) is the next step after these.

## Reproduce (about a minute each)
    python3 -I scripts/zeta_builds.py results/zeta_builds.json
    python3 -I scripts/dodeca_parts.py <dodecahedron-angles paper>/data/dodecahedron-a-F-X-0-320.tsv results/dodeca_parts.json
