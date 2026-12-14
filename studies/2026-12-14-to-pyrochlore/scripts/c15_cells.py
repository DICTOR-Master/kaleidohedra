"""DICTO 14 Dec 2026: "how could they be cut to be actual cells, and what structure would the complementary cells be to fill space".
Exact (rationals; with Claude (Anthropic)): the Voronoi cells of the C15 points found in the TO honeycomb (c15_icosahedra.py):
Cu = hexagon centres of the CD pairing, Mg = TO centres of the AB diamond. Each cell = points nearer its site than any other site
(bisector half-spaces of all sites within squared distance 64; vertices by exact enumeration of plane triples). Reports for one Cu
and one Mg: faces and face sizes, and checks volumes: 2 Cu cells + 1 Mg cell = the volume per Mg (space filled, no gaps).
Known (Frank & Kasper 1958-59): Cu cell 12 pentagons (Z12, the cell of icosahedral coordination), Mg cell 12 pentagons + 4 hexagons
(Z16). Control: Voronoi with the AB hexagon centres (16c) instead must give other cells."""
import itertools, sys
from fractions import Fraction as Fr
CTRL = len(sys.argv) > 1
def cls(c):
    if all(x % 2 == 0 for x in c): return 'A' if sum(c) % 4 == 0 else 'C'
    return 'B' if sum(c) % 4 == 3 else 'D'
R = 7
cells = [c for c in itertools.product(range(-R, R + 1), repeat=3) if len({x % 2 for x in c}) == 1]
Mg = [tuple(2 * x for x in c) for c in cells if cls(c) in 'AB']
pair = 'AB' if CTRL else 'CD'
Cu = sorted({tuple(a + b for a, b in zip(c, n)) for c in cells for d in itertools.product((1, -1), repeat=3)
             for n in [tuple(a + b for a, b in zip(c, d))] if n in cells and {cls(c), cls(n)} == set(pair)})
S = Cu + Mg
d2 = lambda a, b: sum((x - y) ** 2 for x, y in zip(a, b))
def solve(A, b):
    M = [list(map(Fr, A[i])) + [Fr(b[i])] for i in range(3)]
    for c in range(3):
        p = next((r for r in range(c, 3) if M[r][c] != 0), None)
        if p is None: return None
        M[c], M[p] = M[p], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def cell(p):
    H = []
    for q in S:
        if q != p and d2(p, q) <= 64:
            n = tuple(b - a for a, b in zip(p, q)); H.append((n, Fr(sum(b * b - a * a for a, b in zip(p, q)), 2)))   # n.x <= (|q|^2-|p|^2)/2
    V = set()
    for t in itertools.combinations(H, 3):
        x = solve([h[0] for h in t], [h[1] for h in t])
        if x is not None and all(sum(a * b for a, b in zip(h[0], x)) <= h[1] for h in H): V.add(x)
    faces = []
    for n, c in H:
        F = [v for v in V if sum(a * b for a, b in zip(n, v)) == c]
        if len(F) >= 3: faces.append((n, F))
    # volume: sum over faces of pyramid from p (exact, fan triangulation in cyclic order)
    import math
    vol = Fr(0)
    for n, F in faces:
        cen = tuple(sum(x) / len(F) for x in zip(*F))
        u = tuple(a - b for a, b in zip(F[0], cen)); w = (n[1] * u[2] - n[2] * u[1], n[2] * u[0] - n[0] * u[2], n[0] * u[1] - n[1] * u[0])
        Fs = sorted(F, key=lambda v: math.atan2(float(sum(a * b for a, b in zip(tuple(x - y for x, y in zip(v, cen)), w))),
                                               float(sum(a * b for a, b in zip(tuple(x - y for x, y in zip(v, cen)), u)))))
        for i in range(len(Fs)):
            a, b = Fs[i], Fs[(i + 1) % len(Fs)]
            A = [tuple(x - y for x, y in zip(z, p)) for z in (cen, a, b)]
            det = (A[0][0] * (A[1][1] * A[2][2] - A[1][2] * A[2][1]) - A[0][1] * (A[1][0] * A[2][2] - A[1][2] * A[2][0]) + A[0][2] * (A[1][0] * A[2][1] - A[1][1] * A[2][0]))
            vol += abs(det) / 6
    return sorted(len(F) for _, F in faces), vol
o = min(Cu, key=lambda p: d2(p, (0, 0, 0))); m = min(Mg, key=lambda p: d2(p, (0, 0, 0)))
fc, vc = cell(o); fm, vm = cell(m)
per_mg = Fr(8 ** 3, 8)                     # AB TO centres: conventional cube side 8 (doubled units) holds 8 diamond sites
print(f'Cu cell: {len(fc)} faces, sizes {fc}, volume {vc}')
print(f'Mg cell: {len(fm)} faces, sizes {fm}, volume {vm}')
print(f'2 Cu + 1 Mg = {2 * vc + vm}; volume per Mg site = {per_mg}: space filled exactly {2 * vc + vm == per_mg}')
z12 = fc == [5] * 12; z16 = fm == [5] * 12 + [6] * 4
print('Cu cell = 12 pentagons (Z12):', z12, '| Mg cell = 12 pentagons + 4 hexagons (Z16):', z16)
good = z12 and z16 and 2 * vc + vm == per_mg
print('FINAL ok' if good != CTRL else 'FINAL FAIL')
