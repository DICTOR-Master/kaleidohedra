# DICTO's diagonal quarters of the regular hexagonal prism (29 Dec 2026): the two-plane slicing of the float pilot, exact.
# Purpose: the pilot (float) cut the prism by two planes through a horizontal axis through the centre, tilted +-phi, and
# met four equal volumes in two shapes. Here the same exactly: (i) axis through two corners, in Q(sqrt2, sqrt3);
# (ii) axis through two edge midpoints, where the equal-volume position is the root of a cubic, bracketed between
# rationals with the formulas constant across the bracket; (iii) how the 26 Dec build of 8-XXX sits in ONE prism of
# length L. The planes stretch with the prism, so volumes ratios and formulas hold for every height; half-height H = 1.
import sys
from hexquarter_lib import *

out = []
def P(*a):
    s = ' '.join(str(x) for x in a); print(s); out.append(s)

# ---------- (i) axis x (through corners): planes z = +-(H/Y) y ----------
R2 = q3(2)
def L2(x): return Ext(x if isinstance(x, Ext) else q3(x), ZERO, R2)        # lift to Q(sqrt2, sqrt3)
one, s2 = L2(1), L2(S)
SQ6 = Ext(ZERO, R3, R2)                                                    # sqrt6 = sqrt2 * sqrt3
H = one; z0 = one * 0
V = L2(R3) * 3 * H                                                         # 3 sqrt3 H
def pieces(Y, one, s, H):
    z = one * 0
    K = prism_hs(H, one, s)
    top = Poly(K + [cut((z, -H, Y)), cut((z, H, Y))])                      # Y z >= H |y|
    side = Poly(K + [cut((z, H, -Y)), cut((z, H, Y))])                     # H y >= Y |z|
    return top, side
Y = (L2(R3) * 2 - SQ6) * 3 / 4
P('(i) axis through two corners, planes z = +-(H/Y) y, Y = (3/4)(2 sqrt3 - sqrt6) = %.6f (meets the end face at y = +-Y)' % float(Y))
P('    2Y^2 - 6 sqrt3 Y + 27/4 = 0:', (Y * Y * 2 - L2(R3) * Y * 6 + L2(Fr(27, 4))).sign() == 0, '; 0 < Y < sqrt3/2:', Y.sign() > 0 and (s2 - Y).sign() > 0)
top, side = pieces(Y, one, s2, H)
vt, vs = top.volume(), side.volume()
P('    end piece  :', top.summary(), ' volume = V/4:', vt == V / 4)
P('    side piece :', side.summary(), ' volume = V/4:', vs == V / 4)
assert vt == V / 4 and vs == V / 4 and top.code() != side.code()
# uniqueness: the end piece grows with Y; at Y = sqrt3/2 (planes through the end corners) it is already larger than V/4,
# and for larger Y the planes leave through the lateral faces, where the end piece is larger still.
tq, sq = pieces(S, ONE, S, ONE)
P('    control (must fail): Y = sqrt3/2: end piece volume = V/4:', tq.volume() == 3 * R3 / 4, '; larger:', (tq.volume() - 3 * R3 / 4).sign() > 0)
assert (tq.volume() - 3 * R3 / 4).sign() > 0
P('    four equal volumes, two shapes (formulas differ), so NOT four congruent pieces.')

# ---------- (ii) axis y (through edge midpoints): planes z = +-(H/X) x ----------
def pieces2(X):
    K = prism_hs(ONE)
    top = Poly(K + [cut((-ONE, ZERO, X)), cut((ONE, ZERO, X))])            # X z >= H |x|
    side = Poly(K + [cut((ONE, ZERO, -X)), cut((ONE, ZERO, X))])           # H x >= X |z|
    return top, side
f = lambda d: 16 * d ** 3 - 24 * d ** 2 - 6 * d + 3
lo, hi = Fr(1, 4), Fr(3, 10)
assert f(lo) > 0 > f(hi)
while hi - lo > Fr(1, 10 ** 6):
    mid = (lo + hi) / 2
    if f(mid) > 0: lo = mid
    else: hi = mid
X1, X2 = q3(Fr(1, 2) + lo), q3(Fr(1, 2) + hi)
t1, s1 = pieces2(X1); t2, sd2 = pieces2(X2)
V4 = 3 * R3 / 4
P('(ii) axis through two edge midpoints, planes z = +-(H/X) x, X = 1/2 + d, 16 d^3 - 24 d^2 - 6 d + 3 = 0, d in (%s, %s), X = %.6f' % (lo, hi, float(X1)))
P('    end piece  at X1, X2:', t1.summary(), '|', t2.summary(), ' volume - V/4 changes sign:', (t1.volume() - V4).sign(), (t2.volume() - V4).sign())
P('    side piece at X1, X2:', s1.summary(), '|', sd2.summary(), ' volume - V/4 changes sign:', (s1.volume() - V4).sign(), (sd2.volume() - V4).sign())
assert (t1.volume() - V4).sign() < 0 < (t2.volume() - V4).sign() and t1.summary() == t2.summary() and s1.summary() == sd2.summary()
assert t1.code() != s1.code()
ta, sa = pieces2(q3(Fr(1, 2))); tb, sb = pieces2(q3(1))
P('    control: at X = 1/2 and X = 1 (planes through end corners) end piece volume - V/4:', (ta.volume() - V4).sign(), (tb.volume() - V4).sign(), '(must be -1, +1: one root, inside 1/2 < X < 1, where no corner is met)')
assert (ta.volume() - V4).sign() < 0 < (tb.volume() - V4).sign()
P('    four equal volumes at the root, two shapes (formulas differ), so NOT four congruent pieces.')

# ---------- (iii) the 26 Dec build of 8-XXX inside ONE prism of length L ----------
# column along x, hexagon corners (y, z) = (0, +-1), (+-sqrt3/2, +-1/2); P = {0 <= x <= L, y >= 0, z <= min(m(x - L/4), m(3L/4 - x))}
Z = ZERO; half = ONE / 2
def col(L, sy, extra):
    """half column sy*y >= 0, 0 <= x <= L, with further half-spaces."""
    return Poly([((ONE, Z, Z), L), ((-ONE, Z, Z), Z), ((Z, -sy, Z), Z), ((Z, sy, Z), S), ((Z, sy * half, S), S), ((Z, sy * half, -S), S)] + extra)
for L, k in [(q3(3), q3(Fr(3, 4))), (q3(2), q3(Fr(3, 5))), (q3(5), q3(Fr(9, 10)))]:
    m = 4 * k / L
    VL = (3 * R3 / 2) * L
    under = [((-m, Z, ONE), -m * L / 4), ((m, Z, ONE), 3 * m * L / 4)]
    Pc = col(L, ONE, under)                                                                # the piece, y >= 0
    Pm = col(L, -ONE, under)                                                               # its mirror, y <= 0
    ends = [col(L, sy, e) for sy in (ONE, -ONE) for e in (
        [((ONE, Z, Z), L / 2), ((m, Z, -ONE), m * L / 4)],                                 # x <= L/2, z >= m(x - L/4)
        [((-ONE, Z, Z), -L / 2), ((-m, Z, -ONE), -3 * m * L / 4)])]                        # x >= L/2, z >= m(3L/4 - x)
    tot = Pc.volume() + Pm.volume() + ends[0].volume() + ends[1].volume() + ends[2].volume() + ends[3].volume()
    P('(iii) L = %s, ridge height %s: piece %s, mirror %s, volumes V/4: %s %s; four end pieces %s, each V/8: %s; sum = V: %s'
      % (L.a, k.a, Pc.summary(), Pm.summary(), Pc.volume() == VL / 4, Pm.volume() == VL / 4,
         sorted(set(e.summary() for e in ends)), all(e.volume() == VL / 8 for e in ends), tot == VL))
    assert Pc.code() == '3113-(12)' and Pc.volume() == VL / 4 and all(e.volume() == VL / 8 for e in ends) and tot == VL
P('    one prism of length L holds two whole copies of 8-XXX and four half copies (the two turned copies are cut by the ends).')
P('FINAL ok')
if len(sys.argv) > 1: open(sys.argv[1], 'w').write('\n'.join(out) + '\n')
