"""8-VI-0 by fusion: is the piece A chiral? (17 Dec 2026; with Claude (Anthropic).) Exact: every bijection of A's eight corners
preserving all squared distances (found by backtracking) is an isometry of A; A is achiral iff one of them is improper (det -1 on
the corner differences). If achiral, the point reflection B of A is also a rotated copy: proper congruence of the two kinds."""
from fractions import Fraction as Fr
import itertools
def d2(p, q): return sum((x - y) ** 2 for x, y in zip(p, q))
def det3(a, b, c): return a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
res = []
for (a, b, p1, h1, p2, h2) in [(Fr(2), Fr(1), Fr(1, 3), Fr(1, 2), Fr(1, 2), Fr(3, 4)), (Fr(2), Fr(1), Fr(1, 4), Fr(2, 3), Fr(1, 5), Fr(1)), (Fr(3), Fr(2), Fr(1, 2), Fr(1), Fr(1, 3), Fr(1, 2))]:
    V = [(x, y, Fr(0)) for x in (Fr(0), a) for y in (Fr(0), b)] + [(x, p1 * b, -h1) for x in (Fr(0), a)] + [(p2 * a, y, h2) for y in (Fr(0), b)]
    n = len(V); D = [[d2(V[i], V[j]) for j in range(n)] for i in range(n)]; isos = []
    def bt(m):
        if len(m) == n: isos.append(tuple(m)); return
        i = len(m)
        for j in range(n):
            if j not in m and all(D[i][k] == D[j][m[k]] for k in range(i)): bt(m + [j])
    bt([])
    sg = lambda m: det3(*[tuple(V[m[k]][c] - V[m[0]][c] for c in range(3)) for k in (1, 2, 4)]) / det3(*[tuple(V[k][c] - V[0][c] for c in range(3)) for k in (1, 2, 4)])
    signs = sorted({sg(m) for m in isos}); improper = -1 in signs
    expect = (p1 == Fr(1, 2)) or (p2 == Fr(1, 2))
    res.append(improper == expect)
    print(f'apexes {p1}/{h1}, {p2}/{h2}: {len(isos)} symmetries, determinants {signs}: {"ACHIRAL" if improper else "CHIRAL"} (a triangle isosceles: {expect})')
print('FINAL ok (chirality decided at every shape)' if all(res) else 'FINAL: chirality not as expected, see above')
