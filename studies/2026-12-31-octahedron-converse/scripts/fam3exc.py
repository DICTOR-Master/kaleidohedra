"""Family 3 octahedra at the 11 exceptional parameters (where the 150-degree edge can close): full edge test with
RIGOROUS interval arithmetic (mpmath.iv). Each exceptional a is enclosed by interval bisection of its defining relation;
an edge FAILS if, for every nonnegative integer combination with sum <= 2pi - beta_e, the interval of
2pi - beta_e - sum - m pi excludes 0 for every m >= 0. Failure is then proved (an inequality); a pass is only a candidate."""
import itertools
from mpmath import mp, iv, mpf
mp.dps = 60; iv.dps = 60
PI = iv.pi
def angs(a):
    s = iv.sqrt(4*a**2+1)
    th = PI - iv.atan2(iv.sqrt(a**2+1), iv.sqrt(3)*a)   # cos th = -sqrt3 a/s
    ch = PI - iv.atan2(iv.sqrt(3*a**2+1), a)              # cos ch = -a/s
    return {'th': th, '2pi-2th': 2*PI-2*th, 'ch': ch, 'pi-ch': PI-ch, 'pi/2': PI/2, '5pi/6': 5*PI/6}
EXC = [(('th','th'), 0.1565856), (('th','ch'), 0.2041241), (('th','pi/2'), 0.3535534), (('2pi-2th','2pi-2th'), 0.4941548),
       (('2pi-2th','ch'), 0.5848897), (('2pi-2th','pi-ch'), 0.2577373), (('ch','ch'), 0.3025002),
       (('2pi-2th',)*3, 1.4572990), (('2pi-2th','2pi-2th','pi-ch'), 1.2053371), (('2pi-2th','pi-ch','pi-ch'), 0.8950956),
       (('pi-ch',)*3, 0.4688777)]
def g(combo, a): return sum((angs(a)[n] for n in combo), iv.mpf(0)) - 7*PI/6
def enclose(combo, a0):
    lo, hi = iv.mpf(a0*0.999), iv.mpf(a0*1.001)
    flo, fhi = g(combo, lo), g(combo, hi)
    assert (flo.b < 0 and fhi.a > 0) or (flo.a > 0 and fhi.b < 0), 'no sign change'
    sl = 1 if flo.a > 0 else -1
    L, H = mpf(lo.a), mpf(hi.b)
    for _ in range(200):
        M = (L+H)/2; fm = g(combo, iv.mpf(M))
        if fm.a > 0 or fm.b < 0:
            if (1 if fm.a > 0 else -1) == sl: L = M
            else: H = M
        else: break
    return iv.mpf([L, H])
names = ['th','2pi-2th','ch','pi-ch','pi/2','5pi/6']
for combo, a0 in EXC:
    A = enclose(combo, a0); B = angs(A)
    print('== exceptional', '+'.join(combo), '= 210 deg; a in', mp.nstr(A.a, 20), '..', mp.nstr(A.b, 6),
          '| angles deg', [mp.nstr((B[n].mid*180/mp.pi), 10) for n in names])
    fails = []
    for e in names[:-1] + ['5pi/6']:
        top = 2*PI - B[e]; ok = []
        def rec(i, s, ks):
            if i == len(names):
                rem = top - s
                for m in range(0, 3):
                    r = rem - m*PI
                    if r.a <= 0 <= r.b: ok.append((tuple(ks), m))
                return
            k = 0
            while (s + k*B[names[i]]).a <= top.b:
                rec(i+1, s + k*B[names[i]], ks+[k]); k += 1
        rec(0, iv.mpf(0), [])
        if not ok: fails.append(e)
        else: print('   edge', e, 'candidate closings', ok[:4], '...' if len(ok) > 4 else '')
    print('   EDGE FAILS (proved by intervals) at', fails if fails else 'none -> SURVIVOR')
