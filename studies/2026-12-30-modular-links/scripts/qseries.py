"""Exact integer power series helpers (q-expansions truncated at N terms).

Every series is a list of Python ints or Fractions of length N: s[k] is the
coefficient of q^k. No floating point anywhere.
"""
from fractions import Fraction
from math import comb


def mul(a, b, N):
    c = [0] * N
    for i, x in enumerate(a[:N]):
        if x:
            for j in range(0, N - i):
                y = b[j]
                if y:
                    c[i + j] += x * y
    return c


def inv(a, N):
    assert a[0] in (1, -1, Fraction(1), Fraction(-1)) or a[0] != 0
    b = [0] * N
    a0 = Fraction(a[0])
    b[0] = 1 / a0
    for k in range(1, N):
        s = sum(a[i] * b[k - i] for i in range(1, k + 1) if a[i])
        b[k] = -s / a0
    return [int(x) if isinstance(x, Fraction) and x.denominator == 1 else x for x in b]


def power(a, e, N):
    """a^e for integer e (a[0] = 1 assumed when e < 0)."""
    if e < 0:
        return power(inv(a, N), -e, N)
    r = [1] + [0] * (N - 1)
    base = a[:]
    while e:
        if e & 1:
            r = mul(r, base, N)
        base = mul(base, base, N)
        e >>= 1
    return r


def euler_product(k, N):
    """prod_{n>=1} (1 - q^{k n}) to N terms (Euler pentagonal theorem)."""
    s = [0] * N
    m = 0
    while True:
        done = True
        for mm in ([m] if m == 0 else [m, -m]):
            e = k * mm * (3 * mm - 1) // 2
            if e < N:
                s[e] += (-1) ** (mm % 2)
                done = False
        if done and m > 0:
            break
        m += 1
    return s


def eta_quotient(exps, N):
    """prod_k eta(k tau)^{a_k} WITHOUT the q^{sum k a_k / 24} prefactor.
    Returns (series, order24) where order24 = sum k a_k (q-order is order24/24)."""
    r = [1] + [0] * (N - 1)
    o = 0
    for k, a in exps.items():
        if a:
            r = mul(r, power(euler_product(k, N), a, N), N)
            o += k * a
    return r, o


def compose(f, t, N):
    """f(t) where f = sum f_n x^n and t = q*(...) has t[0] = 0."""
    assert t[0] == 0
    r = [0] * N
    tp = [1] + [0] * (N - 1)
    for n in range(N):
        if f[n]:
            for k in range(N):
                r[k] += f[n] * tp[k]
        tp = mul(tp, t, N)
    return r


def domb(n):
    return sum(comb(n, k) ** 2 * comb(2 * k, k) * comb(2 * n - 2 * k, n - k) for k in range(n + 1))
