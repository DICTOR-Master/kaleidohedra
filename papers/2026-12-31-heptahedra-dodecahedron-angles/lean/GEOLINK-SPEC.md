# From the rays of the build to the tuples (step 3, geometric link; 2 January 2027)

Goal: the link counts of the 108 quadratic pairs obey the hypotheses of `Thm142.small_Icount`.

**Links.** For a quadratic pair `(j, i)`: `(t, u)` primitive triples, `pos3 t`, `pos3 u`,
`sameDir (lin3n (cone j) t) (lin3n (cone i) u)`; `lk s s'` = number of links with `lev t = s`, `lev u = s'`.
By Lemma 4 of the paper (one ray of a closed cone per class off the mirrors), a link is fixed by `t`, and also by `u`.

**Chain.** `P = zv3 (lin3n (cone j) t)` (in the plane `dA^⟂`, so `P = planeV P₁ P₂`).
* G0 bridge: `zv3` turns `zpMul`, `zvCross`, `lin` into `ℤ[φ]` products, `cross`, linear combinations.
* G1 `TC W (μ • v) = N(μ) • TC W v` (ring identity; `β` is `ℤ[φ]`-linear, `p′ × q′ = N(μ) p × q`).
* G2 per cone: `TC W_j (Σ t_l W_l) = c_j • t`, `c_j ≠ 0` (generated, one `ring` identity per cone).
* G3 `sameDir P Q` ⇒ `ν • P = μ • Q`, `μ, ν ≠ 0` (a coordinate of `Q` that is not 0).
  So `N(ν) TC W_i P = N(μ) c_i • u`: `TC W_i P ∥ u`.
* G4 `A = thC W_j P`, `A′ = thC W_i P` (`CuspEnt`: `pd.xs A A′ = D·TC W_j P`, `pd.ys A A′ = D·TC W_i P`);
  `A = gA₀`, `A′ = gA₀′`, `IsCoprime A₀ A₀′` (Bézout in the Euclidean `ℤ[φ]`); `xs`, `ys` scale by `N(g)`.
  `xs ∥ t`, `ys ∥ u` with `t, u` primitive and positive: `Open3`, `lev·gcd = |Σ|`, `ray xs = t`.
  `A₀, A₀′ ≠ 0` as `xs, ys ≠ 0`.
* Then `card_rays_eps` (instance `a`: levels `s`; instance `b`: levels `s′`) gives `h1`, `h1′`, and the tuple of
  `link_mem` with `lemmaB_eps` gives `h2` (relation `us − vs′ = d` times `σσ′kk′`).

**Progress 2 January 2027.** DONE in Lean (standard axioms, no sorry): `GeoLink1` (bridge `zv3`, `TC_smul`,
`thC_smul`, `prop_of_cross`, `coprime_reduce`, `betaC_lin`, `TC_lin`: `TC W (Σ t_l W_l) = (t·m′) t` with
`m′ = re κ × im κ`), `GeoLink2` (`prim_mult`, `ray_facts`, `InPlane`, `xs_scale`, `ys_scale`), `GeoLink3`
(`PairGeo`: the per-pair facts; **`link_ray`**: a link gives the membership condition of `card_rays_eps`).
Checked on the host: for all 36 cones of the 108 pairs, `m′` has entries of one sign, not all 0.
Next: the 216 `PairGeo` instances (generated from `CuspEnt`, `corners_cone`, the values of `m′`).
