"""Quadratic extensions of the fields of nf.py, for the caps and the tiling tests (29 Dec 2026).

Purpose: a regular triangle or tetrahedron in a symmetric position of a solid P usually has corners outside the field
of P (a factor sqrt2, sqrt3 or sqrt6 between two perpendicular directions), and the equal-edged stretches of the cube
need sqrt2 or sqrt3.  extend(F, k) builds E = F(sqrt k) as a simple field Q(h), h = g + c*sqrt k, with its minimal
polynomial found by exact linear algebra and checked irreducible by nf.Field (sympy), and returns the exact embedding
F -> E and the element sqrt k of E.  Everything stays in the exact arithmetic of nf.py.

split_sqrt(F, r): for r > 0 in F find a squarefree integer k (first of 1, 2, 3, 5, 6, ...) and y in F with r = k y^2.
The candidate y is proposed numerically (PSLQ at 90 digits) and accepted only after the exact check k y^2 == r.
"""
from fractions import Fraction as Fr
import math
import mpmath as mp
from nf import Field, El

_CACHE = {}


def _solve(M, rhs):
    """exact solve of the square system M x = rhs (lists of Fractions); raises StopIteration if singular."""
    n = len(M)
    A = [row[:] + [r] for row, r in zip(M, rhs)]
    for col in range(n):
        piv = next(r for r in range(col, n) if A[r][col] != 0)
        A[col], A[piv] = A[piv], A[col]
        pv = A[col][col]
        A[col] = [x / pv for x in A[col]]
        for r in range(n):
            if r != col and A[r][col] != 0:
                f = A[r][col]
                A[r] = [x - f * y for x, y in zip(A[r], A[col])]
    return [A[i][n] for i in range(n)]


class Ext:
    """E = F(sqrt k).  emb(x): F -> E exact;  sq = sqrt k in E;  base = F."""

    def __init__(self, F, k):
        self.base, self.k = F, k
        d = F.d
        if k == 1:
            self.E, self.sq = F, F.one
            self.emb = lambda x: x
            return
        if d == 1:
            E = Field(f'Q(sqrt{k})', [-k, 0, 1], mp.sqrt(k))
            self.E, self.sq = E, E.g
            self.emb = lambda x: E.c(x.c[0])
            return
        # elements of F(sqrt k) as pairs (a, b) = a + b sqrt k; primitive element h = g + c sqrt k
        def mul(x, y):
            return (x[0] * y[0] + x[1] * y[1] * k, x[0] * y[1] + x[1] * y[0])
        vec = lambda x: list(x[0].c) + list(x[1].c)
        for c in (1, 2, 3, -1):
            h = (F.g, F.c(c))
            pows = [(F.one, F.zero)]
            for _ in range(2 * d):
                pows.append(mul(pows[-1], h))
            M = [[vec(pows[j])[i] for j in range(2 * d)] for i in range(2 * d)]
            try:
                top = _solve(M, vec(pows[2 * d]))
                gG = _solve(M, vec((F.g, F.zero)))
                gS = _solve(M, vec((F.zero, F.one)))
            except StopIteration:
                continue
            minpoly = [-x for x in top] + [Fr(1)]
            E = Field(f'{F.name}(sqrt{k})', minpoly, F.root + c * mp.sqrt(k))  # asserts irreducible
            G = E.from_poly(gG)
            S = E.from_poly(gS)
            # exact checks of the embedding: G is a root of F's minimal polynomial, S^2 = k, and both sit at the right real numbers
            acc = E.zero
            for co in reversed(F.m):
                acc = acc * G + E.c(co)
            assert acc.is_zero() and (S * S - k).is_zero()
            assert abs(G.val() - F.root) < mp.mpf(10) ** -70 and abs(S.val() - mp.sqrt(k)) < mp.mpf(10) ** -70
            self.E, self.sq, self.G = E, S, G

            def emb(x, G=G, E=E):
                acc = E.zero
                for co in reversed(x.c):
                    acc = acc * G + E.c(co)
                return acc
            self.emb = emb
            return
        raise AssertionError('no primitive element found')


def extend(F, k):
    key = (F.name, k)
    if key not in _CACHE:
        _CACHE[key] = Ext(F, k)
    return _CACHE[key]


def sqrt_in(F, r):
    """y in F with y^2 = r (y > 0), or None.  r in F, r > 0.  Proposal numeric, acceptance exact."""
    if r.is_zero():
        return F.zero
    assert r.sign() > 0
    if F.d == 1:
        q = r.c[0]
        a, b = math.isqrt(q.numerator), math.isqrt(q.denominator)
        return F.c(Fr(a, b)) if a * a == q.numerator and b * b == q.denominator else None
    v = mp.sqrt(r.val())
    rel = mp.pslq([v] + list(F.pw), maxcoeff=10 ** 8, maxsteps=10 ** 5)
    if rel is None or rel[0] == 0:
        return None
    y = El(F, tuple(Fr(-c, rel[0]) for c in rel[1:]))
    if (y * y - r).is_zero():
        return y if y.sign() > 0 else -y
    return None


def split_sqrt(F, r, ks=(1, 2, 3, 5, 6, 10, 15, 30)):
    """(k, y) with r = k y^2, y in F, y > 0; k the first of ks that works.  Raises if none."""
    for k in ks:
        y = sqrt_in(F, r / k)
        if y is not None:
            return k, y
    raise AssertionError(('no square root of the form y sqrt(k)', r))
