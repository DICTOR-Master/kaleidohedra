# Theorem 14.1 in Lean terms (step 3e of THEOREM1-SCOPE; 2 January 2027)

A reworked proof of the study record's Theorem 14.1 (round 14), in the coordinates of `CUSP-SPEC.md`. It uses only facts
already in Lean (content, per-entry identities `CuspEnt`, independence `CuspCert`, zero lines `CuspZL`) and one new
finite fact (L) below, and it needs neither the plane argument of the study record nor a count of divisor classes.

**Setting (one carrying pair `(j, i)`).** A class is a `K`-line of the plane; with `A = θ_j(v)`, `A′ = θ_i(v)` it is
`(A, A′)` coprime in `ℤ[φ]` up to a common unit. `CuspEnt`: `D_j T_{j,k}(v) = X_k := e_k N(A) + Tr(μ_k Ā A′)`,
`D_i T_{i,k}(v) = Y_k := f_k N(A′) + Tr(ν_k Ā′ A)`. The ray of cone `j` is `prim(X)`, level `s = |ΣX_k| / gcd(X)`;
likewise `s′` from `Y`. A link: `Open3 X ∧ Open3 Y`.

**(L), exact, all 108 pairs, both sides** (`scripts/rank_check.py`): `(m, P) ↦ (e_k m + Tr(μ_k P))_k` and
`(m′, P) ↦ (f_k m′ + Tr(ν_k P̄))_k` are `ℚ`-linear isomorphisms `ℚ × K → ℚ³`.

**Steps.**
1. *Content.* Write `A = cB`, `A′ = c′B′`, `c, c′` the rational contents, `gcd(c, c′) = 1`, `M = N(B)`, `M′ = N(B′)`,
   `Q = B̄B′`; so `N(A) = c²M`, `ĀA′ = cc′Q`, `MM′ = N(Q)`. Every `X_k` is `c·(e_k cM + c′Tr(μ_kQ))`, so `c ∣ gcd(X)`.
   By (L) with its denominator `K₀`: `g ∣ X_k` for all `k` gives `g ∣ K₀N(A)` and `g ∣ K₀ĀA′` in `ℤ[φ]`, hence
   `g ∣ K₀Ā·gcd(A, A′) = K₀Ā`, so `g ∣ K₀c`. Thus `gcd(X) = k·c` with `k ∣ K₀` (finitely many `k`).
2. *Relations.* With `e = Σe_k`, `μ = Σμ_k`, `f = Σf_k`, `ν = Σν_k`, `p₁ = Tr(μQ)`, `p₂ = Tr(ν*Q)`:
   (1) `σks = ecM + c′p₁`, (2) `σ′k′s′ = fc′M′ + cp₂`, (3) `MM′ = N(Q)`, `σ, σ′ = ±1`. By `CuspCert`, `μ, ν*`
   are independent, so `Q` is a fixed linear function of `(p₁, p₂)` and `N(Q) = q(p₁, p₂)`, a binary form with
   bounded denominator and `q(0, 1) ≠ 0`.
3. *Sizes from the open cones.* `Open3 X` gives `|X_k| ≤ |ΣX| = kcs`; by (L), `c|M| ≤ Cs` and `c′‖Q‖ ≤ Cs`
   (both integer coordinates of `Q`), so `c′|p₁|, c′|p₂| ≤ Cs`. Likewise from `Y`: `c′|M′| ≤ Cs′`, `c‖Q‖ ≤ Cs′`.
4. *`X` depends only on `(c, c′, M, Q)`*: `X_k = c(e_k cM + c′Tr(μ_kQ))`. So the number of rays of level `s` in cone
   `j` with a partner of level `s′` is at most the number of tuples `(c, c′, M, Q)` that satisfy (1) to (3) and 3.
5. *Count.* If `e ≠ 0`: choose `(c′, p₁)` with `p₁ ≠ 0`, `c′|p₁| ≤ Cs` (`O(s log s)`), or `p₁ = 0` and `(c′, p₂)`
   with `c′|p₂| ≤ Cs` (`O(s log s)`); then `cM = (σks − c′p₁)/e ≠ 0` (as `c ≥ 1`, `M ≠ 0`) gives `(c, M)` among its
   `O(s^ε)` factorisations; then (2)·`M` with (3), `σ′k′s′M = fc′q(p₁, p₂) + cMp₂`, is for `p₁ ≠ 0` an equation in
   `p₂` of degree ≤ 2 that is not identically zero (leading coefficient `fc′q(0, 1)` if `f ≠ 0`, else `cM ≠ 0`):
   at most two `p₂`. If `e = 0`: `c′p₁ = σks` gives `(c′, p₁)` in `O(s^ε)` ways, `(c, M)` with `c|M| ≤ Cs` in
   `O(s log s)` ways, then at most two `p₂` as before (here `f ≠ 0` by `CuspCert`). In all cases `Q` follows from
   `(p₁, p₂)`. Total: `R(s, s′) = O(s^{1+ε})`; from cone `i`, `O(s′^{1+ε})`. So `R(s, s′) = O(min(s, s′)^{1+ε})`
   (the study record's `max^ε` factor, from counting divisor classes, is not needed).

**Lean plan.** `Thm141` with the pair data abstract (a structure holding `e_k, μ_k, f_k, ν_k`, (L) as an explicit
inverse with denominator `K₀`, and the certificate facts), the count as `card ≤` of an image of an explicit parameter
`Finset` (steps 4, 5; divisor counts from `XSmall.tau_cube` or `ZPhiDiv`), then the 108 instances from the certificates.

**Progress 2 January 2027.** Step 5 (the count) DONE in Lean: `Count141.card_S0`, the tuples `(c, c′, M, p₁, p₂)` in
the box of size `X` satisfying (1) and (2)·M with (3) number at most `3·τ·|H(X)|` (`τ` bounds the divisor counts up to
`|n| + X`; `card_H`: `|H(X)| ≤ Σ_{a≤X} 2⌊X/a⌋`); helpers `card_roots_le_two`, `card_fac`, `card_fac'`, `fiber_p2`.
Standard axioms, no sorry.

**Progress (2).** Steps 1 to 4 DONE in Lean for abstract pair data: `Thm141Core` (content `content_pair`,
`rcont_dvd_entry`; sizes `open3_abs_le`, `lin_bound`), `Thm141Link` (`Side`, `PairData`, `PairData.Cert`;
`link_mem`: a link gives a tuple of `Sall` whose image under `G` is its ray; `card_rays_le`: **Theorem 14.1 for one
side with explicit constants**, the rays number at most `|params|·3τ·|H(Cs)|`). Left: the 108 instances (certificates
of `PairData.Cert` from the pair literals), the `ε` form (`τ ≤ C_ε X^ε`, `|H(X)| ≤ 2X(1 + log X)`), and the link from
the geometric rays of `X(n)` to classes `(A, A′)`.
