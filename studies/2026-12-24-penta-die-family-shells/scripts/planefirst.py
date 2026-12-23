# The member's counterparts of the dodecahedron's plane family L: the least-level ray on each plane, and the first shell of its merge.
# 23 Dec 2026, DICTO's avenue 3; with Claude (Anthropic).
# PURPOSE: structure.py lists the pairs (middle cone j, axis cone k) whose form Q_jk is a product of two rational planes, one of which crosses
# the region U > 0, V > 0 (numerical screen). On such a plane every ray has the angle of an axis class of k. Here, for each such plane:
# the least level s of a primitive ray t >= 0 on it inside the region, the class (p : q) of that ray, and the first whole shell n at which
# both are present (then the family gives its first merge at shell n or later, see below). Level by level: on the plane, the rays of
# level s form one line of lattice points, t = t0(s) + k d, and the region is an interval of k; the interval ends are computed in double
# precision and every integer near an end is re-tested exactly (Q(sqrt5) signs). Each ray found is verified exactly.
# Usage: planefirst.py TAG SMAX
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
TAG = sys.argv[1]; SMAX = int(sys.argv[2])
sys.argv = [sys.argv[0], TAG, '0']
exec(open(os.path.join(HERE, 'shells.py')).read().split('# ---------- whole-shell triples')[0])
F = Fr
import sympy
S5f = 5 ** 0.5
def zvec(X): return (vdot(X, w), vdot(X, mv))
def kf(x): return x[0] + x[1] * S5f
ST = json.load(open(os.path.join(HERE, f'../results/structure_{TAG}.json')))['member_' + TAG]
pts, cones = PI, cones_p
t1, t2, t3 = sympy.symbols('t1 t2 t3'); TT = (t1, t2, t3)
def present_ray(t, n):
    s = sum(t)
    if n % s == 0 or (n + 1) % s == 0: return True
    if all(t) and (n + 2) % s == 0: return True
    odd = [x % 2 for x in t]
    return sum(odd) == 1 and any(x > 0 and x % 2 == 0 for x in t) and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0)
def first_shell(t, m):
    s = sum(t); lo = max(1, min(m - 1, (m - 3) // 2 if m % 2 else m - 1))
    cands = []
    for N0 in range(lo, lo + 3 * s + 3):   # the presence of t is periodic in n with period s: one period after the class is present
        if present_ray(t, N0) and (m <= N0 + 1 or (m % 2 == 1 and m <= 2 * N0 + 3)): return N0
    return None
out = []
for fam in ST['axis_class_family_list']:
    if fam['kind'] != 'planes': continue
    ids_j, ids_k = fam['j'], fam['k']
    ck = [c for c in ids_k if c not in (Aid, mAid)]
    (uC, vC), (uB, vB) = zvec(pts[ck[0]]), zvec(pts[ck[1]])
    Dk = qsub(qmul(uC, vB), qmul(vC, uB)); sD = qsign(Dk)
    zs = [zvec(pts[r]) for r in ids_j]
    N1 = [qsub(qmul(u, vB), qmul(v, uB)) for u, v in zs]; N2 = [qsub(qmul(uC, v), qmul(vC, u)) for u, v in zs]
    Q = sympy.sympify(fam['Q'])
    for f_, mult in sympy.factor_list(Q)[1]:
        c = [int(sympy.Poly(f_, *TT).coeff_monomial(x)) for x in TT]
        g = math.gcd(*c); c = [x // g for x in c]
        # rays of level s on the plane c.t = 0: t = t0 + k d with d = c x (1,1,1) / gcd
        d = (c[1] - c[2], c[2] - c[0], c[0] - c[1]); gd = math.gcd(*d); d = tuple(x // gd for x in d)
        if d == (0, 0, 0): continue
        def lf(L, t): return (sum(a[0] * x for a, x in zip(L, t)), sum(a[1] * x for a, x in zip(L, t)))
        forms = [[qsc(sD, a) for a in N1], [qsc(sD, a) for a in N2], [(1, 0), (0, 0), (0, 0)], [(0, 0), (1, 0), (0, 0)], [(0, 0), (0, 0), (1, 0)]]
        # level line: t3 = s - t1 - t2, (c1 - c3) t1 + (c2 - c3) t2 = -c3 s
        Aa, Bb = c[0] - c[2], c[1] - c[2]; gg = math.gcd(Aa, Bb)
        def egcd(a, b):
            if b == 0: return (1 if a >= 0 else -1, 0)
            x, y = egcd(b, a % b); return (y, x - (a // b) * y)
        x0, y0 = egcd(Aa, Bb); assert Aa * x0 + Bb * y0 == gg
        dd = (Bb // gg, -Aa // gg, (Aa - Bb) // gg)
        best = None; meets = False
        if sum(1 for x in c if x) == 1 and SMAX > 5000: SMAX_f = 5000      # a wall: the region on it is a fixed sector, scale-free
        else: SMAX_f = SMAX
        for s in range(1, SMAX_f + 1):
            if (c[2] * s) % gg: continue
            m_ = -c[2] * s // gg
            base = (x0 * m_, y0 * m_, s - x0 * m_ - y0 * m_)
            lo, hi = None, None
            empty = False
            for L in forms:
                a0, a1 = lf(L, base), lf(L, dd)
                if a1 == (0, 0):
                    if qsign(a0) <= 0: empty = True
                    continue
                r = qmul(neg(a0), qinv(a1))            # boundary k = -a0/a1
                rf = float(r[0]) + float(r[1]) * S5f
                if qsign(a1) > 0: lo = rf if lo is None else max(lo, rf)
                else: hi = rf if hi is None else min(hi, rf)
            if not empty and (lo is None or hi is None or lo < hi): meets = True
            if empty or (lo is not None and hi is not None and lo > hi + 1): continue
            k0 = math.floor(lo) - 1 if lo is not None else math.ceil(hi) - 50
            k1 = math.ceil(hi) + 1 if hi is not None else k0 + 50
            for k in range(k0, min(k1, k0 + 200) + 1):
                t = tuple(base[i] + k * dd[i] for i in range(3))
                if min(t) < 0 or math.gcd(*t) != 1: continue
                if all(qsign(lf(L, t)) > 0 for L in forms[:2]):
                    n1, n2 = lf(N1, t), lf(N2, t)
                    r_ = qmul(n1, (n2[0], -n2[1])); Nn = n2[0] * n2[0] - 5 * n2[1] * n2[1]
                    assert r_[1] == 0, "not on the plane"
                    ratio = F(r_[0], Nn)
                    if ratio > 0: best = (s, t, (ratio.numerator, ratio.denominator)); break
            if best: break
        if best:
            fs = first_shell(best[1], best[2][0] + best[2][1])
            out.append(dict(j=ids_j, k=ids_k, plane=c, least_ray=best[1], level=best[0], axis_class=best[2], first_shell_of_this_ray=fs))
            print(ids_j, ids_k, 'plane', c, 'least ray', best[1], 'level', best[0], 'class', best[2], 'first shell of this ray', fs, flush=True)
        else:
            out.append(dict(j=ids_j, k=ids_k, plane=c, least_ray=None, searched_to_level=SMAX_f, region_meets_plane=meets))
            print(ids_j, ids_k, 'plane', c, 'no ray up to level', SMAX_f, '; the region meets the plane (real interval non-empty at some level):', meets, flush=True)
json.dump(out, open(os.path.join(HERE, f'../results/planefirst_{TAG}.json'), 'w'), indent=0, default=str)
print("FINAL ok" if out else "FINAL FAIL")
