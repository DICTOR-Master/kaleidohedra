"""Proposes (exactly) the level-6 eta-quotient parametrisation of the Domb numbers.

Search: hauptmodul candidates t = +-prod eta(k tau)^{b_k}, k in {1,2,3,6}, weight 0
(sum b = 0), q-order 1 (sum k b_k = 24), exponents in [-12, 12]; for each, compute
F = sum_n D_n t^n and test whether F is itself an eta quotient on {1,2,3,6}
(decomposition 1 + ... = prod (1 - q^n)^{c_n}, c_n = sum_{k | n, k in K} a_k).
Exact integers throughout. Prefilter at 10 terms, confirm at 30.
"""
import itertools, json, sys
from qseries import eta_quotient, compose, domb, mul

K = (1, 2, 3, 6)


def euler_exponents(F, N):
    """c_n with F = prod_{n>=1} (1-q^n)^{c_n}, F[0] = 1, exact (log-derivative)."""
    # q F'/F = -sum_n n c_n q^n/(1-q^n) = -sum_m (sum_{n|m} n c_n) q^m
    from fractions import Fraction
    # compute G = q F'/F
    Fi = [Fraction(0)] * N
    Fi[0] = Fraction(1)
    for k in range(1, N):
        Fi[k] = -sum(F[i] * Fi[k - i] for i in range(1, k + 1))
    dF = [k * F[k] for k in range(N)]
    G = mul(dF, Fi, N)
    c = {}
    for m in range(1, N):
        s = -G[m] - sum(n * c[n] for n in range(1, m) if m % n == 0)
        c[m] = s / m
    return c


def as_eta_quotient(F, N):
    c = euler_exponents(F, N)
    if any(v.denominator != 1 for v in c.values()):
        return None
    a = {}
    for k in K:
        a[k] = int(c[k]) - sum(a[j] for j in K if j < k and k % j == 0)
    for n in range(1, N):
        if int(c[n]) != sum(a[k] for k in K if n % k == 0):
            return None
    return a


def main():
    D = [domb(n) for n in range(40)]
    found = []
    R = range(-12, 13)
    for b1, b2, b3 in itertools.product(R, R, R):
        b6 = -(b1 + b2 + b3)
        if b1 + 2 * b2 + 3 * b3 + 6 * b6 != 24 or abs(b6) > 12:
            continue
        for sign in (1, -1):
            N = 10
            t, o = eta_quotient({1: b1, 2: b2, 3: b3, 6: b6}, N - 1)
            t = [0] + [sign * x for x in t]
            F = compose(D, t, N)
            a = as_eta_quotient(F, N)
            if a is None:
                continue
            N = 30
            t, o = eta_quotient({1: b1, 2: b2, 3: b3, 6: b6}, N - 1)
            t = [0] + [sign * x for x in t]
            F = compose(D, t, N)
            a = as_eta_quotient(F, N)
            if a is None:
                continue
            found.append({"t_sign": sign, "t_exps": {1: b1, 2: b2, 3: b3, 6: b6}, "z_exps": a})
            print(found[-1], flush=True)
    json.dump(found, open(sys.argv[1], "w"), indent=1)


if __name__ == "__main__":
    main()
