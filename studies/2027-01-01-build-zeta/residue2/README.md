# Residue of Z_D at s = 2: the mean of the coincidence term X (1 January 2027)

DICTO's question: the residue at s = 2 of Z_D(s) = Σ a(n) n^{−s} (dodecahedron build), i.e. the constant c with
Σ_{n≤N} X(n) = (c/2) N² + o(N²) in a = F − X. Labels: **proved (how)**, **observed**, **open**.
References: dodecahedron-angles paper (Proposition 2, Table 1, Theorem 4(e), Lemmas 7, 8); `../README.md` (Z_F, 12L).

## Result
    c = 24 K + 9/2 − 27/(4π²),      K = K_A + K_B = 0.394563419 (± 1e-8),      c = 13.2856041 (± 2e-7)
    Res_{s=2} Z_D = 258 + 420/π² − c = 507/2 + 1707/(4π²) − 24 K = 287.269293 (± 2e-7)

- K_A = 0.27979531, K_B = 0.11476811 (means of A(n)/n, B(n)/n are 2K_A, 2K_B).
- **Proved (by hand, the method of Lemmas 7 and 8; not in Lean):** Σ_{n≤N} (A + B)(n) = K N² + O(N^{3/2} log² N), with K the
  explicit series below (every term rational). With Theorem 4(e) (Σ|R_X| = O(N^{11/6+ε})) and the 12L part (README, proved):
  Σ_{n≤N} X(n) = (c/2) N² + O(N^{11/6+ε}). By partial summation Z_X(s) − c s/(2(s − 2)) is holomorphic on Re s > 11/6, so
  **Z_D is meromorphic on Re s > 11/6, with a simple pole at s = 2 of residue 258 + 420/π² − c** (any poles of Z_F at 1 + ρ with
  Re ρ > 5/6 would also be there; none under RH).
- **Computed (observed digits):** the value of K: partial sums of the series to e ≤ 14400 (double precision, compensated), with
  two Richardson steps on the clean 1/E tail (ratio of successive differences 0.50003, 0.500004). The tail law is observed, not
  proved; a proved tail bound C/E was not derived. **Open:** a closed form of K (not identified).

## 1. Exact reduction (proved, by hand; checked)
Source t = (a, b, c) in the window W = {a, b, c > 0, b > c}, level s = σ(t) = a + b + c ≥ 4; partner t′ = Mt/g (g = content,
g | det M, det = 9 for A, 18 for B), level s′ = m·t/g, m the column sums ((3, 6, 5) for A, (5, 6, 5) for B), s′ ≥ 4. By
Proposition 2 (all entries positive) t is present at n iff s | ℓ(n) for ℓ ∈ {n, n+1, n+2}, or t has one odd entry and s | ℓ(n)
for ℓ ∈ {2n+1, 2n+3}; the five forms are pairwise coprime up to 2, 3, so for s ≥ 4 at most one form serves. Hence exactly
A(n) + B(n) = Σ_{M∈{A,B}} Σ_{ℓ,ℓ′} Z_{ℓℓ′}(n), Z counting t with s | ℓ(n), s′ | ℓ′(n) (with the parity flags).
`golden.py` computes Z by divisor pairs (S, S′), the line σ = S, m·t = gS′ with the classes of t mod 36 (primitivity at 2, 3,
the {2,3}-part of the content, parities) and Möbius over d | gcd(S, S′) prime to 6. Check: equal to direct enumeration for
n ≤ 40 and to the table's A, B for all n ≤ 320 (`results/check_small.log`, 0 mismatches).

## 2. The main term (proved, by hand)
Write ℓ(n) = λn + μ, e = ℓ(n)/s, e′ = ℓ′(n)/s′. (n, t) ↔ (e, e′, t) with w·t = g d, where w = gλ′e(1,1,1) − λe′m,
d = λ′μ − λμ′, and eσ(t) ≡ μ (mod λ), eσ(t) ≤ λN. For fixed (e, e′) and class r of t mod 36 the t form an affine plane lattice
(solvable iff G = gcd(w) divides gd and w/G·r ≡ gd/G mod 36) of covolume 36²|w|/G, inside the triangle W ∩ {w·x = 0, σ ≤ λN/e}.
- ℓ ≠ ℓ′: d ≠ 0, gcd(S, S′) | 6, so primitivity is a condition mod 6. Count = area/covolume + O(N/e + 1).
- ℓ = ℓ′: d = 0; primitive points of the plane lattice have density Π_{p≥5}(1 − p^{−2}) = 9/π² in each admissible class; the
  term of (he, he′) is 1/h² times that of (e, e′), so the sum over h gives ζ(2) (λ = 1) or (3/4)ζ(2) (λ = 2, h odd): factors
  3/2 and 9/8, rational.

    K = Σ_{M,ℓ,ℓ′} π_{ℓℓ′} Σ_{e,e′} Σ_{g|18} (λ/e)² · |(p×q)·w| / (2|w|²) · (G/36²) · #{r ∈ R_g : (w/G)·r ≡ gd/G (mod 36)} · [G | gd]

p, q the ends of the chord m·x = gλ′e/(λe′) of the triangle (1,0,0), (0,1,0), (0,½,½); R_g the admissible classes (R_g = R₄ × R₉,
checked); for λ = 2 only odd e; diagonal over coprime (e, e′) with π = 3/2 or 9/8, else π = 1 (`density.py`).
Errors (as Lemma 8): the plane counts for e ≤ √N give O(N^{3/2}); pairs with e > √N have s ≤ 3√N, at most
Σ_{s≤Y} s²(N/s² + 1) (off the diagonal) or N·Σ_{s≤Y} τ(s) + Y³ (diagonal, via Σ_t gcd(s, s′)) of them, Y = 3√N; the series tail
beyond √N is O(N^{3/2} log N). Total O(N^{3/2} log² N).
**Check of every one of the 50 constants:** direct exact sums to N = 400000 (`sums.py`) agree with each K(M, ℓ, ℓ′) to within
the expected O(N^{−1/2}) (`results/residue2.json`). Total Σ(A + B)/N² − K: −3.2e-3 (10⁴), −1.1e-3 (5·10⁴), −7.0e-4 (10⁵),
−4.4e-4 (2·10⁵), −2.8e-4 (4·10⁵): falls by about 0.63 per doubling (observed, ≈ N^{−2/3}, within the proved bound).

## 3. Check against the exact X to n = 320 (paper table)
| N | ΣX/N² | 12Σ(A+B)/N² (→ 12K = 4.7348) | 12ΣL/N² (→ 1.9080) | rest/N² | ΣX/N² − c/2 |
|---|---|---|---|---|---|
| 40 | 21.47 | 7.09 | 1.74 | 12.64 | 14.82 |
| 80 | 16.43 | 5.72 | 1.82 | 8.89 | 9.79 |
| 160 | 12.94 | 5.04 | 1.87 | 6.04 | 6.30 |
| 320 | 10.54 | 4.70 | 1.89 | 3.95 | 3.90 |

c/2 = 6.6428. The rest (Iq, κ, S, C, D, E, 12, w: o(N²) by Theorem 4(e)) grows like N^{1.60, 1.49, 1.44, 1.39} between doublings,
and the gap ΣX/N² − c/2 shrinks by 0.66, 0.64, 0.62 per doubling: consistent, but at n ≤ 320 the rest is still 37 % of ΣX
(observed). This explains the README's drifting ratios ΣX/Σn = 25.7, 21.0 (limit c = 13.29).

## Remains open
A closed form for K (20 + 30 rational double series; whether they reduce to ζ(3), π², logarithms or polylogarithms at
roots of unity was not tried); a proved tail bound for the series (the digits above rest on the observed 1/E law);
Z_D left of Re s = 11/6; the Lean version (none).

## Reproduce (compute host, each under two minutes on 24 cores)
    python3 -I check_small.py 40 <sonar>/results/input-table-0-320.json
    python3 -I density.py 1800,3600,7200,14400 results/K_14400.json
    python3 -I sums.py 400000 10000 T_400000.json          (3 MB, not kept)
    python3 -I analyze.py results/K_14400.json T_400000.json <sonar>/results/input-table-0-320.json results/residue2.json
