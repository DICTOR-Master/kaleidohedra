"""Part IV (17 Dec 2026): EXACT check of 8-IV (Goldberg Section 2: "A symmetric hexagonal prism can be cut into two congruent portions
by a plane through its center and which cuts the opposite bases. Each ungulated portion is designated by 8-IV."). The prism over a
centrally symmetric hexagon tiles space (the hexagon tiles the plane by translations); the plane through the centre gives two halves
carried onto each other by the point reflection in the centre, a symmetry of the prism. Exact (Fractions): for an affinely regular
hexagon and a slanted one, heights and cutting planes that cut both bases: the half's formula (Goldberg F52 E18 2222-(12)), volume =
half the prism; chirality of the half by exact symmetry search (achiral: the two halves are also rotated copies). Cutting planes
that do not give Goldberg's formula are listed (they meet a base corner or miss a base). With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
from fractions import Fraction as Fr
import itertools
def chiral(V):
    n = len(V); D = [[sum((a - b) ** 2 for a, b in zip(V[i], V[j])) for j in range(n)] for i in range(n)]; isos = []
    def bt(m):
        if len(m) == n: isos.append(m); return
        i = len(m)
        for j in range(n):
            if j not in m and all(D[i][k] == D[j][m[k]] for k in range(i)): bt(m + [j])
    bt([])
    for i, j, k in itertools.combinations(range(1, n), 3):
        d0 = det3(*[tuple(V[q][c] - V[0][c] for c in range(3)) for q in (i, j, k)])
        if d0 != 0: break
    signs = {det3(*[tuple(V[m[q]][c] - V[m[0]][c] for c in range(3)) for q in (i, j, k)]) / d0 for m in isos}
    return -1 not in signs, len(isos)
def prismH(hexv, h):
    H = []
    for i in range(6):
        p, q = hexv[i], hexv[(i + 1) % 6]; n = (q[1] - p[1], p[0] - q[0], Fr(0)); H.append((n, n[0] * p[0] + n[1] * p[1]))
    return H + [((0, 0, 1), h), ((0, 0, -1), h)]
HEX = {'affine-regular': [(1, 0), (1, 1), (0, 1), (-1, 0), (-1, -1), (0, -1)], 'slanted': [(2, 0), (3, 2), (1, 3), (-2, 0), (-3, -2), (-1, -3)]}
res = []; seen = {}
for name, hv in HEX.items():
    hv = [tuple(Fr(c) for c in p) for p in hv]
    for h in (Fr(1, 2), Fr(1)):
        HP = prismH(hv, h); VP = polytope(HP); volP = volume(VP, faces(VP, HP))
        for n in [(1, 0, 1), (1, 2, 1), (3, 1, 2), (2, -1, 1), (1, 1, 4), (5, 1, 2)]:
            n = tuple(Fr(x) for x in n); H = HP + [(tuple(-x for x in n), Fr(0))]
            V = polytope(H); F = faces(V, H); vol = volume(V, F); s = signature(V, F)
            cuts_both = any(dot(n, (x, y, h)) < 0 for x, y in hv) and any(dot(n, (x, y, -h)) > 0 for x, y in hv)
            if s.endswith('2222-(12)'):
                ch, ns = chiral(V); ok = vol == volP / 2; res.append(ok)
                print(f'{name}, h {h}, plane {tuple(int(x) for x in n)}: {s} = Goldberg, volume half the prism {ok}, half {"achiral" if not ch else "CHIRAL"} ({ns} symmetries)')
            else: print(f'{name}, h {h}, plane {tuple(int(x) for x in n)}: {s} (cuts both bases: {cuts_both})')
print('FINAL ok (8-IV exact: Goldberg formula found, halves of equal volume)' if res and all(res) else 'FINAL FAIL (no case or failure)')
