# Oxygen cells in stacking-disordered ice (DICTO 7 Dec 2026, step 1 toward OEIS): every distinct Voronoi cell shape that occurs in
# mixed cubic/hexagonal stacking, with the stacking context that makes it. With Claude (Anthropic). Float.
# Structure: close-packed layer positions A, B, C (no two neighbours equal); each layer holds a vertically bonded pair at heights
# z and z + 3c/8, layers c/2 apart (ideal c = sqrt(8/3)); ABC... = cubic ice (diamond), AB... = hexagonal ice (lonsdaleite).
# A layer is 'c' if its two neighbours differ, 'h' if they are equal. Controls: pure ABC must give the triakis truncated tetrahedron
# (16 corners, 4 hexagons + 12 triangles) and pure AB the 11-faced hexagonal-ice cell.
import itertools, random, numpy as np
from scipy.spatial import HalfspaceIntersection
c = (8 / 3) ** .5; a1, a2 = np.array([1, 0, 0.]), np.array([.5, 3 ** .5 / 2, 0.])
POS = {'A': np.zeros(3), 'B': (a1 + a2) / 3, 'C': 2 * (a1 + a2) / 3}
def build(seq):
    pts, lab = [], []
    for i, X in enumerate(seq):
        for m, n in itertools.product(range(-4, 5), repeat=2):
            xy = POS[X] + m * a1 + n * a2
            for k, dz in enumerate((0.0, 3 * c / 8)):
                pts.append(xy + np.array([0, 0, i * c / 2 + dz])); lab.append((i, k, m, n))
    return np.array(pts), lab
def cell(P, i0):
    ctr = P[i0]; Q = P[np.linalg.norm(P - ctr, axis=1) < 2.4]; Q = Q[np.linalg.norm(Q - ctr, axis=1) > 1e-9] - ctr
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    U = []
    for p in V:
        if not any(np.linalg.norm(p - q) < 1e-7 for q in U): U.append(p)
    U = np.array(U); sizes = []
    for n, h in zip(N, d):
        k = sum(1 for p in U if abs(n @ p - h) < 1e-7)
        if k >= 3: sizes.append(k)
    sig = tuple(np.round(sorted(np.linalg.norm(p - q) for p, q in itertools.combinations(U, 2)), 5))
    return len(U), tuple(sorted(sizes)), sig
def bond_ok(P, j):
    d = np.sort(np.linalg.norm(P - P[j], axis=1))[1:6]; return np.allclose(d[:4], 3 * c / 8, atol=1e-9) and d[4] > 1.2 * 3 * c / 8
def ctx(seq, i, w):                                    # h/c letters of layers i-w..i+w
    hc = lambda j: 'h' if seq[j - 1] == seq[j + 1] else 'c'
    return ''.join(hc(j) for j in range(i - w, i + w + 1))
random.seed(7)
seq = ['A', 'B']
while len(seq) < 60: seq.append(random.choice([x for x in 'ABC' if x != seq[-1]]))
P, lab = build(seq)
idx = {l: j for j, l in enumerate(lab)}
shapes = {}; byctx = {}
for i in range(6, 54):
    for k in (0, 1):
        nV, sizes, sig = cell(P, idx[(i, k, 0, 0)])
        key = sig; shapes.setdefault(key, (nV, sizes)); byctx.setdefault((k, ctx(seq, i, 2)), set()).add(key)
names = {s: f'cell {j + 1}' for j, s in enumerate(shapes)}
for s, (nV, sizes) in shapes.items(): print(f'{names[s]}: {nV} corners, faces {len(sizes)} (sizes {sizes})')
amb = {k: v for k, v in byctx.items() if len(v) > 1}
print(f'distinct cells: {len(shapes)}; contexts (atom, h/c of layers i-2..i+2) seen: {len(byctx)}; contexts with more than one cell: {len(amb)}')
for (k, cx), v in sorted(byctx.items()): print(f'  atom {"lower" if k == 0 else "upper"}  context {cx}: {", ".join(sorted(names[s] for s in v))}')
# controls
Pc, lc = build(list('ABC' * 6)); Ph, lh = build(list('AB' * 9))
ic = {l: j for j, l in enumerate(lc)}; ih = {l: j for j, l in enumerate(lh)}
cc = cell(Pc, ic[(9, 0, 0, 0)]); ch = cell(Ph, ih[(9, 0, 0, 0)])
okc = cc[0] == 16 and cc[1].count(6) == 4 and cc[1].count(3) == 12; okh = ch[0] == 15 and len(ch[1]) == 11 and 9 in ch[1]
print('control cubic (triakis truncated tetrahedron):', okc, '| control hexagonal (11 faces with a nine-gon):', okh, '| bonds:', bond_ok(Pc, ic[(9, 0, 0, 0)]), bond_ok(Ph, ih[(9, 0, 0, 0)]))
print('FINAL ok' if okc and okh and bond_ok(Pc, ic[(9, 0, 0, 0)]) and bond_ok(Ph, ih[(9, 0, 0, 0)]) else 'FINAL FAIL (control)')
