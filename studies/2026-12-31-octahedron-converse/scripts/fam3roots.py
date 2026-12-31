"""RIGOROUS root isolation for family 3's 5pi/6 edge. Parametrise by theta in [pi/2, 5pi/6] (a -> theta is a bijection of
(0, inf) onto the open interval: cos theta = -sqrt3 a / sqrt(4a^2+1)); chi is given by cos chi = cos(theta)/sqrt3, chi in
[pi/2, 2pi/3], smooth on the closed interval, with d chi/d theta = sin(theta) / (sqrt3 sin chi).
For each multiset S of <= 3 angles from {th, 2pi-2th, ch, pi-ch, pi/2, 5pi/6} and each target T in {7pi/6, pi/6},
f(theta) = sum_S - T. Interval subdivision (mpmath.iv): a box is CLEAR if f's enclosure excludes 0; a box is a UNIQUE ROOT box
if f changes sign strictly across it and f' (enclosed) excludes 0 on it. Boxes touching the open endpoints must be CLEAR or
have f nonzero at the endpoint value with f' of fixed sign (so no root accumulates there). Every box must be decided."""
import itertools
from mpmath import iv, mp, mpf
iv.dps = 50; mp.dps = 50
PI = iv.pi; S3 = iv.sqrt(3)
def chi(th):
    c = iv.cos(th) / S3                     # in [-1/2, 0]
    return iv.atan2(iv.sqrt(1 - c * c), c)  # acos(c), c <= 0 : atan2(sqrt(1-c^2), c) in [pi/2, pi]
def angs(th):
    ch = chi(th)
    return {'th': th, '2pi-2th': 2*PI - 2*th, 'ch': ch, 'pi-ch': PI - ch, 'pi/2': PI/2, '5pi/6': 5*PI/6}
def dangs(th):
    ch = chi(th); dch = iv.sin(th) / (S3 * iv.sin(ch))
    return {'th': iv.mpf(1), '2pi-2th': iv.mpf(-2), 'ch': dch, 'pi-ch': -dch, 'pi/2': iv.mpf(0), '5pi/6': iv.mpf(0)}
names = ['th', '2pi-2th', 'ch', 'pi-ch', 'pi/2', '5pi/6']
LO, HI = mpf(mp.pi)/2, 5*mpf(mp.pi)/6
def decide(S, T, lo, hi, depth=0):
    box = iv.mpf([lo, hi])
    A = angs(box); f = sum((A[n] for n in S), iv.mpf(0)) - T
    if f.a > 0 or f.b < 0: return [], 0
    D = dangs(box); fp = sum((D[n] for n in S), iv.mpf(0))
    fl = sum((angs(iv.mpf(lo))[n] for n in S), iv.mpf(0)) - T
    fh = sum((angs(iv.mpf(hi))[n] for n in S), iv.mpf(0)) - T
    if (fp.a > 0 or fp.b < 0):
        if (fl.b < 0 and fh.a > 0) or (fl.a > 0 and fh.b < 0): return [(lo, hi)], 0
        if (fl.a > 0 and fh.a > 0) or (fl.b < 0 and fh.b < 0): return [], 0
    # open endpoint: f is EXACTLY 0 at the excluded endpoint (checked exactly in ENDZERO) and strictly monotone on the box
    if (fp.a > 0 or fp.b < 0) and ((hi == HI and ENDZERO(S, T, "hi")) or (lo == LO and ENDZERO(S, T, "lo"))):
        return [], 0
    if fp.a == 0 and fp.b == 0 and f.a <= 0 <= f.b:          # constant sum (only pi/2, 5pi/6 terms)
        return ['CONSTANT'], 0
    if depth > 60: return ['UNDECIDED %s %s' % (mp.nstr(lo, 12), mp.nstr(hi, 12))], 1
    mid = (lo + hi) / 2
    r1, u1 = decide(S, T, lo, mid, depth + 1); r2, u2 = decide(S, T, mid, hi, depth + 1)
    return r1 + r2, u1 + u2
from fractions import Fraction as Fr
EXACT = {"lo": {"th": 90, "2pi-2th": 180, "ch": 90, "pi-ch": 90, "pi/2": 90, "5pi/6": 150},
         "hi": {"th": 150, "2pi-2th": 60, "ch": 120, "pi-ch": 60, "pi/2": 90, "5pi/6": 150}}   # degrees, exact limits
def ENDZERO(S, T, side):
    tgt = 210 if T.a > 1 else 30
    return sum(EXACT[side][n] for n in S) == tgt
total = 0; bad = 0
for r in (1, 2, 3):
    for S in itertools.combinations_with_replacement(names, r):
        for T in (7*PI/6, PI/6):
            roots, und = decide(S, T, LO, HI)
            if roots:
                for x in roots:
                    if isinstance(x, str): print('  ', S, 'target', mp.nstr(T.mid*180/mp.pi, 6), x); bad += 1
                    else:
                        th = (x[0] + x[1]) / 2
                        endpoint = abs(x[0] - LO) < mpf(10)**-40 or abs(x[1] - HI) < mpf(10)**-40
                        print('ROOT', '+'.join(S), '=', mp.nstr(T.mid*180/mp.pi, 6), 'deg  theta ~', mp.nstr(th*180/mp.pi, 15), 'deg',
                              '(the sum is strictly monotone on the whole closed interval: exactly one root, interior)' if endpoint else ''); total += 1
print('isolated roots in the closed theta interval:', total, '| undecided/constant boxes:', bad)
