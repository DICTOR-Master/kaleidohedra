"""Part IV (17 Dec 2026): EXACT check of the joins 8-XXI and 8-XXI-1 (Goldberg Section 6: "Two seven-faced space-fillers of type
7-XXVII of different heights can be combined to make 8-XXI ... The insertion of prisms make 8-XXI-1"). 7-XXVII (Part III): 8 pieces of
the prism over the square |x| + |y| <= 1, z in [-H, H]; four have a quadrilateral at the bottom (pinwheel W), four at the top. Found
here: the top pinwheel is the MIRROR of W, so two such prisms stacked do not meet quad to quad; a prism over the mirrored pieces does.
Column: ordinary prism (height 2 H1), mirrored prism (height 2 H2), ordinary, mirrored, ...: at every interface the quads coincide, each
piece is fused with the one across its quad, and every piece is used once. J = (ordinary piece, quad on top) + (mirrored piece above,
quad below); J' = the same with the roles of ordinary and mirrored exchanged = the reflection of J in a horizontal plane. Exact
(Fractions): J convex (hull volume = sum), formula F8 E14 125-44 = Goldberg's 8-XXI for H1 != H2 (for H1 = H2: CHECK printed);
with a prism of height t over the quad inserted, F8 E16 1052-28 = Goldberg's 8-XXI-1; chirality of J by exact symmetry search (if J
is achiral, J' is a rotated copy and the column is made of one piece up to rotation). With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
from fractions import Fraction as Fr
import itertools
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hull_H(P):
    out = set()
    for a, b, c in itertools.combinations(P, 3):
        n = cross(tuple(x - y for x, y in zip(b, a)), tuple(x - y for x, y in zip(c, a)))
        if not any(n): continue
        d = dot(n, a); s = {(dot(n, p) > d) - (dot(n, p) < d) for p in P} - {0}
        if s == {1}: n, d = tuple(-x for x in n), -d
        if len(s) <= 1: out.add((n, d))
    return list(out)
def vol_of(P): H = hull_H(P); V = polytope(H); F = faces(V, H); return V, F, volume(V, F)
def piece(f): return [(Fr(1) - f, f, Fr(-1)), (f, f - 1, Fr(-1)), (Fr(0), Fr(0), Fr(0)), (Fr(1), Fr(0), Fr(0)), (Fr(1) - f, -f, Fr(1)), (Fr(1), Fr(0), Fr(-1)), (Fr(0), Fr(0), Fr(-1))]
def chiral(V):
    n = len(V); D = [[sum((a - b) ** 2 for a, b in zip(V[i], V[j])) for j in range(n)] for i in range(n)]; isos = []
    def bt(m):
        if len(m) == n: isos.append(m); return
        i = len(m)
        for j in range(n):
            if j not in m and all(D[i][k] == D[j][m[k]] for k in range(i)): bt(m + [j])
    bt([])
    base = [k for k in range(1, n) if True][:0]
    # pick three corner differences that are independent
    for i, j, k in itertools.combinations(range(1, n), 3):
        d0 = det3(*[tuple(V[q][c] - V[0][c] for c in range(3)) for q in (i, j, k)])
        if d0 != 0: break
    signs = {det3(*[tuple(V[m[q]][c] - V[m[0]][c] for c in range(3)) for q in (i, j, k)]) / d0 for m in isos}
    return -1 not in signs, len(isos)
res = []
for f in (Fr(1, 4), Fr(1, 3)):
    P = piece(f)
    for H1, H2, t in [(Fr(1, 2), Fr(1), Fr(1, 3)), (Fr(1), Fr(1, 3), Fr(1)), (Fr(1, 2), Fr(1, 2), Fr(1, 2))]:
        L = [(x, -y, -z * H1 - H1) for x, y, z in P]                 # half-turn about the x axis (quad on top), top at z = 0
        U = [(x, -y, z * H2 + H2) for x, y, z in P]                  # mirror y -> -y of the ordinary piece (quad at bottom), bottom at 0
        qL = sorted((x, y) for x, y, z in L if z == 0); qU = sorted((x, y) for x, y, z in U if z == 0)
        vL, vU = vol_of(L)[2], vol_of(U)[2]
        VJ, FJ, vJ = vol_of(L + U); sJ = signature(VJ, FJ)
        U1 = [(x, y, z + t) for x, y, z in U]; quadprism = [(x, y, z) for x, y in qL for z in (Fr(0), t)]
        VJ1, FJ1, vJ1 = vol_of(L + U1); sJ1 = signature(VJ1, FJ1)
        ch, nsym = chiral(VJ)
        okJ = qL == qU and vJ == vL + vU and vJ1 == vL + vU + vol_of(quadprism)[2]
        okS = (sJ == 'F8 E14 125-44') if H1 != H2 else True
        ok = okJ and okS and sJ1 == 'F8 E16 1052-28'
        res.append(ok)
        print(f'f {f}, H1 {H1}, H2 {H2}, t {t}: quads coincide {qL == qU}; J convex {vJ == vL + vU}, {sJ}{"" if H1 != H2 else " (equal heights: CHECK)"}; '
              f'J1 convex {vJ1 == vL + vU + vol_of(quadprism)[2]}, {sJ1}; J {"achiral" if not ch else "CHIRAL"} ({nsym} symmetries)  {"ok" if ok else "FAIL"}')
print('FINAL ok (8-XXI and 8-XXI-1 exact)' if all(res) else 'FINAL FAIL (see above)')
