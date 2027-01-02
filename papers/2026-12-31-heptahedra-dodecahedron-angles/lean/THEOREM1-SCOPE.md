# Theorem 1 (no formula in the class 𝒯): scope of a Lean proof

Status, 31 December 2026: **not attempted.** Of the three number-theoretic lemmas used in the proof
(paper, Section 7), Lemma 6 is proved here (`DodAngles.PartialTotient`); Lemmas 7 and 8 are not elementary
and are not proved. Theorem 1 also rests on Theorem 4(e), which rests on the exact decisions of Theorems
4(a), 4(b) and on Theorem 5(a). So it cannot be attempted on this pass.

## What is already in Lean (this folder and the entry [3], commit effb858)

| needed by Theorem 1 | Lean |
|---|---|
| Theorem 2, `a(n) = F(n) − X(n)`, `X(n) ≥ 0`, real definitions | `DodAngles.dodecahedron_identity` |
| `F ∈ 𝒯` (needs only the definition of `F`) | `dodecahedronBound` (Challenge.lean of [3]); membership in 𝒯 not stated |
| Proposition 2 (presence) | `DodAngles.presence` |
| Lemma 6 (`φ_ρ(m) = ρ φ(m) + O(2^ω(m))`, and the `O(x log x)` in progressions) | `DodAngles.phiRho_sub`, `DodAngles.sum_phiRho_sub` |
| Lemmas 3, 4 (used by Theorem 4) | `DodAngles.axis_count`, `DodAngles.one_cone` (exact model) |
| Table 1 maps A, B, family L | `Lcount_eq`, `plane_axis` in [4] (L only); A, B not in Lean |

## Definitions still to write

1. **Quasi-polynomial**: `q : ℕ → ℚ` with a period `P ≥ 1` and coefficients `c_i : Fin P → ℚ` such that
   `q n = Σ_{i ≤ d} c_i (n mod P) · n^i`.
2. **Periodic coefficient** `e : ℕ → ℚ` with a period.
3. **Partial totient term** `n ↦ φ_ρ(a n + b)` for rational `a > 0`, `b`, `ρ ∈ (0, 1]`, counted only where
   `a n + b` is a positive integer (`DodAngles.phiRho` gives `φ_ρ` for real `ρ ≥ 0`).
4. **The class 𝒯**: `f ∈ 𝒯 ↔ ∃ P ≥ 1, ∃ q, ∃ K, ∃ (e_k, a_k, b_k, ρ_k)_{k<K}, ∀ᶠ n, f (n + P) − f n = q n + Σ_k e_k n · φ_{ρ_k}(a_k n + b_k)`.
   About 60 lines with the closure lemmas (sums `Σ φ_ρ(m)` over ranges with linear ends lie in 𝒯; sums and
   scalar multiples of members are members), which the theorem needs only for `F` (one lemma, ~150 lines:
   `F(n + P) − F(n)` as a signed sum of boundedly many totient values with periodic indicators).

## Lemmas still to prove

| lemma | content | elementary? | Mathlib support (v4.35.0-rc2) | estimate (lines) |
|---|---|---|---|---|
| Mean value of `φ` and of `φ_ρ` in a residue class modulo a prime, with its local factor `u_p` | `Σ_{n≤N, n≡r} φ_ρ(a n + b) = C N² u_p(r) u_{p′}(r′) + O(N log N)` | yes, but long | `ArithmeticFunction.moebius`, `sum_Ioc_mul_eq_sum_sum`, `sum_Ioc_sigma0_eq_sum_div`, `harmonic_le_one_add_log`, `hasSum_zeta_two` (`ζ(2) = π²/6`), `AbelSummation`; **no** asymptotic for `Σ_{m≤x} φ(m)` (Mertens) was found by search | 600–1000 |
| The formula side: mixed difference of every term of 𝒯 is `O(N log N)` on the quadruple `𝒬_0` | from the mean values and the choice of `p, p′, c, c′` | yes | as above | 300–500 |
| **Lemma 7** (golden coincidences as lattice points) | `N(S, S′)` on the line `t_0 + ℤ τ`, cut by the window polygon of the linear pair; Lipschitz section functions `Λ_{g,c}`; content and parity periodic with modulus `G = 2^α 3^β` | no: needs the window polygons of Theorem 4(a) for the 48 linear pairs (exact, but not in Lean), integer points on a segment, a Möbius sum over `6 gcd(S, S′)` | lattice arithmetic (`Int.emod`, `ZMod`), Lipschitz functions exist (`LipschitzWith`); no polygon / lattice-segment counting | 1500–2500 |
| **Lemma 8** (mixed differences of `Z_{ℓℓ′}`, `12 L`, `R_X`) | survivors and the rest; partial summation; `Σ_{g≤x, g≡γ} g ω(g) = c(γ) x² + O(x log x)`; `O(N^{3/2} log² N)` bounds | no: analytic, with Lemma 7(ii) as input | `AbelSummation`, `Asymptotics.IsBigO`, `Finset.sum` manipulation | 2000–4000 |
| **Theorem 4(e)**: `X = 12(A + B) + 12 L + R_X`, `Σ_{n≤N} |R_X(n)| = O(N^{11/6+ε})`, `X(n) = O(n^{1+ε})` | needs Theorem 4(a)–(d) and Theorem 5 | no | see below | dominant |
| Theorem 4(a), (b): the windows of all 2256 ordered pairs and 6768 wall positions | cylindrical decomposition over ℚ(√5), 26,436 critical factors with Sturm counts, 25,380 bands | finite, but a certificate checker is needed: Sturm sequences over ℚ (Mathlib has only `List.SignVariations` and a Sturm-type count in modular forms, no Sturm theorem for real roots), resultants and discriminants over ℚ (`Polynomial.resultant` exists), sample-point sign evaluation over ℚ(√5) (exact `ℤ[φ]` arithmetic of [3] can be reused) | 5000–15000, plus data files of the decomposition (far more than one module of 110 s: must be split into hundreds of kernel-checked certificate modules) |
| Theorem 4(c), (d): the decomposition of `X(n)` and `κ(n) ≤ C (I_q(n) + n^{1/2+ε})` | the families of Tables 1 and 2, 24 fixed links, the four cases for `κ` | partly finite, partly divisor counting | needs a divisor bound `τ(n) = O(n^ε)` (not in Mathlib; `Nat.card_divisors_le_self` only) | 2000–4000 |
| Theorem 5(a): `I_q(n) = O(n^{1+ε})`, `Σ_{n≤N} I_q(n) = O(N^{11/6+ε})` | norms and contents in `ℤ[φ]`, divisor bound in `ℤ[φ]` (class number one), counts of `c′U − cW = d` in boxes | no | `ℤ[φ]` as `Zsqrtd`/`NumberField` exists, unique factorisation of `ℤ[φ]` not packaged for this use; divisor bound in `ℤ[φ]` absent | 3000–6000 |
| The lower-bound construction of Section 7 (`N_A(S, S′) ≥ S/40 − 2`, content 1, primitivity, presence) | explicit triples on a line | yes | — | 200–400 |
| Assembly (choice of `p, p′, u, u′`, transfer, contradiction) | | yes | `Nat.exists_infinite_primes`, CRT (`Nat.chineseRemainder`) | 400–700 |

## Size estimate

Without Theorem 4(a)–(e) and Theorem 5(a): about 5,000–9,000 lines (definitions, mean values, Lemmas 7
and 8, the construction, the assembly). With them: about 15,000–35,000 lines and a certificate format for
the cylindrical decomposition. A shortcut that avoids Theorem 4(e) is not available from what is proved:
Theorem 3 (Pila) gives `X(n) = O(n^{3/2+ε})` pointwise, which still forces `deg q ≤ 1`, but the transfer
needs `Σ_{n≤N} |R_X(n)| = o(N²)` for the remainder after the golden part, and the pointwise bound only
gives `O(N^{5/2+ε})`.

## Order of work, if undertaken

1. The class 𝒯 and `F ∈ 𝒯` (small).
2. Mean values of totient terms in residue classes; the formula side (no geometry).
3. The construction of Section 7 (finite, independent).
4. Lemma 7 for the two maps `A`, `B` once the 48 linear windows are certified (the linear pairs are the
   easy half of Theorem 4(a): polygons, no conics).
5. Lemma 8.
6. Theorem 4(a)–(e) and Theorem 5(a), the bulk.

**Update 1 January 2027.** Theorem 4(a) (156 of 2256 windows: exact witnesses and kernel-checked Positivstellensatz certificates, mirror classes left out), Theorem 4(b) (216 of 6768 wall positions) and Proposition 5(a)-(c) are now in Lean (commit 2eb470ced; modules WinCert ... PropSIco in DodAngles/). The lines above that call them not in Lean are superseded; Theorem 4(c)-(e), Theorem 5 and Lemmas 7, 8 remain.

**Update 2 January 2027.** Step 1 done: `DodAngles/ClassT` (the class 𝒯 as in the paper; closure under change of step and differences; `F ∈ 𝒯` with step 2 by the explicit formula for `F(n+2) − F(n)`; `a ∈ 𝒯` gives `X` a representation with step `2P`). Core of the formula side done: `DodAngles/TotClass.tot_diff_bound` (sums of `φ(Aj+B)` on two classes mod a prime `p` dividing no value differ by `O(J^{3/2} log J)`, explicit; no mean-value constant needed). Next: reduce each totient term of 𝒯 to it; degree ≤ 1 of `q` from `X = O(n^{3/2+ε})` (Lean Theorem 3, so Theorem 4(e) is not needed for this step); the transfer; the choice of `p, p′, c, c′`; the assembly with the golden part (Lemmas 7, 8, Theorem 4(e)) as one named hypothesis.

**Update 2 January 2027 (2).** Steps 1 and 2 and the assembly are done in Lean: `DodAngles/Theorem1.not_inT : GoldenSeparation → ¬ InT aq` (axioms: propext, Classical.choice, Quot.sound; no sorry). Modules: `FormulaSide` (partial totients on two classes mod `p`, `o(J²)`), `FormulaTerm` (one term `e(n)φ_ρ(an+b)` of 𝒯, rational `a`, `b`), `FormulaMixed` (mixed differences; a quasi-polynomial that is `o(n²)` is periodic-linear, so its mixed difference is `O(N)`; `formula_side`), `Theorem1` (the transfer, the choice of `p, p′, c, c′` by counting bad residues, the contradiction). The formula side needs only `X(n) = o(n²)` (Lean Theorem 3), not Theorem 4(e). The named hypothesis `GoldenSeparation` states exactly the two facts about `X` that the paper proves by hand from Lemmas 7, 8 and Theorem 4(e): `Δ_X(𝒬₁) = o(N²)` and `Δ_X(𝒬₀) ≥ c₀N²`, for all primes `p ≠ p′ > 2P + 5` and residues at which no presence form vanishes at `c, c + P` (mod `p`) or `c′, c′ + P` (mod `p′`). Left: those two facts (steps 3–6 above).

**Update 2 January 2027 (3).** First pieces of `GoldenSeparation.base` in Lean (commit 5470849f3): `Construction` (the triples of Section 7: at least `S/40 − 2` of them, each primitive with `b > c > 0`, `a > 0`, partner `A t` of content 1 and level `S′ = 3S + R`; `card_cset`, `tri_props`) and `GoldenA` (the map `A` as an exact identity of rays: the ray of `A t` in cone `PB[31]` is `3φ` times the ray of `t` in cone `PB[4]`, for every `t` with `b ≥ c`, so the two have one class key, `golden_key`; the pair was found by an exact search of all ordered pairs of cones, with `(49, 16)` the only other one). Next: both rays in `covL n` when `S | n`, `S′ | n + 1` (presence, `Presence.presence`, and the window), giving `X(n) ≥` the number of triples; then the mixed-difference bound, which needs Lemma 8.

**Update 2 January 2027 (4).** `GoldenCov` (Lean, no sorry, standard axioms): the golden coincidences of the construction are in the count. If `S | n`, `S′ = 3S + R | n + 1`, `gcd(S, S′) = 1`, `3 ∤ R`, then `X(n) ≥ #cset(S, R)` (`X_ge_cset`), and with `0.4 S ≤ R ≤ 2.6 S`, `S ≤ 40 (X(n) + 2)` (`X_ge_level`). Both rays are listed in `covL n` (cone 4 as a half cone, off its mirror since `b > c`; cone 31 as a full cone, both at even multiples by the node condition), they share one key (`golden_key`), and distinct triples give distinct keys (the rays of cone 4 with `b ≠ c` lie in no mirror plane, checked against the six mirror rays, so Lemma 4 `one_cone` makes them proportional; equal level then gives equality). What remains for `GoldenSeparation.base` is to carry this pointwise bound through the mixed difference on `𝒬₀`, which needs the other parts of `X` to be controlled there (Lemma 8).

## Update 2 January 2027 (5)

- `GoldenSeparation` now takes, for each `P`, a bound `B₀` on the primes (the golden and remainder parts need large primes); `not_inT` re-proved (Lean).
- `GoldenL.lean` (Lean, standard axioms): `L(n)` of Theorem 5(b) defined; `c′(M) = φ_{1/2}(M) − [3 ∤ M] φ_{1/6}(M)`; `12 L(n)` = quasi-linear + six terms of `𝒯` for `n ≥ 6`; its mixed differences are `o(N²)` on `𝒬₀` and on `𝒬₁` (`L_small_base`, `L_small_shift`).
- Exact computer check (n ≤ 12) of the arithmetic definitions of `A`, `B`, `L` done before formalising.
- Left for `GoldenSeparation`: the A and B lattice counts (Lemma 7, Lemma 8(b)–(d)) and the decomposition `X = 12(A+B) + 12L + R_X` with `Σ|R_X| = o(N²)` (Theorem 4(c)–(e), Theorem 5(a)).
- `Lemma7.lean` (Lean, standard axioms): Lemma 7(i) for the maps `A`, `B`: content of `Mt` divides `det M` (9, 18) by the adjugate identities; `N(S,S′) = 0` unless `S < 3S′, S′ < 6S` (A) or `5S < 18S′, S′ < 6S` (B); `N ≤ 30 min(S,S′)` (A), `≤ 70 min(S,S′)` (B). (The paper's sharper content `g ∈ {1,3}` for A is not needed.)
- `PerCount.lean` (Lean, standard axioms): first part of Lemma 7(ii): a condition of period `G` holds on `[0, m)` for `m·(density) ± 2G` values (`cnt_approx`); the window of `A` on a golden line is an interval of `c` (`lineA_iff`). Next: the content, parity and primitivity conditions are periodic along the line (primitivity: a common divisor of `t` divides `gcd(S, gS′)`, so only the primes 2, 3 matter when `gcd(S, S′) ∣ 6`).
- The Riemann Hypothesis is not used anywhere in Theorem 1 or the paper; the only zeta fact used is `ζ(2) = π²/6` (Mathlib).
- `Lemma7ii.lean` (Lean, standard axioms): Lemma 7(ii) for `A`: when every common prime of `S` and `T` is 2 or 3, the count of window triples with level `S`, partner sum `T` and content `g` equals a count of `c` on the interval `[1, mA(S, T−3S)]` under a condition of period 54 (`NAg_eq`, `Q_per`), which depends on `S, T−3S` only mod 54 (`Q_mod`); so the count is `mA · δ ± 108` with `δ` a function of the class (`NAg_approx`). Next: the same for `B`; then `mA = S·Λ(T/S) + O(1)` and Lemma 7(iii).
- `Lemma7iiB.lean`, `Lemma7Lam.lean` (Lean, standard axioms): **Lemma 7(ii) done for both golden maps.** For `B` the middle entry is fixed on a golden line (`b = T − 5S`), period 18. Section functions `ΛA`, `ΛB` (1-Lipschitz); window length `= S·Λ(T/S)` up to 3; splitting by content `g ∣ det M`. Result: `|N_A(S,S′) − Σ_{g∣9} S·ΛA(gS′/S)·δ_A| ≤ 333`, `|N_B(S,S′) − Σ_{g∣18} S·ΛB(gS′/S)·δ_B| ≤ 234` when the common primes of `S, S′` are 2, 3; `δ` depends only on residues (mod 54, mod 18). Next: Lemma 7(iii) (Möbius over `6·gcd(S,S′)` for general `S, S′`), then Lemma 8.
- `Lemma7iii.lean`, `Lemma7iiiB.lean` (Lean, standard axioms): **Lemma 7(iii) done for A and B; Lemma 7 complete for the golden maps.** For any `S > 0, T, g`: `N(S,T,g) = Σ_{d ∣ gcd(S,T), gcd(d,6)=1} μ(d)·C(S/d, T/d, g)`, where `C` counts window triples without primitivity and `|C − m·δ| ≤ 108` (A), `≤ 36` (B) with no hypothesis (`NAg_moebius`, `NBg_moebius`, `CA_approx`, `CB_approx`). Next: Lemma 8 (needs the definition of `Z_{ℓℓ′}(n) = Σ_{S∣ℓ(n), S′∣ℓ′(n)} N(S,S′)` with the presence conditions).
- `Lemma8a.lean` (Lean, standard axioms): Lemma 8(a): `Σ|f| = o(N²)` gives `Δ_f = o(N²)` on every quadruple. Lemma 8(d) (the plane family) is `GoldenL`. Left in Lemma 8: (b), (c), which need `A(n)`, `B(n)` defined in Lean with the presence rule of Proposition 2 and `Z_{ℓℓ′}` by divisors.
- `AnDef.lean` (Lean, standard axioms): `A(n)` defined from the presence rule (`pres_iff` = right side of Proposition 2, Lean `presence`); split by pairs of forms: `A(n) ≤ Σ_{i,j} Z_{ij}(n) ≤ A(n) + 6912` (`A_split`; a window triple is present through at most one form, its partner through several only at level ≤ 3). The definition agrees with Table 1 for n = 1..12 (exact computer check, same rule). Next: `Z_{ij}(n) = Σ_{S∣ℓᵢ(n), S′∣ℓⱼ(n)} N(S,S′)` with the parity conditions, then Lemma 8(b).
- `ZDiv.lean` (Lean): Lemma 8 step 1: `Z_{ij}(n) = Σ_{S∣ℓᵢ(n)} Σ_{S′∣ℓⱼ(n)} N_{ij}(S,S′)` and by cofactors (`Z_eq`, `Z_eq_cof`), side conditions in `N_{ij}`. `PerSum.lean` (Lean): the cancellation lemmas of step 2: a periodic zero-mean sequence has interval sums bounded by twice its period's L¹ norm; `α·γ` with `α` of period `p`, zero mean, `γ` of period prime to `p`, has zero mean (Chinese remainder). Plan for 8(b) on `𝒬₁` (no form vanishes mod `p` at the residues): split the triples by level `S ≤ √N` (each contributes at most 4, total `O(N^{3/2})`) and `S > √N` (cofactors `e, e′ ≤ C√N`; for fixed `e, e′, g` and each `c` of Lemma 7(ii) the admissible `n` form an interval, and the sum over it is bounded by (L1)+(L2): `O(p·N/e)` per `(e,e′,g)`, `O(p N^{3/2})` in all).
- `Lemma7X.lean`, `NijEq.lean` (Lean): the side conditions (one odd entry, on `t` and on the partner) keep the period 54 of Lemma 7(ii) (`QX_per`, `QX_mod`); `N_{ij}(S,S′) = Σ_{g∣9} N^g_{ij}(S, gS′)` (`Nij_split`) and, when `S`, `T` share only the primes 2, 3, `N^g_{ij}(S,T)` is exactly the number of `1 ≤ c ≤ mA(S, T−3S)` with `QX i j S (T−3S) g c` (`NijG_eq`). Next: the interval sums over `n` for fixed `(e, e′, g, c)` and the bound of Lemma 8(b).
- **Lemma 8(b), two different forms, DONE in Lean** (`Lemma8Tools.lean`, `Lemma8bDecomp.lean`, `Lemma8b.lean`, standard axioms, no sorry): for different primes `p, p′`, `p > 3`, residues `r₁, r₂ < p` at which no form vanishes mod `p` (structure `PSide`), and any `s₁, s₂`, `Δ_{Z_{ij}}(N) = o(N²)` for `i ≠ j` (`lemma8b`). Proof as planned, no Lipschitz step: exact cofactor decomposition (`Z_decomp`), each tuple `(e, e′, g, c)` an interval × period-`54ee′` condition (`phi_iff`, `Gam_per`, `Pin_convex`), bounded by `4p′·1296` (`part2_term`, via `key_bound` and `support_count`); small levels `S ≤ √N+1` by `4p′·24·N_{ij}` each; total `O((N+1)²/√N)`. Left: 8(b)/(c) for `i = j` (Möbius, Lemma 7(iii)), the `B` map, `A(n)`/`B(n)` assembly, base lower bound, Theorem 4(c)–(e).
- **Lemma 8(b), one form (`i = j`), DONE in Lean** (`Lemma7iiiX.lean`, `Lemma8cDecomp.lean`, `Lemma8c.lean`, standard axioms, no sorry): Lemma 7(iii) with the side conditions (`NijG_moebius`), the decomposition of `Z_{ii}` with Möbius weights (`Z_decomp_same`), tuple `(e, e′, g, d, c)` terms `≤ 4p′·108` (period `54·lcm(de, de′)`, `support_same`), small levels `≤ 4p′·2·N_{ii}`; the `d`-sum costs a harmonic number, `H(B) ≤ 1 + log B` (Mathlib), and `small_of_sqrt_log` closes: `Δ_{Z_{ii}}(N) = o(N²)` (`lemma8c`). With `lemma8b`, every pair term of `A(n)` has a small mixed difference on `𝒬₁`.
- **Lemma 8(b) for `A(n)`, DONE in Lean** (`AShift.lean`, standard axioms, no sorry): under `PSide`, `Δ_A(N) = o(N²)` (`A_small`), from `A_split` (`|Σ Z_{ij} − A| ≤ 6912`), `lemma8b`, `lemma8c` and Lemma 8(a). `PSide` at the residues of `𝒬₁` (`pside_shift`) gives `A_small_shift`, in the exact shape of `GoldenSeparation.shifted`: the `A` side of `𝒬₁` is closed.
- **The map `B`, Lemma 8(b) on `𝒬₁`, DONE in Lean** (`BnDef`, `Lemma7BX`, `NijEqB`, `Lemma8bDecompB`, `Lemma8bB`, `Lemma7iiiBX`, `Lemma8cDecompB`, `Lemma8cB`, `BShift`; standard axioms, no sorry): the A chain for `B t = (4a + 10c, a + 3b − 2c, 3b − 3c)/g`, `g ∣ 18`, middle entry fixed on a level line, period 36, cofactors `e′ ≤ 18e`, `B(n) ≤ Σ Z^B ≤ B(n) + 13500` (`B_split`). `B_small_shift` has the shape of `GoldenSeparation.shifted`: with `A_small_shift`, both golden counts are closed on `𝒬₁`.
- **Lemma 8 on `𝒬₀`, tools DONE in Lean** (`Lemma8Base`, `Lemma8Base2`): a term cancels when its period is prime to `p` or `p′`; otherwise its weights are `≥ 0` (two forms) or it vanishes (one form). `lemma8c0`: `Δ_{Z_{ii}}(𝒬₀) = o(N²)`; `lemma8b0_lower`: `Δ_{Z_{ij}}(𝒬₀) ≥ Σ(chosen survivor terms) − A(N+1)²/(⌊√N⌋+1)`. Next: the construction in the survivors (`BaseCons`) and the choice of `e₀, e₀′`.
- **`A` on `𝒬₀`, the lower bound, DONE in Lean** (`BaseCons`, `BaseChoice`, `BaseA`; standard axioms, no sorry): the construction of Section 7 inside the survivor terms (`good_phi`, `good_count`), the cofactors `e₀ = pa`, `e₀′ = p′q` with `gcd(e₀, 3e₀′) = 1`, `3.4 < e₀/e₀′ < 5.6` (`exists_e0`), the progression `n ≡ 0 (e₀)`, `n ≡ e₀′ − 1 (3e₀′)` (`good_levels`, `prog_facts`), `Δ_{Z_{01}}(𝒬₀) ≥ c N²` (`Z01_base`) and `A_base`: `Δ_A(N; 𝒬₀) ≥ c₀ N²` for large `N`, under `QSide` (primes `p ≠ p′ > 3`, residues `u`, `u′` where no form vanishes).
- **`GoldenSeparation` PROVED in Lean from the decomposition of `X(n)`** (`BBase`, `GoldenSep`; standard axioms, no sorry; 2 January 2027). `B_base_lower`: `Δ_B(𝒬₀) ≥ −o(N²)`. `GoldenDecomp`: `∃ R, X(n) = 12(A(n) + B(n)) + 12 L(n) + R(n)` for all `n` with `Σ_{n<N} |R(n)| = o(N²)` (paper, Theorem 4(c)–(e) with Theorem 5). `goldenSeparation_of_decomp : GoldenDecomp → GoldenSeparation` and `not_inT_of_decomp : GoldenDecomp → ¬ InT aq`. Lemmas 7 and 8 of the paper are now all in Lean, for both golden maps and both quadruples; Theorem 1 rests on `GoldenDecomp` alone.

## Plan for `GoldenDecomp` (2 January 2027)

`GoldenDecomp` asks `Σ_{n<N} |X − 12(A+B) − 12L| = o(N²)`. By Theorem 4(c) the remainder is
`12(1 + C + D + E + S1 + S4a + S4b + Q1..Q4) + w + I_q − κ`, with `0 ≤ κ ≤ C(I_q + n^{1/2+ε})` (Theorem 4(d)).
Already in Lean and reusable: `X = Σ_classes (c − 1)` (`Identity.X_eq_sum`), the windows and wall positions
(Theorem 4(a), (b)), the divisor bound `τ(m)^k ≤ C m` (`XSmall.tau_cube`), Lemma 7(i) for `A`, `B`.

1. **Link reduction** (combinatorial): `|X − Σ_families| ≤ κ`-type bound from `X_eq_sum`, with the families
   as designated links.
2. **Walls, corners, conics** `C, D, E, S, Q, w`: `O(n^{1/2+ε})` per shell (divisor bound; Table 2 parametrisations).
3. **`I_q`**: `Σ_{n≤N} I_q(n) = o(N²)`. **The one step whose proof is only sketched in the paper** (Theorem 5(a),
   "details: study record"); a complete written proof must come before the Lean. Numbers (study record, round 6):
   `Σ_{n≤N} I_q(n) / N² = 4.5, 4.6, 4.8, 4.6` at `N = 10, 20, 30, 40` and `2.2` at `N = 320`: falling, as `o(N²)` needs,
   but not yet a proof. Route: a link counted at shell `n` has `s·e, s′·e′` among the five numbers; cofactors `e > N^{1/2+δ}`
   contribute `O(N^{2−δ′})` by the divisor bound; for small `e`, `n` is eliminated and the partner condition
   `s′(t) | α s(t) e + β` with `s′ = Q(t)/g(t)` needs the distribution of the content `g(t)`, governed by the norm
   `X(t)² − 5Y(t)²` in `ℤ[√5]` (round 7).
4. Assembly.
- **`ℤ[φ]` is Euclidean, in Lean** (`ZPhi`, 2 January 2027; standard axioms, no sorry): `ZPhi = QuadraticAlgebra ℤ 1 1`, `N(z) = 0 ↔ z = 0`, `euclid` (`|N(a − bq)| < |N(b)|`), the instance `EuclideanDomain ZPhi`, hence unique factorisation (class number one). First foundation of step 3 (Theorem 14.1, Lemma B of the study record, round 14).
- **Step 3 in order** (study record, round 14, sections 1–3 and Theorems 14.1, 14.2, Lemma B; round 17 corrections):
  3a `ℤ[φ]` Euclidean (done, `ZPhi`). 3b units `±φ^k` (`ZPhiUnits.units_eq`), divisor bound `D(a) ≤ τ(|N a|)², D(a) = O(|N a|^ε)` (`ZPhiDiv.D_le_tau_sq`, `D_le_rpow`), elements of given norm (`norm_classes_le`): DONE in Lean.
  3c (content law DONE in Lean: `CuspContent` (`content_core`: g | K·N θ, K·Tr(θ̄x), K·Tr(ωθ̄x) ⇒ g | 5K·N(β)·θ), `CuspContent1–4` (per cone `content_j`, `content_inv_j`, 48 cones, standard axioms, generated by `scripts/gen_content.py`, fits `scripts/content_fit.py`); earlier: `CuspDefs`, the general identities `corner_rel`, `beta_kappa`, `cross_star`; design in `CUSP-SPEC.md`) cusp coordinates per middle cone: `θ_j` with `n_j = Tr θ_j`, `λ_j(v) = −√5 θ_j(v)*`, content `c_T = k·cont(A)` with `k`
  in a finite set, `N(A) = −c_T r_j(t)` — finite identities, one certificate per cone (link to `XForms.LF`, `qF`).
  3d (ZERO LINES DONE in Lean: `CuspZero` (generic: `Open3`, `line_param`, `excl_core`, `excl_zero`, `binform_zero`, residue certificate `not_isSquare_of_mod`), `CuspEnt1–8` (648 per-entry Hermitian identities `D·T_{j,k} = e N(θ_j) + Tr(μ θ̄_j θ_i)`), `CuspZL1–4` (108 theorems `zl_j_i`: `G(θ̄_j θ_i) = 0` ⇒ not both partner triples in open cones; 60 split pairs 2 lines, 24 norm pairs 1 line, 24 with no rational zero; `scripts/zl_data.py`, `scripts/gen_zl.py`); independence certificate DONE in Lean: `CuspCert` (108 theorems `cert_j_i`: `(e₁, e₂) ≠ 0`, `μ`, `μ′*` independent; `scripts/gen_cert.py`); DONE for the identities: `CuspForms1–4` (per cone: `H_j` as a quadratic form on the plane, `θ_j` linear), `CuspPairs1–4` (216 theorems `herm_j_i{a,b}`: `D·H_j = e N(θ_j) + Tr(μ θ̄_j θ_i)` for the 108 pairs), `CuspLink` (`corners (cone j) = W_j`); generated by `scripts/gen_cusp.py`) the 108 carrying quadratic pairs: `H_j = e₁N(A) + Tr(μA*A′)`, `H_i = e₂N(A′) + Tr(μ′A′*A)`, `μ`, `μ′*` independent,
  zero lines of `G` outside both open cones (round 17, section 7 correction). 3e Theorem 14.1 (`R(s,s′) = O(min^{1+ε} max^ε)`).
  3f Lemma B (links on `e s − e′ s′ = d`: `O((|d|+1) S^{3/2+ε})`, with the round-17 Fix 5). 3g Theorem 14.2 (`Σ I_q = O(N^{11/6+ε})`).
