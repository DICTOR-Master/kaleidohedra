"""Dehn invariant of the cap solids of the two snubs: an exact proof that it is not zero (29 Dec 2026).

Purpose: the caps step found D(snub cube + caps) and D(snub dodecahedron + caps) nonzero only numerically (no relation with
pi up to coefficients 10^6).  This script turns that into a proof.

All edges of P (the snub) and of K (the cap triangle or tetrahedron) have the same length e, so by Proposition 3
    D(S) = e (x) gamma            three caps, gamma = sum of the dihedral angles of P over all its edges,
    D(S) = e (x) (gamma + 6T)     four caps,  T = arccos(1/3) (the six edges of K),
in R (x)_Q R/(Q pi).  Since e != 0, D(S) = 0 iff gamma (resp. gamma + 6T) is a rational multiple of pi, iff
z = exp(i gamma) (resp. z exp(6iT)) is a root of unity.

Bound on the degree of z (exact): the dihedral angles theta_1..theta_m of P (m angle classes) have cos^2 theta_j in the field F
of P (computed exactly from the exact face normals).  Adjoining cos theta_j (a square root) and w_j = exp(i theta_j) (a root of
w^2 - 2 cos theta_j w + 1) is at most a quadratic step each, so z lies in a field L with [L:Q] <= [F:Q] 4^m (times 2 for
exp(iT), cos T = 1/3 rational).  A primitive n-th root of unity has degree phi(n) over Q, so if z were one, phi(n) <= B := that bound.
Every n with phi(n) <= B is listed (phi(n) >= sqrt(n/2), so n <= 2 B^2 suffices), and for each n it is certified that
n gamma / (2 pi) is not an integer: its distance to the nearest integer exceeds the numerical error by a wide margin
(gamma evaluated at 150 digits from the exact cos^2).  Hence z is not a root of unity and D(S) != 0.  This is the
Niven / Conway-Jones type argument (a degree bound plus a finite check); no relation search is used.
usage: python snub_dehn.py OUTDIR
"""
import sys, os, json, time
from fractions import Fraction as Fr
import mpmath as mp
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom

OUT = sys.argv[1]
LOG = open(os.path.join(OUT, 'snub_dehn.log'), 'w')
CH = []


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    LOG.write(s + '\n')
    LOG.flush()


def check(label, ok):
    CH.append((label, bool(ok)))
    say(('PASS ' if ok else 'FAIL ') + label)


def phi_sieve(N):
    ph = list(range(N + 1))
    for p in range(2, N + 1):
        if ph[p] == p:
            for k in range(p, N + 1, p):
                ph[k] -= ph[k] // p
    return ph


mp.mp.dps = 150
S = geom.solids()
res = {}
for name in ('snub cube', 'snub dodecahedron'):
    t0 = time.time()
    sol = S[name]
    H = geom.check_solid(name, sol)
    F = sol['field']
    cls = {}
    for i, j, f1, f2 in H['edges']:
        n1, n2 = H['normals'][f1], H['normals'][f2]
        d = dot(n1, n2)
        c2 = d * d / (dot(n1, n1) * dot(n2, n2))       # exact, in F
        key = (-d.sign(), c2.key())
        if key not in cls:
            cls[key] = dict(sign=-d.sign(), cos2=c2, n=0)
        cls[key]['n'] += 1
    m = len(cls)
    gamma = mp.mpf(0)
    rows = []
    for c in cls.values():
        th = mp.acos(c['sign'] * mp.sqrt(c['cos2'].val()))
        gamma += c['n'] * th
        rows.append(dict(edges=c['n'], cos2=repr(c['cos2']), deg=float(mp.degrees(th))))
    T = mp.acos(mp.mpf(1) / 3)
    out = dict(solid=name, field=F.name, field_degree=F.d, angle_classes=rows, gamma=mp.nstr(gamma, 40))
    for caps, g, extra in ((3, gamma, 0), (4, gamma + 6 * T, 1)):
        B = F.d * 4 ** m * (2 if extra else 1)
        N = 2 * B * B
        ph = phi_sieve(N)
        ns = [n for n in range(1, N + 1) if ph[n] <= B]
        x = g / (2 * mp.pi)
        worst = None
        for n in ns:
            y = n * x
            dist = abs(y - mp.nint(y))
            if worst is None or dist < worst[0]:
                worst = (dist, n)
        err = mp.mpf(10) ** -140 * N          # error of n*x: x is good to ~1e-145 (150-digit evaluation)
        ok = worst[0] > err * mp.mpf(10) ** 20
        out[f'caps{caps}'] = dict(degree_bound=B, n_checked=len(ns), n_max=N, min_distance=mp.nstr(worst[0], 5), at_n=worst[1],
                                  nonzero_proved=bool(ok))
        check(f'{name} + {caps} caps: [L:Q] <= {F.d}*4^{m}{"*2" if extra else ""} = {B}; {len(ns)} orders n with phi(n) <= {B} (n <= {N}); '
              f'min over n of dist(n*angle sum/2pi, Z) = {mp.nstr(worst[0], 5)} at n = {worst[1]} (error < {mp.nstr(err, 3)}): '
              f'not a rational multiple of pi, D != 0', ok)
    out['seconds'] = round(time.time() - t0, 1)
    say(f'{name}: {m} dihedral angle classes {rows}; angle sum {mp.nstr(gamma, 30)}; {out["seconds"]} s')
    res[name] = out
# control: the method must NOT certify a sum that is a rational multiple of pi: the cube (12 right angles, sum 6 pi)
x = 12 * (mp.pi / 2) / (2 * mp.pi)
check('CONTROL must fail to certify: cube, sum of dihedral angles 12 * pi/2 = 6 pi gives distance 0 at n = 1',
      abs(x - mp.nint(x)) < mp.mpf(10) ** -100)
# control: truncated octahedron (Dehn zero): 12 * arccos(-1/3) + 24 * arccos(-1/sqrt3) is a rational multiple of pi
to = 12 * mp.acos(-mp.mpf(1) / 3) + 24 * mp.acos(-1 / mp.sqrt(3))
x = to / (2 * mp.pi)
hit = [n for n in range(1, 13) if abs(n * x - mp.nint(n * x)) < mp.mpf(10) ** -100]
check(f'CONTROL must hit: truncated octahedron angle sum / 2pi = {mp.nstr(x, 20)} is rational (n = {hit[:1]})', bool(hit))
json.dump(res, open(os.path.join(OUT, 'snub_dehn.json'), 'w'), indent=1)
say(f'{sum(o for _, o in CH)}/{len(CH)} checks')
say('FINAL ok' if all(o for _, o in CH) else 'FINAL FAIL')
