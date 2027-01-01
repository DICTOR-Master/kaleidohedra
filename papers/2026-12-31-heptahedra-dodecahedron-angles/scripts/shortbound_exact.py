# Exact checks for the short proof of Theorem 3 (X(n) = O(n^(3/2+e)) without Pila's theorem). Integers only.
# Usage: shortbound_exact.py FORMS.json
import sys, json
from fractions import Fraction as Fr
from math import gcd, isqrt
bad = 0
def ok(name, c):
    global bad
    print(('ok   ' if c else 'FAIL ') + name); bad += (not c)
def lcm(a, b): return a*b//gcd(a, b)
def tau(m): return sum(1 for d in range(1, m+1) if m % d == 0)
# 1. the lemma: in W+1 consecutive integers, w^2 = D (mod m) has at most tau(m)(W/sqrt(m)+1) solutions
def viol(power, M):
    v = 0
    for m in range(1, M):
        t = tau(m)
        for D in range(m):
            f = [1 if (w*w - D) % m == 0 else 0 for w in range(4*m + 1)]
            for W in (0, m//3, m-1, 2*m, 3*m):
                s = sum(f[:W+1]); best = s
                for a in range(1, min(m, len(f)-W)):
                    s += f[a+W] - f[a-1]; best = max(best, s)
                e = best - t                       # e <= tau W/sqrt m  <=>  e^2 m <= tau^2 W^2  (power 1)
                if e > 0 and (e*e*m > t*t*W*W if power == 1 else e*m > t*W): v += 1
    return v
ok('lemma for every m < 60, every D, every start', viol(1, 60) == 0)
ok('control: with W/m in place of W/sqrt(m) it fails', viol(2, 40) > 0)
# 2. the forms
forms = json.load(open(sys.argv[1]))
Q = {}
for r in forms:
    G = [[[Fr(r['G'][k][a][b]) for b in range(3)] for a in range(3)] for k in range(3)]
    G = [[[(G[k][a][b] + G[k][b][a])/2 for b in range(3)] for a in range(3)] for k in range(3)]
    co = [G[k][a][a] for k in range(3) for a in range(3)] + [2*G[k][a][b] for k in range(3) for a in range(3) for b in range(a)]
    L = 1
    for c in co: L = lcm(L, c.denominator)
    Q[r['j'], r['i']] = [[[int(2*L*x) for x in row] for row in M] for M in G]    # twice an integral form
ok('2256 ordered pairs', len(Q) == 2256)
def ev(M, t): return sum(M[a][b]*t[a]*t[b] for a in range(3) for b in range(3))//2
dirs = [(1, -1, 0), (0, 1, -1), (1, 0, -1)]
q = {p: [[sum(Q[p][k][a][b] for k in range(3)) for b in range(3)] for a in range(3)] for p in Q}
lead = {p: max(abs(ev(q[p], d)) for d in dirs) for p in Q}
zero = {p for p in Q if lead[p] == 0}
ok('q vanishes along all three edge directions for exactly 48 ordered pairs', len(zero) == 48)
ok('these 48 are closed under exchange of the cones', all((i, j) in zero for j, i in zero))
ok('each cone has one such partner', len({j for j, i in zero}) == 48)
print('     largest leading coefficient for the other pairs:', max(lead.values()))
# 3. no coincidence for the 48: the partner never has all entries >= 0 (every primitive T up to level 40)
R = 40
prim = [(a, b, s-a-b) for s in range(1, R+1) for a in range(s+1) for b in range(s-a+1) if gcd(gcd(a, b), s-a-b) == 1]
def partner(p, t):
    v = [ev(Q[p][k], t) for k in range(3)]
    g = gcd(gcd(v[0], v[1]), v[2])
    if g == 0: return None
    v = [x//g for x in v]
    if sum(v) < 0: v = [-x for x in v]
    return (v, g) if min(v) >= 0 else None
M = {(r['j'], r['i']): ([[Fr(x) for x in a] for a in r['m']], r['sj']) for r in forms}
def sM(p, t):                                       # sign of sj * M(t), M(t) = a + b phi, decided exactly
    m, sj = M[p]; a = sum(m[k][0]*t[k] for k in range(3)); b = sum(m[k][1]*t[k] for k in range(3))
    u, v = 2*a + b, b; su = (u > 0) - (u < 0); sv = (v > 0) - (v < 0)
    return sj*(su if sv == 0 or su == sv else sv if su == 0 else su if u*u > 5*v*v else sv)
def half(p, t):                                     # entries of the partner with positive multiplier, up to a positive factor
    s = sM(p, t); return [-s*ev(Q[p][k], t) for k in range(3)]
ok('the 48: the partner with positive multiplier has no positive entry, levels to %d' % R, all(max(half(p, t)) <= 0 for p in zero for t in prim))
ok('control: for the other pairs partners with positive entries exist', any(min(half(p, t)) > 0 for p in Q if p not in zero for t in prim[:60]))
# 4. the identity q(T) = +-g s' and the count, on every partner found
CUT = sum(1 for t in prim if sum(t) <= 16); links = 0; okid = True; okcnt = True; N = {}
for p in Q:
    if p in zero: continue
    for t in prim[:CUT]:
        r = partner(p, t)
        if r is None: continue
        v, g = r; s2 = sum(v); links += 1
        okid &= abs(ev(q[p], t)) == g*s2
        if sum(t) <= s2: N[p, sum(t), s2] = N.get((p, sum(t), s2), 0) + 1
for (p, s, s2), c in N.items():
    a = lead[p]; T = tau(s2); e = c - (s+1)*T            # c <= (s+1) tau (2 a s/sqrt s2 + 1)
    if e > 0 and e*e*s2 > ((s+1)*T*2*a*s)**2: okcnt = False
ok('|q(T)| = g s\' for all %d partners' % links, okid and links > 0)
ok('count bound for all %d level pairs with s <= s\'' % len(N), okcnt)
print('FINAL ok' if not bad else 'FINAL FAIL')
