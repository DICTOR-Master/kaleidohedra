"""Family 3 octahedra, every a > 0: the edge through the 150-degree angle needs other angles summing to exactly 210 deg
(m = 0) or 30 deg (m = 1). Every angle exceeds 60 deg, so at most 3 terms. Scan each multiset of <= 3 angles over the
whole parameter range for roots (mpmath, 40 digits), report candidates for exact follow-up."""
import itertools
from mpmath import mp, mpf, acos, sqrt, pi, findroot, linspace
mp.dps = 40
def angs(a):
    th = acos(-sqrt(3)*a/sqrt(4*a**2+1)); ch = acos(-a/sqrt(4*a**2+1))
    return {'th': th, '2pi-2th': 2*pi-2*th, 'ch': ch, 'pi-ch': pi-ch, 'pi/2': pi/2, '5pi/6': 5*pi/6}
names = list(angs(mpf(1)))
grid = [mpf(10)**(mpf(k)/200) for k in range(-1600, 1601)]   # a from 1e-8 to 1e8
vals = [angs(a) for a in grid]
found = 0
for r in (1, 2, 3):
    for combo in itertools.combinations_with_replacement(names, r):
        for target in (7*pi/6, pi/6):
            f = [sum(v[n] for n in combo) - target for v in vals]
            if max(abs(x) for x in f) < mpf(10)**-30:
                print('IDENTICAL', combo, target*180/pi); found += 1; continue
            for i in range(len(f)-1):
                if f[i] == 0 or f[i]*f[i+1] < 0:
                    g = lambda a: sum(angs(a)[n] for n in combo) - target
                    a0 = findroot(g, (grid[i], grid[i+1]), solver='bisect') if f[i] != 0 else grid[i]
                    print('ROOT', combo, 'target', float(target*180/pi), 'a =', mp.nstr(a0, 25), 'a^2 =', mp.nstr(a0**2, 25)); found += 1
# endpoints: limits a->0 and a->inf
print('limits a->0:', {n: float(angs(mpf(10)**-12)[n]*180/pi) for n in names})
print('limits a->inf:', {n: float(angs(mpf(10)**12)[n]*180/pi) for n in names})
print('candidates', found)
