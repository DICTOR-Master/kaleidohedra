"""Golden maps A, B of the dodecahedron build (paper Table 1) as divisor-pair sums.

A(n), B(n) = number of primitive source triples t = (a,b,c), a,b,c > 0, b > c, with t and its partner
t' = Mt / content(Mt) both present at whole shell n (Proposition 2).  Exact integer arithmetic only.

Functions:
  brute_AB(nmax)  : direct enumeration of all t (reference, small nmax)
  Z(n)            : dict (map, l, l') -> count of t with level s | l(n) and s' | l'(n) (exact, divisor pairs)
"""
from math import gcd
from functools import lru_cache

# the five presence forms l(n) = lam*n + mu ; forms 3, 4 (2n+1, 2n+3) need exactly one odd entry
FORMS = [(1, 0), (1, 1), (1, 2), (2, 1), (2, 3)]
ODD_FORM = [False, False, False, True, True]
MAPS = {
    'A': ((3, 0, 10), (0, 3, -3), (0, 3, -2)),
    'B': ((4, 0, 10), (1, 3, -2), (0, 3, -3)),
}

def apply(M, t):
    return tuple(sum(M[i][j] * t[j] for j in range(3)) for i in range(3))

def colsum(M):
    return tuple(sum(M[i][j] for i in range(3)) for j in range(3))

def one_odd(t):
    return sum(x & 1 for x in t) == 1

def in_window(t):
    a, b, c = t
    return a > 0 and b > 0 and c > 0 and b > c

def present(t, n):
    """Proposition 2 for a primitive triple t with all entries positive (both t and t' here)."""
    s = sum(t)
    if n % s == 0 or (n + 1) % s == 0 or (n + 2) % s == 0:
        return True
    if one_odd(t) and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0):
        return True
    return False

def partner(M, t):
    u = apply(M, t)
    g = gcd(gcd(u[0], u[1]), u[2])
    return tuple(x // g for x in u), g

def brute_AB(nmax):
    """A(n), B(n) for 1 <= n <= nmax by enumerating every t of level <= 2 nmax + 3."""
    out = {k: [0] * (nmax + 1) for k in MAPS}
    smax = 2 * nmax + 3
    for s in range(4, smax + 1):
        for c in range(1, s):
            for b in range(c + 1, s - c):
                a = s - b - c
                if a <= 0:
                    continue
                t = (a, b, c)
                if gcd(gcd(a, b), c) != 1:
                    continue
                for k, M in MAPS.items():
                    tp, g = partner(M, t)
                    assert 18 % g == 0 and all(x > 0 for x in tp)
                    for n in range(1, nmax + 1):
                        if present(t, n) and present(tp, n):
                            out[k][n] += 1
    return out

# ---------- divisor-pair counting ----------
class MapData:
    def __init__(self, name):
        M = MAPS[name]
        self.name, self.M = name, M
        self.m = colsum(M)
        m = self.m
        # tau = (1,1,1) x m, primitive
        tau = (m[2] - m[1], m[0] - m[2], m[1] - m[0])
        gt = gcd(gcd(abs(tau[0]), abs(tau[1])), abs(tau[2]))
        self.tau = tuple(x // gt for x in tau)
        # u1: sigma=1, m.u=0 ; u2: sigma=0, m.u=1  (small search)
        rng = range(-12, 13)
        cand = [(x, y, z) for x in rng for y in rng for z in rng]
        self.u1 = min((u for u in cand if sum(u) == 1 and dot(m, u) == 0), key=lambda u: sum(map(abs, u)))
        self.u2 = min((u for u in cand if sum(u) == 0 and dot(m, u) == 1), key=lambda u: sum(map(abs, u)))
        self.mmin, self.mmax = 3 if name == 'A' else 5, 6   # range of m.t / sigma(t) on the window (open)

def dot(x, y):
    return x[0] * y[0] + x[1] * y[1] + x[2] * y[2]

MD = {k: MapData(k) for k in MAPS}

def admissible_r(md, r, g, ft, ftp):
    """r: residue triple mod 36 of t. Local conditions at 2 and 3."""
    if all(x % 2 == 0 for x in r) or all(x % 3 == 0 for x in r):
        return False
    u = apply(md.M, r)
    u = tuple(x % 36 for x in u)
    if gcd(gcd(gcd(u[0], u[1]), u[2]), 36) != g:
        return False
    if ft and not one_odd(r):
        return False
    if ftp:
        tp2 = tuple(((x % (2 * g)) // g) % 2 for x in u)
        if sum(tp2) != 1:
            return False
    return True

@lru_cache(maxsize=None)
def kres(name, S36, G36, g, ft, ftp):
    """admissible residues of k mod 36 on the line t = S u1 + G' u2 + k tau."""
    md = MD[name]
    t0 = tuple((S36 * md.u1[i] + G36 * md.u2[i]) % 36 for i in range(3))
    res = []
    for k in range(36):
        r = tuple((t0[i] + k * md.tau[i]) % 36 for i in range(3))
        if admissible_r(md, r, g, ft, ftp):
            res.append(k)
    return tuple(res)

def kinterval(md, S, G):
    """open window a,b,c>0, b>c along t = S u1 + G u2 + k tau: integer k in [lo, hi] (or None)."""
    t0 = tuple(S * md.u1[i] + G * md.u2[i] for i in range(3))
    tau = md.tau
    ineq = [(t0[0], tau[0]), (t0[1], tau[1]), (t0[2], tau[2]), (t0[1] - t0[2], tau[1] - tau[2])]
    lo, hi = -10**30, 10**30
    for al, be in ineq:          # al + be k > 0
        if be == 0:
            if al <= 0:
                return None
        elif be > 0:             # k > -al/be
            lo = max(lo, (-al) // be + 1)
        else:                    # k < al/(-be)
            hi = min(hi, -((-al) // (-be)) - 1 if al % (-be) == 0 else al // (-be))
    if lo > hi:
        return None
    return lo, hi

def count_res(lo, hi, res, mod, mult=1):
    """# k in [lo,hi] with k = mult*j, j mod mod in res' (res for k); mult coprime to mod."""
    if mult == 1:
        tot = 0
        for r in res:
            tot += (hi - r) // mod - (lo - 1 - r) // mod
        return tot
    # k = mult*j, need j in [ceil(lo/mult), floor(hi/mult)], mult*j mod 36 in res
    jlo, jhi = -((-lo) // mult), hi // mult
    if jlo > jhi:
        return 0
    inv = pow(mult, -1, mod)
    tot = 0
    for r in res:
        rj = (r * inv) % mod
        tot += (jhi - rj) // mod - (jlo - 1 - rj) // mod
    return tot

def sqfree_divs_coprime6(x):
    ps, y, p = [], x, 5
    while y % 2 == 0: y //= 2
    while y % 3 == 0: y //= 3
    while p * p <= y:
        if y % p == 0:
            ps.append(p)
            while y % p == 0: y //= p
        p += 2
    if y > 1: ps.append(y)
    out = [(1, 1)]
    for p in ps:
        out += [(d * p, -mu) for d, mu in out]
    return out

def divisors(x):
    ds, i = [], 1
    while i * i <= x:
        if x % i == 0:
            ds.append(i)
            if i * i != x: ds.append(x // i)
        i += 1
    return sorted(ds)

def N_pair(name, S, Sp, ft, ftp):
    """# primitive t in the window, level S, partner level Sp, with the parity flags."""
    md = MD[name]
    tot = 0
    for g in (1, 2, 3, 6, 9, 18):
        G = g * Sp
        if not (md.mmin * S < G < md.mmax * S):
            continue
        iv = kinterval(md, S, G)
        if iv is None:
            continue
        res = kres(name, S % 36, G % 36, g, ft, ftp)
        if not res:
            continue
        for d, mu in sqfree_divs_coprime6(gcd(S, Sp)):
            tot += mu * count_res(iv[0], iv[1], res, 36, d)
    return tot

def Z(n, divcache=None):
    vals = [lam * n + mu for lam, mu in FORMS]
    divs = [divisors(v) for v in vals]
    out = {}
    for name in MAPS:
        md = MD[name]
        for i in range(5):
            for j in range(5):
                tot = 0
                for S in divs[i]:
                    if S < 4: continue
                    for Sp in divs[j]:
                        if Sp < 4 or 18 * Sp <= md.mmin * S or Sp >= md.mmax * S:
                            continue
                        tot += N_pair(name, S, Sp, ODD_FORM[i], ODD_FORM[j])
                out[(name, i, j)] = tot
    return out
