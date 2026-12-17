"""Part IV, 8-I-1, 8-I-2, 8-I-s and their -0 forms (17 Dec 2026): Goldberg 1981 Section 2 and Fig. 1: "The inclined prism which has a
regular hexagon for its normal section can be divided by plane cuts into six congruent truncated prisms. The cutting plane is advanced
through the same distance along the axis between cuts, while the prism is rotated about the axis through 60 degrees. New eight-faced
space-fillers can be made of one, two or three segments: 8-I-1, 8-I-2; the third is the same as 8-I-s. If the lateral edges are
shortened so that the shortest edge is reduced to zero length, then one edge is eliminated: 8-I-1-0, 8-I-2-0." Table: 2060-(12)
(F8, 18 edges); 8-I-s-0: 2042-1(10) (17 edges).

EXACT in Q(sqrt3): the column over the regular hexagon of circumradius 1 (axis z); cut planes P_k: z = k d + t (u_k . (x, y)), u_k the
unit vector at 60k degrees, t = 1 and t = 1/2; the screw S (rotation by 60 degrees about the axis, translation d) is a symmetry of
the column carrying P_k onto P_{k+1}, so the segments between P_0 and P_j are congruent and fill the column, and columns fill space.
For j = 1, 2, 3: d above the critical value d*(j) = max_i t (u_0 - u_j) . v_i / j (every lateral edge positive) gives the formula
2060-(12); d = d*(j) (shortest edge zero) gives 2042-1(10); checked also: S carries the segment onto the next (corner sets), and its
volume is j d x hexagon area. FINDING: for two segments the shortest lateral edge occurs TWICE ((u_0 - u_2) points
between two corners), so reducing it to zero removes two edges and gives a HEPTAHEDRON, F7 E15 2032-(10), not an octahedron: Goldberg's
8-I-2-0 (text only, no table row) does not exist as an octahedron. FINAL ok only if all hold, with that heptahedron for j = 2. With Claude (Anthropic)."""
src = open(__file__.replace('exact_i_slices.py', 'exact_slice25_26.py')).read(); exec(src[:src.index('res = []')])
c60 = [(Q3(1), Z), (Q3(Fr(1, 2)), R), (Q3(Fr(-1, 2)), R), (Q3(-1), Z), (Q3(Fr(-1, 2)), -R), (Q3(Fr(1, 2)), -R)]   # u_k = v_k
area = Q3(0, Fr(3, 2))
lat = [((c60[i][0] + c60[(i + 1) % 6][0], c60[i][1] + c60[(i + 1) % 6][1], Z), Q3(Fr(3, 2))) for i in range(6)]  # (v_i + v_i+1).p <= 3/2
def seg(j, d, t):
    u0, uj = c60[0], c60[j % 6]
    H = lat + [((t * u0[0], t * u0[1], Q3(-1)), Z), ((-t * uj[0], -t * uj[1], Q3(1)), Q3(j) * d)]
    V = polytope(H); return V, faces(V, H)
def screw(p, d):   # rotation by 60 degrees about z, translation d
    c, s = Q3(Fr(1, 2)), R
    return (c * p[0] - s * p[1], s * p[0] + c * p[1], p[2] + d)
allok = True
for t in (Q3(1), Q3(Fr(1, 2))):
    for j in (1, 2, 3):
        dstar = max((t * ((c60[0][0] - c60[j][0]) * v[0] + (c60[0][1] - c60[j][1]) * v[1]) / j for v in c60), key=float)
        for d, want in ((dstar + Q3(Fr(1, 4)), 'F8 E18 2060-(12)'), (dstar, 'F7 E15 2032-(10)' if j == 2 else 'F8 E17 2042-1(10)')):
            V, F = seg(j, d, t); s = signature(V, F); vol = volume(V, F)
            # the next segment (between P_1 and P_{j+1}) is the screw image
            u1, uj1 = c60[1], c60[(j + 1) % 6]
            Hn = lat + [((t * u1[0], t * u1[1], Q3(-1)), -d), ((-t * uj1[0], -t * uj1[1], Q3(1)), Q3(j + 1) * d)]
            Vn = polytope(Hn)
            scr = {screw(p, d) for p in V} == set(Vn)
            ok = s == want and vol == area * Q3(j) * d and scr
            name = {1: '8-I-1', 2: '8-I-2', 3: '8-I-s'}[j] + ('-0' if d == dstar else '')
            print(f't = {t}, j = {j}, d = {d} (critical {dstar}): {name} {s} (want {want}); volume j d A {vol == area * Q3(j) * d}; '
                  f'screw onto the next {scr}{"  ok" if ok else "  FAIL"}')
            allok = allok and ok
print('FINAL ok (8-I-1, 8-I-2, 8-I-s and the -0 forms exact)' if allok else 'FINAL FAIL')
