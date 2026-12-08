# Exact Dehn invariants over K = Q(sqrt5) (DICTO 8 Dec 2026; addition 3). With Claude (Anthropic).
# D(R) = sum over edges of length ⊗ dihedral angle, in R ⊗_Q (R/Qπ) (Dehn 1901; additive under dissection; zero for every polyhedron
# that tiles space, Debrunner 1980; zero for every DICTO heptahedron, #126 Proposition 4).
# Method (exact; the classical route of Conway, Radin and Sadun for angles with rational squared trigonometric functions, carried over
# from Q to K): an angle θ with cos²θ ∈ K gives z = e^{2iθ} in the quadratic extension L = K(√(−tan²θ)).
#  (1) θ ∈ Qπ iff z is a root of unity; for cos 2θ ∈ K this happens iff cos 2θ ∈ {±1, ±1/2, 0, (±1 ± √5)/4}.
#  (2) angles whose −tan²θ lie in different square classes of K are Q-independent mod π (Kummer: average a relation over the
#      characters of the multiquadratic extension that fix one square root; the other classes cancel).
#  (3) inside one class, relations n·θ_b + m·θ_j ∈ Zπ are found by PSLQ (mpmath) and then VERIFIED EXACTLY: z_b^n z_j^m = 1 in L.
#      A class whose angles are all tied to one base angle this way is one-dimensional. If PSLQ finds no relation, the class is flagged
#      (open: independence inside a class would need a valuation argument).
#  (4) lengths √q (q ∈ K) are grouped by square class of K; square roots of distinct classes are K-independent, so a length
#      coefficient Σ ρ_e √q_e vanishes iff its K-coefficient vanishes in every class.
import itertools, math
from fractions import Fraction as Fr
import mpmath as mp
from frust_lib import Q, PHI, dot, vsub, ZERO, fl, edges
mp.mp.dps = 110
SQ5 = mp.sqrt(5)
def mpf(q): return mp.mpf(q.a.numerator) / q.a.denominator + mp.mpf(q.b.numerator) / q.b.denominator * SQ5


def isqrt_frac(x):
    if x < 0: return None
    n, d = x.numerator, x.denominator
    a, b = math.isqrt(n), math.isqrt(d)
    return Fr(a, b) if a * a == n and b * b == d else None


def ksqrt(x):
    """exact square root in K of x = A + B√5 (the root positive in the real embedding), or None"""
    A, B = x.a, x.b
    if B == 0:
        r = isqrt_frac(A)
        if r is not None: return Q(r, 0)
        r = isqrt_frac(A / 5)
        return Q(0, r) if r is not None else None
    nrm = isqrt_frac(A * A - 5 * B * B)
    if nrm is None: return None
    for s in (1, -1):
        a2 = (A + s * nrm) / 2
        a = isqrt_frac(a2)
        if a is None or a == 0: continue
        b = B / (2 * a)
        for sg in (1, -1):
            r = Q(sg * a, sg * b)
            if r * r == x and r.f() > 0: return r
    return None


def edge_list(Hd, w=Fr(1)):
    """(weight, length², cos²θ, sign cosθ) for every edge of a convex polytope (interior dihedral angle θ in (0, π))"""
    out = []
    inc = [set() for _ in Hd['corners']]
    for j, f in enumerate(Hd['facets']):
        for i in f: inc[i].add(j)
    for a, b in edges(Hd):
        J = sorted(inc[a] & inc[b]); assert len(J) == 2, J
        n1, n2 = Hd['planes'][J[0]][0], Hd['planes'][J[1]][0]
        d12 = dot(n1, n2); c2 = d12 * d12 / (dot(n1, n1) * dot(n2, n2))
        e = vsub(Hd['corners'][a], Hd['corners'][b])
        out.append((w, dot(e, e), c2, -d12.sign()))
    return out


QPI_COS2 = None
def in_Qpi(c2):
    """θ ∈ Qπ for θ with cos²θ = c2 (K): iff cos 2θ = 2 c2 − 1 is one of the cosines of rational multiples of π lying in K"""
    global QPI_COS2
    if QPI_COS2 is None:
        QPI_COS2 = {Q(1), Q(-1), Q(Fr(1, 2)), Q(Fr(-1, 2)), Q(0), Q(Fr(-1, 4), Fr(1, 4)), Q(Fr(-1, 4), Fr(-1, 4)),
                    Q(Fr(1, 4), Fr(1, 4)), Q(Fr(1, 4), Fr(-1, 4))}
    return (c2 * 2 - 1) in QPI_COS2


def theta(c2, s):
    c = mp.sqrt(mpf(c2)) * s
    return mp.acos(c)


class Classes:
    def __init__(self):
        self.reps = []          # T0 per class
        self.base = []          # (c2, s) base angle per class
        self.ties = {}          # (c2, s) -> (class index, rational factor ρ with θ ≡ ρ θ_base mod Qπ)
        self.flags = []

    def L_elem(self, c2, s, k):
        """z = e^{2iθ} as (a, b) meaning a + b·s0 with s0² = −T0 (s0 = i√T0)"""
        T = (Q(1) - c2) / c2; T0 = self.reps[k]; r = ksqrt(T / T0); assert r is not None
        sg = 1 if s > 0 else -1                    # sign of tan θ = sign of cos θ for θ in (0, π)
        den = Q(1) + T
        return ((Q(1) - T) / den, r * 2 * sg / den), T0

    def mul(self, x, y, T0):
        return (x[0] * y[0] - T0 * x[1] * y[1], x[0] * y[1] + x[1] * y[0])

    def power(self, x, n, T0):
        if n < 0:
            nr = x[0] * x[0] + T0 * x[1] * x[1]; x = (x[0] / nr, -x[1] / nr); n = -n
        r = (Q(1), Q(0))
        for _ in range(n): r = self.mul(r, x, T0)
        return r

    def add(self, c2, s):
        key = (c2.key(), s)
        if key in self.ties: return self.ties[key]
        if in_Qpi(c2): self.ties[key] = None; return None
        T = (Q(1) - c2) / c2
        for k, T0 in enumerate(self.reps):
            if ksqrt(T / T0) is not None:
                bc2, bs = self.base[k]
                tb, tj = theta(bc2, bs), theta(c2, s)
                rel = mp.pslq([tb, tj, mp.pi], maxcoeff=10 ** 6, maxsteps=10 ** 6)
                if rel is None or rel[1] == 0:
                    self.flags.append((k, repr(c2), s)); self.ties[key] = ('flag', k); return self.ties[key]
                n, m, p = rel
                zb, _ = self.L_elem(bc2, bs, k); zj, _ = self.L_elem(c2, s, k)
                prod = self.mul(self.power(zb, n, T0), self.power(zj, m, T0), T0)
                assert prod == (Q(1), Q(0)), ('relation not exact', rel)
                self.ties[key] = (k, Fr(-n, m)); return self.ties[key]
        self.reps.append(T); self.base.append((c2, s)); self.ties[key] = (len(self.reps) - 1, Fr(1)); return self.ties[key]


class Lengths:
    def __init__(self): self.reps = []
    def split(self, q):
        for k, q0 in enumerate(self.reps):
            r = ksqrt(q / q0)
            if r is not None: return k, r
        self.reps.append(q); return len(self.reps) - 1, Q(1)


def dehn(elist, C, Lg):
    """D = Σ_class θ_class ⊗ (Σ_lengthclass K-coefficient · √q0). Returns {class: {lengthclass: K}} with zero entries removed."""
    D = {}
    for w, q, c2, s in elist:
        t = C.add(c2, s)
        if t is None: continue
        if t[0] == 'flag': D.setdefault(('flag', t[1]), {}); continue
        k, rho = t; lk, r = Lg.split(q)
        D.setdefault(k, {}); D[k][lk] = D[k].get(lk, ZERO) + r * Q(w * rho)
    return {k: {l: v for l, v in d.items() if v != ZERO} for k, d in D.items() if k == ('flag',) or any(v != ZERO for v in d.values())}


def describe(D, C, Lg):
    parts = []
    for k, d in sorted(D.items(), key=lambda kv: str(kv[0])):
        if isinstance(k, tuple):
            terms = ' + '.join(f'({v!r})·√({Lg.reps[l]!r})' for l, v in d.items())
            parts.append(f'v[Q(√−{k[1]}), p = {k[2]}, r = {k[3]}] ⊗ [{terms}]'); continue
        c2, s = C.base[k]; th = float(theta(c2, s)) * 180 / math.pi
        terms = ' + '.join(f'({v!r})·√({Lg.reps[l]!r})' for l, v in d.items())
        parts.append(f'θ{k} (cos²θ = {c2!r}, {th:.4f}°) ⊗ [{terms}]')
    return parts


# ---- the class of tan θ ∈ K (−tan²θ in the square class of −1): L = K(i) = Q(i, √5), biquadratic and CM ----
# z = e^{2iθ} = (1 + it)/(1 − it). With σ: √5 -> −√5 (i fixed), N1 = z σ(z) = u/ū ∈ Q(i), N2 = z/σ(z) = w/w̄ ∈ Q(√−5), where
# u = (1 + it)(1 + it̄) = 1 − N(t) + i Tr(t) and w = (1 + it)(1 − it̄) = 1 + N(t) + 2b√−5 (t = a + b√5). z² = N1·N2.
# z is a root of unity iff N1 and N2 are, iff every valuation of N1 and N2 vanishes (norm-one elements of an imaginary quadratic field
# with no valuations are units, hence roots of unity). So θ ↦ (valuations of N1 at the split primes of Q(i), of N2 at the split
# primes of Q(√−5)) is an injective Q-linear map of this angle class mod Qπ (tensored with Q) into a coordinate space.
import sympy


def _sqrt_mod_pk(D, p, k, r0):
    r = r0 % p; mod = p
    for _ in range(1, k):
        mod2 = mod * p
        # Newton step for r² + D = 0 mod p^(j+1)
        fr = (r * r + D) % mod2; inv = pow(2 * r, -1, mod2)
        r = (r - fr * inv) % mod2; mod = mod2
    return r % (p ** k)


def _vp(n, p):
    if n == 0: return 10 ** 9
    v = 0
    while n % p == 0: n //= p; v += 1
    return v


def val_vector(A, B, D):
    """x = A + B√−D (A, B rational, not both 0): valuations of x/x̄ at the split primes p of Q(√−D), keyed (D, p, r mod p)
    where 𝔭 = (p, √−D − r)."""
    den = A.denominator * B.denominator // math.gcd(A.denominator, B.denominator)
    a, b = int(A * den), int(B * den)
    g = math.gcd(a, b); a //= g; b //= g
    N = a * a + D * b * b; out = {}
    for p in sympy.factorint(N):
        if p == 2 or D % p == 0: continue
        if sympy.legendre_symbol((-D) % p, p) != 1: continue
        r0 = sympy.sqrt_mod((-D) % p, p)
        k = N.bit_length() + 4
        for rr in sorted({r0 % p, (-r0) % p}):
            r = _sqrt_mod_pk(D, p, k, rr)
            v1 = _vp((a + b * r) % (p ** k), p); v2 = _vp((a - b * r) % (p ** k), p)
            if v1 - v2: out[(D, p, rr)] = v1 - v2
    return out


def angle_vector(c2, s):
    """valuation vector of θ (cos²θ = c2, sign of cos = s) when tan θ ∈ K; None otherwise"""
    T = (Q(1) - c2) / c2; t = ksqrt(T)
    if t is None: return None
    t = t if s > 0 else -t
    a, b = t.a, t.b; Nt = a * a - 5 * b * b; Tr = 2 * a
    V = {}
    for k, v in val_vector(1 - Nt, Tr, 1).items(): V[k] = V.get(k, 0) + v
    for k, v in val_vector(1 + Nt, 2 * b, 5).items(): V[k] = V.get(k, 0) + v
    return V


def dehn_full(elist, C, Lg):
    """as dehn(), but the class tan θ ∈ K is handled by valuation vectors: key ('G', prime) -> {lengthclass: K}."""
    D = {}
    for w, q, c2, s in elist:
        if in_Qpi(c2): continue
        V = angle_vector(c2, s)
        lk, r = Lg.split(q)
        if V is not None:
            for P, v in V.items():
                key = ('G',) + P
                D.setdefault(key, {}); D[key][lk] = D[key].get(lk, ZERO) + r * Q(w * v)
            continue
        t = C.add(c2, s)
        if t is None: continue
        if t[0] == 'flag': raise RuntimeError('flagged angle outside the tan ∈ K class')
        k, rho = t
        D.setdefault(k, {}); D[k][lk] = D[k].get(lk, ZERO) + r * Q(w * rho)
    D = {k: {l: v for l, v in d.items() if v != ZERO} for k, d in D.items()}
    return {k: d for k, d in D.items() if d}
