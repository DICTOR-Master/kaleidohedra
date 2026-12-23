"""Part VI (23 Dec 2026): 10-II as two opposite-hand 7-XIII. Purpose: decide Goldberg's second description of the
ten-of-diamonds exactly. (1) Count: the ten-of-diamonds 28-404 has eight triangles; a convex split into two convex
pieces is by a plane and splits at most two faces when each piece keeps seven faces, so the two pieces carry at least
six triangles; 7-XIII (F36, 13 edges) is 52-26 with two triangles, so two copies carry four: impossible for every member.
(2) The mirror halves of the general ten-of-diamonds (a, b, h) are checked against 7-XIII-0 (F44, 11 edges) for every
member (H, s): face-vertex formula and a metric match of the six corners (exact, sympy). With Claude (Anthropic)."""
import itertools, sys
import sympy as sp
from fractions import Fraction as R
sys.path.insert(0, '.')
from exact_cuts import hullH, piece, signature
a, b, h, H, s = sp.symbols('a b h H s', positive=True)
def half_tod(A, B, Hh): return [(A, 0, 0), (0, B, 0), (0, -B, 0), (0, A, Hh), (0, -A, Hh), (B, 0, Hh)]
def x13_0(Hv, sv):  # hexagonal frame (e1, e2 at 60 degrees) written in orthonormal coordinates
    e1 = (1, 0); e2 = (sp.Rational(1, 2), sp.sqrt(3) / 2)
    hx = lambda u, v, z: (u * e1[0] + v * e2[0], u * e1[1] + v * e2[1], z)
    return [hx(0, 0, Hv + sv), hx(0, 0, -Hv), hx(0, 1, Hv), hx(-1, 1, Hv - sv), hx(-1, 1, 0), hx(-1, 0, Hv)]
def sig(P):
    V, F = piece(hullH([tuple(R(x) for x in p) for p in P])); return signature(V, F), V, F
# formulas at sample members (rational corners only for the hull; 7-XIII-0 in its integer hexagonal frame)
s_tod = sig(half_tod(1, R(1, 2), 1))[0]
x0 = [(0, 0, 3), (0, 0, -2), (0, 1, 2), (-1, 1, 1), (-1, 1, 0), (-1, 0, 2)]   # H = 2, s = 1 (affine image keeps the formula)
s_x0 = sig(x0)[0]
print('mirror half of the ten-of-diamonds:', s_tod, '| 7-XIII-0 (H=2, s=1):', s_x0)
d2 = lambda p, q: sp.expand(sum((sp.sympify(x) - sp.sympify(y)) ** 2 for x, y in zip(p, q)))
T = half_tod(a, b, h); X = x13_0(H, s)
sols = set()
for perm in itertools.permutations(range(6)):
    eqs = [d2(T[i], T[j]) - d2(X[perm[i]], X[perm[j]]) for i, j in itertools.combinations(range(6), 2)]
    eqs = [e for e in eqs if e != 0]
    try: S = sp.solve(eqs, [a, b, h, H, s], dict=True)
    except Exception: S = []
    for so in S:
        if all(k in so for k in (a, b, h, H, s)) and all(sp.simplify(v).is_positive for v in so.values()):
            sols.add(tuple(sp.nsimplify(so[k]) for k in (a, b, h, H, s)))
print('metric matches (a, b, h, H, s):', sorted(sols) if sols else 'none')
print('FINAL ok' if s_tod == s_x0 else 'FINAL formulas differ', '| congruent members:', len(sols))
