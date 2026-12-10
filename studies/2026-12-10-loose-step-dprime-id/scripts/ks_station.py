# The Keystone in the golden cycle's own frame (stations-exact.json), EXACT in Q(sqrt5) with fraction pairs (a, b) = a + b sqrt5:
# planes across the ten 3-fold axes through the D' corners q (q.x <= |q|^2: D' touches) and across the six 5-fold axes, the I
# corners p (p.x <= t5, t5 = |p||q|/b*, b* = sqrt((20 - 8 sqrt5)/3), Vajrayana #35 v5 section 2); t5 is computed as the square root
# in Q(sqrt5) of t5^2 = |p|^2 |q|^2 / b*^2 (exact; checked by squaring). Its 60 corners, their denominator in Z[phi] against the
# cycle scale 228, and both contacts exactly: D' corners on its faces, its corners on ID's faces. With Claude (Anthropic).
import json, os, functools, numpy as np
from fractions import Fraction as Fr
from math import isqrt
from scipy.spatial import HalfspaceIntersection, ConvexHull
print = functools.partial(print, flush=True)
class Q5:
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a, s.b = Fr(a), Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): return s + (-(o if isinstance(o, Q5) else Q5(o)))
    def __mul__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s): n = s.a * s.a - 5 * s.b * s.b; return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): o = o if isinstance(o, Q5) else Q5(o); return s * o.inv()
    def __eq__(s, o): o = o if isinstance(o, Q5) else Q5(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
    def sign(s):   # exact sign of a + b sqrt5
        if s.b == 0: return (s.a > 0) - (s.a < 0)
        if s.a == 0: return (s.b > 0) - (s.b < 0)
        if (s.a > 0) == (s.b > 0): return 1 if s.a > 0 else -1
        d = s.a * s.a - 5 * s.b * s.b        # |a| vs |b| sqrt5
        return (1 if s.a > 0 else -1) if d > 0 else (1 if s.b > 0 else -1) if d < 0 else 0
def fsqrt(x):  # exact square root of a non-negative rational, or None
    n, d = x.numerator, x.denominator; rn, rd = isqrt(n), isqrt(d)
    return Fr(rn, rd) if rn * rn == n and rd * rd == d else None
def sqrt_q5(x):  # (a + b sqrt5)^2 = A + B sqrt5: a^2 + 5 b^2 = A, 2ab = B; a^2 = (A +- sqrt(A^2 - 5B^2))/2
    A, B = x.a, x.b; disc = fsqrt(A * A - 5 * B * B); assert disc is not None, 'not a square in Q(sqrt5)'
    for a2 in ((A + disc) / 2, (A - disc) / 2):
        a = fsqrt(a2)
        if a is None: continue
        for aa in (a, -a):
            if aa == 0: continue
            r = Q5(aa, B / (2 * aa))
            if r * r == x and r.sign() > 0: return r
    raise ValueError('no positive square root')
src = json.load(open(os.path.expanduser('~/k-research/studies/2026-10-16-progenitors/data/stations-exact.json')))
St = {k: [tuple(Q5(Fr(c[0]), Fr(c[1])) for c in p) for p in src[k]] for k in ('I', "D'", 'ID')}
dot = lambda u, v: u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
cross = lambda u, v: (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
sub = lambda u, v: (u[0] - v[0], u[1] - v[1], u[2] - v[2])
q0, p0 = St["D'"][0], St['I'][0]; Q2, P2 = dot(q0, q0), dot(p0, p0)
assert all(dot(q, q) == Q2 for q in St["D'"]) and all(dot(p, p) == P2 for p in St['I'])
B2 = Q5(Fr(20, 3), Fr(-8, 3))                       # b*^2
t5 = sqrt_q5(P2 * Q2 / B2)
print(f'|q|^2 = {Q2.a} + {Q2.b} sqrt5; |p|^2 = {P2.a} + {P2.b} sqrt5; t5 = {t5.a} + {t5.b} sqrt5 = {float(t5):.12f} (exact; t5^2 checked)')
planes = [(q, Q2) for q in St["D'"]] + [(p, t5) for p in St['I']]
A = np.array([[float(x) for x in n] + [-float(h)] for n, h in planes])
W = HalfspaceIntersection(A, np.zeros(3)).intersections; W = np.unique(np.round(W, 9), axis=0)
def solve3(rows, rhs):   # Cramer in Q(sqrt5)
    det = lambda m: dot(m[0], cross(m[1], m[2]))
    D = det(rows); cols = list(zip(*rows)); out = []
    for k in range(3):
        cc = [list(c) for c in cols]; cc[k] = list(rhs); out.append(det(list(zip(*cc))) / D)
    return tuple(out)
corners = []
for w in W:
    act = [k for k, (n, h) in enumerate(planes) if abs(sum(float(n[i]) * w[i] for i in range(3)) - float(h)) < 1e-7]
    x = solve3([planes[k][0] for k in act[:3]], [planes[k][1] for k in act[:3]])
    assert all(dot(planes[k][0], x) == planes[k][1] for k in act) and all((h - dot(n, x)).sign() >= 0 for n, h in planes)
    corners.append(x)
print('Keystone corners:', len(corners), '(each on its 3 planes, inside all 32, exact)')
from math import lcm
den = 1
for x in corners:
    for c in x:
        for v in (c.a - c.b, 2 * c.b): den = lcm(den, v.denominator)          # a + b sqrt5 = (a - b) + 2b phi
print('denominator of the Keystone corners in Z[phi]:', den, '; divides the cycle scale 228:', 228 % den == 0)
on1 = sum(1 for q in St["D'"] if any(dot(n, q) == h for n, h in planes))
in1 = all((h - dot(n, q)).sign() >= 0 for q in St["D'"] for n, h in planes)
IDf = np.array([[float(c) for c in v] for v in St['ID']]); hID = ConvexHull(IDf); idp = []
for sm in hID.simplices:
    a, b, c = [St['ID'][i] for i in sm]; n = cross(sub(b, a), sub(c, a)); h = dot(n, a)
    if h.sign() < 0: n, h = tuple(-x for x in n), -h
    nf = np.array([float(x) for x in n]); nf /= np.linalg.norm(nf)
    if not any(np.allclose(nf, m) for m, _, _ in idp): idp.append((nf, n, h))
on2 = sum(1 for x in corners if any(dot(n, x) == h for _, n, h in idp))
in2 = all((h - dot(n, x)).sign() >= 0 for x in corners for _, n, h in idp)
print(f"D' inside the Keystone: {in1}; D' corners on its faces: {on1}/20")
print(f"Keystone inside ID: {in2}; its corners on ID's faces: {on2}/{len(corners)} ({len(idp)} faces of ID)")
json.dump({'KS': [[[str(c.a), str(c.b)] for c in x] for x in corners], 't5': [str(t5.a), str(t5.b)]}, open('data_keystone_exact.json', 'w'), indent=1)
print('FINAL ok' if in1 and in2 and on1 == 20 and on2 == len(corners) == 60 else 'FINAL FAIL')
