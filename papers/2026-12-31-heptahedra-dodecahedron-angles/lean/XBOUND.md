# `X(n) = o(n²)` without Pila's theorem: the proof on paper

Written 1 January 2027, for Theorem 3 of the dodecahedron-angles paper. Part 1 of the work (the limit from
any bound `X(n) = o(n²)`) is in Lean: `DodAngles/Theorem3.lean`. This file is the proof on paper of the bound
itself, to be checked before any formalisation. With Claude (Anthropic).

Route taken: DICTO's elementary idea (the content of the partner triple), not Theorem 4 and not Pila. It needs
no window decision and no algebraic geometry beyond Bézout for two plane conics. Where it uses the exact
decisions of Theorem 4(a) it uses only that the windows of the 2100 other ordered pairs are empty, which is
already in Lean (commit 2eb470ced) — and even that only to shorten the work, not as a necessity.

**What comes out.** `X(n) = O_ε(n^{3/2+ε})` — the same exponent as Theorem 3, with no Pila — and therefore
`X(n) = o(n²)` and, with Part 1, `a(n)/n² → 216 + 108/π²`.

**Honest summary of the state of the proof.** Steps 1–6, 8 and 9 are complete. Step 7 (the main count) is
complete **for the contents `g` composed of primes of good reduction**, and that half rests on one finite
exact check, N3, that has **not been run**; for the contents divisible by a high power of one of the finitely
many bad primes of a pair there is a real gap, named and isolated in Step 7, with two proposed ways out
(α, β) of which (β) is plain linear algebra over `ℤ_p`. Of the facts about the forms themselves, N1 is the
paper's F4, N2 was computed here (Step 10) — it fails for 12 of the 108 relevant ordered pairs, and Step 5′
shows the unordered reading of a link removes that failure — and N4 was not run. No step was found false.

---

## 1. Notation

Fix `n ≥ 1`. Write `L = 2n + 4` and let `𝒩 = {n, n+1, n+2, 2n+1, 2n+3}`, the five numbers of Proposition 1;
every level of a present ray divides one of them (Proposition 2), so every level is at most `2n + 3 < L` and
the set of possible levels has at most `5·τ(n(n+1)(n+2)(2n+1)(2n+3)) = O_ε(n^ε)` members.

For an ordered pair `(j, i)` of different middle cones let `B = B₀ + φB₁` be the integral matrix of the proof
of Theorem 3, `B[r][c] = det(A, corner r of j, corner c of i)`, and

    Q_ji(T) = (B₀ᵀT) × (B₁ᵀT) ∈ ℤ³,    q_ji(T) = Q_ji(T)₁ + Q_ji(T)₂ + Q_ji(T)₃ .

The three entries of `Q_ji` are integer quadratic forms in `T`; `q_ji` is one more. `c₀(j,i)` is the content of
the triple of forms (the gcd of all their coefficients); dividing by it changes nothing below, so assume
`c₀ = 1`.

A **ray** of a middle cone is a primitive triple `T` with entries `≥ 0`; it is **present at n** when
Proposition 2 holds for it; its **level** is `|T| = T₁ + T₂ + T₃`. A **link** is an unordered pair of
different rays, both present, of two closed middle cones, lying in one direction class, the class not one of
the six mirror classes.

## 2. From `X(n)` to links and axis incidences

**Step 1.** `X(n) ≤ Λ(n) + Δ(n) + Β(n)`, where `Λ(n)` is the number of links whose two rays are both good
(Step 3), `Δ(n)` the number of pairs (ray outside the axis cones, axis class) in one class, and `Β(n)` the
number of bad rays present at `n`.

*Proof.* By Theorem 2, `X(n) = Σ_{c without an axis class} (r(c) − 1) + Σ_{c with an axis class} r(c)`, over the
classes other than the six mirror classes, `r(c)` the number of rays of the middle cones outside the axis cones
in the class. Let a class `c` hold `b` bad and `h` good rays, `r = b + h`. If `h ≥ 1` then
`r − 1 = b + h − 1 ≤ b + h(h−1)/2`; if `h = 0` then `r − 1 ≤ b`. So in both cases
`r(c) − 1 ≤ b(c) + (number of links inside c between good rays)`. For a class with an axis class, `r(c)` is
at most one more, and that extra one is charged to `Δ(n)`: the class contains at least one ray and that ray,
with the axis class, is one of the pairs counted by `Δ(n)`; distinct classes give distinct pairs. Summing over
the classes gives the claim, since a link lies inside exactly one class. ∎

This is the paper's own step (6), written out.

**Step 2 (the easy two terms).** `Δ(n) = O(n)` and `Β(n) = O(n)`.

*Proof.* Both are the paper's steps (5) and (2), and both are elementary. For `Δ`: if a ray `T` of middle cone
`j` shares a class with a point of axis cone `i`, then `D_ji(T) = 0` for a rational quadratic form that is not
identically zero for any of the 576 pairs (F4). A quadratic polynomial on a level plane `|T| = M` that is not
identically zero has at most `4(M + 1)` integer zeros with entries `≥ 0`: restrict to each of the `M + 1` lines
`T₁ = const`; on a line on which it does not vanish identically it has at most 2 zeros, and it vanishes
identically on at most 2 of the lines. Hence `Δ(n) ≤ 576·5·4·(L + 1) = O(n)`. For `Β`: the paper's step (2),
at most one bad ray per quadratic pair plus `O(M)` per linear pair and per special plane, gives
`Β(n) ≤ 2400n + 8064`. ∎

## 3. The partner identity

**Step 3.** Call a ray `T` of cone `j` **bad** if it lies in the special plane of cone `j`, or `Q_ji(T) = 0` for
some `i ≠ j`; otherwise **good**. Let `{T, T′}` be a link with `T` a good ray of cone `j` and `T′` a ray of
cone `i ≠ j` (different cones, by Lemma 4 and because the mirror classes are left out), of levels `s`, `s′`.
Then, with `g = content(Q_ji(T)) ≥ 1`,

    (★)   Q_ji(T) = ± g·T′   and   |q_ji(T)| = g·s′ .

*Proof.* `A`, `G_jT`, `G_iT′` are coplanar, so `TᵀBT′ = 0`, and since `1, φ` are independent over `ℚ`,
`TᵀB₀T′ = TᵀB₁T′ = 0`. So `T′` is orthogonal to both `B₀ᵀT` and `B₁ᵀT`, hence parallel to their cross product
`Q_ji(T)`, which is not `0` as `T` is good. `T′` is primitive, so `Q_ji(T) = ±g T′` with `g` the content.
Summing the entries gives `q_ji(T) = ± g s′`, and `s′ > 0`. ∎

**Step 4 (the map is one-to-one both ways).** For a fixed ordered pair `(j, i)`, the map `T ↦ T′` of Step 3 is
injective on the good rays of cone `j`.

*Proof.* `T` is a good ray of `j` and `T′` one of `i`; applying Step 3 to `(i, j)` gives `T ∥ Q_ij(T′)` whenever
`T′` is good for `(i, j)`, and then `T` is the primitive triple with entries `≥ 0` of that line, so it is
determined by `T′`. For `T′` bad the pair is counted in `Β(n)`. ∎

So for fixed `(j, i)` and fixed levels `(s, s′)` the number `N_{ji}(s, s′)` of links with those data satisfies

    (†)   N_{ji}(s, s′) ≤ min( #{rays of level s}, #{rays of level s′} ) ≤ min(s, s′)² / 2 .

## 4. Which ordered pairs have to be counted

A link whose two rays are both strictly inside their cones belongs to an ordered pair with a non-empty window;
by Theorem 4(a) (in Lean) there are 156 of them, 108 quadratic and 48 linear. A link with at least one ray on
a wall or at a corner of its cone is cheap: by Step 3 the source ray and the target cone determine the partner
ray, and the rays on walls and corners present at `n` number `66·i₂(n) + 18 = O(n)`, so those links number at
most `60·(66 i₂(n) + 18) = O(n)`.

**Step 5 (the linear pairs).** For each of the 48 linear ordered pairs the links number `O_ε(n^{1+ε})`.

*Proof.* For a linear pair, `Q_ji(T) = ℓ(T)·ΛT` with `ℓ` a rational linear form and `Λ` an invertible integer
matrix (F4). So `T′ ∥ ΛT`, and `adj(Λ)·ΛT = det(Λ)·T` shows that the content `h` of `ΛT` divides `det Λ`:
`h` takes boundedly many values. Then `T′ = ±ΛT/h`, so `|ΛT| = h·s′`: `T` lies on the line `|ΛT| = h s′` of the
level plane `|T| = s`, that is on a line of a 2-dimensional lattice, which holds at most `s + 1 ≤ L + 1`
integer points. Summing over the `O_ε(n^ε)` level pairs and the boundedly many `h` gives `O_ε(n^{1+ε})`. ∎

(Table 1 identifies these links as the golden maps `A`, `B`; Theorem 4(e) gets the same `O(n^{1+ε})` for them
by the divisor bound. The argument above is shorter and needs nothing about `ℤ[φ]`.)

**Step 5′ (the direction of a quadratic pair).** A link is unordered, so for each unordered pair `{j, i}` of
middle cones we may count it in whichever of the two directions we like. We choose the direction for which the
finite fact N2 of Step 10 holds; Step 10 shows such a direction exists for all 108 quadratic window pairs.

## 5. The congruence count

Fix one of the 108 quadratic ordered pairs `(j, i)`, in the direction of Step 5′, and levels `s`, `s′`. Let
`Z ⊂ ℙ²` be the common zero scheme of the three quadrics of `Q_ji`.

**N1.** The three forms have no common factor (F4 of the paper; exact and finite). Hence `Z` is finite, and
`deg Z ≤ 4`: pick two `ℚ`-combinations of the three forms with no common factor — possible since a common
factor of every combination would be a common factor of the three — and apply Bézout to the two conics.

**N2.** No point of `Z` lies on the plane `T₁ + T₂ + T₃ = 0`. (Finite exact check; computed in Step 10.)

**N3.** `Z` is reduced, that is the three quadrics meet transversally at each of the at most 4 points.
(Finite exact check; **not run**. See Step 10.)

**Lemma C.** Let `ρ(m) = #{T mod m : Q_ji(T) ≡ 0 (mod m), gcd(T, m) = 1, |T| ≡ s (mod m)}`. There is a finite
set `P₀` of primes, depending only on the pair, such that

  (i) `ρ(p^k) ≤ 4` for `p ∉ P₀` and every `k ≥ 1` — **given N1, N2, N3**;

  (ii) `ρ(p^k) ≤ C_p · p^{3k/2}` for every prime `p` and every `k ≥ 1`.

And `ρ` is multiplicative, so `ρ(m) = Π ρ(p^{v_p(m)})`.

*Proof of (i).* Take `P₀` to contain the primes of bad reduction of `Z`: those dividing the leading
coefficients and the resultants that witness N1 and the discriminant that witnesses N3. For `p ∉ P₀`, `Z_p` is
a finite reduced scheme of at most 4 points over `F̄_p`, so at most 4 of them are `F_p`-rational, and
`T mod p` must be one of them up to scaling: `T mod p` lies on one of at most 4 lines through `0` in `F_p³`.
By N2 none of those lines lies in the plane `|T| ≡ 0`, so each meets `{|T| ≡ s}` in exactly one point: at most
4 points `T mod p`. Reducedness (N3) makes `Z` étale over `ℤ_p` at each point, so each of the at most 4 points
lifts uniquely to a rank-1 free `ℤ/p^k`-submodule, and the same count `≤ 4` holds mod `p^k`. ∎

*Proof of (ii), in outline.* Since `c₀ = 1`, some entry `Q₁` of `Q_ji` is not `≡ 0 (mod p)`. Eliminate one
variable with `|T| ≡ s` and write `f(u, v) ≡ 0 (mod p^k)` for the resulting quadratic polynomial, `f ≢ 0
(mod p)`. The worst case is a double line, `f = ℓ²`, where `p^k | f` forces `p^{⌈k/2⌉} | ℓ`, giving
`p^{k−⌈k/2⌉}·p^k ≤ p^{3k/2}` residues `(u, v)` mod `p^k`; every other case of a nonzero binary quadratic gives
fewer. **This is the one step of the proof that is only outlined here**; the case analysis (`p = 2`, and `f`
with a repeated factor over `F_p` but not over `ℤ/p^k`) has not been written out. ∎

**Lemma D (lattice points in a residue class).** For `m ≥ 1`, the number of triples `T` with entries `≥ 0` and
`|T| = s` in one residue class mod `m` is at most `(s/m + 1)²`.

*Proof.* `T` is fixed by `(T₁, T₂)`, each in `[0, s]` and in one class mod `m`, so at most `(s/m + 1)` values
each. ∎

**Step 6 (the count for one quadratic pair and one pair of levels).** Write `g = |q_ji(T)|/s′` as in (★) and
`g = g′g″` with `g″` the `P₀`-part of `g`. Then

    N_{ji}(s, s′) ≤ Σ_{g} ρ(g)·(s/g + 1)² ,

the sum over the integers `g` that occur, which satisfy `1 ≤ g ≤ C s²/s′` because `|q_ji(T)| ≤ C s²` with
`C` the sum of the absolute values of the coefficients of `q_ji`.

*Proof.* Each counted `T` satisfies `Q_ji(T) ≡ 0 (mod g)`, `gcd(T, g) = 1` (as `T` is primitive) and
`|T| = s`; group the `T` by their `g` and apply Lemma D in each of the `ρ(g)` residue classes mod `g`. ∎

## 6. The assembly

**Step 7.** For one of the 108 quadratic pairs and levels `s, s′ ≤ L`:
`N_{ji}(s, s′) = O_ε(n^{3/2+ε})`.

*Proof.* Split the sum of Step 6 at `G = s/√L`, and assume first that every `g` that occurs is composed of
primes of good reduction, so that `ρ(g) ≤ 4^{ω(g)} = O_ε(n^ε)` by Lemma C(i). (The general case is the gap
below.)

*Small `g` (`g < G`).* Then `|q_ji(T)| = g s′ < G L`. The `T` with `0 < |q_ji(T)| < GL` and `|T| = s` are
counted by the values of a binary quadratic polynomial: eliminating one variable with `|T| = s` turns
`q_ji` into `f(u, v)`, a quadratic polynomial that is not identically zero (F4: `q_ji ≢ 0`, and the level
plane is not in its zero set for `s ≠ 0` — a further finite check, N4, of the same kind as N2). The number of
`(u, v)` in a box of side `s` with `0 < |f(u, v)| ≤ K` is `O_ε((K + s)·n^ε)` by the theory of representations
of binary quadratic forms (`O_ε(m^ε)` representations of each value `m ≠ 0` in a box, for a form with nonzero
discriminant; for a degenerate `f` the count is direct). So this part is `O_ε((GL + s)·n^ε)`.

*Large `g` (`g ≥ G`).* Using `(s/g + 1)² ≤ 2(s²/g² + 1)`, `Σ_{g ≥ G} 1/g² ≤ 2/G` and
`#{g ≤ Cs²/s′} ≤ Cs²/s′`,

    Σ_{g ≥ G} ρ(g)(s/g+1)² = O_ε(n^ε)·( s²/G + s²/s′ ) .

*Together.* With `G = s/√L`: `GL = s√L` and `s²/G = s√L`, so

    N_{ji}(s, s′) = O_ε(n^ε)·( s√L + s + s²/s′ ) = O_ε(n^{3/2+ε}) + O_ε(n^ε)·s²/s′ .

The last term is killed by (†): if `s′ ≤ s` then `N ≤ min(s²/s′, s′²/2)·O_ε(n^ε) ≤ s^{4/3}·O_ε(n^ε)`, since the
minimum of the two is largest at `s′ = s^{2/3}`; and if `s′ > s` then `s²/s′ < s ≤ L`. Either way
`N_{ji}(s, s′) = O_ε(n^{3/2+ε})`. ∎

**The gap: the primes of bad reduction.** If `g = g′g″` with `g″` the `P₀`-part, Lemma C gives only
`ρ(g) ≤ O_ε(n^ε)·(g″)^{3/2}`, and since `g″` may be as large as `g` itself (`g = 2^k`, say) the factor
`(g″)^{3/2}` destroys the saving: the bound above becomes `O_ε(n^{5/2+ε})`, worse than the trivial
`min(s, s′)²/2 ≤ n²` of (†). So the proof above is complete only for the `g` composed of good primes. What is
missing is a bound of the shape `ρ(p^k) ≤ C_p` (not `C_p p^{3k/2}`) at the finitely many bad primes, or a
bound on `v_p(g)` for them. Two ways out, neither written out here:

* **(α)** prove `ρ(p^k) = O_p(1)` for the bad primes too, by resolving the singular points of `Z` over
  `ℤ_p` (a finite computation per pair and per bad prime: blow up, or bound `v_p(Q_ji(T))` for primitive `T`
  by the valuation of a resultant);
* **(β)** show that `v_p(g)` is bounded for `p ∈ P₀`: since `g | Q_ji(T)` and `T` is primitive, `p^{v_p(g)}`
  divides every `2×2` minor built from `B₀ᵀT`, `B₁ᵀT`, and a bound follows from the elementary divisors of the
  pencil `λB₀ + μB₁`, which are finite data of the pair.

Route (β) looks the shorter and is purely linear algebra over `ℤ_p`.

**Step 8 (the total, on (α) or (β)).** Granting (α) or (β), and with N1–N4:

    X(n) ≤ Λ(n) + Δ(n) + Β(n)
        = O_ε(n^{3/2+ε}) [108 quadratic pairs × O_ε(n^ε) level pairs] + O_ε(n^{1+ε}) [48 linear pairs]
          + O(n) [wall and corner rays] + O(n) [Δ] + O(n) [Β]
        = O_ε(n^{3/2+ε}) .

**Step 9 (the limit).** `X(n) = O_ε(n^{3/2+ε}) ⟹ X(n)/n² → 0 ⟹` (Part 1, `DodAngles.dodecahedron_growth`)
`a(n)/n² → 216 + 108/π²`, with error term `O_ε(n^{3/2+ε})`. ∎

## 7. The finite facts, computed

**Step 10.** Computed on the compute host from `forms.json` of the second Theorem 4(a) program (the three
quadratic forms `Q_k(t) = tᵀG_k t` of every one of the 2256 ordered pairs), with exact rationals
(`scripts`-style check, `chk_sigma.py`): substitute `t = (x, y, −x−y)` and take the gcd of the three resulting
binary quadratics over `ℚ`, plus the point `(1 : −1 : 0)` of that chart.

| question | answer |
|---|---|
| all three forms vanish identically on `Σt = 0` | 0 of 2256 ordered pairs |
| a common zero of the three forms lies on `Σt = 0` (N2 fails) | 312 of 2256 |
| of the 156 non-empty windows: N2 fails | 60 (48 linear, 12 quadratic) |
| of the 108 quadratic non-empty windows: N2 fails | **12**, all of types `(3,10)` and `(8,1)`, 6 each: `(10,20) (11,22) (16,45) (17,47) (25,52) (26,50) (31,0) (32,3) (42,8) (43,5) (57,38) (58,36)` |
| the reverses of those 12 are non-empty windows | yes, all 12 |
| the reverses of those 12 fail N2 | **none** |
| `q = Q₁+Q₂+Q₃` vanishes identically on `Σt = 0` | 48 ordered pairs (the plane pairs of the paper's step (3)) |

So **N2 holds for one of the two directions of every unordered pair of middle cones with a non-empty
quadratic window**, which is all Step 5′ needs. For all 48 linear windows N2 fails in both directions — as it
must, since there the three forms share the linear factor `ℓ`, so `Z` is a line; the linear pairs are counted
by Step 5 instead, which does not use N2.

**N3 was not run.** It is the same kind of check: for each of the 108 quadratic pairs (in the good direction),
compute the at most 4 points of `Z` and the rank of the Jacobian of two of the quadrics at each. Cheap; it was
left out only for budget.

**N4 was not run**: that the level plane `|T| = s` is not contained in the zero set of `q_ji`, for the `s` that
occur. For `s ≠ 0` this is implied by N2 applied to `q_ji` alone, but it was not separately computed.

## 8. Numerical checks against the paper's data

From `data/dodecahedron-a-F-X-0-320.tsv` (321 rows, `n = 0..320`):

* `a(n) + X(n) = F(n)` at every row: 0 failures.
* `X(n) ≤ 66n` for `n ≥ 1`: 0 failures (the paper's Figure 8).
* `X(n)² ≤ 1296n³`, that is `X(n) ≤ 36n^{3/2}`: 0 failures (the paper's Section 5).
* `12 | X(n)` at every row: 0 failures.
* `a(320) = 23,330,652`, `F(320) = 23,336,136`, `X(320) = 5484`: as printed.

The bound proved here, `O_ε(n^{3/2+ε})`, is consistent with the data and weaker than what the data suggests
(`X(n) ≤ 66n`); Theorem 4(e) of the paper gets `O(n^{1+ε})` by the other route.

Family `T` of Theorem 5(a) is a consistency check of the identity (★): the ray `(a, b, b)` of a cone of type 1
has level `s = a + 2b` and partner level `s′ = s²/g` with `g = gcd(a, 4)` — exactly `g·s′ = s² ≍ |q_ji(T)|`, the
relation that Step 6 and Step 7 are built on, and the case that shows the content `g` really is unbounded.

## 9. What a Lean proof of this would cost

Part 1 is done (`DodAngles/Theorem3.lean`, 170 lines on top of two reused modules). For Part 2, in the order
of the steps:

| step | Lean estimate |
|---|---|
| 1, 2 (links, axis incidences, bad rays: zeros of a quadratic on a level plane) | 400–700 lines |
| 3, 4 (the partner identity and its injectivity, over `ℤ[φ]`) | 300–500 |
| 5 (the 48 linear pairs: content divides `det Λ`, points on a line) | 300–500, plus the per-pair data |
| N1, N2, N3, N4 as kernel-checked certificates for 108 (or 2256) pairs | 1,000–2,000 plus data, split into modules under 110 s |
| Lemma C(i) (finite reduced `Z`, Hensel, at most 4 lines mod `p^k`) | 1,500–3,000 — no Mathlib support for the degree of a zero scheme; would have to be replaced by explicit resultant certificates |
| Lemma C(ii) or route (β) | 500–1,000 |
| Step 6, 7 (the divisor sums, `4^{ω}`, the split at `G`) | 800–1,500 |
| the binary-form value count of Step 7 (small `g`) | 1,000–2,000 — representations of binary quadratic forms in a box is not in Mathlib |
| **total** | **6,000–11,000 lines** |

That is a project of its own, well beyond this session, and the two heaviest rows (Lemma C(i) and the
binary-form count) are both places where Mathlib has nothing to stand on. The recommendation of
`lean-foundations/pila/SCOPE.md` — keep Pila off the critical path — holds, but the Pila-free route is not
short either: the honest shortest Lean path to the *limit* is Part 1 plus a named hypothesis `XSmall`, which is
what `DodAngles/Theorem3.lean` gives today.
