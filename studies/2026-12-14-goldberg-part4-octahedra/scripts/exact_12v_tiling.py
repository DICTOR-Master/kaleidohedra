"""Part IV (17 Dec 2026): the TILING by the trapezoidal honeycomb cell 12-V (parent of 8-XX), exact. Cell as in exact_xx.py: trapezoid
C = (-c, 1), B = (c, 1), G = (g, -1), H = (-g, -1), circumcentre A = (0, y0), y0 = (c^2 - g^2)/4, cap faces z = T + k (X - K).(A - K),
bottom z >= -B - k (X - K).(A - K). Layer 1: the trapezoids paired along CB into symmetric hexagons, lattice (c + g, +-2). Goldberg's
layer 2 has its hexagons at right angles; the caps meet face to face exactly when layer 2's corners are layer 1's circumcentres and
its circumcentres layer 1's corners, i.e. layer 2 = the Voronoi cells of layer 1's corners. The Voronoi cell of the corner (c, 1) has
corners (0, y0), (c+g, -y0), (c+g, 2+y0), (0, 2-y0): a trapezoid with parallel sides 2 - 2y0, 2 + 2y0 at distance c + g, congruent to
the cell's plan turned 90 degrees iff c + g = 2 (then y0 = (c - g)/2). DERIVED here; checked EXACTLY: for c + g = 2 the layer-2 cell
(the cell turned by -90 or +90 degrees about the z-axis, moved so that its circumcentre is a corner K of the layer-1 cell and raised
by T + B + k R^2) has a bottom face equal, corner for corner, to the layer-1 cell's top face at K, for all four corners; and for
c + g != 2 this fails (control). With equal caps the same holds layer after layer (and for unequal caps with alternate layers turned
over, as for 12-II). With Claude (Anthropic)."""
from fractions import Fraction as R
from exact_parts import polytope, faces, dot
from exact_xx import cell
def run(c, g, T, B, k):
    H, A, K = cell(c, g, T, B, k, k); V = polytope(H); F = faces(V, H)
    R2 = (A[0] - K[0][0]) ** 2 + (A[1] - K[0][1]) ** 2
    def face_at(Vs, Hs, top, Kc):          # the cap face containing the corner (Kc, height)
        z = T if top else -B
        for n, d in Hs:
            if (n[2] == 1) == top and n[2] != 0:
                f = frozenset(v for v in Vs if dot(n, v) == d)
                if (Kc[0], Kc[1], z) in f and len(f) >= 3: return f
    allok = True
    for Kc in K:
        top = face_at(V, H, True, Kc)
        hit = False
        for s in (1, -1):                   # turn by s * 90 degrees: (x, y) -> (-s y, s x)
            rot = lambda v: (-s * v[1], s * v[0], v[2])
            Ar = rot((A[0], A[1], 0)); sh = (Kc[0] - Ar[0], Kc[1] - Ar[1], T + B + k * R2)
            V2 = [tuple(a + b for a, b in zip(rot(v), sh)) for v in V]
            # the layer-2 cell's corner sitting over the layer-1 circumcentre A: its bottom face there
            H2 = []
            for n, d in H:
                n2 = rot(n); H2.append((n2, d + dot(n2, sh)))
            bot = None
            for n, d in H2:
                if n[2] == -1:
                    f = frozenset(v for v in V2 if dot(n, v) == d)
                    if (A[0], A[1], T + k * R2) in f: bot = f
            if bot is not None and bot == top: hit = True
        allok = allok and hit
    return allok
res = []
for c, g in [(R(3, 2), R(1, 2)), (R(5, 4), R(3, 4)), (R(7, 5), R(3, 5))]:
    ok = run(c, g, R(2), R(2), R(1, 3)) and run(c, g, R(3), R(3), R(2, 7))
    print(f'c + g = 2, (c, g) = ({c}, {g}): layer-2 bottoms = layer-1 tops at all four corners: {ok}'); res.append(ok)
for c, g in [(R(7, 4), R(2, 3)), (R(6, 5), R(1, 3))]:
    ok = run(c, g, R(2), R(2), R(1, 3))
    print(f'CONTROL c + g = {c + g} != 2, (c, g) = ({c}, {g}): match {ok} (must be False)'); res.append(not ok)
if all(res): print('FINAL ok (12-V tiles by Goldberg\'s layers exactly when c + g = 2 (height = median of the trapezoid); control fails as it must)')
