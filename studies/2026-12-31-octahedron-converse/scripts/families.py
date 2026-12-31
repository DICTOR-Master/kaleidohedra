"""Step 3 (exact): the two 1-parameter families of Kedlaya-Kolpakov-Poonen-Rubinstein (Theorem 1.8), for EVERY real x
in range (not only x in Q pi).  T angles (a12, a34, a13, a24, a14, a23):
  family 1 (Hill 1895):  (pi/2, pi/2, pi - 2x, pi/3, x, x),                  pi/6 < x < pi/2
  family 2:              (5pi/6 - x, pi/6 + x, 2pi/3 - x, 2pi/3 - x, x, x),   pi/6 < x <= pi/3
Each angle is p*pi + s*x with p rational, s integer; octahedron angle = pi - alpha.
(a) Gram determinant identically zero (sympy, symbolic x).
(b) EDGE test for all x at once: an identity sum k_f theta_f + m pi = 2pi - theta_e either holds for all x (pi-parts and
    x-parts agree) or fixes x = rational multiple of pi; every k with sum k_f * (min angle) <= 2 pi is enumerated.
(c) CORNER counts at each surviving x."""
import itertools, sys
from fractions import Fraction as F
from sympy import symbols, cos, pi, Matrix, simplify, trigsimp, expand_trig, Rational

X = symbols('x', real=True)
FAM = {
    1: ([(F(1, 2), 0), (F(1, 2), 0), (F(1), -2), (F(1, 3), 0), (F(0), 1), (F(0), 1)], (F(1, 6), F(1, 2)), False),
    2: ([(F(5, 6), -1), (F(1, 6), 1), (F(2, 3), -1), (F(2, 3), -1), (F(0), 1), (F(0), 1)], (F(1, 6), F(1, 3)), True),
}

def gram(al):
    c = [cos(p * pi + s * X) for p, s in al]
    a12, a34, a13, a24, a14, a23 = c
    G = Matrix([[1, -a12, -a13, -a14], [-a12, 1, -a23, -a24], [-a13, -a23, 1, -a34], [-a14, -a24, -a34, 1]])
    return simplify(expand_trig(G.det()))

def val(t, x):   # angle in units of pi at x (x in units of pi)
    return t[0] + t[1] * x

def edge_solutions(th, lo, hi, hi_closed):
    """for each distinct angle function e: set of x in (lo, hi] (units of pi) where the edge test holds; 'ALL' if for all"""
    distinct = sorted(set(th))
    # min of every angle over the closed range
    mins = [min(val(t, lo), val(t, hi)) for t in distinct]
    assert all(m > 0 for m in mins)
    gens = distinct + [(F(1), 0)]
    gmin = mins + [F(1)]
    res = {}
    for e in distinct:
        tgt = (2 - e[0], -e[1])
        tmax = max(val(tgt, lo), val(tgt, hi))
        sols = set(); allx = False
        def rec(i, P, S, used):
            nonlocal allx
            if i == len(gens):
                dp, ds = tgt[0] - P, tgt[1] - S
                if ds == 0:
                    if dp == 0: allx = True
                    return
                # P + S x = tgt_p + tgt_s x  ->  (S - tgt_s) x = tgt_p - P  ->  x = dp / (-ds)
                x = dp / (-ds)
                if lo < x and (x < hi or (hi_closed and x == hi)): sols.add(x)
                return
            k = 0
            while used + k * gmin[i] <= tmax:
                rec(i + 1, P + k * gens[i][0], S + k * gens[i][1], used + k * gmin[i])
                k += 1
        rec(0, F(0), 0, F(0))
        res[e] = 'ALL' if allx else sols
    return res

def corner_counts(al, x):
    """exact corner count test at x (units of pi); returns list of failing corner pairs"""
    th = [1 - val(t, x) for t in al]
    den = 1
    for v in th + [x]: den = den * F(v).denominator // __import__('math').gcd(den, F(v).denominator)
    N = den
    thi = [int(v * N) for v in th]
    pairs = [(0, 1), (2, 3), (4, 5)]
    Om = [sum(thi[i] for i in range(6) if i not in P) - 2 * N for P in pairs]
    gens = set(Om) | {2 * t for t in thi} | {2 * N}
    ok = [False] * (4 * N + 1); ok[0] = True
    for s in range(4 * N + 1):
        if ok[s]:
            for g in gens:
                if g > 0 and s + g <= 4 * N: ok[s + g] = True
    return [k for k, o in enumerate(Om) if o <= 0 or not ok[4 * N - o]], [F(o, N) for o in Om], [F(t, N) for t in thi]

if __name__ == '__main__':
    for fam, (al, (lo, hi), closed) in FAM.items():
        print('=== family', fam, ' Gram determinant (symbolic x):', gram(al))
        th = [(1 - p, -s) for p, s in al]
        R = edge_solutions(th, lo, hi, closed)
        common = None
        for e, s in R.items():
            print('   oct angle %s pi %+d x : edge test holds for %s' % (e[0], e[1], 'ALL x' if s == 'ALL' else sorted(s)))
            if s == 'ALL': continue
            common = set(s) if common is None else common & s
        if all(s == 'ALL' for s in R.values()):
            print('   -> every edge test holds identically in x'); continue
        print('   x (units of pi) passing every edge test:', sorted(common))
        for x in sorted(common):
            cf, Om, thv = corner_counts(al, x)
            print('     x =', x, 'pi | oct angles (deg)', [str(t * 180) for t in thv], '| corner solid angles (deg)', [str(o * 180) for o in Om],
                  '| corner count', 'FAILS at pairs %s' % cf if cf else 'passes')
