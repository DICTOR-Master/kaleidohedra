"""Part 1: exact checks of the modular parametrisation of the closed walks (Domb numbers,
A002895) and of the algebraic transform giving the closed non-backtracking loops (A400949).

All arithmetic is in integers and Fractions.

(A) Level-6 parametrisation (Chan-Chan-Liu 2004; table form: Cooper 2023, Table 2, row 6(B)):
      w(q) = eta(2t)^6 eta(6t)^6 / (eta(t)^6 eta(3t)^6),
      y(q) = eta(t)^4 eta(3t)^4 / (eta(2t)^2 eta(6t)^2),
      sum_n (-1)^n D_n w^n = y.
    Check 1: the q-expansion of the left side equals that of y to q^N.
    Check 2: series reversion: from w and y alone, recover D_0..D_{N-1} and compare
             with the binomial sum D_n = sum_k C(n,k)^2 C(2k,k) C(2n-2k,n-k).
    Check 3: differentiation formula (q dw/dq)^2 = y^2 w^2 (1+4w)(1+16w)
             (Cooper 2023, (3.4)-(3.5) with (alpha, gamma) = (10, -9)).
(B) Cooper's correspondence to the honeycomb walks A002893 (Table 1, row 6(B)):
      with x a formal variable, H(x) = sum_n H_n x^n, H_n = sum_j C(n,j)^2 C(2j,j),
      sum_n (-1)^n D_n (x/(1-10x+9x^2))^n = (1-10x+9x^2) H(x)^2.
(C) Loops: T(u) = sum_m t_m u^m, from Theorem 1 of #102 (Ihara-Bass series), against
      the closed form  T = 2v/(1-v) - 1 + (1-3v)/(1+3v) * G(v/(1+3v)^2),  v = u^2,
      G(s) = sum D_n s^n, and against the 15 published values (m = 6..34).
"""
import json, sys
from fractions import Fraction
from math import comb
from qseries import mul, inv, power, eta_quotient, compose, domb

N = int(sys.argv[1]) if len(sys.argv) > 1 else 40
out = {}

D = [domb(n) for n in range(N + 1)]
out["domb_first"] = D[:31]

# ---------- (A) ----------
w_body, ow = eta_quotient({1: -6, 2: 6, 3: -6, 6: 6}, N)
assert ow == 24
w = [0] + w_body[: N - 1]          # w = q * body
y, oy = eta_quotient({1: 4, 2: -2, 3: 4, 6: -2}, N)
assert oy == 0
lhs = compose([(-1) ** n * D[n] for n in range(N)], w, N)
out["check1_sum_(-1)^n D_n w^n == y, terms"] = N
out["check1_pass"] = (lhs == y)
out["w_q_expansion_first16"] = w[:16]
out["y_q_expansion_first16"] = y[:16]

# Check 2: reversion. Find s_n with sum s_n w^n = y by triangular solve.
s = []
acc = [0] * N
wp = [1] + [0] * (N - 1)
pows = []
for n in range(N):
    pows.append(wp)
    wp = mul(wp, w, N)
for n in range(N):
    # coefficient of q^n: y[n] = sum_{k<=n} s_k [q^n] w^k ; [q^n] w^n = 1
    c = y[n] - sum(s[k] * pows[k][n] for k in range(n))
    assert pows[n][n] == 1
    s.append(c)
recovered = [(-1) ** n * s[n] for n in range(N)]
out["check2_recovered_equals_binomial_sum"] = (recovered == D[:N])
out["check2_terms"] = N

# Check 3
qdw = [k * w[k] for k in range(N)]
left = mul(qdw, qdw, N)
A2 = [1, 20, 64] + [0] * (N - 3)   # (1+4w)(1+16w) as polynomial in w
A2w = [0] * N
for k, c in enumerate(A2[:3]):
    if c:
        for i in range(N):
            A2w[i] += c * pows[k][i]
right = mul(mul(mul(y, y, N), mul(w, w, N), N), A2w, N)
out["check3_differentiation_formula_pass"] = (left == right)

# ---------- (B) ----------
H = [sum(comb(n, j) ** 2 * comb(2 * j, j) for j in range(n + 1)) for n in range(N)]
p = [1, -10, 9] + [0] * (N - 3)
xs = [0, 1] + [0] * (N - 2)
W = mul(xs, inv(p, N), N)
lhsB = compose([(-1) ** n * D[n] for n in range(N)], W, N)
rhsB = mul(p, mul(H, H, N), N)
out["checkB_cooper_correspondence_pass"] = (lhsB == rhsB)
out["honeycomb_A002893_first"] = H[:16]

# ---------- (C) ----------
M = 2 * N  # loop lengths up to M-1 (needs D_n for n < N)
# Theorem 1 of #102: sum t_m u^m / m = -log(1-u^2) + sum_j (1/j) sum_i C(j,i) W_i u^i (-3u^2)^(j-i)
Wc = [0] * M
for n in range(N):
    if 2 * n < M:
        Wc[2 * n] = D[n]
L = [Fraction(0)] * M
for m in range(2, M, 2):
    L[m] += Fraction(1, m // 2)          # -log(1-u^2)
for j in range(1, M):
    for i in range(0, j + 1):
        deg = i + 2 * (j - i)
        if deg < M and Wc[i]:
            L[deg] += Fraction(comb(j, i) * Wc[i] * (-3) ** (j - i), j)
t_bass = [L[m] * m for m in range(M)]
assert all(x.denominator == 1 for x in t_bass)
t_bass = [int(x) for x in t_bass]

# closed form in v = u^2, series in v to N terms
NV = N
v = [0, 1] + [0] * (NV - 2)
onep3v = [1, 3] + [0] * (NV - 2)
s_arg = mul(v, power(onep3v, -2, NV), NV)
Gs = compose(D[:NV], s_arg, NV)
fac = mul([1, -3] + [0] * (NV - 2), inv(onep3v, NV), NV)
Tv = mul(fac, Gs, NV)
Tv[0] -= 1
geo = [0] + [2] * (NV - 1)                # 2v/(1-v)
Tv = [Tv[k] + geo[k] for k in range(NV)]
t_closed = [0] * M
for k in range(NV):
    if 2 * k < M:
        t_closed[2 * k] = Tv[k]
out["checkC_closed_form_equals_IharaBass_series_pass"] = (t_closed == t_bass)
out["checkC_lengths_checked"] = M - 1
published = [24, 48, 480, 3432, 25704, 194256, 1509072, 11820000, 93722376, 750276792,
             6056400480, 49241424120, 402912569544, 3315331754256, 27416593190640]
out["checkC_published_m6_to_34_pass"] = (t_closed[6:35:2] == published)
out["loops_t_m_even_m_0_to_60"] = {m: t_closed[m] for m in range(0, min(M, 61), 2)}
print(json.dumps(out, indent=1))
