# Theorem 3 without Pila's theorem: the short proof (1 January 2027)

Replaces the route of XBOUND.md, whose gap at the primes of bad reduction does not arise here. Statement:
for every ε > 0, `X(n) = O_ε(n^{3/2+ε})`; hence `a(n)/n² → 216 + 108/π²`. With Claude (Anthropic).
Notation and steps (1), (2), (5) as in the paper's proof of Theorem 3. `τ(m)` is the number of divisors of `m`.

**Lemma A.** Let `m ≥ 1`, `D` an integer, `W ≥ 0`. Among `W + 1` consecutive integers at most
`τ(m)(W/√m + 1)` satisfy `w² ≡ D (mod m)`.
Proof. If there is none, nothing is to prove. Fix one solution `w₁`. For a solution `w` put `d = gcd(m, w − w₁)`.
`m` divides `(w − w₁)(w + w₁)`, and `m/d` is prime to `(w − w₁)/d`, so `m/d` divides `w + w₁`. So `w` lies in one class
mod `d` and in one class mod `m/d`; one of the two is at least `√m`, so at most `W/√m + 1` of the integers have this `d`.
Sum over the `τ(m)` divisors. ∎

**Lemma B.** Let `q` be a ternary quadratic form with integer coefficients and suppose `a = q(e) ≠ 0` for one of the three
edge directions `e = (1,−1,0), (0,1,−1), (1,0,−1)`. For `s ≥ 0`, `m ≥ 1`, the number of triples `T` with entries `≥ 0`,
sum `s` and `m | q(T)` is at most `(s + 1) τ(m) (2|a|s/√m + 1)`.
Proof. The triples of sum `s` lie on `s + 1` lines `T = T₀ + v e`, `0 ≤ v ≤ s`. On a line `q(T) = a v² + b v + c` with
integers `b, c`, and `4a q(T) = w² − D`, `w = 2av + b`, `D = b² − 4ac`. Different `v` give different `w` in an interval
of length `2|a|s`. Lemma A. ∎

**The bound.** Let `{T, T′}` be two different good rays in one class without an axis class, both present at shell `n`, in
the middle cones `j ≠ i` (Lemma 4), primitive, of levels `s ≤ s′` (name the ray of lower level `T`). `T′` is parallel to
`Q_ji(T) ≠ 0` and primitive, so `Q_ji(T) = ±g T′` with `g ≥ 1` the content, and adding the entries `q_ji(T) = ±g s′`:
**`s′` divides `q_ji(T)`.** The pair `(j, i)` is not one of the 48 pairs of a cone and its opposite, which carry no
coincidence (F4); for the other 2208 ordered pairs `q_ji` is not zero in one of the three edge directions (F4′, exact
check). By Lemma B with `m = s′ ≥ s` the number of `T` for given `(j, i, s, s′)` is at most
`(s + 1) τ(s′) (2A√s + 1)`, `A` the largest of the 2208 numbers `|a|`; and `T` determines `T′`. Both levels divide one of
`n, n + 1, n + 2, 2n + 1, 2n + 3` (Proposition 2) and are at most `L = 2n + 3`. With `t(n)` the largest number of
divisors of these five numbers the good pairs number at most
`2208 · (5 t(n))² · (L + 1) · t(n) · (2A√L + 1)`; the divisor bound `t(n) = O_ε(n^ε)` and steps (2), (5), (6) give
`X(n) = O_ε(n^{3/2+ε})`. ∎ (If `s′` divides an `N`, `τ(s′) ≤ τ(N)`.)

**Checked** by `scripts/shortbound_exact.py` (integers only): Lemma A for every `m < 60`, every `D`, every start, five
lengths (control: with `W/m` for `W/√m` it fails); `q_ji` is zero in all three edge directions for exactly 48 ordered
pairs, closed under exchange, one partner for each cone; for these the partner with positive multiplier has no positive
entry (primitive `T` to level 40; the proof for all `T` is the paper's F4); `|q_ji(T)| = g s′` for all 115,680 partners with
entries of one sign found to level 16; the count of Lemma B for all 69,768 level pairs `s ≤ s′` among them.

**What is not used:** Pila's theorem, windows, zero schemes, primes of bad reduction, the degree of a surface.
The constant is effective, from an explicit divisor bound.
