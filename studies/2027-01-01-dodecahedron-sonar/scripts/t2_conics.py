# Task 2: conic counts as representation numbers (pilot, 1 January 2027). Integers and Fractions only.
# Purpose: do the coincidences on the conics of the dodecahedron count equal sums of representation numbers
# of a binary quadratic form, or character sums?
# Part A: the three axis conics S1, S4a, S4b of the paper's Table 2 (one-parameter families, level = a binary form).
# Part B: the 108 quadratic pairs (one representative ordered pair per type pair): the partner map, the level form
#         of the partner on each level plane, its discriminant, and the level-pair tallies N(s, s').
# Usage: t2_conics.py SMAX_AXIS SMAX_PAIR OUT.json
import sys, json, math
from math import gcd, isqrt
from fractions import Fraction as Fr
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0])
from dgeo import *
SA, SP, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
out = {}
PH = list(range(SA + 10))
for p in range(2, len(PH)):
    if PH[p] == p:
        for k in range(p, len(PH), p): PH[k] -= PH[k] // p

def nu(m, D):
    # primitive representations of m by the forms of discriminant D, modulo proper automorphs: #{b mod 2m : b^2 = D mod 4m}
    return sum(1 for b in range(2 * m) if (b * b - D) % (4 * m) == 0)
def chi8(d): return 0 if d % 2 == 0 else (1 if d % 8 in (1, 7) else -1)

# ---------- Part A ----------
# S1: rays (y(y-x), x(x+2y), xy), x < y coprime, level (x+y)^2.  Claim: R1(s) = phi(sqrt s)/2 for square s > 4, else 0.
R1 = [0] * (SA + 1)
for y in range(2, isqrt(SA) + 1):
    for x in range(1, y):
        if gcd(x, y) == 1:
            t = (y * (y - x), x * (x + 2 * y), x * y); assert gcd(gcd(*t[:2]), t[2]) == 1
            s = sum(t)
            if s <= SA: R1[s] += 1
ok1 = all(R1[s] == ((PH[isqrt(s)] // 2) if isqrt(s) ** 2 == s and s > 4 else 0) for s in range(1, SA + 1))
out['S1_R(s)=phi(sqrt s)/2 on squares'] = ok1; print('S1: R(s) = phi(sqrt s)/2 on squares s > 4, 0 elsewhere, s <=', SA, ':', ok1)

# S4b: rays (3x^2 - 2y^2, x(y - x), y(y - x)), x < y < sqrt(3/2) x coprime, level 2x^2 - y^2 (discriminant 8).
# Full fundamental domain of the proper automorphs (+-1, (x, y) -> (3x + 2y, 4x + 3y)) on 2x^2 - y^2 > 0: 1 <= y/x < 7/5.
R4b = [0] * (SA + 1); D4b = [0] * (SA + 1)
for x in range(1, 5 * isqrt(SA) + 6):
    for y in range(x, (7 * x + 4) // 5 + 1):
        if gcd(x, y) != 1 or not (5 * y < 7 * x or (x, y) == (1, 1)): continue
        m = 2 * x * x - y * y
        if 1 <= m <= SA:
            D4b[m] += 1
            if y > x and 2 * y * y < 3 * x * x:
                t = (3 * x * x - 2 * y * y, x * (y - x), y * (y - x)); assert gcd(gcd(*t[:2]), t[2]) == 1 and sum(t) == m; R4b[m] += 1
MN = min(SA, 3000)
okD = all(D4b[m] == nu(m, 8) for m in range(1, MN + 1))
print('S4b: full-domain count = nu(m, 8) (primitive reps mod automorphs), m <=', MN, ':', okD)
# compare the window count with nu/2 and with the symmetric split
diff = [(m, R4b[m], D4b[m]) for m in range(1, SA + 1) if 2 * R4b[m] != D4b[m]]
print('S4b: window count R(m) = nu(m)/2 fails at', len(diff), 'of', sum(1 for m in range(1, SA + 1) if D4b[m]), 'represented m; first:', diff[:8])
tot_R, tot_D = sum(R4b), sum(D4b)
print('S4b: sum R / sum nu up to', SA, '=', tot_R, '/', tot_D, '= %.4f' % (tot_R / tot_D), '; share of the window in the hyperbolic angle of the domain (float) = %.4f' % (math.log(((math.sqrt(2)+math.sqrt(1.5))/(math.sqrt(2)-math.sqrt(1.5)))/((math.sqrt(2)+1)/(math.sqrt(2)-1))) / math.log(((math.sqrt(2)+1.4)/(math.sqrt(2)-1.4))/((math.sqrt(2)+1)/(math.sqrt(2)-1)))))
out['S4b'] = {'full_domain_eq_nu': okD, 'window_eq_half_nu_fails': len(diff), 'first_fails': diff[:20], 'sumR': tot_R, 'sumNu': tot_D}

# S4a: rays (2x^2 - 3y^2, x(3y - 2x), y(3y - 2x))/g, sqrt(3/2) y < x < 3y/2, level xy/g: a divisor count in a ratio window.
R4a = [0] * (SA + 1); gs = set()
for y in range(1, 2 * SA):
    if y * y * 1.2 > 12 * SA: break
    for x in range(y + 1, (3 * y) // 2 + 1):
        if gcd(x, y) != 1 or not (2 * x * x > 3 * y * y and 2 * x < 3 * y): continue
        t = (2 * x * x - 3 * y * y, x * (3 * y - 2 * x), y * (3 * y - 2 * x)); g = gcd(gcd(*t[:2]), t[2]); gs.add(g)
        s = sum(t) // g; assert sum(t) == x * y
        if s <= SA: R4a[s] += 1
def tau(m): return sum(1 for d in range(1, m + 1) if m % d == 0)
print('S4a: contents g seen:', sorted(gs), '; R(s) <= tau(12 s) for s <=', min(SA, 3000), ':', all(R4a[s] <= tau(12 * s) for s in range(1, min(SA, 3000) + 1)),
      '; max R:', max(R4a))
out['S4a'] = {'contents': sorted(gs), 'maxR': max(R4a)}

# ---------- Part B: the quadratic pairs ----------
assert sorted({TYPE[c] for c in range(60) if AXIS[c]}) == [0, 11]
QT = [(1, 4), (1, 7), (1, 8), (1, 10), (3, 4), (3, 10), (4, 10), (7, 8), (7, 10), (4, 1), (10, 7), (4, 3)]
def xy_of(ci):
    # z(G_k) = x_k + y_k w with x_k, y_k in Z[phi]
    return [ZC[ci][k] for k in range(3)]
def Bmat(j, i):
    zj, zi = xy_of(j), xy_of(i)
    B = [[sub(mul(zj[k][0], zi[l][1]), mul(zi[l][0], zj[k][1])) for l in range(3)] for k in range(3)]
    return [[B[k][l][0] for l in range(3)] for k in range(3)], [[B[k][l][1] for l in range(3)] for k in range(3)]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def vecT(M, T): return tuple(sum(M[k][l] * T[k] for k in range(3)) for l in range(3))    # (M^T T)
pairsB = {}
for tj, ti in QT:
    j = next(c for c in range(60) if TYPE[c] == tj)
    cand = [c for c in range(60) if TYPE[c] == ti and c != j]
    B0, B1 = Bmat(j, None) if False else (None, None)
    best = None
    for i in cand:
        B0, B1 = Bmat(j, i); tally = {}; nlinks = 0
        for s in range(3, SP + 1):
            for a in range(1, s - 1):
                for b in range(1, s - a):
                    T = (a, b, s - a - b)
                    if gcd(gcd(*T[:2]), T[2]) != 1: continue
                    Tp = cross(vecT(B0, T), vecT(B1, T))
                    if Tp == (0, 0, 0): continue
                    if all(v < 0 for v in Tp): Tp = tuple(-v for v in Tp)
                    if not all(v > 0 for v in Tp): continue
                    g = gcd(gcd(*Tp[:2]), Tp[2]); Tp = tuple(v // g for v in Tp)
                    kj = dkey(*zof(j, T)); ki = dkey(*zof(i, Tp))
                    if kj != ki: continue
                    nlinks += 1; sp = sum(Tp); tally[(s, sp)] = tally.get((s, sp), 0) + 1
        if nlinks and (best is None or nlinks > best[1]): best = (i, nlinks, tally, B0, B1)
    i, nlinks, tally, B0, B1 = best
    # level form of the partner: q(T) = sum of the entries of (B0^T T) x (B1^T T); its binary part on the plane a + b + c = 0
    def q(T): return sum(cross(vecT(B0, T), vecT(B1, T)))
    # q(a, b, -a - b) = A a^2 + B ab + C b^2
    qA, qC = q((1, 0, -1)), q((0, 1, -1)); qB = q((1, 1, -2)) - qA - qC
    disc = qB * qB - 4 * qA * qC
    # full ternary form: Gram of q, and its determinant
    e = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
    G = [[Fr(q(tuple(e[k][t] + e[l][t] for t in range(3))) - q(e[k]) - q(e[l]), 2) if k != l else Fr(q(e[k])) for l in range(3)] for k in range(3)]
    det = G[0][0] * (G[1][1] * G[2][2] - G[1][2] * G[2][1]) - G[0][1] * (G[1][0] * G[2][2] - G[1][2] * G[2][0]) + G[0][2] * (G[1][0] * G[2][1] - G[1][1] * G[2][0])
    def sqfree(d):
        sg = -1 if d < 0 else 1; d = abs(d); f = 1; p = 2
        while p * p <= d:
            while d % (p * p) == 0: d //= p * p
            if d % p == 0: f *= p; d //= p
            p += 1
        return sg * f * d
    ratios = sorted({Fr(sp, s) for (s, sp) in tally})
    multi = {str(k): v for k, v in tally.items() if v > 1}
    # how many level pairs have s' a fixed rational multiple of s^2 (square type, like family T)?
    sqtype = sum(v for (s, sp), v in tally.items() if (s * s) % sp == 0 or sp % (s * s) == 0)
    rec = dict(cones=(j, i), links=nlinks, level_pairs=len(tally), binary_disc=disc, binary_disc_sqfree=sqfree(disc) if disc else 0,
               ternary_det=str(det), pairs_with_count_gt1=len(multi), max_count=max(tally.values()), square_type_links=sqtype,
               sp_over_s_range=(str(min(ratios)), str(max(ratios))), first_pairs=sorted(tally.items())[:12])
    pairsB['%d->%d' % (tj, ti)] = rec
    print('pair types %2d->%2d cones %2d->%2d: links(s<=%d)=%d, level pairs %d, max N(s,s\')=%d, square-type links %d, binary disc %d (sqfree %d), s\'/s in [%.3f, %.3f]'
          % (tj, ti, j, i, SP, nlinks, len(tally), rec['max_count'], sqtype, disc, rec['binary_disc_sqfree'], float(min(ratios)), float(max(ratios))), flush=True)
out['pairs'] = {k: {kk: (vv if kk != 'first_pairs' else [[list(a), b] for a, b in vv]) for kk, vv in v.items()} for k, v in pairsB.items()}
json.dump(out, open(OUT, 'w'), indent=1, default=str)
print('FINAL ok' if ok1 and okD else 'FINAL FAIL (S1 or the discriminant-8 domain check)')
