"""Part IV, 8-XXVII-0 (17 Dec 2026): Goldberg 1981 Section 7, "Modification of six 7-XXIX makes a hexagonal prism composed of six
8-XXVII. The removal of the bottom prism makes 8-XXVII-0" (table: F206, 15 edges, 224-36, "bottom of 8-XXVII removed to eliminate
two edges"). EXACT in Q(sqrt3), with the 7-XXIX of exact_slice25_26.py (triangular prism of circumradius 1, -1 <= z <= 1, parameter f):
8-XXVII = 7-XXIX cut by the regular hexagon of inradius 1/2 (the triangle's corners cut off at a third); its six images under the
3-fold rotation about the axis and the half-turn h about the x-axis fill the hexagonal prism (volume 6 x). Checks: the piece A has
formula 341-1(10) (8-XXVII); its corners' lowest heights are -1 and -1 + p: below -1 + p it is the prism over its bottom face; its top
is below 1 - p (so the h-images do not reach below -1 + p): the slab -1 <= z <= -1 + p of the hexagonal prism consists of the bottom
prisms of A and its two rotations (volume 3 x = hexagon area x p), and the slab 1 - p <= z <= 1 of the h-images' prisms. Removing both
slabs leaves a hexagonal prism of height 2 - 2p filled by A0 = A minus its bottom prism and its five images, all congruent (rotations,
h). FINAL ok only if A0 has 224-36 (Goldberg's 8-XXVII-0) and every check holds, for f = 1/5, 1/4, 3/10. With Claude (Anthropic)."""
src = open(__file__.replace('exact_xxvii0.py', 'exact_slice25_26.py')).read(); exec(src[:src.index('res = []')])
hexH = [((Q3(1), Z, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), R, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), -R, Z), Q3(Fr(1, 2)))]
hexarea = Q3(0, Fr(1, 2))          # regular hexagon of inradius 1/2: 2 sqrt3 r^2
allok = True
for f in (Fr(1, 5), Fr(1, 4), Fr(3, 10)):
    H27 = hull_H(corners(Q3(f), 3)) + hexH; V = polytope(H27); F = faces(V, H27); volA = volume(V, F)
    zs = sorted({v[2] for v in V}, key=float); p = zs[1] - zs[0]
    s27 = signature(V, F); full = volA * 6 == hexarea * 2
    Hs = H27 + [((Z, Z, Q3(1)), zs[1])]; Vs = polytope(Hs); Fs = faces(Vs, Hs); vslab = volume(Vs, Fs)
    base = [v for v in V if v[2] == zs[0]]
    prism = sorted(Vs, key=lambda v: (float(v[0]), float(v[1]), float(v[2]))) and \
        {(v[0], v[1]) for v in Vs if v[2] == zs[1]} == {(v[0], v[1]) for v in base} and len(Vs) == 2 * len(base)
    slab_ok = vslab * 3 == hexarea * p and zs[0] == Q3(-1)
    top_ok = zs[-1] <= Q3(1) - p
    H0 = H27 + [((Z, Z, Q3(-1)), -zs[1])]; V0 = polytope(H0); F0 = faces(V0, H0); vol0 = volume(V0, F0); s0 = signature(V0, F0)
    short_ok = vol0 * 6 == hexarea * (2 - 2 * p)
    ok = s27 == 'F8 E17 341-1(10)' and full and prism and slab_ok and top_ok and short_ok and s0 == 'F8 E15 224-36'
    print(f'f = {f}: 8-XXVII {s27}, six fill the prism {full}; bottom prism height p = {p}, a prism over the bottom face {prism}, '
          f'three fill the slab {slab_ok}; top at {zs[-1]} <= 1 - p {top_ok}; A0 {s0}, six fill the prism of height 2 - 2p {short_ok}'
          f'{"  ok" if ok else "  FAIL"}')
    allok = allok and ok
print('FINAL ok (8-XXVII-0 exact: the end slabs are the end prisms of one class)' if allok else 'FINAL FAIL')
