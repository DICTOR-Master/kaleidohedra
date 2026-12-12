# DICTO 12 Dec 2026 (his Zome pair, photos IMG_2812/2813): two heptahedra touching pentagon to pentagon, offset so that they share
# SIX balls (a hexagon of contact), one point up, one point down. Exact check in Q(sqrt5) for the five DICTO Heptahedra:
# second piece = point reflection of the first through m = midpoint of the two long-edge tips of a pentagon.
# Checks: (a) the 2 long-edge tips are corners of both; (b) piece 2's 2 hexagon corners = midpoints of piece 1's long edges, and vice versa (six balls in all);
# (c) coplanar pentagons, pieces on opposite sides (no overlap); (d) 2(m - c) is a step of the brick lattice L (c = hexagon centre).
# With Claude (Anthropic).
from fractions import Fraction as F
import itertools
class Q:  # a + b sqrt5
    def __init__(s, a, b=0): s.a, s.b = F(a), F(b)
    def __add__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a - o.a, s.b - o.b)
    def __mul__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __eq__(s, o): o = o if isinstance(o, Q) else Q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sgn(s):
        x, y = s.a, s.b  # sign of x + y sqrt5
        if y == 0: return (x > 0) - (x < 0)
        if x == 0: return (y > 0) - (y < 0)
        if (x > 0) == (y > 0): return 1 if x > 0 else -1
        t = x * x - 5 * y * y; return (1 if x > 0 else -1) * ((t > 0) - (t < 0))
P = Q(F(1, 2), F(1, 2))
V = lambda *c: tuple(c if isinstance(c[0], Q) else [Q(x) for x in c])
add = lambda u, v: tuple(a + b for a, b in zip(u, v)); sub = lambda u, v: tuple(a - b for a, b in zip(u, v))
sc = lambda k, u: tuple(k * a for a in u); dot = lambda u, v: sum((a * b for a, b in zip(u, v)), Q(0))
cross = lambda u, v: (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
# one centre tetrahedron (O, X, Y, Z) per solid, exact (D I C T O order); O = origin
Pi = P - 1
tets = {
 'dodecahedron': (V(0, 0, 0), V(Q(0), Q(0), Q(0)) , None, None),
}
# icosahedron: vertices (0, ±1, ±P) cyclic; face (0,1,P), (1,P,0), (P,0,1)... use face (0,1,P),(0,-1,P),(P,0,1)
ico = (V(Q(0), Q(1), P), V(Q(0), Q(-1), P), V(P, Q(0), Q(1)))
octa = (V(1, 0, 0), V(0, 1, 0), V(0, 0, 1))
tet = (V(1, 1, -1), V(1, -1, 1), V(-1, 1, 1))  # face of the tetrahedron (1,1,1)-type vertex set minus (-1,-1,-1)
cube = (V(0, 0, 1), V(1, 1, 1), V(-1, 1, 1))   # face centre, two corners of one edge (cube [-1,1]^3)
# dodecahedron: face centre direction (0, 1, P) normalised to the face plane; edge of that face: corners (0, 1/P, P) & (1, 1, 1)?
# face with centre along (0,1,P): its 5 corners are (±1,1,1)... use standard: corners (0, ±1/P, ±P), (±1/P, ±P, 0), (±P, 0, ±1/P), (±1,±1,±1)
D = [V(x, y, z) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
for s1 in (1, -1):
    for s2 in (1, -1):
        D += [V(Q(0), s1 * Pi, s2 * P), V(s1 * Pi, s2 * P, Q(0)), V(s2 * P, Q(0), s1 * Pi)]
for u in (V(Q(0), Q(1), P), V(Q(0), P, Q(1)), V(Q(1), Q(0), P), V(P, Q(1), Q(0))):
    dd = [dot(p, u) for p in D]; mx = max(dd, key=lambda q: float(q.a) + float(q.b) * 5 ** .5)
    face = [p for p, x in zip(D, dd) if x == mx]
    if len(face) == 5: break
assert len(face) == 5
fc = tuple(sum((p[i] for p in face), Q(0)) * Q(F(1, 5)) for i in range(3))
e2 = lambda p, q: dot(sub(p, q), sub(p, q))
emin = min((e2(p, q) for p, q in itertools.combinations(face, 2)), key=lambda q: float(q.a) + float(q.b) * 5 ** .5)
edge = next((p, q) for p, q in itertools.combinations(face, 2) if e2(p, q) == emin)
dodeca = (fc, edge[0], edge[1])
pieces = {'dodecahedron': dodeca, 'icosahedron': ico, 'cube': cube, 'tetrahedron': tet, 'octahedron': octa}
def piece(X, Y, Z):  # vertices of the cut tetrahedron (O kept, X, Y, Z cut at 1/3)
    O = V(0, 0, 0); T = [O, X, Y, Z]; pts = [O]
    for i in (1, 2, 3):
        for j in range(4):
            if j != i: pts.append(add(sc(Q(F(2, 3)), T[i]), sc(Q(F(1, 3)), T[j])))
    return pts
allok = True
for nm, (X, Y, Z) in pieces.items():
    A = piece(X, Y, Z)
    G, N = sc(Q(F(2, 3)), X), sc(Q(F(2, 3)), Y)          # long-edge tips of the pentagon in plane OXY
    m = sc(Q(F(1, 2)), add(G, N))
    B = [sub(sc(Q(2), m), p) for p in A]                 # point reflection through m
    shared = set(A) & set(B)
    L, M = sc(Q(F(1, 2)), G), sc(Q(F(1, 2)), N)          # midpoints of piece 1's long edges O-G, O-N
    H, K = add(sc(Q(F(2, 3)), X), sc(Q(F(1, 3)), Y)), add(sc(Q(F(1, 3)), X), sc(Q(F(2, 3)), Y))
    want = {G, N, L, M, H, K}
    n = cross(X, Y)                                      # plane OXY
    sA = {dot(p, n).sgn() for p in A}; sB = {dot(p, n).sgn() for p in B}
    opp = (sA <= {0, 1} and sB <= {0, -1}) or (sA <= {0, -1} and sB <= {0, 1})
    c = tuple(sum((p[i] for p in A[1:] if dot(sub(p, sc(Q(F(1,1)), X)), cross(sub(Y, X), sub(Z, X))).sgn() == 0), Q(0)) * Q(F(1, 6)) for i in range(3))
    shift = sc(Q(2), sub(m, c))
    inL = shift == sc(Q(F(-2, 3)), Z)
    Bapex = B[0]; LB, MB = sc(Q(F(1, 2)), add(Bapex, G)), sc(Q(F(1, 2)), add(Bapex, N))   # midpoints of piece 2's long edges
    four = (L in B and M in B and H in A and K in A and {LB, MB} == {H, K})
    shared = shared | {L, M, H, K} if four else shared
    ok = shared == want and four and opp and inL
    allok &= ok
    print(f"{nm}: corners of both: 2 tips; piece 2's hexagon corners at piece 1's long-edge midpoints and vice versa: {four}; six balls: {shared == want}; opposite sides: {opp}; 2(m - c) = -(2/3)Z (brick lattice step): {inL}")
    Bc = [sub(sc(Q(2), c), p) for p in A]                # control: turned through the hexagon centre (the brick pair)
    ctl = not (L in Bc and M in Bc)
    allok &= ctl
    print(f"   control (turned through the hexagon centre instead): six-ball contact absent: {ctl}")
print('FINAL ok' if allok else 'FINAL fail')
