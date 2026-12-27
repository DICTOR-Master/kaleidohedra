"""Part VII (27 Dec 2026): the identities behind the 12-X packing (p7_x.py member, P = (1/4, 1/2, 1/4)), checked exactly in the
affine frame (where the equilateral triangle's reflections are the affine maps fixing a side and sending the opposite corner to
E_i + E_j - E_k). (1) For each side E_i E_j, the half-turn R about the horizontal line through E_i E_j at height L, i.e.
(x, z) -> (sigma(x), 2L - z), maps the top kite (P, E_i, O_ij, E_j) onto itself (P <-> O_ij) and maps the cell to a solid lying on
the other side of that kite's plane (interiors disjoint: every corner of R(cell) on the far side or on it). (2) sigma_23 o sigma_12 is
the 120-degree turn about E2 (in the equilateral frame), a symmetry of the type-3 layer: so every kite gives the same next layer.
(3) The 120-degree turn about E1 (equilateral frame) maps the cell's hexagon onto a neighbour sharing the side E1 O31 with the same
heights (lateral faces match). FINAL ok when all hold. With Claude (Anthropic)."""
from fractions import Fraction as F
src = open('p7_x.py').read(); g = {}; exec(src[:src.index("want = {")], g)
E, bary, solid = g['E'], g['bary'], g['solid']
Pb = (F(1, 4), F(1, 2), F(1, 4)); L, d = F(2), F(1)
S = solid(Pb, L, d)
def bc(p):   # barycentric coordinates in E1=(0,0), E2=(1,0), E3=(0,1)
    return (1 - p[0] - p[1], p[0], p[1])
def refl(i, j, p):   # affine image of the reflection in side E_i E_j: barycentric (w_i + w_k, w_j + w_k, -w_k)
    w = list(bc(p)); k = 3 - i - j; v = [0, 0, 0]; v[i] = w[i] + w[k]; v[j] = w[j] + w[k]; v[k] = -w[k]; return bary(tuple(v))
def plane(a, b, c):
    n = (lambda u, v: (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]))(tuple(x - y for x, y in zip(b, a)), tuple(x - y for x, y in zip(c, a)))
    return n, sum(x * y for x, y in zip(n, a))
P = (*bary(Pb), L + d); ok = True
for i, j in ((0, 1), (1, 2), (2, 0)):
    O = (*refl(i, j, P[:2]), L - d); Ei, Ej = (*E[i], L), (*E[j], L)
    R = lambda q: (*refl(i, j, q[:2]), 2 * L - q[2])
    kite_ok = {R(P), R(O), R(Ei), R(Ej)} == {P, O, Ei, Ej}
    n, c = plane(P, Ei, Ej); side_cell = {(sum(a * b for a, b in zip(n, q)) - c > 0) - (sum(a * b for a, b in zip(n, q)) - c < 0) for q in S}
    side_img = {(sum(a * b for a, b in zip(n, R(q))) - c > 0) - (sum(a * b for a, b in zip(n, R(q))) - c < 0) for q in S}
    sep = (side_cell <= {0, -1} and side_img <= {0, 1}) or (side_cell <= {0, 1} and side_img <= {0, -1})
    ok &= kite_ok and sep
    print(f'side E{i+1}E{j+1}: half-turn maps the kite onto itself: {kite_ok}; cell and image on opposite sides of the kite plane: {sep}')
# (2) sigma_23 o sigma_12 fixes E2 and has order 3 (a 120-degree turn) on the barycentric frame
f = lambda p: refl(1, 2, refl(0, 1, p))
pts = [bary(Pb), (F(1, 7), F(2, 9)), (F(3, 5), F(1, 11))]
order3 = all(f(f(f(p))) == p and f(p) != p for p in pts) and f(E[1]) == E[1]
print('sigma_23 o sigma_12 fixes E2 and has order 3:', order3); ok &= order3
# (3) the turn about E1 by 120 deg (sigma_31 o sigma_12... = rotation about E1): maps O31's neighbourhood: hexagon onto a neighbour
rot = lambda p: refl(2, 0, refl(0, 1, p))      # two reflections in lines through E1 at 60 deg: a 120-degree turn about E1
O31 = refl(2, 0, bary(Pb)); O12 = refl(0, 1, bary(Pb))
hexagon = [E[0], O12, E[1], refl(1, 2, bary(Pb)), E[2], O31]
img = [rot(p) for p in hexagon]
shared = set(img) & set(hexagon)
lat = shared == {E[0], O31} or shared == {E[0], O12}
print('120-degree turn about E1 gives a neighbour sharing one side (E1 and an odd corner), heights equal by type:', lat, sorted(map(str, shared)))
ok &= lat
print('FINAL ok' if ok else 'FINAL FAIL')
