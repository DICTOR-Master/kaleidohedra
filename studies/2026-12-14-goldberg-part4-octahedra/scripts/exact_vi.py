"""Part IV, 8-VI (17 Dec 2026): Goldberg 1981 (octahedra), Section 4 and Fig. 3, the gabled rhombohedron: a plane slab of congruent
rhombohedra, one surface grooved into a washboard so that every rhombohedron is modified in the same way, the other surface likewise
in the other direction; "other identical layers ... can be adjoined by overturning the layers and orienting them so that the
congruent surfaces match each other". Table: F58, 18 edges, 440-(12).

Reading (lattice coordinates (u, v, w) of the rhombohedral cell x = u a + v b + w c, slab 0 <= w <= 1 before grooving; T the tent
T(s) = min(2s, 2 - 2s) on [0, 1], continued with period 1): the piece is
    0 <= u <= 1,  0 <= v <= 1,  -e2 T(v) <= w <= 1 + e1 T(u)          (ridge heights e1, e2 > 0),
convex (each surface is a min / max of two planes). Its translates by a and b fill the grooved slab
    L = { -e2 T(v) <= w <= 1 + e1 T(u) }.
The top surface S: w = 1 + e1 T(u) is a cylinder along b over a zigzag of two alternating segment vectors; such a zigzag is carried
onto itself by the half-turn about the midpoint of any segment. So the half-turn R about the line through the midpoint of a top
strip, parallel to b, carries S onto S and the slab below S onto a congruent slab above S (pieces directly congruent: R is a
rotation). Repeating with the bottom surface gives every layer: a tiling of space by congruent copies of the piece.

EXACT (Fractions) for the rhombohedra a = (k, 1, 1), b = (1, k, 1), c = (1, 1, k), k = 0 (60 degrees), 2, 3, -1/2, and ridge heights
(e1, e2) = (1/3, 1/3), (1/2, 1/5), (1, 2): the piece's formula; volume = det(a, b, c) (1 + e1/2 + e2/2); R carries every vertex of the
top zigzag (u = -1 .. 2 by halves) onto S; the centre of the piece goes to the far side of S. CONTROL (must fail for oblique
cells): the half-turn about the ridge line u = 1/2 does not carry S onto S. FINAL ok only if every check passes and the formula
is Goldberg's 440-(12). With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature, dot, det3

def T(s):
    s = s - (s.numerator // s.denominator)
    return min(2 * s, 2 - 2 * s)

def pieceH(e1, e2):
    one, zero = R(1), R(0)
    return [((-one, zero, zero), zero), ((one, zero, zero), one), ((zero, -one, zero), zero), ((zero, one, zero), one),
            ((-2 * e1, zero, one), one), ((2 * e1, zero, one), 1 + 2 * e1),          # w <= 1 + 2 e1 u, w <= 1 + 2 e1 (1 - u)
            ((zero, -2 * e2, -one), zero), ((zero, 2 * e2, -one), 2 * e2)]           # w >= -2 e2 v, w >= -2 e2 (1 - v)

def solve_lat(M, y):   # lattice coordinates of the real point y (M columns a, b, c)
    a, b, c = M; D = det3(a, b, c)
    return (det3(y, b, c) / D, det3(a, y, c) / D, det3(a, b, y) / D)

def real(M, x): return tuple(x[0] * M[0][i] + x[1] * M[1][i] + x[2] * M[2][i] for i in range(3))

def half_turn(m, d, y):   # half-turn about the line through m with direction d
    z = tuple(y[i] - m[i] for i in range(3)); t = dot(z, d) / dot(d, d)
    return tuple(m[i] + 2 * t * d[i] - z[i] for i in range(3))

def on_top(x, e1): return x[2] == 1 + e1 * T(x[0])

allok = True; forms = set()
for k in (R(0), R(2), R(3), R(-1, 2)):
    a, b, c = (k, R(1), R(1)), (R(1), k, R(1)), (R(1), R(1), k); M = (a, b, c); D = det3(a, b, c)
    for e1, e2 in ((R(1, 3), R(1, 3)), (R(1, 2), R(1, 5)), (R(1), R(2))):
        H = pieceH(e1, e2); V = polytope(H); F = faces(V, H); s = signature(V, F); forms.add(s)
        vol_ok = volume(V, F) == 1 + e1 / 2 + e2 / 2              # lattice units; times |det(a, b, c)| in space
        m = real(M, (R(1, 4), R(0), 1 + e1 / 2))                     # midpoint of the top strip 0 <= u <= 1/2
        zig = [real(M, (R(j, 2), R(0), 1 + e1 * T(R(j, 2)))) for j in range(-2, 5)]
        maps = all(on_top(solve_lat(M, half_turn(m, b, y)), e1) for y in zig)
        g = tuple(sum(v[i] for v in V) / len(V) for i in range(3))   # a point inside the piece (vertex mean)
        gx = solve_lat(M, half_turn(m, b, real(M, g)))
        side = g[2] < 1 + e1 * T(g[0]) and gx[2] > 1 + e1 * T(gx[0])
        mr = real(M, (R(1, 2), R(0), 1 + e1))                         # CONTROL: the ridge line
        ctrl = all(on_top(solve_lat(M, half_turn(mr, b, y)), e1) for y in zig)
        print(f'k = {k}, e1 = {e1}, e2 = {e2}: {s}; volume ok {vol_ok}; half-turn carries S onto S {maps}; '
              f'swaps the sides {side}; control (about the ridge) carries S onto S: {ctrl}')
        allok = allok and vol_ok and maps and side and not ctrl
print('formulas:', sorted(forms), '(Goldberg 8-VI: F8 E18 440-(12))')
allok = allok and forms == {'F8 E18 440-(12)'}
print('FINAL ok (8-VI: the gabled rhombohedron fills space by congruent copies, layers turned by half-turns)' if allok else 'FINAL FAIL')
