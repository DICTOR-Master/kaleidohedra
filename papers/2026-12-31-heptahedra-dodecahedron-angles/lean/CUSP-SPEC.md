# Cusp coordinates in Lean terms (step 3c of THEOREM1-SCOPE; 2 January 2027)

Native form of the study record's round 9/14 coordinates, built from the cone corners only (no computed tables).
All vectors are in the plane `P = dA^⟂ ⊂ K³`, `K = ℚ(√5)`, entries in `ℤ[φ]` (`ZV`); `sA U V = (U × V)·dA`.

For a middle cone `W = (W₁, W₂, W₃)`:
* `κ_W = (sA W₂ W₃, sA W₃ W₁, sA W₁ W₂) ∈ ℤ[φ]³`, with `Σ κ_l W_l = 0` (three vectors in a plane; identity
  `Σ (W_{l+1} × W_{l+2})·x W_l = det(W) x`, `det = 0`).
* `β_W(v) = (sA W_l v)_l`, `K`-linear in `v`, `β_W(v) · κ_W = 0`. Write `β = p + qφ`, `p, q ∈ ℤ³`.
* **Partner triple** `T_W(v) = p × q = −(β × β̄)/√5`; a rational `u` with `Σ u_l W_l ∥ v` is a multiple of `p × q`
  (already `XForms`: `qF T W t = Σ (p × q)`, `level_dvd`).
* **Special direction** `m_W ∝ (κ × κ̄)/√5 ∈ ℚ³`, the rational vector of the plane `κ^⟂`. `T_W(v) = 0` iff `β(v) ∥ m_W`.
* **Cusp coordinate** `θ_W(v) ∈ K` by `β_W(v) × m_W = θ_W(v) · κ_W` (both sides ⟂ to `κ^⟂`... i.e. parallel to `κ`);
  `θ_W(v) = 0` iff `v` is in the special class. Then `T_W(v)` is a Hermitian form in `(a(v), θ(v))` with no `N(a)` term
  (every term has a factor `θ` or `θ̄`): so `cont(θ) ∣ D·T_W(v)` (content law, one direction); the converse with a finite
  set of `k` (study: `1/2, 1/4, 1/6`).
* Two cones `j ≠ i` with independent `θ_j, θ_i`: coordinates `(A, A′) = (θ_j(v), θ_i(v))`;
  `H_j = e₁ N(A) + Tr(μ Ā A′)`, `H_i = e₂ N(A′) + Tr(μ′ Ā′ A)` (no `N(A′)` in `H_j`, no `N(A)` in `H_i`).
  Per pair, finite and decidable: `e₁, e₂ ∈ ℚ`, `μ, μ′ ∈ K`, `μ, μ′*` independent, `(e₁, e₂) ≠ 0`, zero lines of
  `G(P) = e₁e₂N(P) − Tr(μP)Tr(μ′*P)` outside both open cones (108 carrying quadratic pairs).
* Then Theorem 14.1 and Lemma B are statements about `(c, c′, A₀, A₀′)` with `A = cA₀`, `A′ = c′A₀′`, `P = Ā₀A₀′`,
  `m = N(A₀)`, `m′ = N(A₀′)`: (1) `σks = e₁cm + c′Tr(μP)`, (2) `σ′k′s′ = e₂c′m′ + cTr(μ′*P)`, (3) `mm′ = N(P)`.
  Tools in Lean: `ZPhi` (Euclidean), `ZPhiUnits` (`±φ^k`), `ZPhiDiv` (`D(a) ≤ τ(|N a|)²`, classes of given norm).

Modules planned: `CuspDefs` (κ, β, m, θ, the identities above as `ring` facts for arbitrary corners in a plane),
`CuspCert` (per-pair data for the 108 pairs, checked by `decide`), `Thm141`, `LemmaB`, `Thm142`.

**Check, 2 January 2027** (`scripts/cusp_explore.py`, exact, `results/cusp-explore-0201.log`; input: the 60 cones dumped from
Lean `cone j` and `WinNE.nonEmptyW`): corners of the 48 middle cones lie in `dA^⟂`; `θ_j(v) = 0 ⇔ T_j(v) = 0` (random `v`);
of the 156 non-empty windows 48 have proportional `θ` (linear) and 108 not (quadratic); for all 108 the Hermitian fit
`H_j = e₁N(A) + Tr(μĀA′)` and `H_i = e₂N(A′) + Tr(μ′Ā′A)` is exact with no `N(A′)` (resp. `N(A)`) term; `μ`, `μ′*`
independent for all 108; `e₁ = e₂ = 0` for none. This is the structure of the study record, rebuilt from the corners.
