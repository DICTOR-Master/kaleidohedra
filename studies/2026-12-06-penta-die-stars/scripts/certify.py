#!/usr/bin/env python3
"""Step 5 of the README, certified: with the pentagons turned 36 deg (T0 = dodecahedron D), every belt set puts a face of
Z on an edge of D, so T = D + Z has a non-parallelogram face besides the pentagons. (6 Dec 2026, with Claude (Anthropic).)

For a belt vector w, its orbit contains v and R_A v (R_A the half turn about a 2-fold axis A), and the zonotope then has a
face with normal parallel to v x (R_A v) = 2 (v.A) (v x A), perpendicular to A. D's two edges parallel to A have their Gauss
arcs on the circle perpendicular to A, centred at the 2-folds +-B (their midpoints), half-length arctan(1/phi) = 31.7175 deg
(5-fold to 2-fold). If the normal lies on such an arc (endpoints included: a 5-fold), the face of T there is an edge or a
pentagon of D plus a face of Z: not a parallelogram. So w is excluded as soon as, for some rotation g and some D edge (A, B),
v = g w satisfies: angle(n, +-B) <= 31.7175 deg, n = v x A normalised, with v neither parallel nor perpendicular to A.

Certificate (a), w off the 15 mirror circles: a grid on the six faces of the cube [-1,1]^3 with spacing h, projected to the sphere; every unit vector lies
within rho = h / sqrt(2) radians of a grid point (the angle between two points of a face plane at distance >= 1 from the
centre is at most their distance). At each grid point p we look for one (g, A, B) with angle(gp, A) in [30 + rho, 150 - rho] deg and angle(n, +-B) <= 31.7175 - 2 rho - 1e-6 deg (moving w by rho moves v by rho and n by at
most rho / sin 30 = 2 rho). Then every w within rho of p is excluded, unless v is exactly
perpendicular to A (then v and R_A v are one zone and give no face), which happens only for w on a mirror circle.
Certificate (b), w on a mirror circle (all 15 are one orbit, so one circle, normal A0): a scan with step delta along it,
using pairs with angle(gw, A) in [30 + delta, 150 - delta], margin 2 delta, leaving out the pairs with g A0 = +-A (for
those, gw is perpendicular to A all along the circle). Any other pair is perpendicular only where two mirror circles meet,
at a 2-, 3- or 5-fold direction; those three belt directions are excluded exactly in the README (Step 5).
Certificate (c), exact, next to the 2-fold axis on the circle (where the witness margin tends to 0): w = B0 cos e + m sin e.
For a pair (g, A, B) the exclusion "angle(n, B) <= arctan(1/phi)" reads F(e) = (v x A . B)^2 - cos^2(arctan(1/phi)) |v x A|^2
>= 0, a quadratic form a cos^2 e + 2 b cos e sin e + c sin^2 e with a, b, c in Q(sqrt5) (exact arithmetic in Q(sqrt5) with
rational coordinates; the rotation group generated exactly; the floats are only used to name which exact element is meant).
With a = 0 it is sin e (2 b cos e + c sin e): a pair with b > 0 excludes 0 < e < e1, one with b < 0 excludes -e1 < e < 0,
e1 = arctan(2|b| / -c) (or 90 deg if the sign of c helps); the scan (b) covers |e| >= 0.06 deg. The 2-fold directions themselves (the only belt
directions not covered by the argument) stretch four pentagons each and are excluded separately (README).
"""
import numpy as np
exec(open(__import__('os').path.join(__import__('os').path.dirname(__file__) or '.', 'minkowski.py')).read().split("rng = np.random")[0])
AB = []
d = np.linalg.norm(Dv[:, None] - Dv[None], axis=2)
for i, j in zip(*np.where(np.abs(d - 1) < 1e-9)):
    if i < j: AB.append((un(Dv[j] - Dv[i]), un(Dv[i] + Dv[j])))
assert len(AB) == 30 and all(np.max(np.abs(TWO @ A)) > 1 - 1e-12 and np.max(np.abs(TWO @ B)) > 1 - 1e-12 for A, B in AB)
HALF = np.degrees(np.arctan(1 / phi)); assert abs(HALF - 31.717474411461) < 1e-9
h = 0.02; rho = h / 2 ** .5; rd = np.degrees(rho)
t = np.arange(-1, 1 + 1e-12, h); X, Y = np.meshgrid(t, t); X, Y = X.ravel(), Y.ravel(); O = np.ones_like(X)
P = np.vstack([np.c_[s * O, X, Y][:, perm] for s in (1, -1) for perm in ([0, 1, 2], [1, 0, 2], [1, 2, 0])])
P /= np.linalg.norm(P, axis=1)[:, None]
covered = np.zeros(len(P), bool); best = np.full(len(P), 1e9)
for g in ROT:
    Vg = P @ g.T
    for A, B in AB:
        c = np.degrees(np.arccos(np.clip(Vg @ A, -1, 1)))
        valid = (c >= 30 + rd) & (c <= 150 - rd)
        n = np.cross(Vg, A); n /= np.linalg.norm(n, axis=1)[:, None]
        a = np.degrees(np.arccos(np.clip(np.abs(n @ B), 0, 1)))
        m = np.where(valid, a - HALF, 1e9); best = np.minimum(best, m)
        covered |= valid & (a <= HALF - 2 * rd - 1e-6)
print(f"grid points {len(P)}, covering radius {rd:.4f} deg; covered {covered.sum()}; worst best-margin {best.max():.4f} deg "
      f"(needed <= {-2 * rd:.4f})")
okA = covered.all()
# (b) one mirror circle: the plane perpendicular to the 2-fold TWO[0]
M = TWO[0]; e1 = un(np.cross(M, [0.3, 0.5, 0.7])); e2 = np.cross(M, e1)
dl = 0.02; T = np.radians(np.arange(0, 360, dl)); Q = np.outer(np.cos(T), e1) + np.outer(np.sin(T), e2)
cov2 = np.zeros(len(Q), bool); best2 = np.full(len(Q), 1e9)
for g in ROT:
    Vg = Q @ g.T
    for A, B in AB:
        c = np.degrees(np.arccos(np.clip(Vg @ A, -1, 1)))
        if abs(abs((g @ M) @ A) - 1) < 1e-9: continue
        valid = (c >= 30 + dl) & (c <= 150 - dl)
        n = np.cross(Vg, A); n /= np.linalg.norm(n, axis=1)[:, None]
        a = np.degrees(np.arccos(np.clip(np.abs(n @ B), 0, 1)))
        best2 = np.minimum(best2, np.where(valid, a - HALF, 1e9)); cov2 |= valid & (a <= HALF - 2 * dl - 1e-6)
print(f"mirror circle: {len(Q)} points, step {dl} deg; covered {cov2.sum()}; worst best-margin {best2.max():.4f} deg")
# (c) exact, around each uncovered point of the scan
from fractions import Fraction as Fr
class Q5:
    """a + b sqrt5, a, b rational"""
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a, s.b = Fr(a), Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): return s + (-(o if isinstance(o, Q5) else Q5(o)))
    def __mul__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s): d = s.a * s.a - 5 * s.b * s.b; return Q5(s.a / d, -s.b / d)
    def __truediv__(s, o): o = o if isinstance(o, Q5) else Q5(o); return s * o.inv()
    def __eq__(s, o): o = o if isinstance(o, Q5) else Q5(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        if s.a == 0 and s.b == 0: return 0
        if s.a >= 0 and s.b >= 0: return 1
        if s.a <= 0 and s.b <= 0: return -1
        return (1 if s.a > 0 else -1) * (1 if s.a * s.a > 5 * s.b * s.b else -1)
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
PH = Q5(Fr(1, 2), Fr(1, 2)); H = Fr(1, 2)
def mat(rows): return [[x if isinstance(x, Q5) else Q5(x) for x in r] for r in rows]
def mm_(X, Y): return [[sum((X[i][k] * Y[k][j] for k in range(3)), Q5(0)) for j in range(3)] for i in range(3)]
def mv(X, v): return [sum((X[i][k] * v[k] for k in range(3)), Q5(0)) for i in range(3)]
def cross(u, v): return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
# generators, exact: cyclic permutation, half turn about z, 1/5 turn about (0, phi, 1): R = c I + s K + (1 - c) a a^T with
# c = cos 72 = (sqrt5 - 1)/4, s/|a| = 1/2 (sin 72 = sqrt(2 (5 + sqrt5))/4, |(0, phi, 1)| = sqrt((5 + sqrt5)/2)), a a^T / |a|^2
c72 = Q5(Fr(-1, 4), Fr(1, 4)); n2 = PH * PH + 1; ax = [Q5(0), PH, Q5(1)]
K = [[Q5(0), -ax[2], ax[1]], [ax[2], Q5(0), -ax[0]], [-ax[1], ax[0], Q5(0)]]
R5 = [[c72 * (1 if i == j else 0) + K[i][j] * H + (Q5(1) - c72) * ax[i] * ax[j] / n2 for j in range(3)] for i in range(3)]
gens = [mat([[0, 0, 1], [1, 0, 0], [0, 1, 0]]), mat([[-1, 0, 0], [0, -1, 0], [0, 0, 1]]), R5]
key_ = lambda X: tuple(x for r in X for x in r)
EG = [mat([[1, 0, 0], [0, 1, 0], [0, 0, 1]])]; seenG = {key_(EG[0])}; k = 0
while k < len(EG):
    for g in gens:
        h = mm_(g, EG[k])
        if key_(h) not in seenG: seenG.add(key_(h)); EG.append(h)
    k += 1
assert len(EG) == 60
assert np.abs(np.array([[float(x) for x in r] for r in R5]) - rotm((0, phi, 1), 2 * np.pi / 5)).max() < 1e-12
EGf = [np.array([[float(x) for x in r] for r in g]) for g in EG]
def exg(g):
    i = min(range(60), key=lambda i: np.abs(EGf[i] - g).max()); assert np.abs(EGf[i] - g).max() < 1e-9; return EG[i]
# exact unit 2-fold vectors: images of (1, 0, 0)
E2 = []
for g in EG:
    v = [g[0][0], g[1][0], g[2][0]]
    if all(any(not (a == b) for a, b in zip(v, w)) for w in E2): E2.append(v)
assert len(E2) == 30
E2f = np.array([[float(x) for x in v] for v in E2])
def ex2(v): i = int(np.argmin(np.abs(E2f - v).max(1))); assert np.abs(E2f[i] - v).max() < 1e-9; return E2[i]
c2 = PH * PH / (PH * PH + 1)
gaps = np.where(~cov2)[0]; okC = True; done = []
for i in gaps:
    w = Q[i]; j = np.argmax(np.abs(TWO @ w)); B0n = TWO[j] * np.sign(TWO[j] @ w)
    if any(np.abs(B0n - x).max() < 1e-9 for x in done): continue
    done.append(B0n)
    gap_deg = max(np.degrees(np.arccos(np.clip(Q[k] @ B0n, -1, 1))) for k in gaps if Q[k] @ B0n > 0.99)
    B0 = ex2(B0n); Mx = ex2(M); tg = cross(Mx, B0)                    # unit tangent of the circle at B0
    assert dot(B0, B0) == 1 and dot(tg, tg) == 1 and dot(Mx, B0) == 0
    e1p, e1m, n_ex = 0, 0, 0
    for gi, g in enumerate(ROT):
        G = exg(g)
        for A, B in AB:
            if abs(abs((g @ M) @ A) - 1) < 1e-9: continue
            ca = np.degrees(np.arccos(np.clip((g @ B0n) @ A, -1, 1)))
            if not (31 <= ca <= 149 and abs(ca - 90) > 1): continue
            Ax, Bx = ex2(A), ex2(B); n_ex += 1
            p0, p1 = cross(mv(G, B0), Ax), cross(mv(G, tg), Ax)          # v x A = p0 cos e + p1 sin e
            q = lambda x, y: dot(x, Bx) * dot(y, Bx) - c2 * dot(x, y)
            a, b, c = q(p0, p0), q(p0, p1), q(p1, p1)
            if a.sign() != 0 or b.sign() == 0: continue
            bf, cf = float(b), float(c)
            e1 = 90.0 if c.sign() >= 0 else float(np.degrees(np.arctan2(2 * abs(bf), -cf)))
            if b.sign() > 0: e1p = max(e1p, e1)
            else: e1m = max(e1m, e1)
    print(f"2-fold {np.round(B0n, 6)}: scan gap up to {gap_deg:.4f} deg; {n_ex} pairs in exact arithmetic; exact cover "
          f"0 < e < {e1p:.4f} deg and -{e1m:.4f} < e < 0 deg (sign of e along M x B0)")
    okC &= min(e1p, e1m) > gap_deg + 0.02
print("FINAL ok" if okA and okC else "FINAL FAILED")
