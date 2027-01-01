# Theorem 4(a), second program, step 2: an independent exact decision of every window W(j, i) (written 1 January 2027).
# Input: only the forms exported by t4a_export_forms.py (Q_k = t^T G_k t, M = sum m_a t_a over K = Q(sqrt 5), side sign sj).
# W(j, i) = { t = (x, y, 1 - x - y) : x, y, 1 - x - y > 0 and Q_k(t) * sj * M(t) < 0 for k = 1, 2, 3 } (an open set).
#
# Method (differs from r15b.py in chart, projection, algebra library, root isolation and fibre step):
#  * Sheared chart: s = x + (3/7) y, u = y. Slices are the lines s = const, which are not the lines x = const of r15b.py.
#  * Curves: the three edges, Q_1, Q_2, Q_3 and N = M M* (rational), factored over Q by FLINT (fmpz_mpoly), not sympy.
#  * Critical s: roots of the leading coefficients in u, the discriminants in u, and the pairwise resultants in u of the
#    distinct irreducible factors (FLINT), plus every factor free of u. On an open s-interval free of them, the real roots in
#    u of every factor are continuous, simple and pairwise distinct, so the signs of all curves are constant on each band
#    between consecutive roots, and every non-empty open cell of the arrangement meets the slice at any s of the interval.
#  * Real roots of the critical factors in (0, 1): own Descartes bisection (exact rationals, fmpq_poly), one sample s per gap.
#  * Fibre at a sample s: every factor has degree <= 2 in u, so its roots are p + q sqrt(D) exactly (no root isolation);
#    they are sorted by exact integer square-root enclosures, refined until disjoint (they are distinct off the critical s).
#    One rational u per gap; the point is tested against the definition (exact Q_k; sign of M by the rule for a + b sqrt 5).
#  * A window is non-empty iff some band point passes; that point is printed as an exact witness and re-checked.
#  * Control per pair: 20 random rational points of the triangle; each sign vector (Q1, Q2, Q3, M) must be one met on a band.
# Usage: t4a_second_decision_exact.py forms.json FIRST LAST OUT.json
import sys, json, time, random, math
from fractions import Fraction as Fr
import flint
T0 = time.time(); forms_file, A, B, OUT = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
CTX = flint.fmpz_mpoly_ctx.get(('s', 'u'), 'lex'); S, U = CTX.gens(); LAM = Fr(3, 7)
# 7 t in the sheared chart: x = s - (3/7) u, y = u  ->  7x = 7s - 3u, 7y = 7u, 7(1 - x - y) = 7 - 7s - 4u (signs unchanged: forms homogeneous)
T7 = (7 * S - 3 * U, 7 * U, 7 - 7 * S - 4 * U)

def sgn(v): return (v > 0) - (v < 0)
def sgn_phi(a, b):   # sign of a + b phi, phi = (1 + sqrt 5)/2:  2(a + b phi) = (2a + b) + b sqrt 5
    p, q = 2 * a + b, b
    sp, sq = sgn(p), sgn(q)
    if sp == 0 or sq == 0 or sp == sq: return sp if sp != 0 else sq
    return sp if p * p > 5 * q * q else sq           # p*p == 5 q*q impossible for rational q != 0
def lcm_den(fr): return math.lcm(*[f.denominator for f in fr])

def curves(G, m):
    out = list(T7)
    for k in range(3):
        L = lcm_den([G[k][a][b] for a in range(3) for b in range(3)])
        out.append(sum(int(G[k][a][b] * L) * T7[a] * T7[b] for a in range(3) for b in range(3)))
    L = lcm_den([m[a][c] for a in range(3) for c in range(2)])
    P = sum(int(m[a][0] * L) * T7[a] for a in range(3)); Q = sum(int(m[a][1] * L) * T7[a] for a in range(3))
    out.append(P * P + P * Q - Q * Q)                # norm of M: M M* (up to a positive factor)
    return out

def ucoeffs(f):      # f in Z[s, u] -> {e: univariate fmpz_poly in s} with f = sum c_e(s) u^e
    d = {}
    for (es, eu), c in f.to_dict().items():
        d.setdefault(eu, {})[es] = int(c)
    return {e: flint.fmpz_poly([cs.get(k, 0) for k in range(max(cs) + 1)]) for e, cs in d.items()}
def spoly(f):        # polynomial in s only -> fmpz_poly
    c = ucoeffs(f); assert set(c) == {0}; return c[0]

def irreducible_factors(polys):
    fs = {}
    for p in polys:
        if p.is_zero(): raise ValueError('a curve vanishes identically')
        for f, e in p.factor()[1]:
            if f.is_constant(): continue
            if f.leading_coefficient() < 0: f = -f
            fs[str(f)] = f
    return [fs[k] for k in sorted(fs)]

# ---- real roots in (0, 1) of an irreducible integer polynomial: Descartes bisection, exact ----
def var_count(c):
    return sum(1 for a, b in zip(c, c[1:]) if (a > 0) != (b > 0))
def roots_in(p, lo, hi):            # p: fmpq_poly; disjoint isolating intervals (a, b) of its real roots in the open (lo, hi)
    n = p.degree(); X = flint.fmpq_poly([0, 1])
    if n == 1:
        c = p.coeffs(); r = Fr(-int(c[0].p) * int(c[1].q), int(c[0].q) * int(c[1].p)); return [(r, r)] if lo < r < hi else []
    out = []; stack = [(lo, hi)]
    while stack:
        a, b = stack.pop()
        q = p(flint.fmpq(a.numerator, a.denominator) + flint.fmpq((b - a).numerator, (b - a).denominator) * X)   # roots in (0, 1)
        r = flint.fmpq_poly(list(reversed(q.coeffs())) + [0] * (n + 1 - len(q.coeffs())))                # x^n q(1/x)
        v = var_count([1 if c > 0 else -1 for c in r(X + 1).coeffs() if c != 0])   # Descartes: positive roots of (1+x)^n q(1/(1+x))
        if v == 0: continue
        if v == 1: out.append((a, b)); continue
        mid = (a + b) / 2; assert p(flint.fmpq(mid.numerator, mid.denominator)) != 0   # irreducible of degree >= 2: no rational root
        stack += [(a, mid), (mid, b)]
    return out
def refine(p, a, b):                # halve an isolating interval of an irreducible p (degree >= 2)
    m = (a + b) / 2; f = lambda t: p(flint.fmpq(t.numerator, t.denominator))
    return (a, m) if sgn(f(a)) * sgn(f(m)) < 0 else (m, b)

def s_samples(crit):
    irr = {}
    for c in crit:
        if c == 0: raise ValueError('critical polynomial vanishes identically')
        if c.degree() <= 0: continue
        for f, e in c.factor()[1]:
            if f.degree() > 0: irr[str(f)] = flint.fmpq_poly(f)
    iv = [[Fr(0), Fr(0), None], [Fr(1), Fr(1), None]]   # the ends s = 0 and s = 1 as sentinels: no interval may touch them
    for k, p in irr.items():
        for a, b in roots_in(p, Fr(0), Fr(1)): iv.append([a, b, p])
    while True:   # distinct irreducible factors have no common root: refine until all intervals are disjoint
        iv.sort(key=lambda z: (z[0], z[1])); bad = False
        for z, w in zip(iv, iv[1:]):
            if w[0] <= z[1]:
                bad = True
                for y in (z, w):
                    if y[0] != y[1]: y[0], y[1] = refine(y[2], y[0], y[1])
                if z[0] == z[1] and w[0] == w[1]: raise ValueError('equal rational roots from distinct factors')
        if not bad: break
    return [(z[1] + w[0]) / 2 for z, w in zip(iv, iv[1:])], len(irr), len(iv) - 2

def ev(v, s0):                      # fmpz_poly at a rational point, as a Fraction
    r = flint.fmpq_poly(v)(flint.fmpq(s0.numerator, s0.denominator)); return Fr(int(r.p), int(r.q))
# ---- fibre: exact roots p + q sqrt(D) of factors of degree <= 2 in u ----
def isqrt_fr(D, k):                 # rational lo <= sqrt(D) <= hi, width about 2^-k
    n, d = D.numerator, D.denominator; r = math.isqrt(n * d * 4 ** k); return Fr(r, d * 2 ** k), Fr(r + 1, d * 2 ** k)
def fibre_roots(facs, s0):
    rts = []
    for f in facs:
        cc = ucoeffs(f); deg = max(cc)
        co = [Fr(0)] * (deg + 1)
        for e, v in cc.items(): co[e] = ev(v, s0)
        if deg == 0: continue
        assert co[deg] != 0
        if deg == 1: rts.append((-co[0] / co[1], Fr(0), Fr(0))); continue
        assert deg == 2; a2, a1, a0 = co[2], co[1], co[0]; D = a1 * a1 - 4 * a2 * a0
        if D < 0: continue
        assert D != 0
        sq = math.isqrt(D.numerator * D.denominator)
        if sq * sq == D.numerator * D.denominator:
            r = Fr(sq, D.denominator); rts += [((-a1 + r) / (2 * a2), Fr(0), Fr(0)), ((-a1 - r) / (2 * a2), Fr(0), Fr(0))]
        else:
            rts += [(-a1 / (2 * a2), 1 / (2 * a2), D), (-a1 / (2 * a2), -1 / (2 * a2), D)]
    return rts
def enclose(r, k):
    p, q, D = r
    if q == 0: return (p, p)
    lo, hi = isqrt_fr(D, k); a, b = p + q * lo, p + q * hi; return (min(a, b), max(a, b))
def u_samples(rts):
    k = 8
    while True:
        e = sorted(enclose(r, k) for r in rts)
        if all(x[1] < y[0] for x, y in zip(e, e[1:])): break
        k *= 2
        if k > 4096: raise ValueError('fibre roots not separated')
    if not e: return [Fr(0)]
    ends = [e[0][0] - 1] + [x for z in e for x in z] + [e[-1][1] + 1]
    return [(ends[2 * k] + ends[2 * k + 1]) / 2 for k in range(len(ends) // 2)]

def signvec(G, m, sj, t):
    q = tuple(sgn(sum(G[k][a][b] * t[a] * t[b] for a in range(3) for b in range(3))) for k in range(3))
    mm = sgn_phi(sum(m[a][0] * t[a] for a in range(3)), sum(m[a][1] * t[a] for a in range(3)))
    return q + (mm,)
def in_window(sv, sj):
    sm = sj * sv[3]; return sm != 0 and all(x * sm < 0 for x in sv[:3])

def decide(rec):
    G = [[[Fr(rec['G'][k][a][b]) for b in range(3)] for a in range(3)] for k in range(3)]; m = [(Fr(x), Fr(y)) for x, y in rec['m']]; sj = rec['sj']
    facs = irreducible_factors(curves(G, m)); crit = []
    for f in facs:
        cc = ucoeffs(f); deg = max(cc)
        if deg == 0: crit.append(cc[0]); continue
        crit.append(cc[deg])
        if deg >= 2: crit.append(spoly(f.discriminant('u')))
    for a in range(len(facs)):
        for b in range(a + 1, len(facs)):
            if max(ucoeffs(facs[a])) >= 1 and max(ucoeffs(facs[b])) >= 1: crit.append(spoly(facs[a].resultant(facs[b], 'u')))
    ss, nirr, nroots = s_samples(crit); seen = set(); wit = None; bands = 0
    for s0 in ss:
        for u0 in u_samples(fibre_roots(facs, s0)):
            t = (s0 - LAM * u0, u0, 1 - s0 + LAM * u0 - u0)
            if min(t) <= 0: continue
            bands += 1; sv = signvec(G, m, sj, t); seen.add(sv)
            if wit is None and in_window(sv, sj): wit = t
    if wit is not None: assert in_window(signvec(G, m, sj, wit), sj)     # re-check the witness from the definition
    miss = 0; rnd = random.Random(rec['j'] * 100 + rec['i'])
    for _ in range(20):
        a, b, c = (rnd.randint(1, 10 ** 6) for _ in range(3)); t = (Fr(a, a + b + c), Fr(b, a + b + c), Fr(c, a + b + c)); sv = signvec(G, m, sj, t)
        if 0 not in sv and sv not in seen: miss += 1
        if in_window(sv, sj) and wit is None: miss += 1000          # a random point in a window declared empty
    return {'j': rec['j'], 'i': rec['i'], 'nonempty': wit is not None, 'witness': None if wit is None else [str(x) for x in wit],
            'factors': len(facs), 'crit_factors': nirr, 'crit_roots': nroots, 'slices': len(ss), 'bands': bands, 'control_miss': miss}

recs = json.load(open(forms_file))[A:B]; out = [decide(r) for r in recs]
json.dump(out, open(OUT, 'w'))
print('pairs %d..%d: non-empty %d, empty %d; bands %d; control misses %d; largest per pair (factors, critical roots, slices, bands) %s; time %.1f s' % (
    A, B, sum(o['nonempty'] for o in out), sum(not o['nonempty'] for o in out), sum(o['bands'] for o in out), sum(o['control_miss'] for o in out),
    tuple(max(o[k] for o in out) for k in ('factors', 'crit_roots', 'slices', 'bands')), time.time() - T0))
