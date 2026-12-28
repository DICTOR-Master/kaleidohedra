# Heptahedra pyramids and octahedron: proofs of the counts (29 Dec 2026)

Proofs, for every n ≥ 1, of the counts in BRIEF-from-chat.md. Shared points count once. With Claude (Anthropic).
Status: candidates only, as in the brief; nothing here is submitted or proposed anywhere.

## 0. What is proved

| Body (n layers) | Count | Formula | Proof | Lean |
|---|---|---|---|---|
| Triangular pyramid | solids | n(n+1)(2n+1)/6 = P(n) (A000330) | Section 3 | proved |
| Triangular pyramid | corners | (4n³ + 27n² + 23n + 6)/6 | Section 3 | proved |
| Triangular pyramid | copper sites | (4n³ + 27n² + 41n + 6)/6 | Section 3 | proved |
| Square pyramid | solids | n(n+1)(2n+1)/3 = 2 P(n) (A006331) | Section 4 | proved |
| Square pyramid | corners | (4n³ + 21n² + 14n + 3)/3 | Section 4 | proved |
| Square pyramid | copper sites | (8n³ + 57n² + 49n + 6)/6 | Section 4 | proved |
| Octahedron | solids | 2n(2n² + 1)/3 = 2 Oct(n) (twice A005900; the values of A035597) | Section 5 | proved |
| Octahedron | corners | (n+1)(2n+1)(4n+3)/3 = P(2n+1) (the values of A100157) | Section 5 | proved |
| Octahedron | copper sites | (n+1)(8n² + 19n + 3)/3 | Section 5 | proved |

Here P(n) = n(n+1)(2n+1)/6 (square pyramidal numbers) and Oct(n) = n(2n² + 1)/3 (octahedral numbers). The OEIS entries
A000330, A006331, A005900, A035597 and A100157 belong to their authors; this note only meets their values.
Section 6: no matching of the octahedron's corners with the solids of the triangular pyramid of 2n + 1 layers was found, and
none can respect the three-fold symmetry. Section 7: the triangular pyramid is exactly the filled build of one cone of #126
(Theorem 7), for the regular tetrahedron of #126's Theorem 1; the map is given. Section 8: all nine formulas are also proved in Lean. Section 9: the exact checks of every step.

## 1. The frame

The brief's solid D at o has the tip o + (−3,−3,−3), the three corners o + (1,1,−3), o + (1,−3,1), o + (−3,1,1) where the long
edges end ("cut corners"), the six hexagon corners o + (all arrangements of (3,1,−1)), and the three copper sites on the long
edges o + (−1,−1,−3), o + (−1,−3,−1), o + (−3,−1,−1). The turned solid U at o is the same set with all signs reversed, moved to
o + (2,2,2). Positions are o = 4w with w in the lattice L = {w ∈ ℤ³ : w₁ + w₂ + w₃ even}.

Every corner and site P has three odd coordinates; put q = (P − (1,1,1))/2 ∈ ℤ³. Write e₁, e₂, e₃ for the unit vectors,
f₁ = (1,1,0), f₂ = (1,0,1), f₃ = (0,1,1), and call the six arrangements of (1,−1,0) the *layer directions* (they are the
differences fᵢ − fⱼ, and they keep the coordinate sum). An *edge* is a pair {u, v} of points of L with v − u a layer direction;
its *midpoint mark* is u + v.

**Lemma 1 (one solid).** In the q frame:
- D at w: tip 2(w − (1,1,1)); cut corners 2(w − eᵢ), i = 1, 2, 3; hexagon corners 2w + h, h the six layer directions, which are
  the midpoint marks of the six edges {w, w + h}; long-edge sites: the midpoint marks of the three edges of the triangle
  {w − f₁, w − f₂, w − f₃}.
- U at w: tip 2(w + (1,1,1)); cut corners 2(w + eᵢ); the same six hexagon corners 2w + h; long-edge sites: the midpoint marks
  of the three edges of the triangle {w + f₁, w + f₂, w + f₃}.

Proof. For D at o = 4w: the tip gives q = (4w − (4,4,4))/2; the corner o + (1,1,−3) gives q = 2w + (0,0,−2), and likewise the
other two; o + (3,1,−1) gives q = 2w + (1,0,−1) = w + (w + (1,0,−1)), and likewise for the other five; the site o + (−1,−1,−3)
gives q = 2w − (1,1,2) = (w − f₂) + (w − f₃), and likewise. For U the offsets from (1,1,1) + 4w change sign: P = 4w + (2,2,2) − v
gives q = 2w − (v − (1,1,1))/2, the point reflection of D's q points in 2w. ∎

**Lemma 2 (which points fall together).** (a) A point 2x never equals a midpoint mark (three even coordinates against exactly
two odd ones). (b) The midpoint mark determines its edge: the two odd places of q = u + v give ±h, and {u, v} = {(q − h)/2,
(q + h)/2} for either sign. (c) Every edge is a side of exactly one triangle t + {f₁, f₂, f₃} and of exactly one triangle
t − {f₁, f₂, f₃}: if v − u = fⱼ − fᵢ (which fixes the ordered pair i, j) then t = u − fᵢ, respectively t = u + fⱼ.

So for a body with U at the positions W_U and D at the positions W_D, with W = W_U ∪ W_D:

- X = (W_U + S) ∪ (W_D − S), S = {e₁, e₂, e₃, (1,1,1)}: the tips and cut corners (points x of odd coordinate sum);
- H = the edges with at least one end in W: the hexagon corners;
- Λ = the sides of the triangles w + {fᵢ} (w ∈ W_U) and w − {fᵢ} (w ∈ W_D): the long-edge sites;

and **corners = |X| + |H|, copper sites = |X| + |H ∪ Λ| = corners + |Λ \ H|.** Also |H| = 6|W| − I(W), where I(W) is the number
of edges with both ends in W (each point of W lies on six edges; an edge inside W is counted twice).

**p coordinates (Sections 3 and 4).** Every w ∈ L is −(p₁f₁ + p₂f₂ + p₃f₃) for exactly one p ∈ ℤ³. In p coordinates the layer
directions are again the arrangements of (1,−1,0), so edges keep the sum p₁ + p₂ + p₃; the triangle w + {fᵢ} of U is
{p − e₁, p − e₂, p − e₃} and the triangle of D is {p + e₁, p + e₂, p + e₃}. For the points of X write x = (1,1,1) − (z₁f₁ + z₂f₂ +
z₃f₃); since e₁ = (1,1,1) − f₃, e₂ = (1,1,1) − f₂, e₃ = (1,1,1) − f₁ and (2,2,2) = f₁ + f₂ + f₃,

- U at p gives z ∈ {p, p + e₁, p + e₂, p + e₃} (the first is the tip),
- D at p gives z ∈ {p + (1,1,1), p + (0,1,1), p + (1,0,1), p + (1,1,0)} (the first is the tip),

and z ↦ x is one-to-one.

## 2. Sums used

Σ_{t=1}^{n} t = n(n+1)/2; Σ_{t=1}^{n} t² = P(n); Σ_{t=1}^{n} t(t+1) = n(n+1)(n+2)/3; the number of (i, j, m) ≥ 0 with
i + j + m = k is (k+1)(k+2)/2, and with i + j + m ≤ k it is (k+1)(k+2)(k+3)/6; the number of triples of positive whole numbers
with sum s is (s−1)(s−2)/2.

## 3. The triangular pyramid

Positions (brief): o = (−4i−4j, −4i−4m, −4j−4m), that is p = (i, j, m) ≥ 0, with p₁ + p₂ + p₃ = k the layer, k = 0, …, n − 1.
U at every position, D at the positions with k ≤ n − 2.

**Solids.** (n)(n+1)(n+2)/6 + (n−1)n(n+1)/6 = n(n+1)(2n+1)/6 = P(n). ∎

**X.** From U: all z ≥ 0 with sum ≤ n (z = p or p + eᵢ with p ≥ 0 of sum ≤ n − 1; conversely z = 0 is a tip, and z ≠ 0 of sum
≤ n is p + eᵢ for a place i with zᵢ ≥ 1). From D: p + (1,1,1) and p + (1,1,1) − eᵢ with p ≥ 0 of sum ≤ n − 2; these are ≥ 0 with
sum ≤ n + 1, and the only ones of sum n + 1 are the tips p + (1,1,1) with p of sum n − 2: all triples of positive whole numbers
with sum n + 1. So X = {z ≥ 0, sum ≤ n} ∪ {z ≥ 1, sum = n + 1} and
|X| = (n+1)(n+2)(n+3)/6 + n(n−1)/2.

**H.** W = W_U. Edges stay in a layer. Layer k is a triangle with N = (k+1)(k+2)/2 points; the edges inside it in one of the
three directions eᵢ − eⱼ correspond to its points with pⱼ ≥ 1, that is to the points of layer k − 1: k(k+1)/2 each. So the layer
has 6N − 3k(k+1)/2 = 3(k+1)(k+4)/2 edges with an end in it, and
|H| = Σ_{k=0}^{n−1} 3(k+1)(k+4)/2 = (3/2)(P(n) + 3n(n+1)/2) = n(n+1)(n+5)/2.

**Corners.** |X| + |H| = [(n³ + 6n² + 11n + 6) + (3n² − 3n) + (3n³ + 18n² + 15n)]/6 = **(4n³ + 27n² + 23n + 6)/6**. ∎

**Λ \ H.** D at p (sum k ≤ n − 2): its triangle {p + eᵢ} lies in layer k + 1 ≤ n − 1 and has its corners in W, so its sides are in
H. U at p (sum k): the corner p − eᵢ of its triangle is in W exactly when pᵢ ≥ 1; so the side {p − eᵢ, p − eⱼ} is outside H
exactly when pᵢ = pⱼ = 0. That happens for p = 0 (three sides) and for p = k e_l, 1 ≤ k ≤ n − 1 (one side each, three values
of l). By Lemma 2(c) these 3 + 3(n − 1) sides are different edges. So |Λ \ H| = 3n and

**Copper sites** = corners + 3n = **(4n³ + 27n² + 41n + 6)/6**. ∎

## 4. The square pyramid

Positions (brief): o = (−4k+4i+4j, 4i−4j, −4k), 0 ≤ i, j ≤ k ≤ n − 1. Solving w = −(p₁f₁ + p₂f₂ + p₃f₃) gives
p = (−i, k − j, j). So, writing p = (x, β, γ) and s = β + γ,

W = {(x, β, γ) : β, γ ≥ 0, s ≤ n − 1, −s ≤ x ≤ 0}, with (s+1)² points for each s; U and D at every point.

**Solids.** 2 Σ_{s=0}^{n−1} (s+1)² = 2P(n). ∎

**X.** By Section 1, X in z coordinates is W + {0,1}³. Fix (y, z') = (β + ε₂, γ + ε₃). The first coordinate then runs through
[−s, 1], s = β + γ, and these ranges are nested, so the largest possible s decides. If y + z' ≤ n − 1 (y, z' ≥ 0): s = y + z',
giving y + z' + 2 values. If y + z' = n: s = n − 1 (lower a coordinate that is ≥ 1), giving n + 1 values, for n + 1 pairs. If
y + z' = n + 1: both ε are 1, so y, z' ≥ 1 (n pairs), s = n − 1, n + 1 values. Hence
|X| = Σ_{t=0}^{n−1} (t+1)(t+2) + (n+1)² + n(n+1) = n(n+1)(n+2)/3 + (n+1)(2n+1).

**H.** |W| = P(n). Edges inside W: direction e₂ − e₃ keeps x and s: s(s+1) for each s, in all (n−1)n(n+1)/3. Direction e₁ − e₂:
(x, β, γ) and (x+1, β−1, γ) are both in W exactly when β ≥ 1 and −s ≤ x ≤ −1: s² for each s, in all P(n−1). Direction e₁ − e₃:
the same, P(n−1). So I(W) = (n−1)n(n+1)/3 + (n−1)n(2n−1)/3 = n²(n−1) and
|H| = 6P(n) − n²(n−1) = n³ + 4n² + n.

**Corners.** |X| + |H| = [(n³ + 3n² + 2n) + (6n² + 9n + 3) + (3n³ + 12n² + 3n)]/3 = **(4n³ + 21n² + 14n + 3)/3**. ∎

**Λ \ H.** U at p = (x, β, γ): the corners of its triangle are A₁ = (x−1, β, γ), A₂ = (x, β−1, γ), A₃ = (x, β, γ−1). If x ≠ −s
then A₁ ∈ W, and A₂, A₃ ∉ W would need β = γ = 0, so s = 0 = x: impossible; no side is outside H. If x = −s then none of the
Aᵢ is in W, and all three sides are outside H: 3 Σ_{s=0}^{n−1} (s+1) = 3n(n+1)/2 sides.
D at p: B₁ = (x+1, β, γ), B₂ = (x, β+1, γ), B₃ = (x, β, γ+1). If s ≤ n − 2 then B₂, B₃ ∈ W: nothing new. If s = n − 1 then
B₂, B₃ ∉ W, and B₁ ∈ W exactly when x ≠ 0: the side B₂B₃ is outside H for all n² such p, the sides B₁B₂, B₁B₃ for the n such p
with x = 0: n² + 2n sides. The sides from U and from D are different edges: B₂B₃ has both ends with β + γ = n, while the ends
of the U sides have β + γ ≤ n − 1; B₁ has first coordinate 1, while the ends of the U sides have first coordinate ≤ 0. Sides
of different triangles of one kind are different edges (Lemma 2(c)). So |Λ \ H| = 3n(n+1)/2 + n² + 2n = n(5n+7)/2 and

**Copper sites** = (8n³ + 42n² + 28n + 6)/6 + (15n² + 21n)/6 = **(8n³ + 57n² + 49n + 6)/6**. ∎

## 5. The octahedron

Let m = n − 1 and W' = {w ∈ ℤ³ : |w₁| + |w₂| + |w₃| ≤ m, w₁ + w₂ + w₃ ≡ m (mod 2)}. The brief's positions are o = 4w, w ∈ W' (n odd)
or w ∈ W' + e₁ (n even); U and D at every position. All the sets of Section 1 are built from W by adding fixed vectors, so for
the counts we may work with W' itself (for n even W' consists of points of odd sum, and "edges", X, H, Λ are read with the two
classes of ℤ³ exchanged). Write ‖w‖ = |w₁| + |w₂| + |w₃|.

**Slices.** For fixed w₃ = c put r = m − |c|; the slice is {(a, b) : |a| + |b| ≤ r, a + b ≡ r (mod 2)}. With u = a + b, v = a − b
(|a| + |b| = max(|u|, |v|), and u ≡ v always) the slice is the square grid u, v ∈ {−r, −r+2, …, r}: (r+1)² points.
So |W'| = (m+1)² + 2 Σ_{r=0}^{m−1} (r+1)² = n² + (n−1)n(2n−1)/3 = n(2n² + 1)/3 = Oct(n).

**Solids.** 2 Oct(n) = 2n(2n² + 1)/3. ∎

**X.** W' + {±eᵢ} is the set B of all x with ‖x‖ ≤ m + 1 and sum ≡ m + 1: a point x ≠ 0 of B is w ± eᵢ with w obtained by moving
a non-zero coordinate one step towards 0; x = 0 occurs only for m odd, and then e₁ ∈ W'. By the slice count, |B| = Oct(n+1).
For w ∈ W', ‖w + (1,1,1)‖ = ‖w‖ + (number of coordinates ≥ 0) − (number of coordinates < 0). It has the parity of m + 1, so it
is either ≤ m + 1 (then w + (1,1,1) ∈ B) or equal to m + 3, and the latter exactly when ‖w‖ = m and w ≥ 0: (m+1)(m+2)/2 =
n(n+1)/2 points, all outside B. By the symmetry w ↦ −w the same holds for w − (1,1,1) with w ≤ 0; the two caps are different
(all coordinates positive against all negative). So
|X| = Oct(n+1) + n(n+1) = (n+1)(2n² + 4n + 3)/3 + n(n+1).

**H.** W' is unchanged by permuting coordinates, so I(W') = 3N, N = the number of w ∈ W' with w + (1,−1,0) ∈ W'. In a slice, the
step (1,−1) is v ↦ v + 2 on the grid: r(r+1) pairs. So N = m(m+1) + 2 Σ_{r=0}^{m−1} r(r+1) = m(m+1)(2m+1)/3 and
|H| = 6 Oct(n) − (n−1)n(2n−1) = 2n³ + 3n² + n = n(n+1)(2n+1).

**Corners.** |X| + |H| = (n+1)[(2n² + 4n + 3) + 3n + 3n(2n+1)]/3 = (n+1)(8n² + 10n + 3)/3 = **(n+1)(2n+1)(4n+3)/3** = P(2n+1). ∎

**Λ \ H.** U at w = (a, b, c): the corner w + f₁ = (a+1, b+1, c) has ‖w + f₁‖ = ‖w‖ + σ(a) + σ(b), σ(t) = 1 for t ≥ 0 and −1 for
t < 0, of the parity of m; so it is outside W' exactly when ‖w‖ = m and a, b ≥ 0. Likewise w + f₂ (a, c ≥ 0) and w + f₃
(b, c ≥ 0). A side has both ends outside W' only if two corners are outside, which forces a, b, c ≥ 0, and then all three are.
So the sides outside H are the three sides of the triangles of the (m+1)(m+2)/2 positions with ‖w‖ = m, w ≥ 0: 3n(n+1)/2
edges (Lemma 2(c)). By the symmetry w ↦ −w, D gives the same number, with w ≤ 0; the two families are different edges (the
ends have coordinate sum m + 2 > 0 against −(m + 2)). So |Λ \ H| = 3n(n+1) and

**Copper sites** = (n+1)(8n² + 10n + 3)/3 + 3n(n+1) = **(n+1)(8n² + 19n + 3)/3**. ∎

## 6. Octahedron corners and P(2n + 1): no matching found

The octahedron of n layers has P(2n+1) corners, and the triangular pyramid of 2n + 1 layers has P(2n+1) solids. Section 5 proves
the first, Section 3 the second, so the numbers are equal for every n. We looked for a geometric matching of the corners with
the solids and found none. The proof of Section 5 splits the corners as

P(2n+1) = Oct(n+1) + n(n+1) + n(n+1)(2n+1) = [tips and cut corners in the ball] + [the two caps of tips] + [hexagon corners],

or, with Oct(n+1) = P(n+1) + P(n), as 8P(n) + (n+1)(2n+1): the hexagon corners are three classes of 2P(n) each (by which
coordinate of the frame of Section 8 is odd), and the tips and cut corners are 2P(n) + (n+1)(2n+1). On the pyramid's side the
shells hold 1², 2², …, (2n+1)² solids; the even squares add up to 4P(n) and the odd ones to 4P(n) + (n+1)(2n+1), so the same two
numbers 8P(n) and (n+1)(2n+1) appear. That is a matching of totals of parts only; we found no map of single corners to single
solids behind it.

One kind of matching is impossible. Both bodies have a three-fold turn (the octahedron: the cyclic change of the three
coordinates, about the line through its centre at right angles to the hexagons; the pyramid: the cyclic change of i, j, m).
A matching that respects the turn would match the fixed points.
- Pyramid of N = 2n + 1 layers: the fixed solids are U at (i, i, i), 3i ≤ 2n, and D at (i, i, i), 3i ≤ 2n − 1:
  ⌊2n/3⌋ + ⌊(2n−1)/3⌋ + 2 ≥ (4n + 1)/3 of them.
- Octahedron: hexagon corners are never fixed (two odd coordinates and one even in the q frame). A fixed point of X is (s, s, s):
  in the ball when 3|s| ≤ n and s ≡ n (mod 2), at most ⌊n/3⌋ + 1 points; in a cap when 3 divides n − 1, at most 2 points.
  So at most n/3 + 3.
For n ≥ 3, (4n + 1)/3 > n/3 + 3; for n = 2 the counts are 4 and 1. So **for every n ≥ 2 no matching of the octahedron's corners
with the pyramid's solids commutes with the three-fold turn.** (For n = 1 both counts are 2.) Whether some other natural matching
exists we do not know; the equality of the two numbers rests on the two formula proofs alone.

## 7. The triangular pyramid and #126's cone: the same build

#126 (The DICTO Heptahedra, Version 4), Section 2 and Theorem 7: for a tetrahedron T = (O, X₁, X₂, X₃) with kept corner O, H(T) is
T with X₁, X₂, X₃ cut a third of the way along the edges; aᵢ = (2/3)(Xᵢ − O); H′(T) is the point reflection of H(T) in the centre
O + (a₁ + a₂ + a₃)/2 of its parallelepiped; shell d is the pieces H(T) + n₁a₁ + n₂a₂ + n₃a₃, n₁ + n₂ + n₃ = d; the window pieces are
H′(T) + m₁a₁ + m₂a₂ + m₃a₃, those with m₁ + m₂ + m₃ = d − 1 coming in with shell d (study 2026-12-21-heptahedra-whole-shells,
"Definition"). #126's Theorem 1 takes the regular T₀ = (0,0,0), (3,3,0), (3,0,3), (0,3,3) = (0, 3f₁, 3f₂, 3f₃), with aᵢ = 2fᵢ and
reflection centre (2,2,2).

**Statement.** Let φ(P) = ((5,5,5) − P)/2 (a point reflection with scale 1/2: a similarity). Then, for the brief's solids,

- φ(U at o) = H(T₀) + i a₁ + j a₂ + m a₃ for o = (−4i−4j, −4i−4m, −4j−4m): **U is the moved piece**, and layer k = i + j + m is
  shell k;
- φ(D at o) = H′(T₀) + i a₁ + j a₂ + m a₃: **D is the turned (window) piece**, and the D solids of layer k are the window pieces
  that come in with shell k + 1.

So the brief's rule "U everywhere in layers 0..n−1, D everywhere except in the bottom layer" is exactly "shells 0..n−1 with
their window pieces" (window pieces with m₁ + m₂ + m₃ ≤ n − 2): **the triangular pyramid of n layers is the filled build of depth
n − 1 in the cone of T₀** (#126 Theorem 7(a), (b); its count "5, 14, 30, 55, …" is the solids count P(n)). Yes.

Proof. U at o = 0 is the tetrahedron with corners (2,2,2) − c₀, …, (2,2,2) − c₃ = (5,5,5), (−1,−1,5), (−1,5,−1), (5,−1,−1), cut at
the last three. φ sends these to 0, 3f₁, 3f₂, 3f₃ (and thirds of edges to thirds of edges), so φ(U at 0) = H(T₀). A move of U
by o = −4(i f₁ + j f₂ + m f₃) becomes a move by 2(i f₁ + j f₂ + m f₃) = i a₁ + j a₂ + m a₃. D at o is the point reflection of U at o in o + (1,1,1) (the hexagon centre), and
φ(o + (1,1,1)) = (2,2,2) + i a₁ + j a₂ + m a₃, the centre of the parallelepiped of the moved piece. ∎

Two remarks on scope. (1) #126's five Platonic builds use the centre tetrahedra of the solids, none of which is regular (centre
to face corners); their cones are affine images of this one (#126 Corollary 2), and an affine map keeps "which points fall
together". So the three triangular counts of Section 3 hold, unchanged, for the filled build of depth n − 1 in one cone of every
body of #126 (corners and long-edge midpoints of that cone's pieces). (2) The frame used in the Lean file of Section 8, corners
2(a,b,c) + o for moved and 2(a,b,c) + (2,2,2) − o for turned pieces, is the frame "3X in the basis T₁, T₂, T₃" of that study.

## 8. Lean

All nine formulas are also proved in Lean 4 with Mathlib, for every n, as cardinalities of explicit finite sets of triples of
natural numbers (lean-pilot/TriPyramid.lean, SquarePyramid.lean, Octahedron.lean; each file stands alone; theorems
solids_formula, corners_formula, sites_formula in each, and corners_eq_pyramidal for the octahedron; axioms propext,
Classical.choice, Quot.sound only; no sorry, no native_decide).

What the Lean statements say. Each file writes down the ten corners and the three long-edge sites of the moved piece (U) and of
the turned piece (D) at a position, as lists of triples, in a whole-number frame; the set of positions; the corner set as the
union of the lists over the positions (a Finset, so shared points count once); and proves 6 × or 3 × its cardinality equal to
the polynomial, with n = m + 1.
- TriPyramid: the frame of #126's cone (Section 7, remark 2): moved piece at p = (a, b, c): corners 2p + o, o = 0, 2e_x, 2e_x + e_k;
  turned piece: 2p + (2,2,2) − o; long-edge sites 2p + e_x and 2p + (2,2,2) − e_x. Positions a + b + c ≤ m (moved), ≤ m − 1 (turned).
- SquarePyramid, Octahedron: the same frame with the first coordinate reversed and moved by 2 (so that everything is a natural
  number). Square pyramid: positions (i, b, c) with i ≤ b + c ≤ m. Octahedron: positions (i, b, c) in [0, m]³ with
  i ≤ b + c ≤ i + m, a cube cut by two planes.

What is not in Lean: that these lists are the brief's solids. That is an exact finite check outside Lean
(scripts/lean_frame_checks.py, n = 1..12: every solid of the three bodies, mapped by one fixed affine map per body, has exactly
the Lean lists at its position, and the position sets are the ones above). The space-filling of the pieces is #126's Theorem 1
(Lean there) and is not used for the counts.

How the Lean proofs go (the same sets as Sections 3 to 5, cut differently). Points are sorted by which entries are odd: none
(tips and cut corners), or exactly one (hexagon corners and long-edge sites; first, second or third entry). Halving gives four
regions of triples for the corners and four for the sites; each region is shown equal to a union of standard pieces whose
sizes are proved by induction: for the triangular pyramid simplices a + b + c ≤ k; for the other two the slabs
{b + c ≤ k, a < b + c + d} (size Σ (t+1)(t+d)), single levels, and for the octahedron the same slabs turned over by a point
reflection. For the octahedron this gives the corner count in the form 8P(n) + (n+1)(2n+1): hexagon corners 3 × 2P(n), tips and
cut corners 2P(n) + (n+1)(2n+1).

lean-pilot/check.sh compiles the three files against an existing Mathlib build, prints the first terms computed from the Lean
definitions (they are the brief's terms for n = 1..4), and runs six controls (one coefficient changed in each corner and site
statement: Lean rejects each).

## 9. Checks (exact, n = 1..14)

scripts/proof_checks.py builds the three bodies from the brief's coordinates and compares, as sets, with every set named above:
Lemma 1 for single solids; for each body W, X (the region stated), H (= the edges with an end in W), the layer and slice counts,
I(W), Λ \ H (the listed sides), and all the counts; that corners = |X| + |H| and sites = |X| + |H ∪ Λ|; the map φ of Section 7,
piece by piece (corner sets equal); the count in #126's "3X" frame; and the fixed-point counts of Section 6. Result: FINAL ok.
scripts/recount_indep.py (the independent recount, written earlier from the brief's definitions) agrees with all nine formulas.
