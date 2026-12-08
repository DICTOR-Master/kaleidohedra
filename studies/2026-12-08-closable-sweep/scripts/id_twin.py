"""ID x TWIN (Concordance grid, icosidodecahedron row, TWIN column "33 (?)"): the exact Galois-conjugate test used for the
rhombic triacontahedron (studies 2026-11-21-gap-study, 2026-11-21-twin-rule-check), applied to the two golden-or-regular cuts
of the icosidodecahedron (#89 Theorem 2: Greater = Zefiro's regular-decagon stage, Lesser = regular-hexagon stage).
Built exactly in Q(sqrt5): the icosidodecahedron of edge 1, every corner cut at depth x along its edges.
Field of the solid and of both depths: Q(sqrt5); its only non-trivial automorphism sigma: sqrt5 -> -sqrt5.
Twins (Double Vision convention): sigma carries one cut's depth to the other's and the image is a real cut (0 < x < 1/2).
Controls: the icosahedron (#88: no twins, conjugates over-cut) and the cube (#88: twins under sqrt2 -> -sqrt2) by the same test."""
import itertools, sys, os
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from q5 import Q5, PHI, S5, sub, add, scl, dot
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)
half = Fr(1, 2)

# icosidodecahedron, edge 1: (0, 0, +-phi) cyclic and (+-1/2, +-phi/2, +-phi^2/2) cyclic
V = []
for k in range(3):
    for s in (1, -1):
        p = [Q5(0)] * 3; p[k] = PHI * s; V.append(tuple(p))
for sg in itertools.product((1, -1), repeat=3):
    base = (Q5(half) * sg[0], PHI * half * sg[1], PHI * PHI * half * sg[2])
    for k in range(3): V.append(tuple(base[(i - k) % 3] for i in range(3)))
V = list(dict.fromkeys(V))
d2 = lambda u, v: dot(sub(u, v), sub(u, v))
E = [(i, j) for i, j in itertools.combinations(range(len(V)), 2) if d2(V[i], V[j]) == Q5(1)]
chk(f'icosidodecahedron: {len(V)} corners, {len(E)} unit edges', len(V) == 30 and len(E) == 60)
nb = {i: [j for a, b in E for j in ((b,) if a == i else (a,) if b == i else ())] for i in range(len(V))}

def cut_sides(x):
    """at corner 0: cut points at depth x on its 4 edges; returns the sides of the new triangle-face and pentagon-face polygons"""
    c = 0; P = {j: add(V[c], scl(x, sub(V[j], V[c]))) for j in nb[c]}
    # the corner's faces: consecutive neighbours j, k with |V_j - V_k| = 1 lie on a triangle, else (|.| = phi) on a pentagon
    tri, pen = set(), set()
    for j, k in itertools.combinations(nb[c], 2):
        dd = d2(V[j], V[k]); s2 = d2(P[j], P[k])
        if dd == Q5(1): tri.add(s2)
        elif dd == PHI * PHI: pen.add(s2)
    return tri, pen, (Q5(1) - 2 * x) * (Q5(1) - 2 * x)

def twin_test(name, xg, xl, conj, valid):
    sg, sl = conj(xg), conj(xl)
    swaps = (sg == xl and sl == xg)
    print(f'  {name}: greater x = {xg}, lesser x = {xl}; sigma(greater) = {sg} (~{float(sg):.6f}, real cut: {valid(sg)}), '
          f'sigma(lesser) = {sl} (~{float(sl):.6f}, real cut: {valid(sl)}); sigma swaps the cuts: {swaps}')
    return swaps

xG = Q5(1) / (Q5(2) + PHI)      # pentagon -> regular decagon: 1 - 2x = phi x
xL = Q5(Fr(1, 3))               # triangle -> regular hexagon: 1 - 2x = x
for nm, x, want in (('Greater (regular decagons, golden hexagons)', xG, 'dec'), ('Lesser (regular hexagons, golden decagons)', xL, 'hex')):
    tri, pen, long2 = cut_sides(x)
    t2, p2 = tri.pop(), pen.pop()           # squared corner sides on the triangle and the pentagon
    if want == 'dec': ok = p2 == long2 and long2 == PHI * PHI * t2     # decagon regular, hexagon sides in ratio phi
    else: ok = t2 == long2 and p2 == PHI * PHI * long2                  # hexagon regular, decagon sides in ratio phi
    chk(f'{nm}: x = {x}; built exactly: triangle corner side^2 {t2}, pentagon corner side^2 {p2}, long side^2 {long2}', ok)
chk('both depths are real cuts (0 < x < 1/2)', all(Q5(0) < x < Q5(half) for x in (xG, xL)))
conj5 = lambda q: q.conj()
valid = lambda x: Q5(0) < x < Q5(half)
tw = twin_test('icosidodecahedron', xG, xL, conj5, valid)
chk('icosidodecahedron: sigma(Lesser) = 1/3 is the Lesser cut itself (rational), sigma(Greater) = 1/(2 - 1/phi) over-cuts (x > 1/2): NO twin', not tw and conj5(xL) == xL and not valid(conj5(xG)))
# controls (#88 formula x1 = phi/(k + 2 phi), x2 = 1/(phi k + 2), k = corner-side factor)
xi1, xi2 = PHI / (Q5(1) + 2 * PHI), Q5(1) / (PHI + 2)
chk('control (must show no twin): icosahedron, k = 1', not twin_test('icosahedron', xi1, xi2, conj5, valid))
import sympy as sp
r2, r5 = sp.sqrt(2), sp.sqrt(5); ph = (1 + r5) / 2
c1, c2 = ph / (r2 + 2 * ph), 1 / (ph * r2 + 2)
sw = [(e2, e5) for e2 in (1, -1) for e5 in (1, -1)
      if sp.simplify(c1.subs({r2: e2 * r2, r5: e5 * r5}, simultaneous=True) - c2) == 0
      and sp.simplify(c2.subs({r2: e2 * r2, r5: e5 * r5}, simultaneous=True) - c1) == 0]
print(f'  cube (k = sqrt2): automorphisms (sign of sqrt2, sign of sqrt5) swapping the two cuts: {sw}')
chk('control (must show a twin): cube, k = sqrt2: some automorphism swaps the two golden cuts (#88)', len(sw) > 0)
print('RESULT: the icosidodecahedron\'s two golden-or-regular cuts are not Galois twins; the TWIN cell reads "none" (exact).')
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
