"""Part 2(a): theta series of the piece centroids of the truncated-octahedron tiling by
half-cubes (ladder draft, Proposition 1), exact integers and Fractions.

1. Centroid of Q = [0,1]^3 cap {x+y+z <= 3/2}: by symmetry (c,c,c); 3c = E[S | S <= 3/2],
   S = x+y+z, from the exact Irwin-Hall density f(s) = s^2/2 on [0,1],
   (-2s^2+6s-3)/2 on [1,2]. Expect c = 35/96.
2. Pieces: p + s.Q, p in B = 2Z^3 u (2Z^3+(1,1,1)), s in {+-1}^3 (Proposition 1(c)).
   Centroids p + c s. Scaled by 96: X = 96 p + 35 s (c = 35/96). Theta series about the
   origin (a point of B, the kept corner of eight pieces):
       Theta(q) = sum over pieces q^{|X|^2} = 8 (A(q)^3 + B(q)^3),
       A = sum_{x = 35 mod 192} q^{x^2},  B = sum_{x = 61 mod 192} q^{x^2}.
   Check: direct enumeration of all pieces in a box against the product formula, for all
   norms up to a bound; list the first 40 norms with their counts.
3. Control: the cell centres B: sum q^{|x|^2} = theta3(q^4)^3 + theta2(q^4)^3 (bcc), first
   40 norms, direct against product.
4. Also: does the centroid theta series match r_3 (sums of three squares) at any scale?
   (It cannot be a multiple of theta3^3: its support misses most norms; recorded.)
"""
import json, sys
from fractions import Fraction as F
from itertools import product

out = {}
# ---- 1. centroid ----
def integ(poly, a, b):   # poly: list of coefficients c_k s^k
    return sum(F(c, k + 1) * (b ** (k + 1) - a ** (k + 1)) for k, c in enumerate(poly))
f1 = [0, 0, F(1, 2)]
f2 = [F(-3, 2), 3, -1]
h = F(3, 2)
vol = integ(f1, 0, 1) + integ(f2, 1, h)
mom = integ([0] + f1, 0, 1) + integ([0] + f2, 1, h)
c = mom / vol / 3
out["Q_volume"] = str(vol)
out["Q_centroid_c"] = str(c)
assert vol == F(1, 2) and c == F(35, 96)

# ---- 2. centroid theta ----
NMAX = 2_000_000          # norms of X = 96 p + 35 s up to NMAX  (|centroid|^2 <= NMAX/9216 ~ 217)
R = int(NMAX ** 0.5) // 96 + 2
direct = {}
for p in product(range(-R, R + 1), repeat=3):
    par = [x % 2 for x in p]
    if not (par == [0, 0, 0] or par == [1, 1, 1]):
        continue
    for s in product((-1, 1), repeat=3):
        X = [96 * p[k] + 35 * s[k] for k in range(3)]
        n = sum(x * x for x in X)
        if n <= NMAX:
            direct[n] = direct.get(n, 0) + 1
def one_dim(res, mod, nmax):
    d = {}
    x = res - mod * (int(nmax ** 0.5) // mod + 2)
    while x * x <= nmax or x < 0:
        if x % mod == res % mod and x * x <= nmax:
            d[x * x] = d.get(x * x, 0) + 1
        x += mod
    return d
def mul(a, b, nmax):
    r = {}
    for i, x in a.items():
        for j, y in b.items():
            if i + j <= nmax:
                r[i + j] = r.get(i + j, 0) + x * y
    return r
A = one_dim(35, 192, NMAX); B = one_dim(61, 192, NMAX)
A3 = mul(mul(A, A, NMAX), A, NMAX); B3 = mul(mul(B, B, NMAX), B, NMAX)
prodf = {}
for d in (A3, B3):
    for k, v in d.items():
        prodf[k] = prodf.get(k, 0) + 8 * v
out["centroid_theta_product_formula_equals_direct"] = (prodf == direct)
out["centroid_norm_bound_scaled"] = NMAX
keys = sorted(direct)[:40]
out["centroid_first40"] = [{"N=|96x|^2": k, "|x|^2": str(F(k, 9216)), "count": direct[k]} for k in keys]
# ---- 3. control: bcc cell centres ----
NB = 400
dB = {}
RB = int(NB ** 0.5) + 2
for p in product(range(-RB, RB + 1), repeat=3):
    par = [x % 2 for x in p]
    if par in ([0, 0, 0], [1, 1, 1]):
        n = sum(x * x for x in p)
        if n <= NB:
            dB[n] = dB.get(n, 0) + 1
t3 = {}; t2 = {}
for m in range(-RB, RB + 1):
    if 4 * m * m <= NB: t3[4 * m * m] = t3.get(4 * m * m, 0) + 1
    if (2 * m + 1) ** 2 <= NB: t2[(2 * m + 1) ** 2] = t2.get((2 * m + 1) ** 2, 0) + 1
pb = {}
for d in (mul(mul(t3, t3, NB), t3, NB), mul(mul(t2, t2, NB), t2, NB)):
    for k, v in d.items():
        pb[k] = pb.get(k, 0) + v
out["bcc_theta_equals_theta3(q^4)^3+theta2(q^4)^3"] = (pb == dB)
out["bcc_first40"] = [[k, dB[k]] for k in sorted(dB)[:40]]
# ---- 4. support ----
out["centroid_norms_mod_9216_residues_seen"] = sorted(set(k % 9216 for k in direct))[:20]
out["centroid_distinct_norms_up_to_bound"] = len(direct)
out["FINAL"] = "ok" if out["centroid_theta_product_formula_equals_direct"] and out["bcc_theta_equals_theta3(q^4)^3+theta2(q^4)^3"] else "FAIL"
json.dump(out, open(sys.argv[1], "w"), indent=1)
print(out["Q_centroid_c"], out["centroid_theta_product_formula_equals_direct"], out["FINAL"])
for e in out["centroid_first40"][:12]: print(e)
