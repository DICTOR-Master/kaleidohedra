# Lemma B and Theorem 14.2 in Lean: the tuple form (2 January 2027)

Study record round 14 (Lemma B, Theorem 14.2), rewritten on the tuples of `THM141-SPEC.md`. The exponent is weaker
(`5/3` for `3/2`, hence `17/9` for `11/6`), which is enough for `Σ I_q = o(N²)`, and the proof needs no dyadic boxes.

**Tuples.** For a carrying pair with sums `E₁, E₂`, `μ, μ′` (`p₁ = Tr(μQ)`, `p₂ = Tr(μ′*Q)`): `t = (c, c′, M, M′, Q)`,
`Q ∈ ℤ[φ]`, with `c, c′ ≥ 1` coprime, `M, M′ ≠ 0`, `N(Q) = MM′`, sizes `c|M|, c′|M′|, c|p_i|, c′|p_i| ≤ KS`,
`p₁p₂ ≠ E₁E₂N(Q)` (zero lines, `CuspZL`), and the relation `e s − e′ s′ = d` in the form
`c′U − cW = D`, `U = a₁p₁ − a₂E₂M′`, `W = a₂p₂ − a₁E₁M`, `a₁ = eσ′k′`, `a₂ = e′σk`, `D = dσσ′kk′`.

**Region I** (`c′ ≤ T`, `E₂ ≠ 0`). For fixed `(c, c′, M)`: `αN(Q) + Tr(νQ) + c₀ = 0` with `α = −c′a₂E₂ ≠ 0`,
`ν = M(c′a₁μ − ca₂μ′*)`, `c₀ = a₁E₁cM² − DM`, so `η = αQ + ν̄` has `N(η) = N(ν) − αc₀`: by `NormBox` at most
`D(R)·2(L + 1)` values, or one if `R = 0`. The triples number `≤ T·2KS(1 + log KS)`. **Region I′** (`c ≤ T`, `E₁ ≠ 0`):
Region I for the swapped data.

**Region II** (the rest: `|p_i| ≤ KS/T`). By `(U, W)`: both zero is excluded; `W = 0 ≠ U`: `c′ | D`, `p₂` fixes `M`
(or `p₂ = 0`), `p₁` is a root of a quadratic, `c ≤ KS/|p₂|` (or `(c, M)` with `c|M| ≤ KS`): `O(τ(D)·S log S)`;
`U = 0 ≠ W`: swapped; both non-zero: per `(Q, M)` at most `1 + |D|·KS/|U|` coprime `(c, c′)` (one if `D = 0`), and
`#{(Q, M) : U = u} ≤ #(M′, p₂)`: `O((|D| + 1)·τ·S³/T²·log S)` (when `E₂ = 0`, `U = a₁p₁`: `O(S²/T)`).

**Theorem 14.2.** `e, e′ > E`: Theorem 14.1 (`card_rays_eps`), `O(N^{2+ε}/E)`; `e, e′ ≤ E`: `25E²` relations with
`|d| ≤ 6`, each `O(N^{5/3+ε})`; `E = N^{1/9}`: `Σ_{n≤N} I_q(n) = O(N^{17/9+ε}) = o(N²)`.

Lean: `NormBox` DONE (`card_norm_box`, 8b21cbce6); `LemmaB1` (data, swap, Region I), `LemmaB2` (Region II),
`LemmaB3` (`lemmaB_explicit`), `LemmaBEps` (`lemmaB_eps`: `C(|D|+1)X^{5/3+ε}`) DONE. Theorem 14.2 abstract DONE (`Thm142.small_Icount`: a link count obeying Theorem 14.1 on both sides and Lemma B on
every relation `us − vs′ = d`, `|d| ≤ 6`, has `Σ_{n<N} I(n) = O(N^{71/36}) = o(N²)`; `E = N^{1/9}`, `ε = 1/36`). Next: the links of `X(n)` to tuples (both instances of a pair, `CuspEnt` scaling).
